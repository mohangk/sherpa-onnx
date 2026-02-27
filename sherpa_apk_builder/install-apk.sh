#!/usr/bin/env bash
#
# Script to install the Sherpa ONNX TTS Demo APK on an Android device

set -e

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ANDROID_SDK_ROOT=${ANDROID_SDK_ROOT:-"$HOME/Android/Sdk"}
ADB="${ANDROID_SDK_ROOT}/platform-tools/adb"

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

# Check if ADB is available
if [ ! -f "${ADB}" ]; then
  error "ADB not found at ${ADB}. Please make sure ANDROID_SDK_ROOT is set correctly."
fi

# Check if any devices are connected
log "Checking for connected devices..."
DEVICES=$("${ADB}" devices | grep -v "List" | grep "device" | wc -l)

if [ "${DEVICES}" -eq 0 ]; then
  error "No Android devices found. Please connect a device and enable USB debugging."
fi

# List available APKs
log "Available APKs:"
ls -1 "${SCRIPT_DIR}/apks" | grep ".apk$" | cat -n

# Prompt for APK selection
read -p "Enter the number of the APK to install (or press Enter to install vits-piper-en_GB-sweetbbak-amy.apk): " APK_NUM

if [ -z "${APK_NUM}" ]; then
  APK_FILE="vits-piper-en_GB-sweetbbak-amy.apk"
else
  APK_FILE=$(ls -1 "${SCRIPT_DIR}/apks" | grep ".apk$" | sed -n "${APK_NUM}p")
fi

APK_PATH="${SCRIPT_DIR}/apks/${APK_FILE}"

if [ ! -f "${APK_PATH}" ]; then
  error "APK file not found: ${APK_PATH}"
fi

log "Installing ${APK_FILE} on connected device..."
"${ADB}" install -r "${APK_PATH}"

success "APK installed successfully!"
log "You can now open the app on your device to test the TTS model." 