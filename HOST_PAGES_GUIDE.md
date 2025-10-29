# 🌐 How to Host Privacy Policy & Support Pages

## Quick Option: GitHub Pages (Free, 5 minutes)

### Step 1: Create GitHub Repository

```bash
cd /Users/Hakob_Hakobyan1/CascadeProjects/windsurf-project-3

# Initialize git (if not already)
git init

# Create .gitignore if needed
echo "node_modules/" >> .gitignore
echo ".DS_Store" >> .gitignore

# Add files
git add privacy-policy.html support.html
git commit -m "Add privacy policy and support pages"

# Create GitHub repo (via GitHub.com)
# Then push:
git remote add origin https://github.com/YOUR-USERNAME/YOUR-REPO-NAME.git
git push -u origin main
```

### Step 2: Enable GitHub Pages

1. Go to your GitHub repository
2. Click **Settings** tab
3. Scroll to **Pages** section (left sidebar)
4. Under **Source**, select:
   - Branch: `main`
   - Folder: `/ (root)`
5. Click **Save**
6. Wait 1-2 minutes

### Step 3: Get URLs

Your pages will be available at:
- **Privacy Policy**: `https://YOUR-USERNAME.github.io/YOUR-REPO-NAME/privacy-policy.html`
- **Support**: `https://YOUR-USERNAME.github.io/YOUR-REPO-NAME/support.html`

---

## Alternative: Vercel (Also Free)

### Deploy with Vercel

```bash
cd /Users/Hakob_Hakobyan1/CascadeProjects/windsurf-project-3

# Create a simple package.json
cat > package.json << 'EOF'
{
  "name": "app-pages",
  "version": "1.0.0",
  "scripts": {
    "build": "echo 'Static files ready'"
  }
}
EOF

# Deploy
vercel

# When prompted:
# - Project name: app-pages
# - Link to existing project: No
# - Override settings: No

# Your URLs will be:
# https://app-pages-xxx.vercel.app/privacy-policy.html
# https://app-pages-xxx.vercel.app/support.html
```

---

## Temporary Option: Use Raw GitHub URLs

If you just need to submit NOW:

1. Push files to GitHub
2. Use raw URLs:
   - Privacy: `https://raw.githubusercontent.com/USERNAME/REPO/main/privacy-policy.html`
   - Support: `https://raw.githubusercontent.com/USERNAME/REPO/main/support.html`

Note: These work but aren't as pretty. Use GitHub Pages for better presentation.

---

## What to Update Before Hosting

### In Both Files:

1. Replace `[YOUR-EMAIL@example.com]` with your actual email
2. Update app name if you chose different name
3. Update copyright year if needed

---

## URLs to Use in App Store Connect

After hosting, you'll have:

**Privacy Policy URL:**
```
https://YOUR-USERNAME.github.io/YOUR-REPO-NAME/privacy-policy.html
```

**Support URL:**
```
https://YOUR-USERNAME.github.io/YOUR-REPO-NAME/support.html
```

Copy these URLs and paste into App Store Connect!
