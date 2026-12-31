import SwiftUI

/// 「定位与坐标」面板：一键获取当前定位、手动输入坐标、切换/删除已保存的坐标。
struct LocationSheet: View {
  @Binding var locations: [SavedLocation]
  @Binding var current: SavedLocation
  var onApply: (SavedLocation) -> Void
  @Environment(\.dismiss) private var dismiss
  @StateObject private var locationManager = LocationManager()

  @State private var name = ""
  @State private var latitudeText = ""
  @State private var longitudeText = ""
  @State private var errorMessage: String?

  var body: some View {
    NavigationStack {
      Form {
        Section("手动添加坐标") {
          TextField("城市/名称（选填，留空则显示坐标）", text: $name)
          TextField("纬度 Latitude（-90 ~ 90）", text: $latitudeText)
            .keyboardType(.numbersAndPunctuation)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
          TextField("经度 Longitude（-180 ~ 180）", text: $longitudeText)
            .keyboardType(.numbersAndPunctuation)
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()

          Button {
            errorMessage = nil
            locationManager.requestLocation()
          } label: {
            HStack(spacing: 8) {
              Image(systemName: "location.fill")
              Text("获取当前定位")
              if locationManager.isLocating {
                ProgressView().controlSize(.mini)
              }
            }
          }
          .disabled(locationManager.isLocating)

          if let message = locationManager.message {
            Text(message)
              .font(.footnote)
              .foregroundStyle(locationManager.isError ? Color.orange : Color.secondary)
          }
          if let errorMessage {
            Text(errorMessage)
              .font(.footnote)
              .foregroundStyle(.red)
          }

          Button("保存并使用") { saveAndUse() }
            .fontWeight(.semibold)
        }

        Section("已保存的坐标") {
          ForEach(locations) { loc in
            Button { select(loc) } label: {
              HStack {
                VStack(alignment: .leading, spacing: 2) {
                  Text(loc.displayName).foregroundStyle(.primary)
                  Text(loc.coordinateText).font(.caption).foregroundStyle(.secondary)
                }
                Spacer()
                if loc.id == current.id {
                  Image(systemName: "checkmark").foregroundStyle(.tint)
                }
              }
              .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
          }
          .onDelete(perform: delete)
          Text("点一下切换坐标；左滑可删除。")
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
      }
      .navigationTitle("定位与坐标")
      .navigationBarTitleDisplayMode(.inline)
      .toolbar {
        ToolbarItem(placement: .cancellationAction) {
          Button("关闭") { dismiss() }
        }
      }
      .onAppear { prefillFromCurrent() }
      .onChange(of: locationManager.result) { _, result in
        guard let result else { return }
        name = result.name ?? ""
        latitudeText = String(format: "%.5f", result.latitude)
        longitudeText = String(format: "%.5f", result.longitude)
      }
    }
  }

  private func prefillFromCurrent() {
    name = current.name
    latitudeText = String(format: "%.5f", current.latitude)
    longitudeText = String(format: "%.5f", current.longitude)
  }

  /// 兼容全角数字、中文标点和逗号小数点。
  private func normalizedNumber(_ text: String) -> String {
    var s = text.trimmingCharacters(in: .whitespacesAndNewlines)
    if let half = s.applyingTransform(.fullwidthToHalfwidth, reverse: false) { s = half }
    for (from, to) in [("，", "."), ("。", "."), ("．", "."), ("－", "-"), ("−", "-"), ("—", "-"), (",", "."), (" ", "")] {
      s = s.replacingOccurrences(of: from, with: to)
    }
    return s
  }

  private func saveAndUse() {
    errorMessage = nil
    let latString = normalizedNumber(latitudeText)
    let lonString = normalizedNumber(longitudeText)
    guard !latString.isEmpty, let lat = Double(latString), lat.isFinite else {
      errorMessage = "请输入有效的纬度数字（-90 ~ 90），例如 43.6125。"
      return
    }
    guard !lonString.isEmpty, let lon = Double(lonString), lon.isFinite else {
      errorMessage = "请输入有效的经度数字（-180 ~ 180），例如 122.26528。"
      return
    }
    guard lat >= -90, lat <= 90 else {
      errorMessage = "纬度超出范围，需在 -90 到 90 之间。"
      return
    }
    guard lon >= -180, lon <= 180 else {
      errorMessage = "经度超出范围，需在 -180 到 180 之间。"
      return
    }

    let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
    let saved: SavedLocation
    if let idx = locations.firstIndex(where: { abs($0.latitude - lat) < 0.00001 && abs($0.longitude - lon) < 0.00001 }) {
      if !trimmedName.isEmpty { locations[idx].name = trimmedName }
      saved = locations[idx]
    } else {
      saved = SavedLocation(name: trimmedName, latitude: lat, longitude: lon)
      locations.append(saved)
    }
    LocationStore.saveAll(locations)
    current = saved
    onApply(saved)
    dismiss()
  }

  private func select(_ loc: SavedLocation) {
    current = loc
    onApply(loc)
    dismiss()
  }

  private func delete(at offsets: IndexSet) {
    let removedIDs = Set(offsets.map { locations[$0].id })
    locations.remove(atOffsets: offsets)
    if locations.isEmpty {
      locations = [LocationStore.defaultLocation]
    }
    LocationStore.saveAll(locations)
    if removedIDs.contains(current.id) {
      let next = locations.first ?? LocationStore.defaultLocation
      current = next
      onApply(next)
    }
  }
}
