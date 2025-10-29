# Testing Your Vercel Backend

## Your Backend URL
`https://frontend-4mtd4njm8-hakobs-projects-a5735686.vercel.app`

## Quick Tests

### 1. Test Health Endpoint

Open in browser or run:
```bash
curl https://frontend-4mtd4njm8-hakobs-projects-a5735686.vercel.app/health
```

**Expected Response:**
```json
{"status":"ok","message":"Server is running"}
```

### 2. Test Parse Endpoint

```bash
curl -X POST https://frontend-4mtd4njm8-hakobs-projects-a5735686.vercel.app/api/parse-timer \
  -H "Content-Type: application/json" \
  -d '{"text": "workout for 30 seconds then rest for 10 seconds"}'
```

**Expected Response:**
```json
{
  "timerName": "30/10 Interval Training",
  "intervals": [
    {"name": "Work", "type": "workout", "durationInSeconds": 30},
    {"name": "Rest", "type": "rest", "durationInSeconds": 10}
  ]
}
```

## If It Doesn't Work

### Check Environment Variables in Vercel

1. Go to [vercel.com/dashboard](https://vercel.com/dashboard)
2. Select your project
3. Go to **Settings** → **Environment Variables**
4. Verify `OPENAI_API_KEY` is set
5. If missing, add it and redeploy

### Redeploy

If you need to redeploy:
```bash
cd backend
vercel --prod
```

Or in Vercel dashboard → Deployments → Click "Redeploy"
