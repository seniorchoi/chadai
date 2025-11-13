# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Chad AI** is an MVP iOS app that generates flirty, witty responses to text conversations using OpenAI GPT-4o. The app allows users to either upload screenshots of conversations or type in messages manually, then receive AI-generated pickup lines they can copy and send.

**Tech Stack:**
- **Frontend:** SwiftUI (iOS 18.5+), MVVM architecture
- **Backend:** Flask (Python), PostgreSQL, OpenAI API
- **Deployment:** Heroku (backend), ngrok (local testing)

**Repository Structure:**
```
chadai/                          # Monorepo root
├── chadaiFrontend/              # iOS app (SwiftUI)
├── backend/                     # Flask backend
└── README.md                    # Full setup guide
```

- **Bundle ID**: baron.chadaiFrontend
- **Development Team**: 326UXN95R4
- **Min iOS Version**: 18.5
- **Xcode Version**: 16.4+

---

## Backend Commands

### Setup & Run

**Navigate to backend:**
```bash
cd /Users/papichoi/chadai/backend
```

**Install dependencies:**
```bash
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

**Configure environment:**
```bash
cp .env.example .env
# Edit .env with your OPENAI_API_KEY and DATABASE_URL
```

**Create database:**
```bash
createdb chadai
alembic upgrade head
```

**Run backend:**
```bash
python app.py
# Or use: ./run.sh
```

Backend runs on `http://localhost:5000`

### API Endpoints

- `GET /health` - Health check
- `POST /generate/text` - Generate from text message
- `POST /generate/image` - Generate from screenshot (multipart upload)
- `GET /requests` - View recent requests (debug)

### Database Migrations

```bash
cd /Users/papichoi/chadai/backend

# Create migration
alembic revision --autogenerate -m "description"

# Apply migrations
alembic upgrade head

# Rollback
alembic downgrade -1
```

---

## iOS Frontend Commands

### Working Directory
```bash
cd /Users/papichoi/chadai/chadaiFrontend
```

### Building

**Open in Xcode:**
```bash
open chadaiFrontend.xcodeproj
```

**Build from command line:**
```bash
xcodebuild -project chadaiFrontend.xcodeproj -scheme chadaiFrontend -configuration Debug build
```

### Testing

**Run all tests:**
```bash
xcodebuild test -project chadaiFrontend.xcodeproj -scheme chadaiFrontend -destination 'platform=iOS Simulator,name=iPhone 16'
```

**Run specific test target:**
```bash
xcodebuild test -project chadaiFrontend.xcodeproj -scheme chadaiFrontend -only-testing:chadaiFrontendTests
```

---

## Architecture

### Monorepo Structure

```
chadai/
├── chadaiFrontend/
│   ├── chadaiFrontend/
│   │   ├── Views/               # SwiftUI views
│   │   │   ├── HomeView.swift
│   │   │   ├── ScreenshotUploadView.swift
│   │   │   ├── TextInputView.swift
│   │   │   └── ResponseView.swift
│   │   ├── ViewModels/          # MVVM ViewModels
│   │   │   ├── UploadViewModel.swift
│   │   │   └── TextInputViewModel.swift
│   │   ├── Services/
│   │   │   └── ChadAPIService.swift    # API client (async/await)
│   │   ├── Models/
│   │   │   └── APIModels.swift         # Codable models
│   │   ├── Theme.swift                 # Colors, gradients, styles
│   │   ├── ContentView.swift           # Root view (NavigationStack)
│   │   └── chadaiFrontendApp.swift     # App entry (@main)
│   ├── chadaiFrontendTests/
│   └── chadaiFrontendUITests/
│
└── backend/
    ├── app.py                   # Flask app & routes
    ├── config.py                # Environment config
    ├── models.py                # SQLAlchemy models
    ├── services/
    │   └── openai_service.py    # GPT-4o + Vision API
    ├── migrations/              # Alembic migrations
    ├── requirements.txt
    ├── Procfile                 # Heroku
    └── .env.example
```

### iOS App Architecture

**Pattern:** MVVM (Model-View-ViewModel)

**Key Components:**

1. **Views** (SwiftUI):
   - `HomeView`: Main screen with gradient background, Chad logo, two action buttons
   - `ScreenshotUploadView`: Photo picker for screenshot upload
   - `TextInputView`: Text editor for manual message input
   - `ResponseView`: Displays Chad's response with copy/try again/home buttons

2. **ViewModels** (ObservableObject):
   - `UploadViewModel`: Handles image selection, API call for screenshot processing
   - `TextInputViewModel`: Handles text input, API call for text generation
   - Both use `@Published` properties for reactive UI updates

3. **Services**:
   - `ChadAPIService`: Actor-based API client using URLSession with async/await
   - Endpoints: `generateFromText()`, `uploadScreenshot()`, `healthCheck()`
   - Configured for ngrok tunnel: `https://dbd184b87a2c.ngrok-free.app`

4. **Theme**:
   - `ChadTheme`: Colors (#FF4F6E pink, #1A1A1A dark gray, #E0E0E0 light gray)
   - Vertical gradient background (dark to light)
   - Reusable components: `ChadActionButton`, `ChatBubble`
   - Custom button styles and view modifiers

**Navigation:** Uses SwiftUI `NavigationStack` for iOS 16+ navigation.

**No Authentication:** MVP has no login system.

### Backend Architecture

**Framework:** Flask with Flask-SQLAlchemy, Flask-CORS

**Key Components:**

1. **Routes** (`app.py`):
   - `/generate/text`: Accepts JSON `{"message": "..."}`, returns `{"reply": "..."}`
   - `/generate/image`: Accepts multipart image, returns `{"reply": "...", "extracted_text": "..."}`

2. **OpenAI Integration** (`services/openai_service.py`):
   - **Model:** GPT-4o for text generation
   - **Vision API:** GPT-4o for screenshot OCR
   - **Persona:** "Chad — smooth, confident, slightly cocky but respectful dating coach"
   - Extracts conversation from screenshots, generates flirty responses

3. **Database** (`models.py`):
   - **Model:** `Request` table
   - Fields: `id`, `request_type` (text/image), `input_text`, `ai_response`, `created_at`
   - Uses SQLAlchemy ORM with Alembic migrations

4. **Configuration** (`config.py`):
   - Loads from `.env`: `OPENAI_API_KEY`, `DATABASE_URL`, `PORT`
   - Fixes Heroku `postgres://` → `postgresql://` URL

---

## Key Patterns & Conventions

### iOS Patterns

1. **Async/await for networking:**
   ```swift
   let response = try await ChadAPIService.shared.generateFromText(message: text)
   ```

2. **@MainActor for ViewModels:**
   ```swift
   @MainActor
   class UploadViewModel: ObservableObject { ... }
   ```

3. **Navigation with NavigationStack (iOS 16+):**
   ```swift
   NavigationStack {
       HomeView()
   }
   ```

4. **Theme consistency:**
   - Use `ChadTheme.primary` for pink color
   - Use `.chadBackground()` for gradient
   - Use `.chadPrimaryButton()` / `.chadSecondaryButton()` for buttons

### Backend Patterns

1. **Application factory pattern:**
   ```python
   def create_app():
       app = Flask(__name__)
       app.config.from_object(config)
       db.init_app(app)
       return app
   ```

2. **Error handling:**
   - Return JSON errors: `{"error": "message"}`
   - Log errors with `app.logger.error()`

3. **OpenAI service as singleton:**
   ```python
   openai_service = OpenAIService()
   ```

---

## Common Development Tasks

### Adding New iOS View

1. Create view file in `chadaiFrontend/Views/`
2. Import `SwiftUI` and `Theme.swift`
3. Use `.chadBackground()` for consistent styling
4. Create ViewModel if needed in `ViewModels/`
5. Update navigation in parent view

### Adding New Backend Endpoint

1. Add route in `app.py`:
   ```python
   @app.route('/your-route', methods=['POST'])
   def your_function():
       # Implementation
       return jsonify({"result": "data"})
   ```
2. Update `ChadAPIService.swift` with new method
3. Add to `APIEndpoint` enum if needed

### Modifying OpenAI Prompt

Edit `CHAD_SYSTEM_PROMPT` in `backend/config.py`

### Changing Backend URL

Edit `baseURL` in `chadaiFrontend/Services/ChadAPIService.swift`

---

## Important Notes

- **MVP only:** No authentication, no user profiles, no payment system
- **iOS 18.5+ target:** Very new iOS version, limits device compatibility
- **ngrok tunnel:** Current backend URL for local testing; update for production
- **OpenAI costs:** GPT-4o Vision API can be expensive; monitor usage
- **Database:** PostgreSQL required (not SQLite)
- **CORS enabled:** Backend allows all origins for MVP

---

## Deployment

### Backend to Heroku

```bash
cd /Users/papichoi/chadai/backend
heroku create your-app-name
heroku addons:create heroku-postgresql:mini
heroku config:set OPENAI_API_KEY=your-key
git push heroku main
heroku run alembic upgrade head
```

### iOS to TestFlight/App Store

1. Archive in Xcode: `Product → Archive`
2. Upload to App Store Connect
3. Requires Apple Developer account ($99/year)

---

## Build Configuration

- **Auto-generated Info.plist** (no manual plist file)
- **SwiftUI previews enabled** for faster development
- **Automatic code signing**
- **User script sandboxing enabled**
- **Supports iPhone and iPad**
- **Dark mode preferred** (`.preferredColorScheme(.dark)`)
