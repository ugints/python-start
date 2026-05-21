#!/usr/bin/env python3
"""
Self Improvement Notifier
Sends daily OS notifications with self-improvement tips.

Usage:
  python main.py          # Start the scheduler (runs continuously)
  python main.py --now    # Send a notification immediately and exit
"""
import sys
from notifier import send_daily_notification
from scheduler import start


def main() -> None:
    if "--now" in sys.argv:
        send_daily_notification()
    else:
        start()


if __name__ == "__main__":
    main()
