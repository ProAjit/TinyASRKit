#!/bin/bash
# Needs Xcode and Rust (https://rustup.rs). Run once before adding the package to an app.
set -euo pipefail
cd "$(dirname "$0")"
[ -d .tinyasr ] || git clone https://github.com/dkaraush/tinyasr .tinyasr
git -C .tinyasr checkout -q c2e03f2
rustup target add aarch64-apple-ios aarch64-apple-ios-sim
export IPHONEOS_DEPLOYMENT_TARGET=16.0
for t in aarch64-apple-ios aarch64-apple-ios-sim; do
  (cd .tinyasr && cargo build --release --features c-api --target $t)
done
rm -rf TinyASR.xcframework .headers
mkdir -p .headers/CTinyASR Sources/TinyASRKit/Resources/Models
cp .tinyasr/include/tinyasr.h .headers/CTinyASR/
printf 'module CTinyASR {\n  header "tinyasr.h"\n  export *\n}\n' > .headers/CTinyASR/module.modulemap
xcodebuild -create-xcframework \
  -library .tinyasr/target/aarch64-apple-ios/release/libtinyasr.a -headers .headers \
  -library .tinyasr/target/aarch64-apple-ios-sim/release/libtinyasr.a -headers .headers \
  -output TinyASR.xcframework
for f in en-es-it-pt.tzf hi-mr-ur.tzf silero_vad.onnx; do
  gunzip -c .tinyasr/models/$f.gz > Sources/TinyASRKit/Resources/Models/$f
done
echo "Package ready."
