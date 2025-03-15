#!/usr/bin/env bash
#
# Script to download a pre-built APK and extract the necessary files
# This script is used to extract native libraries needed for building custom APKs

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
DEFAULT_MODEL="vits-piper-en_US-norman-medium"
MODEL_NAME="${DEFAULT_MODEL}"
LIST_MODELS=false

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
  echo -e "${GREEN}Sherpa ONNX TTS Pre-built APK Downloader${RESET}"
  echo
  echo "This script downloads a pre-built APK and extracts the native libraries needed for building custom APKs."
  echo
  echo "Usage:"
  echo "  $0 [options]"
  echo
  echo "Options:"
  echo "  -m, --model NAME     Model name of the pre-built APK to download (default: ${DEFAULT_MODEL})"
  echo "  -l, --list           List available models"
  echo "  -h, --help           Show this help message"
  echo
  echo "Examples:"
  echo "  $0                   Download default pre-built APK (${DEFAULT_MODEL})"
  echo "  $0 -m vits-piper-en_US-amy-medium   Download Amy voice pre-built APK"
  echo "  $0 -l                List available models"
  echo
}

list_available_models() {
  echo -e "${GREEN}Available Pre-built APK Models:${RESET}"
  echo
  echo "English Models:"
  echo "  vits-piper-en_US-norman-medium (default)"
  echo "  vits-piper-en_US-amy-medium"
  echo "  vits-piper-en_US-ryan-medium"
  echo "  vits-piper-en_US-jenny-medium"
  echo "  vits-piper-en_GB-southern_english_female-medium"
  echo "  vits-piper-en_GB-northern_english_male-medium"
  echo
  echo "Chinese Models:"
  echo "  vits-zh-aishell3"
  echo "  vits-zh-hf-fanchen-C"
  echo
  echo "Multilingual Models:"
  echo "  vits-mms-tts-eng-deu-cmn-fra-spa-ita-vie"
  echo
  echo "For a complete list of models, visit:"
  echo "https://k2-fsa.github.io/sherpa/onnx/tts/pretrained_models/index.html"
  echo
}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    -m|--model)
      MODEL_NAME="$2"
      shift 2
      ;;
    -l|--list)
      LIST_MODELS=true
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

# List available models if requested
if [ "$LIST_MODELS" = true ]; then
  list_available_models
  exit 0
fi

# Create directories
mkdir -p "${SCRIPT_DIR}/apks"
mkdir -p "${SCRIPT_DIR}/extracted"

# Download a pre-built APK
log "Downloading pre-built APK for model: ${MODEL_NAME}"
APK_URL="https://huggingface.co/csukuangfj/sherpa-onnx-apk/resolve/main/tts-engine-new/1.10.46/sherpa-onnx-1.10.46-arm64-v8a-en-tts-engine-${MODEL_NAME}.apk"
APK_FILE="${SCRIPT_DIR}/apks/prebuilt-${MODEL_NAME}.apk"

log "URL: ${APK_URL}"
log "This may take a while depending on the APK size..."

curl -L -o "${APK_FILE}" "${APK_URL}"

# Check if the download was successful
if [ ! -s "${APK_FILE}" ]; then
  error "Failed to download the APK. Please check your internet connection or model name."
  log "Use -l option to list available models."
  exit 1
fi

# Check the file size to ensure it's a valid APK
file_size=$(du -h "${APK_FILE}" | cut -f1)
log "Downloaded APK size: ${file_size}"

# Extract the APK
log "Extracting the APK..."
EXTRACT_DIR="${SCRIPT_DIR}/extracted"
rm -rf "${EXTRACT_DIR}"  # Clean up previous extraction
mkdir -p "${EXTRACT_DIR}"
unzip -q "${APK_FILE}" -d "${EXTRACT_DIR}"

# Check if extraction was successful
if [ ! -d "${EXTRACT_DIR}/assets" ] || [ ! -d "${EXTRACT_DIR}/lib" ]; then
  error "Failed to extract the APK or the APK does not contain the expected directories."
  exit 1
fi

# Create directories for assets and libraries
log "Setting up directories..."
ASSETS_DIR="${EXTRACT_DIR}/assets"
LIB_DIR="${EXTRACT_DIR}/lib"

# Check if the model directory exists in assets
MODEL_DIRS=$(find "${ASSETS_DIR}" -type d -mindepth 1 -maxdepth 1)
if [ -z "${MODEL_DIRS}" ]; then
  warning "No model directories found in the APK assets!"
else
  log "Model directories found in APK:"
  for dir in ${MODEL_DIRS}; do
    model_name=$(basename "${dir}")
    model_size=$(du -sh "${dir}" | cut -f1)
    echo -e "  - ${GREEN}${model_name}${RESET} (${model_size})"
  done
fi

# Check if the native libraries exist
if [ ! -d "${LIB_DIR}/arm64-v8a" ]; then
  warning "No arm64-v8a libraries found in the APK!"
else
  log "Native libraries found for arm64-v8a:"
  find "${LIB_DIR}/arm64-v8a" -type f -name "*.so" | while read -r lib; do
    lib_name=$(basename "${lib}")
    lib_size=$(du -h "${lib}" | cut -f1)
    echo -e "  - ${GREEN}${lib_name}${RESET} (${lib_size})"
  done
fi

success "APK extracted successfully!"
log "Extracted files are available at: ${EXTRACT_DIR}"
log "You can now build a custom APK with your preferred model using:"
log "./download-model.sh -m YOUR_MODEL_NAME -c"
log "./build.sh -m YOUR_MODEL_NAME -o YOUR_OUTPUT_NAME.apk" 