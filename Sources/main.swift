import Foundation
import CoreGraphics

// MARK: - Configuration

let pidFile = "\(NSHomeDirectory())/.awake.pid"
let jiggleInterval: UInt32 = 60
var caffeinatePID: pid_t = 0

// MARK: - Mouse Jiggle

func jiggle() {
    let pos = CGEvent(source: nil)?.location ?? CGPoint(x: 100, y: 100)
    CGWarpMouseCursorPosition(CGPoint(x: pos.x + 1, y: pos.y))
    usleep(50_000)
    CGWarpMouseCursorPosition(pos)
}

// MARK: - PID Management

func readPID() -> pid_t? {
    guard let s = try? String(contentsOfFile: pidFile, encoding: .utf8) else { return nil }
    return pid_t(s.trimmingCharacters(in: .whitespacesAndNewlines))
}

func isAlive(_ pid: pid_t) -> Bool {
    kill(pid, 0) == 0
}

func cleanPIDFile() {
    try? FileManager.default.removeItem(atPath: pidFile)
}

// MARK: - Commands

func start() {
    if let pid = readPID(), isAlive(pid) {
        print("awake: already running (PID \(pid))")
        return
    }
    if readPID() != nil { cleanPIDFile() }

    let exe = ProcessInfo.processInfo.arguments[0]
    let p = Process()
    p.executableURL = URL(fileURLWithPath: exe)
    p.arguments = ["--daemon"]
    p.standardOutput = FileHandle.nullDevice
    p.standardError = FileHandle.nullDevice

    do {
        try p.run()
    } catch {
        print("awake: failed to start - \(error.localizedDescription)")
        exit(1)
    }

    let pid = p.processIdentifier
    try! "\(pid)".write(toFile: pidFile, atomically: true, encoding: .utf8)
    print("awake: started (PID \(pid))")
}

func stop() {
    guard let pid = readPID() else {
        print("awake: not running")
        return
    }
    if isAlive(pid) {
        kill(pid, SIGTERM)
        usleep(200_000)
        if isAlive(pid) { kill(pid, SIGKILL) }
        print("awake: stopped (PID \(pid))")
    } else {
        print("awake: not running (cleaned stale PID file)")
    }
    cleanPIDFile()
}

func status() {
    if let pid = readPID(), isAlive(pid) {
        print("awake: running (PID \(pid))")
    } else {
        if readPID() != nil { cleanPIDFile() }
        print("awake: not running")
    }
}

func daemonRun() {
    // Start caffeinate to prevent sleep via IOKit assertions
    let caf = Process()
    caf.executableURL = URL(fileURLWithPath: "/usr/bin/caffeinate")
    caf.arguments = ["-dims"]
    try? caf.run()
    caffeinatePID = caf.processIdentifier

    // Clean up on termination
    signal(SIGTERM) { _ in
        if caffeinatePID > 0 { kill(caffeinatePID, SIGTERM) }
        _exit(0)
    }
    signal(SIGINT) { _ in
        if caffeinatePID > 0 { kill(caffeinatePID, SIGTERM) }
        _exit(0)
    }

    // Jiggle loop - simulates user activity to defeat idle detection
    while true {
        jiggle()
        sleep(jiggleInterval)
    }
}

// MARK: - Main

let command = CommandLine.arguments.dropFirst().first ?? "status"

switch command {
case "start":   start()
case "stop":    stop()
case "status":  status()
case "--daemon": daemonRun()
default:
    print("Usage: awake [start|stop|status]")
    exit(1)
}
