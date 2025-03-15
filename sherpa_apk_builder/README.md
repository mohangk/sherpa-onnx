# Sherpa ONNX TTS APK Builder

This directory contains scripts to build custom APKs for the Sherpa ONNX TTS Android application.

## Quick Start

To build the APK with default settings:

```bash
./build.sh
```

To build with custom settings:

```bash
./build.sh -m your-model-dir -f your-model-file.onnx -o your-output.apk
```

## Available Scripts

### build.sh

The main entry point script with a user-friendly command-line interface.

```bash
# Usage
./build.sh [options]

# Options
  -m, --model DIR       Model directory (default: vits-piper-en_US-norman-medium)
  -f, --file NAME       Model file name (default: en_US-norman-medium.onnx)
  -o, --output NAME     Output APK name (default: sherpa-onnx-tts-custom.apk)
  -h, --help            Show this help message

# Examples
./build.sh                                  # Build with default settings
./build.sh -m my-model -f model.onnx -o my-app.apk  # Build with custom settings
```

### build-model.sh

The core build script that handles the actual build process. This script is called by `build.sh` but can also be used directly.

```bash
# Usage
./build-model.sh [model_dir] [model_name] [output_name]

# Examples
./build-model.sh                                                # Default settings
./build-model.sh vits-piper-en_US-norman-medium en_US-norman-medium.onnx norman-tts.apk  # Custom settings
```

### setup-android-env.sh

Script for setting up the Android build environment.

### download-prebuilt-apk.sh

Script for downloading pre-built APKs and extracting necessary files.

## Directory Structure

```
sherpa_apk_builder/
├── apks/                  # Directory for generated APKs
├── build.sh               # Main entry point script
├── build-model.sh         # Core build script
├── download-prebuilt-apk.sh  # Script to download pre-built APKs
├── extracted/             # Extracted files from APKs
│   ├── assets/            # Model files
│   └── lib/               # Native libraries
├── README.md              # This documentation
└── setup-android-env.sh   # Script to set up the Android environment
```

**Note:** The `extracted` directory is created by the `download-prebuilt-apk.sh` script and contains the model files and libraries needed for building the APK.

## Build Process

The build process consists of the following steps:

1. **Configuration**: The script configures the app by modifying the `MainActivity.kt` file to use the specified model.
2. **Gradle Setup**: Configures Gradle with appropriate memory settings.
3. **Build**: Runs the Gradle build to create the APK.
4. **Packaging**: Copies the APK to the `apks` directory with the specified name.
5. **Cleanup**: Restores original files to their initial state.

## Requirements

- Android SDK installed and configured
- Gradle
- Bash shell
- Model files in the `extracted/assets/` directory (created by running `download-prebuilt-apk.sh`)

## Troubleshooting

If you encounter build issues:

1. Check that the model files exist in the correct location
2. Ensure you have sufficient memory for the Gradle build
3. Check the Android SDK path in the project
4. Look for error messages in the build output

## Output

The built APKs will be placed in the `apks` directory with the specified name. 