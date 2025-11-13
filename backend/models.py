"""
Database models for Chad AI.
"""

from datetime import datetime
from flask_sqlalchemy import SQLAlchemy

db = SQLAlchemy()


class Request(db.Model):
    """Stores all user requests and AI responses."""

    __tablename__ = 'requests'

    id = db.Column(db.Integer, primary_key=True)
    request_type = db.Column(db.String(20), nullable=False)  # 'text' or 'image'
    input_text = db.Column(db.Text, nullable=True)  # The extracted/provided text
    ai_response = db.Column(db.Text, nullable=False)  # Chad's response
    created_at = db.Column(db.DateTime, default=datetime.utcnow, nullable=False)

    def __repr__(self):
        return f'<Request {self.id} - {self.request_type}>'

    def to_dict(self):
        """Convert to dictionary for JSON serialization."""
        return {
            'id': self.id,
            'request_type': self.request_type,
            'input_text': self.input_text,
            'ai_response': self.ai_response,
            'created_at': self.created_at.isoformat()
        }
