import Foundation

/// 生成 App 图标（1024x1024 PNG，无第三方依赖）。
/// 在 macOS 上以 `swift tools/GenIcon.swift` 运行，输出到 AppIcon.appiconset。
/// 设计：深蓝渐变底 + 白色网关节点图形（三圆一芯 + 连线）。
#if canImport(AppKit)
import AppKit

let size = 1024
let img = NSImage(size: NSSize(width: size, height: size))
img.lockFocus()
guard let ctx = NSGraphicsContext.current?.cgContext else { exit(1) }

// 背景渐变
let colors = [
    NSColor(red: 0.09, green: 0.36, blue: 0.72, alpha: 1).cgColor,
    NSColor(red: 0.05, green: 0.24, blue: 0.55, alpha: 1).cgColor
] as CFArray
let space = CGColorSpaceCreateDeviceRGB()
let grad = CGGradient(colorsSpace: space, colors: colors, locations: [0, 1])!
ctx.drawLinearGradient(grad,
                       start: CGPoint(x: 0, y: size),
                       end: CGPoint(x: size, y: 0),
                       options: [])

// 中心节点
func circle(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ a: CGFloat) {
    ctx.setFillColor(NSColor.white.withAlphaComponent(a).cgColor)
    ctx.fillEllipse(in: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
}
func line(_ a: CGPoint, _ b: CGPoint, _ w: CGFloat) {
    ctx.setStrokeColor(NSColor.white.withAlphaComponent(0.55).cgColor)
    ctx.setLineWidth(w)
    ctx.setLineCap(.round)
    ctx.move(to: a); ctx.addLine(to: b); ctx.strokePath()
}

let c = CGPoint(x: 512, y: 512)
let n1 = CGPoint(x: 512, y: 800)
let n2 = CGPoint(x: 268, y: 300)
let n3 = CGPoint(x: 756, y: 300)

line(c, n1, 26); line(c, n2, 26); line(c, n3, 26)

circle(512, 512, 150, 0.95)
circle(c.x, c.y, 96, 1.0)
circle(n1.x, n1.y, 86, 0.92)
circle(n2.x, n2.y, 86, 0.92)
circle(n3.x, n3.y, 86, 0.92)

// 中心再叠一个内芯，做出"网关"观感
ctx.setFillColor(NSColor(red: 0.09, green: 0.36, blue: 0.72, alpha: 1).cgColor)
ctx.fillEllipse(in: CGRect(x: c.x - 44, y: c.y - 44, width: 88, height: 88))

img.unlockFocus()

guard let tiff = img.tiffRepresentation,
      let rep = NSBitmapImageRep(data: tiff),
      let png = rep.representation(using: .png, properties: [:]) else { exit(1) }

let outDir = CommandLine.arguments.count > 1
    ? CommandLine.arguments[1]
    : "WorkBuddy/Resources/Assets.xcassets/AppIcon.appiconset"
let outPath = outDir + "/icon-1024.png"
try? FileManager.default.createDirectory(atPath: outDir, withIntermediateDirectories: true)
try png.write(to: URL(fileURLWithPath: outPath))
print("icon written: \(outPath) (\(png.count) bytes)")
#else
print("This generator requires macOS (AppKit). Run on the CI runner or a Mac.")
#endif
