import Foundation

/// 一个保存下来的坐标条目（手动添加或定位得到）。
struct SavedLocation: Codable, Identifiable, Equatable {
  var id: UUID
  var name: String
  var latitude: Double
  var longitude: Double

  init(id: UUID = UUID(), name: String = "", latitude: Double, longitude: Double) {
    self.id = id
    self.name = name
    self.latitude = latitude
    self.longitude = longitude
  }

  var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

  /// 名称为空时退回显示坐标。
  var displayName: String {
    trimmedName.isEmpty ? String(format: "%.4f, %.4f", latitude, longitude) : trimmedName
  }

  var coordinateText: String { String(format: "%.5f, %.5f", latitude, longitude) }
}

/// 把已保存的坐标列表（JSON）和当前选中项存进 UserDefaults。
enum LocationStore {
  /// 未做任何设置时的默认坐标：通辽。
  static let defaultLocation = SavedLocation(name: "通辽", latitude: 43.6125, longitude: 122.26528)

  private static let listKey = "savedLocations"
  private static let selectedKey = "selectedLocationID"

  static func loadAll() -> [SavedLocation] {
    guard let data = UserDefaults.standard.data(forKey: listKey),
          let list = try? JSONDecoder().decode([SavedLocation].self, from: data),
          !list.isEmpty else {
      return [defaultLocation]
    }
    return list
  }

  static func saveAll(_ list: [SavedLocation]) {
    guard let data = try? JSONEncoder().encode(list) else { return }
    UserDefaults.standard.set(data, forKey: listKey)
  }

  static func loadSelected(from list: [SavedLocation]) -> SavedLocation {
    if let idString = UserDefaults.standard.string(forKey: selectedKey),
       let id = UUID(uuidString: idString),
       let found = list.first(where: { $0.id == id }) {
      return found
    }
    return list.first ?? defaultLocation
  }

  static func saveSelected(_ location: SavedLocation) {
    UserDefaults.standard.set(location.id.uuidString, forKey: selectedKey)
  }
}
