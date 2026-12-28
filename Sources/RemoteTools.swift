import Foundation
import IOKit.pwr_mgt

struct RemoteTools {
    struct Signal: Equatable {
        let name: String
        let session: UInt64?
    }

    var paths: [String] = []

    // Match host helpers, including truncated process names.
    // Apple's unrelated /System/Library/PrivateFrameworks/CoreParsec.framework/parsecd
    // must not trigger a session.
    private static let hosts = [
        "uuremoteserver", "rustdesk", "anydesk", "teamviewer", "sunlogin", "orayremote",
        "todesk", "screensharingd", "remoting_host", "splashtop", "srserver", "nomachine",
        "nxnode", "nxserver", "raylink", "airdroidremote", "deskreen", "remotepc", "jumpconnect",
        "jumpdesktopconn", "hoptodesk", "dwagent", "vncserver", "x11vnc", "ardagent"
    ]

    func matches(_ name: String, pid: Int32?) -> Bool {
        let lower = name.lowercased()
        if Self.hosts.contains(where: { lower.hasPrefix($0) }) { return true }
        guard !paths.isEmpty || lower == "parsecd" || lower == "service", let pid, pid > 0 else { return false }
        var buffer = [CChar](repeating: 0, count: 4096)
        guard proc_pidpath(pid, &buffer, UInt32(buffer.count)) > 0 else { return false }
        let executable = String(cString: buffer)
        return executable.contains("/Parsec.app/") || executable.contains("/RustDesk.app/") || paths.contains { executable.hasPrefix($0 + "/") }
    }

    func activeHost() -> Signal? {
        var result: Unmanaged<CFDictionary>?
        guard IOPMCopyAssertionsByProcess(&result) == kIOReturnSuccess,
              let rows = result?.takeRetainedValue() as? [NSNumber: [[String: Any]]] else { return nil }
        return signal(in: rows.values.flatMap { $0 })
    }

    func signal(in rows: [[String: Any]], now: Date = Date()) -> Signal? {
        // Prefer a stable assertion over a transient input signal. System sleep
        // assertions from idle background services do not count.
        for row in rows {
            guard let owner = row["Process Name"] as? String,
                  row["AssertType"] as? String == "PreventUserIdleDisplaySleep",
                  (row["AssertLevel"] as? NSNumber)?.intValue ?? 0 > 0,
                  matches(owner, pid: (row["AssertPID"] as? NSNumber)?.int32Value) else { continue }
            return Signal(name: owner, session: (row["GlobalUniqueID"] as? NSNumber)?.uint64Value)
        }
        // WindowServer attributes the most recent input to a process. The row
        // can outlive a session by half an hour, so only trust a fresh update.
        for row in rows {
            guard row["Process Name"] as? String == "WindowServer",
                  row["AssertType"] as? String == "UserIsActive",
                  let stamp = (row["AssertTimeoutUpdateTime"] ?? row["AssertStartWhen"]) as? Date,
                  (0...6).contains(now.timeIntervalSince(stamp)),
                  let reason = row["AssertName"] as? String,
                  let pidPart = reason.components(separatedBy: " pid:").last,
                  let pid = Int32(pidPart.prefix(while: { $0.isNumber })),
                  let name = reason.components(separatedBy: " process:").last,
                  matches(name, pid: pid) else { continue }
            return Signal(name: name, session: nil)
        }
        return nil
    }
}
