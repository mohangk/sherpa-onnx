#!/usr/bin/env bash
#
# Script to download and extract TTS model files from GitHub releases
# This script downloads the actual model files (.tar.bz2), not pre-built APKs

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

# Default model
MODEL_NAME="kokoro-en-v0_19"
GITHUB_RELEASE_URL="https://github.com/k2-fsa/sherpa-onnx/releases/download/tts-models"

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
  echo -e "${GREEN}Sherpa ONNX TTS Model Downloader${RESET}"
  echo
  echo "This script downloads TTS model files (.tar.bz2) from GitHub releases."
  echo
  echo "Usage:"
  echo "  $0 [options]"
  echo
  echo "Options:"
  echo "  -m, --model NAME     Model name to download (default: kokoro-en-v0_19)"
  echo "  -o, --output DIR     Output directory (default: extracted/assets)"
  echo "  -c, --copy           Copy model files to Android project assets directory"
  echo "  -h, --help           Show this help message"
  echo
  echo "Examples:"
  echo "  $0                   Download default model (kokoro-en-v0_19)"
  echo "  $0 -m vits-zh-aishell3   Download Chinese voice model"
  echo "  $0 -m kokoro-en-v0_19 -c   Download and copy to Android project"
  echo
}

# Default output directory
OUTPUT_DIR="${SCRIPT_DIR}/extracted/assets"
COPY_TO_ANDROID=false

# Parse command line arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    -m|--model)
      MODEL_NAME="$2"
      shift 2
      ;;
    -o|--output)
      OUTPUT_DIR="$2"
      shift 2
      ;;
    -c|--copy)
      COPY_TO_ANDROID=true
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

# Create directories
mkdir -p "${SCRIPT_DIR}/pretrained-models"
mkdir -p "${OUTPUT_DIR}"

# Download the model
MODEL_URL="${GITHUB_RELEASE_URL}/${MODEL_NAME}.tar.bz2"
MODEL_FILE="${SCRIPT_DIR}/pretrained-models/${MODEL_NAME}.tar.bz2"

log "Downloading model: ${MODEL_NAME}"
log "URL: ${MODEL_URL}"
log "This may take a while depending on the model size..."

curl -L -o "${MODEL_FILE}" "${MODEL_URL}"

# Check if the download was successful
if [ ! -s "${MODEL_FILE}" ]; then
  error "Failed to download the model. Please check your internet connection or model name."
  exit 1
fi

# Get file size
file_size=$(du -h "${MODEL_FILE}" | cut -f1)
log "Downloaded model: ${MODEL_NAME}.tar.bz2 (${file_size})"

# Create a temporary directory for extraction
TEMP_DIR="${SCRIPT_DIR}/temp_extract"
mkdir -p "${TEMP_DIR}"

# Extract the model to the temporary directory
log "Extracting model to temporary directory..."
tar -xf "${MODEL_FILE}" -C "${TEMP_DIR}"

# Check if the model is nested in a subdirectory with the same name
if [ -d "${TEMP_DIR}/${MODEL_NAME}" ]; then
  log "Detected nested directory structure, fixing..."
  # Create the final model directory
  mkdir -p "${OUTPUT_DIR}/${MODEL_NAME}"
  # Copy the contents of the nested directory to the final location
  cp -r "${TEMP_DIR}/${MODEL_NAME}"/* "${OUTPUT_DIR}/${MODEL_NAME}/"
else
  # No nested directory, just move the files
  mkdir -p "${OUTPUT_DIR}/${MODEL_NAME}"
  cp -r "${TEMP_DIR}"/* "${OUTPUT_DIR}/${MODEL_NAME}/"
fi

# Clean up temporary directory
rm -rf "${TEMP_DIR}"

success "Model extracted successfully!"
log "Model files are available at: ${OUTPUT_DIR}/${MODEL_NAME}"

# Copy to Android project if requested
if [ "$COPY_TO_ANDROID" = true ]; then
  log "Copying model files to Android project..."
  ANDROID_ASSETS_DIR="${ANDROID_DIR}/app/src/main/assets/${MODEL_NAME}"
  
  # Remove existing directory if it exists
  if [ -d "${ANDROID_ASSETS_DIR}" ]; then
    log "Removing existing model directory in Android project..."
    rm -rf "${ANDROID_ASSETS_DIR}"
  fi
  
  # Create the directory and copy the files
  mkdir -p "${ANDROID_ASSETS_DIR}"
  cp -r "${OUTPUT_DIR}/${MODEL_NAME}"/* "${ANDROID_ASSETS_DIR}/"
  
  success "Model files copied to Android project!"
  log "Android assets directory: ${ANDROID_ASSETS_DIR}"
fi

log "To build an APK with this model, run:"
log "./build.sh -m ${MODEL_NAME} -o ${MODEL_NAME}.apk" 