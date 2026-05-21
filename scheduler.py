import time
import schedule
from config import NOTIFICATION_TIME
from notifier import send_daily_notification


def start() -> None:
    print(f"Self Improvement Notifier running. Daily notification at {NOTIFICATION_TIME}.")
    schedule.every().day.at(NOTIFICATION_TIME).do(send_daily_notification)

    while True:
        schedule.run_pending()
        time.sleep(30)
