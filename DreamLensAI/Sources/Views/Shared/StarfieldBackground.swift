import SwiftUI

struct StarfieldBackground: View {
    @State private var stars: [Star] = Star.generate(count: 80)
    @State private var animate = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [Color(hex: "0D1B2A"), Color(hex: "1A2B3C")],
                           startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()
            Canvas { ctx, size in
                for star in stars {
                    let rect = CGRect(x: star.x * size.width, y: star.y * size.height,
                                     width: star.size, height: star.size)
                    ctx.fill(Path(ellipseIn: rect), with: .color(.white.opacity(star.opacity)))
                }
            }
            .ignoresSafeArea()
            .animation(.easeInOut(duration: 3).repeatForever(autoreverses: true), value: animate)
        }
        .onAppear { animate = true }
    }
}

struct Star {
    let x, y, size, opacity: Double
    static func generate(count: Int) -> [Star] {
        (0..<count).map { _ in
            Star(x: .random(in: 0...1), y: .random(in: 0...1),
                 size: .random(in: 1...3), opacity: .random(in: 0.3...0.9))
        }
    }
}

struct GoldButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(.black)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(configuration.isPressed ? Color.yellow.opacity(0.8) : Color.yellow)
            .cornerRadius(14)
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
            .animation(.spring(response: 0.2), value: configuration.isPressed)
    }
}

extension Color {
    init(hex: String) {
        let scanner = Scanner(string: hex)
        var rgb: UInt64 = 0
        scanner.scanHexInt64(&rgb)
        let r = Double((rgb >> 16) & 0xFF) / 255
        let g = Double((rgb >> 8) & 0xFF) / 255
        let b = Double(rgb & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
