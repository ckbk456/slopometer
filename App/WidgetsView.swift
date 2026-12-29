import SlopometerCore
import SwiftUI

/// Per-size widget settings, each beside a live preview of what that size shows.
struct WidgetsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.slopColors) private var colors

    var body: some View {
        @Bindable var model = model
        Form {
            Section {
                Text(
                    "Each size has its own settings, separate from the Activity tab. Add widgets with Edit Widgets on the desktop or in Notification Center."
                )
                .font(.caption).foregroundStyle(.secondary)
            }
            sizeSection(
                .small, settings: $model.settings,
                summary: "Headline and last sync time.")
            sizeSection(
                .medium, settings: $model.settings,
                summary: "Headline and the last 7 days as tiles.")
            sizeSection(
                .large, settings: $model.settings,
                summary: "Headline and a calendar grid, columns, or line.")
        }
        .formStyle(.grouped)
        // The window's translucent material shows around the sections.
        .scrollContentBackground(.hidden)
    }

    private func sizeSection(
        _ size: WidgetSize, settings: Binding<DashboardSettings>, summary: String
    ) -> some View {
        let panel = settings.widgets[size]
        return Section {
            WidgetPreview(snapshot: model.snapshot, size: size)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 6)
            Picker("Headline", selection: panel.headline) {
                ForEach(WidgetHeadline.allCases) { Text($0.title).tag($0) }
            }
            if panel.wrappedValue.headline == .quota {
                if let quota = model.snapshot.quota {
                    if quota.unit != panel.wrappedValue.metric.unit {
                        Text(
                            "Your daily goal counts \(quota.unit), so this shows today's count without a target. To show the target, choose the same metric here and in Settings › Daily goal."
                        )
                        .font(.caption).foregroundStyle(.secondary)
                    }
                } else {
                    Text(
                        "No daily goal count is available, so this shows today's count. Configure your goal in Settings."
                    )
                    .font(.caption).foregroundStyle(.secondary)
                }
            }
            Picker("Metric", selection: panel.metric) {
                MetricOptions(tokenUsable: model.tokenUsable)
            }
            .tint(
                panel.wrappedValue.metric.requiresToken && !model.tokenUsable
                    ? .secondary : colors.mark)
            if panel.wrappedValue.metric.requiresToken, !model.tokenUsable {
                Text(
                    "\(panel.wrappedValue.metric.title) needs a GitHub token. Choose Contributions, or add a token in Settings."
                )
                .font(.caption).foregroundStyle(.secondary)
            }
            switch size {
            case .small:
                EmptyView()
            case .medium:
                LabeledContent("Window", value: "Last \(WidgetSettings.stripDays) days")
            case .large:
                Picker("View", selection: panel.chartStyle) {
                    ForEach(ChartStyle.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)
                if panel.wrappedValue.chartStyle == .grid {
                    LabeledContent(
                        "Window",
                        value: "Last \(WidgetSettings.calendarWeeks) weeks")
                } else {
                    Picker("Window", selection: panel.windowDays) {
                        ForEach(WidgetSettings.windows, id: \.self) {
                            Text("Last \($0) days").tag($0)
                        }
                    }
                }
            }
        } header: {
            VStack(alignment: .leading, spacing: 2) {
                Text("\(size.title) widget")
                Text(summary)
                    .font(.caption).fontWeight(.regular).foregroundStyle(.secondary)
            }
        }
    }
}

/// The widget's own content at the macOS point size of its family. Approximates the
/// desktop's material and margins; the system renders the real background and tint.
private struct WidgetPreview: View {
    let snapshot: DashboardSnapshot
    let size: WidgetSize

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)
        TimelineView(.everyMinute) { context in
            WidgetContent(snapshot: snapshot, size: size, now: context.date)
        }
        .padding(16)
        .frame(width: dimensions.width, height: dimensions.height)
        .background(.fill.tertiary, in: shape)
        .overlay(shape.strokeBorder(.separator))
        .allowsHitTesting(false)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Preview of the \(size.rawValue) widget")
    }

    private var dimensions: CGSize {
        switch size {
        case .small: CGSize(width: 170, height: 170)
        case .medium: CGSize(width: 364, height: 170)
        case .large: CGSize(width: 364, height: 382)
        }
    }
}
