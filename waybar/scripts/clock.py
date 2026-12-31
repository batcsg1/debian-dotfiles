#!/usr/bin/env python3
# Waybar clock that follows the 12h/24h switch (clock-format.sh), printing one
# JSON line per second: the time, or with "date" the date tab next to it.
# Waybar's own clock can only change format when it is clicked itself, and that
# click opens the calendar popup.
import calendar
import datetime
import json
import os
import sys
import time

STATE = os.path.join(os.environ.get("XDG_CACHE_HOME", os.path.expanduser("~/.cache")), "waybar-clock-format")

SEP = "<span color='#5a6c61'> | </span>"


def hour_format():
    try:
        with open(STATE) as f:
            return "24" if f.read().strip() == "24" else "12"
    except OSError:
        return "12"


def tooltip(now):
    # same look as the old built-in tooltip: month in text, weekdays in slate, today in plumage green
    cal = calendar.TextCalendar(firstweekday=6).formatmonth(now.year, now.month).rstrip("\n").split("\n")
    lines = [f"<span color='#e3e8e3'><b>{cal[0]}</b></span>", f"<span color='#9aabad'>{cal[1]}</span>"]
    for week in cal[2:]:
        cells = [week[i:i + 3] for i in range(0, len(week), 3)]
        lines.append("".join(
            f"<span color='#8cb88f'><b><u>{c}</u></b></span>" if c.strip() == str(now.day) else c
            for c in cells))
    return "<tt>" + "\n".join(lines) + "</tt>"


# "date" prints the date tab (day, date, timezone); anything else the time tab
PART = sys.argv[1] if len(sys.argv) > 1 else "time"

while True:
    now = datetime.datetime.now().astimezone()
    if PART == "date":
        # Nerd Font icons: calendar-month, calendar, globe
        text = (f"<span color='#9aabad'>\U000f0e17</span> {now:%a * %b}{SEP}"
                f"<span color='#9aabad'>\uf073</span> {now:%Y-%m-%d}{SEP}"
                f"<span color='#9aabad'>\uef4b</span> {now:%z}")
    else:
        # the time sits on the plumage green tab, so its clock icon is drawn dark (crust)
        clock = now.strftime("%H:%M:%S" if hour_format() == "24" else "%I:%M:%S %p")
        text = f"<span color='#0a0f0c'>\uf017</span> {clock}"
    print(json.dumps({"text": text, "tooltip": tooltip(now)}), flush=True)
    time.sleep(1 - (time.time() % 1))  # tick on the second
