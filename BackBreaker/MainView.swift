import SwiftUI

struct MainView: View {
    @ObservedObject var viewModel: TimerViewModel

    var body: some View {
        VStack(spacing: 28) {
            header
            timerText
            settingsPanel
            actionButtons
        }
        .padding(28)
        .frame(width: 400, height: 500)
        .background(Color(nsColor: .windowBackgroundColor))
    }

    private var header: some View {
        VStack(spacing: 8) {
            Text("BackBreaker")
                .font(.title2)
                .fontWeight(.semibold)

            Text(viewModel.state.label)
                .font(.headline)
                .foregroundColor(.secondary)
        }
    }

    private var timerText: some View {
        Text(viewModel.formattedFocusTime)
            .font(.system(size: 78, weight: .bold, design: .rounded))
            .monospacedDigit()
            .frame(maxWidth: .infinity)
            .accessibilityLabel("剩余专注时间 \(viewModel.formattedFocusTime)")
    }

    private var settingsPanel: some View {
        VStack(alignment: .leading, spacing: 18) {
            settingPicker(title: "专注时长") {
                Picker("", selection: $viewModel.settings.focusDurationSeconds) {
                    ForEach(viewModel.focusOptions, id: \.self) { seconds in
                        Text(viewModel.focusOptionLabel(seconds)).tag(seconds)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
            }

            settingPicker(title: "提醒时长") {
                Picker("", selection: $viewModel.settings.reminderMinutes) {
                    ForEach(viewModel.reminderOptions, id: \.self) { minute in
                        Text("\(minute)分").tag(minute)
                    }
                }
                .labelsHidden()
                .pickerStyle(.segmented)
            }

            Toggle("提示音", isOn: $viewModel.settings.soundEnabled)
                .toggleStyle(.switch)
        }
        .disabled(viewModel.settingsDisabled)
        .opacity(viewModel.settingsDisabled ? 0.45 : 1)
    }

    private func settingPicker<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)

            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var actionButtons: some View {
        HStack(spacing: 12) {
            switch viewModel.state {
            case .idle:
                primaryButton("开始专注", action: viewModel.startFocus)
            case .focusing:
                secondaryButton("暂停", action: viewModel.pauseFocus)
                dangerButton("重置", action: viewModel.reset)
            case .paused:
                primaryButton("继续专注", action: viewModel.resumeFocus)
                dangerButton("重置", action: viewModel.reset)
            case .reminding:
                EmptyView()
            }
        }
        .frame(height: 44)
    }

    private func primaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
    }

    private func secondaryButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
    }

    private func dangerButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(role: .destructive, action: action) {
            Text(title)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .controlSize(.large)
    }
}
