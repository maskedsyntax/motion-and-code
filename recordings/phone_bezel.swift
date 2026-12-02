// Draws the Motion & Code phone bezel on a transparent 1080×1920 canvas, so it can sit over
// any backdrop. Same geometry as phone_frame.swift; the screen goes at (168, 151), 744×1618.
// Usage: swift phone_bezel.swift <output.png>
import AppKit
let path = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "motion-code-phone-bezel.png"
let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: 1080, pixelsHigh: 1920, bitsPerSample: 8,
  samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
let context = NSGraphicsContext(bitmapImageRep: rep)!
NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = context
context.cgContext.translateBy(x: 0, y: 1920); context.cgContext.scaleBy(x: 1, y: -1)
func rounded(_ rect: NSRect, _ radius: CGFloat, _ color: NSColor) {
  color.setFill(); NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
}
NSGraphicsContext.saveGraphicsState()
let shadow = NSShadow(); shadow.shadowColor = NSColor.black.withAlphaComponent(0.6)
shadow.shadowBlurRadius = 60; shadow.shadowOffset = NSSize(width: 0, height: 24); shadow.set()
rounded(NSRect(x:148,y:131,width:784,height:1658),94,NSColor.black)
NSGraphicsContext.restoreGraphicsState()
for r in [NSRect(x:140,y:345,width:10,height:52), NSRect(x:140,y:440,width:10,height:90),
          NSRect(x:140,y:558,width:10,height:90), NSRect(x:930,y:486,width:10,height:142)] {
  rounded(r,4,NSColor(white:0.26,alpha:1))
}
rounded(NSRect(x:148,y:131,width:784,height:1658),94,NSColor(white:0.30,alpha:1))
rounded(NSRect(x:151,y:134,width:778,height:1652),91,NSColor(white:0.055,alpha:1))
rounded(NSRect(x:158,y:141,width:764,height:1638),84,NSColor.black)
NSGraphicsContext.restoreGraphicsState()
try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
