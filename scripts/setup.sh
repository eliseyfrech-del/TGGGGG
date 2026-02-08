#!/bin/bash

# Telegram Fork Setup Script
# This script helps set up your development environment

set -e

echo "======================================"
echo "Telegram Fork Setup Script"
echo "======================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Print colored message
print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

# Check prerequisites
echo "Checking prerequisites..."
echo ""

# Check Java
if command_exists java; then
    JAVA_VERSION=$(java -version 2>&1 | awk -F '"' '/version/ {print $2}')
    print_status "Java found: $JAVA_VERSION"
else
    print_error "Java not found. Please install JDK 17+"
    exit 1
fi

# Check Android SDK
if [ -n "$ANDROID_HOME" ]; then
    print_status "Android SDK found at: $ANDROID_HOME"
else
    print_warning "ANDROID_HOME not set. Please set it to your Android SDK path"
fi

# Check Git
if command_exists git; then
    GIT_VERSION=$(git --version | awk '{print $3}')
    print_status "Git found: $GIT_VERSION"
else
    print_error "Git not found. Please install Git"
    exit 1
fi

# Check Python
if command_exists python3; then
    PYTHON_VERSION=$(python3 --version | awk '{print $2}')
    print_status "Python found: $PYTHON_VERSION"
else
    print_warning "Python not found. Some build scripts may not work"
fi

echo ""
echo "======================================"
echo "Environment Configuration"
echo "======================================"
echo ""

# Check for local.properties
if [ ! -f "local.properties" ]; then
    print_warning "local.properties not found. Creating..."
    
    if [ -n "$ANDROID_HOME" ]; then
        echo "sdk.dir=$ANDROID_HOME" > local.properties
        
        # Find NDK
        if [ -d "$ANDROID_HOME/ndk" ]; then
            NDK_VERSION=$(ls -1 "$ANDROID_HOME/ndk" | head -n 1)
            if [ -n "$NDK_VERSION" ]; then
                echo "ndk.dir=$ANDROID_HOME/ndk/$NDK_VERSION" >> local.properties
                print_status "NDK found: $NDK_VERSION"
            fi
        else
            print_warning "NDK not found. Please install it via Android Studio SDK Manager"
        fi
        
        print_status "local.properties created"
    else
        print_error "Cannot create local.properties - ANDROID_HOME not set"
    fi
else
    print_status "local.properties exists"
fi

# Check for API credentials
echo ""
echo "======================================"
echo "API Credentials"
echo "======================================"
echo ""

if [ -f "gradle.properties" ] && grep -q "TG_API_ID" gradle.properties; then
    print_status "API credentials found in gradle.properties"
else
    print_warning "API credentials not configured"
    echo ""
    echo "To configure API credentials:"
    echo "1. Visit https://my.telegram.org"
    echo "2. Log in and go to 'API Development Tools'"
    echo "3. Create an application and get your api_id and api_hash"
    echo "4. Add them to gradle.properties (see gradle.properties.example)"
fi

# Check for keystore (release builds)
echo ""
echo "======================================"
echo "Release Keystore"
echo "======================================"
echo ""

if [ -f "keystore.properties" ]; then
    print_status "keystore.properties found"
    
    KEYSTORE_FILE=$(grep "storeFile=" keystore.properties | cut -d'=' -f2)
    if [ -f "$KEYSTORE_FILE" ]; then
        print_status "Keystore file found: $KEYSTORE_FILE"
    else
        print_warning "Keystore file not found: $KEYSTORE_FILE"
    fi
else
    print_warning "keystore.properties not found (needed for release builds)"
    echo ""
    echo "To create a release keystore, run:"
    echo "  ./scripts/generate-keystore.sh"
fi

# Initialize git submodules
echo ""
echo "======================================"
echo "Git Submodules"
echo "======================================"
echo ""

if [ -f ".gitmodules" ]; then
    print_status "Initializing git submodules..."
    git submodule update --init --recursive
    print_status "Submodules initialized"
else
    print_warning "No git submodules found"
fi

# Check Gradle wrapper
echo ""
echo "======================================"
echo "Gradle"
echo "======================================"
echo ""

if [ -f "gradlew" ]; then
    print_status "Gradle wrapper found"
    chmod +x gradlew
    print_status "Made gradlew executable"
else
    print_warning "Gradle wrapper not found"
fi

# Summary
echo ""
echo "======================================"
echo "Setup Summary"
echo "======================================"
echo ""

ALL_GOOD=true

if ! command_exists java; then
    print_error "Java not installed"
    ALL_GOOD=false
fi

if [ -z "$ANDROID_HOME" ]; then
    print_warning "ANDROID_HOME not set"
    ALL_GOOD=false
fi

if [ ! -f "gradle.properties" ] || ! grep -q "TG_API_ID" gradle.properties 2>/dev/null; then
    print_warning "API credentials not configured"
    ALL_GOOD=false
fi

if $ALL_GOOD; then
    echo ""
    print_status "Setup complete! You're ready to build."
    echo ""
    echo "Next steps:"
    echo "1. Configure API credentials in gradle.properties"
    echo "2. Run: ./gradlew assembleDebug"
    echo "3. See docs/01-SETUP.md for detailed instructions"
else
    echo ""
    print_warning "Setup incomplete. Please address the warnings above."
    echo ""
    echo "For detailed setup instructions, see:"
    echo "  docs/01-SETUP.md"
fi

echo ""
