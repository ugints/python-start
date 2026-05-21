import random
import datetime
from config import AI_ENABLED, ANTHROPIC_API_KEY, CATEGORIES

CURATED_TIPS = {
    "physical_health": [
        "Do 10 minutes of stretching to start your day.",
        "Drink a glass of water before each meal today.",
        "Take a 20-minute walk outside.",
        "Do 3 sets of push-ups or bodyweight squats.",
        "Go to bed 30 minutes earlier tonight.",
        "Stand up and move for 5 minutes every hour.",
        "Prep a healthy meal instead of ordering out.",
    ],
    "mental_health": [
        "Write 3 things you're grateful for today.",
        "Spend 10 minutes meditating or doing deep breathing.",
        "Journal for 5 minutes — write whatever's on your mind.",
        "Take a 10-minute digital detox break.",
        "Do one thing today purely for fun.",
        "Reach out to a friend or family member to check in.",
        "Practice saying no to something that drains your energy.",
    ],
    "learning": [
        "Read for 20 minutes — a book, article, or paper.",
        "Watch one educational video or lecture today.",
        "Learn 5 new words in a language you want to speak.",
        "Practice a skill you've been meaning to improve.",
        "Summarize something you learned recently — teaching it solidifies it.",
        "Listen to an educational podcast on your commute.",
        "Take notes on one idea that intrigued you this week.",
    ],
    "social": [
        "Send a thoughtful message to someone you haven't talked to in a while.",
        "Give someone a genuine compliment today.",
        "Do a small act of kindness for a stranger.",
        "Have a real, phone-in-hand-down conversation with someone.",
        "Express appreciation to someone who's helped you.",
        "Introduce yourself to someone new.",
        "Help someone with a task without being asked.",
    ],
    "productivity": [
        "Write down your top 3 priorities for today before starting work.",
        "Clear your most cluttered workspace — physical or digital.",
        "Do the task you've been procrastinating on for 5 minutes (just start).",
        "Review your goals for this month and check your progress.",
        "Block 90 minutes of deep work time — no distractions.",
        "Unsubscribe from 5 email lists you no longer read.",
        "Plan tomorrow's schedule the night before.",
    ],
}


def get_category_for_today() -> str:
    day_index = datetime.date.today().toordinal() % len(CATEGORIES)
    return CATEGORIES[day_index]


def get_curated_tip(category: str) -> str:
    return random.choice(CURATED_TIPS[category])


def get_ai_tip(category: str) -> str | None:
    if not AI_ENABLED:
        return None
    try:
        import anthropic

        client = anthropic.Anthropic(api_key=ANTHROPIC_API_KEY)
        category_label = category.replace("_", " ")
        message = client.messages.create(
            model="claude-haiku-4-5-20251001",
            max_tokens=150,
            messages=[
                {
                    "role": "user",
                    "content": (
                        f"Give me one specific, actionable self-improvement tip for today "
                        f"in the category of '{category_label}'. "
                        f"Keep it to 1-2 sentences. Be concrete and motivating. "
                        f"No preamble, just the tip."
                    ),
                }
            ],
        )
        return message.content[0].text.strip()
    except Exception as e:
        print(f"AI tip generation failed: {e}")
        return None


def get_daily_content() -> dict:
    category = get_category_for_today()
    curated = get_curated_tip(category)
    ai_tip = get_ai_tip(category)

    return {
        "category": category.replace("_", " ").title(),
        "curated_tip": curated,
        "ai_tip": ai_tip,
    }
