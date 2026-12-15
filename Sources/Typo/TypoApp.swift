import AppKit
import Engine
import OSLog
import SwiftUI

@main
struct TypoApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuContent(delegate: delegate)
        } label: {
            MenuBarIcon(status: delegate.status, settings: delegate.settings)
        }
        Settings {
            SettingsView(
                settings: delegate.settings, pauseHotkey: delegate.pauseHotkey, launchAtLogin: delegate.launchAtLogin,
                status: delegate.status, statistics: delegate.statistics, updater: delegate.updater)
        }
    }
}

/// Its own view, so SwiftUI tracks the observable state it reads.
private struct MenuBarIcon: View {
    let status: Status
    let settings: SettingsStore

    private struct Images {
        let normal, flash, dimmed: NSImage

        init(holiday: Holiday?) {
            normal = MenuBarImage.make(.normal, holiday: holiday)
            flash = MenuBarImage.make(.flash, holiday: holiday)
            dimmed = MenuBarImage.make(.dimmed, holiday: holiday)
        }
    }

    private static let plain = Images(holiday: nil)
    private static let holidays = Dictionary(uniqueKeysWithValues: Holiday.allCases.map { ($0, Images(holiday: $0)) })

    var body: some View {
        let images = settings.showsHolidays ? status.holiday.flatMap { Self.holidays[$0] } ?? Self.plain : Self.plain
        let image = settings.isPaused || !status.isRunning ? images.dimmed
            : status.isFlashing ? images.flash : images.normal
        Image(nsImage: image)
    }
}

private struct MenuContent: View {
    let delegate: AppDelegate
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        let status = delegate.status
        if let version = delegate.updater.availableVersion {
            Button("Install Typo \(version)…") { delegate.updater.checkForUpdates() }
            Divider()
        }
        if !status.missingLanguages.isEmpty {
            let names = status.missingLanguages.compactMap(Language.init(rawValue:)).map(\.displayName)
                .formatted(.list(type: .and))
            Text("Language data missing: \(names). Reinstall Typo.")
        }
        if let problem = status.problem {
            Text(problem)
        }
        if status.problem != nil || !delegate.permissions.allGranted {
            Button("Set Up Permissions…") { delegate.showOnboarding() }
            Divider()
        }
        @Bindable var settings = delegate.settings
        Toggle("Pause Typo", isOn: $settings.isPaused)
        Button("Settings…") {
            // An accessory app must be activated, or the window can open behind the frontmost app
            NSApp.activate()
            openSettings()
        }
        .keyboardShortcut(",")
        Button("About Typo") { delegate.showAbout() }
        Button("Check for Updates…") { delegate.updater.checkForUpdates() }
            .disabled(!delegate.updater.canCheckForUpdates)
        Divider()
        Button("Quit Typo") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }
}

extension Bundle {
    /// scripts/build-app.sh gives builds for this Mac their own bundle ID (app.typo.Typo.dev), so their
    /// permissions, settings and login item never mix with an installed release.
    var isDevBuild: Bool { bundleIdentifier?.hasSuffix(".dev") == true }
}

@MainActor
@Observable
final class Status {
    var isRunning = false
    /// Why typo is not working, if it is not.
    var problem: String?
    /// Codes of supported languages whose model could not be loaded; they take no part in corrections.
    var missingLanguages: [String] = []
    /// The language models once loaded, for checking words in the settings.
    var languageModels: [LanguageModel] = []
    /// Today's holiday, if any; kept current from one day to the next.
    var holiday = Status.today()

    /// `defaults write <bundle ID> previewHoliday newYear` shows a holiday on any day, to check its drawing.
    static func today() -> Holiday? {
        UserDefaults.standard.string(forKey: "previewHoliday").flatMap(Holiday.init(rawValue:)) ?? Holiday.on(.now)
    }
    /// The menu-bar icon is briefly filled after a correction.
    private(set) var isFlashing = false
    @ObservationIgnored private var flashEnd: Task<Void, Never>?

    func flash() {
        isFlashing = true
        flashEnd?.cancel()
        flashEnd = Task {
            try? await Task.sleep(for: .milliseconds(350))
            if !Task.isCancelled { isFlashing = false }
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private static let onboardedKey = "onboardingShown"

    let status = Status()
    let settings: SettingsStore
    let statistics = StatisticsStore()
    let pauseHotkey: PauseHotkey
    let permissions = Permissions()
    let launchAtLogin = LaunchAtLogin()
    let updater = Updater()
    private lazy var onboarding = OnboardingWindow(permissions: permissions)
    /// Loaded once, up front: not inside the event tap.
    private let correctionSound = NSSound(named: "Tink")
    /// Created once the language models are loaded.
    private var monitor: KeyboardMonitor?
    /// Accessibility was granted while typo ran.
    private var wasTrusted = false
    /// The app icon as Finder shows it; nil when run without a bundle (`swift run`).
    private let appIcon = Bundle.main.image(forResource: "AppIcon")

    override init() {
        settings = SettingsStore()
        pauseHotkey = PauseHotkey(settings: settings)
        super.init()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)  // Info.plist sets LSUIElement too; this covers `swift run`
        // A dev build at login would run next to the installed Typo, and both would correct every word
        if !Bundle.main.isDevBuild { launchAtLogin.enableOnFirstLaunch() }
        pauseHotkey.start()
        followHolidays()
        permissions.onTick = { [weak self] in
            self?.syncWithPermissions()
            self?.launchAtLogin.refresh()
        }
        permissions.startPolling()
        let defaults = UserDefaults.standard
        if !permissions.accessibility || !defaults.bool(forKey: Self.onboardedKey) {
            defaults.set(true, forKey: Self.onboardedKey)
            onboarding.show()
        }

        Task {
            // Parsing ~7 MB of model text stays off the main thread
            let (models, accents) = await Task.detached(priority: .userInitiated) {
                (Self.loadLanguageModels(), Self.loadAccentTables())
            }.value
            let loaded = Set(models.map(\.language))
            status.missingLanguages = Language.allCases.filter { !loaded.contains($0) }.map(\.rawValue)
            status.languageModels = models
            let spellChecker = SystemSpellChecker()
            spellChecker.warmUp()
            let monitor = KeyboardMonitor(
                languageModels: models, accentTables: accents, spellChecker: spellChecker, settings: settings)
            monitor.onRewrite = { [weak self] in self?.correctionFeedback() }
            monitor.onRewriteReport = { [statistics] in statistics.record($0) }
            monitor.onModifierTap = { [pauseHotkey] in pauseHotkey.modifiersTapped($0) }
            self.monitor = monitor
            syncWithPermissions()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        // Counts made in the last minute are still only in memory
        statistics.write()
    }

    func showOnboarding() {
        onboarding.show()
    }

    /// The standard About panel, with the attribution the CC BY language data requires.
    func showAbout() {
        let credits = String(localized: """
            Free software under the GNU GPL v3 (GPL-3.0-only).

            Language data derived from the Leipzig Corpora Collection (eng_news_2024_1M, rus_news_2024_1M, \
            deu_news_2024_1M, spa_news_2024_1M, fra_news_2024_1M), Universität Leipzig, wortschatz.uni-leipzig.de, licensed under \
            CC BY. Changes: lowercased, ё folded to е, reduced to trigram statistics and a frequency list.

            Words that take ё from eyo-kernel by Denis Seleznev (MIT License).
            """)
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        NSApp.activate()
        NSApp.orderFrontStandardAboutPanel(options: [
            // Without it the panel takes the bundle's icon, not the one wearing today's holiday
            .applicationIcon: NSApp.applicationIconImage as Any,
            .credits: NSAttributedString(string: credits, attributes: [
                .font: NSFont.systemFont(ofSize: NSFont.smallSystemFontSize), .paragraphStyle: style,
                .foregroundColor: NSColor.secondaryLabelColor,
            ]),
        ])
    }

    /// Keeps today's holiday current, and the icon in Typo's own windows (About, updates) wearing it.
    private func followHolidays() {
        // Posted at midnight, on waking on another day and on a time-zone change
        NotificationCenter.default.addObserver(forName: .NSCalendarDayChanged, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.status.holiday = Status.today() }
        }
        dressAppIcon()
    }

    private func dressAppIcon() {
        withObservationTracking {
            let holiday = settings.showsHolidays ? status.holiday : nil
            // nil brings back the icon from the bundle
            NSApp.applicationIconImage = holiday.flatMap { holiday in appIcon.map { HolidayArt.appIcon($0, for: holiday) } }
        } onChange: { [weak self] in
            Task { @MainActor in self?.dressAppIcon() }
        }
    }

    private func correctionFeedback() {
        status.flash()
        guard settings.playsSound, let correctionSound else { return }
        // A sound still playing would ignore play(): restart it, one per correction
        correctionSound.stop()
        correctionSound.play()
    }

    /// Runs the tap exactly while Accessibility is granted: starts it as soon as it is (no relaunch),
    /// stops it if it is revoked, and restarts it when it is granted back, even within one check.
    private func syncWithPermissions() {
        guard let monitor else { return }
        if permissions.accessibility {
            if monitor.isStalled { monitor.stop() }
            let started = monitor.isRunning || monitor.start()
            if started { wasTrusted = true }
            status.problem = started
                ? (permissions.inputMonitoring ? nil : String(localized: "Input Monitoring is off: Typo may not see what you type."))
                : String(localized: "Typo cannot watch the keyboard. Remove Typo from Privacy & Security → Accessibility and add it again.")
        } else {
            if monitor.isRunning { monitor.stop() }
            status.problem = wasTrusted
                ? String(localized: "Accessibility permission was turned off.")
                : String(localized: "Waiting for Accessibility permission…")
        }
        status.isRunning = monitor.isRunning
    }

    /// The bundled accent tables (Contents/Resources/<code>.accents); missing ones are logged and
    /// skipped (their ё, umlauts or accents are simply not restored).
    nonisolated private static func loadAccentTables() -> [AccentTable] {
        Language.allCases.compactMap { language in
            guard let url = Bundle.main.url(forResource: language.rawValue, withExtension: "accents") else { return nil }
            do {
                let table = try AccentTable(parsing: String(contentsOf: url, encoding: .utf8))
                return table.language == language ? table : nil
            } catch {
                Logger(subsystem: "app.typo.Typo", category: "launch")
                    .error("accent table \(language.rawValue, privacy: .public) not loaded: \(error, privacy: .public)")
                return nil
            }
        }
    }

    /// The bundled language models (Contents/Resources/<code>.lm). Missing or mislabelled ones are
    /// logged and skipped.
    nonisolated private static func loadLanguageModels() -> [LanguageModel] {
        Language.allCases.compactMap { language in
            do {
                guard let url = Bundle.main.url(forResource: language.rawValue, withExtension: "lm") else {
                    throw CocoaError(.fileNoSuchFile)
                }
                let model = try LanguageModel(parsing: String(contentsOf: url, encoding: .utf8))
                guard model.language == language else { throw CocoaError(.fileReadCorruptFile) }
                return model
            } catch {
                Logger(subsystem: "app.typo.Typo", category: "launch")
                    .error("language model \(language.rawValue, privacy: .public) not loaded: \(error, privacy: .public)")
                return nil
            }
        }
    }
}
