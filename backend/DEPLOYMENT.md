# 🚀 Backend Deployment Guide

Deploy your secure OpenAI API backend to enable voice commands safely.

## 📋 Prerequisites

- Node.js 18+ installed
- OpenAI API key
- Git installed

## 🏃‍♂️ Quick Test Locally

### 1. Install Dependencies

```bash
cd backend-example
npm install
```

### 2. Set Up Environment Variables

```bash
cp .env.example .env
```

Edit `.env` and add your OpenAI API key:
```
OPENAI_API_KEY=sk-proj-your-actual-key-here
```

### 3. Run Server

```bash
npm start
```

Server will run at `http://localhost:3000`

### 4. Test the API

```bash
curl -X POST http://localhost:3000/api/parse-timer \
  -H "Content-Type: application/json" \
  -d '{"text": "Create a timer to workout for 30 seconds and rest for 10 seconds"}'
```

You should get a JSON response with the parsed timer data.

---

## ☁️ Deploy to Production

Choose one of these platforms (all have free tiers):

### Option 1: Railway.app (Easiest) ⭐ **RECOMMENDED**

1. **Create Account**
   - Go to [railway.app](https://railway.app)
   - Sign up with GitHub

2. **Deploy**
   - Click "New Project"
   - Select "Deploy from GitHub repo"
   - Select this repository
   - Railway auto-detects Node.js and deploys

3. **Add Environment Variables**
   - Go to Variables tab
   - Add: `OPENAI_API_KEY=sk-proj-your-key`
   - Click "Deploy"

4. **Get URL**
   - Go to Settings → Public Networking
   - Click "Generate Domain"
   - Copy your URL: `https://your-app.railway.app`

**Cost**: Free tier includes $5/month credit (plenty for this app)

---

### Option 2: Heroku

1. **Install Heroku CLI**
   ```bash
   brew tap heroku/brew && brew install heroku
   ```

2. **Login**
   ```bash
   heroku login
   ```

3. **Create App**
   ```bash
   cd backend-example
   heroku create your-app-name
   ```

4. **Set Environment Variable**
   ```bash
   heroku config:set OPENAI_API_KEY=sk-proj-your-key
   ```

5. **Deploy**
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   git push heroku main
   ```

6. **Get URL**
   ```bash
   heroku open
   ```

**Cost**: Free for hobby projects

---

### Option 3: Vercel (Serverless)

1. **Install Vercel CLI**
   ```bash
   npm i -g vercel
   ```

2. **Create vercel.json**
   ```json
   {
     "version": 2,
     "builds": [
       {
         "src": "server.js",
         "use": "@vercel/node"
       }
     ],
     "routes": [
       {
         "src": "/(.*)",
         "dest": "server.js"
       }
     ]
   }
   ```

3. **Deploy**
   ```bash
   cd backend-example
   vercel
   ```

4. **Set Environment Variable**
   - Go to Vercel dashboard
   - Select your project
   - Settings → Environment Variables
   - Add `OPENAI_API_KEY`

**Cost**: Free for personal projects

---

### Option 4: Render.com

1. **Create Account**
   - Go to [render.com](https://render.com)
   - Sign up with GitHub

2. **Deploy**
   - Click "New +" → "Web Service"
   - Connect your repository
   - Configure:
     - Name: fitness-timer-backend
     - Environment: Node
     - Build Command: `npm install`
     - Start Command: `npm start`

3. **Add Environment Variables**
   - Add `OPENAI_API_KEY` in Environment section

4. **Deploy**
   - Click "Create Web Service"
   - Wait for deployment

**Cost**: Free tier available

---

## 📱 Update iOS App to Use Backend

### 1. Create Backend API Service

Create `ios/FitnessIntervalTimer/FitnessIntervalTimer/Services/BackendAPIService.swift`:

```swift
import Foundation

class BackendAPIService {
    private let baseURL: String
    
    init(baseURL: String = "https://your-app.railway.app") {
        self.baseURL = baseURL
    }
    
    func parseTimerCommand(_ text: String) async throws -> ParsedTimerData {
        let url = URL(string: "\(baseURL)/api/parse-timer")!
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30
        
        let body = ["text": text]
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        guard httpResponse.statusCode == 200 else {
            if let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                throw NSError(domain: "BackendAPI", code: httpResponse.statusCode, 
                            userInfo: [NSLocalizedDescriptionKey: errorResponse.error])
            }
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode(ParsedTimerData.self, from: data)
    }
}

struct ErrorResponse: Codable {
    let error: String
    let message: String?
}
```

### 2. Update VoiceCommandView

In `VoiceCommandView.swift`, update the API key property:

```swift
// Replace the openAIAPIKey property with backend usage flag
private let useBackend = true // Set to true when backend is deployed

private func processCommand() {
    guard !speechService.recognizedText.isEmpty else { return }
    
    isProcessing = true
    
    Task {
        do {
            let parsedData: ParsedTimerData
            
            if useBackend {
                // Use backend API (recommended)
                let backendAPI = BackendAPIService(baseURL: "https://your-app.railway.app")
                parsedData = try await backendAPI.parseTimerCommand(speechService.recognizedText)
            } else {
                // Fallback to direct OpenAI (only for development)
                guard let apiKey = openAIAPIKey else {
                    throw NSError(domain: "API", code: 0, 
                                userInfo: [NSLocalizedDescriptionKey: "API not configured"])
                }
                let openAI = OpenAIService(apiKey: apiKey)
                parsedData = try await openAI.parseTimerCommand(speechService.recognizedText)
            }
            
            // Convert to WorkoutTimer
            let intervals = parsedData.intervals.map { $0.toInterval() }
            let timer = WorkoutTimer(
                name: parsedData.timerName,
                intervals: intervals
            )
            
            await MainActor.run {
                self.parsedTimer = timer
                self.isProcessing = false
                self.showPreview = true
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.showError = true
                self.isProcessing = false
            }
        }
    }
}
```

### 3. Create Config File (Optional)

Create `ios/FitnessIntervalTimer/FitnessIntervalTimer/Config.swift`:

```swift
enum Config {
    static let backendURL = "https://your-app.railway.app"
    
    #if DEBUG
    static let useBackendAPI = false // Use local/test in development
    #else
    static let useBackendAPI = true // Always use backend in production
    #endif
}
```

---

## 🔒 Security Best Practices

### 1. Add CORS Restrictions (Production)

In `server.js`, update CORS to only allow your app:

```javascript
// For production - restrict origins
const allowedOrigins = process.env.NODE_ENV === 'production' 
  ? ['https://your-app-domain.com'] 
  : ['http://localhost:3000'];

const corsOptions = {
  origin: function (origin, callback) {
    if (!origin || allowedOrigins.indexOf(origin) !== -1) {
      callback(null, true);
    } else {
      callback(new Error('Not allowed by CORS'));
    }
  },
  optionsSuccessStatus: 200
};

app.use(cors(corsOptions));
```

### 2. Add API Authentication (Optional)

For added security, require an API token:

```javascript
const API_SECRET = process.env.API_SECRET;

// Add middleware for API routes
app.use('/api/', (req, res, next) => {
  const token = req.headers['x-api-key'];
  if (token !== API_SECRET) {
    return res.status(401).json({ error: 'Unauthorized' });
  }
  next();
});
```

Then in iOS app:
```swift
request.setValue("your-secret-token", forHTTPHeaderField: "X-API-Key")
```

### 3. Add Request Logging

```javascript
app.use((req, res, next) => {
  console.log(`${new Date().toISOString()} - ${req.method} ${req.path}`);
  next();
});
```

### 4. Set Up Error Tracking

Consider using:
- [Sentry](https://sentry.io) for error tracking
- [LogRocket](https://logrocket.com) for session replay
- Platform-specific logging (Railway Logs, Heroku Logs, etc.)

---

## 📊 Cost Estimates

### Backend Hosting (per month):
- **Railway**: Free tier ($5 credit) or $5-10/month
- **Heroku**: Free tier or $7/month  
- **Vercel**: Free for personal use
- **Render**: Free tier or $7/month
- **AWS Lambda**: ~$0-5/month (pay per request)

### OpenAI API Costs:
- **GPT-3.5-turbo**: ~$0.002 per request
- **1,000 requests**: ~$2
- **10,000 requests**: ~$20

**Total estimated cost for small app**: $5-25/month

For 100 users making 10 timer requests per day:
- 30,000 requests/month = ~$60 in OpenAI costs
- Add hosting: **~$65-85/month**

---

## 🧪 Testing Your Deployment

### 1. Test Health Endpoint

```bash
curl https://your-app.railway.app/health
```

Expected response:
```json
{"status":"ok","message":"Server is running"}
```

### 2. Test Parse Endpoint

```bash
curl -X POST https://your-app.railway.app/api/parse-timer \
  -H "Content-Type: application/json" \
  -d '{"text": "workout for 45 seconds then rest for 15 seconds, do this 8 times"}'
```

Expected response (example):
```json
{
  "timerName": "45/15 Interval Training",
  "intervals": [
    {"name": "Work", "type": "workout", "durationInSeconds": 45},
    {"name": "Rest", "type": "rest", "durationInSeconds": 15},
    ...
  ]
}
```

### 3. Test from iOS App

1. Update `BackendAPIService` with your actual backend URL
2. Build and run your iOS app
3. Tap voice command button
4. Say: "Create a timer to workout for 30 seconds and rest for 10 seconds"
5. Verify timer is created successfully

---

## 🐛 Troubleshooting

### "Cannot connect to backend"
**Symptoms**: iOS app shows network error

**Solutions**:
- ✅ Verify backend URL is correct (no trailing slash)
- ✅ Test backend health endpoint in browser
- ✅ Check if backend is running (hosting dashboard)
- ✅ Verify iOS app has network permissions
- ✅ Check CORS settings allow requests

### "Server authentication error" / 401
**Symptoms**: Backend returns 401 status

**Solutions**:
- ✅ Verify `OPENAI_API_KEY` is set in backend environment
- ✅ Check API key is valid on [OpenAI platform](https://platform.openai.com/api-keys)
- ✅ Ensure key has not expired
- ✅ Verify key has sufficient quota/credits

### "Rate limit exceeded" / 429
**Symptoms**: Too many requests error

**Solutions**:
- ✅ Wait 60 seconds and try again
- ✅ Check OpenAI rate limits on dashboard
- ✅ Consider upgrading OpenAI plan
- ✅ Implement caching for common requests
- ✅ Add request throttling on backend

### "Invalid response format"
**Symptoms**: JSON parsing error

**Solutions**:
- ✅ Check OpenAI returned valid JSON
- ✅ Add logging to see raw response
- ✅ Verify prompt is working correctly
- ✅ Test with simpler input first

### "Deployment failed"
**Symptoms**: Build fails on hosting platform

**Solutions**:
- ✅ Verify `package.json` is correct
- ✅ Check Node version compatibility
- ✅ Ensure all dependencies are listed
- ✅ Check deployment logs for specific errors

### "Slow response times"
**Symptoms**: Request takes >10 seconds

**Solutions**:
- ✅ OpenAI API can be slow (5-10s is normal)
- ✅ Add loading indicator in iOS app
- ✅ Increase timeout in URLSession
- ✅ Consider caching responses
- ✅ Use GPT-3.5-turbo (faster than GPT-4)

---

## 📈 Monitoring & Maintenance

### Daily Checks:
- ✅ Backend is responding (health check)
- ✅ No error spikes in logs

### Weekly Checks:
- ✅ Review error logs
- ✅ Check OpenAI usage on platform dashboard
- ✅ Monitor response times

### Monthly Checks:
- ✅ Review hosting costs
- ✅ Review OpenAI API costs
- ✅ Check for security updates
- ✅ Update dependencies

### Quarterly:
- ✅ Update Node.js packages
  ```bash
  npm audit
  npm audit fix
  npm update
  ```
- ✅ Review and optimize costs
- ✅ Check for new OpenAI features

---

## 🚀 Deployment Checklist

Before going live:

- [ ] Backend deployed to hosting platform
- [ ] Environment variables configured
- [ ] Health endpoint responding
- [ ] Parse endpoint tested with curl
- [ ] CORS configured (if needed)
- [ ] Rate limiting enabled
- [ ] Error logging configured
- [ ] Backend URL updated in iOS app
- [ ] iOS app tested with backend
- [ ] Monitoring/alerts set up
- [ ] Costs reviewed and acceptable

---

## 📞 Support Resources

- **Railway**: [docs.railway.app](https://docs.railway.app)
- **Heroku**: [devcenter.heroku.com](https://devcenter.heroku.com)
- **Vercel**: [vercel.com/docs](https://vercel.com/docs)
- **Render**: [render.com/docs](https://render.com/docs)
- **OpenAI**: [platform.openai.com/docs](https://platform.openai.com/docs)

---

## 🎯 Quick Start Summary

1. **Deploy backend** → Railway.app (easiest)
2. **Add OpenAI key** → Environment variables
3. **Get backend URL** → Copy from Railway dashboard
4. **Update iOS app** → Add BackendAPIService
5. **Test** → Try voice command
6. **Submit to App Store** → You're ready!

**Estimated time**: 30-60 minutes for first deployment

**You're now ready to deploy! 🎉**
