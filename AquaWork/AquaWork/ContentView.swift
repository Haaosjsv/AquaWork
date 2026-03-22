//
//  ContentView.swift
//  AquaWork
//
//  Created by Umar Faruque on 17/03/2026.
//

import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

struct ContentView: View {
    var body: some View {
        AquaWorkRootView()
    }
}

private struct AquaWorkRootView: View {
    enum Screen {
        case welcome
        case pomodoro
    }

    @State private var screen: Screen = .welcome

    var body: some View {
        ZStack {
            switch screen {
            case .welcome:
                WelcomeScreenView(
                    onStartPomodoro: {
                        withAnimation(.easeInOut(duration: 0.35)) { screen = .pomodoro }
                    },
                    onLearnMore: { /* Optional: route to a learn-more page */ }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
            case .pomodoro:
                PomodoroScreen(
                    onHome: {
                        withAnimation(.easeInOut(duration: 0.35)) { screen = .welcome }
                    }
                )
                .transition(.opacity.combined(with: .scale(scale: 0.98)))
            }
        }
        .animation(.easeInOut(duration: 0.35), value: screen)
    }
}

// MARK: - Welcome Screen (Liquid glass + shooting stars)

private enum AquaWorkWebsite {
    /// Netlify supports HTTPS; avoids ATS issues with plain HTTP on device.
    static let url = URL(string: "https://aquawork.netlify.app/")!
}

private struct AnimatedWelcomeBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.aquaBlack,
                    Color(red: 0.06, green: 0.07, blue: 0.09),
                    Color.aquaGrey.opacity(0.92),
                    Color.aquaBlack
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [
                    Color.white.opacity(0.07),
                    Color.white.opacity(0.02),
                    Color.clear
                ],
                center: .topTrailing,
                startRadius: 2,
                endRadius: 380
            )
            .blendMode(.screen)

            RadialGradient(
                colors: [
                    Color.white.opacity(0.05),
                    Color.clear
                ],
                center: UnitPoint(x: 0.2, y: 0.75),
                startRadius: 10,
                endRadius: 280
            )
            .blendMode(.screen)

            ShootingStarsLayer()
                .blendMode(.screen)
                .opacity(0.85)
        }
    }
}

/// Diagonal glowing streaks with soft trails (night sky).
private struct ShootingStarsLayer: View {
    private let starCount = 20

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: false)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                let w = size.width
                let h = size.height
                let maxDim = max(w, h)

                for i in 0..<starCount {
                    let si = Double(i)
                    let period = 4.0 + si.truncatingRemainder(dividingBy: 5)
                    let speed = 0.22 + si.truncatingRemainder(dividingBy: 6) * 0.035
                    let u = (t * speed + si * 0.37).truncatingRemainder(dividingBy: period) / period

                    let nx: CGFloat = -0.78
                    let ny: CGFloat = 0.63
                    let len = hypot(nx, ny)
                    let ux = nx / len
                    let uy = ny / len

                    let startX = CGFloat((si * 53).truncatingRemainder(dividingBy: Double(w + 80))) - 30
                    let startY = CGFloat(-70 - (si * 19).truncatingRemainder(dividingBy: 180))
                    let travel = CGFloat(u) * maxDim * 1.55
                    let hx = startX + ux * travel
                    let hy = startY + uy * travel

                    let trail: CGFloat = 22 + CGFloat(i % 5) * 7
                    let tail = CGPoint(x: hx - ux * trail, y: hy - uy * trail)
                    let head = CGPoint(x: hx, y: hy)

                    var path = Path()
                    path.move(to: tail)
                    path.addLine(to: head)

                    let alpha = 0.10 + (si.truncatingRemainder(dividingBy: 5)) * 0.028
                    let lineW: CGFloat = 1.0 + CGFloat(i % 3) * 0.35

                    ctx.stroke(
                        path,
                        with: .linearGradient(
                            Gradient(colors: [
                                .white.opacity(0),
                                .white.opacity(alpha * 0.45),
                                .white.opacity(alpha)
                            ]),
                            startPoint: tail,
                            endPoint: head
                        ),
                        style: StrokeStyle(lineWidth: lineW, lineCap: .round)
                    )

                    let glow = CGRect(x: head.x - 2, y: head.y - 2, width: 4, height: 4)
                    ctx.fill(Path(ellipseIn: glow), with: .color(.white.opacity(alpha * 1.15)))
                }
            }
            .blur(radius: 0.6)
        }
        .allowsHitTesting(false)
    }
}

private struct WelcomeLiquidGlassButtonStyle: ButtonStyle {
    var isPrimary: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        .white.opacity(isPrimary ? 0.38 : 0.22),
                                        .white.opacity(0.08),
                                        .white.opacity(isPrimary ? 0.18 : 0.12)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(color: .black.opacity(0.45), radius: configuration.isPressed ? 14 : 22, x: 0, y: configuration.isPressed ? 8 : 14)
                    .shadow(color: .white.opacity(isPrimary ? 0.14 : 0.08), radius: configuration.isPressed ? 10 : 16, x: 0, y: 0)
                    .overlay(glossCapsule)
            )
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.32, dampingFraction: 0.78), value: configuration.isPressed)
    }

    private var glossCapsule: some View {
        RoundedRectangle(cornerRadius: 20, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.16),
                        Color.white.opacity(0.05),
                        Color.clear
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .blendMode(.screen)
            .allowsHitTesting(false)
    }
}

private struct WelcomeGlassCTAButton: View {
    var title: String
    var subtitle: String
    var systemImage: String
    var isPrimary: Bool
    var action: () -> Void

    @State private var breathe = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(isPrimary ? 0.12 : 0.08))
                        .overlay(Circle().stroke(Color.white.opacity(0.18), lineWidth: 1))
                        .frame(width: 44, height: 44)
                    Image(systemName: systemImage)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.aquaSoftWhite.opacity(0.95))
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(.headline, design: .default).weight(.semibold))
                        .foregroundStyle(Color.aquaSoftWhite)
                    Text(subtitle)
                        .font(.system(.subheadline, design: .default))
                        .foregroundStyle(Color.aquaSoftWhite.opacity(0.68))
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.aquaSoftWhite.opacity(0.45))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(WelcomeLiquidGlassButtonStyle(isPrimary: isPrimary))
        .scaleEffect(breathe ? 1.012 : 1.0)
        .onAppear {
            withAnimation(.easeInOut(duration: isPrimary ? 2.6 : 3.2).repeatForever(autoreverses: true)) {
                breathe = true
            }
        }
    }
}

struct WelcomeScreenView: View {
    var onStartPomodoro: () -> Void
    var onLearnMore: () -> Void

    @State private var parallaxOffset: CGSize = .zero
    @State private var emblemPulse: Bool = false

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let emblemSize = min(size.width, 420) * 0.36

            ZStack {
                AnimatedWelcomeBackground()
                    .ignoresSafeArea()

                VStack(spacing: 20) {
                    Spacer(minLength: 28)

                    VStack(spacing: 12) {
                        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: false)) { timeline in
                            let t = timeline.date.timeIntervalSinceReferenceDate
                            AquaWorkTitle(time: t)
                        }
                        .accessibilityAddTraits(.isHeader)

                        Text("Focus in calm waves. Work in clean bursts.")
                            .font(.system(.body, design: .default))
                            .foregroundStyle(Color.aquaSoftWhite.opacity(0.72))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .offset(x: parallaxOffset.width * 0.06, y: parallaxOffset.height * 0.04)

                    TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: false)) { timeline in
                        let t = timeline.date.timeIntervalSinceReferenceDate
                        AquaLogo(time: t)
                            .frame(width: emblemSize, height: emblemSize)
                            .scaleEffect(emblemPulse ? 1.04 : 1.0)
                            .offset(x: parallaxOffset.width * 0.14, y: parallaxOffset.height * 0.12)
                            .accessibilityHidden(true)
                    }
                    .frame(height: emblemSize + 16)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                            emblemPulse = true
                        }
                    }

                    VStack(spacing: 14) {
                        WelcomeGlassCTAButton(
                            title: "Start Pomodoro",
                            subtitle: "Begin a calm focus session",
                            systemImage: "timer",
                            isPrimary: true,
                            action: onStartPomodoro
                        )

                        WelcomeGlassCTAButton(
                            title: "Learn More",
                            subtitle: "Visit AquaWork online",
                            systemImage: "sparkles",
                            isPrimary: false,
                            action: {
                                openAquaWorkWebsite()
                                onLearnMore()
                            }
                        )
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .offset(x: parallaxOffset.width * 0.08, y: parallaxOffset.height * 0.06)

                    Spacer(minLength: 32)
                }
                .frame(maxWidth: min(size.width, 520))
                .frame(maxWidth: .infinity)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { v in
                        let center = CGPoint(x: size.width / 2.0, y: size.height / 2.0)
                        let dx = (v.location.x - center.x) / max(size.width, 1)
                        let dy = (v.location.y - center.y) / max(size.height, 1)
                        let target = CGSize(width: dx * 200, height: dy * 200)
                        withAnimation(.interactiveSpring(response: 0.28, dampingFraction: 0.82, blendDuration: 0.2)) {
                            parallaxOffset = target
                        }
                    }
                    .onEnded { _ in
                        withAnimation(.spring(response: 0.72, dampingFraction: 0.82)) {
                            parallaxOffset = .zero
                        }
                    }
            )
        }
    }

    private func openAquaWorkWebsite() {
        #if canImport(UIKit)
        UIApplication.shared.open(AquaWorkWebsite.url, options: [:], completionHandler: nil)
        #endif
    }
}

// MARK: - AquaLogo

struct AquaLogo: View {
    var time: TimeInterval
    var mode: Mode = .welcome

    enum Mode {
        case welcome
        case timer
    }

    var body: some View {
        let bobStrength: Double = (mode == .welcome) ? 9 : 2.4
        let swayStrength: Double = (mode == .welcome) ? 2.5 : 0.9

        let bob = sin(time * 1.35) * bobStrength
        let sway = sin(time * 0.85) * swayStrength
        let glowPulse = (sin(time * 1.0) * 0.5 + 0.5)

        return mainView(bob: bob, sway: sway, glowPulse: glowPulse)
    }

    @ViewBuilder
    private func mainView(bob: Double, sway: Double, glowPulse: Double) -> some View {
        ZStack {
            backgroundLayer

            glassLayer(glowPulse: glowPulse)

            if mode == .welcome {
                PomodoroGlyph()
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color.aquaBlack.opacity(0.78),
                                Color.aquaBlack.opacity(0.92)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .opacity(0.95)
                    .scaleEffect(0.78)
            }
        }
        .rotation3DEffect(.degrees(sway), axis: (x: 0.0, y: 1.0, z: 0.0))
        .offset(y: bob)
        .compositingGroup()
        .overlay { glowOverlay1(glowPulse: glowPulse) }
        .overlay { glowOverlay2(glowPulse: glowPulse) }
    }

    private var backgroundLayer: some View {
        DropletShape()
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.10),
                        Color.white.opacity(0.04),
                        Color.white.opacity(0.02),
                        Color.clear
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .blur(radius: 0.2)
            .background(.ultraThinMaterial)
    }

    private func glassLayer(glowPulse: Double) -> some View {
        DropletShape()
            .fill(
                LinearGradient(
                    colors: [
                        Color.aquaSoftWhite.opacity(0.95),
                        Color.white.opacity(0.40),
                        Color.white.opacity(0.14),
                        Color.aquaSoftWhite.opacity(0.18)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .background(.ultraThinMaterial)
            .overlay(
                DropletShape()
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.80),
                                Color.white.opacity(0.12),
                                Color.white.opacity(0.05),
                                Color.white.opacity(0.40)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.2
                    )
            )
            .overlay(
                DropletShape()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.55),
                                Color.white.opacity(0.12),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .mask(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .rotationEffect(.degrees(-18))
                            .offset(x: -10, y: -10)
                            .scaleEffect(x: 0.55, y: 1.2)
                    )
                    .opacity(0.35)
            )
            .shadow(color: Color.white.opacity(0.14), radius: 22, x: 0, y: 10)
            .shadow(color: Color.white.opacity(0.12 + glowPulse * 0.12), radius: 18, x: 0, y: 0)
    }

    private func glowOverlay1(glowPulse: Double) -> some View {
        DropletShape()
            .stroke(Color.white.opacity(0.12 + glowPulse * 0.10), lineWidth: 8)
            .blur(radius: 10)
            .blendMode(.screen)
    }

    private func glowOverlay2(glowPulse: Double) -> some View {
        DropletShape()
            .stroke(Color.white.opacity(0.08 + glowPulse * 0.06), lineWidth: 16)
            .blur(radius: 18)
            .blendMode(.screen)
    }
}

// MARK: - Droplet Shape

struct DropletShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let x = rect.minX
        let y = rect.minY

        var p = Path()
        p.move(to: CGPoint(x: x + w * 0.50, y: y + h * 0.03))

        p.addCurve(
            to: CGPoint(x: x + w * 0.93, y: y + h * 0.58),
            control1: CGPoint(x: x + w * 0.74, y: y + h * 0.09),
            control2: CGPoint(x: x + w * 0.96, y: y + h * 0.30)
        )

        p.addCurve(
            to: CGPoint(x: x + w * 0.50, y: y + h * 0.98),
            control1: CGPoint(x: x + w * 0.89, y: y + h * 0.86),
            control2: CGPoint(x: x + w * 0.70, y: y + h * 0.98)
        )

        p.addCurve(
            to: CGPoint(x: x + w * 0.07, y: y + h * 0.58),
            control1: CGPoint(x: x + w * 0.30, y: y + h * 0.98),
            control2: CGPoint(x: x + w * 0.11, y: y + h * 0.86)
        )

        p.addCurve(
            to: CGPoint(x: x + w * 0.50, y: y + h * 0.03),
            control1: CGPoint(x: x + w * 0.04, y: y + h * 0.30),
            control2: CGPoint(x: x + w * 0.26, y: y + h * 0.09)
        )

        p.closeSubpath()
        return p
    }
}

// MARK: - Pomodoro Glyph

struct PomodoroGlyph: View {
    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            let r = s * 0.32
            let c = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2 + s * 0.06)

            Canvas { ctx, _ in
                let body = Path(ellipseIn: CGRect(x: c.x - r, y: c.y - r, width: r * 2, height: r * 2))
                ctx.fill(body, with: .color(.black.opacity(0.25)))

                var stem = Path()
                stem.move(to: CGPoint(x: c.x, y: c.y - r - s * 0.06))
                stem.addCurve(
                    to: CGPoint(x: c.x + s * 0.10, y: c.y - r + s * 0.04),
                    control1: CGPoint(x: c.x + s * 0.02, y: c.y - r - s * 0.02),
                    control2: CGPoint(x: c.x + s * 0.12, y: c.y - r - s * 0.01)
                )
                stem.addCurve(
                    to: CGPoint(x: c.x - s * 0.10, y: c.y - r + s * 0.04),
                    control1: CGPoint(x: c.x + s * 0.04, y: c.y - r + s * 0.08),
                    control2: CGPoint(x: c.x - s * 0.08, y: c.y - r + s * 0.08)
                )
                stem.closeSubpath()
                ctx.fill(stem, with: .color(.black.opacity(0.22)))

                var tick = Path()
                tick.move(to: CGPoint(x: c.x, y: c.y))
                tick.addLine(to: CGPoint(x: c.x, y: c.y - r * 0.70))
                ctx.stroke(tick, with: .color(.black.opacity(0.25)), lineWidth: max(1, s * 0.02))
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityHidden(true)
    }
}

// MARK: - AquaWorkTitle

struct AquaWorkTitle: View {
    var time: TimeInterval
    private let text = "AquaWork"

    var body: some View {
        let base = Text(text)
            .font(.system(size: 52, weight: .black, design: .rounded))

        ZStack {
            base
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.95),
                            Color.white.opacity(0.70),
                            Color.white.opacity(0.92)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: .white.opacity(0.16), radius: 16, x: 0, y: 6)
                .shadow(color: .white.opacity(0.12), radius: 28, x: 0, y: 0)

            HStack(spacing: 0) {
                ForEach(Array(text.enumerated()), id: \.offset) { (idx, ch) in
                    let phase = time * 2.2 + Double(idx) * 0.55
                    let y = sin(phase) * (ch == " " ? 0 : 6.5)

                    Text(String(ch))
                        .font(.system(size: 52, weight: .black, design: .rounded))
                        .foregroundStyle(Color.aquaSoftWhite)
                        .offset(y: y)
                }
            }
            .accessibilityHidden(true)
        }
        .overlay {
            ShimmerBand(time: time)
                .mask(base)
                .blendMode(.screen)
                .allowsHitTesting(false)
        }
        .accessibilityLabel(Text(text))
        .accessibilityAddTraits(.isHeader)
        .padding(.horizontal, 12)
    }
}

private struct ShimmerBand: View {
    var time: TimeInterval
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let x = (CGFloat((time * 0.14).truncatingRemainder(dividingBy: 1.0)) * (w * 1.8)) - (w * 0.9)

            LinearGradient(
                colors: [
                    .clear,
                    Color.white.opacity(0.10),
                    Color.white.opacity(0.34),
                    Color.white.opacity(0.10),
                    .clear
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(width: w * 0.42)
            .rotationEffect(.degrees(-18))
            .offset(x: x, y: 0)
        }
    }
}

// MARK: - Edge Glints

struct EdgeGlints: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: false)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { ctx, size in
                let rect = CGRect(origin: .zero, size: size)

                let edgeBloom = Path(roundedRect: rect.insetBy(dx: 10, dy: 10), cornerRadius: 34)
                ctx.stroke(edgeBloom, with: .color(.white.opacity(0.035)), lineWidth: 22)

                let phases: [CGFloat] = [0.0, 0.33, 0.66]
                for (i, p) in phases.enumerated() {
                    let prog = CGFloat((t * 0.065 + Double(p)).truncatingRemainder(dividingBy: 1.0))
                    let along = prog * (rect.width + rect.height)

                    let intensity = 0.10 + 0.06 * sin(CGFloat(t) * 0.9 + CGFloat(i) * 1.7)
                    let stroke = StrokeStyle(lineWidth: 2.0, lineCap: .round)

                    let topX = clamp(along, 0, rect.width)
                    var top = Path()
                    top.move(to: CGPoint(x: topX - 90, y: rect.minY + 34))
                    top.addLine(to: CGPoint(x: topX + 90, y: rect.minY + 34))
                    ctx.stroke(top, with: .linearGradient(
                        Gradient(colors: [.clear, .white.opacity(intensity), .clear]),
                        startPoint: CGPoint(x: topX - 90, y: rect.minY + 34),
                        endPoint: CGPoint(x: topX + 90, y: rect.minY + 34)
                    ), style: stroke)

                    let rightY = clamp(along - rect.width, 0, rect.height)
                    var right = Path()
                    right.move(to: CGPoint(x: rect.maxX - 34, y: rightY - 90))
                    right.addLine(to: CGPoint(x: rect.maxX - 34, y: rightY + 90))
                    ctx.stroke(right, with: .linearGradient(
                        Gradient(colors: [.clear, .white.opacity(intensity * 0.9), .clear]),
                        startPoint: CGPoint(x: rect.maxX - 34, y: rightY - 90),
                        endPoint: CGPoint(x: rect.maxX - 34, y: rightY + 90)
                    ), style: stroke)

                    let bottomX = clamp(along - rect.width - rect.height, 0, rect.width)
                    var bottom = Path()
                    bottom.move(to: CGPoint(x: rect.maxX - bottomX - 90, y: rect.maxY - 34))
                    bottom.addLine(to: CGPoint(x: rect.maxX - bottomX + 90, y: rect.maxY - 34))
                    ctx.stroke(bottom, with: .linearGradient(
                        Gradient(colors: [.clear, .white.opacity(intensity * 0.75), .clear]),
                        startPoint: CGPoint(x: rect.maxX - bottomX - 90, y: rect.maxY - 34),
                        endPoint: CGPoint(x: rect.maxX - bottomX + 90, y: rect.maxY - 34)
                    ), style: stroke)
                }
            }
        }
    }
}

// MARK: - Glass Buttons

struct GlassActionButton: View {
    enum Role {
        case primary
        case secondary
    }

    var title: String
    var subtitle: String
    var systemImage: String
    var role: Role
    var action: () -> Void

    @State private var rippleSeed: Int = 0
    @State private var ripplePoint: CGPoint = .zero
    @State private var isPressed: Bool = false

    var body: some View {
        Button {
            rippleSeed += 1
            action()
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(role == .primary ? 0.10 : 0.07))
                        .overlay {
                            Circle()
                                .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
                        }
                        .frame(width: 42, height: 42)

                    Image(systemName: systemImage)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.aquaSoftWhite.opacity(0.92))
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(Color.aquaSoftWhite)
                    Text(subtitle)
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(Color.aquaSoftWhite.opacity(0.72))
                }

                Spacer(minLength: 12)

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.aquaSoftWhite.opacity(0.55))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(GlassPressStyle(isPressed: $isPressed))
        .background {
            GeometryReader { geo in
                let rect = geo.frame(in: .local)
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(glassFill)
                    .overlay {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(glassStroke, lineWidth: 1)
                    }
                    .shadow(color: Color.black.opacity(0.55), radius: 22, x: 0, y: 14)
                    .shadow(color: Color.white.opacity(role == .primary ? 0.10 : 0.07), radius: 14, x: 0, y: 0)
                    .overlay {
                        RippleEffect(seed: rippleSeed, origin: ripplePoint)
                            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                            .allowsHitTesting(false)
                    }
                    .overlay {
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.18),
                                Color.white.opacity(0.06),
                                .clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .opacity(0.55)
                        .allowsHitTesting(false)
                    }
                    .onChange(of: isPressed) { _, newValue in
                        if newValue {
                            ripplePoint = CGPoint(x: rect.midX, y: rect.midY)
                            rippleSeed += 1
                        }
                    }
                    .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { v in ripplePoint = v.location }
                    )
            }
        }
        .accessibilityLabel(Text(title))
        .accessibilityHint(Text(subtitle))
    }

    private var glassFill: LinearGradient {
        LinearGradient(
            colors: [
                Color.white.opacity(role == .primary ? 0.12 : 0.10),
                Color.white.opacity(role == .primary ? 0.08 : 0.06),
                Color.white.opacity(0.04)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    private var glassStroke: LinearGradient {
        LinearGradient(
            colors: [
                Color.white.opacity(role == .primary ? 0.22 : 0.18),
                Color.white.opacity(0.06),
                Color.white.opacity(role == .primary ? 0.16 : 0.12)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

struct GlassPressStyle: ButtonStyle {
    @Binding var isPressed: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .overlay {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(configuration.isPressed ? 0.20 : 0.12), lineWidth: configuration.isPressed ? 1.2 : 1.0)
                    .opacity(0.9)
            }
            .brightness(configuration.isPressed ? 0.02 : 0.0)
            .animation(.spring(response: 0.32, dampingFraction: 0.75, blendDuration: 0.2), value: configuration.isPressed)
            .onChange(of: configuration.isPressed) { _, newValue in
                isPressed = newValue
            }
    }
}

private struct RippleEffect: View {
    var seed: Int
    var origin: CGPoint

    @State private var animate: Bool = false

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            let maxR = hypot(size.width, size.height) * 0.6

            Canvas { ctx, _ in
                guard animate else { return }
                let center = origin
                let alpha: CGFloat = 0.22

                let ring = Path(ellipseIn: CGRect(x: center.x - maxR, y: center.y - maxR, width: maxR * 2, height: maxR * 2))
                ctx.stroke(ring, with: .color(.white.opacity(alpha * 0.55)), lineWidth: 2.0)
                ctx.fill(ring, with: .radialGradient(
                    Gradient(colors: [
                        .white.opacity(alpha),
                        .white.opacity(alpha * 0.12),
                        .clear
                    ]),
                    center: center,
                    startRadius: 0,
                    endRadius: maxR
                ))
            }
            .opacity(animate ? 1 : 0)
            .onChange(of: seed) { _, _ in
                animate = false
                DispatchQueue.main.async {
                    withAnimation(.easeOut(duration: 0.55)) {
                        animate = true
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.58) {
                        animate = false
                    }
                }
            }
        }
        .allowsHitTesting(false)
        .blendMode(.screen)
    }
}

// MARK: - Pomodoro Screen

struct PomodoroScreen: View {
    var onHome: () -> Void

    @State private var isRunning: Bool = false
    @State private var isBreakMode: Bool = false

    // Slider-controlled durations (1 min...24 hr).
    @State private var focusDurationSeconds: Double = 25 * 60
    @State private var breakDurationSeconds: Double = 5 * 60

    // Countdown.
    @State private var remainingSeconds: Int = 25 * 60
    @State private var tickTimer: Timer?
    @State private var endDate: Date?

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.nightBlue, Color.aquaBlack, Color.aquaBlack.opacity(0.96)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            EdgeGlints()
                .opacity(0.55)
                .blendMode(.screen)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                topBar

                Spacer(minLength: 10)

                VStack(spacing: 10) {
                    Text(isBreakMode ? "Break Time" : "Focus Time")
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(Color.aquaSoftWhite.opacity(0.85))
                        .accessibilityLabel(isBreakMode ? "Break Time" : "Focus Time")

                    timerDroplet
                }

                durationSliders

                controlButtons
                    .padding(.top, 6)
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 16)
        }
        .onDisappear { pauseTimer() }
        .onChange(of: focusDurationSeconds) { _, newValue in
            guard !isRunning, !isBreakMode else { return }
            remainingSeconds = Int(newValue)
        }
        .onChange(of: breakDurationSeconds) { _, newValue in
            guard !isRunning, isBreakMode else { return }
            remainingSeconds = Int(newValue)
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            GlassButton(
                variant: .home,
                label: GlassButtonLabel(
                    icon: "house.fill",
                    title: "Back Home",
                    subtitle: "Return to welcome"
                )
            ) {
                pauseTimer()
                onHome()
            }

            Spacer(minLength: 0)
        }
    }

    private var timerDroplet: some View {
        GeometryReader { geo in
            let size = min(geo.size.width, geo.size.height)
            TimelineView(.animation(minimumInterval: 1.0 / 60.0, paused: false)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let pulse = isRunning ? (0.98 + 0.02 * (sin(t * 3.2) * 0.5 + 0.5)) : 1.0
                let close = isRunning ? 1.08 : 1.0
                let scale = close * pulse

                ZStack {
                    TimerHalo(pulse: isRunning ? (sin(t * 2.2) * 0.5 + 0.5) : 0)

                    AquaLogo(time: t, mode: .timer)
                        .frame(width: size * 0.78, height: size * 0.78)
                        .scaleEffect(scale)
                        .shadow(color: .white.opacity(isRunning ? 0.18 : 0.10), radius: isRunning ? 44 : 30, x: 0, y: isRunning ? 22 : 14)
                        .animation(.spring(response: 0.45, dampingFraction: 0.76), value: isRunning)

                    TimerDigitsView(
                        seconds: remainingSeconds,
                        time: t,
                        isRunning: isRunning
                    )
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .accessibilityHidden(true)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(height: 240)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Pomodoro timer. Remaining time \(formatTime(remainingSeconds)).")
    }

    private var durationSliders: some View {
        VStack(spacing: 12) {
            GlassTimeSlider(
                title: "Focus",
                seconds: $focusDurationSeconds,
                range: 60...Int(24 * 60 * 60),
                disabled: isRunning
            ) { seconds in
                formattedDuration(seconds: seconds)
            }

            GlassTimeSlider(
                title: "Break",
                seconds: $breakDurationSeconds,
                range: 60...Int(24 * 60 * 60),
                disabled: isRunning
            ) { seconds in
                formattedDuration(seconds: seconds)
            }
        }
        .padding(.top, 2)
    }

    private var controlButtons: some View {
        VStack(spacing: 12) {
            ButtonRow(
                primaryAction: {
                    if isRunning {
                        pauseTimer()
                    } else {
                        startTimer()
                    }
                },
                primaryLabel: GlassButtonLabel(
                    icon: isRunning ? "pause.fill" : "play.fill",
                    title: isRunning ? "Pause" : "Start Pomodoro",
                    subtitle: isBreakMode ? "Break countdown" : "Focus countdown"
                ),
                secondaryAction: {
                    toggleBreakMode()
                },
                secondaryLabel: GlassButtonLabel(
                    icon: isBreakMode ? "leaf.fill" : "cloud.sun.fill",
                    title: "Break",
                    subtitle: "Switch mode"
                )
            )
        }
    }

    // MARK: Timer Logic (scheduled via Timer.scheduledTimer)

    private func startTimer() {
        guard !isRunning else { return }

        let duration = Int(currentModeDurationSeconds())
        if remainingSeconds <= 0 { remainingSeconds = duration }

        isRunning = true

        let target = Date().addingTimeInterval(TimeInterval(remainingSeconds))
        endDate = target

        tickTimer?.invalidate()
        tickTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            let nowRemaining = Int(max(0, target.timeIntervalSinceNow.rounded(.down)))
            DispatchQueue.main.async {
                remainingSeconds = nowRemaining

                if nowRemaining <= 0 {
                    // Auto-switch modes when we hit zero.
                    toggleBreakMode()
                }
            }
        }
    }

    private func pauseTimer() {
        isRunning = false
        tickTimer?.invalidate()
        tickTimer = nil
        endDate = nil
    }

    private func resetTimer() {
        pauseTimer()
        remainingSeconds = Int(currentModeDurationSeconds())
    }

    private func toggleBreakMode() {
        let wasRunning = isRunning

        pauseTimer()
        isBreakMode.toggle()
        remainingSeconds = Int(currentModeDurationSeconds())

        if wasRunning {
            // Continue seamlessly after mode switch.
            startTimer()
        }
    }

    private func currentModeDurationSeconds() -> Double {
        isBreakMode ? breakDurationSeconds : focusDurationSeconds
    }

    private func formattedDuration(seconds: Double) -> String {
        let total = Int(seconds)
        let minutes = total / 60
        if minutes < 60 {
            return "\(minutes) min"
        }
        let hours = minutes / 60
        let remMinutes = minutes % 60
        return remMinutes == 0 ? "\(hours) hr" : "\(hours) hr \(remMinutes) min"
    }

    private func formatTime(_ seconds: Int) -> String {
        let s = max(0, seconds)
        if s < 3600 {
            let mm = s / 60
            let ss = s % 60
            return String(format: "%02d:%02d", mm, ss)
        } else {
            let hh = s / 3600
            let rem = s % 3600
            let mm = rem / 60
            let ss = rem % 60
            return String(format: "%02d:%02d:%02d", hh, mm, ss)
        }
    }
}

private struct TimerDigitsView: View {
    let seconds: Int
    let time: TimeInterval
    let isRunning: Bool

    var body: some View {
        let text = format(seconds: seconds)
        let chars = Array(text)

        HStack(spacing: 0) {
            ForEach(Array(chars.enumerated()), id: \.offset) { index, ch in
                Text(String(ch))
                    .font(.system(size: 42, weight: .black, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color.aquaSoftWhite.opacity(0.98),
                                Color.white.opacity(0.78),
                                Color.aquaSoftWhite.opacity(0.90)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: .white.opacity(isRunning ? 0.18 : 0.12), radius: 14, x: 0, y: 6)
                    .offset(y: waveOffset(for: index, running: isRunning, time: time, ch: ch))
            }
        }
        .accessibilityLabel("Time remaining \(format(seconds: seconds)).")
        .accessibilityAddTraits(.updatesFrequently)
    }

    private func waveOffset(for index: Int, running: Bool, time: TimeInterval, ch: Character) -> CGFloat {
        guard running else { return 0 }
        if ch == ":" { return 0 }
        let phase = time * 2.1 + Double(index) * 0.55
        return CGFloat(sin(phase)) * 1.4
    }

    private func format(seconds: Int) -> String {
        let s = max(0, seconds)
        if s < 3600 {
            let mm = s / 60
            let ss = s % 60
            return String(format: "%02d:%02d", mm, ss)
        } else {
            let hh = s / 3600
            let rem = s % 3600
            let mm = rem / 60
            let ss = rem % 60
            return String(format: "%02d:%02d:%02d", hh, mm, ss)
        }
    }
}

private struct TimerHalo: View {
    var pulse: Double // 0...1-ish

    var body: some View {
        Circle()
            .fill(Color.white.opacity(0.10))
            .frame(width: 170, height: 170)
            .blur(radius: 22)
            .opacity(0.18 + pulse * 0.22)
            .overlay(
                Circle()
                    .stroke(Color.white.opacity(0.12 + pulse * 0.18), lineWidth: 1.5)
                    .blur(radius: 2)
            )
            .allowsHitTesting(false)
    }
}

// MARK: - Glass Controls

struct GlassButtonLabel: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.aquaSoftWhite.opacity(0.92))
                .frame(width: 38, height: 38)
                .background(Circle().fill(Color.white.opacity(0.08)))
                .overlay(Circle().stroke(Color.white.opacity(0.14), lineWidth: 1))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(.headline, design: .rounded).weight(.bold))
                    .foregroundStyle(Color.aquaSoftWhite)
                Text(subtitle)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(Color.aquaSoftWhite.opacity(0.72))
            }

            Spacer(minLength: 0)
        }
    }
}

private struct GlassButton: View {
    enum Variant {
        case primary
        case breakMode
        case home
        case subtle
    }

    var variant: Variant
    var label: GlassButtonLabel
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            label
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(LiquidGlassButtonStyle(variant: variant))
        .accessibilityLabel(Text(label.title))
    }
}

private struct LiquidGlassButtonStyle: ButtonStyle {
    var variant: GlassButton.Variant

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(strokeGradient, lineWidth: 1.1)
                    )
                    .shadow(color: shadowColor, radius: configuration.isPressed ? 18 : 24, x: 0, y: configuration.isPressed ? 10 : 14)
                    .overlay(glossOverlay)
            )
            .scaleEffect(configuration.isPressed ? 0.985 : 1.0)
            .opacity(configuration.isPressed ? 0.92 : 1.0)
            .animation(.spring(response: 0.30, dampingFraction: 0.78, blendDuration: 0.2), value: configuration.isPressed)
    }

    private var strokeGradient: LinearGradient {
        switch variant {
        case .primary:
            return LinearGradient(colors: [.white.opacity(0.30), .white.opacity(0.10)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .breakMode:
            return LinearGradient(colors: [.white.opacity(0.24), .white.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .home:
            return LinearGradient(colors: [.white.opacity(0.22), .white.opacity(0.08)], startPoint: .topLeading, endPoint: .bottomTrailing)
        case .subtle:
            return LinearGradient(colors: [.white.opacity(0.16), .white.opacity(0.06)], startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }

    private var shadowColor: Color {
        switch variant {
        case .primary:
            return Color.white.opacity(0.14)
        case .breakMode:
            return Color.white.opacity(0.10)
        case .home:
            return Color.white.opacity(0.09)
        case .subtle:
            return Color.white.opacity(0.06)
        }
    }

    private var glossOverlay: some View {
        RoundedRectangle(cornerRadius: 18, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.18),
                        Color.white.opacity(0.06),
                        .clear
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .blendMode(.screen)
            .opacity(0.8)
    }
}

private struct ButtonRow: View {
    var primaryAction: () -> Void
    var primaryLabel: GlassButtonLabel
    var secondaryAction: () -> Void
    var secondaryLabel: GlassButtonLabel

    var body: some View {
        VStack(spacing: 12) {
            GlassButton(variant: .primary, label: primaryLabel, action: primaryAction)

            GlassButton(variant: .breakMode, label: secondaryLabel, action: secondaryAction)
        }
    }
}

private struct GlassTimeSlider: View {
    let title: String
    @Binding var seconds: Double
    let range: ClosedRange<Int>
    let disabled: Bool
    let valueText: (Double) -> String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("\(title): \(valueText(seconds))")
                .font(.system(.subheadline, design: .rounded).weight(.bold))
                .foregroundStyle(Color.aquaSoftWhite.opacity(0.85))
                .accessibilityLabel("\(title) duration \(valueText(seconds))")

            GeometryReader { geo in
                let w = geo.size.width
                let minValue = Double(range.lowerBound)
                let maxValue = Double(range.upperBound)
                let clamped = Swift.min(Swift.max(seconds, minValue), maxValue)
                let ratio = CGFloat((clamped - minValue) / (maxValue - minValue))

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.06))
                        .frame(height: 8)

                    Capsule()
                        .fill(Color.white.opacity(0.18))
                        .frame(width: w * ratio, height: 8)
                }
                .overlay(
                    Capsule()
                        .stroke(Color.white.opacity(0.10), lineWidth: 1)
                )
                .allowsHitTesting(false)

                Slider(
                    value: $seconds,
                    in: Double(range.lowerBound)...Double(range.upperBound),
                    step: 60
                )
                .tint(Color.aquaSoftWhite.opacity(0.75))
                .disabled(disabled)
                .frame(height: 30)
                .opacity(disabled ? 0.55 : 1)
            }
            .frame(height: 34)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                )
        )
        .shadow(color: .black.opacity(0.35), radius: 16, x: 0, y: 10)
    }
}

// MARK: - Color helpers

extension Color {
    static let nightBlue = Color(red: 0x06 / 255.0, green: 0x10 / 255.0, blue: 0x1E / 255.0) // pre-sunrise dark blue
    static let aquaGrey = Color(red: 0x10 / 255.0, green: 0x14 / 255.0, blue: 0x18 / 255.0)   // #101418
    static let aquaBlack = Color(red: 0x07 / 255.0, green: 0x09 / 255.0, blue: 0x0B / 255.0) // #07090B
    static let aquaSoftWhite = Color(red: 0xF3 / 255.0, green: 0xF6 / 255.0, blue: 0xFF / 255.0)
}

private func clamp(_ v: CGFloat, _ lo: CGFloat, _ hi: CGFloat) -> CGFloat {
    min(max(v, lo), hi)
}

#Preview {
    ContentView()
}

#Preview("Welcome") {
    WelcomeScreenView(
        onStartPomodoro: {},
        onLearnMore: {}
    )
}

// MARK: - Floating Avocado Logo

struct FloatingAvocadoLogo: View {
    @State private var bob: Bool = false
    @State private var sway: Bool = false

    var body: some View {
        ZStack {
            Color.clear

            AvocadoShape()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(red: 0.75, green: 0.93, blue: 0.55),
                            Color(red: 0.45, green: 0.75, blue: 0.36),
                            Color(red: 0.24, green: 0.50, blue: 0.22)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay {
                    AvocadoShape()
                        .stroke(Color.white.opacity(0.30), lineWidth: 1.1)
                }
                .overlay {
                    // Subtle liquid-glass highlight.
                    AvocadoShape()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.33),
                                    Color.white.opacity(0.12),
                                    .clear
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .mask(
                            AvocadoShape()
                                .scale(0.92)
                                .offset(x: -8, y: -12)
                        )
                }
                .overlay {
                    // Soft glow edge to enhance floating glass feel.
                    AvocadoShape()
                        .stroke(Color.white.opacity(0.14), lineWidth: 8)
                        .blur(radius: 8)
                        .blendMode(.screen)
                }
                .shadow(color: Color.black.opacity(0.24), radius: 16, x: 0, y: 12)
                .shadow(color: Color.white.opacity(0.12), radius: 10, x: 0, y: 0)
                .offset(y: bob ? -9 : 9)
                .rotationEffect(.degrees(sway ? 3.0 : -3.0))
                .animation(.easeInOut(duration: 3.6).repeatForever(autoreverses: true), value: bob)
                .animation(.easeInOut(duration: 4.8).repeatForever(autoreverses: true), value: sway)
        }
        .onAppear {
            bob = true
            sway = true
        }
        .background(Color.clear)
        .compositingGroup()
        .accessibilityLabel("Floating avocado logo")
        .accessibilityHidden(true)
    }
}

struct AvocadoShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let x = rect.minX
        let y = rect.minY

        var p = Path()
        p.move(to: CGPoint(x: x + w * 0.50, y: y + h * 0.06))

        p.addCurve(
            to: CGPoint(x: x + w * 0.86, y: y + h * 0.40),
            control1: CGPoint(x: x + w * 0.70, y: y + h * 0.04),
            control2: CGPoint(x: x + w * 0.89, y: y + h * 0.22)
        )

        p.addCurve(
            to: CGPoint(x: x + w * 0.50, y: y + h * 0.96),
            control1: CGPoint(x: x + w * 0.92, y: y + h * 0.73),
            control2: CGPoint(x: x + w * 0.73, y: y + h * 0.98)
        )

        p.addCurve(
            to: CGPoint(x: x + w * 0.14, y: y + h * 0.40),
            control1: CGPoint(x: x + w * 0.27, y: y + h * 0.98),
            control2: CGPoint(x: x + w * 0.08, y: y + h * 0.73)
        )

        p.addCurve(
            to: CGPoint(x: x + w * 0.50, y: y + h * 0.06),
            control1: CGPoint(x: x + w * 0.11, y: y + h * 0.22),
            control2: CGPoint(x: x + w * 0.30, y: y + h * 0.04)
        )

        p.closeSubpath()
        return p
    }
}

#Preview("Floating Avocado Logo") {
    ZStack {
        LinearGradient(
            colors: [Color.black, Color(red: 0.06, green: 0.09, blue: 0.14)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()

        FloatingAvocadoLogo()
            .frame(width: 210, height: 290)
    }
}
