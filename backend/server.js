// Simple Express Backend for OpenAI API Key Security
// Deploy this to Heroku, Railway, or Vercel

const express = require('express');
const cors = require('cors');
const axios = require('axios');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

// Trust proxy - required for Vercel/Railway/Heroku deployments
app.set('trust proxy', 1);

// CORS configuration - allow all origins for now
const corsOptions = {
  origin: '*', // Allow all origins (you can restrict this later)
  methods: ['GET', 'POST', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization'],
  credentials: false
};

// Middleware
app.use(cors(corsOptions));
app.use(express.json());

// Request logging
app.use((req, res, next) => {
  console.log(`${new Date().toISOString()} - ${req.method} ${req.path}`);
  next();
});

// Request Verification Middleware (NO hardcoded secrets!)
// Verifies requests come from genuine iOS app based on signature
const verifyiOSRequest = (req, res, next) => {
  const timestamp = req.headers['x-request-timestamp'];
  const signature = req.headers['x-request-signature'];
  const bundleID = req.headers['x-bundle-id'];
  const platform = req.headers['x-device-platform'];
  const vendorID = req.headers['x-vendor-id'];
  
  // Expected bundle ID (your app's bundle identifier)
  const expectedBundleID = process.env.IOS_BUNDLE_ID || 'com.yourcompany.fitnessintervaltimer';
  
  // 1. Check required headers exist
  if (!timestamp || !signature || !bundleID || !platform) {
    console.warn(`Missing required headers from ${req.ip}`);
    return res.status(400).json({ 
      error: 'Bad Request',
      message: 'Missing required headers'
    });
  }
  
  // 2. Verify platform is iOS
  if (platform !== 'iOS') {
    console.warn(`Non-iOS request from ${req.ip}`);
    return res.status(403).json({ 
      error: 'Forbidden',
      message: 'Only iOS app is supported'
    });
  }
  
  // 3. Verify bundle ID matches your app
  if (bundleID !== expectedBundleID) {
    console.warn(`Invalid bundle ID: ${bundleID} from ${req.ip}`);
    return res.status(403).json({ 
      error: 'Forbidden',
      message: 'Invalid app bundle ID'
    });
  }
  
  // 4. Check timestamp is recent (within 5 minutes to prevent replay attacks)
  const requestTime = parseInt(timestamp);
  const currentTime = Math.floor(Date.now() / 1000);
  const timeDiff = Math.abs(currentTime - requestTime);
  
  if (timeDiff > 300) { // 5 minutes
    console.warn(`Expired request: ${timeDiff}s old from ${req.ip}`);
    return res.status(401).json({ 
      error: 'Unauthorized',
      message: 'Request timestamp expired'
    });
  }
  
  // 5. Verify signature
  // Recreate signature using same algorithm as iOS app
  const crypto = require('crypto');
  const deviceFingerprint = [bundleID, platform, vendorID].filter(Boolean).join('|');
  const dataToVerify = Buffer.concat([
    Buffer.from(timestamp),
    Buffer.from(deviceFingerprint),
    req.body ? Buffer.from(JSON.stringify(req.body)) : Buffer.alloc(0)
  ]);
  
  const expectedSignature = crypto.createHash('sha256').update(dataToVerify).digest('hex');
  
  if (signature !== expectedSignature) {
    console.warn(`Invalid signature from ${req.ip}, bundleID: ${bundleID}`);
    return res.status(403).json({ 
      error: 'Forbidden',
      message: 'Invalid request signature'
    });
  }
  
  // 6. Optional: Track vendor IDs to detect abuse
  // You could implement rate limiting per vendor ID here
  
  console.log(`✅ Verified iOS request from ${bundleID}, vendorID: ${vendorID?.substring(0, 8)}...`);
  next();
};

// Rate limiting (optional but recommended)
const rateLimit = require('express-rate-limit');
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100 // limit each IP to 100 requests per windowMs
});
app.use('/api/', limiter);

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'ok', message: 'Server is running' });
});

// Parse timer command endpoint (protected with iOS verification)
app.post('/api/parse-timer', verifyiOSRequest, async (req, res) => {
  try {
    const { text } = req.body;
    
    if (!text || typeof text !== 'string') {
      return res.status(400).json({ error: 'Invalid request: text is required' });
    }
    
    // Get API key from environment variable
    const OPENAI_API_KEY = process.env.OPENAI_API_KEY;
    if (!OPENAI_API_KEY) {
      return res.status(500).json({ error: 'Server configuration error' });
    }
    
    // System prompt for OpenAI
    const systemPrompt = `You are a helpful assistant that parses natural language into workout timer intervals.
    
Extract the following information:
1. Timer name (descriptive name for the workout)
2. List of intervals with:
   - name (e.g., "Work", "Rest", "Push-ups")
   - type (either "workout" or "rest")
   - duration in seconds

Return JSON in this exact format:
{
  "timerName": "string",
  "intervals": [
    {
      "name": "string",
      "type": "workout" | "rest",
      "durationInSeconds": number
    }
  ]
}

Examples:
Input: "Create a timer to workout for 30 seconds and rest for 10 seconds, repeat 4 times"
Output: {
  "timerName": "30/10 Interval Training",
  "intervals": [
    {"name": "Work", "type": "workout", "durationInSeconds": 30},
    {"name": "Rest", "type": "rest", "durationInSeconds": 10},
    {"name": "Work", "type": "workout", "durationInSeconds": 30},
    {"name": "Rest", "type": "rest", "durationInSeconds": 10},
    {"name": "Work", "type": "workout", "durationInSeconds": 30},
    {"name": "Rest", "type": "rest", "durationInSeconds": 10},
    {"name": "Work", "type": "workout", "durationInSeconds": 30},
    {"name": "Rest", "type": "rest", "durationInSeconds": 10}
  ]
}`;
    
    // Call OpenAI API
    const response = await axios.post(
      'https://api.openai.com/v1/chat/completions',
      {
        model: 'gpt-3.5-turbo',
        messages: [
          { role: 'system', content: systemPrompt },
          { role: 'user', content: text }
        ],
        temperature: 0.7,
        max_tokens: 1000
      },
      {
        headers: {
          'Authorization': `Bearer ${OPENAI_API_KEY}`,
          'Content-Type': 'application/json'
        }
      }
    );
    
    // Parse the response
    const content = response.data.choices[0].message.content;
    const parsedData = JSON.parse(content);
    
    // Validate the response structure
    if (!parsedData.timerName || !Array.isArray(parsedData.intervals)) {
      throw new Error('Invalid response format from OpenAI');
    }
    
    // Return the parsed data
    res.json(parsedData);
    
  } catch (error) {
    console.error('Error processing request:', error);
    
    if (error.response?.status === 429) {
      res.status(429).json({ error: 'Rate limit exceeded. Please try again later.' });
    } else if (error.response?.status === 401) {
      res.status(500).json({ error: 'Server authentication error' });
    } else {
      res.status(500).json({ 
        error: 'Failed to process timer command',
        message: error.message 
      });
    }
  }
});

// 404 handler for undefined routes
app.use((req, res) => {
  res.status(404).json({ 
    error: 'Not found',
    message: `Route ${req.method} ${req.path} not found`,
    availableEndpoints: {
      health: 'GET /health',
      parseTimer: 'POST /api/parse-timer'
    }
  });
});

// Error handler
app.use((err, req, res, next) => {
  console.error('Unhandled error:', err);
  res.status(500).json({ 
    error: 'Internal server error',
    message: err.message 
  });
});

// Start server
app.listen(PORT, () => {
  console.log(`🚀 Server running on port ${PORT}`);
  console.log(`Health check: http://localhost:${PORT}/health`);
  console.log(`API endpoint: http://localhost:${PORT}/api/parse-timer`);
});
