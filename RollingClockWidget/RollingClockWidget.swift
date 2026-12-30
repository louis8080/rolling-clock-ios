import WidgetKit
import SwiftUI
struct Entry: TimelineEntry { let date: Date }
struct Provider: TimelineProvider {
  func placeholder(in c: Context) -> Entry { Entry(date: Date()) }
  func getSnapshot(in c: Context, completion: @escaping (Entry) -> Void) { completion(Entry(date: Date())) }
  func getTimeline(in c: Context, completion: @escaping (Timeline<Entry>) -> Void) {
    // 每分钟一条，Text(timerInterval) 系统自动走秒，无需频繁刷新
    let now = Date(); let entries = (0..<60).map { Entry(date: now.addingTimeInterval(Double($0*60))) }
    completion(Timeline(entries: entries, policy: .atEnd))
  }
}
struct WidgetView: View {
  var entry: Entry
  var body: some View {
    VStack { Text(entry.date, style: .time).font(.system(size: 40, weight: .bold, design: .rounded)).monospacedDigit()
      Text(entry.date, format: .dateTime.month().day().weekday()).font(.caption) }
    .containerBackground(.blue.gradient, for: .widget)
  }
}
@main struct RollingClockWidget: Widget {
  var body: some WidgetConfiguration { StaticConfiguration(kind: "RollingClock", provider: Provider()) { WidgetView(entry: $0) }
    .configurationDisplayName("滚动时钟").supportedFamilies([.systemSmall, .systemMedium]) }
}
