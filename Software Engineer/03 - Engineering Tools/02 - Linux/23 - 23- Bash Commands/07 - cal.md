# cal

*Linux › 23: Bash Commands*

Source: https://algorithmxlr8.io/software-engineer/cs-core/linux/cal

`cal` prints a calendar. It is the least serious command in this module and occasionally exactly what you need.

---

## 1. Printing a Calendar

![The three ways to ask cal for a range](../images/cal/1785570757646-288223226.png)

```bash
cal                # this month
cal 2026           # the whole year
cal 8 2026         # one specific month
cal -3             # last month, this month, next month
```

Today's date is highlighted, which is the main reason to use it over looking at a clock.

---

## 2. It May Need Installing

```bash
sudo apt install ncal      # Debian and Ubuntu
sudo dnf install util-linux # Red Hat
```

Minimal server images often leave it out, along with most things that are convenient rather than necessary.

---

## 3. A Real-Life Analogy

A wall calendar in a room full of screens.

Everything it shows is available elsewhere. It is quicker to glance at than to look up, which is the entire justification.

---

## 4. Useful Options

```bash
cal -m          # weeks start on Monday
cal -j          # day of the year instead of day of the month
ncal            # vertical layout
ncal -w         # show week numbers
```

`cal -j` gives the day of the year, which some log formats and backup schemes use.

---

## 5. Where It Is Actually Useful

```bash
cal 2 2024      # was it a leap year
cal -3          # planning across a month boundary
ncal -w         # which week number is this
```

Week numbers come up in sprint planning and in some reporting systems, and working one out by hand is genuinely annoying.

---

## 6. Historical Oddities

```bash
cal 9 1752
```

Eleven days are missing from that month. Britain and its colonies switched from the Julian to the Gregorian calendar and skipped them.

`cal` reproduces this faithfully. It is a small reminder that date handling has genuine edge cases baked into history.

---

## 7. Scripting With Dates

```bash
date -d "next friday" +%F
date -d "$(date +%Y-%m-01) +1 month -1 day" +%F    # last day of this month
```

`cal` is for looking at. For anything a script needs to calculate, `date` is the tool, and it handles month lengths and leap years correctly.

---

