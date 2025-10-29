# App Icon Guide for Fitness Interval Timer

## Icon Concept: Segmented Timer Circle

A circular timer divided into colored segments representing workout and rest intervals.

## Design Specifications

### Colors
- **Primary**: Orange (#FF9500) - Timer outline
- **Workout**: Green (#34C759) - Workout segments
- **Rest**: Blue (#007AFF) - Rest segments
- **Background**: Black (#000000) or Dark Gray (#1C1C1E)

### Design Elements
1. **Circular Timer Face** - Orange outline (bold stroke)
2. **Segmented Interior** - Alternating green and blue segments
3. **Timer Hand** - White or orange pointer
4. **Center Dot** - Small orange circle in center

## Required Sizes for iOS

You need to create the following icon sizes:

### iPhone
- 20x20 pt (@2x = 40x40, @3x = 60x60)
- 29x29 pt (@2x = 58x58, @3x = 87x87)
- 40x40 pt (@2x = 80x80, @3x = 120x120)
- 60x60 pt (@2x = 120x120, @3x = 180x180)

### iPad
- 20x20 pt (@1x = 20x20, @2x = 40x40)
- 29x29 pt (@1x = 29x29, @2x = 58x58)
- 40x40 pt (@1x = 40x40, @2x = 80x80)
- 76x76 pt (@1x = 76x76, @2x = 152x152)
- 83.5x83.5 pt (@2x = 167x167)

### App Store
- 1024x1024 pt (@1x = 1024x1024)

## How to Create the Icon

### Option 1: Use Design Tools
1. **Figma** (Free online): https://figma.com
2. **Sketch** (Mac)
3. **Adobe Illustrator**
4. **Canva** (Free, easy to use)

### Option 2: Use Icon Generator Services
1. **App Icon Generator**: https://appicon.co
   - Upload a 1024x1024 image
   - Automatically generates all sizes

2. **MakeAppIcon**: https://makeappicon.com
   - Upload your design
   - Downloads all required sizes

### Option 3: Simple SVG Code (for developers)

Create a 1024x1024 SVG with this concept:

```svg
<svg width="1024" height="1024" xmlns="http://www.w3.org/2000/svg">
  <!-- Background -->
  <rect width="1024" height="1024" fill="#1C1C1E" rx="226"/>
  
  <!-- Outer Circle (Timer) -->
  <circle cx="512" cy="512" r="380" fill="none" stroke="#FF9500" stroke-width="40"/>
  
  <!-- Workout Segment (Green) -->
  <path d="M 512 132 A 380 380 0 0 1 892 512" fill="none" stroke="#34C759" stroke-width="360" stroke-linecap="round"/>
  
  <!-- Rest Segment (Blue) -->
  <path d="M 892 512 A 380 380 0 0 1 512 892" fill="none" stroke="#007AFF" stroke-width="360" stroke-linecap="round"/>
  
  <!-- Center Dot -->
  <circle cx="512" cy="512" r="30" fill="#FF9500"/>
  
  <!-- Timer Hand -->
  <line x1="512" y1="512" x2="512" y2="200" stroke="#FFFFFF" stroke-width="20" stroke-linecap="round"/>
</svg>
```

## Quick Steps to Add Icon to Xcode

1. Create your 1024x1024 icon
2. Use an icon generator to create all sizes
3. In Xcode:
   - Open `Assets.xcassets`
   - Click on `AppIcon`
   - Drag and drop each size into the appropriate slot
4. Build and run!

## Alternative: Single 1024x1024 Icon (iOS 11+)

For iOS 11 and later, you can use a single 1024x1024 icon:

1. Create only the 1024x1024 version
2. In Xcode, go to `Assets.xcassets` → `AppIcon`
3. Delete all other sizes
4. Add only the 1024x1024 image
5. Xcode will automatically scale it

## Recommended: Use SF Symbols for Quick Prototype

For a quick prototype, you can use SF Symbols:

1. In Xcode, select your project
2. Go to "Build Settings"
3. Search for "App Icon"
4. You can temporarily use a system icon

But for App Store submission, you MUST have a proper app icon.

## Need Help?

If you want me to generate a simple icon using code or provide more specific instructions for a tool, let me know!
