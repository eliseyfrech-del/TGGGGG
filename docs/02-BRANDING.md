# Branding Customization Guide

This guide explains how to customize the Telegram fork with your own branding, including app name, package name, icons, and color scheme.

## Overview

Branding customization involves:
1. Changing the application package name
2. Updating the app name
3. Replacing app icons
4. Customizing colors and themes
5. Modifying splash screens
6. Removing Telegram-specific references

## Step 1: Change Application Package Name

### 1.1 Update build.gradle

**File**: `TMessagesProj/build.gradle`

Find and change the `applicationId`:

```groovy
android {
    defaultConfig {
        applicationId "com.yourcompany.yourapp"  // Changed from org.telegram.messenger
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
    }
}
```

### 1.2 Refactor Package Name

**Using Android Studio** (Recommended):

1. Open `TMessagesProj/src/main/java/`
2. Right-click on `org.telegram.messenger` package
3. Select `Refactor > Rename`
4. Choose "Rename package"
5. Enter your new package name: `com.yourcompany.yourapp`
6. Click "Refactor"
7. Review all changes in the preview
8. Confirm the refactoring

**Manual Method** (Not Recommended):

```bash
# This is tedious and error-prone
# Use Android Studio's refactoring instead
```

### 1.3 Update AndroidManifest.xml

**File**: `TMessagesProj/src/main/AndroidManifest.xml`

Verify the package attribute is updated:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.yourcompany.yourapp">
    <!-- ... -->
</manifest>
```

## Step 2: Change App Name

### 2.1 Update Default Strings

**File**: `TMessagesProj/src/main/res/values/strings.xml`

Find and change:

```xml
<resources>
    <string name="AppName">YourAppName</string>
    <string name="AppNameBeta">YourAppName Beta</string>
    
    <!-- Update other references -->
    <string name="app_name">YourAppName</string>
</resources>
```

### 2.2 Update Localized Strings

Update in all language-specific folders:
- `values-ar/strings.xml` (Arabic)
- `values-de/strings.xml` (German)
- `values-es/strings.xml` (Spanish)
- `values-fr/strings.xml` (French)
- `values-it/strings.xml` (Italian)
- `values-ja/strings.xml` (Japanese)
- `values-ko/strings.xml` (Korean)
- `values-pt/strings.xml` (Portuguese)
- `values-ru/strings.xml` (Russian)
- `values-zh/strings.xml` (Chinese)
- And more...

**Tip**: Search for "Telegram" across all `strings.xml` files and replace with your app name.

## Step 3: Replace App Icon

### 3.1 Prepare Icons

You need icons in multiple resolutions:

| Density | Size | Folder |
|---------|------|--------|
| MDPI | 48x48 | `mipmap-mdpi/` |
| HDPI | 72x72 | `mipmap-hdpi/` |
| XHDPI | 96x96 | `mipmap-xhdpi/` |
| XXHDPI | 144x144 | `mipmap-xxhdpi/` |
| XXXHDPI | 192x192 | `mipmap-xxxhdpi/` |

**Tools for Icon Generation**:
- [Android Asset Studio](https://romannurik.github.io/AndroidAssetStudio/)
- [App Icon Generator](https://appicon.co/)
- Android Studio Image Asset Studio

### 3.2 Using Android Studio Image Asset Studio (Recommended)

1. Right-click on `res` folder
2. Select `New > Image Asset`
3. Choose `Launcher Icons (Adaptive and Legacy)`
4. Configure:
   - **Foreground Layer**: Upload your icon
   - **Background Layer**: Choose color or image
   - **Legacy Icon**: Auto-generated or custom
5. Preview on different devices
6. Click "Next" then "Finish"

### 3.3 Manual Icon Replacement

Replace these files in `TMessagesProj/src/main/res/`:

```
mipmap-mdpi/ic_launcher.png
mipmap-hdpi/ic_launcher.png
mipmap-xhdpi/ic_launcher.png
mipmap-xxhdpi/ic_launcher.png
mipmap-xxxhdpi/ic_launcher.png
```

For adaptive icons (Android 8.0+):
```
mipmap-anydpi-v26/ic_launcher.xml
mipmap-anydpi-v26/ic_launcher_round.xml
```

### 3.4 Update Notification Icon

Replace notification icons (must be monochrome):

```
drawable-hdpi/notification.png
drawable-mdpi/notification.png
drawable-xhdpi/notification.png
drawable-xxhdpi/notification.png
```

## Step 4: Customize Color Scheme

### 4.1 Primary Colors

**File**: `TMessagesProj/src/main/res/values/colors.xml`

```xml
<resources>
    <color name="primary">#2196F3</color>          <!-- Main brand color -->
    <color name="primary_dark">#1976D2</color>     <!-- Darker variant -->
    <color name="accent">#FF4081</color>           <!-- Accent color -->
    
    <!-- Add your custom colors -->
    <color name="brand_primary">#YOUR_COLOR</color>
    <color name="brand_secondary">#YOUR_COLOR</color>
</resources>
```

### 4.2 Theme Customization

**File**: `TMessagesProj/src/main/java/org/telegram/ui/ActionBar/Theme.java`

This is the main theming engine. Key constants to modify:

```java
public class Theme {
    // Action Bar Colors
    public static int key_actionBarDefault = 0xff527da3;
    public static int key_actionBarDefaultIcon = 0xffffffff;
    
    // Chat Colors
    public static int key_chat_messagePanelBackground = 0xffffffff;
    public static int key_chat_inBubble = 0xffffffff;
    public static int key_chat_outBubble = 0xffe1ffc7;
    
    // Window Background
    public static int key_windowBackgroundWhite = 0xffffffff;
    
    // Customize these to match your brand colors
}
```

### 4.3 Material Theme

**File**: `TMessagesProj/src/main/res/values/themes.xml`

```xml
<resources>
    <style name="AppTheme" parent="Theme.AppCompat.Light.NoActionBar">
        <item name="colorPrimary">@color/primary</item>
        <item name="colorPrimaryDark">@color/primary_dark</item>
        <item name="colorAccent">@color/accent</item>
        <item name="android:windowBackground">@color/window_background</item>
    </style>
</resources>
```

## Step 5: Customize Splash Screen

### 5.1 Splash Background

**File**: `TMessagesProj/src/main/res/drawable/launch_background.xml`

```xml
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Background color -->
    <item android:drawable="@color/splash_background"/>
    
    <!-- Logo in center -->
    <item>
        <bitmap
            android:gravity="center"
            android:src="@drawable/splash_logo"/>
    </item>
</layer-list>
```

### 5.2 Replace Splash Logo

Add your logo:
- `drawable-hdpi/splash_logo.png`
- `drawable-xhdpi/splash_logo.png`
- `drawable-xxhdpi/splash_logo.png`
- `drawable-xxxhdpi/splash_logo.png`

Recommended size: 288x288dp

## Step 6: Remove Telegram-Specific References

### 6.1 Strings to Update

Search and replace across all files:

```bash
# Find all references to "Telegram"
grep -r "Telegram" TMessagesProj/src/main/res/values*/strings.xml

# Common strings to change:
# - About/Help text
# - Privacy Policy links
# - Terms of Service
# - Support contacts
# - Channel references
```

### 6.2 Update Links and References

**Files to check**:
- `AboutActivity.java` - About screen
- `PrivacySettingsActivity.java` - Privacy settings
- `HelpActivity.java` - Help/support
- `FAQActivity.java` - FAQ

Replace:
- `https://telegram.org` → Your website
- `https://t.me/telegram` → Your channel
- Support email addresses
- Privacy policy URL
- Terms of service URL

### 6.3 Remove Tips Channel

**File**: Search for "tips" references in settings

```java
// Find and remove/modify code that promotes Telegram tips channel
// Usually in SettingsActivity or similar
```

### 6.4 Update About Screen

**File**: `AboutActivity.java` or similar

Update:
- App description
- Developer information
- Version information
- Links to your website/social media

## Step 7: Configure API Credentials

### 7.1 Create Config File

**File**: `TMessagesProj/src/main/java/org/telegram/messenger/BuildVars.java`

```java
public class BuildVars {
    public static boolean DEBUG_VERSION = false;
    public static int BUILD_VERSION = 1;
    public static String BUILD_VERSION_STRING = "1.0.0";
    
    // Your API credentials from my.telegram.org
    public static int APP_ID = YOUR_API_ID;  // e.g., 12345678
    public static String APP_HASH = "YOUR_API_HASH";  // e.g., "abc123..."
    
    // Other configuration
    public static String PLAYSTORE_APP_URL = "https://play.google.com/store/apps/details?id=com.yourcompany.yourapp";
}
```

⚠️ **Security Note**: Never commit API credentials to public repositories!

### 7.2 Use Environment Variables (Better)

```java
public class BuildVars {
    public static int APP_ID = Integer.parseInt(System.getenv().getOrDefault("TG_API_ID", "0"));
    public static String APP_HASH = System.getenv().getOrDefault("TG_API_HASH", "");
}
```

In `gradle.properties` (add to `.gitignore`):
```properties
TG_API_ID=12345678
TG_API_HASH=your_api_hash_here
```

In `build.gradle`:
```groovy
android {
    defaultConfig {
        buildConfigField "int", "API_ID", project.hasProperty("TG_API_ID") ? project.property("TG_API_ID") : "0"
        buildConfigField "String", "API_HASH", project.hasProperty("TG_API_HASH") ? "\"${project.property('TG_API_HASH')}\"" : "\"\""
    }
}
```

## Step 8: Build and Test

### 8.1 Clean Build

```bash
./gradlew clean
```

### 8.2 Build Debug APK

```bash
./gradlew assembleDebug
```

### 8.3 Install and Test

```bash
adb install TMessagesProj/build/outputs/apk/debug/app-debug.apk
```

### 8.4 Verify Changes

Check that:
- ✅ App name displays correctly in launcher
- ✅ App icon is your custom icon
- ✅ Splash screen shows your branding
- ✅ Colors match your brand
- ✅ No "Telegram" references in visible UI
- ✅ About screen shows your information

## Branding Checklist

- [ ] Package name changed
- [ ] Application ID updated in build.gradle
- [ ] App name changed in all strings.xml files
- [ ] App icon replaced (all densities)
- [ ] Notification icon replaced
- [ ] Adaptive icons configured
- [ ] Primary colors customized
- [ ] Theme colors updated
- [ ] Splash screen customized
- [ ] Telegram references removed from UI
- [ ] Links updated (website, support, privacy)
- [ ] About screen customized
- [ ] API credentials configured
- [ ] Debug build successful
- [ ] App installs and launches correctly

## Next Steps

Once branding is complete:

1. ✅ Proceed to [Backend Configuration](03-BACKEND.md)
2. Choose between Telegram servers or your own backend
3. Configure build for release
4. Test all features thoroughly

## Additional Resources

- [Android Branding Guidelines](https://developer.android.com/distribute/marketing-tools/brand-guidelines)
- [Material Design Color Tool](https://material.io/resources/color/)
- [Icon Design Guidelines](https://developer.android.com/guide/practices/ui_guidelines/icon_design)
