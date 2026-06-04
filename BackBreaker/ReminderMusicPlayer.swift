import AVFoundation
import Foundation

final class ReminderMusicPlayer {
    private struct Note {
        let frequency: Double
        let duration: Double
    }

    private let sampleRate: Double = 44_100
    private let amplitude: Double = 0.12
    private var engine: AVAudioEngine?
    private var sourceNode: AVAudioSourceNode?
    private var framePosition: AVAudioFramePosition = 0
    private var isPlaying = false

    private lazy var melody: [Note] = makeMelody()
    private lazy var noteStartTimes: [Double] = makeNoteStartTimes()
    private lazy var totalDuration: Double = melody.reduce(0) { $0 + $1.duration }

    func play() {
        stop()

        framePosition = 0

        let engine = AVAudioEngine()
        let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 2)!
        let sourceNode = AVAudioSourceNode { [weak self] _, _, frameCount, audioBufferList -> OSStatus in
            guard let self else { return noErr }
            let ablPointer = UnsafeMutableAudioBufferListPointer(audioBufferList)

            for frame in 0..<Int(frameCount) {
                let time = Double(self.framePosition + AVAudioFramePosition(frame)) / self.sampleRate
                let sample = Float(self.sample(at: time))

                for buffer in ablPointer {
                    let samples = buffer.mData?.assumingMemoryBound(to: Float.self)
                    samples?[frame] = sample
                }
            }

            self.framePosition += AVAudioFramePosition(frameCount)

            if Double(self.framePosition) / self.sampleRate >= self.totalDuration {
                DispatchQueue.main.async {
                    self.stop()
                }
            }

            return noErr
        }

        engine.attach(sourceNode)
        engine.connect(sourceNode, to: engine.mainMixerNode, format: format)
        engine.mainMixerNode.outputVolume = 0.8

        do {
            try engine.start()
            self.engine = engine
            self.sourceNode = sourceNode
            isPlaying = true
        } catch {
            self.engine = nil
            self.sourceNode = nil
            isPlaying = false
        }
    }

    func stop() {
        guard isPlaying || engine != nil else { return }

        engine?.stop()
        if let sourceNode {
            engine?.detach(sourceNode)
        }
        sourceNode = nil
        engine = nil
        framePosition = 0
        isPlaying = false
    }

    private func sample(at time: Double) -> Double {
        guard time < totalDuration, let noteIndex = noteIndex(at: time) else {
            return 0
        }

        let note = melody[noteIndex]
        let noteStart = noteStartTimes[noteIndex]
        let localTime = time - noteStart
        let envelope = envelope(at: localTime, duration: note.duration)
        let fadeOut = max(0, min(1, (totalDuration - time) / 2.2))
        let phase = 2 * Double.pi * note.frequency * localTime
        let sparklePhase = 2 * Double.pi * note.frequency * 2 * localTime

        let mainTone = sin(phase)
        let sparkleTone = sin(sparklePhase) * 0.22

        return (mainTone + sparkleTone) * amplitude * envelope * fadeOut
    }

    private func noteIndex(at time: Double) -> Int? {
        guard time >= 0, time < totalDuration else { return nil }

        for index in stride(from: melody.count - 1, through: 0, by: -1) {
            if time >= noteStartTimes[index] {
                return index
            }
        }

        return nil
    }

    private func envelope(at localTime: Double, duration: Double) -> Double {
        let attack = 0.04
        let release = 0.08

        if localTime < attack {
            return localTime / attack
        }

        if localTime > duration - release {
            return max(0, (duration - localTime) / release)
        }

        return 1
    }

    private func makeNoteStartTimes() -> [Double] {
        var times: [Double] = []
        var currentTime = 0.0

        for note in melody {
            times.append(currentTime)
            currentTime += note.duration
        }

        return times
    }

    private func makeMelody() -> [Note] {
        let phrase: [Note] = [
            Note(frequency: 523.25, duration: 0.40),
            Note(frequency: 659.25, duration: 0.40),
            Note(frequency: 783.99, duration: 0.42),
            Note(frequency: 1046.50, duration: 0.54),
            Note(frequency: 880.00, duration: 0.40),
            Note(frequency: 783.99, duration: 0.40),
            Note(frequency: 659.25, duration: 0.42),
            Note(frequency: 587.33, duration: 0.54),
            Note(frequency: 698.46, duration: 0.40),
            Note(frequency: 880.00, duration: 0.40),
            Note(frequency: 1046.50, duration: 0.42),
            Note(frequency: 880.00, duration: 0.54),
            Note(frequency: 783.99, duration: 0.40),
            Note(frequency: 659.25, duration: 0.40),
            Note(frequency: 587.33, duration: 0.42),
            Note(frequency: 523.25, duration: 0.62)
        ]

        let bridge: [Note] = [
            Note(frequency: 659.25, duration: 0.42),
            Note(frequency: 783.99, duration: 0.42),
            Note(frequency: 880.00, duration: 0.48),
            Note(frequency: 783.99, duration: 0.42),
            Note(frequency: 698.46, duration: 0.42),
            Note(frequency: 659.25, duration: 0.48),
            Note(frequency: 587.33, duration: 0.42),
            Note(frequency: 523.25, duration: 0.70)
        ]

        let ending: [Note] = [
            Note(frequency: 783.99, duration: 0.48),
            Note(frequency: 880.00, duration: 0.48),
            Note(frequency: 1046.50, duration: 0.70),
            Note(frequency: 783.99, duration: 0.48),
            Note(frequency: 659.25, duration: 0.48),
            Note(frequency: 587.33, duration: 0.56),
            Note(frequency: 523.25, duration: 1.40)
        ]

        return phrase + phrase + bridge + phrase + ending
    }
}
