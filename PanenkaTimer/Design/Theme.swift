import SwiftUI

enum Palette {
    static let ink = Color(hex: 0x11100F)
    static let surface = Color(hex: 0x1C1A18)
    static let surfaceRaised = Color(hex: 0x26221F)
    static let line = Color.white.opacity(0.09)
    static let muted = Color(hex: 0xA49A92)
    static let cream = Color(hex: 0xFFF4E8)
    static let ember = Color(hex: 0xFF8A3D)
    static let vermilion = Color(hex: 0xE94E3D)
    static let sage = Color(hex: 0xA9C6A0)
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}

struct AppBackdrop: View {
    var body: some View {
        ZStack {
            Palette.ink
            RadialGradient(colors: [Palette.vermilion.opacity(0.15), .clear], center: .topTrailing, startRadius: 4, endRadius: 390)
            RadialGradient(colors: [Palette.ember.opacity(0.09), .clear], center: .bottomLeading, startRadius: 4, endRadius: 340)
            LinearGradient(colors: [.white.opacity(0.025), .clear, .black.opacity(0.08)], startPoint: .top, endPoint: .bottom)
        }
        .ignoresSafeArea()
    }
}

struct BrandMark: View {
    var compact = false

    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: compact ? 12 : 15, style: .continuous)
                    .fill(LinearGradient(colors: [Palette.ember, Palette.vermilion], startPoint: .topLeading, endPoint: .bottomTrailing))
                Image(systemName: "flame.fill")
                    .font(.system(size: compact ? 15 : 18, weight: .semibold))
                    .foregroundStyle(Palette.ink)
            }
            .frame(width: compact ? 36 : 44, height: compact ? 36 : 44)

            VStack(alignment: .leading, spacing: 1) {
                Text("PANENKA")
                    .font(.system(size: compact ? 10 : 11, weight: .bold, design: .rounded))
                    .tracking(2.2)
                    .foregroundStyle(Palette.cream)
                Text("pro Maxe")
                    .font(.system(size: compact ? 11 : 12, weight: .medium))
                    .foregroundStyle(Palette.muted)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

struct Eyebrow: View {
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(.system(size: 10, weight: .bold, design: .rounded))
            .tracking(1.7)
            .foregroundStyle(Palette.ember)
    }
}

struct SurfaceCard<Content: View>: View {
    var cornerRadius: CGFloat = 24
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(LinearGradient(colors: [Palette.surfaceRaised.opacity(0.96), Palette.surface.opacity(0.96)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .stroke(LinearGradient(colors: [.white.opacity(0.12), .white.opacity(0.025)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
                    }
            }
    }
}

struct WarmButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.975 : 1)
            .opacity(configuration.isPressed ? 0.9 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.72), value: configuration.isPressed)
    }
}

struct PrimaryActionButton: View {
    let title: String
    var subtitle: String? = nil
    var systemImage: String? = nil
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                    if let subtitle {
                        Text(subtitle)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white.opacity(0.78))
                    }
                }
                Spacer(minLength: 4)
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 17, weight: .bold))
                }
            }
            .foregroundStyle(Color(hex: 0x25140D))
            .padding(.horizontal, 20)
            .frame(minHeight: 62)
            .background(LinearGradient(colors: [Palette.ember, Color(hex: 0xFF6D3C)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(alignment: .top) {
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(.white.opacity(0.26), lineWidth: 1)
            }
            .shadow(color: Palette.ember.opacity(0.22), radius: 18, y: 8)
        }
        .buttonStyle(WarmButtonStyle())
        .accessibilityAddTraits(.isButton)
    }
}

struct IconActionButton: View {
    let title: String
    let systemImage: String
    var tint: Color = Palette.cream
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 7) {
                Image(systemName: systemImage)
                    .font(.system(size: 17, weight: .semibold))
                    .frame(width: 50, height: 50)
                    .background(Palette.surfaceRaised, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Palette.line, lineWidth: 1))
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .lineLimit(1)
            }
            .foregroundStyle(tint)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(WarmButtonStyle())
        .accessibilityLabel(title)
    }
}
