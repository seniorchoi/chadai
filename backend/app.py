"""
Chad AI Flask Backend
Main application with API endpoints.
"""

from flask import Flask, request, jsonify
from flask_cors import CORS
from werkzeug.utils import secure_filename
import os

from config import config
from services.openai_service import openai_service


def create_app():
    """Application factory pattern."""
    app = Flask(__name__)

    # Configuration
    app.config.from_object(config)

    # Enable CORS for iOS app
    CORS(app, resources={
        r"/*": {
            "origins": "*",
            "methods": ["GET", "POST", "OPTIONS"],
            "allow_headers": ["Content-Type"]
        }
    })

    return app


app = create_app()


# ============================================================================
# API Endpoints
# ============================================================================

@app.route('/health', methods=['GET'])
def health_check():
    """Health check endpoint."""
    return jsonify({
        'status': 'healthy',
        'service': 'Chad AI Backend',
        'version': '1.0.0'
    })


@app.route('/generate/text', methods=['POST'])
def generate_from_text():
    """
    Generate pickup line from conversation history.

    Request body:
        {
            "message": "Full conversation with multiple exchanges...\nYou: Hey!\nHer: Hi there!\nYou: How's your day?"
        }

    Response:
        {
            "reply": "Chad's flirty response"
        }
    """
    try:
        data = request.get_json()

        if not data or 'message' not in data:
            return jsonify({'error': 'Missing "message" field'}), 400

        message = data['message'].strip()

        if not message:
            return jsonify({'error': 'Message cannot be empty'}), 400

        # Generate pickup line
        reply = openai_service.generate_pickup_line(message)

        return jsonify({
            'reply': reply
        })

    except Exception as e:
        app.logger.error(f"Error in /generate/text: {str(e)}")
        return jsonify({'error': str(e)}), 500


@app.route('/generate/image', methods=['POST'])
def generate_from_image():
    """
    Generate pickup line from screenshot image.

    Request:
        Multipart form data with 'image' file

    Response:
        {
            "reply": "Chad's flirty response",
            "extracted_text": "Conversation extracted from image"
        }
    """
    try:
        # Check if image file is present
        if 'image' not in request.files:
            return jsonify({'error': 'No image file provided'}), 400

        file = request.files['image']

        if file.filename == '':
            return jsonify({'error': 'No file selected'}), 400

        # Read image bytes
        image_bytes = file.read()

        if not image_bytes:
            return jsonify({'error': 'Empty file'}), 400

        # Process screenshot: extract text + generate response
        extracted_text, reply = openai_service.generate_from_screenshot(image_bytes)

        return jsonify({
            'reply': reply,
            'extracted_text': extracted_text
        })

    except Exception as e:
        app.logger.error(f"Error in /generate/image: {str(e)}")
        return jsonify({'error': str(e)}), 500


@app.route('/chat', methods=['POST'])
def chat():
    """
    Interactive chat with Chad AI.

    Request body:
        {
            "messages": [
                {"role": "user", "content": "How do I start a conversation?"},
                {"role": "assistant", "content": "Start with confidence..."},
                {"role": "user", "content": "What should I say next?"}
            ]
        }

    Response:
        {
            "reply": "Chad's response to the latest message"
        }
    """
    try:
        data = request.get_json()

        if not data or 'messages' not in data:
            return jsonify({'error': 'Missing "messages" field'}), 400

        messages = data['messages']

        if not isinstance(messages, list) or len(messages) == 0:
            return jsonify({'error': 'Messages must be a non-empty array'}), 400

        # Generate chat response
        reply = openai_service.chat_with_chad(messages)

        return jsonify({
            'reply': reply
        })

    except Exception as e:
        app.logger.error(f"Error in /chat: {str(e)}")
        return jsonify({'error': str(e)}), 500


# ============================================================================
# Run Application
# ============================================================================

if __name__ == '__main__':
    port = config.PORT
    debug = config.DEBUG

    print(f"\n🔥 Chad AI Backend starting on port {port}...")
    print(f"📱 iOS app should connect to: http://localhost:{port}\n")

    app.run(host='0.0.0.0', port=port, debug=debug)
