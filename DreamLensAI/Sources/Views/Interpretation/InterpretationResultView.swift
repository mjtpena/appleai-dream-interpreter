import SwiftUI

struct InterpretationResultView: View {
    let result: DreamInterpretationResult
    @State private var appeared = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {

                // Full interpretation — gradient mystical card
                ZStack {
                    RoundedRectangle(cornerRadius: 20)
                        .fill(LinearGradient(
                            colors: [Color.indigo.opacity(0.35), Color.purple.opacity(0.25)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                    VStack(alignment: .leading, spacing: 12) {
                        Label("Luna's Interpretation", systemImage: "sparkles")
                            .font(.system(.headline, design: .rounded))
                            .foregroundStyle(.white)
                        Text(result.fullInterpretation)
                            .font(.system(.body, design: .rounded))
                            .foregroundStyle(.white.opacity(0.9))
                            .lineSpacing(6)
                    }
                    .padding()
                }
                .opacity(appeared ? 1 : 0)
                .offset(y: appeared ? 0 : 16)

                // Symbol chips — horizontal scroll
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(result.symbols) { symbol in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(symbol.symbol.capitalized)
                                    .font(.system(.caption, design: .rounded).bold())
                                    .foregroundStyle(.yellow)
                                Text(symbol.meaning)
                                    .font(.system(.caption, design: .rounded))
                                    .foregroundStyle(.white.opacity(0.8))
                                    .lineLimit(3)
                            }
                            .frame(width: 140)
                            .padding(12)
                            .background(Color.white.opacity(0.08))
                            .cornerRadius(12)
                        }
                    }
                }
                .opacity(appeared ? 1 : 0)

                // Emotional theme
                VStack(alignment: .leading, spacing: 8) {
                    Label("Emotional Theme", systemImage: "heart.fill")
                        .foregroundStyle(.yellow)
                        .font(.system(.subheadline, design: .rounded).bold())
                    Text(result.emotionalTheme)
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(.white.opacity(0.9))
                }
                .padding()
                .background(Color.white.opacity(0.06))
                .cornerRadius(12)

                // Personal message
                VStack(alignment: .leading, spacing: 8) {
                    Label("A Message for You", systemImage: "moon.stars.fill")
                        .foregroundStyle(.yellow)
                        .font(.system(.subheadline, design: .rounded).bold())
                    Text(result.personalMessage)
                        .italic()
                        .font(.system(.body, design: .rounded))
                        .foregroundStyle(.white)
                        .lineSpacing(4)
                }
                .padding()
                .background(LinearGradient(
                    colors: [Color(hex: "7B5EA7").opacity(0.3), Color.clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .cornerRadius(12)
            }
            .padding()
        }
        .frame(maxHeight: 400)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6).delay(0.1)) {
                appeared = true
            }
        }
    }
}
