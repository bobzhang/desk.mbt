// Draws the app's icon: `swift app/icon/draw.swift` writes app/icon/Desk.icns.
import AppKit

func draw(_ pixels: Int) -> Data {
  let rep = NSBitmapImageRep(
    bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8,
    samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
    bytesPerRow: 0, bitsPerPixel: 0)!
  NSGraphicsContext.saveGraphicsState()
  NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
  let canvas = NSGraphicsContext.current!.cgContext
  canvas.scaleBy(x: CGFloat(pixels) / 1024, y: CGFloat(pixels) / 1024)

  // Apple's grid: 824 of 1024 points, with the shadow around it.
  let tile = NSBezierPath(
    roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 186, yRadius: 186)
  canvas.saveGState()
  canvas.setShadow(
    offset: CGSize(width: 0, height: -10), blur: 24, color: NSColor(white: 0, alpha: 0.35).cgColor)
  NSColor.black.setFill()
  tile.fill()
  canvas.restoreGState()
  NSGradient(
    starting: NSColor(srgbRed: 0.13, green: 0.42, blue: 0.47, alpha: 1),
    ending: NSColor(srgbRed: 0.05, green: 0.17, blue: 0.24, alpha: 1))!.draw(in: tile, angle: -90)

  // A display on a desk.
  let light = NSColor(srgbRed: 0.95, green: 0.97, blue: 0.96, alpha: 1)
  light.setFill()
  NSBezierPath(
    roundedRect: NSRect(x: 232, y: 392, width: 560, height: 372), xRadius: 44, yRadius: 44
  ).fill()
  NSBezierPath(rect: NSRect(x: 462, y: 312, width: 100, height: 90)).fill()
  NSBezierPath(
    roundedRect: NSRect(x: 212, y: 268, width: 600, height: 48), xRadius: 24, yRadius: 24
  ).fill()
  NSColor(srgbRed: 0.07, green: 0.24, blue: 0.31, alpha: 1).setFill()
  NSBezierPath(
    roundedRect: NSRect(x: 266, y: 426, width: 492, height: 304), xRadius: 18, yRadius: 18
  ).fill()

  // The pointer of whoever is far away.
  let pointer = NSBezierPath()
  let outline: [(CGFloat, CGFloat)] = [
    (0, 0), (0, -218), (50, -170), (84, -250), (124, -233), (90, -155), (158, -152),
  ]
  pointer.move(to: NSPoint(x: 446, y: 686))
  for (x, y) in outline.dropFirst() { pointer.line(to: NSPoint(x: 446 + x, y: 686 + y)) }
  pointer.close()
  pointer.lineJoinStyle = .round
  NSColor(srgbRed: 1, green: 0.71, blue: 0.26, alpha: 1).setFill()
  pointer.fill()
  NSGraphicsContext.restoreGraphicsState()
  return rep.representation(using: .png, properties: [:])!
}

let folder = URL(fileURLWithPath: CommandLine.arguments[0]).deletingLastPathComponent()
let set = FileManager.default.temporaryDirectory
  .appendingPathComponent("desk-\(ProcessInfo.processInfo.processIdentifier).iconset")
try! FileManager.default.createDirectory(at: set, withIntermediateDirectories: true)
for size in [16, 32, 128, 256, 512] {
  try! draw(size).write(to: set.appendingPathComponent("icon_\(size)x\(size).png"))
  try! draw(size * 2).write(to: set.appendingPathComponent("icon_\(size)x\(size)@2x.png"))
}
let pack = Process()
pack.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
pack.arguments = [
  "-c", "icns", set.path, "-o", folder.appendingPathComponent("Desk.icns").path,
]
try! pack.run()
pack.waitUntilExit()
try! FileManager.default.removeItem(at: set)
exit(pack.terminationStatus)
