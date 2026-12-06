import Cocoa
import FlutterMacOS
import macos_window_utils

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    // До Flutter: shared_preferences читает настройки при первом обращении.
    migrateSandboxedPreferences()

    // macos_window_utils (через flutter_acrylic) управляет материалом окна:
    // полупрозрачная боковая панель. На macOS Monterey и старше без этой
    // настройки плагин работает некорректно.
    let windowFrame = self.frame
    let macOSWindowUtilsViewController = MacOSWindowUtilsViewController()
    self.contentViewController = macOSWindowUtilsViewController
    self.setFrame(windowFrame, display: true)
    // Размер и положение окна между запусками, как у приложений macOS (хранит AppKit).
    self.setFrameAutosaveName("MainWindow")

    MainFlutterWindowManipulator.start(mainFlutterWindow: self)

    RegisterGeneratedPlugins(registry: macOSWindowUtilsViewController.flutterViewController)

    super.awakeFromNib()
  }
}

/// До 3.2 приложение работало в App Sandbox, и настройки (shared_preferences → UserDefaults:
/// демо-данные, валюта, тема, язык) лежали в контейнере песочницы.
/// Без песочницы UserDefaults читаются из ~/Library/Preferences — один раз переносим старые
/// значения. Если macOS не даст прочитать контейнер, приложение просто начнёт с чистых настроек.
private func migrateSandboxedPreferences() {
  let defaults = UserDefaults.standard
  let migratedKey = "budget.migratedFromSandbox"
  guard !defaults.bool(forKey: migratedKey), let bundleId = Bundle.main.bundleIdentifier else { return }
  defaults.set(true, forKey: migratedKey)

  let containerPrefs = FileManager.default.homeDirectoryForCurrentUser
    .appendingPathComponent("Library/Containers/\(bundleId)/Data/Library/Preferences/\(bundleId).plist")
  guard let old = NSDictionary(contentsOf: containerPrefs) as? [String: Any] else { return }
  for (key, value) in old where key.hasPrefix("flutter.") && defaults.object(forKey: key) == nil {
    defaults.set(value, forKey: key)
  }
}
