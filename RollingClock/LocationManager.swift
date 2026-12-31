import Foundation
import Combine
import CoreLocation

/// 一次定位的结果：坐标 + 反查到的地名（失败时为 nil）。
struct FetchedLocation: Equatable {
  var name: String?
  var latitude: Double
  var longitude: Double
}

/// 只在用户点「获取当前定位」时请求权限并定位，不在启动时自动弹窗。
final class LocationManager: NSObject, ObservableObject, CLLocationManagerDelegate {
  @Published var isLocating = false
  @Published var message: String?
  @Published var isError = false
  @Published var result: FetchedLocation?

  private let manager = CLLocationManager()
  private var pendingAfterAuthorization = false
  private var geocoder: CLGeocoder?

  override init() {
    super.init()
    manager.delegate = self
    manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
  }

  func requestLocation() {
    message = nil
    isError = false
    result = nil

    guard CLLocationManager.locationServicesEnabled() else {
      isLocating = false
      isError = true
      message = "系统定位服务未开启：请到「设置 > 隐私与安全性 > 定位服务」中打开，或手动输入坐标。"
      return
    }

    switch manager.authorizationStatus {
    case .authorizedWhenInUse, .authorizedAlways:
      startLocating()
    case .notDetermined:
      pendingAfterAuthorization = true
      isLocating = true
      message = "正在请求定位权限…"
      manager.requestWhenInUseAuthorization()
    case .denied:
      isLocating = false
      isError = true
      message = "定位权限已关闭：请到「设置 > 隐私与安全性 > 定位服务」中允许 RollingClock 使用定位，或手动输入坐标。"
    case .restricted:
      isLocating = false
      isError = true
      message = "此设备限制了定位服务，无法获取当前位置，请手动输入坐标。"
    @unknown default:
      isLocating = false
      isError = true
      message = "无法获取定位权限，请手动输入坐标。"
    }
  }

  private func startLocating() {
    isLocating = true
    isError = false
    message = "正在获取当前位置…"
    manager.requestLocation()
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    let status = manager.authorizationStatus
    DispatchQueue.main.async { [weak self] in
      guard let self, self.pendingAfterAuthorization else { return }
      switch status {
      case .authorizedWhenInUse, .authorizedAlways:
        self.pendingAfterAuthorization = false
        self.startLocating()
      case .denied:
        self.pendingAfterAuthorization = false
        self.isLocating = false
        self.isError = true
        self.message = "定位权限被拒绝：请到「设置 > 隐私与安全性 > 定位服务」中允许 RollingClock 使用定位后重试，或手动输入坐标。"
      case .restricted:
        self.pendingAfterAuthorization = false
        self.isLocating = false
        self.isError = true
        self.message = "此设备限制了定位服务，无法获取当前位置，请手动输入坐标。"
      default:
        break
      }
    }
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let last = locations.last else { return }
    let lat = last.coordinate.latitude
    let lon = last.coordinate.longitude

    let geocoder = CLGeocoder()
    self.geocoder = geocoder
    geocoder.reverseGeocodeLocation(last) { [weak self] placemarks, _ in
      let placeName: String? = placemarks?.first.flatMap { placemark -> String? in
        let candidates: [String?] = [placemark.locality, placemark.subLocality, placemark.administrativeArea, placemark.name]
        for candidate in candidates {
          if let candidate, !candidate.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return candidate
          }
        }
        return nil
      }
      DispatchQueue.main.async {
        guard let self else { return }
        self.geocoder = nil
        self.result = FetchedLocation(name: placeName, latitude: lat, longitude: lon)
        self.isLocating = false
        self.isError = false
        self.message = placeName == nil ? "已获取坐标（地名解析失败，已用坐标代替），可点「保存并使用」。" : "已获取当前定位，可点「保存并使用」。"
      }
    }
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    DispatchQueue.main.async { [weak self] in
      guard let self else { return }
      self.isLocating = false
      self.isError = true
      if let clError = error as? CLError, clError.code == .denied {
        self.message = "定位权限被拒绝：请到「设置 > 隐私与安全性 > 定位服务」中允许 RollingClock 使用定位后重试，或手动输入坐标。"
      } else {
        self.message = "获取定位失败，请重试或手动输入坐标。"
      }
    }
  }
}
