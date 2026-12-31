import SwiftUI

struct ContentView: View {
  @State private var now = Date()
  @State private var temp = "--"
  @State private var cond = ""
  @State private var locations: [SavedLocation] = []
  @State private var current: SavedLocation = LocationStore.defaultLocation
  @State private var showLocationSheet = false
  @State private var isLoadingWeather = false
  @State private var weatherError: String?
  let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

  private var weatherLine: String {
    var line = "\(current.displayName) \(temp)°"
    if !cond.isEmpty { line += " \(cond)" }
    return line
  }

  var body: some View {
    ZStack {
      LinearGradient(colors: [.blue.opacity(0.7), .indigo], startPoint: .top, endPoint: .bottom).ignoresSafeArea()
      VStack(spacing: 12) {
        Text(now, style: .time).font(.system(size: 72, weight: .bold, design: .rounded)).foregroundStyle(.white).monospacedDigit()
        Text(now, format: .dateTime.month().day().weekday()).foregroundStyle(.white.opacity(0.9))
        Button { Task { await load() } } label: {
          HStack(spacing: 6) {
            Text(weatherLine).foregroundStyle(.white)
            if isLoadingWeather {
              ProgressView().controlSize(.mini).tint(.white)
            } else {
              Image(systemName: "arrow.clockwise").font(.caption).foregroundStyle(.white.opacity(0.8))
            }
          }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("刷新天气")
        if let weatherError {
          Text(weatherError).font(.footnote).foregroundStyle(.white.opacity(0.85))
        }
      }
      .padding(.horizontal, 24)
    }
    .overlay(alignment: .topTrailing) {
      Button { showLocationSheet = true } label: {
        Image(systemName: "location.circle.fill")
          .font(.system(size: 28))
          .foregroundStyle(.white.opacity(0.9))
          .padding(16)
      }
      .accessibilityLabel("定位与坐标")
    }
    .onReceive(timer) { now = $0 }
    .task {
      let list = LocationStore.loadAll()
      locations = list
      current = LocationStore.loadSelected(from: list)
      await load()
    }
    .sheet(isPresented: $showLocationSheet) {
      LocationSheet(locations: $locations, current: $current) { loc in
        apply(loc)
      }
    }
  }

  private func apply(_ loc: SavedLocation) {
    current = loc
    LocationStore.saveSelected(loc)
    Task { await load() }
  }

  @MainActor
  func load() async {
    isLoadingWeather = true
    weatherError = nil
    var comps = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
    comps.queryItems = [
      URLQueryItem(name: "latitude", value: String(format: "%.5f", current.latitude)),
      URLQueryItem(name: "longitude", value: String(format: "%.5f", current.longitude)),
      URLQueryItem(name: "current", value: "temperature_2m,weather_code"),
      URLQueryItem(name: "timezone", value: "auto"),
    ]
    guard let u = comps.url else {
      isLoadingWeather = false
      weatherError = "坐标无效"
      return
    }
    do {
      let (d, _) = try await URLSession.shared.data(from: u)
      guard let j = try JSONSerialization.jsonObject(with: d) as? [String: Any],
            let c = j["current"] as? [String: Any],
            let t = c["temperature_2m"] as? Double else {
        weatherError = "天气数据解析失败，请点一下重试"
        isLoadingWeather = false
        return
      }
      temp = String(format: "%.0f", t)
      if let code = c["weather_code"] as? Int {
        cond = WeatherCode.text(for: code)
      } else {
        cond = ""
      }
    } catch {
      weatherError = "天气获取失败，请检查网络后点一下重试"
    }
    isLoadingWeather = false
  }
}
