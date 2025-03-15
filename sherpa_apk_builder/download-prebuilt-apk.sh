#!/usr/bin/env bash
#
# Script to download a pre-built APK and extract the necessary files

set -e

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
BUILD_DIR="${WORKSPACE_DIR}/build-apk-test"
ANDROID_DIR="${WORKSPACE_DIR}/android/SherpaOnnxTts"

log() {
  echo -e "$(date '+%Y-%m-%d %H:%M:%S') $*"
}

# Create directories
mkdir -p "${BUILD_DIR}/apks"
mkdir -p "${BUILD_DIR}/extracted"

# Download a pre-built APK
log "Downloading a pre-built APK from Hugging Face..."
# Use the Hugging Face download URL format
curl -L -o "${BUILD_DIR}/apks/prebuilt-tts.apk" "https://huggingface.co/csukuangfj/sherpa-onnx-apk/resolve/main/tts-engine-new/1.10.46/sherpa-onnx-1.10.46-arm64-v8a-en-tts-engine-vits-piper-en_US-norman-medium.apk"

# Check if the download was successful
if [ ! -s "${BUILD_DIR}/apks/prebuilt-tts.apk" ]; then
  log "Error: Failed to download the APK. Please check your internet connection."
  exit 1
fi

# Check the file size to ensure it's a valid APK
file_size=$(stat -f%z "${BUILD_DIR}/apks/prebuilt-tts.apk")
log "Downloaded APK size: $file_size bytes"

if [ "$file_size" -lt 1000000 ]; then  # Less than 1MB is probably not a valid APK
  log "Error: The downloaded file is too small to be a valid APK."
  exit 1
fi

# Extract the APK
log "Extracting the APK..."
cd "${BUILD_DIR}/extracted"
unzip -q "../apks/prebuilt-tts.apk"

# Extract the model
log "Extracting the model..."
mkdir -p "${ANDROID_DIR}/app/src/main/assets/"
mkdir -p "${ANDROID_DIR}/app/src/main/jniLibs/arm64-v8a/"

# Copy the model files
cp -r assets/* "${ANDROID_DIR}/app/src/main/assets/"

# Copy the native libraries
cp -r lib/arm64-v8a/* "${ANDROID_DIR}/app/src/main/jniLibs/arm64-v8a/"

log "Files extracted successfully!"
cd "${SCRIPT_DIR}" 