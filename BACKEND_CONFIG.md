# 🔗 Backend Configuration

## Current Backend Deployment

**Production URL**: `https://backend-1isdu8bl6-hakobs-projects-a5735686.vercel.app`

### Endpoints:

1. **Health Check**
   - URL: `https://backend-1isdu8bl6-hakobs-projects-a5735686.vercel.app/health`
   - Method: GET
   - Response: `{"status":"ok","message":"Server is running"}`

2. **Parse Timer**
   - URL: `https://backend-1isdu8bl6-hakobs-projects-a5735686.vercel.app/api/parse-timer`
   - Method: POST
   - Body: `{"text": "your voice command"}`
   - Response: Timer JSON data

---

## ✅ Configuration Complete

The iOS app is now configured to use the new backend:

**Files Updated:**
- ✅ `BackendAPIService.swift` - Updated default URL
- ✅ `VoiceCommandView.swift` - Updated comment with new URL

---

## 🧪 Quick Tests

### 1. Test Health Endpoint (Browser)

Open in browser:
```
https://backend-1isdu8bl6-hakobs-projects-a5735686.vercel.app/health
```

**Expected**: `{"status":"ok","message":"Server is running"}`

### 2. Test Health Endpoint (Terminal)

```bash
curl https://backend-1isdu8bl6-hakobs-projects-a5735686.vercel.app/health
```

### 3. Test Parse Endpoint

```bash
curl -X POST https://backend-1isdu8bl6-hakobs-projects-a5735686.vercel.app/api/parse-timer \
  -H "Content-Type: application/json" \
  -d '{"text": "workout for 30 seconds, rest for 10 seconds, repeat 3 times"}'
```

**Note**: This will fail until you add the `OPENAI_API_KEY` environment variable in Vercel.

---

## 🔑 Next Step: Add OpenAI API Key

Your backend won't work for voice commands until you add the OpenAI API key:

### Via Vercel Dashboard:

1. Go to [vercel.com/dashboard](https://vercel.com/dashboard)
2. Select project: **backend**
3. Click **Settings** tab
4. Click **Environment Variables** in left sidebar
5. Click **Add**
6. Fill in:
   - **Key**: `OPENAI_API_KEY`
   - **Value**: Your OpenAI API key (starts with `sk-proj-...`)
   - **Environments**: Check all (Production, Preview, Development)
7. Click **Save**
8. Go to **Deployments** tab
9. Click on latest deployment → **⋯** → **Redeploy**

### Via Vercel CLI:

```bash
cd /Users/Hakob_Hakobyan1/CascadeProjects/windsurf-project-3/backend
vercel env add OPENAI_API_KEY
# Paste your API key when prompted
# Select: Production, Preview, Development
vercel --prod
```

### Get OpenAI API Key:

1. Go to [platform.openai.com/api-keys](https://platform.openai.com/api-keys)
2. Sign in with your OpenAI account
3. Click **+ Create new secret key**
4. Copy the key (you'll only see it once!)
5. Add it to Vercel as shown above

---

## 📱 Testing in iOS App

### After adding the API key:

1. **Build the app** in Xcode
2. **Run** on simulator or device
3. **Tap microphone icon** in TimersMainView
4. **Allow microphone permission**
5. **Speak a command**: "Create a timer to workout for 30 seconds and rest for 10 seconds"
6. **Wait 5-10 seconds** (OpenAI processing)
7. **Timer should appear!** ✨

### If it doesn't work:

**Check:**
- ✅ Backend health endpoint returns 200
- ✅ OpenAI API key is set in Vercel
- ✅ Internet connection active
- ✅ Microphone permission granted
- ✅ Speech recognition permission granted

**View logs:**
```bash
cd backend
vercel logs --follow
```

---

## 🔄 Updating Backend Code

If you make changes to the backend:

### Option 1: Auto-deploy (Recommended)

1. Push changes to GitHub
2. Vercel auto-deploys (if connected to Git)
3. Wait for deployment to complete

### Option 2: Manual deploy

```bash
cd /Users/Hakob_Hakobyan1/CascadeProjects/windsurf-project-3/backend
vercel --prod
```

### Option 3: Deploy specific version

```bash
cd backend
git commit -am "Update backend"
vercel --prod
```

---

## 📊 Monitoring

### Vercel Dashboard:

- **Deployments**: See deployment history
- **Logs**: View real-time logs
- **Analytics**: See request counts
- **Settings**: Manage environment variables

### Check Logs:

```bash
cd backend
vercel logs
```

### Check Recent Deployments:

```bash
cd backend
vercel ls
```

---

## 🔒 Security Checklist

Current security status:

- ✅ API key stored in Vercel (not in code)
- ✅ Backend handles OpenAI requests (not iOS app)
- ✅ CORS configured (allows all origins for now)
- ✅ Rate limiting enabled (100 requests per 15 min)
- ✅ Request logging enabled
- ✅ Error handling implemented

**Optional improvements:**
- [ ] Add API authentication (X-API-Key header)
- [ ] Restrict CORS to specific origins
- [ ] Add request throttling per user
- [ ] Implement caching for common requests
- [ ] Add monitoring/alerting

---

## 💰 Cost Tracking

### Where to Monitor:

**Vercel:**
- Dashboard → Your project → Usage
- Free tier: Generous limits for hobby projects

**OpenAI:**
- [platform.openai.com/usage](https://platform.openai.com/usage)
- Monitor daily/monthly usage
- Set budget limits

### Estimated Costs:

**Current setup:**
- Vercel: **$0/month** (Free tier)
- OpenAI: **~$2-10/month** (depends on usage)

**Per request:**
- GPT-3.5-turbo: ~$0.002 per voice command

---

## 🐛 Troubleshooting

### "Health endpoint returns 404"
- Wait 1-2 minutes for deployment to complete
- Check deployment status in Vercel dashboard
- Try redeploying: `vercel --prod`

### "Parse endpoint returns 500"
- Check if `OPENAI_API_KEY` is set in Vercel
- View logs: `vercel logs`
- Verify OpenAI API key is valid

### "Request timeout"
- Normal for first request (cold start)
- OpenAI can take 5-10 seconds
- Increase timeout in BackendAPIService.swift

### "iOS app can't connect"
- Check internet connection
- Verify backend URL in BackendAPIService.swift
- Check CORS errors in Xcode console

---

## 📞 Support

- **Vercel Docs**: [vercel.com/docs](https://vercel.com/docs)
- **OpenAI Docs**: [platform.openai.com/docs](https://platform.openai.com/docs)
- **Project Docs**: See `VERCEL_SETUP.md`, `FIX_401_ERROR.md`

---

## ✅ Summary

**What's Working:**
- ✅ Backend deployed to Vercel
- ✅ iOS app configured to use new backend
- ✅ Health endpoint accessible
- ✅ Ready for API key

**What's Next:**
1. Add OpenAI API key to Vercel
2. Test voice commands in iOS app
3. Submit app to App Store
4. Monitor usage and costs

**Current Status**: ⚠️ Needs OpenAI API key to be fully functional

---

**Your backend is live! Add the API key and you're ready to go! 🚀**
