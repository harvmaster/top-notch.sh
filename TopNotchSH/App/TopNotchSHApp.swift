import Combine
import SwiftUI

@main
struct TopNotchSHApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate

    var body: some Scene {
        MenuBarExtra("Top NotchSH", systemImage: "apple.terminal", isInserted: delegate.menuBarIconBinding) {
            Button("Toggle Notch") { delegate.model.perform(.toggleNotch) }
            Toggle("Hide from Screen Sharing", isOn: delegate.model.settings.binding(\.general.hideFromScreenSharing))
            Divider()
            Button("Settings…") { delegate.model.perform(.showSettings) }
                .keyboardShortcut(",")
            Button("Check for Updates…") { delegate.model.updates.checkForUpdates() }
            Button("Getting Started…") { delegate.model.showWelcome() }
            Divider()
            Button("Quit Top NotchSH") { NSApp.terminate(nil) }
                .keyboardShortcut("q")
        }
    }
}

/// Starts and stops the app. Observable so the menu bar icon follows settings.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, ObservableObject {
    let model: AppModel
    private var subscription: AnyCancellable?

    override init() {
        #if DEBUG
        model = if SelfTest.isRequested {
            AppModel(config: SelfTest.config)
        } else if Self.isHostingUnitTests {
            AppModel(config: Self.unitTestConfig)
        } else {
            AppModel()
        }
        #else
        model = AppModel()
        #endif
        super.init()
        // The menu reads these settings, so it must refresh when they change.
        subscription = model.settings.publisher(\.general)
            .dropFirst()
            .sink { [weak self] _ in self?.objectWillChange.send() }
    }

    #if DEBUG
    /// Unit tests run inside the app and build what they need themselves. The
    /// app around them must not open your settings, show a second notch or
    /// claim the global shortcut.
    private static let isHostingUnitTests = NSClassFromString("XCTestCase") != nil
        || ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil

    private static let unitTestConfig = ConfigDirectory(
        url: FileManager.default.temporaryDirectory.appending(path: "top-notchsh-unit-tests", directoryHint: .isDirectory)
    )
    #endif

    var menuBarIconBinding: Binding<Bool> {
        model.settings.binding(\.general.showMenuBarIcon)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        #if DEBUG
        if SelfTest.isRequested {
            model.start(registeringGlobalHotkey: false, showingWelcome: false)
            SelfTest(model: model).start()
            return
        }
        if Self.isHostingUnitTests { return }
        #endif
        model.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        model.stop()
    }

    /// With the menu bar icon hidden, launching the app again opens settings.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        model.perform(.showSettings)
        return false
    }
}
