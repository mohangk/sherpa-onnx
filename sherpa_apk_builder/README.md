# Sherpa ONNX TTS APK Builder

This directory contains scripts to build custom APKs for the Sherpa ONNX Text-to-Speech (TTS) demo app with different TTS models.

## Overview

The Sherpa ONNX TTS APK Builder provides a streamlined way to:

1. Download pre-trained TTS models from the Sherpa ONNX GitHub releases
2. Extract native libraries from pre-built APKs
3. Build custom APKs with these models
4. Test different TTS voices on Android devices

## Prerequisites

- Bash shell environment
- Android SDK and NDK installed
- Gradle for building Android projects
- curl for downloading models and APKs
- Internet connection for downloading resources
- unzip for extracting APKs

## Directory Structure

```
sherpa_apk_builder/
├── README.md                 # This documentation
├── build.sh                  # Main build script
├── check-apk.sh              # Script to check APK contents
├── download-model.sh         # Script to download and extract models
├── download-prebuilt-apk.sh  # Script to download pre-built APKs for native libraries
├── setup-android-env.sh      # Script to set up the Android environment
├── extracted/                # Directory for extracted files
│   ├── assets/               # Model assets directory
│   │   └── model-name/       # Model-specific directory
│   └── lib/                  # Native libraries directory
├── pretrained-models/        # Directory for downloaded model archives
└── apks/                     # Output directory for built APKs
```

## Available Models

Some of the available models include:

- `kokoro-en-v0_19` - English voice model (default)
- `vits-piper-en_US-norman-medium` - English voice model (Norman voice)
- `vits-zh-aishell3` - Chinese voice model

For a complete list of available models, check the [Sherpa ONNX TTS Models](https://github.com/k2-fsa/sherpa-onnx/releases/tag/tts-models) release page.

## Usage

### Complete Workflow

The complete workflow for building a custom APK is:

1. Download a pre-built APK to extract native libraries using `download-prebuilt-apk.sh`
2. Download a TTS model using `download-model.sh`
3. Build the APK with the downloaded model using `build.sh`
4. Optionally check the APK contents using `check-apk.sh`

### Downloading Pre-built APK for Native Libraries

Before building a custom APK, you need to extract the native libraries from a pre-built APK:

```bash
./download-prebuilt-apk.sh [-m MODEL_NAME] [-l]
```

Options:
- `-m, --model NAME` - Model name of the pre-built APK to download (default: vits-piper-en_US-norman-medium)
- `-l, --list` - List available models
- `-h, --help` - Show help message

Examples:
```bash
# Download default pre-built APK and extract libraries
./download-prebuilt-apk.sh

# List available pre-built APKs
./download-prebuilt-apk.sh -l

# Download a specific pre-built APK
./download-prebuilt-apk.sh -m vits-piper-en_US-amy-medium
```

### Downloading a Model

To download a TTS model:

```bash
./download-model.sh -m MODEL_NAME [-o OUTPUT_DIR] [-c]
```

Options:
- `-m, --model NAME` - Model name to download (default: kokoro-en-v0_19)
- `-o, --output DIR` - Output directory (default: extracted/assets)
- `-c, --copy` - Copy model files to Android project assets directory
- `-h, --help` - Show help message

Examples:
```bash
# Download default model (kokoro-en-v0_19)
./download-model.sh

# Download Chinese voice model
./download-model.sh -m vits-zh-aishell3

# Download and copy to Android project
./download-model.sh -m kokoro-en-v0_19 -c
```

### Building an APK

To build an APK with a specific model:

```bash
./build.sh -m MODEL_NAME [-f MODEL_FILE] [-o OUTPUT_APK] [-y]
```

Options:
- `-m, --model NAME` - Model name to use (default: kokoro-en-v0_19)
- `-f, --file NAME` - Model file name (default: model.onnx)
- `-o, --output NAME` - Output APK name (default: sherpa-onnx-tts-demo.apk)
- `-y, --yes` - Skip confirmation prompts
- `-h, --help` - Show help message

Examples:
```bash
# Build with default model (kokoro-en-v0_19)
./build.sh

# Build with Norman voice model
./build.sh -m vits-piper-en_US-norman-medium -o norman.apk

# Build with Kokoro model and custom output name
./build.sh -m kokoro-en-v0_19 -f model.onnx -o kokoro.apk
```

### Checking APK Contents

To check the contents of a built APK:

```bash
./check-apk.sh -a APK_FILE [-m MODEL_NAME]
```

Options:
- `-a, --apk FILE` - APK file to check (required)
- `-m, --model NAME` - Model name to check for (optional)
- `-h, --help` - Show help message

Examples:
```bash
# Check an APK file
./check-apk.sh -a apks/sherpa-onnx-tts-demo.apk

# Check an APK file for a specific model
./check-apk.sh -a apks/kokoro.apk -m kokoro-en-v0_19
```

## Complete Workflow Example

To build a custom APK from scratch:

```bash
# 1. Download a pre-built APK to extract native libraries
./download-prebuilt-apk.sh

# 2. Download the model
./download-model.sh -m kokoro-en-v0_19 -c

# 3. Build the APK
./build.sh -m kokoro-en-v0_19 -o kokoro.apk

# 4. Check the APK contents
./check-apk.sh -a apks/kokoro.apk -m kokoro-en-v0_19
```

## Troubleshooting

### Native Libraries Not Found

If you encounter errors about missing native libraries, make sure you've run the `download-prebuilt-apk.sh` script first to extract the necessary libraries.

### Model Not Found

If you see an error like "Model directory not found", make sure you've downloaded the model first:

```bash
./download-model.sh -m MODEL_NAME
```

### Build Fails

If the build fails, check:
1. Android SDK and NDK are properly installed
2. The model files are correctly extracted
3. The model file name is correct (use `-f` option if different from default)
4. Native libraries are properly extracted from a pre-built APK

### APK Contains Wrong Model

If the APK contains the wrong model or no model at all:
1. Use the `check-apk.sh` script to verify the APK contents
2. Make sure the model was correctly copied to the Android project
3. Try rebuilding with the `-y` option to skip confirmations

## License

This project is licensed under the same license as the Sherpa ONNX project. 