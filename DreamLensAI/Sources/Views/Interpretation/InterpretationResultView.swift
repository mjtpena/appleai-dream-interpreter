import SwiftUI

struct InterpretationResultView: View {
    let result: DreamInterpretationResult

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("Luna's Interpretation")
                    .font(.headline).foregroundStyle(.yellow)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(result.symbols) { symbol in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(symbol.symbol.capitalized).font(.caption.bold()).foregroundStyle(.yellow)
                                Text(symbol.meaning).font(.caption).foregroundStyle(.white.opacity(0.8))
                                    .lineLimit(3)
                            }
                            .frame(width: 140)
                            .padding(12)
                            .background(Color.white.opacity(0.08))
                            .cornerRadius(12)
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Label("Emotional Theme", systemImage: "heart.fill").foregroundStyle(.yellow).font(.subheadline.bold())
                    Text(result.emotionalTheme).foregroundStyle(.white.opacity(0.9))
                }
                .padding()
                .background(Color.white.opacity(0.06))
                .cornerRadius(12)

                VStack(alignment: .leading, spacing: 8) {
                    Label("A Message for You", systemImage: "sparkles").foregroundStyle(.yellow).font(.subheadline.bold())
                    Text(result.personalMessage).italic().foregroundStyle(.white).font(.body)
                }
                .padding()
                .background(LinearGradient(colors: [Color(hex: "7B5EA7").opacity(0.3), Color.clear], startPoint: .topLeading, endPoint: .bottomTrailing))
                .cornerRadius(12)
            }
            .padding()
        }
        .frame(maxHeight: 320)
    }
}
