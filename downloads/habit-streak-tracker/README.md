# Habit Streak Tracker

## Problem

Habits die because you cannot see progress. You do something for a few days, miss one day, and it feels like failure, so you quit. I wanted a tool that shows the streak plainly and forgives one missed day, so a single miss does not wipe out the work.

## What it does

- Add habits and mark them done for today
- Shows the current streak and the longest streak for each habit
- Shows a summary of the last 7 days
- Saves everything in habits.json on the machine, so the streak is still there when you open the tool again

## How to run

Python 3.8 or above is needed. There is nothing to install, the tool only uses the standard library.

Add a habit:

```
python habit_tracker.py add "Reading"
```

Mark today as done:

```
python habit_tracker.py done "Reading"
```

See all habits with their streaks:

```
python habit_tracker.py list
```

See the last 7 days:

```
python habit_tracker.py week
```

## Screenshots

Real output from a test run:

![Habit list](screenshots/list.png)

![Last 7 days](screenshots/week.png)

## How the streak works

This is my own logic.

- The streak counts back from today. If today is not done yet, it counts back from yesterday.
- One missed day is a grace day: it does not break the streak, and it does not add to it.
- Two missed days in a row end the streak.
- The longest streak is the best run in history, counted with the same rule.

Worked example from the test run on 15 November 2026: Reading was done on 9, 10, 11, 13, 14 and 15 November. 12 November was missed, so it used the grace day. Counting back from 15 November: 15, 14, 13, grace day 12, 11, 10, 9 — a current streak of 6 days. The longest streak is 7 days: 26 October to 1 November, all 7 days done in a row.

## Tested result

On a test run on 15 November 2026:

- Reading: current streak 6 days, longest streak 7 days
- Exercise: current streak 2 days, longest streak 4 days
- Meditation: current streak 0 days, longest streak 0 days

Last 7 days: Reading 6 of 7 days, Exercise 4 of 7 days, Meditation 0 of 7 days.

Marking the same habit done twice in one day does nothing the second time. An unknown habit prints a plain error instead of crashing.

## Tech used and why

Python, because I know it and it is easy to run on Windows.

Standard library only (json, datetime, pathlib). No library to install, so setup is just running the file.

A JSON file for data, because it keeps the data on the machine in a format I can open and read. No database, no account, no server.

## What was difficult

1. The streak rule was the hard part. Counting back is easy until a missed day shows up. I had to decide what one missed day means, and make the longest streak use the same rule, or the two numbers would disagree.

2. "Today not done yet" is not the same as "today missed". The count has to start from yesterday in that case, or the streak would look broken before the day is over.

3. Marking a habit done twice in one day must not add the date twice, or the data would fill up with duplicates. I check first and do nothing the second time.

## What I learned

- How to store dates as text and compare them
- How a small rule change changes every number the tool shows
- How to keep data in a plain file instead of a database, and why that is enough for a small tool

## What I would improve next

- A reminder that runs once a day and asks if today's habits are done
- A monthly view that shows the whole month at a glance
- A simple GUI for people who do not use the terminal

## How I built it

I used AI for boilerplate code and for debugging. The idea and the streak and grace-day rules are mine.
