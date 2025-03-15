#!/usr/bin/env bash
# Main build script for Sherpa ONNX TTS APK
# This script serves as the main entry point for building the APK

set -e

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Terminal colors
BLUE="\033[1;34m"
GREEN="\033[1;32m"
RED="\033[1;31m"
YELLOW="\033[1;33m"
RESET="\033[0m"

# Helper functions
log() {
  echo -e "${BLUE}$(date '+%Y-%m-%d %H:%M:%S') $*${RESET}"
}

error() {
  echo -e "${RED}ERROR: $*${RESET}" >&2
}

success() {
  echo -e "${GREEN}$*${RESET}"
}

show_help() {
  echo -e "${GREEN}Sherpa ONNX TTS APK Builder${RESET}"
  echo
  echo "Usage:"
  echo "  $0 [options]"
  echo
  echo "Options:"
  echo "  -m, --model DIR       Model directory (default: vits-piper-en_US-norman-medium)"
  echo "  -f, --file NAME       Model file name (default: en_US-norman-medium.onnx)"
  echo "  -o, --output NAME     Output APK name (default: sherpa-onnx-tts-custom.apk)"
  echo "  -h, --help            Show this help message"
  echo
  echo "Examples:"
  echo "  $0                    Build with default settings"
  echo "  $0 -m my-model -f model.onnx -o my-app.apk"
  echo
}

# Default values
MODEL_DIR="vits-piper-en_US-norman-medium"
MODEL_FILE="en_US-norman-medium.onnx"
OUTPUT_NAME="sherpa-onnx-tts-custom.apk"

# Parse command line arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    -m|--model)
      MODEL_DIR="$2"
      shift 2
      ;;
    -f|--file)
      MODEL_FILE="$2"
      shift 2
      ;;
    -o|--output)
      OUTPUT_NAME="$2"
      shift 2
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

# Call the build-model.sh script with the provided parameters
log "Starting build process with:"
log "  Model directory: ${MODEL_DIR}"
log "  Model file: ${MODEL_FILE}"
log "  Output APK: ${OUTPUT_NAME}"
echo

# Execute the build-model.sh script
"${SCRIPT_DIR}/build-model.sh" "${MODEL_DIR}" "${MODEL_FILE}" "${OUTPUT_NAME}" 