import subprocess
import sys
from content import get_daily_content


def send_notification(title: str, body: str) -> None:
    if sys.platform == "linux":
        try:
            subprocess.run(
                ["notify-send", "--app-name=Self Improvement", "--urgency=normal", title, body],
                check=True,
            )
            return
        except (FileNotFoundError, subprocess.CalledProcessError):
            pass
        # fallback: plyer works on Linux too if libnotify-bin is missing
        try:
            from plyer import notification

            notification.notify(title=title, message=body, app_name="Self Improvement", timeout=10)
            return
        except Exception:
            pass
        print(f"\n{'='*50}\n{title}\n{body}\n{'='*50}")
    elif sys.platform == "darwin":
        script = f'display notification "{body}" with title "{title}"'
        subprocess.run(["osascript", "-e", script], check=False)
    elif sys.platform == "win32":
        try:
            from plyer import notification

            notification.notify(title=title, message=body, app_name="Self Improvement", timeout=10)
        except ImportError:
            print(f"[NOTIFICATION] {title}\n{body}")
    else:
        print(f"[NOTIFICATION] {title}\n{body}")


def send_daily_notification() -> None:
    content = get_daily_content()
    category = content["category"]
    curated = content["curated_tip"]
    ai_tip = content["ai_tip"]

    title = f"Self Improvement: {category}"

    if ai_tip:
        body = f"{curated}\n\nAI tip: {ai_tip}"
    else:
        body = curated

    send_notification(title, body)
    print(f"[{category}] Notification sent.")
    if ai_tip:
        print(f"  Curated: {curated}")
        print(f"  AI:      {ai_tip}")
    else:
        print(f"  Tip: {curated}")
