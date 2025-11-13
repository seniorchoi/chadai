# Chad AI

An MVP iOS app that helps users craft witty, flirty responses to text conversations using AI.

## Overview

**Chad AI** lets users:
- Upload screenshots of text conversations and get AI-generated flirty responses
- Paste entire conversation history and receive contextual, clever pickup lines
- **Chat interactively with Chad** for dating advice and texting strategy
- Copy responses directly to their clipboard

Built with SwiftUI (iOS), Flask (Python backend), PostgreSQL, and OpenAI GPT-4.1.

## Project Structure

```
chadai/
├── chadaiFrontend/          # iOS app (SwiftUI)
│   ├── chadaiFrontend/      # Main app source
│   │   ├── Views/           # SwiftUI views
│   │   ├── ViewModels/      # MVVM view models
│   │   ├── Services/        # API client
│   │   ├── Models/          # Data models
│   │   └── Theme.swift      # UI theme & styling
│   └── chadaiFrontend.xcodeproj/
│
├── backend/                 # Flask backend
│   ├── app.py              # Flask app & routes
│   ├── config.py           # Configuration
│   ├── models.py           # Database models
│   ├── services/
│   │   └── openai_service.py
│   ├── migrations/         # Alembic migrations
│   ├── requirements.txt
│   └── Procfile           # Heroku deployment
│
└── README.md
```

---

## Backend Setup

### Prerequisites

- Python 3.10+
- PostgreSQL
- OpenAI API key
- ngrok (for local iOS testing)

### Installation

1. **Navigate to backend directory:**
   ```bash
   cd backend
   ```

2. **Create virtual environment:**
   ```bash
   python3 -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

3. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

4. **Configure environment variables:**
   ```bash
   cp .env.example .env
   ```

   Edit `.env` and add your keys:
   ```
   OPENAI_API_KEY=sk-proj-your-key-here
   DATABASE_URL=postgresql://localhost/chadai
   FLASK_DEBUG=True
   PORT=5000
   ```

5. **Set up PostgreSQL database:**
   ```bash
   # Create database
   createdb chadai

   # Run migrations
   alembic upgrade head
   ```

6. **Run the backend:**
   ```bash
   python app.py
   ```

   Or use the convenience script:
   ```bash
   chmod +x run.sh
   ./run.sh
   ```

   Backend will start on `http://localhost:5000`

### Testing Backend

```bash
# Health check
curl http://localhost:5000/health

# Test text generation (example)
curl -X POST http://localhost:5000/generate/text \
  -H "Content-Type: application/json" \
  -d '{"message": "Hey how are you?"}'
```

---

## iOS Frontend Setup

### Prerequisites

- macOS with Xcode 16.4+
- iOS 18.5+ (deployment target)
- Running backend (see above)

### Installation

1. **Open Xcode project:**
   ```bash
   open chadaiFrontend/chadaiFrontend.xcodeproj
   ```

2. **Configure backend URL:**

   The app is currently configured to use ngrok tunnel:
   ```
   https://dbd184b87a2c.ngrok-free.app
   ```

   To change this, edit `chadaiFrontend/Services/ChadAPIService.swift`:
   ```swift
   private let baseURL: String = "YOUR_BACKEND_URL"
   ```

3. **Run the app:**
   - Select a simulator (iPhone 16 recommended)
   - Press `Cmd + R` or click the Run button
   - The app will launch with the home screen

### Using ngrok for Local Testing

If you want to test with a local backend from a physical iPhone:

1. **Install ngrok:** https://ngrok.com/

2. **Start ngrok tunnel:**
   ```bash
   ngrok http 5000
   ```

3. **Copy the ngrok URL** (e.g., `https://abc123.ngrok-free.app`)

4. **Update iOS app:**
   Edit `ChadAPIService.swift` and replace `baseURL` with your ngrok URL

---

## How It Works

### Architecture

**iOS App (SwiftUI + MVVM):**
- `HomeView`: Main screen with three action buttons
- `ScreenshotUploadView`: Photo picker for screenshot upload
- `TextInputView`: Text editor for pasting full conversation history
- `ResponseView`: Displays Chad's generated response
- **`ChatView`**: Interactive chatbot with ChatGPT-style interface
- `ChadAPIService`: Handles all backend API calls (async/await)

**Backend (Flask):**
- `POST /generate/text`: Takes conversation history, analyzes context, returns pickup line
- `POST /generate/image`: Takes screenshot, extracts text with OpenAI Vision, generates response
- **`POST /chat`**: Interactive multi-turn conversation with Chad
- `GET /health`: Health check endpoint

**OpenAI Integration:**
- **Model:** GPT-4.1 for text generation and chat
- **Vision API:** GPT-4.1 for screenshot OCR and conversation extraction
- **Personas:**
  - Pickup line generation: Confident, witty, short responses
  - Interactive chat: Conversational dating coach for advice and strategy
- **Context-aware:** Analyzes full conversation history for intelligent responses

**Database:**
- PostgreSQL stores all requests (text/image), responses, and timestamps
- Uses SQLAlchemy ORM with Alembic migrations

### Data Flow

1. **Text Input Flow:**
   ```
   User pastes conversation → TextInputView → ChadAPIService
   → POST /generate/text → OpenAI GPT-4o (analyzes context) → Response
   → ResponseView → User copies to clipboard
   ```

2. **Screenshot Flow:**
   ```
   User selects photo → ScreenshotUploadView → ChadAPIService
   → POST /generate/image → OpenAI Vision (OCR) → GPT-4.1 (response)
   → ResponseView → User copies to clipboard
   ```

3. **Chat Flow:**
   ```
   User opens chat → ChatView → Sends message → ChadAPIService
   → POST /chat (with full message history) → OpenAI GPT-4.1
   → Chad's response appears in chat bubble → Conversation continues
   ```

---

## Deployment

### Deploying Backend to Heroku

1. **Create Heroku app:**
   ```bash
   heroku create your-app-name
   ```

2. **Add PostgreSQL:**
   ```bash
   heroku addons:create heroku-postgresql:mini
   ```

3. **Set environment variables:**
   ```bash
   heroku config:set OPENAI_API_KEY=your-key-here
   heroku config:set FLASK_DEBUG=False
   ```

4. **Deploy:**
   ```bash
   git add .
   git commit -m "Deploy Chad AI backend"
   git push heroku main
   ```

5. **Run migrations:**
   ```bash
   heroku run alembic upgrade head
   ```

6. **Update iOS app** with Heroku URL in `ChadAPIService.swift`

### iOS App Store Deployment

1. Archive the app in Xcode: `Product → Archive`
2. Upload to App Store Connect
3. Submit for review

**Note:** For production, you'll need:
- Apple Developer account ($99/year)
- App icons and screenshots
- Privacy policy (required for OpenAI data usage)

---

## API Reference

### `POST /generate/text`

Generate pickup line from conversation history.

**Request:**
```json
{
  "message": "You: Hey! How's it going?\nHer: Pretty good! Just got off work.\nYou: That's awesome! What do you do?\nHer: I'm a graphic designer.\nYou: That's so cool!"
}
```

**Response:**
```json
{
  "reply": "I'd love to see your work sometime. Maybe over coffee? ☕",
  "request_id": 123
}
```

**Note:** The `message` field can contain:
- Single messages: `"Hey, how are you?"`
- Full conversations: Multi-line text with back-and-forth exchanges
- Any format: The AI will analyze the context and respond appropriately

### `POST /generate/image`

Generate pickup line from screenshot.

**Request:**
- Content-Type: `multipart/form-data`
- Field: `image` (image file)

**Response:**
```json
{
  "reply": "Loving the vibe here! Want to keep this energy going over coffee? ☕",
  "extracted_text": "Her: Haha that's so funny\nYou: I know right!",
  "request_id": 124
}
```

### `POST /chat`

Interactive chat with Chad for dating advice.

**Request:**
```json
{
  "messages": [
    {"role": "user", "content": "How do I start a conversation with someone I just met?"},
    {"role": "assistant", "content": "Start with confidence! Make eye contact..."},
    {"role": "user", "content": "What if they seem shy?"}
  ]
}
```

**Response:**
```json
{
  "reply": "If they're shy, ease them in. Ask open-ended questions about their interests. People love talking about what they're passionate about. Keep it light and fun!",
  "request_id": 125
}
```

**Note:** The `messages` array contains the full conversation history. Each message has:
- `role`: Either "user" or "assistant"
- `content`: The message text

The backend sends the full conversation to OpenAI to maintain context.

---

## Development

### Database Migrations

**Create new migration:**
```bash
cd backend
alembic revision --autogenerate -m "description"
```

**Apply migrations:**
```bash
alembic upgrade head
```

**Rollback:**
```bash
alembic downgrade -1
```

### Running Tests

**iOS (Unit Tests):**
```bash
cd chadaiFrontend
xcodebuild test -project chadaiFrontend.xcodeproj \
  -scheme chadaiFrontend \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

**Backend:**
*(Tests not yet implemented - TODO for post-MVP)*

---

## Troubleshooting

### iOS App Can't Connect to Backend

1. **Check backend is running:** `curl http://localhost:5000/health`
2. **Verify URL in ChadAPIService.swift** matches your backend
3. **Check ngrok tunnel** is active if using ngrok
4. **iOS Simulator network:** Simulator can access localhost directly

### OpenAI API Errors

- **401 Unauthorized:** Check `OPENAI_API_KEY` in `.env`
- **429 Rate Limit:** You've exceeded API quota, add billing
- **500 Server Error:** Check backend logs for details

### Database Connection Issues

- **PostgreSQL not running:** `brew services start postgresql` (Mac)
- **Database doesn't exist:** `createdb chadai`
- **Heroku DATABASE_URL:** Automatically set by Heroku addon

---

## Tech Stack

- **iOS:** SwiftUI, PhotosUI, URLSession (async/await)
- **Backend:** Flask, Flask-SQLAlchemy, Flask-CORS
- **Database:** PostgreSQL with Alembic migrations
- **AI:** OpenAI GPT-4.1, OpenAI Vision API
- **Deployment:** Heroku (backend), TestFlight/App Store (iOS)

---

## MVP Features

✅ Upload screenshot and get AI response
✅ Paste full conversation and get contextual pickup line
✅ **Interactive chat with Chad** for dating advice and strategy
✅ Copy response to clipboard
✅ Beautiful gradient UI with pink theme
✅ MVVM architecture
✅ Error handling and loading states
✅ Context-aware AI responses
✅ ChatGPT-style messaging interface

**Not Included in MVP:**
- User authentication/login
- Message history
- User profiles
- In-app purchases
- Analytics

---

## License

MIT License - Built for educational/portfolio purposes.

## Credits

Created by Seungho Choi
Powered by OpenAI GPT-4o
