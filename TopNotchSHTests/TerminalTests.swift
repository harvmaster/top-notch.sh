import AppKit
import Carbon.HIToolbox
import SwiftTerm
import XCTest
@testable import TopNotchSH

final class TerminalKeyMapTests: XCTestCase {
    private func action(_ keyCode: Int, _ modifiers: NSEvent.ModifierFlags = .command, appCursor: Bool = false) -> TerminalKeyAction? {
        TerminalKeyMap.action(modifiers: modifiers, keyCode: UInt16(keyCode), applicationCursor: appCursor)
    }

    func testCommandArrowsJumpToLineEnds() {
        XCTAssertEqual(action(kVK_LeftArrow), .send(EscapeSequences.moveHomeNormal))
        XCTAssertEqual(action(kVK_RightArrow), .send(EscapeSequences.moveEndNormal))
        XCTAssertEqual(action(kVK_LeftArrow, appCursor: true), .send(EscapeSequences.moveHomeApp))
        XCTAssertEqual(action(kVK_RightArrow, appCursor: true), .send(EscapeSequences.moveEndApp))
    }

    func testEditingShortcuts() {
        XCTAssertEqual(action(kVK_Delete), .send([0x15]))
        XCTAssertEqual(action(kVK_ANSI_L), .send([0x0C]))
        XCTAssertEqual(action(kVK_ANSI_C), .copy)
        XCTAssertEqual(action(kVK_ANSI_V), .paste)
        XCTAssertEqual(action(kVK_ANSI_A), .selectAll)
    }

    func testOptionArrowsMoveByWord() {
        XCTAssertEqual(action(kVK_LeftArrow, .option), .send(EscapeSequences.emacsBack))
        XCTAssertEqual(action(kVK_RightArrow, .option), .send(EscapeSequences.emacsForward))
        XCTAssertNil(TerminalKeyMap.action(modifiers: .option, keyCode: UInt16(kVK_LeftArrow), applicationCursor: false, optionAsMeta: false))
    }

    func testOtherModifierCombinationsPassThrough() {
        XCTAssertNil(action(kVK_LeftArrow, [.command, .shift]))
        XCTAssertNil(action(kVK_LeftArrow, [.option, .shift]))
        XCTAssertNil(action(kVK_ANSI_R))
    }
}

final class TerminalResetTests: XCTestCase {
    private var terminal: Terminal!
    private let delegate = HeadlessDelegate()

    override func setUp() {
        terminal = Terminal(delegate: delegate, options: TerminalOptions(cols: 40, rows: 10))
    }

    private var screen: [String] {
        (0..<terminal.rows).map { terminal.getLine(row: $0)?.translateToString(trimRight: true) ?? "" }
    }

    /// What tmux or a full-screen editor looks like while it is running.
    private func startFullScreenProgram() {
        terminal.feed(text: "$ ssh host\r\n")
        terminal.feed(text: "\u{1b}[?1049h\u{1b}[>1u\u{1b}[?1003h\u{1b}[?1006h\u{1b}[?1004h\u{1b}[?2004h\u{1b}[?1h\u{1b}[3;8r")
        terminal.feed(text: "\u{1b}[4;1Hremote text\r\n> typing")
    }

    /// ⌘R must not change anything you can see.
    func testInputResetKeepsTheScreen() {
        startFullScreenProgram()
        let before = screen, cursor = (terminal.buffer.x, terminal.buffer.y)

        terminal.feed(byteArray: TerminalModes.inputReset(atPrompt: false))

        XCTAssertTrue(terminal.keyboardEnhancementFlags.isEmpty)
        XCTAssertEqual(terminal.mouseMode, .off)
        XCTAssertFalse(terminal.bracketedPasteMode)
        XCTAssertFalse(terminal.applicationCursor)
        XCTAssertTrue(terminal.isCurrentBufferAlternate)
        XCTAssertEqual(screen, before)
        XCTAssertEqual(terminal.buffer.x, cursor.0)
        XCTAssertEqual(terminal.buffer.y, cursor.1)
        XCTAssertEqual(terminal.buffer.scrollTop, 2, "a live program still relies on its scroll region")
    }

    /// The shell turns bracketed paste on for its own prompt. Without it, a
    /// multi-line paste would run straight away.
    func testInputResetAtThePromptKeepsWhatTheShellChose() {
        terminal.feed(text: "\u{1b}[?2004h\u{1b}[?1h$ half typed\u{1b}[?1003h\u{1b}[>1u")
        terminal.feed(byteArray: TerminalModes.inputReset(atPrompt: true))
        XCTAssertTrue(terminal.bracketedPasteMode)
        XCTAssertTrue(terminal.applicationCursor)
        XCTAssertEqual(terminal.mouseMode, .off)
        XCTAssertTrue(terminal.keyboardEnhancementFlags.isEmpty)
        XCTAssertEqual(screen.first, "$ half typed")
    }

    /// Replays what a program like Claude Code inside tmux leaves behind,
    /// then checks the full reset undoes all of it.
    func testFullResetUndoesWhatAProgramLeftBehind() {
        startFullScreenProgram()
        terminal.feed(text: "\u{1b}[?1049h\u{1b}[>1u\u{1b}[>1u")   // a nested program

        terminal.feed(byteArray: TerminalModes.fullReset(inAlternateScreen: terminal.isCurrentBufferAlternate))
        terminal.softReset()

        XCTAssertFalse(terminal.isCurrentBufferAlternate)
        XCTAssertTrue(terminal.keyboardEnhancementFlags.isEmpty)
        XCTAssertEqual(terminal.mouseMode, .off)
        XCTAssertFalse(terminal.bracketedPasteMode)
        XCTAssertFalse(terminal.applicationCursor)
        XCTAssertEqual(terminal.buffer.scrollTop, 0)
        XCTAssertEqual(terminal.buffer.scrollBottom, 9)
        XCTAssertEqual(screen.first, "$ ssh host")
        // Back where the program started, just below "$ ssh host".
        XCTAssertEqual(terminal.buffer.y, 1)
        XCTAssertEqual(terminal.buffer.x, 0)

        // A second reset on the main screen must not move the cursor: leaving
        // the alternate screen would restore a stale one.
        terminal.feed(text: "$ ")
        terminal.feed(byteArray: TerminalModes.fullReset(inAlternateScreen: terminal.isCurrentBufferAlternate))
        terminal.softReset()
        XCTAssertEqual(terminal.buffer.y, 1)
        XCTAssertEqual(terminal.buffer.x, 2)
    }
}

private final class HeadlessDelegate: TerminalDelegate {
    func send(source: Terminal, data: ArraySlice<UInt8>) {}
}

/// Sessions without a shell, fed as if one were printing.
@MainActor
final class TerminalSessionTests: XCTestCase {
    private var session: TerminalSession!
    private var terminal: Terminal { session.view.getTerminal() }

    override func setUp() async throws {
        session = TerminalSession(settings: SettingsStore(file: temporaryConfig().settings), directory: nil)
    }

    private func print(_ text: String) {
        session.dataReceived(slice: Array(text.utf8)[...])
    }

    private func printLines(_ range: ClosedRange<Int>) {
        print(range.map { "line \($0)\r\n" }.joined())
    }

    private var topLine: String? {
        terminal.getScrollInvariantLine(row: terminal.buffer.yDisp)?.translateToString(trimRight: true)
    }

    func testReadingScrollbackHoldsStillDuringOutput() {
        printLines(1...1000)
        session.view.scroll(toPosition: 0.5)
        let reading = topLine
        printLines(1001...2000)
        XCTAssertEqual(topLine, reading)
        XCTAssertTrue(session.isScrollerVisible)
    }

    func testTypingReturnsToThePrompt() {
        printLines(1...1000)
        session.view.scroll(toPosition: 0.5)
        session.view.send(txt: "l")
        XCTAssertEqual(session.view.scrollPosition, 1)
        XCTAssertGreaterThan(session.lastInputAt, .distantPast)
    }

    /// Programs ask the terminal questions all the time; the answers are not typing.
    func testAnsweringAProgramIsNotTyping() {
        printLines(1...1000)
        session.view.scroll(toPosition: 0.5)
        let reading = topLine
        print("\u{1b}[6n\u{1b}[c")
        printLines(1001...1010)
        XCTAssertEqual(topLine, reading)
        XCTAssertEqual(session.lastInputAt, .distantPast)
    }

    func testShellStartsWithTheTerminalsSize() {
        let size = session.getWindowSize()
        XCTAssertEqual(Int(size.ws_col), terminal.cols)
        XCTAssertEqual(Int(size.ws_row), terminal.rows)
    }

    /// ⌘G and ⌘R must reach the terminal while you type in its find bar.
    func testFindBarBelongsToItsTerminal() throws {
        let window = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 640, height: 320), styleMask: .titled, backing: .buffered, defer: true)
        window.isReleasedWhenClosed = false
        let content = try XCTUnwrap(window.contentView)
        content.addSubview(session.view)
        window.makeFirstResponder(session.view)
        XCTAssertTrue(window.focusedSession === session)

        session.find(.show)
        XCTAssertTrue(window.firstResponder is NSText, "the find field has the keyboard")
        XCTAssertTrue(window.focusedSession === session)

        let other = NSTextField(frame: CGRect(x: 0, y: 0, width: 100, height: 20))
        content.addSubview(other)
        window.makeFirstResponder(other)
        XCTAssertNil(window.focusedSession)
    }

    func testClipboardContent() {
        XCTAssertEqual(TerminalSession.clipboardText(Data("héllo".utf8)), "héllo")
        XCTAssertNil(TerminalSession.clipboardText(Data([0xFF, 0xFE])), "not text")
        XCTAssertNil(TerminalSession.clipboardText(Data()), "a program can't empty the clipboard")
        XCTAssertNil(TerminalSession.clipboardText(Data(count: 1_048_577)), "too large")
        XCTAssertNil(session.clipboardRead(source: session.view), "programs can't read the clipboard")
    }
}

final class ClipboardSequenceTests: XCTestCase {
    private final class Clipboard: TerminalDelegate {
        var copied: [String] = []
        func send(source: Terminal, data: ArraySlice<UInt8>) {}
        func clipboardCopy(source: Terminal, content: Data) { copied.append(String(decoding: content, as: UTF8.self)) }
    }

    /// tmux leaves the selection empty; nvim and others name it "c".
    func testProgramsCanCopy() {
        let clipboard = Clipboard()
        let terminal = Terminal(delegate: clipboard, options: TerminalOptions(cols: 40, rows: 10))
        terminal.feed(text: "\u{1b}]52;;aGVsbG8=\u{07}")
        terminal.feed(text: "\u{1b}]52;c;d29ybGQ=\u{1b}\\")
        XCTAssertEqual(clipboard.copied, ["hello", "world"])
    }
}

final class ShellEscapingTests: XCTestCase {
    func testEscapesLikeTerminalApp() {
        XCTAssertEqual(ShellEscaping.escape("/Users/me/My File (1).txt"), "/Users/me/My\\ File\\ \\(1\\).txt")
        XCTAssertEqual(ShellEscaping.escape("/tmp/it's"), "/tmp/it\\'s")
        XCTAssertEqual(ShellEscaping.escape("/usr/bin/env"), "/usr/bin/env")
        XCTAssertEqual(ShellEscaping.escape("/tmp/café 日本"), "/tmp/café\\ 日本")
    }

    /// A return typed at the prompt would run whatever follows it in the name.
    func testControlCharactersNeverReachThePrompt() {
        XCTAssertEqual(ShellEscaping.escape("/tmp/a\rb"), "$'/tmp/a\\x0db'")
        for name in ["a\rtouch x\r", "a\nb", "a\r\nb", "it's\u{1b}[A", "é\u{7f}"] {
            let escaped = ShellEscaping.escape(name)
            XCTAssertFalse(escaped.unicodeScalars.contains { $0.properties.generalCategory == .control }, escaped)
        }
    }

    /// Asks real shells to read the escaped name back.
    func testShellsReadEscapedNamesBack() throws {
        for shell in ["/bin/zsh", "/bin/bash"] {
            for name in ["/tmp/My File (1).txt", "a\rtouch x\r", "it's\n\"$HOME\" 100%", "é\u{7f}f0", "a;\u{301}b"] {
                let process = Process(), pipe = Pipe()
                process.executableURL = URL(fileURLWithPath: shell)
                process.arguments = shell == "/bin/zsh" ? ["-f", "-c", "printf %s " + ShellEscaping.escape(name)] : ["-c", "printf %s " + ShellEscaping.escape(name)]
                process.standardOutput = pipe
                try process.run()
                process.waitUntilExit()
                XCTAssertEqual(Array(pipe.fileHandleForReading.readDataToEndOfFile()), Array(name.utf8), "\(shell): \(name.debugDescription)")
            }
        }
    }
}

final class TextEditingKeysTests: XCTestCase {
    private func action(_ keyCode: Int, _ flags: NSEvent.ModifierFlags) -> Selector? {
        let event = NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: flags, timestamp: 0, windowNumber: 0, context: nil,
            characters: "", charactersIgnoringModifiers: "", isARepeat: false, keyCode: UInt16(keyCode)
        )!
        return TextEditingKeys.action(for: event)
    }

    func testStandardEditingShortcuts() {
        XCTAssertEqual(action(kVK_ANSI_A, .command), #selector(NSText.selectAll(_:)))
        XCTAssertEqual(action(kVK_ANSI_V, .command), #selector(NSText.paste(_:)))
        XCTAssertEqual(action(kVK_ANSI_Z, [.command, .shift]), Selector(("redo:")))
        XCTAssertNil(action(kVK_ANSI_T, .command))
    }
}
