import Foundation
import AVFoundation

class SoundGenerator {
    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    
    func playBeep(frequency: Float = 800, duration: TimeInterval = 0.2, volume: Float = 1.0) {
        let audioEngine = AVAudioEngine()
        let playerNode = AVAudioPlayerNode()
        
        audioEngine.attach(playerNode)
        
        let format = audioEngine.mainMixerNode.outputFormat(forBus: 0)
        audioEngine.connect(playerNode, to: audioEngine.mainMixerNode, format: format)
        
        let sampleRate = Float(format.sampleRate)
        let frameCount = AVAudioFrameCount(sampleRate * Float(duration))
        
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return
        }
        
        buffer.frameLength = frameCount
        
        // Generate sine wave
        let channels = Int(format.channelCount)
        let amplitude = volume * 0.5 // Reduce to prevent clipping
        
        for frame in 0..<Int(frameCount) {
            let value = sin(2.0 * .pi * frequency * Float(frame) / sampleRate) * amplitude
            for channel in 0..<channels {
                buffer.floatChannelData?[channel][frame] = value
            }
        }
        
        do {
            try audioEngine.start()
            
            playerNode.scheduleBuffer(buffer) {
                DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                    audioEngine.stop()
                }
            }
            
            playerNode.play()
        } catch {
            print("Error playing beep: \(error)")
        }
    }
    
    func playLongBeep(frequency: Float = 1000, duration: TimeInterval = 0.5, volume: Float = 1.0) {
        playBeep(frequency: frequency, duration: duration, volume: volume)
    }
    
    func playCompletionSound(volume: Float = 1.0) {
        // Play a series of ascending beeps
        playBeep(frequency: 600, duration: 0.15, volume: volume)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
            self.playBeep(frequency: 800, duration: 0.15, volume: volume)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
            self.playBeep(frequency: 1000, duration: 0.3, volume: volume)
        }
    }
}
