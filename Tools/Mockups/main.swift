import SwiftUI
import AppKit
let out = URL(fileURLWithPath: CommandLine.arguments[1])

/// Чёрный фон превращаем в прозрачность: на чёрном экране картинка останется точно такой же.
@MainActor func save<V: View>(_ v: V, _ w: Double, _ h: Double, _ name: String, _ scale: Double = 3) {
    let r = ImageRenderer(content: ZStack { Color.black; v }.frame(width: w, height: h)); r.scale = scale
    let W = Int(w * scale), H = Int(h * scale)
    var p = [UInt8](repeating: 0, count: W * H * 4)
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let k = CGContext(data: &p, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
    k.draw(r.cgImage!, in: CGRect(x: 0, y: 0, width: W, height: H))
    for i in stride(from: 0, to: p.count, by: 4) { p[i + 3] = max(p[i], p[i + 1], p[i + 2]) }
    let img = CGContext(data: &p, width: W, height: H, bitsPerComponent: 8, bytesPerRow: W * 4, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!.makeImage()!
    try! NSBitmapImageRep(cgImage: img).representation(using: .png, properties: [:])!.write(to: out.appendingPathComponent(name + ".png"))
}

func pill(_ ratio: Double, round: Double = 1) -> Shape2D.Contours {     // ratio: высота к ширине
    let h = ratio, r = h * round, n = 18
    return [[(1 - r, h - r, 0.0), (-1 + r, h - r, 1.0), (-1 + r, -h + r, 2.0), (1 - r, -h + r, 3.0)].flatMap { (x, y, q) in
        (0...n).map { i in let a = (q + Double(i) / Double(n)) * .pi / 2; return CGPoint(x: x + r * cos(a), y: y + r * sin(a)) } }]
}
struct Plate: View {
    let w: Double, h: Double, tint: Tint; var round = 1.0, rx = 0.42, ry = 0.0, depth = 0.075, light = 0.25, halo = 0.5
    var body: some View {
        Canvas { c, s in
            let slab = Slab(shape: pill(h / w, round: round), tint: tint, at: CGPoint(x: s.width / 2, y: s.height / 2), size: w / 2, rx: rx, ry: ry, depth: depth, light: light, fine: 8, shades: 24)
            let world = World([slab], halo: halo)
            drawWorld(c, middle: world, samples: [world], unit: 190)
        }
    }
}
struct Fig: View {
    let world: (CGSize) -> World, unit: Double
    var body: some View { Canvas { c, s in let w = world(s); drawWorld(c, middle: w, samples: [w], unit: unit) } }
}
func thing(_ name: String, _ k: Double, turn: Int = 0, rx: Double = 0.12, ry: Double = 0.38, halo: Double = 0.5, rays: [Tint] = []) -> (CGSize) -> World {
    { s in let o = CGPoint(x: s.width / 2, y: s.height / 2)
        return World(Things.all[name]!.put(o, s.width * k, turn: turn, rx: rx, ry: ry, light: 0.2), halo: halo, rays: rays.isEmpty ? nil : Rays(from: o, length: s.width * 0.95, count: 12, tints: rays, t: 5.3, strength: 0.5)) }
}
struct Lit: View {
    let w: Double, h: Double, tint: Tint
    var body: some View { ZStack {
        Capsule().fill(tint.main).frame(width: w * 0.86, height: h * 0.8).blur(radius: 24).opacity(0.5)
        Plate(w: w, h: h, tint: tint, rx: 0.52, ry: 0.07, depth: 0.10, light: 3.6, halo: 0)
    } }
}
/// Весь экран телефона: лучи уходят до краёв, а не обрываются по рамке картинки.
struct Full: View {
    let k: Double, x: Double, y: Double, world: World      // мир стоит в квадрате 402×402
    var body: some View { Canvas { c, s in
        var c = c; c.translateBy(x: x - 201 * k, y: y - 201 * k); c.scaleBy(x: k, y: k)
        drawWorld(c, middle: world, samples: [world], unit: 402)
    } }
}
func lit(_ name: String, _ rays: [Tint]) -> World {
    let o = CGPoint(x: 201, y: 201)
    return World(Things.all[name]!.put(o, 108, turn: 0, rx: 0.12, ry: 0.38, light: 0.2), halo: 0.5, rays: Rays(from: o, length: 480, count: 12, tints: rays, t: 5.3, strength: 0.55))
}
MainActor.assumeIsolated {
    let o = CGPoint(x: 201, y: 201)
    save(Full(k: 1, x: 201, y: 282, world: Worlds.spark(o, size: 124, reach: 480, glow: 0.8, 5.3)), 402, 874, "full-spark")
    save(Full(k: 0.66, x: 201, y: 168, world: lit("speech", [.blue, .cyan])), 402, 874, "full-speech")
    save(Full(k: 0.72, x: 201, y: 180, world: lit("gift", [.magenta, .violet])), 402, 874, "full-gift")
    save(Full(k: 0.27, x: 201, y: 78, world: Worlds.spark(o, size: 124, reach: 900, glow: 0.6, 5.3)), 402, 874, "full-small")
    for (i, t) in [1.0, 2.2, 3.4, 6.5, 7.7, 8.9].enumerated() { save(Full(k: 0.56, x: 201, y: 172, world: Worlds.heart(CGSize(width: 402, height: 402), t)), 402, 874, "full-heart\(i)") }
}
