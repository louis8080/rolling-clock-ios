import Foundation

/// Open-Meteo WMO weather_code → 简短中文描述。
enum WeatherCode {
  static func text(for code: Int) -> String {
    switch code {
    case 0: return "晴"
    case 1: return "大部晴"
    case 2: return "多云"
    case 3: return "阴"
    case 45, 48: return "雾"
    case 51, 53, 55: return "毛毛雨"
    case 56, 57: return "冻毛毛雨"
    case 61: return "小雨"
    case 63: return "中雨"
    case 65: return "大雨"
    case 66, 67: return "冻雨"
    case 71: return "小雪"
    case 73: return "中雪"
    case 75: return "大雪"
    case 77: return "雪粒"
    case 80: return "阵雨"
    case 81: return "强阵雨"
    case 82: return "暴雨"
    case 85: return "阵雪"
    case 86: return "强阵雪"
    case 95: return "雷阵雨"
    case 96, 99: return "雷阵雨伴冰雹"
    default: return ""
    }
  }
}
