// Allnighter: a menu bar toggle for `pmset disablesleep`.
// When on, the Mac never sleeps, even with the lid closed, so long-running
// work can continue overnight.

import AppKit

let pmset = "/usr/bin/pmset"

/// Returns true when `pmset -g` output reports `SleepDisabled 1`.
func parseSleepDisabled(_ pmsetOutput: String) -> Bool {
    for line in pmsetOutput.split(whereSeparator: \.isNewline) {
        let tokens = line.split(whereSeparator: \.isWhitespace)
        if tokens.first == "SleepDisabled" {
            return tokens.count > 1 && tokens[1] == "1"
        }
    }
    return false
}

/// Runs a command and returns its exit status and standard output.
func run(_ path: String, _ arguments: [String]) -> (status: Int32, output: String) {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: path)
    process.arguments = arguments
    process.standardInput = FileHandle.nullDevice
    process.standardError = FileHandle.nullDevice
    let pipe = Pipe()
    process.standardOutput = pipe
    do {
        try process.run()
    } catch {
        return (-1, "")
    }
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    return (process.terminationStatus, String(decoding: data, as: UTF8.self))
}

func isSleepDisabled() -> Bool {
    parseSleepDisabled(run(pmset, ["-g"]).output)
}

/// Sets `disablesleep` using the passwordless sudo rule installed by setup.sh,
/// falling back to the macOS administrator password dialog.
func setSleepDisabled(_ disabled: Bool) {
    let value = disabled ? "1" : "0"
    if run("/usr/bin/sudo", ["-n", pmset, "-a", "disablesleep", value]).status == 0 { return }
    let source = "do shell script \"\(pmset) -a disablesleep \(value)\" with administrator privileges"
    NSAppleScript(source: source)?.executeAndReturnError(nil)
}

if CommandLine.arguments.contains("--selftest") {
    let cases: [(input: String, expected: Bool)] = [
        (" SleepDisabled\t\t1\n sleep 1", true),
        (" SleepDisabled\t\t0\n", false),
        ("sleep 1\n", false),
        (" SleepDisabledFoo 1\n", false),
    ]
    for (input, expected) in cases where parseSleepDisabled(input) != expected {
        print("selftest failed for input: \(input.debugDescription)")
        exit(1)
    }
    print("selftest passed")
    exit(0)
}

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let toggleItem = NSMenuItem(title: "", action: #selector(toggle), keyEquivalent: "")

    func applicationDidFinishLaunching(_ notification: Notification) {
        toggleItem.target = self
        let menu = NSMenu()
        menu.delegate = self
        menu.addItem(toggleItem)
        statusItem.menu = menu
        refresh()
    }

    // Re-read the setting each time the menu opens, in case it changed elsewhere.
    func menuNeedsUpdate(_ menu: NSMenu) {
        refresh()
    }

    @objc private func toggle() {
        setSleepDisabled(!isSleepDisabled())
        refresh()
    }

    private func refresh() {
        let on = isSleepDisabled()
        toggleItem.title = on ? "Clock Out (let it sleep)" : "Locked In Mode (never sleep)"
        guard let button = statusItem.button else { return }
        button.image = NSImage(
            systemSymbolName: on ? "cup.and.saucer.fill" : "moon.zzz",
            accessibilityDescription: "Allnighter"
        )
        button.image?.isTemplate = true
        button.toolTip = on ? "Allnighter: on" : "Allnighter: off"
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.run()
