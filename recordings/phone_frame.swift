import AppKit
let width = 1080, height = 1920
func image(_ width: Int, _ height: Int, _ draw: () -> Void, _ path: String) {
 let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: width, pixelsHigh: height, bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
 let context = NSGraphicsContext(bitmapImageRep: rep)!
 NSGraphicsContext.saveGraphicsState(); NSGraphicsContext.current = context
 context.cgContext.translateBy(x: 0, y: CGFloat(height)); context.cgContext.scaleBy(x: 1, y: -1)
 draw(); NSGraphicsContext.restoreGraphicsState()
 try! rep.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: path))
}
func rounded(_ rect: NSRect, _ radius: CGFloat, _ color: NSColor) {
 color.setFill(); NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
}
image(width,height,{
 NSColor(calibratedRed: 0.92, green: 0.91, blue: 0.89, alpha: 1).setFill(); NSRect(x:0,y:0,width:1080,height:1920).fill()
 NSGraphicsContext.saveGraphicsState()
 let shadow = NSShadow(); shadow.shadowColor = NSColor.black.withAlphaComponent(0.28); shadow.shadowBlurRadius = 36; shadow.shadowOffset = NSSize(width: 0, height: 20); shadow.set()
 rounded(NSRect(x:148,y:131,width:784,height:1658),94,NSColor.black)
 NSGraphicsContext.restoreGraphicsState()
 rounded(NSRect(x:140,y:345,width:10,height:52),4,NSColor(white:0.26,alpha:1))
 rounded(NSRect(x:140,y:440,width:10,height:90),4,NSColor(white:0.26,alpha:1))
 rounded(NSRect(x:140,y:558,width:10,height:90),4,NSColor(white:0.26,alpha:1))
 rounded(NSRect(x:930,y:486,width:10,height:142),4,NSColor(white:0.26,alpha:1))
 rounded(NSRect(x:148,y:131,width:784,height:1658),94,NSColor(white:0.24,alpha:1))
 rounded(NSRect(x:151,y:134,width:778,height:1652),91,NSColor(white:0.055,alpha:1))
 rounded(NSRect(x:158,y:141,width:764,height:1638),84,NSColor.black)
},"/tmp/motion-code-phone-frame.png")
image(744,1618,{
 NSColor.black.setFill(); NSRect(x:0,y:0,width:744,height:1618).fill()
 rounded(NSRect(x:0,y:0,width:744,height:1618),74,NSColor.white)
},"/tmp/motion-code-phone-mask.png")
