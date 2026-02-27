#!/usr/bin/env bash
#
# Script to create and start an Android emulator for testing the Sherpa ONNX TTS Demo APK

set -e

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ANDROID_SDK_ROOT=${ANDROID_SDK_ROOT:-"$HOME/Android/Sdk"}
EMULATOR="${ANDROID_SDK_ROOT}/emulator/emulator"
AVDMANAGER="${ANDROID_SDK_ROOT}/cmdline-tools/latest/bin/avdmanager"
ADB="${ANDROID_SDK_ROOT}/platform-tools/adb"

# Terminal colors
BLUE="\033[1;34m"
GREEN="\033[1;32m"
RED="\033[1;31m"
YELLOW="\033[1;33m"
RESET="\033[0m"

# Default values
AVD_NAME="sherpa_onnx_test"
SYSTEM_IMAGE="system-images;android-33;google_apis_playstore;arm64-v8a"
DEVICE="pixel_5"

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

# Check if emulator is available
if [ ! -f "${EMULATOR}" ]; then
  error "Emulator not found at ${EMULATOR}. Please make sure ANDROID_SDK_ROOT is set correctly and the emulator package is installed."
fi

# Check if avdmanager is available
if [ ! -f "${AVDMANAGER}" ]; then
  error "AVD Manager not found at ${AVDMANAGER}. Please make sure ANDROID_SDK_ROOT is set correctly and the cmdline-tools package is installed."
fi

# Check if system image is installed
log "Checking if system image is installed..."
SYSTEM_IMAGE_DIR="${ANDROID_SDK_ROOT}/system-images/android-33/google_apis_playstore/arm64-v8a"
if [ ! -d "${SYSTEM_IMAGE_DIR}" ] || [ ! -f "${SYSTEM_IMAGE_DIR}/system.img" ]; then
  warning "System image not fully installed. Installing now..."
  "${ANDROID_SDK_ROOT}/cmdline-tools/latest/bin/sdkmanager" --install "${SYSTEM_IMAGE}"
fi

# Check if AVD already exists
log "Checking if AVD already exists..."
"${AVDMANAGER}" list avd | grep -q "${AVD_NAME}" && AVD_EXISTS=true || AVD_EXISTS=false

if [ "${AVD_EXISTS}" = true ]; then
  log "AVD '${AVD_NAME}' already exists."
  read -p "Do you want to delete and recreate it? (y/n) " -n 1 -r
  echo
  if [[ $REPLY =~ ^[Yy]$ ]]; then
    log "Deleting existing AVD..."
    "${AVDMANAGER}" delete avd --name "${AVD_NAME}"
    AVD_EXISTS=false
  fi
fi

if [ "${AVD_EXISTS}" = false ]; then
  log "Creating new AVD '${AVD_NAME}'..."
  echo "no" | "${AVDMANAGER}" create avd --name "${AVD_NAME}" --package "${SYSTEM_IMAGE}" --device "${DEVICE}"
  success "AVD created successfully!"
fi

# Start the emulator
log "Starting emulator..."
"${EMULATOR}" -avd "${AVD_NAME}" -no-snapshot-load -no-boot-anim &
EMULATOR_PID=$!

# Wait for emulator to boot
log "Waiting for emulator to boot..."
"${ADB}" wait-for-device

# Wait a bit more for the system to fully boot
sleep 30

log "Emulator is ready!"

# Install the APK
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

log "Installing ${APK_FILE} on emulator..."
"${ADB}" install -r "${APK_PATH}"

success "APK installed successfully!"
log "You can now use the emulator to test the TTS model."
log "To stop the emulator, press Ctrl+C in this terminal or run: kill ${EMULATOR_PID}"

# Keep the script running until user presses Ctrl+C
wait "${EMULATOR_PID}" 