#!/usr/bin/env bash
#
# Script to check the contents of a Sherpa ONNX TTS APK

set -e

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Terminal colors
BLUE="\033[1;34m"
GREEN="\033[1;32m"
RED="\033[1;31m"
YELLOW="\033[1;33m"
RESET="\033[0m"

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
  echo -e "${GREEN}Sherpa ONNX TTS APK Checker${RESET}"
  echo
  echo "This script checks the contents of a Sherpa ONNX TTS APK file."
  echo
  echo "Usage:"
  echo "  $0 [options]"
  echo
  echo "Options:"
  echo "  -a, --apk FILE       APK file to check (required)"
  echo "  -m, --model NAME     Model name to check for (optional)"
  echo "  -h, --help           Show this help message"
  echo
  echo "Examples:"
  echo "  $0 -a apks/sherpa-onnx-tts-demo.apk"
  echo "  $0 -a apks/kokoro.apk -m kokoro-en-v0_19"
  echo
}

# Default values
APK_FILE=""
MODEL_NAME=""

# Parse command line arguments
while [[ $# -gt 0 ]]; do
  case $1 in
    -a|--apk)
      APK_FILE="$2"
      shift 2
      ;;
    -m|--model)
      MODEL_NAME="$2"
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

# Check if APK file is provided
if [ -z "${APK_FILE}" ]; then
  error "APK file is required. Use -a or --apk option."
fi

# Check if APK file exists
if [ ! -f "${APK_FILE}" ]; then
  error "APK file not found: ${APK_FILE}"
fi

# Create a temporary directory for extraction
TEMP_DIR="${SCRIPT_DIR}/temp_check"
mkdir -p "${TEMP_DIR}"

# Clean up on exit
cleanup() {
  log "Cleaning up temporary files..."
  rm -rf "${TEMP_DIR}"
}
trap cleanup EXIT

# Extract the APK
log "Extracting APK: ${APK_FILE}"
unzip -q "${APK_FILE}" -d "${TEMP_DIR}"

# Check APK contents
log "Checking APK contents..."

# Check assets directory
ASSETS_DIR="${TEMP_DIR}/assets"
if [ -d "${ASSETS_DIR}" ]; then
  log "Assets directory found."
  
  # List all model directories
  MODEL_DIRS=$(find "${ASSETS_DIR}" -type d -mindepth 1 -maxdepth 1)
  
  if [ -z "${MODEL_DIRS}" ]; then
    warning "No model directories found in assets!"
  else
    log "Model directories found:"
    for dir in ${MODEL_DIRS}; do
      model_name=$(basename "${dir}")
      model_size=$(du -sh "${dir}" | cut -f1)
      echo -e "  - ${GREEN}${model_name}${RESET} (${model_size})"
      
      # List model files
      echo "    Files:"
      find "${dir}" -type f -maxdepth 1 | while read -r file; do
        file_name=$(basename "${file}")
        file_size=$(du -h "${file}" | cut -f1)
        echo "      - ${file_name} (${file_size})"
      done
    done
  fi
else
  warning "Assets directory not found in APK!"
fi

# Check for specific model if provided
if [ -n "${MODEL_NAME}" ]; then
  MODEL_DIR="${ASSETS_DIR}/${MODEL_NAME}"
  if [ -d "${MODEL_DIR}" ]; then
    success "Model '${MODEL_NAME}' found in APK!"
    
    # Check model files
    log "Model files:"
    find "${MODEL_DIR}" -type f | while read -r file; do
      file_name=$(basename "${file}")
      file_size=$(du -h "${file}" | cut -f1)
      echo "  - ${file_name} (${file_size})"
    done
  else
    warning "Model '${MODEL_NAME}' NOT found in APK!"
  fi
fi

# Check MainActivity.kt configuration
log "Checking MainActivity configuration..."
DEX_FILE="${TEMP_DIR}/classes.dex"
if [ -f "${DEX_FILE}" ]; then
  # Extract strings from dex file
  strings "${DEX_FILE}" | grep -A 2 "modelDir" | head -3
  strings "${DEX_FILE}" | grep -A 2 "modelFile" | head -3
else
  warning "classes.dex not found in APK!"
fi

# Check native libraries
log "Checking native libraries..."
LIB_DIR="${TEMP_DIR}/lib"
if [ -d "${LIB_DIR}" ]; then
  log "Native libraries found:"
  for arch_dir in "${LIB_DIR}"/*; do
    if [ -d "${arch_dir}" ]; then
      arch=$(basename "${arch_dir}")
      echo -e "  - ${GREEN}${arch}${RESET}"
      
      # List libraries
      echo "    Libraries:"
      find "${arch_dir}" -type f -name "*.so" | while read -r lib; do
        lib_name=$(basename "${lib}")
        lib_size=$(du -h "${lib}" | cut -f1)
        echo "      - ${lib_name} (${lib_size})"
      done
    fi
  done
else
  warning "Native libraries directory not found in APK!"
fi

# Check APK size
APK_SIZE=$(du -h "${APK_FILE}" | cut -f1)
log "APK size: ${APK_SIZE}"

success "APK check completed!" 