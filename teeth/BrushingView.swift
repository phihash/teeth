import RiveRuntime
import SwiftData
import SwiftUI
import UIKit

struct BrushingView: View {
    let secondsPerArea: Int
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var startedAt: ContinuousClock.Instant?
    @State private var elapsedSeconds = 0
    @State private var isClosing = false
    @State private var saveFailed = false
    @State private var guide: ViewModelInstance?

    private let areas = ["左上", "右上", "右下", "左下"]
    private let surfaces = ["外側", "内側", "奥歯のかみ合わせ"]
    private let guideStep = NumberProperty(path: "step")

    private var totalSeconds: Int { secondsPerArea * areas.count }
    private var done: Bool { elapsedSeconds >= totalSeconds }
    // Teeth の step は各部位の外側・内側・かみ合わせの順。12 が完了。
    private var step: Int { elapsedSeconds * surfaces.count / secondsPerArea }

    private var instruction: String {
        guard !done else { return "ピカピカ！" }
        return "\(areas[step / surfaces.count])・\(surfaces[step % surfaces.count])"
    }

    var body: some View {
        ZStack {
            Color.grape.ignoresSafeArea()
            VStack {
                HStack {
                    CircleButton(systemName: "chevron.left", action: close)
                        .accessibilityLabel("コース選択に戻る")
                    Spacer()
                }
                VStack(spacing: 8) {
                    Text(instruction).font(.heading)
                    Text(Duration.seconds(totalSeconds - elapsedSeconds).formatted(.time(pattern: .minuteSecond)))
                        .font(.display)
                        .monospacedDigit()
                }
                .foregroundStyle(.white)
                .padding(.top, 24)

                illustration

                if done {
                    Button("完了", action: close)
                        .font(.heading)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 14)
                        .background(Color.glass, in: .capsule)
                }
            }
            .padding(.horizontal, 24)
        }
        .task { await runTimer() }
        .alert("歯みがきの記録を保存できませんでした", isPresented: $saveFailed) {
            Button("もう一度保存") { saveRecord() }
            Button("閉じる", role: .cancel) {}
        }
    }

    private var illustration: some View {
        AsyncRiveUIViewRepresentable {
            let worker = try await Worker()
            let file = try await File(source: .local("toothbrush", .main), worker: worker)
            let artboard = try await file.createArtboard("Teeth")
            let machine = try await artboard.createStateMachine()
            let instance = try await file.createViewModelInstance(.viewModelDefault(from: .artboardDefault(artboard)))
            try await machine.bindViewModelInstances(main: instance)
            let animation = try await Rive(file: file, artboard: artboard, stateMachine: machine)
            instance.setValue(of: guideStep, to: Float(step))
            guide = instance
            return animation
        }
        .onChange(of: step) {
            guide?.setValue(of: guideStep, to: Float(step))
        }
        .accessibilityHidden(true)
    }

    private func runTimer() async {
        guard !done, !isClosing else { return }
        let clock = ContinuousClock()
        let start = startedAt ?? clock.now
        startedAt = start
        let previousIdleTimerSetting = UIApplication.shared.isIdleTimerDisabled
        UIApplication.shared.isIdleTimerDisabled = true
        defer { UIApplication.shared.isIdleTimerDisabled = previousIdleTimerSetting }

        while !Task.isCancelled && !isClosing {
            elapsedSeconds = min(totalSeconds, Int(start.duration(to: clock.now).components.seconds))
            if done {
                context.insert(BrushRecord(seconds: totalSeconds))
                saveRecord()
                return
            }
            let nextTick = start.advanced(by: .seconds(elapsedSeconds + 1))
            do {
                try await clock.sleep(until: nextTick)
            } catch {
                return
            }
        }
    }

    private func saveRecord() {
        do {
            try context.save()
        } catch {
            saveFailed = true
        }
    }

    private func close() {
        isClosing = true
        dismiss()
    }
}

private struct CircleButton: View {
    let systemName: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.heading)
                .foregroundStyle(.white)
                .frame(width: 56, height: 56)
                .background(Color.glass, in: .circle)
        }
    }
}
