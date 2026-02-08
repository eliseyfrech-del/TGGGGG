#!/bin/bash

# Generate Android Release Keystore
# This script helps create a keystore for signing release APKs

set -e

echo "======================================"
echo "Android Keystore Generator"
echo "======================================"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

# Check if keytool exists
if ! command -v keytool >/dev/null 2>&1; then
    print_error "keytool not found. Please install JDK."
    exit 1
fi

# Check if keystore already exists
if [ -f "release-keystore.jks" ]; then
    print_warning "release-keystore.jks already exists!"
    read -p "Overwrite? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Aborted."
        exit 0
    fi
    rm -f release-keystore.jks
fi

# Gather information
echo "This will create a keystore for signing your release APKs."
echo "You'll need to remember these credentials - they CANNOT be recovered!"
echo ""

read -p "Enter keystore alias (e.g., my-app-key): " KEY_ALIAS
if [ -z "$KEY_ALIAS" ]; then
    print_error "Alias cannot be empty"
    exit 1
fi

# Generate keystore
echo ""
print_status "Generating keystore..."
echo ""

keytool -genkey -v \
    -keystore release-keystore.jks \
    -alias "$KEY_ALIAS" \
    -keyalg RSA \
    -keysize 2048 \
    -validity 10000

if [ $? -eq 0 ]; then
    print_status "Keystore created successfully!"
    
    # Create keystore.properties
    echo ""
    read -p "Create keystore.properties file? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        read -sp "Enter keystore password: " STORE_PASSWORD
        echo
        read -sp "Enter key password: " KEY_PASSWORD
        echo
        
        cat > keystore.properties << EOF
storeFile=../release-keystore.jks
storePassword=$STORE_PASSWORD
keyAlias=$KEY_ALIAS
keyPassword=$KEY_PASSWORD
EOF
        
        print_status "keystore.properties created"
        
        # Add to .gitignore if not already there
        if ! grep -q "keystore.properties" .gitignore 2>/dev/null; then
            echo "" >> .gitignore
            echo "# Keystore" >> .gitignore
            echo "*.jks" >> .gitignore
            echo "*.keystore" >> .gitignore
            echo "keystore.properties" >> .gitignore
            print_status "Added keystore files to .gitignore"
        fi
    fi
    
    echo ""
    echo "======================================"
    echo "IMPORTANT: Backup Your Keystore!"
    echo "======================================"
    echo ""
    echo "⚠️  Store these files securely:"
    echo "   - release-keystore.jks"
    echo "   - keystore.properties"
    echo ""
    echo "⚠️  If you lose your keystore, you CANNOT update your app"
    echo "   on Google Play Store!"
    echo ""
    echo "Recommended backup locations:"
    echo "  - Password manager (e.g., 1Password, LastPass)"
    echo "  - Encrypted cloud storage"
    echo "  - Secure offline storage"
    echo ""
    echo "✅ You can now build release APKs with:"
    echo "   ./gradlew assembleRelease"
    echo ""
else
    print_error "Keystore generation failed"
    exit 1
fi
