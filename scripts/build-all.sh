#!/bin/bash

# Build all variants
# This script builds debug and release versions of the app

set -e

echo "======================================"
echo "Building All Variants"
echo "======================================"
echo ""

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_section() {
    echo ""
    echo "======================================"
    echo "$1"
    echo "======================================"
    echo ""
}

# Clean
print_section "Cleaning Build"
./gradlew clean

# Build Debug
print_section "Building Debug APK"
./gradlew assembleDebug --stacktrace

if [ $? -eq 0 ]; then
    print_status "Debug APK built successfully"
    DEBUG_APK=$(find TMessagesProj/build/outputs/apk/debug -name "*.apk" | head -n 1)
    if [ -n "$DEBUG_APK" ]; then
        DEBUG_SIZE=$(du -h "$DEBUG_APK" | cut -f1)
        echo "  Location: $DEBUG_APK"
        echo "  Size: $DEBUG_SIZE"
    fi
else
    echo "Debug build failed!"
    exit 1
fi

# Build Release (if keystore exists)
if [ -f "keystore.properties" ]; then
    print_section "Building Release APK"
    ./gradlew assembleRelease --stacktrace
    
    if [ $? -eq 0 ]; then
        print_status "Release APK built successfully"
        RELEASE_APK=$(find TMessagesProj/build/outputs/apk/release -name "*.apk" | head -n 1)
        if [ -n "$RELEASE_APK" ]; then
            RELEASE_SIZE=$(du -h "$RELEASE_APK" | cut -f1)
            echo "  Location: $RELEASE_APK"
            echo "  Size: $RELEASE_SIZE"
            
            # Verify signature
            echo ""
            echo "Verifying signature..."
            jarsigner -verify -verbose -certs "$RELEASE_APK" | grep "jar verified" && print_status "APK signature verified"
        fi
    else
        echo "Release build failed!"
        exit 1
    fi
    
    print_section "Building Release AAB"
    ./gradlew bundleRelease --stacktrace
    
    if [ $? -eq 0 ]; then
        print_status "Release AAB built successfully"
        RELEASE_AAB=$(find TMessagesProj/build/outputs/bundle/release -name "*.aab" | head -n 1)
        if [ -n "$RELEASE_AAB" ]; then
            AAB_SIZE=$(du -h "$RELEASE_AAB" | cut -f1)
            echo "  Location: $RELEASE_AAB"
            echo "  Size: $AAB_SIZE"
        fi
    fi
else
    print_section "Skipping Release Build"
    echo -e "${YELLOW}[!]${NC} keystore.properties not found"
    echo "Release builds require a signing keystore."
    echo "Run: ./scripts/generate-keystore.sh"
fi

# Summary
print_section "Build Summary"
echo "Debug APK: ✓"
if [ -f "keystore.properties" ]; then
    echo "Release APK: ✓"
    echo "Release AAB: ✓"
else
    echo "Release builds: Skipped (no keystore)"
fi

echo ""
print_status "All builds completed!"
echo ""
