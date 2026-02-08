# Contributing to Telegram Fork

Thank you for your interest in contributing! This document provides guidelines for contributing to this project.

## Code of Conduct

- Be respectful and inclusive
- Welcome newcomers
- Focus on constructive feedback
- Help others learn and grow

## How to Contribute

### Reporting Bugs

1. Check if the bug has already been reported in [Issues](../../issues)
2. If not, create a new issue using the bug report template
3. Provide detailed information:
   - Device and Android version
   - Steps to reproduce
   - Expected vs actual behavior
   - Screenshots or logs if applicable

### Suggesting Features

1. Check if the feature has been suggested in [Issues](../../issues)
2. Create a new issue using the feature request template
3. Describe the feature and its benefits
4. Discuss implementation approaches

### Pull Requests

#### Before You Start

1. **Fork the repository** and clone your fork
2. **Create a feature branch** from `main`:
   ```bash
   git checkout -b feature/your-feature-name
   ```
3. **Check existing issues** - see if someone is already working on it
4. **Discuss major changes** - open an issue first for significant changes

#### Development Process

1. **Set up your environment** following [docs/01-SETUP.md](docs/01-SETUP.md)

2. **Make your changes**:
   - Write clean, readable code
   - Follow existing code style
   - Add comments for complex logic
   - Update documentation as needed

3. **Test your changes**:
   - Run the app on multiple devices if possible
   - Test on different Android versions
   - Verify no new bugs introduced
   - Ensure existing features still work

4. **Commit your changes**:
   - Use clear, descriptive commit messages
   - Follow conventional commits format:
     ```
     feat: add voice message transcription
     fix: resolve crash on startup
     docs: update build instructions
     refactor: simplify message handling
     test: add unit tests for MessagesController
     ```

5. **Push to your fork**:
   ```bash
   git push origin feature/your-feature-name
   ```

6. **Create a Pull Request**:
   - Use the PR template
   - Describe your changes clearly
   - Link related issues
   - Add screenshots for UI changes
   - Request review

#### Pull Request Guidelines

**Good PRs**:
- ✅ Focus on a single feature or fix
- ✅ Include tests when applicable
- ✅ Update documentation
- ✅ Follow project code style
- ✅ Have descriptive commit messages
- ✅ Are small enough to review (< 500 lines ideally)

**Avoid**:
- ❌ Mixing multiple unrelated changes
- ❌ Breaking existing functionality
- ❌ Adding unnecessary dependencies
- ❌ Ignoring code style guidelines
- ❌ Huge PRs (> 1000 lines)

### Code Style Guidelines

#### Java/Kotlin

```java
// Use clear, descriptive names
public class MessageManager {
    private static final int MAX_RETRY_COUNT = 3;
    
    // Document public APIs
    /**
     * Sends a text message to the specified chat.
     * @param text Message content
     * @param chatId Target chat ID
     * @return MessageObject or null if failed
     */
    public MessageObject sendMessage(String text, long chatId) {
        // Implementation
    }
}
```

**Naming conventions**:
- Classes: `PascalCase`
- Methods: `camelCase`
- Constants: `UPPER_SNAKE_CASE`
- Variables: `camelCase`

#### XML Resources

```xml
<!-- Use descriptive IDs -->
<TextView
    android:id="@+id/chat_message_text"
    android:layout_width="wrap_content"
    android:layout_height="wrap_content"
    android:textColor="@color/text_primary"
    android:textSize="@dimen/text_size_body" />
```

#### Comments

```java
// Good comments explain WHY, not WHAT
// Bad: Increment counter
counter++;

// Good: Track retry attempts for exponential backoff
retryCount++;
```

### Testing

#### Running Tests

```bash
# Unit tests
./gradlew test

# Instrumentation tests
./gradlew connectedAndroidTest

# Lint checks
./gradlew lint
```

#### Writing Tests

```java
@Test
public void testMessageSending() {
    // Arrange
    String messageText = "Test message";
    long chatId = 12345;
    
    // Act
    MessageObject result = controller.sendMessage(messageText, chatId);
    
    // Assert
    assertNotNull(result);
    assertEquals(messageText, result.messageText);
}
```

### Documentation

Update documentation when:
- Adding new features
- Changing existing behavior
- Fixing bugs that affect usage
- Updating build process
- Modifying configuration

Documentation locations:
- `docs/` - User guides and tutorials
- `README.md` - Project overview
- Code comments - API documentation
- `CHANGELOG.md` - Version history

### Commit Message Format

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Types**:
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation only
- `style`: Code style (formatting, no logic change)
- `refactor`: Code restructuring
- `perf`: Performance improvement
- `test`: Adding tests
- `build`: Build system changes
- `ci`: CI/CD changes
- `chore`: Maintenance tasks

**Examples**:
```
feat(chat): add message reactions support

Implement message reactions with animated emoji picker.
Users can now react to messages with emoji.

Closes #123
```

```
fix(calls): resolve audio echo issue

Fixed echo during voice calls by adjusting audio routing
and disabling acoustic echo cancellation when not needed.

Fixes #456
```

## Development Workflow

1. **Fork & Clone**
   ```bash
   git clone https://github.com/YOUR_USERNAME/TGGGGG.git
   cd TGGGGG
   ```

2. **Set up environment**
   ```bash
   ./scripts/setup.sh
   ```

3. **Create feature branch**
   ```bash
   git checkout -b feature/amazing-feature
   ```

4. **Make changes and commit**
   ```bash
   git add .
   git commit -m "feat: add amazing feature"
   ```

5. **Push to your fork**
   ```bash
   git push origin feature/amazing-feature
   ```

6. **Open Pull Request**
   - Go to the original repository
   - Click "New Pull Request"
   - Select your branch
   - Fill in the PR template

## Review Process

1. **Automated Checks**: CI/CD runs tests and builds
2. **Code Review**: Maintainers review your code
3. **Feedback**: Address any requested changes
4. **Approval**: Once approved, PR will be merged
5. **Merge**: Squash and merge into main branch

## Getting Help

- 📖 Read the [documentation](docs/)
- 💬 Ask questions in [Discussions](../../discussions)
- 🐛 Report bugs in [Issues](../../issues)
- 📧 Email maintainers (see README)

## Recognition

Contributors are recognized in:
- GitHub contributors list
- CHANGELOG.md for significant contributions
- In-app credits (for major features)

## License

By contributing, you agree that your contributions will be licensed under the same license as the project (GPL v2).

## Thank You!

Your contributions make this project better for everyone. Thank you for taking the time to contribute! 🎉
