"""
Habit Streak Tracker

Problem: habits die because you cannot see progress, and one missed
day feels like failure, so people quit. This tool tracks daily habits
and counts streaks, with one grace day a week so a single miss does
not wipe out the streak.

Run:
    python habit_tracker.py add "Reading"
    python habit_tracker.py done "Reading"
    python habit_tracker.py list
    python habit_tracker.py week
"""

import json
import sys
from datetime import date, timedelta
from pathlib import Path


DATA_FILE = Path(__file__).parent / "habits.json"


def load_data():
    if not DATA_FILE.exists():
        return {"habits": {}}
    return json.loads(DATA_FILE.read_text(encoding="utf-8"))


def save_data(data):
    DATA_FILE.write_text(json.dumps(data, indent=2), encoding="utf-8")


def parse_dates(done_list):
    return {date.fromisoformat(item) for item in done_list}


def streak_ending_on(done_dates, end):
    streak = 0
    grace_used = False
    day = end
    while True:
        if day in done_dates:
            streak += 1
            day -= timedelta(days=1)
        elif not grace_used:
            grace_used = True
            day -= timedelta(days=1)
        else:
            break
    return streak


def current_streak(done_list, today):
    done_dates = parse_dates(done_list)
    if not done_dates:
        return 0
    if today in done_dates:
        end = today
    else:
        end = today - timedelta(days=1)
    return streak_ending_on(done_dates, end)


def longest_streak(done_list):
    done_dates = parse_dates(done_list)
    if not done_dates:
        return 0
    return max(streak_ending_on(done_dates, day) for day in done_dates)


def format_days(count):
    if count == 1:
        return "1 day"
    return f"{count} days"


def show_usage():
    print("Habit Streak Tracker")
    print("Usage:")
    print('  python habit_tracker.py add "Reading"')
    print('  python habit_tracker.py done "Reading"')
    print("  python habit_tracker.py list")
    print("  python habit_tracker.py week")


def add_habit(data, name):
    if name in data["habits"]:
        print(f"Habit '{name}' already exists.")
        return
    data["habits"][name] = {"created": date.today().isoformat(), "done": []}
    save_data(data)
    print(f"Added habit '{name}'.")


def mark_done(data, name, today):
    if name not in data["habits"]:
        print(f"No habit called '{name}'. Use 'list' to see your habits.")
        sys.exit(1)
    done_list = data["habits"][name]["done"]
    if today.isoformat() in done_list:
        print(f"'{name}' is already marked done for today.")
        return
    done_list.append(today.isoformat())
    done_list.sort()
    save_data(data)
    streak = current_streak(done_list, today)
    print(f"Marked '{name}' as done for today. Current streak: {format_days(streak)}.")


def list_habits(data, today):
    if not data["habits"]:
        print("No habits yet. Add one with: python habit_tracker.py add \"Reading\"")
        return
    print("Habits:")
    for name in sorted(data["habits"]):
        done_list = data["habits"][name]["done"]
        current = current_streak(done_list, today)
        longest = longest_streak(done_list)
        print(f"- {name}: current streak {format_days(current)}, longest streak {format_days(longest)}")


def show_week(data, today):
    if not data["habits"]:
        print("No habits yet. Add one with: python habit_tracker.py add \"Reading\"")
        return
    days = [today - timedelta(days=i) for i in range(6, -1, -1)]
    print(f"Last 7 days ({days[0].strftime('%d %b')} - {days[-1].strftime('%d %b')}):")
    print("Habit".ljust(14) + " ".join(day.strftime("%d").ljust(2) for day in days))
    for name in sorted(data["habits"]):
        done_dates = parse_dates(data["habits"][name]["done"])
        marks = ["X" if day in done_dates else "-" for day in days]
        count = sum(1 for day in days if day in done_dates)
        print(name.ljust(14) + " ".join(mark.ljust(2) for mark in marks) + f"  ({count} of 7 days)")


def main():
    args = sys.argv[1:]
    if not args:
        show_usage()
        return
    command = args[0]
    data = load_data()
    today = date.today()
    if command == "add":
        if len(args) < 2:
            print("Please give a habit name. Example: python habit_tracker.py add \"Reading\"")
            sys.exit(1)
        add_habit(data, args[1])
    elif command == "done":
        if len(args) < 2:
            print("Please give a habit name. Example: python habit_tracker.py done \"Reading\"")
            sys.exit(1)
        mark_done(data, args[1], today)
    elif command == "list":
        list_habits(data, today)
    elif command == "week":
        show_week(data, today)
    else:
        print(f"Unknown command '{command}'. Use: add, done, list, week.")
        sys.exit(1)


if __name__ == "__main__":
    main()
