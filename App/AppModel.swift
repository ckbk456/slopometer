import AppKit
import Observation
import SlopometerCore
import SwiftUI
import WidgetKit

/// Owns settings, polling, and the snapshot every surface renders.
@MainActor
@Observable
final class AppModel {
    private static let settingsKey = "settings"
    private static let classicTokensKey = "allowClassicTokens"
    private static let parkedGoalKey = "parkedGoal"
    static let pollInterval: TimeInterval = 15 * 60

    var settings: DashboardSettings {
        didSet {
            guard settings != oldValue else { return }
            persistSettings()
            if settings.login != oldValue.login {
                // A check made for the previous username says nothing about this one.
                lastReport = nil
            }
            rebuild()
            if settings.login != oldValue.login || settings.historyKey != oldValue.historyKey {
                Task { await refresh() }
            }
        }
    }
    private(set) var snapshot = DashboardSnapshot.placeholder
    /// Captured with the snapshot so failed rebuilds cannot relabel an older quota.
    private(set) var menuBarMetric = Metric.contributions
    private(set) var records: [PullRequestRecord] = []
    /// Coalesces refreshes; a request made during a sync runs right after it.
    private var gate = RefreshGate()
    var isSyncing: Bool { gate.isRunning }
    /// What the running sync is doing, for the refresh controls.
    private(set) var syncStage: SyncStage?
    /// The quota's counts and target while the quota is off, so turning it on restores them.
    var parkedGoal: Goal {
        didSet {
            if let data = try? JSONEncoder().encode(parkedGoal) {
                UserDefaults.standard.set(data, forKey: Self.parkedGoalKey)
            }
        }
    }
    /// Saved tokens' nonsecret details, in the order they were added.
    private(set) var tokens: [TokenEntry]
    /// InsecuSlopometer™: accept classic tokens, which cannot be limited to read-only.
    var allowsClassicTokens: Bool {
        didSet { UserDefaults.standard.set(allowsClassicTokens, forKey: Self.classicTokensKey) }
    }
    private(set) var lastReport: SyncReport?
    private(set) var lastAttempt: Date?
    private(set) var startupError: String?
    /// Set when the snapshot could not be shared, so the widget is showing stale or no data.
    private(set) var widgetProblem: String?
    /// Set when Keychain refused to delete a token, so the token is still saved.
    private(set) var keychainProblem: String?
    /// Set when a removed token's cached PRs could not be deleted.
    private(set) var cacheProblem: String?
    /// Set once Remove All Data has started. Nothing syncs again until the app relaunches.
    private(set) var dataRemoved = false

    var openWindowAction: OpenWindowAction?
    /// A place in Settings the menu bar panel asked for; the window clears it once shown.
    var requestedSettings: SettingsAnchor?
    /// The opt-in notification for reaching the daily quota.
    let quotaNotifier = QuotaNotifier()

    private let cache: MeasurementCache?
    private let coordinator: SyncCoordinator?
    private var pollTask: Task<Void, Never>?
    /// The sync in progress, so removing a token stops requests that still carry it.
    private var syncTask: Task<SyncReport, Never>?
    /// `syncTask` was stopped, so its report and anything it wrote late are discarded.
    private var syncStopped = false
    private var consecutiveFailures = 0

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.settingsKey),
            let saved = try? JSONDecoder().decode(DashboardSettings.self, from: data)
        {
            settings = saved
        } else {
            settings = DashboardSettings()
        }
        tokens = TokenStore.entries()
        allowsClassicTokens = UserDefaults.standard.bool(forKey: Self.classicTokensKey)
        parkedGoal =
            UserDefaults.standard.data(forKey: Self.parkedGoalKey)
            .flatMap { try? JSONDecoder().decode(Goal.self, from: $0) } ?? Goal()
        do {
            let cache = try MeasurementCache(path: Self.cachePath())
            self.cache = cache
            coordinator = SyncCoordinator(client: GitHubClient(), cache: cache)
        } catch {
            cache = nil
            coordinator = nil
            startupError = "The local cache could not be opened: \(error.localizedDescription)"
        }
        // Versions before 1.1.3 kept cached PRs after the last token was removed.
        if tokens.isEmpty, (try? cache?.pullRequests().isEmpty) == false { forgetPullRequests() }
        rebuild()
        quotaNotifier.openWindow = { [weak self] in self?.openMainWindow() }
        startPolling()
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in await self?.refreshIfStale() }
        }
    }

    // MARK: Derived state

    var hasToken: Bool { !tokens.isEmpty }

    /// The measured account: the earliest saved token's known owner, else the typed username.
    var accountLogin: String {
        AccountResolver.account(owners: tokens.map(\.owner), fallback: settings.login)
    }

    /// Whether the account comes from token owners rather than the typed username.
    var accountFromTokens: Bool { tokens.contains { $0.owner != nil } }

    /// The last report, only when it was made for the account now displayed.
    private var currentReport: SyncReport? {
        guard let lastReport, AccountResolver.same(lastReport.login, accountLogin) else {
            return nil
        }
        return lastReport
    }

    /// Each saved token's standing for the current account, in the order they were added.
    func state(of token: TokenEntry) -> TokenState {
        TokenState.resolve(
            tokenID: token.id, savedOwner: token.owner, account: accountLogin,
            report: currentReport)
    }

    /// A token verified for the current account (in a check this session, or remembered).
    var tokenUsable: Bool { tokens.contains { state(of: $0).counts } }

    var goalPaused: Bool { settings.goalIsPaused(tokenUsable: tokenUsable) }
    /// The same wording in the menu bar panel and the app window.
    static let goalPausedNote = "Daily goal paused: PRs need a token"

    /// The connection in use, worded the same in the badge, Settings, and menu bar panel.
    var connectionLabel: String {
        let states = tokens.map { ($0.kind, state(of: $0)) }
        return ConnectionLabel.describe(
            fineGrained: states.filter { $0.0 == .fineGrained && $0.1.counts }.count,
            classic: states.filter { $0.0 == .classic && $0.1.counts }.count,
            checking: states.filter { $0.1 == .checking }.count)
    }

    /// Where a token-derived account came from, for the disabled username field.
    var accountSource: String {
        let counted = tokens.filter { state(of: $0).counts }
        return ConnectionLabel.source(
            fineGrained: counted.filter { $0.kind == .fineGrained }.count,
            classic: counted.filter { $0.kind == .classic }.count)
    }

    /// Short text for the menu bar: quota progress, else today's count.
    var menuBarTitle: String {
        if let quota = snapshot.quota { return "\(quota.count)/\(quota.target)" }
        if let today = snapshot.todayCount { return "\(today)" }
        return "–"
    }

    /// Full wording for the compact badge's tooltip and accessibility label.
    var menuBarDescription: String {
        if let quota = snapshot.quota { return quota.headline }
        if let today = snapshot.todayCount { return "Today so far: \(today) \(snapshot.unit)" }
        return "\(menuBarMetric.title): no data yet"
    }

    /// PRs behind a day's count for the selected PR metric.
    func evidence(on day: CalendarDay) -> [PullRequestRecord] {
        guard settings.metric.requiresToken, tokenUsable else { return [] }
        return PullRequestScope(
            metric: settings.metric, repositories: Set(settings.repositories),
            timeZone: settings.timeZone
        ).evidence(on: day, in: records)
    }

    // MARK: Actions

    /// Syncs now, or right after the sync in progress, so a change made during a sync
    /// (new token, removed token, new username) is never dropped.
    func refresh() async {
        guard let coordinator, !dataRemoved, !accountLogin.isEmpty || hasToken else { return }
        guard gate.request() else { return }
        repeat {
            await sync(with: coordinator)
        } while gate.finish()
    }

    private func sync(with coordinator: SyncCoordinator) async {
        guard !dataRemoved, !accountLogin.isEmpty || hasToken else { return }
        lastAttempt = Date()
        // Read at the start of each run, so a queued run uses the latest settings and tokens.
        let request = SyncRequest(
            login: accountLogin, tokens: TokenStore.tokens(), timeZone: settings.timeZone,
            historyDays: settings.historyDays)
        syncStopped = false
        let task = Task {
            await coordinator.sync(request) { [weak self] progress in
                await MainActor.run { self?.advance(to: progress) }
            }
        }
        syncTask = task
        let report = await task.value
        syncTask = nil
        if syncStopped {
            syncStage = nil
            // It may have written PRs after they were deleted with the token.
            forgetPullRequests()
            rebuild()
            return
        }
        var owners: [String: String?] = report.tokenOwners.mapValues { Optional($0) }
        for (id, error) in report.tokenErrors where error == .unauthorized {
            owners[id] = .some(nil)
        }
        TokenStore.setOwners(owners)
        tokens = TokenStore.entries()
        lastReport = report
        consecutiveFailures =
            report.calendarError == nil && report.pullRequestError == nil
            ? 0 : consecutiveFailures + 1
        syncStage = nil
        rebuild(confirmed: true)
        let confirmed = settings.goal.map { currentReport?.confirms($0.metric) == true } ?? false
        quotaNotifier.check(
            quota: snapshot.quota, goal: settings.goal, repositories: settings.repositories,
            timeZone: settings.timeZone, confirmed: confirmed)
    }

    /// Shows each stage and publishes data the sync has already written, so the calendar
    /// and recent PRs appear before older history finishes loading.
    private func advance(to progress: SyncProgress) {
        guard !syncStopped else { return }
        syncStage = progress.stage
        if progress.cacheChanged { rebuild() }
    }

    /// Text for the refresh control: the running stage, else the action.
    var refreshLabel: String {
        isSyncing ? syncStage?.label ?? "Refreshing…" : "Refresh Now"
    }

    func refreshIfStale() async {
        guard let lastAttempt else { return await refresh() }
        if Date().timeIntervalSince(lastAttempt) > 10 * 60 { await refresh() }
    }

    enum TokenSaveResult {
        case saved
        case duplicate
        case notGitHubToken
        case classicNotAllowed
        case keychainFailed
    }

    /// Saves a token; its kind follows GitHub's prefix. Classic tokens need InsecuSlopometer™.
    func addToken(_ token: String, label: String) -> TokenSaveResult {
        let value = token.trimmingCharacters(in: .whitespacesAndNewlines)
        guard AccessToken.isRecognized(value) else { return .notGitHubToken }
        guard AccessToken.Kind(of: value) == .fineGrained || allowsClassicTokens
        else { return .classicNotAllowed }
        if TokenStore.tokens().contains(where: { $0.value == value }) { return .duplicate }
        let name = label.trimmingCharacters(in: .whitespaces)
        let fallback = tokens.isEmpty ? "Personal" : "Token \(tokens.count + 1)"
        guard TokenStore.add(value, label: name.isEmpty ? fallback : name) != nil else {
            return .keychainFailed
        }
        tokens = TokenStore.entries()
        lastReport = nil
        rebuild()
        Task { await refresh() }
        return .saved
    }

    /// Deletes the token, stops a sync that is using it, and deletes every cached PR, since
    /// records don't say which token read them. The next sync refetches what is left.
    func removeToken(_ id: String) {
        guard TokenStore.remove(id) else {
            keychainProblem =
                "Keychain refused to delete the token (service \(TokenStore.service)). It is still saved; try removing it again."
            rebuild()
            return
        }
        keychainProblem = nil
        tokens = TokenStore.entries()
        lastReport = nil
        stopSync()
        forgetPullRequests()
        rebuild()
        Task { await refresh() }
    }

    private func stopSync() {
        guard let syncTask else { return }
        syncStopped = true
        syncTask.cancel()
    }

    private func forgetPullRequests() {
        do {
            try cache?.removePullRequests()
            cacheProblem = nil
        } catch {
            cacheProblem =
                "Cached PRs from a removed token could not be deleted: \(error.localizedDescription)"
        }
    }

    // MARK: Remove All Data

    /// What Remove All Data deleted, so the person can revoke the same tokens on GitHub.
    struct Removal {
        /// The tokens deleted from Keychain, captured before the wipe.
        let tokens: [TokenEntry]
        /// False when Keychain refused, so token items may remain.
        let keychainCleared: Bool
        /// Anything else that could not be deleted.
        let problems: [String]
    }

    /// Deletes everything Slopometer keeps on this Mac: the Keychain tokens first, then,
    /// once a running sync has stopped, the cache, the widget's snapshot, preferences,
    /// the login item, and notifications. GitHub keeps the tokens valid; that is for the
    /// person to revoke. The app stays inert until it quits.
    func removeAllData() async -> Removal {
        dataRemoved = true
        pollTask?.cancel()
        let removed = tokens
        let keychainCleared = TokenStore.removeAll()
        // A sync already running still holds the tokens, and could write records back after
        // the cache is erased.
        stopSync()
        while gate.isRunning { try? await Task.sleep(for: .milliseconds(200)) }

        var problems: [String] = []
        do {
            try cache?.eraseAll()
        } catch {
            problems.append("The local cache could not be erased: \(error.localizedDescription)")
        }
        tokens = []
        lastReport = nil
        keychainProblem = nil
        records = []
        snapshot = .placeholder
        LoginItem.remove()
        quotaNotifier.removeAll()
        do {
            try SharedSnapshot.remove()
        } catch {
            problems.append(
                "The widget's shared snapshot could not be deleted: \(error.localizedDescription)")
        }
        WidgetCenter.shared.reloadAllTimelines()
        // Last, so nothing above writes a preference back.
        if let bundleID = Bundle.main.bundleIdentifier {
            UserDefaults.standard.removePersistentDomain(forName: bundleID)
        }
        return Removal(tokens: removed, keychainCleared: keychainCleared, problems: problems)
    }

    // MARK: Saved configurations

    /// Applies a configuration in one settings change, so it syncs and rebuilds once.
    func applyConfiguration(_ id: String) {
        guard let saved = settings.savedConfigurations.first(where: { $0.id == id }) else {
            return
        }
        // Turning the quota off this way keeps its target for when it is turned on again.
        if saved.goal == nil, let goal = settings.goal { parkedGoal = goal }
        settings = saved.applied(to: settings)
    }

    func saveConfiguration(named name: String) {
        let saved = SavedConfiguration(name: name, settings: settings)
        var updated = settings
        updated.savedConfigurations.append(saved)
        updated.configurationID = saved.id
        settings = updated
    }

    /// Replaces the configuration in use with what the dashboard shows now.
    func updateConfiguration() {
        guard
            let index = settings.savedConfigurations.firstIndex(where: {
                $0.id == settings.configurationID
            })
        else { return }
        let current = settings.savedConfigurations[index]
        settings.savedConfigurations[index] = SavedConfiguration(
            id: current.id, name: current.name, settings: settings)
    }

    func renameConfiguration(_ id: String, to name: String) {
        guard let index = settings.savedConfigurations.firstIndex(where: { $0.id == id })
        else { return }
        settings.savedConfigurations[index].name = name
    }

    /// The dashboard keeps its current view; it just no longer names a configuration.
    func deleteConfiguration(_ id: String) {
        var updated = settings
        updated.savedConfigurations.removeAll { $0.id == id }
        if updated.configurationID == id { updated.configurationID = nil }
        settings = updated
    }

    func openMainWindow() {
        openWindowAction?(id: SlopometerApp.mainWindowID)
        NSApp.activate()
    }

    func openSettings(at anchor: SettingsAnchor) {
        requestedSettings = anchor
        openMainWindow()
    }

    // MARK: Internals

    private func rebuild(confirmed: Bool = false) {
        guard let cache else { return }
        var problems: [String] = []
        if let startupError { problems.append(startupError) }
        if let keychainProblem { problems.append(keychainProblem) }
        if let cacheProblem { problems.append(cacheProblem) }
        let report = currentReport
        if let error = report?.calendarError { problems.append(error.message) }
        for token in tokens {
            guard let error = report?.tokenErrors[token.id] else { continue }
            problems.append(
                tokens.count > 1 ? "Token “\(token.label)”: \(error.message)" : error.message)
        }
        // Without a verified token the PR error is a token error already listed above.
        if report?.tokenVerified == true, let error = report?.pullRequestError {
            problems.append(error.message)
        }
        // The snapshot names the measured account, which may come from the tokens.
        var measured = settings
        measured.login = accountLogin
        do {
            records = try cache.holds(measured.login) ? cache.pullRequests() : []
            if let goal = measured.goal, !goal.metric.requiresToken || tokenUsable {
                try cache.recordQuota(
                    settings: measured,
                    confirmed: confirmed && report?.confirms(goal.metric) == true)
            }
            snapshot = try SnapshotBuilder.build(
                settings: measured, cache: cache, tokenUsable: tokenUsable, problems: problems)
            menuBarMetric =
                snapshot.quota == nil
                ? snapshot.metric : settings.goal?.metric ?? snapshot.metric
        } catch {
            startupError = "Could not read the local cache: \(error.localizedDescription)"
            return
        }
        shareWithWidget()
    }

    /// The widget only sees what lands in the App Group container. Unsigned builds, or a
    /// second copy of the app signed differently, are refused access by macOS.
    private func shareWithWidget() {
        do {
            // Stamped with this build, so a widget from another build can say so.
            var shared = snapshot
            shared.writerBuild = BuildInfo.stamp
            if try SharedSnapshot.write(shared) {
                WidgetCenter.shared.reloadAllTimelines()
            }
            widgetProblem = nil
        } catch {
            widgetProblem =
                "macOS blocked the widget's shared folder, so the widget can't update. Quit other copies of Slopometer and run a signed build (make run)."
        }
    }

    private func startPolling() {
        pollTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                await self.refresh()
                try? await Task.sleep(for: .seconds(self.nextDelay()))
            }
        }
    }

    /// Conservative polling with backoff after errors and waiting out rate limits.
    private func nextDelay() -> TimeInterval {
        if let reset = lastReport?.rateLimitReset {
            return max(60, reset.timeIntervalSinceNow + 5)
        }
        guard consecutiveFailures > 0 else { return Self.pollInterval }
        return min(3600, 60 * pow(2, Double(min(consecutiveFailures, 6))))
    }

    private func persistSettings() {
        if let data = try? JSONEncoder().encode(settings) {
            UserDefaults.standard.set(data, forKey: Self.settingsKey)
        }
    }

    private static func cachePath() throws -> String {
        let directory = try FileManager.default.url(
            for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil,
            create: true
        ).appendingPathComponent("Slopometer", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.appendingPathComponent("cache.sqlite").path
    }
}

extension DashboardSettings {
    /// Largest range plus the largest warm-up, so switching views needs no refetch.
    var historyDays: Int { (Self.ranges.max() ?? 365) + (Self.averageWindows.max() ?? 30) }

    /// Settings that change what must be fetched.
    var historyKey: String { timeZoneID }
}
