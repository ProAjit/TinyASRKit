// Copyright (c) 2026 ProAjit
// SPDX-License-Identifier: Apache-2.0
// Created by Ajit Satarkar on 31/12/26.
// Unofficial Swift wrapper for TinyASR. TinyASR itself is licensed separately.

import SwiftUI
import TinyASRKit

struct ContentView: View {
    @StateObject private var asr = Recognizer()
    @State private var showLicences = false
    @State private var language = "en"
    private let languages = [("en", "English"), ("hi", "Hindi"), ("mr", "Marathi")]

    var body: some View {
        VStack(spacing: 16) {
            Picker("Language", selection: $language) {
                ForEach(languages, id: \.0) { Text($0.1).tag($0.0) }
            }
            .pickerStyle(.segmented)
            .disabled(asr.isListening)
            ScrollView {
                Text("\(asr.committed) \(asr.partial)")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            Text(asr.status).font(.footnote)
            Button(asr.isListening ? "Stop" : "Speak") {
                asr.isListening ? asr.stop() : asr.start(language: language)
            }
            .buttonStyle(.borderedProminent)
            Button("Open-source licences") { showLicences = true }
        }
        .padding()
        .sheet(isPresented: $showLicences) {
            ScrollView { Text(Recognizer.acknowledgements).font(.caption).padding() }
        }
    }
}
