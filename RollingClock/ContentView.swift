import SwiftUI
struct ContentView: View {
  @State private var now = Date(); @State private var temp = "--"; @State private var cond = ""
  let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
  var body: some View {
    ZStack { LinearGradient(colors: [.blue.opacity(0.7), .indigo], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
      VStack(spacing: 12) {
        Text(now, style: .time).font(.system(size: 72, weight: .bold, design: .rounded)).foregroundStyle(.white).monospacedDigit()
        Text(now, format: .dateTime.month().day().weekday()).foregroundStyle(.white.opacity(0.9))
        Text("通辽 \(temp)° \(cond)").foregroundStyle(.white)
      } }
    .onReceive(timer) { now = $0 }
    .task { await load() }
  }
  func load() async {
    guard let u = URL(string: "https://api.open-meteo.com/v1/forecast?latitude=43.6125&longitude=122.26528&current=temperature_2m,weather_code&timezone=Asia%2FShanghai"),
      let (d,_) = try? await URLSession.shared.data(from: u),
      let j = try? JSONSerialization.jsonObject(with: d) as? [String:Any],
      let c = j["current"] as? [String:Any], let t = c["temperature_2m"] as? Double else { return }
    temp = String(format: "%.0f", t)
  }
}
