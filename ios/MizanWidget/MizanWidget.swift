import WidgetKit
import SwiftUI

// Add this file to the "MizanWidget" Widget Extension target (see SETUP.md).
private let appGroup = "group.com.mizan.mizan"

struct MizanEntry: TimelineEntry {
    let date: Date
    let rates: String
    let gold: String
    let updated: String
}

struct MizanProvider: TimelineProvider {
    func placeholder(in context: Context) -> MizanEntry {
        MizanEntry(date: Date(), rates: "USD 67.00\nEUR 72.00", gold: "22K 6,600\n21K 6,300", updated: "")
    }

    func getSnapshot(in context: Context, completion: @escaping (MizanEntry) -> Void) {
        completion(load())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MizanEntry>) -> Void) {
        // Shows what the app last stored; the OS decides when this is re-read.
        completion(Timeline(entries: [load()], policy: .after(Date().addingTimeInterval(30 * 60))))
    }

    private func load() -> MizanEntry {
        let d = UserDefaults(suiteName: appGroup)
        return MizanEntry(
            date: Date(),
            rates: d?.string(forKey: "w_rates") ?? "Open Mizan to load prices",
            gold: d?.string(forKey: "w_gold") ?? "",
            updated: d?.string(forKey: "w_updated") ?? ""
        )
    }
}

struct MizanWidgetView: View {
    let entry: MizanEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Mizan").font(.headline).foregroundStyle(Color(red: 0.06, green: 0.46, blue: 0.43))
            HStack(alignment: .top) {
                Text(entry.rates)
                Spacer()
                Text(entry.gold)
            }
            .font(.caption.monospacedDigit())
            Spacer(minLength: 0)
            Text(entry.updated).font(.caption2).foregroundStyle(.secondary)
        }
        .padding()
        .modifier(WidgetBackground())
    }
}

struct WidgetBackground: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 17.0, *) {
            content.containerBackground(for: .widget) { Color(.systemBackground) }
        } else {
            content.background(Color(.systemBackground))
        }
    }
}

@main
struct MizanWidget: Widget {
    let kind = "MizanWidget" // must match WidgetSyncService.iosKind

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MizanProvider()) { entry in
            MizanWidgetView(entry: entry)
        }
        .configurationDisplayName("Mizan")
        .description("Latest exchange rates and gold prices.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
