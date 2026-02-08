# Telegram Fork Setup Guide

This guide walks you through setting up your development environment for the Telegram Android fork.

## Prerequisites

Before you begin, ensure you have the following installed:

### Required Software

| Tool | Required Version | Installation |
|------|-----------------|--------------|
| **Android Studio** | Latest stable (Hedgehog+) | [Download](https://developer.android.com/studio) |
| **JDK** | 17+ | Bundled with Android Studio or [Download](https://adoptium.net/) |
| **Git** | Latest | [Download](https://git-scm.com/) |
| **Python** | 3.x | [Download](https://www.python.org/) |

### Android SDK Components

Install these via Android Studio SDK Manager:

- Android SDK Platform 34 (target)
- Android SDK Platform 21 (minimum)
- Android SDK Build-Tools 34.x
- Android NDK r21 or later
- CMake 3.18+

## Step 1: Environment Setup

### 1.1 Configure Android Studio

1. Open Android Studio
2. Go to `Tools > SDK Manager`
3. Under `SDK Platforms`, check:
   - Android 14.0 (API 34)
   - Android 5.0 (API 21)
4. Under `SDK Tools`, check:
   - Android SDK Build-Tools
   - NDK (Side by side)
   - CMake
   - Android SDK Command-line Tools

### 1.2 Set Environment Variables

#### Linux/macOS
Add to your `~/.bashrc` or `~/.zshrc`:

```bash
export ANDROID_HOME=$HOME/Android/Sdk
export PATH=$PATH:$ANDROID_HOME/platform-tools
export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin
```

#### Windows
Add to System Environment Variables:

```
ANDROID_HOME=C:\Users\YourUsername\AppData\Local\Android\Sdk
Path=%Path%;%ANDROID_HOME%\platform-tools
```

## Step 2: Obtain Telegram API Credentials

You **must** obtain API credentials to connect to Telegram servers:

1. Visit [my.telegram.org](https://my.telegram.org)
2. Log in with your phone number
3. Go to "API Development Tools"
4. Fill in the application details:
   - App title: Your app name
   - Short name: Unique identifier
   - Platform: Android
   - Description: Brief description
5. Click "Create Application"
6. Save your credentials:
   - **api_id** (integer, e.g., 12345678)
   - **api_hash** (string, e.g., "0123456789abcdef0123456789abcdef")

⚠️ **IMPORTANT**: Keep these credentials secure! Do NOT commit them to version control.

## Step 3: Fork Telegram Source

### Option A: Fork Telegram-FOSS (Recommended)

Telegram-FOSS is a fully open-source variant without proprietary dependencies.

```bash
# Fork the repository on GitHub first
# https://github.com/Telegram-FOSS-Team/Telegram-FOSS

# Then clone your fork
git clone --recurse-submodules https://github.com/YOUR_USERNAME/YOUR_FORK.git
cd YOUR_FORK
```

### Option B: Fork Nicegram

Nicegram includes additional features and enhancements.

```bash
# Fork the repository on GitHub first
# https://github.com/nicegram/Nicegram-Android

# Then clone your fork
git clone --recurse-submodules https://github.com/YOUR_USERNAME/YOUR_FORK.git
cd YOUR_FORK
```

### Option C: Official Telegram Source

Download directly from telegram.org:

```bash
# Visit https://telegram.org/apps#source-code
# Download and extract the source tarball
# Initialize git repository
git init
git add .
git commit -m "Initial import of Telegram source"
```

## Step 4: Initial Build Verification

Before making ANY changes, verify the project builds:

### 4.1 Open in Android Studio

1. Open Android Studio
2. Select `File > Open`
3. Navigate to the cloned repository
4. Wait for Gradle sync to complete

### 4.2 Resolve Dependencies

Android Studio will automatically:
- Download required Gradle dependencies
- Index the project
- Configure the build system

If you encounter errors:
- Check SDK/NDK installation
- Verify internet connection for dependency downloads
- Check `local.properties` for correct SDK path

### 4.3 Build the Project

**Option 1: Using Android Studio**
- Select `Build > Make Project` (Ctrl+F9 / Cmd+F9)
- Wait for build to complete
- Check for errors in the Build panel

**Option 2: Using Command Line**

```bash
# Linux/macOS
./gradlew assembleDebug

# Windows
gradlew.bat assembleDebug
```

Expected output:
```
BUILD SUCCESSFUL in Xm Ys
```

### 4.4 Run on Device/Emulator

1. Connect Android device with USB debugging enabled, OR
2. Start an Android emulator from AVD Manager
3. Click the "Run" button (▶) in Android Studio
4. Select target device
5. Wait for installation and launch

✅ **Checkpoint**: If the app launches successfully, you're ready to proceed with customization!

## Common Issues

### NDK Not Found

**Error**: `NDK not configured`

**Solution**:
1. Open SDK Manager in Android Studio
2. Go to SDK Tools tab
3. Check "NDK (Side by side)"
4. Click Apply

Or manually set in `local.properties`:
```properties
ndk.dir=/path/to/android-sdk/ndk/21.4.7075529
```

### CMake Errors

**Error**: `CMake X.XX.X or higher is required`

**Solution**:
1. Install CMake via SDK Manager
2. Or set path in `local.properties`:
```properties
cmake.dir=/path/to/cmake
```

### Out of Memory

**Error**: `Out of memory: Java heap space`

**Solution**: Add to `gradle.properties`:
```properties
org.gradle.jvmargs=-Xmx4g -XX:MaxMetaspaceSize=512m
```

### Dependency Resolution Failed

**Error**: `Could not resolve dependency`

**Solution**:
```bash
# Clear Gradle cache
rm -rf ~/.gradle/caches/

# Rebuild
./gradlew clean assembleDebug --refresh-dependencies
```

### Submodules Not Initialized

**Error**: Missing native dependencies

**Solution**:
```bash
git submodule update --init --recursive
```

## Next Steps

Once you've successfully built the unmodified source:

1. ✅ Proceed to [Branding Customization](02-BRANDING.md)
2. Configure your app identity
3. Apply visual customizations
4. Build your custom APK

## Additional Resources

- [Android Developer Documentation](https://developer.android.com/docs)
- [Telegram API Documentation](https://core.telegram.org/api)
- [Gradle Build Configuration](https://developer.android.com/build)
- [Android Studio User Guide](https://developer.android.com/studio/intro)
