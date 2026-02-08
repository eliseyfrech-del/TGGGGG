# Backend Configuration Guide

This guide explains your options for the backend server and how to configure your fork accordingly.

## Backend Options Overview

You have three main options for the backend:

| Option | Complexity | Features | Independence | Best For |
|--------|-----------|----------|--------------|----------|
| **A: Telegram Servers** | Low | All | Dependent | Learning, quick start |
| **B: Custom Server (Teamgram)** | High | Most | Full | Independent platform |
| **C: Hybrid (TDLib)** | Medium | All + Custom | Partial | Enhanced experience |

## Option A: Use Telegram Servers (Easiest)

### Overview

Your app connects directly to Telegram's infrastructure using their official API.

```
[Your Custom App] --MTProto--> [Telegram Servers] ---> [All Telegram Users]
```

### Pros
- ✅ Zero backend infrastructure needed
- ✅ All features work immediately
- ✅ Users can chat with regular Telegram users
- ✅ No server maintenance
- ✅ Fastest time to market

### Cons
- ❌ Dependent on Telegram infrastructure
- ❌ Telegram can revoke your API credentials
- ❌ Cannot add custom server-side features
- ❌ May violate Telegram ToS if misrepresented
- ❌ Subject to Telegram's rate limits

### Implementation

This is the default configuration. Simply use your API credentials from my.telegram.org.

#### 1. Configure API Credentials

**File**: `BuildVars.java`

```java
public class BuildVars {
    public static int APP_ID = 12345678;  // Your api_id
    public static String APP_HASH = "your_api_hash_here";  // Your api_hash
    
    // Leave these as default for Telegram servers
    public static String SERVER_HOST = "149.154.167.50";  // Default Telegram DC
    public static int SERVER_PORT = 443;
}
```

#### 2. Test Connection

Build and run the app. The connection flow:

1. User opens app
2. App requests phone verification
3. SMS code sent via Telegram servers
4. User enters code
5. App connects to Telegram network
6. Full functionality available

#### 3. Limitations to Consider

**Legal/ToS Issues**:
- Must not claim to be official Telegram
- Must not modify encryption/security
- Must disclose it's a third-party client
- Subject to Telegram API Terms: https://core.telegram.org/api/terms

**Technical Limitations**:
- Cannot modify server-side behavior
- Rate limits apply
- API version must be compatible

### When to Use

Choose this option if:
- 🎯 You're learning Android development
- 🎯 You want to quickly test customizations
- 🎯 You're building a Telegram client variant
- 🎯 You don't need custom server features

## Option B: Custom Server with Teamgram

### Overview

Run your own Telegram-compatible server using the open-source Teamgram implementation.

```
[Your App] --MTProto--> [Your Teamgram Server] ---> [Your Database]
                                |
                                +---> [PostgreSQL]
                                +---> [Redis]
                                +---> [MinIO/S3]
                                +---> [Kafka]
```

### Pros
- ✅ Full control over infrastructure
- ✅ Can add custom server-side features
- ✅ Independent from Telegram
- ✅ Own user database
- ✅ Custom moderation and policies

### Cons
- ❌ Complex setup and maintenance
- ❌ Not all Telegram features supported
- ❌ Requires cloud infrastructure ($$$)
- ❌ Need DevOps expertise
- ❌ Isolated from Telegram network

### Infrastructure Requirements

#### Minimum Server Specs
- **CPU**: 4 cores
- **RAM**: 8GB
- **Storage**: 50GB SSD (+ storage for media)
- **Bandwidth**: 100Mbps+

#### Required Services
1. **PostgreSQL 13+** - Main database
2. **Redis 6+** - Caching and sessions
3. **MinIO or S3** - Media file storage
4. **Kafka** - Message queue
5. **Nginx** - Reverse proxy
6. **SSL Certificate** - For HTTPS

### Teamgram Setup

#### 1. Install Teamgram Server

```bash
# Clone Teamgram
git clone https://github.com/teamgram/teamgram-server.git
cd teamgram-server

# Install dependencies (Go 1.19+)
go mod download

# Configure environment
cp .env.example .env
nano .env
```

#### 2. Configure Environment

**File**: `.env`

```bash
# Database
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
POSTGRES_USER=teamgram
POSTGRES_PASSWORD=secure_password
POSTGRES_DB=teamgram

# Redis
REDIS_HOST=localhost
REDIS_PORT=6379

# MinIO/S3
S3_ENDPOINT=localhost:9000
S3_ACCESS_KEY=minioadmin
S3_SECRET_KEY=minioadmin
S3_BUCKET=teamgram-files

# Kafka
KAFKA_BROKERS=localhost:9092

# Server
SERVER_HOST=0.0.0.0
SERVER_PORT=443
API_ID=YOUR_API_ID
API_HASH=YOUR_API_HASH
```

#### 3. Deploy Infrastructure

**Using Docker Compose** (Recommended):

```yaml
version: '3.8'

services:
  postgres:
    image: postgres:14
    environment:
      POSTGRES_DB: teamgram
      POSTGRES_USER: teamgram
      POSTGRES_PASSWORD: ${DB_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"

  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    volumes:
      - redis_data:/data

  minio:
    image: minio/minio
    command: server /data --console-address ":9001"
    environment:
      MINIO_ROOT_USER: ${MINIO_USER}
      MINIO_ROOT_PASSWORD: ${MINIO_PASSWORD}
    ports:
      - "9000:9000"
      - "9001:9001"
    volumes:
      - minio_data:/data

  kafka:
    image: confluentinc/cp-kafka:latest
    environment:
      KAFKA_ZOOKEEPER_CONNECT: zookeeper:2181
      KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://localhost:9092
    ports:
      - "9092:9092"

  zookeeper:
    image: confluentinc/cp-zookeeper:latest
    environment:
      ZOOKEEPER_CLIENT_PORT: 2181

  teamgram:
    build: .
    depends_on:
      - postgres
      - redis
      - minio
      - kafka
    ports:
      - "443:443"
    environment:
      - DATABASE_URL=postgresql://teamgram:${DB_PASSWORD}@postgres:5432/teamgram
      - REDIS_URL=redis://redis:6379
      - S3_ENDPOINT=minio:9000

volumes:
  postgres_data:
  redis_data:
  minio_data:
```

Deploy:
```bash
docker-compose up -d
```

#### 4. Configure Client to Use Your Server

**File**: `BuildVars.java`

```java
public class BuildVars {
    // Your API credentials
    public static int APP_ID = 12345678;
    public static String APP_HASH = "your_api_hash";
    
    // Point to YOUR server
    public static String SERVER_HOST = "your-server.com";  // Your domain
    public static int SERVER_PORT = 443;
    
    // Custom server flag
    public static boolean USE_CUSTOM_SERVER = true;
}
```

**File**: `ConnectionsManager.java`

Modify datacenter configuration:

```java
public class ConnectionsManager {
    static {
        if (BuildVars.USE_CUSTOM_SERVER) {
            // Configure to use your server
            native_setServerHost(BuildVars.SERVER_HOST, BuildVars.SERVER_PORT);
        }
    }
}
```

#### 5. Initialize Database

```bash
# Run migrations
cd teamgram-server
make migrate-up

# Create initial admin user
make create-admin
```

### Feature Support Matrix

| Feature | Teamgram Support | Notes |
|---------|-----------------|-------|
| Text Messages | ✅ Full | |
| Media (Photos, Videos) | ✅ Full | Requires S3/MinIO |
| Voice Messages | ✅ Full | |
| Group Chats | ✅ Full | |
| Channels | ✅ Full | |
| Bots | ⚠️ Partial | Basic bot API |
| Voice Calls | ❌ Limited | WebRTC complex |
| Video Calls | ❌ Limited | WebRTC complex |
| Secret Chats | ❌ Not Supported | End-to-end encryption |
| Stories | ❌ Not Supported | Recent feature |
| Payments | ❌ Not Supported | Requires payment gateway |

### Maintenance Considerations

#### Regular Tasks
- Database backups (daily)
- Log rotation
- Security updates
- Certificate renewal
- Performance monitoring
- Storage cleanup

#### Monitoring
```bash
# Monitor server health
docker-compose logs -f teamgram

# Check database size
psql -U teamgram -c "SELECT pg_size_pretty(pg_database_size('teamgram'));"

# Redis memory
redis-cli INFO memory
```

### When to Use

Choose this option if:
- 🎯 You need complete independence from Telegram
- 🎯 You want to add custom server-side features
- 🎯 You have DevOps resources
- 🎯 You need data sovereignty
- 🎯 Building a private/corporate messaging platform

## Option C: Hybrid Approach with TDLib

### Overview

Use TDLib (Telegram Database Library) for clean API access while adding your own backend for custom features.

```
[Your App] --TDLib API--> [TDLib] --MTProto--> [Telegram Servers]
     |
     +--REST API--> [Your Backend] ---> [Custom Features]
```

### Pros
- ✅ Official Telegram library
- ✅ Cleaner API than raw MTProto
- ✅ Can add custom features
- ✅ Maintained by Telegram team
- ✅ Best of both worlds

### Cons
- ❌ Still depends on Telegram for core features
- ❌ Need separate backend for custom features
- ❌ More complex architecture

### Implementation

#### 1. Integrate TDLib

TDLib is typically built as a native library. For Android:

```groovy
// In build.gradle
dependencies {
    implementation 'org.drinkless:tdlib:1.8.0'
}
```

#### 2. Initialize TDLib

```java
import org.drinkless.tdlib.TdApi;
import org.drinkless.tdlib.Client;

public class TelegramManager {
    private Client client;
    
    public void initialize() {
        Client.execute(new TdApi.SetLogVerbosityLevel(0));
        
        client = Client.create(new UpdateHandler(), null, null);
        
        // Send your API credentials
        client.send(new TdApi.SetTdlibParameters(
            false,  // use_test_dc
            "path/to/database",
            "path/to/files",
            BuildVars.APP_ID,
            BuildVars.APP_HASH,
            "en",  // system_language_code
            "Android",  // device_model
            BuildVars.BUILD_VERSION_STRING,
            "YourApp",  // application_version
            true  // enable_storage_optimizer
        ), null);
    }
}
```

#### 3. Add Your Custom Backend

Build a separate REST API for custom features:

```java
// Your custom backend API
public class CustomBackendAPI {
    private static final String BASE_URL = "https://api.yourapp.com";
    
    public void sendAnalytics(AnalyticsEvent event) {
        // Send to your server
        retrofit.create(BackendService.class)
            .sendAnalytics(event)
            .enqueue(callback);
    }
    
    public void syncCustomData() {
        // Sync app-specific data
    }
}
```

#### 4. Combine Both

```java
public class AppManager {
    private TelegramManager telegramManager;
    private CustomBackendAPI customBackend;
    
    public void sendMessage(String text, long chatId) {
        // Send via Telegram
        telegramManager.sendMessage(text, chatId);
        
        // Track in your backend
        customBackend.sendAnalytics(new MessageSentEvent());
    }
}
```

### Custom Backend Features

Examples of what you can add:

- **Analytics**: Track user behavior
- **Custom Storage**: Additional file storage
- **Push Notifications**: Your own notification service
- **Content Filtering**: Moderate content
- **Integration**: Connect with other services
- **Premium Features**: Paywall certain features
- **AI Features**: Add chatbots, translations, etc.

### When to Use

Choose this option if:
- 🎯 You want Telegram's network + custom features
- 🎯 You need analytics or additional data
- 🎯 Building an enhanced Telegram experience
- 🎯 Want official library support

## Decision Matrix

| Your Goal | Recommended Option |
|-----------|-------------------|
| Learn Android development | **Option A** |
| Quick MVP | **Option A** |
| Telegram client with extras | **Option C** |
| Corporate/private messaging | **Option B** |
| Full platform control | **Option B** |
| Enhanced Telegram | **Option C** |
| Minimal maintenance | **Option A** |

## Security Considerations

### All Options
- ✅ Use HTTPS/TLS for all connections
- ✅ Never log API credentials
- ✅ Implement certificate pinning
- ✅ Validate all server responses
- ✅ Follow Telegram security guidelines

### Custom Server (Option B)
- ✅ Regular security audits
- ✅ Firewall configuration
- ✅ DDoS protection
- ✅ Database encryption at rest
- ✅ Secure key management
- ✅ Regular backups

## Next Steps

After choosing and implementing your backend:

1. ✅ Proceed to [Build Configuration](04-BUILD.md)
2. Configure release build
3. Generate signing keys
4. Build production APK

## Additional Resources

- [Telegram API Documentation](https://core.telegram.org/api)
- [Teamgram GitHub](https://github.com/teamgram/teamgram-server)
- [TDLib Documentation](https://core.telegram.org/tdlib)
- [MTProto Protocol](https://core.telegram.org/mtproto)
