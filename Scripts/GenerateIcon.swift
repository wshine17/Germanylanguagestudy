#!/usr/bin/env swift
import AppKit
import CoreGraphics
import Foundation

/// Generates a crisp Apple-style macOS AppIcon.icns for Lernraum using CoreGraphics.
/// Writes standard Apple ICNS PNG chunks directly so packaging stays 100% self-contained and sandbox-safe.

let outputPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "Packaging/AppIcon.icns"
let fm = FileManager.default
let parentDir = (outputPath as NSString).deletingLastPathComponent
if !parentDir.isEmpty {
    try fm.createDirectory(atPath: parentDir, withIntermediateDirectories: true)
}

let icnsEntries: [(code: String, px: Int)] = [
    ("icp4", 16),
    ("icp5", 32),
    ("icp6", 64),
    ("ic07", 128),
    ("ic08", 256),
    ("ic09", 512),
    ("ic10", 1024),
    ("ic11", 32),
    ("ic12", 64),
    ("ic13", 256),
    ("ic14", 512)
]

func renderIcon(size px: Int) -> Data? {
    let s = CGFloat(px)
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: px,
        pixelsHigh: px,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else { return nil }

    NSGraphicsContext.saveGraphicsState()
    guard let nsCtx = NSGraphicsContext(bitmapImageRep: rep) else { return nil }
    NSGraphicsContext.current = nsCtx
    let ctx = nsCtx.cgContext
    ctx.setShouldAntialias(true)
    ctx.setAllowsAntialiasing(true)

    // macOS icon safe inset (~10% padding for Apple HIG optical alignment)
    let inset = s * 0.095
    let rect = CGRect(x: inset, y: inset, width: s - inset * 2, height: s - inset * 2)
    let cornerRadius = rect.width * 0.225

    // Subtle elevation shadow
    ctx.saveGState()
    ctx.setShadow(offset: CGSize(width: 0, height: -s * 0.018), blur: s * 0.045, color: NSColor.black.withAlphaComponent(0.28).cgColor)
    let squircle = NSBezierPath(roundedRect: rect, xRadius: cornerRadius, yRadius: cornerRadius)
    NSColor(calibratedRed: 0.11, green: 0.30, blue: 0.72, alpha: 1.0).setFill()
    squircle.fill()
    ctx.restoreGState()

    // Clip to squircle for gradient & inner specular lighting
    ctx.saveGState()
    squircle.addClip()

    let colorSpace = CGColorSpaceCreateDeviceRGB()
    let gradientColors = [
        NSColor(calibratedRed: 0.17, green: 0.44, blue: 0.90, alpha: 1.0).cgColor,
        NSColor(calibratedRed: 0.09, green: 0.23, blue: 0.56, alpha: 1.0).cgColor
    ] as CFArray
    if let grad = CGGradient(colorsSpace: colorSpace, colors: gradientColors, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(
            grad,
            start: CGPoint(x: rect.midX, y: rect.maxY),
            end: CGPoint(x: rect.midX, y: rect.minY),
            options: []
        )
    }

    // Soft architectural top highlight
    let topSheenColors = [
        NSColor.white.withAlphaComponent(0.20).cgColor,
        NSColor.white.withAlphaComponent(0.0).cgColor
    ] as CFArray
    if let sheen = CGGradient(colorsSpace: colorSpace, colors: topSheenColors, locations: [0.0, 1.0]) {
        ctx.drawRadialGradient(
            sheen,
            startCenter: CGPoint(x: rect.midX, y: rect.maxY),
            startRadius: 0,
            endCenter: CGPoint(x: rect.midX, y: rect.maxY),
            endRadius: rect.width * 0.78,
            options: []
        )
    }

    // Subtle open-book / architectural page panel inside
    let pageInsetX = rect.width * 0.18
    let pageInsetY = rect.height * 0.17
    let pageRect = CGRect(
        x: rect.minX + pageInsetX,
        y: rect.minY + pageInsetY,
        width: rect.width - pageInsetX * 2,
        height: rect.height - pageInsetY * 2
    )
    let pagePath = NSBezierPath(roundedRect: pageRect, xRadius: rect.width * 0.10, yRadius: rect.width * 0.10)
    NSColor.white.withAlphaComponent(0.11).setFill()
    pagePath.fill()
    NSColor.white.withAlphaComponent(0.22).setStroke()
    pagePath.lineWidth = max(1.0, s * 0.004)
    pagePath.stroke()

    // Crisp Serif "L" Monogram (Apple Books / editorial craft)
    let fontSize = rect.width * 0.48
    let font = NSFont(name: "NewYork-Semibold", size: fontSize)
        ?? NSFont(name: "Georgia-Bold", size: fontSize)
        ?? NSFont.systemFont(ofSize: fontSize, weight: .semibold)
    let attrs: [NSAttributedString.Key: Any] = [
        .font: font,
        .foregroundColor: NSColor.white
    ]
    let str = NSAttributedString(string: "L", attributes: attrs)
    let textSize = str.size()
    let textPoint = CGPoint(
        x: rect.midX - textSize.width / 2.0,
        y: rect.midY - textSize.height / 2.0 + rect.height * 0.035
    )
    str.draw(at: textPoint)

    // Subtle German Genus Triad Dots (der blue, die rose, das sage) near bottom of card
    let dotR = rect.width * 0.034
    let dotY = pageRect.minY + pageRect.height * 0.15
    let dotSpacing = rect.width * 0.115
    let triad: [NSColor] = [
        NSColor(calibratedRed: 0.45, green: 0.72, blue: 1.00, alpha: 0.98), // der
        NSColor(calibratedRed: 1.00, green: 0.45, blue: 0.57, alpha: 0.98), // die
        NSColor(calibratedRed: 0.32, green: 0.87, blue: 0.56, alpha: 0.98)  // das
    ]
    for (idx, color) in triad.enumerated() {
        let cx = rect.midX + CGFloat(idx - 1) * dotSpacing
        let dotRect = CGRect(x: cx - dotR, y: dotY - dotR, width: dotR * 2, height: dotR * 2)
        color.setFill()
        NSBezierPath(ovalIn: dotRect).fill()
    }

    // Crisp hairline inner rim
    NSColor.white.withAlphaComponent(0.24).setStroke()
    squircle.lineWidth = max(1.0, s * 0.005)
    squircle.stroke()

    ctx.restoreGState()
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])
}

var cache: [Int: Data] = [:]
var body = Data()

func appendUInt32BE(_ value: UInt32, to data: inout Data) {
    var be = value.bigEndian
    withUnsafeBytes(of: &be) { data.append(contentsOf: $0) }
}

for item in icnsEntries {
    let pngData: Data
    if let existing = cache[item.px] {
        pngData = existing
    } else {
        guard let rendered = renderIcon(size: item.px) else {
            fputs("Failed to render \(item.px)px\n", stderr)
            exit(1)
        }
        cache[item.px] = rendered
        pngData = rendered
    }
    body.append(item.code.data(using: .ascii)!)
    appendUInt32BE(UInt32(8 + pngData.count), to: &body)
    body.append(pngData)
}

var icns = Data("icns".utf8)
appendUInt32BE(UInt32(8 + body.count), to: &icns)
icns.append(body)
try icns.write(to: URL(fileURLWithPath: outputPath), options: [.atomic])
print("Generated \(outputPath) (\(icns.count) bytes)")
