import SlopometerCore
import SwiftUI
import WidgetKit

struct SnapshotEntry: TimelineEntry {
    let date: Date
    /// Nil when the app has not shared a snapshot this widget can read.
    let snapshot: DashboardSnapshot?
}

/// Only decodes the snapshot the app publishes; never fetches or reads credentials.
struct SnapshotProvider: TimelineProvider {
    func placeholder(in context: Context) -> SnapshotEntry {
        SnapshotEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (SnapshotEntry) -> Void) {
        completion(SnapshotEntry(date: Date(), snapshot: SharedSnapshot.read() ?? .placeholder))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SnapshotEntry>) -> Void) {
        let snapshot = SharedSnapshot.read()
        // The app requests reloads when data changes. Entries only advance the sync age,
        // one per minute for the next hour, without rereading the snapshot.
        let dates = SyncAgeLabel.updates(
            synced: snapshot?.lastSuccessfulSync, from: Date(), count: 60)
        let entries = dates.map { SnapshotEntry(date: $0, snapshot: snapshot) }
        let reload = dates.last.map { max($0, Date().addingTimeInterval(30 * 60)) }
        completion(Timeline(entries: entries, policy: .after(reload ?? Date())))
    }
}

/// What the widget's own background is drawn over.
enum WidgetBacking {
    /// The desktop's opaque plate.
    case plate
    /// The desktop's glass; see `HostGlass`.
    case hostGlass
}

struct SlopometerWidgetView: View {
    @Environment(\.widgetFamily) private var family
    @Environment(\.colorScheme) private var systemScheme
    let entry: SnapshotEntry
    var backing = WidgetBacking.plate

    /// Opens the app that shipped this widget: `slopometer://` for releases,
    /// `slopometer-dev://` for Debug builds.
    private static let openURL = URL(
        string: (Bundle.main.object(forInfoDictionaryKey: "SlopometerURLScheme") as? String
            ?? "slopometer") + "://open")

    var body: some View {
        // The app shares its theme in the snapshot; older snapshots fall back to the standard.
        // The environment sits above slopTheme, so the theme resolves for a forced scheme.
        WidgetContent(snapshot: entry.snapshot, size: size, now: entry.date)
            .slopTheme((entry.snapshot?.theme ?? .standard).resolved())
            .widgetURL(Self.openURL)
            .environment(\.colorScheme, forcedScheme ?? systemScheme)
            .containerBackground(background, for: .widget)
    }

    private var background: AnyShapeStyle {
        switch backing {
        case .plate:
            // A forced scheme's background matches it instead of the desktop's.
            guard let forcedScheme else { return AnyShapeStyle(.fill.tertiary) }
            return AnyShapeStyle(Self.reference(forcedScheme))
        case .hostGlass:
            // The glass follows the desktop's scheme. One forced the other way needs enough
            // of its own background for its text, while the desktop still shows through.
            guard let forcedScheme, forcedScheme != systemScheme else {
                return AnyShapeStyle(.clear)
            }
            return AnyShapeStyle(Self.reference(forcedScheme).opacity(0.7))
        }
    }

    private static func reference(_ scheme: ColorScheme) -> Color {
        Color(scheme == .dark ? SlopTheme.darkBackground : SlopTheme.lightBackground)
    }

    /// Nil follows the system, including for snapshots from before appearance modes.
    private var forcedScheme: ColorScheme? {
        switch entry.snapshot?.appearance {
        case .light: .light
        case .dark: .dark
        case .system, nil: nil
        }
    }

    private var size: WidgetSize {
        switch family {
        case .systemSmall: .small
        case .systemMedium: .medium
        default: .large
        }
    }
}

struct SlopometerWidget: Widget {
    var body: some WidgetConfiguration {
        Self.configuration(backing: .plate)
    }

    static func configuration(backing: WidgetBacking) -> some WidgetConfiguration {
        StaticConfiguration(kind: "SlopometerWidget", provider: SnapshotProvider()) { entry in
            SlopometerWidgetView(entry: entry, backing: backing)
        }
        .configurationDisplayName("Slopometer")
        .description(
            "Your daily slop, quantified. Set up each size in Slopometer's Widgets tab."
        )
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}
