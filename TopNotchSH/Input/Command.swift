import Foundation

/// A user intent, independent of how it was triggered (hotkey, menu, button).
enum Command: Equatable {
    case toggleNotch
    case closeNotch
    case showSettings
    case newTab
    case closeTab
    case reopenClosedTab
    case nextTab
    case previousTab
    case selectTab(index: Int)
    case detachTab
    case nextWorkspace
    case previousWorkspace
    case selectWorkspace(WorkspaceID)
    case createWorkspace
    case deleteWorkspace(WorkspaceID)
    case applySizePreset(SizePreset)
    case togglePin
    case find(FindDirection)
    case resetInputModes
    case resetTerminal
    case adjustFontSize(delta: Double)
    case resetFontSize

    init(_ action: HotkeyAction) {
        switch action {
        case .toggleNotch: self = .toggleNotch
        case .newTab: self = .newTab
        case .closeTab: self = .closeTab
        case .reopenClosedTab: self = .reopenClosedTab
        case .nextTab: self = .nextTab
        case .previousTab: self = .previousTab
        case .detachTab: self = .detachTab
        case .nextWorkspace: self = .nextWorkspace
        case .previousWorkspace: self = .previousWorkspace
        case .togglePin: self = .togglePin
        case .find: self = .find(.show)
        case .findNext: self = .find(.next)
        case .findPrevious: self = .find(.previous)
        case .resetInputModes: self = .resetInputModes
        case .resetTerminal: self = .resetTerminal
        case .increaseFontSize: self = .adjustFontSize(delta: 1)
        case .decreaseFontSize: self = .adjustFontSize(delta: -1)
        case .resetFontSize: self = .resetFontSize
        }
    }
}

enum FindDirection: Equatable {
    case show
    case next
    case previous
}
