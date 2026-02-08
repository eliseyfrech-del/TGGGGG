# Testing & Quality Assurance Guide

This guide covers comprehensive testing strategies for your Telegram fork before distribution.

## Testing Overview

Testing phases:
1. **Unit Testing** - Test individual components
2. **Integration Testing** - Test feature interactions
3. **UI Testing** - Test user interface
4. **Manual Testing** - Test user scenarios
5. **Performance Testing** - Test speed and battery
6. **Security Testing** - Test vulnerabilities

## Phase 1: Automated Testing

### 1.1 Unit Tests

Run existing unit tests:

```bash
./gradlew test
```

Example test:

```java
@Test
public void testMessageSending() {
    MessagesController controller = new MessagesController(accountNum);
    MessageObject message = controller.sendMessage("Test", chatId);
    assertNotNull(message);
    assertEquals("Test", message.messageText);
}
```

### 1.2 Instrumentation Tests

Run on device/emulator:

```bash
./gradlew connectedAndroidTest
```

### 1.3 UI Tests with Espresso

```java
@Test
public void testChatScreen() {
    onView(withId(R.id.chat_list))
        .check(matches(isDisplayed()));
    
    onView(withId(R.id.fab))
        .perform(click());
    
    onView(withId(R.id.search_field))
        .check(matches(isDisplayed()));
}
```

## Phase 2: Manual Testing Checklist

### 2.1 Registration & Authentication

- [ ] **First Launch**
  - [ ] Splash screen displays correctly
  - [ ] App requests permissions appropriately
  - [ ] Welcome screen appears

- [ ] **Phone Verification**
  - [ ] Can enter phone number
  - [ ] SMS code received
  - [ ] Code verification works
  - [ ] Invalid code handled gracefully
  - [ ] Can request new code

- [ ] **Profile Setup**
  - [ ] Can set profile name
  - [ ] Can upload profile photo
  - [ ] Profile saves correctly

### 2.2 Core Messaging Features

- [ ] **1-on-1 Chats**
  - [ ] Send text message
  - [ ] Receive text message
  - [ ] Message status indicators (sent, delivered, read)
  - [ ] Typing indicators
  - [ ] Message history loads
  - [ ] Scroll performance smooth
  - [ ] Search in chat works

- [ ] **Media Messages**
  - [ ] Send photo from gallery
  - [ ] Take and send photo
  - [ ] Send video
  - [ ] Send voice message
  - [ ] Send audio file
  - [ ] Send document
  - [ ] Send location
  - [ ] Send contact
  - [ ] Media preview works
  - [ ] Download media
  - [ ] Media playback smooth

- [ ] **Message Actions**
  - [ ] Edit message
  - [ ] Delete message
  - [ ] Forward message
  - [ ] Reply to message
  - [ ] Copy message text
  - [ ] Pin message
  - [ ] Message reactions (if supported)

### 2.3 Group Chats

- [ ] **Group Management**
  - [ ] Create new group
  - [ ] Add members
  - [ ] Remove members
  - [ ] Set group photo
  - [ ] Set group name
  - [ ] Set group description
  - [ ] Manage admins
  - [ ] Set member permissions

- [ ] **Group Messaging**
  - [ ] Send messages in group
  - [ ] Receive group messages
  - [ ] @mentions work
  - [ ] Reply chains display correctly
  - [ ] Group notifications

### 2.4 Channels

- [ ] **Channel Creation**
  - [ ] Create new channel
  - [ ] Set channel name and description
  - [ ] Set channel photo
  - [ ] Set channel type (public/private)

- [ ] **Channel Management**
  - [ ] Post messages
  - [ ] Edit posts
  - [ ] Delete posts
  - [ ] Manage subscribers
  - [ ] View channel statistics

### 2.5 Calls

- [ ] **Voice Calls**
  - [ ] Initiate call
  - [ ] Receive call
  - [ ] Accept call
  - [ ] Decline call
  - [ ] End call
  - [ ] Mute/unmute
  - [ ] Speaker toggle
  - [ ] Call quality acceptable
  - [ ] Reconnection works

- [ ] **Video Calls**
  - [ ] Initiate video call
  - [ ] Camera preview works
  - [ ] Switch camera (front/back)
  - [ ] Video quality acceptable
  - [ ] Screen sharing (if supported)

### 2.6 Settings & Configuration

- [ ] **Profile Settings**
  - [ ] Edit name
  - [ ] Edit bio
  - [ ] Edit username
  - [ ] Change profile photo
  - [ ] Phone number displayed correctly

- [ ] **Privacy Settings**
  - [ ] Last seen privacy
  - [ ] Profile photo privacy
  - [ ] Blocked users list
  - [ ] Active sessions

- [ ] **Notification Settings**
  - [ ] Enable/disable notifications
  - [ ] Notification sound selection
  - [ ] In-app sounds
  - [ ] Vibration settings
  - [ ] LED color (if applicable)

- [ ] **Data & Storage**
  - [ ] Storage usage display
  - [ ] Clear cache
  - [ ] Auto-download settings
  - [ ] Data usage statistics

- [ ] **Appearance**
  - [ ] Theme selection
  - [ ] Chat background
  - [ ] Font size
  - [ ] Custom colors (if implemented)

### 2.7 Additional Features

- [ ] **Contacts**
  - [ ] Contact list displays
  - [ ] Sync contacts
  - [ ] Add contact
  - [ ] Search contacts
  - [ ] Invite friends

- [ ] **Search**
  - [ ] Global search works
  - [ ] Search in chats
  - [ ] Search by media type
  - [ ] Search results accurate

- [ ] **File Management**
  - [ ] View downloaded files
  - [ ] Open files in external apps
  - [ ] Delete downloaded files

## Phase 3: Device & OS Compatibility

### 3.1 Test on Multiple Devices

| Device Type | Priority | Notes |
|------------|----------|-------|
| Samsung Galaxy S series | High | Popular flagship |
| Google Pixel | High | Stock Android |
| Xiaomi/Redmi | Medium | Custom UI (MIUI) |
| OnePlus | Medium | OxygenOS |
| Huawei | Low | HMS, no Play Services |
| Budget phones | Medium | Performance testing |

### 3.2 Android Version Testing

| Version | API | Priority | Market Share |
|---------|-----|----------|--------------|
| Android 14 | 34 | High | Latest |
| Android 13 | 33 | High | Common |
| Android 12 | 31-32 | High | Common |
| Android 11 | 30 | Medium | Still used |
| Android 10 | 29 | Medium | Still used |
| Android 9 | 28 | Low | Legacy |
| Android 8.1 | 27 | Low | Legacy |
| Android 8.0 | 26 | Low | Legacy |
| Android 7.x | 24-25 | Low | Legacy |
| Android 6.0 | 23 | Low | Legacy |
| Android 5.x | 21-22 | Low | Minimum SDK |

### 3.3 Screen Size & Density Testing

Test on:
- [ ] Small phones (< 5")
- [ ] Medium phones (5" - 6")
- [ ] Large phones (6"+)
- [ ] Tablets (7" - 10")
- [ ] Foldables (if available)

## Phase 4: Performance Testing

### 4.1 App Performance

**Startup Time**:
```bash
adb shell am start -W com.yourcompany.yourapp/.LaunchActivity
```

Target: < 2 seconds cold start

**Memory Usage**:
```bash
adb shell dumpsys meminfo com.yourcompany.yourapp
```

Target: < 150MB for normal usage

**CPU Usage**:
Monitor in Android Profiler in Android Studio

**Frame Rate**:
Target: 60 FPS consistently

### 4.2 Battery Testing

Test battery drain:

1. Full charge device
2. Use app for 1 hour (mixed usage)
3. Check battery stats

```bash
adb shell dumpsys batterystats com.yourcompany.yourapp
```

Target: < 5% battery drain per hour of active use

### 4.3 Network Performance

Test on different connection types:
- [ ] WiFi (fast)
- [ ] 4G/LTE
- [ ] 3G (slow)
- [ ] Offline mode
- [ ] Network switching

### 4.4 Data Usage

Monitor data consumption:

```bash
adb shell dumpsys netstats | grep com.yourcompany.yourapp
```

Verify:
- [ ] Media auto-download settings respected
- [ ] Messages load without excessive data
- [ ] Reasonable background data usage

## Phase 5: Security Testing

### 5.1 Basic Security Checks

- [ ] **Certificate Pinning**
  - [ ] Verify SSL certificate validation
  - [ ] Test with invalid certificates
  - [ ] Test MITM protection

- [ ] **Data Storage**
  - [ ] Messages encrypted at rest
  - [ ] No sensitive data in logs
  - [ ] Secure SharedPreferences usage
  - [ ] Database encrypted

- [ ] **API Security**
  - [ ] API keys not in plain text
  - [ ] Authentication tokens secure
  - [ ] Session management proper

### 5.2 Permission Testing

- [ ] App requests only necessary permissions
- [ ] Permission denial handled gracefully
- [ ] No crashes when permissions denied
- [ ] Runtime permission requests work

### 5.3 Vulnerability Scanning

Use tools:

```bash
# MobSF (Mobile Security Framework)
# Install: https://github.com/MobSF/Mobile-Security-Framework-MobSF

# Scan APK
python3 mobsf.py --upload app-release.apk
```

## Phase 6: Stress Testing

### 6.1 High Load Scenarios

- [ ] **Large Chat History**
  - [ ] Load chat with 10,000+ messages
  - [ ] Scroll performance
  - [ ] Search performance

- [ ] **Many Chats**
  - [ ] 100+ active chats
  - [ ] Chat list loading
  - [ ] Search across chats

- [ ] **Large Media Files**
  - [ ] Send 100MB+ files
  - [ ] Download large files
  - [ ] Multiple simultaneous downloads

### 6.2 Edge Cases

- [ ] **No Internet**
  - [ ] Offline message queue works
  - [ ] Graceful error messages
  - [ ] Messages send when reconnected

- [ ] **Poor Connection**
  - [ ] Timeouts handled
  - [ ] Retry logic works
  - [ ] User feedback provided

- [ ] **Storage Full**
  - [ ] Error messages clear
  - [ ] App doesn't crash
  - [ ] Graceful degradation

## Phase 7: Regression Testing

Before each release, re-test:

### Critical Path Tests
1. Registration/login
2. Send/receive text message
3. Send/receive media
4. Create group
5. Make voice call
6. Change settings

### Bug Fixes
- Re-test all fixed bugs
- Verify no new issues introduced

## Testing Tools & Resources

### Recommended Tools

| Tool | Purpose | Link |
|------|---------|------|
| **Android Studio Profiler** | Performance monitoring | Built-in |
| **Firebase Test Lab** | Cloud device testing | firebase.google.com/docs/test-lab |
| **Espresso** | UI testing | developer.android.com/training/testing/espresso |
| **LeakCanary** | Memory leak detection | square.github.io/leakcanary |
| **Stetho** | Debug bridge | facebook.github.io/stetho |
| **Charles Proxy** | Network debugging | charlesproxy.com |
| **MobSF** | Security analysis | mobsf.github.io |

### Testing Environments

**Firebase Test Lab** (Cloud testing):
```bash
gcloud firebase test android run \
  --type instrumentation \
  --app app-debug.apk \
  --test app-debug-androidTest.apk \
  --device model=Pixel2,version=28,locale=en,orientation=portrait
```

**Device Farms**:
- AWS Device Farm
- BrowserStack App Live
- Sauce Labs
- LambdaTest

## Quality Metrics

### Minimum Quality Standards

| Metric | Target |
|--------|--------|
| Crash-free users | > 99.5% |
| ANR rate | < 0.1% |
| Cold start time | < 2s |
| Memory usage | < 150MB |
| APK size | < 50MB |
| Frame rate | 60 FPS |
| Battery drain | < 5%/hour |

## Issue Reporting Template

When bugs are found:

```markdown
**Bug Title**: Brief description

**Priority**: Critical / High / Medium / Low

**Environment**:
- Device: Samsung Galaxy S21
- Android Version: 12
- App Version: 1.0.0
- Build: Release/Debug

**Steps to Reproduce**:
1. Step one
2. Step two
3. Step three

**Expected Behavior**: What should happen

**Actual Behavior**: What actually happens

**Screenshots/Videos**: Attach if applicable

**Logs**: Attach relevant logs

**Frequency**: Always / Sometimes / Rare
```

## Release Checklist

Before releasing to users:

- [ ] All critical bugs fixed
- [ ] All high priority bugs fixed
- [ ] Tested on minimum 5 devices
- [ ] Tested on Android 10, 11, 12, 13, 14
- [ ] Performance targets met
- [ ] No security vulnerabilities
- [ ] Battery usage acceptable
- [ ] APK size optimized
- [ ] Crash rate < 0.5%
- [ ] All features documented
- [ ] Changelog prepared

## Next Steps

After thorough testing:

1. ✅ Proceed to [Distribution Guide](06-DISTRIBUTION.md)
2. Prepare for release
3. Set up monitoring and analytics

## Additional Resources

- [Android Testing Guide](https://developer.android.com/training/testing)
- [Firebase Test Lab](https://firebase.google.com/docs/test-lab)
- [Espresso Testing](https://developer.android.com/training/testing/espresso)
- [Performance Testing](https://developer.android.com/topic/performance)
