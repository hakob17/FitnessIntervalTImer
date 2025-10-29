# 🔧 Fix 401 Unauthorized Error

## Problem
Getting `401 (Unauthorized)` when accessing your Vercel backend.

## Root Cause
Vercel might have authentication enabled or there's a configuration issue.

---

## ✅ Solution 1: Redeploy with Updated Configuration

I've created/updated these files to fix the issue:

1. **vercel.json** - Proper routing configuration
2. **server.js** - Better CORS and 404 handling

### Deploy the Fix:

```bash
cd backend
vercel --prod
```

Or push to GitHub and Vercel will auto-deploy.

---

## ✅ Solution 2: Check Vercel Authentication Settings

### Step 1: Disable Vercel Authentication

1. Go to [vercel.com/dashboard](https://vercel.com/dashboard)
2. Select your project
3. Go to **Settings** tab
4. Click **General** in left sidebar
5. Scroll to **Deployment Protection**
6. **Disable** any authentication/protection for now
7. Save changes

### Common Settings to Check:

- **Password Protection**: Should be OFF
- **Vercel Authentication**: Should be OFF  
- **Trusted IPs**: Should be empty or ALL
- **Deployment Protection**: Should be OFF for public API

---

## ✅ Solution 3: Check Environment Variables

The 401 could also mean missing environment variables:

1. Go to Vercel Dashboard → Your Project
2. **Settings** → **Environment Variables**
3. Verify `OPENAI_API_KEY` exists
4. If missing, add it:
   - Name: `OPENAI_API_KEY`
   - Value: `sk-proj-your-actual-key`
   - Environments: Production, Preview, Development
5. **Redeploy** after adding

---

## ✅ Solution 4: Test Endpoints

### Test 1: Health Check

```bash
curl https://frontend-4mtd4njm8-hakobs-projects-a5735686.vercel.app/health
```

**Expected (Good)**:
```json
{"status":"ok","message":"Server is running"}
```

**Expected (if 401 issue)**:
```
401 Unauthorized
```

### Test 2: Check Logs

In Vercel Dashboard:
1. Go to **Deployments** tab
2. Click on latest deployment
3. Click **Logs** or **Runtime Logs**
4. Look for errors

### Test 3: From Browser

Open: `https://frontend-4mtd4njm8-hakobs-projects-a5735686.vercel.app/health`

- **If works**: 401 is specific to certain routes
- **If 401**: Authentication is blocking everything

---

## 🔍 Debugging Steps

### 1. Check Vercel Deployment Logs

```bash
vercel logs
```

Look for:
- Startup errors
- Environment variable issues
- Route matching problems

### 2. Check Browser Console

Open DevTools (F12) → Console tab

Look for:
- CORS errors
- 401 responses
- Network errors

### 3. Check Network Tab

DevTools → Network tab → Try request

Check:
- Status code (401, 404, 500?)
- Response headers
- Request headers

---

## 🎯 Quick Fix Commands

### Redeploy with Fix:

```bash
cd /Users/Hakob_Hakobyan1/CascadeProjects/windsurf-project-3/backend

# Make sure you have the latest code
git pull

# Deploy to Vercel
vercel --prod
```

### Check Deployment Status:

```bash
vercel ls
```

### View Logs:

```bash
vercel logs --follow
```

---

## 🔒 If Authentication Is Intentional

If you want to keep authentication:

### Option 1: Use Vercel Token in iOS App

```swift
// In BackendAPIService.swift
request.setValue("Bearer your-vercel-token", forHTTPHeaderField: "Authorization")
```

### Option 2: Add Custom Auth Header

Backend (server.js):
```javascript
const API_SECRET = process.env.API_SECRET;

app.use('/api/', (req, res, next) => {
  const token = req.headers['x-api-key'];
  if (token === API_SECRET) {
    next();
  } else {
    res.status(401).json({ error: 'Unauthorized' });
  }
});
```

iOS (BackendAPIService.swift):
```swift
request.setValue("your-secret-key", forHTTPHeaderField: "X-API-Key")
```

---

## 📊 Verify Changes

After redeploying:

### 1. Test Health:
```bash
curl https://frontend-4mtd4njm8-hakobs-projects-a5735686.vercel.app/health
```

### 2. Test Parse:
```bash
curl -X POST https://frontend-4mtd4njm8-hakobs-projects-a5735686.vercel.app/api/parse-timer \
  -H "Content-Type: application/json" \
  -d '{"text": "workout 30 seconds rest 10 seconds"}'
```

### 3. Test from iOS:
- Build and run app
- Try voice command
- Should work now!

---

## 🚨 Still Not Working?

### Check These:

1. **Vercel Project Settings**
   - No password protection
   - No IP restrictions
   - Public deployment

2. **Environment Variables**
   - `OPENAI_API_KEY` is set
   - No typos in variable name

3. **Code Deployed**
   - Latest code pushed to GitHub
   - Vercel auto-deployed
   - Check deployment timestamp

4. **Browser Cache**
   - Clear browser cache
   - Try incognito mode
   - Try different browser

---

## 💡 Common Issues & Solutions

### Issue: "401 on all routes"
**Solution**: Disable Vercel deployment protection

### Issue: "401 only on /manifest.json"
**Solution**: Normal - browser auto-requests this, 404 is fine

### Issue: "Works in browser, fails in app"
**Solution**: CORS issue - check CORS headers

### Issue: "Works sometimes, fails others"
**Solution**: Cold start or rate limiting - wait and retry

---

## 📞 Still Need Help?

### Check Vercel Status:
[status.vercel.com](https://status.vercel.com)

### Vercel Support:
[vercel.com/support](https://vercel.com/support)

### Debug Checklist:
- [ ] Vercel deployment protection OFF
- [ ] Environment variables set
- [ ] Latest code deployed
- [ ] Health endpoint returns 200
- [ ] Logs show no errors
- [ ] CORS headers present

---

## ✅ Expected After Fix

**Health Endpoint**: 200 OK
```json
{"status":"ok","message":"Server is running"}
```

**Parse Endpoint**: 200 OK (with OpenAI key set)
```json
{
  "timerName": "...",
  "intervals": [...]
}
```

**Unknown Routes**: 404 Not Found (not 401!)
```json
{
  "error": "Not found",
  "message": "Route GET /manifest.json not found"
}
```

---

**After applying fixes, your 401 errors should be resolved!** 🎉

Run: `vercel --prod` to deploy the fixes now.
