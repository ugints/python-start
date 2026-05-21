import os
from dotenv import load_dotenv

load_dotenv()

NOTIFICATION_TIME = os.getenv("NOTIFICATION_TIME", "09:00")
ANTHROPIC_API_KEY = os.getenv("ANTHROPIC_API_KEY", "")
AI_ENABLED = bool(ANTHROPIC_API_KEY)

CATEGORIES = [
    "physical_health",
    "mental_health",
    "learning",
    "social",
    "productivity",
]
