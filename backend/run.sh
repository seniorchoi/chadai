#!/bin/bash

# Chad AI Backend - Local Development Script

echo "🔥 Starting Chad AI Backend..."
echo ""

# Check if virtual environment exists
if [ ! -d "venv" ]; then
    echo "📦 Creating virtual environment..."
    python3 -m venv venv
fi

# Activate virtual environment
echo "🔌 Activating virtual environment..."
source venv/bin/activate

# Install dependencies
echo "📥 Installing dependencies..."
pip install -q -r requirements.txt

# Check if .env exists
if [ ! -f ".env" ]; then
    echo "⚠️  .env file not found!"
    echo "📝 Please copy .env.example to .env and fill in your API keys"
    echo ""
    echo "   cp .env.example .env"
    echo ""
    exit 1
fi

# Run database migrations if needed
# Uncomment this when migrations are set up:
# echo "🗃️  Running database migrations..."
# alembic upgrade head

# Start the Flask server
echo ""
echo "✅ Backend ready!"
echo "📱 Connect iOS app to: http://localhost:5000"
echo "🌐 Or via ngrok: https://dbd184b87a2c.ngrok-free.app"
echo ""

python app.py
