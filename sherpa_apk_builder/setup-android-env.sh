#!/usr/bin/env bash
#
# Script to set up Android SDK and NDK environment

set -e

# Get the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Define directories
ANDROID_HOME="$HOME/Android/Sdk"
CMDLINE_TOOLS_DIR="$ANDROID_HOME/cmdline-tools"
LATEST_DIR="$CMDLINE_TOOLS_DIR/latest"
NDK_VERSION="25.2.9519653"  # A stable version compatible with most projects

echo "Setting up Android SDK and NDK environment..."

# Create directories
mkdir -p "$ANDROID_HOME"
mkdir -p "$CMDLINE_TOOLS_DIR"

# Check if command line tools are already installed
if [ ! -d "$LATEST_DIR" ]; then
  echo "Downloading Android command line tools..."
  
  # Download the command line tools
  CMDLINE_TOOLS_URL="https://dl.google.com/android/repository/commandlinetools-mac-9477386_latest.zip"
  TEMP_DIR=$(mktemp -d)
  
  curl -L "$CMDLINE_TOOLS_URL" -o "$TEMP_DIR/cmdline-tools.zip"
  unzip -q "$TEMP_DIR/cmdline-tools.zip" -d "$TEMP_DIR"
  
  # Move to the correct location
  mkdir -p "$CMDLINE_TOOLS_DIR/latest"
  mv "$TEMP_DIR/cmdline-tools"/* "$CMDLINE_TOOLS_DIR/latest"
  
  # Clean up
  rm -rf "$TEMP_DIR"
fi

# Set environment variables
export ANDROID_SDK_ROOT="$ANDROID_HOME"
export PATH="$LATEST_DIR/bin:$PATH"

# Accept licenses
echo "Accepting Android SDK licenses..."
yes | sdkmanager --licenses > /dev/null 2>&1 || true

# Install required packages
echo "Installing required Android SDK packages..."
sdkmanager "platform-tools" "platforms;android-33" "build-tools;33.0.2" "ndk;$NDK_VERSION"

# Set NDK path
export ANDROID_NDK="$ANDROID_HOME/ndk/$NDK_VERSION"

echo "Android SDK and NDK setup complete."
echo ""
echo "Please set the following environment variables:"
echo "export ANDROID_SDK_ROOT=\"$ANDROID_HOME\""
echo "export ANDROID_NDK=\"$ANDROID_NDK\""
echo ""
echo "You can add these to your ~/.bashrc or ~/.zshrc file for permanent use."

# Return to the original directory
cd "${SCRIPT_DIR}" 