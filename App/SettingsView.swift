import AppKit
import SlopometerCore
import SwiftUI

struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.slopColors) private var colors
    @Environment(Updater.self) private var updater
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var focus: SettingsAnchor?
    @FocusState private var focusedField: SettingsAnchor?
    @State private var login = ""
    @State private var addsToken = false
    @State private var showsAdvanced = false
    @State private var loginItem = LoginItem()
    @State private var confirmsRemoval = false
    @State private var removes = false
    /// Nil while Remove All Data is still running.
    @State private var removal: AppModel.Removal?

    var body: some View {
        @Bindable var model = model
        ScrollViewReader { proxy in
            form(bindable: $model)
                .onAppear { reveal(focus, with: proxy) }
                .onChange(of: focus) { _, anchor in reveal(anchor, with: proxy) }
        }
        .onAppear {
            login = model.settings.login
            // Never tucked away while write-capable tokens are allowed.
            if model.allowsClassicTokens { showsAdvanced = true }
        }
        .sheet(isPresented: $addsToken) { AddTokenSheet().environment(model) }
        .sheet(isPresented: $removes) {
            RemovalSheet(removal: removal).interactiveDismissDisabled()
        }
        .alert("Remove all Slopometer data?", isPresented: $confirmsRemoval) {
            Button("Remove All Data", role: .destructive, action: removeAllData)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(removalWarning)
        }
    }

    private func form(bindable: Bindable<AppModel>) -> some View {
        @Bindable var updater = updater
        return Form {
            // Who is measured first: the account and how it is connected, then its tokens.
            Section {
                accountSummary
                HStack {
                    TextField("Username", text: $login, prompt: Text("Enter username"))
                        .focused($focusedField, equals: .account)
                        .onSubmit(applyLogin)
                    if !model.hasToken {
                        Button("Save", action: applyLogin)
                            .disabled(
                                login == model.settings.login || !GitHubClient.isValidLogin(login))
                    }
                }
                .disabled(model.hasToken)
                .id(SettingsAnchor.account)
                HStack(alignment: .firstTextBaseline) {
                    Text(usernameCaption)
                        .font(.caption).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    InfoButton("About the public profile") {
                        Text(
                            "Without a token, Slopometer reads the contribution calendar on the public GitHub profile. That page is not an official API, so it can change or break."
                        )
                        Text(
                            "Private activity appears only as anonymous counts, and only if the profile shows private contributions."
                        )
                        Text(
                            "With tokens, the account is the tokens' owner and this username is kept for when you remove them."
                        )
                    }
                }
            } header: {
                sectionHeader(
                    "Username",
                    caption: model.hasToken
                        ? "Not needed while tokens are saved."
                        : "Public profile only. Nothing secret is stored.")
            }

            Section {
                if model.tokens.isEmpty {
                    Text("No tokens yet. Contributions come from the public profile.")
                        .foregroundStyle(.secondary)
                }
                ForEach(model.tokens) { entry in
                    TokenSummaryRow(entry: entry) {
                        Button("Remove", role: .destructive) { model.removeToken(entry.id) }
                    }
                }
                HStack(spacing: 12) {
                    Button("Add Token…", action: presentAddToken)
                    Link(
                        "Create a fine-grained token on GitHub", destination: TokenGuide.creationURL
                    )
                    .font(.callout)
                    Spacer()
                    InfoButton("About tokens") {
                        Text("Create the token with:").fontWeight(.semibold)
                        Text(
                            """
                            Resource owner: your account, or an organization
                            Repository access: All repositories
                            Permissions: Pull requests, read-only (Metadata is added automatically)
                            """
                        )
                        Text(
                            "The GitHub link fills in the permission and a 90-day expiry. You choose the owner and repositories."
                        )
                        Text("What it can read").fontWeight(.semibold)
                        Text(
                            "Read-only access to pull requests includes the code changes in them. Slopometer reads only their titles, links, dates, and repository names, but anyone who copies the token could read the code."
                        )
                        Text("Organizations").fontWeight(.semibold)
                        Text(
                            "A token owned by your account can't see an organization's private repositories. To count those PRs, add another token with the organization as its resource owner. The organization may need to approve it."
                        )
                        Text("Account").fontWeight(.semibold)
                        Text(
                            "The account is whoever owns your tokens. Organization tokens are still owned by you, so they count. A token owned by someone else is kept but not counted."
                        )
                        Text("Tokens are stored in Keychain and only sent to GitHub.")
                            .foregroundStyle(.secondary)
                    }
                }
                .id(SettingsAnchor.token)
            } header: {
                sectionHeader(
                    "Tokens",
                    caption:
                        "Optional. Read-only fine-grained tokens add PR stats, PR goals, and repository filters."
                )
            }

            Section {
                Toggle("Enable daily goal", isOn: goalEnabled(bindable.settings))
                    .id(SettingsAnchor.goal)
                let goal = model.settings.goal ?? model.parkedGoal
                Picker("Counts", selection: goalBinding(bindable.settings, \.metric, goal)) {
                    MetricOptions(tokenUsable: model.tokenUsable)
                }
                .tint(goal.metric.requiresToken && !model.tokenUsable ? .secondary : colors.mark)
                .disabled(model.settings.goal == nil)
                if model.goalPaused {
                    Text(
                        "\(goal.metric.title) needs a GitHub token, so this goal is paused. Choose Contributions, or add a token above."
                    )
                    .font(.caption).foregroundStyle(.secondary)
                }
                LabeledContent("Daily target") {
                    HStack(spacing: 6) {
                        TargetField(value: targetBinding(bindable.settings, goal))
                            .frame(width: 56)
                        Stepper(
                            "Daily target", value: targetBinding(bindable.settings, goal),
                            in: Goal.targetRange
                        )
                        .labelsHidden()
                        Text(goal.metric.unit).foregroundStyle(.secondary)
                    }
                }
                .disabled(
                    model.settings.goal == nil || (goal.metric.requiresToken && !model.tokenUsable))
                quotaNotification
                    .disabled(
                        model.settings.goal == nil
                            || (goal.metric.requiresToken && !model.tokenUsable))
                LabeledContent("PR repositories") {
                    RepositoryPicker(
                        selection: bindable.settings.repositories,
                        choices: RepositoryFilter.choices(
                            records: model.records, selected: model.settings.repositories))
                }
                .disabled(!model.tokenUsable)
            } header: {
                HStack {
                    Text("Daily goal")
                    Spacer()
                    InfoButton("About daily goals") {
                        Text(
                            "Choose one daily goal. Contributions work with just a public username and use GitHub's account-wide calendar total, including any private contribution counts the profile shares."
                        )
                        Text(
                            "PR goals and repository filters need a usable token. The repository filter applies only to PR charts and PR goals; it never filters Contributions."
                        )
                        Text(
                            "Achievements belong to the metric and target recorded for that day. A later target change keeps earned wins. New goals do not award untracked past days."
                        )
                        Text(
                            "GitHub's public and API calendars can label activity on different days. Contribution achievements follow the calendar source that confirmed them, and reappear if you return to that source."
                        )
                    }
                }
            }

            Section("Timezone") {
                LabeledContent("Timezone") {
                    TimeZonePicker(selection: bindable.settings.timeZoneID)
                }
                HStack(alignment: .firstTextBaseline) {
                    Text("PR days and the daily target reset at midnight here.")
                        .font(.caption).foregroundStyle(.secondary)
                    Spacer()
                    InfoButton("About timezones") {
                        Text(
                            "PRs are counted by the calendar day they were opened or merged in this timezone, including daylight-saving changes."
                        )
                        Text(
                            "Contribution days keep GitHub's own day labels, so they can differ from this timezone by a day."
                        )
                    }
                }
            }

            AppearanceSettings(
                theme: bindable.settings.theme, saved: bindable.settings.savedThemes,
                appearance: bindable.settings.appearance, density: bindable.settings.density,
                setAside: bindable.settings.setAsidePalette)

            Section("General") {
                Toggle(
                    "Open at login",
                    isOn: Binding(get: { loginItem.isOn }, set: { loginItem.set($0) }))
                if loginItem.status == .requiresApproval {
                    HStack {
                        Text("Waiting for approval in System Settings › General › Login Items.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button("Open Login Items") { loginItem.openSystemSettings() }
                    }
                }
                if let error = loginItem.error {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            // The person can change login items in System Settings while the window is open.
            .onReceive(
                NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)
            ) { _ in
                loginItem.refresh()
                Task { await model.quotaNotifier.refreshPermission() }
            }

            Section("Updates") {
                Toggle("Check for updates automatically", isOn: $updater.checksAutomatically)
                Button("Check for Updates…") { updater.checkForUpdates() }
            }

            Section {
                HStack(alignment: .firstTextBaseline) {
                    Text(
                        "Deletes your tokens from Keychain and everything else Slopometer saved on this Mac, then shows where to revoke the tokens on GitHub. Do this before moving the app to the Trash."
                    )
                    .font(.caption).foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    Button("Remove All Data…", role: .destructive) {
                        releaseWindowFocus()
                        confirmsRemoval = true
                    }
                }
            } header: {
                Text("Uninstall")
            }

            Section("About") {
                LabeledContent("Version", value: BuildInfo.version)
                LabeledContent("Build", value: BuildInfo.build)
                LabeledContent("Commit", value: BuildInfo.commit)
                    .textSelection(.enabled)
            }

            Section {
                DisclosureGroup("Advanced", isExpanded: $showsAdvanced) {
                    insecuSlopometer(bindable)
                }
            }
        }
        .formStyle(.grouped)
        // The window's translucent material shows around the sections.
        .scrollContentBackground(.hidden)
    }

    private var removalWarning: String {
        let count = model.tokens.count
        let tokens =
            count == 0
            ? "No tokens are saved."
            : "\(count == 1 ? "1 token" : "\(count) tokens") will be deleted from Keychain."
        return
            "\(tokens) Settings, themes, saved configurations, cached activity, the widget's data, and the login item are removed too. This can't be undone. Slopometer then needs to quit."
    }

    private func removeAllData() {
        removal = nil
        removes = true
        Task { removal = await model.removeAllData() }
    }

    /// Opt-in; once per goal and day, never while some PRs may be missing.
    @ViewBuilder
    private var quotaNotification: some View {
        let notifier = model.quotaNotifier
        Toggle(
            "Notify when reached",
            isOn: Binding(get: { notifier.isOn }, set: { on in Task { await notifier.set(on) } }))
        if notifier.isOn, notifier.isBlocked {
            HStack {
                Text("Notifications for Slopometer are off in System Settings.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Button("Open Notifications") { notifier.openSystemSettings() }
            }
        }
    }

    /// Scrolls to a section the dashboard asked for, then clears the request. Asking for
    /// the token section with no token saved opens Add Token directly.
    private func reveal(_ anchor: SettingsAnchor?, with proxy: ScrollViewProxy) {
        guard let anchor else { return }
        DispatchQueue.main.async {
            withAnimation(reduceMotion ? nil : .default) { proxy.scrollTo(anchor, anchor: .top) }
            if anchor == .account, !model.hasToken { focusedField = .account }
            if anchor == .token, !model.hasToken { presentAddToken() }
            focus = nil
        }
    }

    private func presentAddToken() {
        // A sheet takes key status like a popover; see `releaseWindowFocus()`.
        releaseWindowFocus()
        addsToken = true
    }

    private func sectionHeader(_ title: String, caption: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(caption).font(.caption).fontWeight(.regular).foregroundStyle(.secondary)
        }
    }

    /// Who is measured, how, and how fresh the data is.
    private var accountSummary: some View {
        let account = model.accountLogin
        return HStack(spacing: 12) {
            ZStack {
                Circle().fill(.tint.opacity(0.16))
                if let initial = account.first {
                    Text(String(initial).uppercased())
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.tint)
                } else {
                    Image(systemName: "person.fill").foregroundStyle(.secondary)
                }
            }
            .frame(width: 36, height: 36)
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(account.isEmpty ? "No account yet" : "@\(account)").font(.headline)
                Text(accountDetail).font(.callout).foregroundStyle(.secondary)
            }
            Spacer()
            syncStatus.font(.caption).foregroundStyle(.secondary)
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }

    private var accountDetail: String {
        if !model.accountLogin.isEmpty { return model.connectionLabel }
        return model.hasToken ? "Checking your tokens…" : "Enter a username below."
    }

    @ViewBuilder
    private var syncStatus: some View {
        if model.isSyncing {
            HStack(spacing: 6) {
                ProgressView().controlSize(.small)
                Text(model.syncStage?.label ?? "Syncing…")
            }
        } else if let synced = model.snapshot.lastSuccessfulSync {
            Text("Synced \(synced, style: .relative) ago")
        } else if !model.accountLogin.isEmpty {
            Text("Not synced yet")
        }
    }

    private var usernameCaption: String {
        guard model.hasToken else {
            return
                "Reads the public contribution calendar. Private contributions count only if your GitHub profile shows them."
        }
        guard model.accountFromTokens else {
            return "The account comes from your tokens once GitHub confirms who owns them."
        }
        return
            "Using @\(model.accountLogin) from \(model.accountSource). This username is used again if you remove every token."
    }

    /// Opt-in for classic tokens, at the bottom of Settings under Advanced and the
    /// InsecuSlopometer™ headline so nobody turns it on by accident. Classic tokens are
    /// listed with the others, marked Classic.
    private func insecuSlopometer(_ bindable: Bindable<AppModel>) -> some View {
        let hasClassic = model.tokens.contains { $0.kind == .classic }
        return HStack(alignment: .center, spacing: 10) {
            Image(systemName: "lock.open.fill").foregroundStyle(.orange)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text("InsecuSlopometer™")
                Text(
                    hasClassic
                        ? "Remove classic tokens to turn this off."
                        : "Allows classic tokens, which can't be read-only. Not recommended."
                )
                .font(.caption).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }
            Spacer()
            InfoButton("About InsecuSlopometer™") {
                Text(
                    "A classic token needs the repo scope to read private PRs, and that scope also grants write access to every repository you can reach."
                )
                Text(
                    "Slopometer only reads, but anyone who copies the token can write. Use a fine-grained token if you can. When this is on, Add Token also accepts classic tokens."
                )
            }
            Toggle("Allow classic tokens", isOn: bindable.allowsClassicTokens)
                .labelsHidden()
                .toggleStyle(.switch)
                .tint(.orange)
                .disabled(hasClassic)
        }
    }

    private func applyLogin() {
        let trimmed = login.trimmingCharacters(in: .whitespaces)
        guard GitHubClient.isValidLogin(trimmed) else { return }
        model.settings.login = trimmed
    }

    /// Turning the quota off parks its counts and target so they stay visible and return.
    private func goalEnabled(_ settings: Binding<DashboardSettings>) -> Binding<Bool> {
        Binding(
            get: { settings.wrappedValue.goal != nil },
            set: { enabled in
                if enabled {
                    var goal = model.parkedGoal
                    if goal.metric.requiresToken && !model.tokenUsable {
                        goal.metric = .contributions
                    }
                    settings.wrappedValue.goal = goal
                } else {
                    if let goal = settings.wrappedValue.goal { model.parkedGoal = goal }
                    settings.wrappedValue.goal = nil
                }
            })
    }

    /// Typed targets outside the allowed range snap to its nearest end.
    private func targetBinding(_ settings: Binding<DashboardSettings>, _ goal: Goal) -> Binding<Int>
    {
        let raw = goalBinding(settings, \.target, goal)
        return Binding(
            get: { raw.wrappedValue },
            set: {
                raw.wrappedValue = min(
                    max($0, Goal.targetRange.lowerBound), Goal.targetRange.upperBound)
            })
    }

    private func goalBinding<Value>(
        _ settings: Binding<DashboardSettings>, _ keyPath: WritableKeyPath<Goal, Value>,
        _ goal: Goal
    ) -> Binding<Value> {
        Binding(
            get: { (settings.wrappedValue.goal ?? goal)[keyPath: keyPath] },
            set: { value in
                var updated = settings.wrappedValue.goal ?? goal
                updated[keyPath: keyPath] = value
                settings.wrappedValue.goal = updated
            })
    }
}

/// Names and saves one token. The kind follows GitHub's prefix; classic tokens need the
/// InsecuSlopometer™ opt-in. The value goes straight to Keychain and is never shown again.
private struct AddTokenSheet: View {
    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var label = ""
    @State private var token = ""
    @State private var message: String?
    @FocusState private var tokenFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Add a token").font(.title3.weight(.semibold))
                Text(
                    "Use a fine-grained token with read-only Pull requests access. It is stored in Keychain and only sent to GitHub."
                )
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            }
            Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 10, verticalSpacing: 10) {
                GridRow {
                    Text("Name").gridColumnAlignment(.trailing)
                    TextField("Name", text: $label, prompt: Text(namePrompt))
                        .labelsHidden()
                }
                GridRow {
                    Text("Token")
                    SecureField("Token", text: $token, prompt: Text("Paste token"))
                        .labelsHidden()
                        .focused($tokenFocused)
                        .onSubmit(save)
                }
            }
            .textFieldStyle(.roundedBorder)
            if let message {
                Label(message, systemImage: "exclamationmark.triangle.fill")
                    .font(.callout)
                    .foregroundStyle(.orange)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack {
                Link("Create one on GitHub", destination: TokenGuide.creationURL)
                Spacer()
                Button("Cancel", role: .cancel) { dismiss() }
                    .keyboardShortcut(.cancelAction)
                Button("Add Token", action: save)
                    .keyboardShortcut(.defaultAction)
                    .disabled(token.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .padding(20)
        .frame(width: 440)
        .onAppear { tokenFocused = true }
    }

    private var namePrompt: String {
        model.hasToken ? "For example, my-org" : "For example, Personal"
    }

    private func save() {
        guard !token.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        switch model.addToken(token, label: label) {
        case .saved:
            token = ""
            dismiss()
            return
        case .duplicate: message = "That token is already saved."
        case .notGitHubToken:
            message = "That doesn't look like a GitHub token, so it wasn't saved or sent anywhere."
        case .classicNotAllowed:
            message =
                "That's a classic token, which can also write. Use a fine-grained token instead."
        case .keychainFailed: message = "Couldn't save the token to Keychain."
        }
        token = ""
    }
}

/// Shown after Remove All Data. Deleting a token here leaves it valid on GitHub, so this
/// lists what was deleted and links to where each kind is revoked. Quitting is the only
/// way out: the app keeps nothing and syncs nothing until it is opened again.
private struct RemovalSheet: View {
    let removal: AppModel.Removal?

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if let removal {
                finished(removal)
            } else {
                HStack(spacing: 10) {
                    ProgressView().controlSize(.small)
                    Text("Removing data. A sync in progress is stopped first…")
                }
            }
        }
        .padding(20)
        .frame(width: 460)
    }

    @ViewBuilder
    private func finished(_ removal: AppModel.Removal) -> some View {
        let complete = removal.keychainCleared && removal.problems.isEmpty
        Text(complete ? "Slopometer's data is removed" : "Some data couldn't be removed")
            .font(.title3.weight(.semibold))
        if !removal.keychainCleared {
            warning(
                "Keychain refused to delete the tokens. Open Keychain Access, search for \(TokenStore.service), and delete those items."
            )
        }
        ForEach(removal.problems, id: \.self) { warning($0) }
        if removal.tokens.isEmpty {
            Text("No tokens were saved, so there is nothing to revoke on GitHub.")
                .foregroundStyle(.secondary)
        } else {
            revokeGuide(removal.tokens)
        }
        Text(
            "To finish uninstalling, quit, then move Slopometer from Applications to the Trash. Remove the widget from the desktop if you added one."
        )
        .foregroundStyle(.secondary)
        .fixedSize(horizontal: false, vertical: true)
        HStack {
            Spacer()
            Button("Quit Slopometer") { NSApp.terminate(nil) }
                .keyboardShortcut(.defaultAction)
        }
    }

    @ViewBuilder
    private func revokeGuide(_ tokens: [TokenEntry]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Now revoke your tokens on GitHub").fontWeight(.semibold)
            Text(
                "They were deleted from this Mac, but they keep working on GitHub until they expire or you revoke them. Anyone with a copy could still use them."
            )
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
        }
        VStack(alignment: .leading, spacing: 6) {
            ForEach(tokens) { entry in
                HStack(spacing: 8) {
                    Text(entry.label)
                    TokenKindChip(kind: entry.kind)
                    if let owner = entry.owner {
                        Text("@\(owner)").foregroundStyle(.secondary)
                    }
                }
            }
        }
        .textSelection(.enabled)
        HStack(spacing: 16) {
            if tokens.contains(where: { $0.kind == .fineGrained }) {
                Link("Fine-grained tokens on GitHub", destination: TokenGuide.fineGrainedListURL)
            }
            if tokens.contains(where: { $0.kind == .classic }) {
                Link("Classic tokens on GitHub", destination: TokenGuide.classicListURL)
            }
        }
    }

    private func warning(_ text: String) -> some View {
        Label(text, systemImage: "exclamationmark.triangle.fill")
            .foregroundStyle(.orange)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Dropdown checklist of repositories with synced PRs; all are ticked by default.
private struct RepositoryPicker: View {
    @Binding var selection: [String]
    let choices: [RepositoryChoice]
    @State private var isPresented = false
    @State private var search = ""

    var body: some View {
        Button {
            releaseWindowFocus()
            isPresented.toggle()
        } label: {
            HStack(spacing: 4) {
                Text(summary)
                Image(systemName: "chevron.up.chevron.down").imageScale(.small)
            }
        }
        .popover(isPresented: $isPresented, arrowEdge: .bottom) { checklist }
    }

    private var summary: String {
        selection.isEmpty ? "All repositories" : Goal.scopeLabel(for: selection)
    }

    private var checklist: some View {
        VStack(alignment: .leading, spacing: 8) {
            Toggle(
                "All repositories",
                isOn: Binding(get: { selection.isEmpty }, set: { if $0 { selection = [] } })
            )
            .disabled(selection.isEmpty)
            if choices.count > 8 {
                TextField("Filter", text: $search, prompt: Text("Search repositories"))
                    .textFieldStyle(.roundedBorder)
            }
            Divider()
            if choices.isEmpty {
                Text("No PRs synced yet.")
                    .foregroundStyle(.secondary)
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(visible) { choice in row(choice) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(maxHeight: 280)
            }
            Text("Repositories with synced PRs. New ones are included while All is ticked.")
                .font(.caption).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .toggleStyle(.checkbox)
        .padding(12)
        .frame(width: 320)
    }

    private var visible: [RepositoryChoice] {
        let query = search.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return choices }
        return choices.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    private func row(_ choice: RepositoryChoice) -> some View {
        Toggle(
            isOn: Binding(
                get: { RepositoryFilter.isIncluded(choice.name, in: selection) },
                set: { _ in
                    selection = RepositoryFilter.toggling(
                        choice.name, in: selection, choices: choices)
                })
        ) {
            HStack {
                Text(choice.name).lineLimit(1).truncationMode(.middle)
                Spacer()
                Text("\(choice.pullRequests) PR\(choice.pullRequests == 1 ? "" : "s")")
                    .monospacedDigit().foregroundStyle(.secondary)
            }
        }
        .disabled(
            RepositoryFilter.isLastIncluded(choice.name, in: selection, choices: choices)
        )
        .help(
            RepositoryFilter.isLastIncluded(choice.name, in: selection, choices: choices)
                ? "At least one repository stays selected." : "")
    }
}

/// The daily target as an AppKit field that only ever holds digits.
///
/// SwiftUI's `TextField` does not redraw text its binding rewrites while the field is being
/// edited, so filtering letters out of a text binding left them on screen. A formatter on
/// the AppKit field rejects them as they are typed or pasted instead. `TargetTextField`
/// keeps closing popovers from scrolling the form back to it. Digits apply as they are
/// typed; leaving the field or pressing Return shows the current target again, so an empty
/// field restores it.
private struct TargetField: NSViewRepresentable {
    @Binding var value: Int

    func makeNSView(context: Context) -> NSTextField {
        let field = TargetTextField(string: String(value))
        field.formatter = DigitsFormatter()
        field.delegate = context.coordinator
        field.alignment = .right
        field.bezelStyle = .roundedBezel
        field.lineBreakMode = .byClipping
        field.cell?.isScrollable = true
        field.setAccessibilityLabel("Daily target")
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        return field
    }

    func updateNSView(_ field: NSTextField, context: Context) {
        context.coordinator.value = $value
        field.isEnabled = context.environment.isEnabled
        field.controlSize = context.environment.controlSize == .small ? .small : .regular
        field.font = .systemFont(ofSize: NSFont.systemFontSize(for: field.controlSize))
        // While typing, only a change from elsewhere (the stepper) rewrites the text.
        let shown = field.currentEditor()?.string ?? field.stringValue
        if Goal.target(typed: shown) != value, field.currentEditor() == nil || !shown.isEmpty {
            field.stringValue = String(value)
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator(value: $value) }

    final class Coordinator: NSObject, NSTextFieldDelegate {
        var value: Binding<Int>

        init(value: Binding<Int>) { self.value = value }

        func controlTextDidChange(_ notification: Notification) {
            guard let field = notification.object as? NSTextField,
                let target = Goal.target(typed: field.stringValue), target != value.wrappedValue
            else { return }
            value.wrappedValue = target
        }

        func controlTextDidEndEditing(_ notification: Notification) {
            guard let field = notification.object as? NSTextField else { return }
            field.stringValue = String(value.wrappedValue)
        }
    }
}

/// Takes focus only when someone clicks it or tabs to it.
///
/// When a popover closes, the Settings window becomes key again and focus is restored to
/// the field that last had it, which scrolls the form back to the field. Refusing focus
/// that no click or Tab asked for keeps the form where it was.
private final class TargetTextField: NSTextField {
    override func becomeFirstResponder() -> Bool {
        isRequestedFocus(NSApp.currentEvent) && super.becomeFirstResponder()
    }

    private func isRequestedFocus(_ event: NSEvent?) -> Bool {
        // No event: VoiceOver or another assistive technology moved focus.
        guard let event else { return true }
        switch event.type {
        case .keyDown:
            return event.keyCode == 48  // Tab or Shift-Tab
        case .leftMouseDown, .rightMouseDown, .otherMouseDown:
            return event.window === window
                && bounds.contains(convert(event.locationInWindow, from: nil))
        default:
            return false
        }
    }

}

/// Lets an edit through only when the result is digits, at most three of them.
///
/// Pasted text keeps just its digits. Any finished string is accepted, so the field never
/// refuses to give up focus.
private final class DigitsFormatter: Formatter {
    override func string(for obj: Any?) -> String? {
        (obj as? String) ?? (obj as? NSNumber)?.stringValue
    }

    override func getObjectValue(
        _ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?, for string: String,
        errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?
    ) -> Bool {
        obj?.pointee = Goal.targetDigits(string) as NSString
        return true
    }

    override func isPartialStringValid(
        _ partialString: String,
        newEditingString newString: AutoreleasingUnsafeMutablePointer<NSString?>?,
        errorDescription error: AutoreleasingUnsafeMutablePointer<NSString?>?
    ) -> Bool {
        let digits = Goal.targetDigits(partialString)
        if digits == partialString { return true }
        newString?.pointee = digits as NSString
        return false
    }
}

/// Moves the window's keyboard focus off any text field before a popover opens.
///
/// A popover is its own window and takes key status (the repository list has a search
/// field). When it closes, the Settings window becomes key again and restores its first
/// responder: usually the Username field, focused at launch. A text field that regains
/// focus selects its text and scrolls itself into view, so the form jumped to the top.
/// Menus (Timezone, Counts) never take key status, so they never did this. With no first
/// responder left to restore, nothing is reselected and nothing scrolls.
@MainActor
func releaseWindowFocus() {
    guard let window = NSApp.keyWindow else { return }
    if window.firstResponder is NSText || window.firstResponder is NSTextField {
        // A field that will not resign still loses its editor here, so nothing is left to restore.
        if !window.makeFirstResponder(nil) {
            window.endEditing(for: nil)
            window.makeFirstResponder(nil)
        }
    }
}

/// A small `?` that shows longer guidance in a popover, so captions stay one line.
struct InfoButton<Content: View>: View {
    let title: String
    @ViewBuilder let content: () -> Content
    @State private var isPresented = false

    init(_ title: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }

    var body: some View {
        Button {
            // Same focus release as the repository picker, in case this popover takes key.
            releaseWindowFocus()
            isPresented.toggle()
        } label: {
            Image(systemName: "questionmark.circle")
        }
        .glassIconButtonStyle()
        .controlSize(.small)
        .help(title)
        .accessibilityLabel(title)
        .popover(isPresented: $isPresented, arrowEdge: .bottom) {
            VStack(alignment: .leading, spacing: 8) { content() }
                .font(.callout)
                .fixedSize(horizontal: false, vertical: true)
                .padding(14)
                .frame(width: 320, alignment: .leading)
        }
    }
}
