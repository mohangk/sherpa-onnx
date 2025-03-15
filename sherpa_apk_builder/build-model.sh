#!/usr/bin/env bash
# Flexible script to build the TTS Demo app with any model
# Usage: ./build-model.sh [model_dir] [model_name] [output_name]
# Example: ./build-model.sh vits-piper-en_US-norman-medium en_US-norman-medium.onnx norman-tts.apk

set -e

# Terminal colors
BLUE="\033[1;34m"
GREEN="\033[1;32m"
RED="\033[1;31m"
YELLOW="\033[1;33m"
RESET="\033[0m"

# Paths
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ANDROID_DIR="${SCRIPT_DIR}/../android/SherpaOnnxTts"
MAIN_ACTIVITY="${ANDROID_DIR}/app/src/main/java/com/k2fsa/sherpa/onnx/MainActivity.kt"
GRADLE_PROPERTIES="${ANDROID_DIR}/gradle.properties"
OUTPUT_DIR="${SCRIPT_DIR}/apks"
GRADLE_MEMORY="4096m"
EXTRACTED_DIR="${SCRIPT_DIR}/../build-apk-test/extracted"

# Default values
DEFAULT_MODEL_DIR="vits-piper-en_US-norman-medium"
DEFAULT_MODEL_NAME="en_US-norman-medium.onnx"
DEFAULT_OUTPUT_NAME="sherpa-onnx-tts-custom.apk"

# Parse command line arguments
MODEL_DIR="${1:-$DEFAULT_MODEL_DIR}"
MODEL_NAME="${2:-$DEFAULT_MODEL_NAME}"
OUTPUT_APK_NAME="${3:-$DEFAULT_OUTPUT_NAME}"
DATA_DIR="${MODEL_DIR}/espeak-ng-data"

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

warning() {
  echo -e "${YELLOW}WARNING: $*${RESET}"
}

cleanup() {
  log "Cleaning up temporary files..."
  # Restore original files if they exist
  if [ -f "${MAIN_ACTIVITY}.bak" ]; then
    mv "${MAIN_ACTIVITY}.bak" "${MAIN_ACTIVITY}"
    log "Restored original MainActivity.kt"
  fi
  
  if [ -f "${GRADLE_PROPERTIES}.bak" ]; then
    mv "${GRADLE_PROPERTIES}.bak" "${GRADLE_PROPERTIES}"
    log "Restored original gradle.properties"
  fi
}

# Display build configuration
print_config() {
  echo -e "${BLUE}======= Build Configuration =======${RESET}"
  echo -e "Model Directory: ${GREEN}${MODEL_DIR}${RESET}"
  echo -e "Model File:      ${GREEN}${MODEL_NAME}${RESET}"
  echo -e "Data Directory:  ${GREEN}${DATA_DIR}${RESET}"
  echo -e "Output APK:      ${GREEN}${OUTPUT_DIR}/${OUTPUT_APK_NAME}${RESET}"
  echo -e "${BLUE}==================================${RESET}"
}

# Set up trap to ensure cleanup happens even if script fails
trap cleanup EXIT

# Check if required files exist
if [ ! -d "${ANDROID_DIR}" ]; then
  error "Android project directory not found at ${ANDROID_DIR}!"
  exit 1
fi

# Check if model directory exists
if [ ! -d "${EXTRACTED_DIR}/assets/${MODEL_DIR}" ]; then
  warning "Model directory '${EXTRACTED_DIR}/assets/${MODEL_DIR}' not found!"
  warning "The build might fail if the model files are not available."
  read -p "Do you want to continue? (y/n) " -n 1 -r
  echo
  if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    log "Build canceled by user."
    exit 0
  fi
fi

# Print configuration and ask for confirmation
print_config
read -p "Proceed with this configuration? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
  log "Build canceled by user."
  exit 0
fi

log "Starting the build process..."

# Step 1: Configure the app
log "Step 1: Configuring the app..."

# Backup the original files
log "Backing up original files..."
cp "${MAIN_ACTIVITY}" "${MAIN_ACTIVITY}.bak"
cp "${GRADLE_PROPERTIES}" "${GRADLE_PROPERTIES}.bak" 2>/dev/null || true

# Update the model configuration using awk
log "Updating model configuration..."
awk '{
  gsub(/modelDir = null/, "modelDir = \"'${MODEL_DIR}'\"");
  gsub(/modelName = null/, "modelName = \"'${MODEL_NAME}'\"");
  gsub(/dataDir = null/, "dataDir = \"'${DATA_DIR}'\"");
  print
}' "${MAIN_ACTIVITY}" > "${MAIN_ACTIVITY}.new"
mv "${MAIN_ACTIVITY}.new" "${MAIN_ACTIVITY}"

# Show the changes
log "Configuration changes:"
git diff "${MAIN_ACTIVITY}" || true

# Step 2: Configure Gradle
log "Step 2: Configuring Gradle build..."
awk '{
  gsub(/org.gradle.jvmargs=-Xmx[0-9]+m/, "org.gradle.jvmargs=-Xmx'${GRADLE_MEMORY}'");
  print
}' "${GRADLE_PROPERTIES}" > "${GRADLE_PROPERTIES}.new"
mv "${GRADLE_PROPERTIES}.new" "${GRADLE_PROPERTIES}"

# Step 3: Build the APK
log "Step 3: Building the APK..."
cd "${ANDROID_DIR}"

# Build the APK
log "Running Gradle build..."
./gradlew --no-daemon clean assembleDebug || {
  error "Gradle build failed!"
  exit 1
}

cd "${SCRIPT_DIR}"

# Step 4: Copy and verify the APK
log "Step 4: Copying the APK..."
mkdir -p "${OUTPUT_DIR}"
APK_SOURCE="${ANDROID_DIR}/app/build/outputs/apk/debug/app-debug.apk"
APK_DESTINATION="${OUTPUT_DIR}/${OUTPUT_APK_NAME}"

if [ ! -f "${APK_SOURCE}" ]; then
  error "APK not found at ${APK_SOURCE}!"
  exit 1
fi

cp "${APK_SOURCE}" "${APK_DESTINATION}"

if [ -f "${APK_DESTINATION}" ]; then
  APK_SIZE=$(du -h "${APK_DESTINATION}" | cut -f1)
  success "Build process completed successfully!"
  success "APK created: ${APK_DESTINATION} (${APK_SIZE})"
else
  error "Failed to copy APK to destination!"
  exit 1
fi 