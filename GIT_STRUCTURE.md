# 📁 Git Structure Guide

Overview of the `.gitignore` configuration for this project.

## 🗂️ File Structure

```
windsurf-project-3/
├── .gitignore              # Root ignore file (general exclusions)
├── .gitattributes          # Git attributes for cross-platform consistency
├── ios/
│   └── .gitignore          # iOS/Xcode specific exclusions
└── backend/
    └── .gitignore          # Node.js/npm specific exclusions
```

---

## 📋 What Gets Ignored

### Root `.gitignore`
Excludes:
- **macOS files**: `.DS_Store`, `.AppleDouble`, etc.
- **IDE files**: `.idea/`, `.vscode/`, `.swp` files
- **Logs**: `*.log`, `npm-debug.log*`
- **Environment files**: `.env`, `.env.local`
- **Temporary files**: `tmp/`, `temp/`, `*.tmp`
- **Backups**: `*.bak`, `*.backup`

### iOS `.gitignore` (`ios/`)
Excludes:
- **Build artifacts**: `build/`, `DerivedData/`
- **Xcode user settings**: `xcuserdata/`, `*.xcuserstate`
- **Dependencies**: `Pods/`, `Carthage/`
- **Provisioning**: `*.mobileprovision`, `*.cer`, `*.p12`
- **Generated files**: `*.generated.swift`
- **Package managers**: Swift Package Manager build files

**Note**: Project files (`*.xcodeproj/project.pbxproj`) are **KEPT** in version control.

### Backend `.gitignore` (`backend/`)
Excludes:
- **Dependencies**: `node_modules/`, `jspm_packages/`
- **Environment variables**: `.env*` files (IMPORTANT!)
- **Logs**: All `*.log` files
- **Build outputs**: `dist/`, `.next/`, `build/`
- **Cache**: `.cache/`, `.npm/`, `*.tsbuildinfo`
- **API Keys**: `config.js`, `secrets.json`, `*.key` (CRITICAL!)
- **Database files**: `*.sqlite`, `*.db`
- **Test coverage**: `coverage/`, `.nyc_output/`

---

## 🔒 Security Notes

### Critical Files That MUST Be Ignored:

1. **`.env` files** - Contains API keys and secrets
   ```bash
   # NEVER commit these:
   .env
   .env.local
   .env.production
   ```

2. **API Keys & Credentials**
   ```bash
   # Backend security:
   config.js
   secrets.json
   *.key
   *.pem
   ```

3. **iOS Provisioning**
   ```bash
   # iOS certificates:
   *.mobileprovision
   *.cer
   *.p12
   ```

### What Should Be Committed:

- ✅ `.env.example` - Template without real values
- ✅ Source code (`.swift`, `.js`)
- ✅ Configuration files (without secrets)
- ✅ Documentation (`.md` files)
- ✅ Xcode project files
- ✅ `package.json` and `package-lock.json`

---

## 🔍 Checking What's Ignored

### See all ignored files:
```bash
git status --ignored
```

### Check if a specific file is ignored:
```bash
git check-ignore -v path/to/file
```

### List files that would be ignored:
```bash
git ls-files --others --ignored --exclude-standard
```

---

## 🧹 Cleaning Up

### Remove files that should be ignored but were committed before:

```bash
# Remove specific file from git (keeps local copy)
git rm --cached path/to/file

# Remove entire directory from git
git rm --cached -r directory/

# Commit the removal
git commit -m "Remove ignored files from repository"
```

### Common files to remove if accidentally committed:

```bash
# Backend
git rm --cached .env
git rm --cached -r node_modules/

# iOS
git rm --cached -r build/
git rm --cached -r DerivedData/
git rm --cached -r Pods/
```

---

## 📝 Best Practices

### 1. Check `.gitignore` Before First Commit
- Review all `.gitignore` files
- Ensure no secrets will be committed
- Test with `git status`

### 2. Use `.env.example` for Configuration
```bash
# backend/.env.example (safe to commit)
OPENAI_API_KEY=your-key-here
PORT=3000

# backend/.env (NEVER commit - ignored)
OPENAI_API_KEY=sk-proj-actual-secret-key
PORT=3000
```

### 3. Add New Patterns as Needed
If you add new tools or dependencies:
```bash
# Add to appropriate .gitignore
echo "new-tool-cache/" >> .gitignore
git add .gitignore
git commit -m "Ignore new-tool cache"
```

### 4. Global Git Ignore (Optional)
Create `~/.gitignore_global` for personal IDE preferences:
```bash
git config --global core.excludesfile ~/.gitignore_global
```

---

## 🔧 Modifying .gitignore

### To stop ignoring a file:
1. Remove or comment out the line in `.gitignore`
2. Add the file: `git add -f path/to/file`
3. Commit: `git commit -m "Add previously ignored file"`

### To force add an ignored file (not recommended):
```bash
git add -f path/to/ignored-file
```

⚠️ **Warning**: Only use `-f` if you're absolutely sure the file should be committed!

---

## 📊 File Sizes

Keep repository lightweight by ignoring:
- ❌ `node_modules/` (can be 100MB+)
- ❌ `build/` directories (compiled files)
- ❌ `DerivedData/` (Xcode cache, can be GB)
- ❌ `Pods/` (if using CocoaPods)

---

## 🐛 Troubleshooting

### Problem: "File still tracked after adding to .gitignore"

**Solution**: File was committed before being ignored
```bash
git rm --cached path/to/file
git commit -m "Remove file from tracking"
```

### Problem: "Entire directory ignored but need one file"

**Solution**: Use exception in `.gitignore`
```bash
# Ignore all files in config/
config/*
# But keep this one
!config/example.json
```

### Problem: "Case-sensitive issues on macOS"

**Solution**: Configure Git for case-insensitive systems
```bash
git config core.ignorecase true
```

---

## ✅ Quick Verification Checklist

Before committing:
- [ ] Run `git status` and check for sensitive files
- [ ] Verify no `.env` files are staged
- [ ] No `node_modules/` or large directories
- [ ] No API keys or secrets in code
- [ ] No personal IDE settings (unless intentional)
- [ ] No build artifacts or cache files

---

## 🚀 First Time Setup

When cloning this repository:

1. **Backend Setup**:
   ```bash
   cd backend
   cp .env.example .env
   # Edit .env with your actual values
   npm install
   ```

2. **iOS Setup**:
   ```bash
   cd ios/FitnessIntervalTimer
   open FitnessIntervalTimer.xcodeproj
   # Configure signing in Xcode
   ```

---

## 📚 Additional Resources

- [Git Ignore Documentation](https://git-scm.com/docs/gitignore)
- [gitignore.io](https://www.toptal.com/developers/gitignore) - Generate .gitignore templates
- [GitHub's gitignore templates](https://github.com/github/gitignore)

---

**Remember**: The `.gitignore` files protect your secrets and keep your repository clean. Review them regularly!
