# chadImg Image Asset

## How to Add Your Avatar Image

1. **Prepare your image:**
   - Use a photo of a smiling bearded man (or your chosen Chad avatar)
   - Recommended size: 75x75 points (will be displayed in a circle)
   - Format: PNG with transparent background preferred

2. **Create image files:**
   - **chadImg.png** - 75x75 pixels (@1x)
   - **chadImg@2x.png** - 150x150 pixels (@2x)
   - **chadImg@3x.png** - 225x225 pixels (@3x)

3. **Add to this folder:**
   - Place all three image files in this directory:
     `chadaiFrontend/chadaiFrontend/Assets.xcassets/chadImg.imageset/`

4. **Alternative (simpler):**
   - Just add one image named `chadImg.png` (any size)
   - iOS will scale it automatically
   - For best quality, use at least 225x225 pixels

## Temporary Placeholder

Until you add your image, the app will show a placeholder or may crash. To avoid this:
- Add any square image and name it `chadImg.png`
- Or update HomeView.swift to use an SF Symbol until you have the image

## Image Guidelines

- **Content**: Professional headshot, smiling, friendly vibe
- **Background**: Transparent or solid color (will be cropped to circle)
- **Composition**: Face should be centered
- **Style**: Clear, high-contrast photo
