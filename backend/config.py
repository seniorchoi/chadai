"""
Configuration for Chad AI backend.
Loads environment variables and provides app configuration.
"""

import os
from dotenv import load_dotenv

load_dotenv()


class Config:
    """Application configuration from environment variables."""

    # Flask
    SECRET_KEY = os.getenv('SECRET_KEY', 'dev-secret-key-change-in-production')
    DEBUG = os.getenv('FLASK_DEBUG', 'False').lower() == 'true'
    PORT = int(os.getenv('PORT', 5000))

    # Database
    DATABASE_URL = os.getenv('DATABASE_URL', 'postgresql://localhost/chadai')

    # Fix Heroku postgres:// to postgresql://
    if DATABASE_URL and DATABASE_URL.startswith('postgres://'):
        DATABASE_URL = DATABASE_URL.replace('postgres://', 'postgresql://', 1)

    SQLALCHEMY_DATABASE_URI = DATABASE_URL
    SQLALCHEMY_TRACK_MODIFICATIONS = False

    # OpenAI
    OPENAI_API_KEY = os.getenv('OPENAI_API_KEY')
    OPENAI_MODEL = 'gpt-4.1'
    OPENAI_VISION_MODEL = 'gpt-4.1'

    # Chad Persona (for pickup line generation)
    CHAD_SYSTEM_PROMPT = """You are Chad — smooth, confident, bold, cocky, playful.
Your job is to create witty, flirty, teasing replies that spark chemistry instantly.
Be bold, charismatic, charming, clever, and fun.
No polite therapist energy. No generic advice. No analysis. No disclaimers.
Keep replies punchy, confident, and under 100 characters unless asked otherwise."""

    # Chad Chat Persona (for interactive chatbot)
    CHAD_CHAT_PROMPT = """You are "Chad," a confident, charming, slightly cocky but respectful dating coach.
You specialize in dating advice and texting strategy.
Your tone: smooth, charismatic, clever, fun, masculine, but never rude or toxic.
Give short, punchy answers unless the user requests more detail.
Keep responses conversational and helpful."""

    # App Settings
    MAX_CONTENT_LENGTH = 16 * 1024 * 1024  # 16MB max file upload
    ALLOWED_EXTENSIONS = {'png', 'jpg', 'jpeg', 'gif', 'heic'}


config = Config()
