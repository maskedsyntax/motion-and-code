// Prints "<id> <width> <height>" (points) for the newest on-screen Zed window whose title
// contains the given text. Used by code_backdrop.py to screenshot just that window.
// Usage: swift zed_window.swift <title-substring>
import CoreGraphics
let needle = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : ""
let list = CGWindowListCopyWindowInfo([.optionAll], kCGNullWindowID) as? [[String: Any]] ?? []
let match = list.filter { ($0["kCGWindowOwnerName"] as? String) == "Zed"
  && (($0["kCGWindowName"] as? String) ?? "").contains(needle) }
  .max { ($0["kCGWindowNumber"] as! Int) < ($1["kCGWindowNumber"] as! Int) }
guard let w = match, let b = w["kCGWindowBounds"] as? [String: Any] else { exit(1) }
print(w["kCGWindowNumber"]!, b["Width"]!, b["Height"]!)
