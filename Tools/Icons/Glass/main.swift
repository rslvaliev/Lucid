// Искра с лучами проектора, нарисованная стеклом приложения: ./Tools/icon-glass.sh <папка>
import SwiftUI
import AppKit

/// Та же искра, что в нынешней иконке: четыре дуги между острыми концами. `turn` в радианах.
func spark(_ long: Double, _ waist: Double, turn: Double = 0) -> Shape2D.Contours {
    var p: [CGPoint] = []
    for q in 0..<4 {
        let a = Double(q) * .pi / 2, n = 14
        for i in 0..<n {
            let t = Double(i) / Double(n), u = 1 - t
            let x = u * u * long + 2 * u * t * waist, y = 2 * u * t * waist + t * t * long
            let b = a + turn
            p.append(CGPoint(x: x * cos(b) - y * sin(b), y: x * sin(b) + y * cos(b)))
        }
    }
    return [p]
}
let main4 = spark(1, 0.13), echo4 = spark(0.74, 0.25, turn: .pi / 4)

let pearl = Tint(0x3A1C9E, 0xC9B0FF, 0xFFFFFF)      // светлое стекло, как белая искра сейчас
let violet = Tint(0x1B0A66, 0x8F55FF, 0xF0E6FF)
let dusk = Tint(0x14064E, 0x6A38FF, 0xC9B4FF)       // эхо темнее искры

struct Beam { var angle: Double, half: Double, tint: SIMD3<Double> }
struct Look { let name: String, slabs: (Double) -> [Slab], beams: [Beam], from: Double; var rays: ((Double) -> Rays)? = nil, plates: ((Double) -> [Slab])? = nil }

func pair(_ front: Tint, _ back: Tint, rx: Double, ry: Double, rz: Double, up: Double = 0, size: Double = 0.38, depth: Double = 0.19) -> (Double) -> [Slab] {
    { w in
        // Эхо стоит глубже искры, поэтому при повороте чуть уходит вбок.
        let o = CGPoint(x: w / 2, y: w * (0.5 - up)), back3 = w * 0.055
        return [Slab(shape: echo4, tint: back, at: CGPoint(x: o.x - sin(ry) * back3, y: o.y + sin(rx) * back3), size: w * size, rx: rx, ry: ry, rz: rz, depth: depth, light: 0.35, shades: 24),
                Slab(shape: main4, tint: front, at: CGPoint(x: o.x + sin(ry) * back3 * 0.4, y: o.y - sin(rx) * back3 * 0.4), size: w * size, rx: rx, ry: ry, rz: rz, depth: depth, light: 0.1, z: 1, shades: 24)]
    }
}
func rgb(_ h: UInt32) -> SIMD3<Double> { SIMD3(Double(h >> 16 & 255), Double(h >> 8 & 255), Double(h & 255)) / 255 }
func four(_ colors: [UInt32], _ half: Double, turn: Double) -> [Beam] { (0..<4).map { Beam(angle: .pi / 4 + Double($0) * .pi / 2 + turn, half: half, tint: rgb(colors[$0 % colors.count])) } }

/// Луч из того же стекла: клин, который расходится от искры.
func plates(_ tints: [Tint], half: Double, alpha: Double) -> (Double) -> [Slab] {
    { w in (0..<4).map { k in
        let a = .pi / 4 + Double(k) * .pi / 2
        let wedge = [(0.10, -1.0), (1.0, -1.0), (1.0, 1.0), (0.10, 1.0)].map { (r, side) in CGPoint(x: r * cos(a + side * half), y: r * sin(a + side * half)) }
        return Slab(shape: [wedge], tint: tints[k % tints.count], at: CGPoint(x: w / 2, y: w / 2), size: w * 0.95, rx: 0.10, ry: -0.36, rz: 0.03,
                    depth: 0.05, light: 0.3 + Double(k) * 0.5, alpha: alpha, z: -1, shades: 24)
    } }
}
func own(_ tints: [Tint], _ strength: Double, count: Int = 10) -> (Double) -> Rays {
    { w in Rays(from: CGPoint(x: w / 2, y: w / 2), length: w * 0.80, count: count, tints: tints, t: 2, strength: strength) }
}
let front = pair(pearl, violet, rx: 0.10, ry: -0.36, rz: 0.03), bright = pair(.violet, .magenta, rx: 0.10, ry: -0.36, rz: 0.03)

let engine = [
    Look(name: "1-rays", slabs: front, beams: [], from: 0, rays: own([.violet], 0.95)),
    Look(name: "2-plates", slabs: front, beams: [], from: 0, plates: plates([.violet], half: 0.21, alpha: 1)),
    Look(name: "3-both", slabs: front, beams: [], from: 0, rays: own([.violet], 0.9, count: 12), plates: plates([.violet], half: 0.18, alpha: 1)),
    Look(name: "4-colour", slabs: bright, beams: [], from: 0, rays: own([.violet, .magenta, .blue], 0.8, count: 12), plates: plates([.blue, .magenta, .violet, .cyan], half: 0.18, alpha: 1)),
]
/// Те же варианты, но одна искра, без эха за ней.
let solo = engine.map { l in Look(name: l.name, slabs: { Array(l.slabs($0).dropFirst()) }, beams: l.beams, from: l.from, rays: l.rays, plates: l.plates) }
let looks = CommandLine.arguments.count > 2 ? (CommandLine.arguments[2] == "solo" ? solo : engine) : [
    Look(name: "1-violet", slabs: pair(violet, dusk, rx: 0.10, ry: -0.36, rz: 0.03), beams: four([0x8F55FF], 0.30, turn: 0.03), from: 0),
    Look(name: "2-pearl", slabs: pair(pearl, violet, rx: 0.10, ry: -0.36, rz: 0.03), beams: four([0x9A68FF], 0.30, turn: 0.03), from: 0),
    Look(name: "3-colour", slabs: pair(.violet, .magenta, rx: 0.10, ry: -0.36, rz: 0.03), beams: four([0x3F7BFF, 0xFF2BB5, 0x8F55FF, 0xFF2BB5], 0.30, turn: 0.03), from: 0),
    Look(name: "4-beam", slabs: pair(pearl, violet, rx: 0.14, ry: -0.36, rz: 0.03, up: 0.15, size: 0.31), beams: [Beam(angle: .pi / 2 + 0.03, half: 0.50, tint: rgb(0x8F55FF))], from: 0.15),
]

/// Лучи на чёрном, посчитанные по каждому пикселю. Если складывать их из слоёв, округление даёт кольца.
/// Крошечный шум прячет последнюю ступень яркости.
func light(_ look: Look, w: Double, all: Double, scale: Double) -> CGImage {
    let n = Int(all * scale), ox = all / 2, oy = all / 2 - w * look.from, far = w * (look.beams.count == 1 ? 1.25 : 0.98)
    var px = [UInt8](repeating: 255, count: n * n * 4), seed: UInt64 = 7
    func noise() -> Double { seed = seed &* 6364136223846793005 &+ 1442695040888963407; return Double(seed >> 40) / Double(1 << 24) }
    for y in 0..<n { for x in 0..<n {
        let dx = (Double(x) + 0.5) / scale - ox, dy = (Double(y) + 0.5) / scale - oy, d = hypot(dx, dy), a = atan2(dy, dx)
        var sum = (look.beams.first?.tint ?? .zero) * 0.5 * exp(-pow(d / (w * 0.15), 2))
        for b in look.beams {
            let u = remainder(a - b.angle, 2 * .pi) / b.half
            guard abs(u) < 1 else { continue }
            let across = pow(0.5 + 0.5 * cos(u * .pi), 0.85), k = across * pow(max(0, 1 - d / far), 1.05) * 1.15
            let pale = 0.28 * across * max(0, 1 - d / (w * 0.5))               // у самой искры свет почти белый
            sum += (b.tint + (SIMD3(repeating: 1) - b.tint) * pale) * k
        }
        for c in 0..<3 { px[(y * n + x) * 4 + c] = UInt8(min(255, max(0, min(sum[c], 1) * 255 + (sum[c] > 0.002 ? noise() : 0)))) }
    } }
    return CGImage(width: n, height: n, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: n * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                   bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: CGDataProvider(data: Data(px) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
}

/// `w` ширина иконки, холст шире: на часах круг заходит за её край.
struct Art: View {
    let look: Look, w = 256.0, all = 350.0
    var body: some View {
        Canvas { c, _ in
            var c = c
            c.draw(Image(decorative: light(look, w: w, all: all, scale: 4), scale: 4), in: CGRect(x: 0, y: 0, width: all, height: all))
            c.translateBy(x: (all - w) / 2, y: (all - w) / 2)
            let o = CGPoint(x: w / 2, y: w / 2)
            if let r = look.rays { drawWorld(c, middle: World([], rays: r(w)), samples: [World([])], unit: w) }
            if let p = look.plates {
                // Стеклянный луч горит у искры и тает к краю, как настоящий свет.
                var g = c
                g.clipToLayer { m in m.fill(Path(CGRect(x: -w, y: -w, width: 3 * w, height: 3 * w)), with: .radialGradient(Gradient(stops: (0...40).map { i in
                    // Под самой искрой луча нет: сквозь стекло был бы виден его тупой конец.
                    let t = Double(i) / 40, d = t * 0.74, rise = min(max((d - 0.105) / 0.075, 0), 1)
                    return .init(color: .white.opacity(0.95 * rise * rise * (3 - 2 * rise) * pow(1 - max(0, d - 0.16) / 0.58, 1.2)), location: t)
                }), center: o, startRadius: 0, endRadius: w * 0.74)) }
                let world = World(p(w), halo: 0.35)
                g.drawLayer { drawWorld($0, middle: world, samples: [world], unit: w) }
            }
            let world = World(look.slabs(w), halo: 0.5)
            drawWorld(c, middle: world, samples: [world], unit: w)
        }
        .frame(width: all, height: all)
    }
}

MainActor.assumeIsolated {
    let out = URL(fileURLWithPath: CommandLine.arguments[1])
    for l in looks {
        let assets = out.appendingPathComponent("\(l.name).icon/Assets")
        try! FileManager.default.createDirectory(at: assets, withIntermediateDirectories: true)
        let r = ImageRenderer(content: Art(look: l)); r.scale = 4; r.isOpaque = true
        try! NSBitmapImageRep(cgImage: r.cgImage!).representation(using: .png, properties: [:])!.write(to: assets.appendingPathComponent("art.png"))
        let json = """
        {"fill":{"solid":"srgb:0.00000,0.00000,0.00000,1.00000"},"groups":[{"name":"Art","layers":[{"name":"art","image-name":"art.png","glass":false}],
        "shadow":{"kind":"none","opacity":0.5},"specular":false,"translucency":{"enabled":false,"value":0.5}}],"supported-platforms":{"circles":["watchOS"],"squares":["iOS"]}}
        """
        try! json.write(to: assets.deletingLastPathComponent().appendingPathComponent("icon.json"), atomically: true, encoding: .utf8)
    }
}
