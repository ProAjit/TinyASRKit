// Copyright (c) 2026 ProAjit
// SPDX-License-Identifier: Apache-2.0
// Created by Ajit Satarkar on 31/12/26.
// Unofficial Swift wrapper for TinyASR. TinyASR itself is licensed separately.

import AVFoundation
import CTinyASR

private struct Word: Decodable { let text: String }
private struct Event: Decodable {
    let type: String
    let words: [Word]?
    let open: [Word]?
    let tail: [Word]?
}

/// Wraps the TinyASR C API. All C calls run on one serial queue (objects are not thread-safe).
public final class Recognizer: ObservableObject {
    public init() {}
    deinit { tinyasr_session_free(session); tinyasr_free(models) }

    @Published public private(set) var committed = ""
    @Published public private(set) var partial = ""
    @Published public private(set) var status = "Ready"
    @Published public private(set) var isListening = false

    private let queue = DispatchQueue(label: "tinyasr", qos: .userInitiated)
    private let engine = AVAudioEngine()
    private var models: OpaquePointer?
    private var session: OpaquePointer?
    private var loaded = ""

    public func start(language: String) {
        AVAudioSession.sharedInstance().requestRecordPermission { ok in
            DispatchQueue.main.async {
                guard ok else { self.status = "Microphone access denied"; return }
                self.begin(language)
            }
        }
    }

    private func begin(_ language: String) {
        committed = ""; partial = ""; status = "Loading model…"; isListening = true
        queue.async {
            do {
                try self.openSession(language)
                try self.startAudio()
                self.show("Listening (on device)")
            } catch {
                self.cleanUp()
                self.show(error.localizedDescription, listening: false)
            }
        }
    }

    public func stop() {
        isListening = false
        queue.async {
            self.stopAudio()
            if let s = self.session { self.handle(tinyasr_session_finish(s)) }
            self.cleanUp()
            self.show("Stopped")
        }
    }

    /// Licence texts to show in your app's acknowledgements screen.
    public static var acknowledgements: String {
        ["NOTICES", "TinyASR-LICENSE", "SileroVAD-LICENSE"].compactMap {
            Bundle.module.url(forResource: $0, withExtension: "txt", subdirectory: "Resources/Licenses")
                .flatMap { try? String(contentsOf: $0, encoding: .utf8) }
        }.joined(separator: "\n\n")
    }

    private static func model(_ name: String, _ ext: String) -> String? {
        Bundle.module.path(forResource: name, ofType: ext, inDirectory: "Resources/Models")
    }

    private func openSession(_ language: String) throws {
        let file = ["hi", "mr", "ur"].contains(language) ? "hi-mr-ur" : "en-es-it-pt"
        var err = [CChar](repeating: 0, count: 512)
        if file != loaded {
            tinyasr_free(models); models = nil; loaded = ""
            guard let asr = Self.model(file, "tzf"),
                  let vad = Self.model("silero_vad", "onnx")
            else { throw fail("Model files missing. Run build.sh.") }
            models = tinyasr_load_file(asr, vad, &err, err.count)
            guard models != nil else { throw fail(String(cString: err)) }
            tinyasr_set_threads(models, 2)
            loaded = file
        }
        session = tinyasr_session_new(models, language, nil, 0, 0, &err, err.count)
        guard session != nil else { throw fail(String(cString: err)) }
    }

    private func startAudio() throws {
        let audio = AVAudioSession.sharedInstance()
        try audio.setCategory(.record, mode: .measurement)
        try audio.setActive(true)
        let input = engine.inputNode
        let inFormat = input.outputFormat(forBus: 0)
        // TinyASR expects 16 kHz mono Float32
        guard let outFormat = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: 16_000,
                                            channels: 1, interleaved: false),
              let converter = AVAudioConverter(from: inFormat, to: outFormat)
        else { throw fail("Unsupported audio format") }

        input.installTap(onBus: 0, bufferSize: 4096, format: inFormat) { [weak self] buffer, _ in
            let capacity = AVAudioFrameCount(Double(buffer.frameLength) * 16_000 / inFormat.sampleRate) + 32
            guard let out = AVAudioPCMBuffer(pcmFormat: outFormat, frameCapacity: capacity) else { return }
            var used = false
            converter.convert(to: out, error: nil) { _, state in
                if used { state.pointee = .noDataNow; return nil }
                used = true; state.pointee = .haveData
                return buffer
            }
            guard let data = out.floatChannelData, out.frameLength > 0 else { return }
            let samples = Array(UnsafeBufferPointer(start: data[0], count: Int(out.frameLength)))
            self?.queue.async {
                guard let self, let s = self.session else { return }
                self.handle(tinyasr_session_push(s, samples, samples.count))
            }
        }
        engine.prepare()
        try engine.start()
    }

    private func handle(_ json: UnsafePointer<CChar>?) {
        guard let json,
              let events = try? JSONDecoder().decode([Event].self, from: Data(String(cString: json).utf8))
        else { return }
        func join(_ w: [Word]?) -> String { (w ?? []).map(\.text).joined(separator: " ") }
        DispatchQueue.main.async {
            for e in events {
                switch e.type {
                case "commit": self.committed += (self.committed.isEmpty ? "" : " ") + join(e.words); self.partial = ""
                case "replace": self.committed = join(e.words); self.partial = ""
                case "partial": self.partial = join((e.open ?? []) + (e.tail ?? []))
                default: break
                }
            }
        }
    }

    private func stopAudio() {
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        try? AVAudioSession.sharedInstance().setActive(false)
    }

    private func cleanUp() {
        stopAudio()
        tinyasr_session_free(session); session = nil
    }

    private func show(_ text: String, listening: Bool? = nil) {
        DispatchQueue.main.async {
            self.status = text
            if let listening { self.isListening = listening }
        }
    }

    private func fail(_ message: String) -> NSError {
        NSError(domain: "TinyASR", code: 1, userInfo: [NSLocalizedDescriptionKey: message])
    }
}
