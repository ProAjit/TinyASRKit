# TinyASRKit

On-device speech-to-text for iOS, as a Swift package built on [TinyASR](https://huggingface.co/TelegramMessenger/TinyASR).
The demo covers **English, Hindi and Marathi**. Audio is processed on the physical device only.

## Requirements
- iOS 16 or later, and a Mac with Xcode
- An iPhone for realistic testing

## Installation
1. In Xcode: File > Add Package Dependencies.
2. Paste `https://github.com/ProAjit/TinyASRKit` and choose version 1.0.3 or later.
3. Add the `TinyASRKit` library to your app target.
4. Add **Privacy - Microphone Usage Description** to the app's Info settings.
5. Use `Example/ContentView.swift` as your screen.

## Usage
```swift
import TinyASRKit

let asr = Recognizer()          // hold with @StateObject in SwiftUI
asr.start(language: "en")       // "en", "hi" or "mr"
asr.stop()
// observe: asr.committed, asr.partial, asr.status, asr.isListening
```

## Changing languages for your country
This is for maintainers or forks, and cannot be done from an app that only installs the package.
Pick three languages, then edit three places.

1. `build.sh`: list the model files you need in the `for f in ...` line (keep `silero_vad.onnx`).
2. `Sources/TinyASRKit/Recognizer.swift`, in `openSession`: map each code to its model file.
3. `Example/ContentView.swift`: update `languages` and the default `language`.

Then rebuild and publish (see [Releasing](#releasing)).

| Country (example) | Codes | Model files |
|---|---|---|
| India (current) | en, hi, mr | en-es-it-pt, hi-mr-ur |
| United States | en, es, zh-Hans | en-es-it-pt, zh |
| Canada | en, fr, zh-Hans | en-es-it-pt, fr-de, zh |
| Switzerland | de, fr, it | fr-de, en-es-it-pt |
| United Arab Emirates | ar, en, hi | ar, en-es-it-pt, hi-mr-ur |
| Indonesia | id, en, zh-Hans | id-ms, en-es-it-pt, zh |

These are starting suggestions, not official rankings. Check census data or your own users' phone language settings.
The full list of languages is on the [TinyASR model page](https://huggingface.co/TelegramMessenger/TinyASR).

Example for Canada:

```bash
# build.sh
for f in en-es-it-pt.tzf fr-de.tzf zh.tzf silero_vad.onnx; do
```
```swift
// Recognizer.swift
let files = ["fr": "fr-de", "zh-Hans": "zh"]
let file = files[language] ?? "en-es-it-pt"   // fallback covers "en"
```
```swift
// ContentView.swift
private let languages = [("en", "English"), ("fr", "French"), ("zh-Hans", "Chinese")]
```

Notes:
- Delete `Sources/TinyASRKit/Resources/Models` before rebuilding, so unused models are not shipped.
- Chinese is written without spaces: join words with `""` instead of `" "` in `handle`.
- Each recognition uses one language. The demo does not auto-detect it.

## Releasing
`bash build.sh` needs [Rust](https://rustup.rs) and about 2 GB of source download. It refreshes the models and builds the framework.

1. Commit the changed code and models.
2. Tag a new version and publish a GitHub release. Never move an existing tag.
3. Model or Swift changes need no new framework. `Package.swift` downloads it from release 1.0.0, so **do not delete that release or its file**.
4. If the framework itself changes, attach the new zip to the new release and update both `url` and `checksum` in `Package.swift`.

## Known limits
Demo quality: no handling of calls, audio route changes or backgrounding. Test with road noise and local accents.

## Licences
- TinyASR library and models: Apache 2.0
- Silero VAD: MIT, Copyright (c) 2020-present Silero Team
- Training data credit: [YODAS v3](https://huggingface.co/datasets/espnet/yodas3), [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/)

Full texts are in `Sources/TinyASRKit/Resources/Licenses`. Keep them, and show `Recognizer.acknowledgements` in your app.
This project is not affiliated with or endorsed by Telegram.
