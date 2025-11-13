"""
OpenAI integration service for Chad AI.
Handles text generation and image OCR via Vision API.
"""

import base64
from io import BytesIO
from openai import OpenAI
from config import config


class OpenAIService:
    """Service for interacting with OpenAI API."""

    def __init__(self):
        self.client = OpenAI(api_key=config.OPENAI_API_KEY)
        self.model = config.OPENAI_MODEL
        self.vision_model = config.OPENAI_VISION_MODEL
        self.system_prompt = config.CHAD_SYSTEM_PROMPT

    def generate_pickup_line(self, message: str) -> str:
        """
        Generate a flirty pickup line based on conversation history.

        Args:
            message: The full conversation or message context (can be multi-line)

        Returns:
            Chad's witty response
        """
        try:
            # Build contextual prompt for full conversation analysis
            prompt = f"""Here's a conversation between a user and someone they're interested in:

{message}

Analyze this conversation and generate a smooth, flirty response that the user can send next.
Consider the conversation flow, tone, and context. Identify what was said most recently and respond
appropriately. Be witty, confident, and make sure your response fits naturally into the conversation.
Make the reply bold, playful, teasing, and flirtatious — avoid polite or generic responses."""

            response = self.client.chat.completions.create(
                model=self.model,
                messages=[
                    {"role": "system", "content": self.system_prompt},
                    {"role": "user", "content": prompt}
                ],
                temperature=0.8,
                max_tokens=150
            )

            reply = response.choices[0].message.content.strip()
            # Remove quotes if OpenAI added them
            if reply.startswith('"') and reply.endswith('"'):
                reply = reply[1:-1]

            return reply

        except Exception as e:
            raise Exception(f"OpenAI API error: {str(e)}")

    def extract_text_from_image(self, image_bytes: bytes) -> str:
        """
        Extract conversation text from screenshot using OpenAI Vision API.

        Args:
            image_bytes: The screenshot image bytes

        Returns:
            Extracted conversation text focusing on the last message
        """
        try:
            # Encode image to base64
            base64_image = base64.b64encode(image_bytes).decode('utf-8')

            response = self.client.chat.completions.create(
                model=self.vision_model,
                messages=[
                    {
                        "role": "user",
                        "content": [
                            {
                                "type": "text",
                                "text": """This is a screenshot of a text conversation.
                                Please extract the entire conversation, focusing especially on the LAST message sent.
                                Format it as a conversation with clear indicators of who said what.
                                If you can identify who sent the last message, note that clearly."""
                            },
                            {
                                "type": "image_url",
                                "image_url": {
                                    "url": f"data:image/jpeg;base64,{base64_image}"
                                }
                            }
                        ]
                    }
                ],
                max_tokens=500
            )

            extracted_text = response.choices[0].message.content.strip()
            return extracted_text

        except Exception as e:
            raise Exception(f"Vision API error: {str(e)}")

    def generate_from_screenshot(self, image_bytes: bytes) -> tuple[str, str]:
        """
        Process screenshot: extract text, then generate pickup line.

        Args:
            image_bytes: The screenshot image bytes

        Returns:
            Tuple of (extracted_text, pickup_line)
        """
        # Step 1: Extract text from image
        extracted_text = self.extract_text_from_image(image_bytes)

        # Step 2: Generate pickup line based on extracted conversation
        prompt = f"""Here's a conversation from a screenshot:

{extracted_text}

Generate a bold, witty, flirty, teasing response the user can send next. Keep it punchy."""

        try:
            response = self.client.chat.completions.create(
                model=self.model,
                messages=[
                    {"role": "system", "content": self.system_prompt},
                    {"role": "user", "content": prompt}
                ],
                temperature=0.8,
                max_tokens=150
            )

            reply = response.choices[0].message.content.strip()
            # Remove quotes if OpenAI added them
            if reply.startswith('"') and reply.endswith('"'):
                reply = reply[1:-1]

            return extracted_text, reply

        except Exception as e:
            raise Exception(f"OpenAI API error generating response: {str(e)}")

    def chat_with_chad(self, messages: list) -> str:
        """
        Multi-turn conversation with Chad using OpenAI chat format.

        Args:
            messages: List of message dicts with 'role' and 'content'
                     Format: [{"role": "user", "content": "..."}, ...]

        Returns:
            Chad's chat response
        """
        try:
            # Prepend Chad's chat persona as system message
            chat_messages = [
                {"role": "system", "content": config.CHAD_CHAT_PROMPT}
            ] + messages

            response = self.client.chat.completions.create(
                model=self.model,
                messages=chat_messages,
                temperature=0.8,
                max_tokens=300
            )

            reply = response.choices[0].message.content.strip()
            return reply

        except Exception as e:
            raise Exception(f"OpenAI chat API error: {str(e)}")


# Singleton instance
openai_service = OpenAIService()
