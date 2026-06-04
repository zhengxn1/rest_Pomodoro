import SwiftUI

struct ReminderView: View {
    @ObservedObject var viewModel: TimerViewModel
    @State private var showsSkipConfirmation = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            PlayfulReminderBackground()

            FloatingBubblesView()
                .allowsHitTesting(false)

            ScrollingCaptionsView()
                .allowsHitTesting(false)

            mainContent

            Button("跳过休息") {
                showsSkipConfirmation = true
            }
            .buttonStyle(.plain)
            .foregroundColor(.white.opacity(0.42))
            .padding(32)
            .alert("确定要跳过这次休息吗？", isPresented: $showsSkipConfirmation) {
                Button("跳过", role: .destructive) {
                    viewModel.skipReminder()
                }
                Button("继续休息", role: .cancel) { }
            } message: {
                Text("建议完成休息，你的颈椎需要它 🙏")
            }
        }
    }

    private var mainContent: some View {
        VStack(spacing: 34) {
            Spacer()

            VStack(spacing: 26) {
                Text(viewModel.currentTitle)
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color(red: 1.00, green: 0.55, blue: 0.78),
                                Color(red: 1.00, green: 0.86, blue: 0.42),
                                Color(red: 0.48, green: 0.96, blue: 0.77),
                                Color(red: 0.54, green: 0.84, blue: 1.00)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(color: .black.opacity(0.38), radius: 14, x: 0, y: 5)
                    .padding(.horizontal, 48)

                Text(viewModel.currentSubtitle)
                    .font(.system(size: 28, weight: .medium, design: .rounded))
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.86))
                    .shadow(color: .black.opacity(0.3), radius: 10, x: 0, y: 4)
                    .padding(.horizontal, 48)
            }
            .padding(.vertical, 18)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.black.opacity(0.24))
                    .blur(radius: 0.5)
            )

            VStack(spacing: 14) {
                ProgressView(value: viewModel.reminderProgress)
                    .progressViewStyle(.linear)
                    .tint(Color(red: 1.00, green: 0.63, blue: 0.74))
                    .frame(maxWidth: 520)

                Text(viewModel.formattedReminderCountdown)
                    .font(.system(size: 24, weight: .semibold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(.white.opacity(0.9))
                    .shadow(color: .black.opacity(0.28), radius: 8, x: 0, y: 3)
            }
            .padding(.top, 20)

            Spacer()
        }
    }
}

struct PlayfulReminderBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color(red: 0.12, green: 0.10, blue: 0.23),
                Color(red: 0.18, green: 0.13, blue: 0.30),
                Color(red: 0.10, green: 0.18, blue: 0.25)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay(
            RadialGradient(
                colors: [
                    Color(red: 1.00, green: 0.52, blue: 0.76).opacity(0.26),
                    Color.clear
                ],
                center: .topLeading,
                startRadius: 24,
                endRadius: 520
            )
        )
        .overlay(
            RadialGradient(
                colors: [
                    Color(red: 0.44, green: 0.91, blue: 1.00).opacity(0.20),
                    Color.clear
                ],
                center: .bottomTrailing,
                startRadius: 16,
                endRadius: 560
            )
        )
        .ignoresSafeArea()
    }
}

struct FloatingBubblesView: View {
    private let bubbleColors = [
        Color(red: 1.00, green: 0.58, blue: 0.76),
        Color(red: 1.00, green: 0.83, blue: 0.36),
        Color(red: 0.48, green: 0.95, blue: 0.72),
        Color(red: 0.48, green: 0.82, blue: 1.00),
        Color(red: 0.78, green: 0.62, blue: 1.00),
        Color(red: 1.00, green: 0.48, blue: 0.54)
    ]

    var body: some View {
        GeometryReader { proxy in
            let captions = ReminderCopy.playfulBubbleCaptions
            let width = proxy.size.width
            let height = proxy.size.height

            ZStack {
                bubble(captions[0], color: bubbleColors[0], fontSize: 22, delay: 0.0)
                    .position(x: width * 0.18, y: height * 0.17)

                bubble(captions[1], color: bubbleColors[1], fontSize: 22, delay: 0.4)
                    .position(x: width * 0.78, y: height * 0.18)

                bubble(captions[2], color: bubbleColors[2], fontSize: 18, delay: 0.9)
                    .position(x: width * 0.15, y: height * 0.41)

                bubble(captions[3], color: bubbleColors[3], fontSize: 18, delay: 1.2)
                    .position(x: width * 0.84, y: height * 0.43)

                bubble(captions[4], color: bubbleColors[4], fontSize: 17, delay: 1.7)
                    .position(x: width * 0.20, y: height * 0.78)

                bubble(captions[5], color: bubbleColors[5], fontSize: 17, delay: 2.0)
                    .position(x: width * 0.76, y: height * 0.70)

                bubble(captions[6], color: bubbleColors[3], fontSize: 16, delay: 2.4)
                    .position(x: width * 0.49, y: height * 0.15)

                bubble(captions[7], color: bubbleColors[2], fontSize: 16, delay: 2.8)
                    .position(x: width * 0.45, y: height * 0.84)
            }
            .frame(width: width, height: height)
        }
        .ignoresSafeArea()
    }

    private func bubble(_ text: String, color: Color, fontSize: CGFloat, delay: Double) -> some View {
        FloatingBubble(
            text: text,
            color: color,
            fontSize: fontSize,
            animationDelay: delay
        )
    }
}

struct FloatingBubble: View {
    let text: String
    let color: Color
    let fontSize: CGFloat
    let animationDelay: Double

    @State private var isFloating = false

    var body: some View {
        Text(text)
            .font(.system(size: fontSize, weight: .bold, design: .rounded))
            .foregroundColor(.white.opacity(0.92))
            .lineLimit(1)
            .fixedSize(horizontal: true, vertical: false)
            .padding(.horizontal, 18)
            .padding(.vertical, 11)
            .background(
                Capsule()
                    .fill(color.opacity(0.42))
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.34), lineWidth: 1)
                    )
            )
            .shadow(color: color.opacity(0.36), radius: 14, x: 0, y: 8)
            .offset(y: isFloating ? -14 : 10)
            .opacity(isFloating ? 0.94 : 0.78)
            .animation(
                .easeInOut(duration: 3.8 + animationDelay * 0.25)
                    .repeatForever(autoreverses: true)
                    .delay(animationDelay),
                value: isFloating
            )
            .onAppear {
                isFloating = true
            }
    }
}

struct ScrollingCaptionsView: View {
    private let captions = ReminderCopy.tickerCaptions
    private let rowColors = [
        Color(red: 1.00, green: 0.70, blue: 0.84),
        Color(red: 1.00, green: 0.88, blue: 0.52),
        Color(red: 0.58, green: 0.95, blue: 0.88)
    ]

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                ScrollingCaptionRow(
                    captions: captions,
                    fontSize: 22,
                    opacity: 0.16,
                    color: rowColors[0],
                    duration: 28,
                    reverse: false
                )
                .position(x: proxy.size.width / 2, y: proxy.size.height * 0.24)

                ScrollingCaptionRow(
                    captions: captions.reversed(),
                    fontSize: 26,
                    opacity: 0.12,
                    color: rowColors[1],
                    duration: 34,
                    reverse: true
                )
                .position(x: proxy.size.width / 2, y: proxy.size.height * 0.62)

                ScrollingCaptionRow(
                    captions: captions,
                    fontSize: 18,
                    opacity: 0.10,
                    color: rowColors[2],
                    duration: 30,
                    reverse: false
                )
                .position(x: proxy.size.width / 2, y: proxy.size.height * 0.79)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .ignoresSafeArea()
    }
}

struct ScrollingCaptionRow: View {
    let captions: [String]
    let fontSize: CGFloat
    let opacity: Double
    let color: Color
    let duration: Double
    let reverse: Bool

    @State private var isAnimating = false

    var body: some View {
        GeometryReader { proxy in
            let rowWidth = max(proxy.size.width, 1)

            HStack(spacing: 42) {
                captionGroup
                captionGroup
                captionGroup
            }
            .offset(x: offset(for: rowWidth))
            .animation(.linear(duration: duration).repeatForever(autoreverses: false), value: isAnimating)
            .onAppear {
                isAnimating = true
            }
        }
        .frame(height: fontSize + 24)
        .clipped()
    }

    private var captionGroup: some View {
        HStack(spacing: 42) {
            ForEach(captions, id: \.self) { caption in
                Text(caption)
                    .font(.system(size: fontSize, weight: .semibold, design: .rounded))
                    .foregroundColor(color.opacity(opacity))
                    .lineLimit(1)
                    .fixedSize(horizontal: true, vertical: false)
            }
        }
    }

    private func offset(for width: CGFloat) -> CGFloat {
        if reverse {
            return isAnimating ? 0 : -width
        }

        return isAnimating ? -width : 0
    }
}
