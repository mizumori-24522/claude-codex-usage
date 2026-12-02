import SwiftUI

/// Which look the two characters use. The classic sprites stay available, so a new design never
/// costs the old one.
enum CharacterDesign: String, CaseIterable {
    case classic, fresh

    var label: String { self == .classic ? "公式どおり" : "ほっぺ・光つき" }

    /// The design in use, readable from drawing code; kept in sync by `Settings`.
    nonisolated(unsafe) static var current: CharacterDesign = .classic
}

/// Front-facing sprites on a 16 × 10 grid.
/// '#' body, 'o' eye (Claude) or visor (Codex), '*' glowing spark, 'c' cheek.
/// Every design keeps the same anatomy — eyes on rows 2–3, Claude's arms on rows 4–5 at the
/// outer columns, Codex's arms on row 6 and its visor across columns 3–12 — so the typing, waving
/// and blinking code works for all of them.
enum CharacterSprites {
    static let claudeClassic = [
        "..############..", "..############..", "..##o######o##..", "..##o######o##..",
        "################", "################", "..############..", "..############..",
        "...#.#....#.#...", "...#.#....#.#..."
    ]
    static let codexClassic = [
        "..############..", ".##############.", ".##oooooooooo##.", ".##oooooooooo##.",
        ".##oooooooooo##.", ".##############.", "################", "..############..",
        "...##......##...", "...##......##..."
    ]

    /// The new look keeps the official silhouettes untouched and only adds small touches:
    /// rosy cheeks and a tiny glowing spark for Claude, a soft glint on Codex's visor rim.
    static let claudeFresh = [
        "..######**####..", "..############..", "..##o######o##..", "..##o######o##..",
        "####c######c####", "################", "..############..", "..############..",
        "...#.#....#.#...", "...#.#....#.#..."
    ]
    static let codexFresh = [
        "..####**######..", ".##############.", ".##oooooooooo##.", ".##oooooooooo##.",
        ".##oooooooooo##.", ".##############.", "################", "..############..",
        "...##......##...", "...##......##..."
    ]

    static func rows(_ provider: Provider, _ design: CharacterDesign = CharacterDesign.current) -> [String] {
        switch (provider, design) {
        case (.claude, .classic): return claudeClassic
        case (.claude, .fresh): return claudeFresh
        case (.codex, .classic): return codexClassic
        case (.codex, .fresh): return codexFresh
        }
    }

    static let cheek = Color(hex: 0xFF8FA3)
}

/// Soft points of light streaming between a screen and the character while it types, as if the two
/// were trading work. Half travel from the screen to the character, half back again, each on its
/// own gentle arc so the stream looks busy without being noisy.
enum LightParticles {
    static let count = 44

    static func draw(_ context: GraphicsContext, origin: CGPoint, unit: CGFloat, time: TimeInterval,
                     screen: CGPoint, character: CGPoint, color: Color, intensity: Double = 1) {
        func point(_ p: CGPoint) -> CGPoint { CGPoint(x: origin.x + p.x * unit, y: origin.y + p.y * unit) }
        for i in 0..<count {
            let seed = Double(i) * 12.9898
            let jitter = (sin(seed) * 43758.5453).truncatingRemainder(dividingBy: 1)
            let speed = 0.55 + 0.45 * abs(jitter)             // each particle has its own pace
            let t = (time * speed / 1.6 + Double(i) / Double(count)).truncatingRemainder(dividingBy: 1)
            let outbound = i % 2 == 0                          // screen → character, or back
            let (a, b) = outbound ? (screen, character) : (character, screen)
            let lift = (outbound ? -6.0 : -2.5) * (0.5 + 0.5 * abs(jitter))
            let spread = CGFloat(jitter) * 3.2
            let x = a.x + (b.x - a.x) * t
            let y = a.y + (b.y - a.y) * t + lift * sin(.pi * t) + spread * sin(.pi * t)
            let fade = sin(.pi * t) * intensity                // appear, glow, dissolve
            let r = unit * (0.6 + 0.6 * CGFloat(abs(jitter)))
            let c = point(CGPoint(x: x, y: y))
            // Two flat rings of fading light read as a soft glow and cost far less than a gradient.
            let outer = CGRect(x: c.x - r * 2.2, y: c.y - r * 2.2, width: r * 4.4, height: r * 4.4)
            let inner = CGRect(x: c.x - r * 1.2, y: c.y - r * 1.2, width: r * 2.4, height: r * 2.4)
            context.fill(Path(ellipseIn: outer), with: .color(color.opacity(0.16 * fade)))
            context.fill(Path(ellipseIn: inner), with: .color(color.opacity(0.38 * fade)))
            let core = CGRect(x: c.x - r * 0.55, y: c.y - r * 0.55, width: r * 1.1, height: r * 1.1)
            context.fill(Path(ellipseIn: core), with: .color(.white.opacity(0.85 * fade)))
        }
    }
}
