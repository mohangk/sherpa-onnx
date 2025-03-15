#!/usr/bin/env bash
#
# Script to build the Sherpa ONNX TTS Demo APK with a specified model

set -e

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORKSPACE_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
ANDROID_DIR="${WORKSPACE_DIR}/android/SherpaOnnxTts"

# Terminal colors
BLUE="\033[1;34m"
GREEN="\033[1;32m"
RED="\033[1;31m"
YELLOW="\033[1;33m"
RESET="\033[0m"

# Default values
MODEL_NAME="kokoro-en-v0_19"
MODEL_FILE="model.onnx"
OUTPUT_APK="sherpa-onnx-tts-demo.apk"
SKIP_CONFIRMATION=false

log() {
  echo -e "${BLUE}$(date '+%Y-%m-%d %H:%M:%S') $*${RESET}"
}

error() {
  echo -e "${RED}ERROR: $*${RESET}" >&2
  exit 1
}

success() {
  echo -e "${GREEN}$*${RESET}"
}

warning() {
  echo -e "${YELLOW}WARNING: $*${RESET}"
}

show_help() {
  echo -e "${GREEN}Sherpa ONNX TTS APK Builder${RESET}"
  echo
  echo "This script builds the Sherpa ONNX TTS Demo APK with a specified model."
  echo
  echo "Usage:"
  echo "  $0 [options]"
  echo
  echo "Options:"
  echo "  -m, --model NAME     Model name to use (default: kokoro-en-v0_19)"
  echo "  -f, --file NAME      Model file name (default: model.onnx)"
  echo "  -o, --output NAME    Output APK name (default: sherpa-onnx-tts-demo.apk)"
  echo "  -y, --yes            Skip confirmation prompts"
  echo "  -h, --help           Show this help message"
  echo
  echo "Examples:"
  echo "  $0                   Build with default model (kokoro-en-v0_19)"
  echo "  $0 -m vits-piper-en_US-norman-medium -o norman.apk"
  echo "  $0 -m kokoro-en-v0_19 -f model.onnx -o kokoro.apk"
  echo
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    -m|--model)
      MODEL_NAME="$2"
      shift 2
      ;;
    -f|--file)
      MODEL_FILE="$2"
      shift 2
      ;;
    -o|--output)
      OUTPUT_APK="$2"
      shift 2
      ;;
    -y|--yes)
      SKIP_CONFIRMATION=true
      shift
      ;;
    -h|--help)
      show_help
      exit 0
      ;;
    *)
      error "Unknown option: $1"
      show_help
      exit 1
      ;;
  esac
done

# Check if model directory exists
MODEL_DIR="${SCRIPT_DIR}/extracted/assets/${MODEL_NAME}"
if [ ! -d "${MODEL_DIR}" ]; then
  error "Model directory not found: ${MODEL_DIR}"
  log "Please download the model first using ./download-model.sh -m ${MODEL_NAME}"
  exit 1
fi

# Check if model file exists
if [ ! -f "${MODEL_DIR}/${MODEL_FILE}" ]; then
  error "Model file not found: ${MODEL_DIR}/${MODEL_FILE}"
  log "Available files in model directory:"
  ls -la "${MODEL_DIR}"
  exit 1
fi

# Check if Android project exists
if [ ! -d "${ANDROID_DIR}" ]; then
  error "Android project directory not found: ${ANDROID_DIR}"
  exit 1
fi

# Create output directory
mkdir -p "${SCRIPT_DIR}/apks"

# Display build information
log "Building Sherpa ONNX TTS Demo APK"
log "Model name: ${MODEL_NAME}"
log "Model file: ${MODEL_FILE}"
log "Output APK: ${SCRIPT_DIR}/apks/${OUTPUT_APK}"

# Confirm with user
if [ "$SKIP_CONFIRMATION" = false ]; then
  read -p "Continue with build? (y/n) " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    log "Build cancelled by user"
    exit 0
  fi
fi

# Copy model files to Android project if not already there
ANDROID_ASSETS_DIR="${ANDROID_DIR}/app/src/main/assets/${MODEL_NAME}"
if [ ! -d "${ANDROID_ASSETS_DIR}" ]; then
  log "Copying model files to Android project..."
  mkdir -p "${ANDROID_ASSETS_DIR}"
  cp -r "${MODEL_DIR}"/* "${ANDROID_ASSETS_DIR}/"
  success "Model files copied to Android project!"
else
  log "Model files already exist in Android project, checking if they need to be updated..."
  
  # Check if the model file is different
  if ! cmp -s "${MODEL_DIR}/${MODEL_FILE}" "${ANDROID_ASSETS_DIR}/${MODEL_FILE}"; then
    log "Model file has changed, updating..."
    cp -r "${MODEL_DIR}"/* "${ANDROID_ASSETS_DIR}/"
    success "Model files updated in Android project!"
  else
    log "Model files are up to date."
  fi
fi

# Update MainActivity.kt with the model configuration
log "Updating MainActivity.kt with model configuration..."
MAIN_ACTIVITY="${ANDROID_DIR}/app/src/main/java/com/k2fsa/sherpa/onnx/tts/MainActivity.kt"

# Backup the original file
cp "${MAIN_ACTIVITY}" "${MAIN_ACTIVITY}.bak"

# Update the model configuration
awk -v model="${MODEL_NAME}" -v file="${MODEL_FILE}" '
/val modelDir =/ { print "  val modelDir = \"" model "\""; next }
/val modelFile =/ { print "  val modelFile = \"" file "\""; next }
{ print }
' "${MAIN_ACTIVITY}.bak" > "${MAIN_ACTIVITY}"

success "MainActivity.kt updated successfully!"

# Build the APK
log "Building APK..."
cd "${ANDROID_DIR}"
./gradlew assembleDebug

# Check if build was successful
if [ ! -f "${ANDROID_DIR}/app/build/outputs/apk/debug/app-debug.apk" ]; then
  error "APK build failed!"
  exit 1
fi

# Copy the APK to the output directory
log "Copying APK to output directory..."
cp "${ANDROID_DIR}/app/build/outputs/apk/debug/app-debug.apk" "${SCRIPT_DIR}/apks/${OUTPUT_APK}"

# Restore the original MainActivity.kt
log "Restoring original MainActivity.kt..."
mv "${MAIN_ACTIVITY}.bak" "${MAIN_ACTIVITY}"

success "Build completed successfully!"
log "APK file: ${SCRIPT_DIR}/apks/${OUTPUT_APK}"
log "You can install this APK on your Android device to test the TTS model." 