# Build Configuration & APK Generation Guide

This guide covers building your Telegram fork into distributable APK files, including debug and release builds.

## Build System Overview

The Telegram Android project uses Gradle as its build system. Understanding the build configuration is essential for creating production-ready APKs.

## Step 1: Understanding Build Variants

### Build Types

| Build Type | Purpose | Optimizations | Debugging |
|------------|---------|--------------|-----------|
| **Debug** | Development, testing | None | Enabled |
| **Release** | Production distribution | Full | Disabled |

### Product Flavors (Optional)

You can define multiple flavors for different versions:

```groovy
android {
    flavorDimensions "version"
    productFlavors {
        free {
            dimension "version"
            applicationIdSuffix ".free"
            versionNameSuffix "-free"
        }
        pro {
            dimension "version"
            applicationIdSuffix ".pro"
            versionNameSuffix "-pro"
        }
    }
}
```

## Step 2: Generate Signing Key

Release builds MUST be signed with a keystore for distribution.

### 2.1 Create Keystore

```bash
keytool -genkey -v -keystore release-keystore.jks \
  -alias your-app-key \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000
```

You'll be prompted for:
- **Keystore password**: Create a strong password
- **Key password**: Create a strong password (can be same as keystore)
- **Distinguished Name**: Your name and organization details

**Example**:
```
Enter keystore password: MyStrongPassword123!
Re-enter new password: MyStrongPassword123!
What is your first and last name?
  [Unknown]:  John Doe
What is the name of your organizational unit?
  [Unknown]:  Development
What is the name of your organization?
  [Unknown]:  YourCompany
What is the name of your City or Locality?
  [Unknown]:  San Francisco
What is the name of your State or Province?
  [Unknown]:  California
What is the two-letter country code for this unit?
  [Unknown]:  US
Is CN=John Doe, OU=Development, O=YourCompany, L=San Francisco, ST=California, C=US correct?
  [no]:  yes

Generating 2,048 bit RSA key pair and self-signed certificate (SHA256withRSA) with a validity of 10,000 days
```

### 2.2 Secure Your Keystore

⚠️ **CRITICAL**: 
- Never commit keystore to version control
- Store password securely (use password manager)
- Keep backups in secure location
- If lost, you cannot update your app on Play Store

Add to `.gitignore`:
```
*.jks
*.keystore
keystore.properties
```

### 2.3 Create Keystore Properties File

**File**: `keystore.properties` (in project root, NOT committed)

```properties
storeFile=../release-keystore.jks
storePassword=YourStorePassword
keyAlias=your-app-key
keyPassword=YourKeyPassword
```

## Step 3: Configure Build Script

### 3.1 Load Keystore Properties

**File**: `TMessagesProj/build.gradle`

```groovy
// Load keystore properties
def keystorePropertiesFile = rootProject.file("keystore.properties")
def keystoreProperties = new Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    compileSdkVersion 34
    buildToolsVersion "34.0.0"
    
    defaultConfig {
        applicationId "com.yourcompany.yourapp"
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
        
        vectorDrawables.useSupportLibrary = true
        
        ndk {
            abiFilters "armeabi-v7a", "arm64-v8a", "x86", "x86_64"
        }
    }
    
    signingConfigs {
        release {
            if (keystorePropertiesFile.exists()) {
                storeFile file(keystoreProperties['storeFile'])
                storePassword keystoreProperties['storePassword']
                keyAlias keystoreProperties['keyAlias']
                keyPassword keystoreProperties['keyPassword']
            }
        }
    }
    
    buildTypes {
        debug {
            debuggable true
            jniDebuggable false
            minifyEnabled false
            shrinkResources false
            proguardFiles getDefaultProguardFile('proguard-android.txt'), 'proguard-rules.pro'
        }
        
        release {
            debuggable false
            jniDebuggable false
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
            signingConfig signingConfigs.release
        }
    }
    
    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }
}
```

### 3.2 Configure ProGuard Rules

**File**: `TMessagesProj/proguard-rules.pro`

```proguard
# Keep BuildVars
-keep class org.telegram.messenger.BuildVars { *; }

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep Telegram classes
-keep class org.telegram.** { *; }
-keep class org.telegram.tgnet.** { *; }

# Keep serialization
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# Keep annotations
-keepattributes *Annotation*
-keepattributes Signature
-keepattributes Exceptions

# Remove logging
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
}
```

### 3.3 Optimize Gradle Performance

**File**: `gradle.properties`

```properties
# Enable Gradle daemon
org.gradle.daemon=true

# Increase memory
org.gradle.jvmargs=-Xmx4g -XX:MaxMetaspaceSize=512m -XX:+HeapDumpOnOutOfMemoryError

# Enable parallel execution
org.gradle.parallel=true

# Enable build cache
org.gradle.caching=true

# Enable configuration cache
org.gradle.configuration-cache=true

# AndroidX
android.useAndroidX=true
android.enableJetifier=true

# Enable R8 full mode
android.enableR8.fullMode=true
```

## Step 4: Build APK

### 4.1 Clean Build

Always start with a clean:

```bash
./gradlew clean
```

### 4.2 Build Debug APK

For testing and development:

```bash
./gradlew assembleDebug
```

Output location:
```
TMessagesProj/build/outputs/apk/debug/app-debug.apk
```

**Install directly**:
```bash
./gradlew installDebug
```

### 4.3 Build Release APK

For distribution:

```bash
./gradlew assembleRelease
```

Output location:
```
TMessagesProj/build/outputs/apk/release/app-release.apk
```

### 4.4 Build Android App Bundle (AAB)

For Google Play Store submission:

```bash
./gradlew bundleRelease
```

Output location:
```
TMessagesProj/build/outputs/bundle/release/app-release.aab
```

## Step 5: Build Verification

### 5.1 Check APK Contents

```bash
# List contents
unzip -l TMessagesProj/build/outputs/apk/release/app-release.apk

# Extract APK
unzip TMessagesProj/build/outputs/apk/release/app-release.apk -d apk_contents/

# Check native libraries
ls apk_contents/lib/
```

Expected native libraries:
- `arm64-v8a/` - 64-bit ARM
- `armeabi-v7a/` - 32-bit ARM
- `x86/` - 32-bit x86
- `x86_64/` - 64-bit x86

### 5.2 Verify Signing

```bash
# Check APK signature
jarsigner -verify -verbose -certs TMessagesProj/build/outputs/apk/release/app-release.apk

# Get certificate info
keytool -printcert -jarfile TMessagesProj/build/outputs/apk/release/app-release.apk
```

Expected output:
```
jar verified.
```

### 5.3 Analyze APK Size

```bash
# Using Android Studio
# Build > Analyze APK > Select app-release.apk

# Or command line
unzip -l app-release.apk | awk '{sum+=$4} END {print "Total size:", sum/1024/1024, "MB"}'
```

**Size optimization tips**:
- Enable ProGuard/R8
- Enable resource shrinking
- Use WebP images instead of PNG
- Remove unused languages
- Use APK splits for different architectures

## Step 6: APK Splits (Optional)

Reduce APK size by creating separate APKs per architecture.

**File**: `build.gradle`

```groovy
android {
    splits {
        abi {
            enable true
            reset()
            include "armeabi-v7a", "arm64-v8a", "x86", "x86_64"
            universalApk true
        }
    }
}
```

This creates:
- `app-arm64-v8a-release.apk`
- `app-armeabi-v7a-release.apk`
- `app-x86-release.apk`
- `app-x86_64-release.apk`
- `app-universal-release.apk`

## Step 7: Version Management

### 7.1 Semantic Versioning

Use format: `MAJOR.MINOR.PATCH`

- **MAJOR**: Breaking changes
- **MINOR**: New features, backward compatible
- **PATCH**: Bug fixes

Example: `1.2.3`

### 7.2 Version Code Strategy

Version code must be an integer that increases with each release.

**Strategy**: `MAJOR * 10000 + MINOR * 100 + PATCH`

```groovy
android {
    defaultConfig {
        versionCode 10203  // 1.2.3
        versionName "1.2.3"
    }
}
```

### 7.3 Automated Versioning

**Using Git tags**:

```groovy
def getVersionName() {
    try {
        def stdout = new ByteArrayOutputStream()
        exec {
            commandLine 'git', 'describe', '--tags', '--always'
            standardOutput = stdout
        }
        return stdout.toString().trim()
    } catch (ignored) {
        return "1.0.0"
    }
}

android {
    defaultConfig {
        versionName getVersionName()
    }
}
```

## Step 8: Build Troubleshooting

### Common Issues

#### Out of Memory

**Error**: `java.lang.OutOfMemoryError: Java heap space`

**Solution**: Increase heap size in `gradle.properties`:
```properties
org.gradle.jvmargs=-Xmx6g
```

#### NDK Build Failed

**Error**: `Could not find method ndk()`

**Solution**: Install NDK via SDK Manager or add to `local.properties`:
```properties
ndk.dir=/path/to/android-sdk/ndk/21.4.7075529
```

#### ProGuard Errors

**Error**: `Warning: can't find referenced class`

**Solution**: Add to `proguard-rules.pro`:
```proguard
-dontwarn org.package.name.**
-keep class org.package.name.** { *; }
```

#### Duplicate Classes

**Error**: `Duplicate class found`

**Solution**: Exclude duplicate dependencies in `build.gradle`:
```groovy
implementation('com.example:library:1.0') {
    exclude group: 'com.duplicate', module: 'module'
}
```

#### Missing Keystore

**Error**: `Keystore file not found`

**Solution**: Verify path in `keystore.properties` is correct relative to project root.

## Step 9: CI/CD Build Automation

See [GitHub Actions Workflow](.github/workflows/android-build.yml) for automated builds.

Key features:
- Build on every commit
- Run tests
- Generate artifacts
- Cache dependencies

## Build Checklist

### Pre-Build
- [ ] Updated version code
- [ ] Updated version name
- [ ] Keystore configured (release only)
- [ ] ProGuard rules tested
- [ ] Dependencies up to date
- [ ] Clean build performed

### Post-Build
- [ ] APK/AAB generated successfully
- [ ] Signature verified
- [ ] APK size acceptable
- [ ] Test on multiple devices
- [ ] Check for ProGuard issues
- [ ] Verify all features work
- [ ] Test release build thoroughly

### Release
- [ ] Changelog prepared
- [ ] Release notes written
- [ ] Screenshots updated
- [ ] Store listing updated
- [ ] APK/AAB uploaded
- [ ] Release tagged in git

## Next Steps

After successfully building your APK:

1. ✅ Proceed to [Testing Guide](05-TESTING.md)
2. Test on multiple devices and Android versions
3. Prepare for distribution

## Additional Resources

- [Android Build Configuration](https://developer.android.com/studio/build)
- [ProGuard Rules](https://www.guardsquare.com/manual/configuration/usage)
- [App Signing](https://developer.android.com/studio/publish/app-signing)
- [Gradle Build Optimization](https://developer.android.com/studio/build/optimize-your-build)
