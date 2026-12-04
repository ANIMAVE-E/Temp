# Timestamp

*AI Engineer › NumPy & Pandas for ML/AI Engineers › Time Series with Pandas* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/numpy-pandas-ml/timestamp

Every time you have worked with a whole column of dates in pandas you were holding many moments in time at once. When those dates sit in the index they form a DatetimeIndex and when they sit in a column they form a datetime64 Series that you read through the dt accessor. Either way the container is not one solid thing. It is built out of many individual moments and each moment has its own object with its own name: a Timestamp.

![Timestamp](../images/timestamp/1785442560362-947377439.png)

*The same relationship you already know from NumPy applied to dates. Many scalars make an array many Timestamps make a DatetimeIndex.*

---

## 1. Introduction

Think back to the NumPy Fundamentals module. A NumPy array is a structured collection of individual scalar values and pulling one element out of it hands you a single scalar. A pandas DatetimeIndex works the same way. Pick one element out of it with an index like idx[0] and you get back a single Timestamp. The dt accessor calls you used in the Date and Time Operations lesson such as dt.year or dt.day_of_week give exactly the answers you would get by asking every Timestamp one by one. pandas just computes them in one vectorized pass over the underlying integers instead of looping in Python.

This lesson zooms all the way in. Instead of a whole column of a million order dates you are going to work with exactly one Timestamp at a time: creating it directly reading its attributes doing arithmetic on it comparing it to another Timestamp and converting it back to a plain Python object when some other library needs that. Everything you learn here is the single value version of what the dt accessor was doing across an entire Series all along.

![Introduction](../images/timestamp/1785442560363-348153493.png)

*Same ideas smaller scope. This lesson is about the one Timestamp sitting inside every row of that Series.*

---

## 2. Creating a Timestamp

A Timestamp is pandas own single scalar datetime object and there are a few common ways to get one. You almost never need to build a DatetimeIndex just to look at one date. If you only care about one specific moment you build a Timestamp directly.

---

### 2.1 From a String

The most common way to create a Timestamp is to hand pd.Timestamp a string that looks like a date. It parses it and gives you back a real Timestamp object not just text that happens to look like a date.

```python
import pandas as pd

ts = pd.Timestamp('2024-01-15')
ts
# Timestamp('2024-01-15 00:00:00')

type(ts)
# <class 'pandas.Timestamp'>
```

![From a String](../images/timestamp/1785442560363-911037953.png)

*One line turns plain text into an object pandas actually understands as a date.*

> **Timestamp Parsing Can Be Ambiguous Too**
> 
> pd.Timestamp uses the same parsing rules as pd.to_datetime underneath and it reads slash dates month first. So 01/02/2024 becomes January 2nd not 1st February as most Indian readers would write it. pd.Timestamp has no format or dayfirst option. When the string is day first parse it with pd.to_datetime("01/02/2024", format="%d/%m/%Y") which returns a Timestamp for 2024-02-01 or stick to the unambiguous ISO style 2024-01-15.

---

### 2.2 The Current Moment

When you need to know what time it is right now not some fixed date you typed in pd.Timestamp.now() gives you a Timestamp for the current moment down to microsecond precision.

```python
right_now = pd.Timestamp.now()
right_now
# Timestamp('2026-11-30 12:07:04.637139'), your value will be the moment you run it
```

![The Current Moment](../images/timestamp/1785442560363-830648708.png)

*You will reach for this constantly for anything involving deadlines expirations or overdue checks.*

> **now Versus today**
> 
> pd.Timestamp.now() includes the current time of day in your machine's local clock. pd.Timestamp.today() returns the same thing. Both accept an optional tz argument such as pd.Timestamp.now(tz="Asia/Kolkata") when you want a timezone aware result. Use now() in this lesson. It reads more clearly.

---

### 2.3 Interoperating with datetime.datetime

Here is the detail that makes Timestamp genuinely convenient rather than just another custom object you have to learn: pd.Timestamp is actually a subclass of Python own built in datetime.datetime. That means almost anywhere in Python that expects a plain datetime.datetime you can hand it a pandas Timestamp instead and it will just work.

```python
import datetime

ts = pd.Timestamp('2024-01-15')
isinstance(ts, datetime.datetime)
# True
```

![Interoperating with datetime.datetime](../images/timestamp/1785442560364-648575378.png)

*A Timestamp passes isinstance checks against datetime.datetime so most non pandas code accepts it without complaint.*

> **Almost Everywhere Not Absolutely Everywhere**
> 
> Timestamp adds extra precision like nanoseconds that plain datetime.datetime cannot represent. A handful of libraries that do a strict type check instead of an isinstance check or that cannot handle nanosecond precision will still trip up on a raw Timestamp. That is exactly the case section 7 of this lesson covers.

---

## 3. Attributes on a Single Timestamp

Every component the dt accessor pulled out of a whole column in the Date and Time Operations lesson year month day hour day_of_week and quarter is available directly on one Timestamp too. There is no accessor needed here because you are not sitting on top of a Series anymore. You already have the single value in your hand. Use the day_of_week spelling. The older dayofweek still works in pandas 3.1 but prints a deprecation warning.

```python
ts = pd.Timestamp('2024-01-15 09:30:00')

ts.year        # 2024
ts.month       # 1
ts.day         # 15
ts.hour        # 9
ts.day_of_week # 0  (Monday)
ts.quarter     # 1
```

| Attribute | Returns | Example on 2024-01-15 09:30 |
|---|---|---|
| .year | Four digit year | 2024 |
| .month | 1 through 12 | 1 |
| .day | Day of the month 1 through 31 | 15 |
| .hour | 0 through 23 | 9 |
| .day_of_week | 0 through 6 Monday is 0 | 0 |
| .quarter | 1 through 4 | 1 |

![Attributes on a Single Timestamp](../images/timestamp/1785442560364-307331828.png)

*The exact same components dt.year and dt.month gave you across a whole column now read straight off one value.*

> **Same Monday Is Zero Convention**
> 
> ts.day_of_week uses the identical convention as dt.day_of_week on a Series: Monday is 0 Sunday is 6. That consistency is deliberate it means code you write comparing a single Timestamp against a threshold behaves the same way code comparing a whole column would.

---

## 4. Timestamp Arithmetic with Timedelta

You already saw in the Date and Time Operations lesson that subtracting two datetime columns gives you back a Timedelta not a plain number. The same rule applies to a single Timestamp. Add or subtract a Timedelta and pandas hands you back a brand new Timestamp correctly shifted.

---

### 4.1 Adding a Timedelta to a Timestamp

This is genuinely useful any time you need to compute a date that is some fixed distance away from a reference point a deadline that is a week out or a trial that expires thirty days after signup.

```python
reference = pd.Timestamp('2024-01-15')
one_week_later = reference + pd.Timedelta(days=7)
one_week_later
# Timestamp('2024-01-22 00:00:00')
```

![Adding a Timedelta to a Timestamp](../images/timestamp/1785442560608-780402682.png)

*Add a Timedelta to a Timestamp and pandas hands you back another Timestamp shifted by exactly that span.*

Notice what did not happen here: you did not have to manually track how many days are in January or worry about a month boundary. pd.Timedelta handles the calendar arithmetic correctly every time.

---

### 4.2 Subtracting Two Timestamps

Going the other direction subtracting one Timestamp from another gives you back a Timedelta representing the elapsed span between them exactly like subtracting two whole datetime columns did just for a single pair of values instead of a whole Series.

```python
signed_up = pd.Timestamp('2024-01-15')
today = pd.Timestamp('2024-03-01')

elapsed = today - signed_up
elapsed
# Timedelta('46 days 00:00:00')

elapsed.days
# 46
```

![Subtracting Two Timestamps](../images/timestamp/1785442560610-220711195.png)

*Two single dates in one elapsed duration out. Same pattern as subtracting two datetime columns just for one pair of values.*

> **The Result Is a Timedelta Not an Integer**
> 
> today minus signed_up gives you a Timedelta object that carries days hours minutes and seconds together. If you only want the whole number of days pull it out explicitly with .days exactly the way dt.days worked on a Timedelta Series.

---

## 5. Comparing Timestamps

Because a Timestamp behaves like any other ordered value you can compare two of them directly with the normal comparison operators less than greater than equal to. This is an extremely common real pattern: checking whether a deadline has already passed by comparing it against the current moment.

```python
deadline = pd.Timestamp('2024-01-20 17:00:00')
right_now = pd.Timestamp.now()

is_overdue = right_now > deadline
is_overdue
# True
```

![Comparing Timestamps](../images/timestamp/1785442560610-404843044.png)

*One comparison straight answer. This exact pattern shows up everywhere deadlines and expirations need checking.*

> **Naive and Timezone Aware Timestamps Do Not Compare**
> 
> If one Timestamp carries timezone information and the other does not comparing them raises a TypeError instead of quietly giving you a wrong answer. Keep both sides of a comparison either both naive or both timezone aware and convert one with .tz_localize() or .tz_convert() if they do not already match.

---

## 6. Boundary Checks: is_month_end and is_month_start

Beyond the plain numeric attributes a Timestamp also exposes a set of boolean checks that answer calendar questions directly without you having to work out the math yourself. is_month_end and is_month_start are two of the most useful for everyday business logic.

```python
ts = pd.Timestamp('2024-01-31')
ts.is_month_end
# True
ts.is_month_start
# False

first_of_feb = pd.Timestamp('2024-02-01')
first_of_feb.is_month_start
# True
```

| Attribute | Answer for 2024-02-10 | True when or returns |
|---|---|---|
| .is_month_end | False | True on the last calendar day of its month |
| .is_month_start | False | True on the first calendar day of its month |
| .is_quarter_end | False | True on 31 March 30 June 30 September or 31 December |
| .is_leap_year | True | True when the year has a 29 February |
| .days_in_month | 29 | Number of days in that month as an integer |

The same family has a few more members that save real effort. days_in_month tells you whether February has 28 or 29 days that year and day_name() gives a readable weekday for reports.

```python
ts = pd.Timestamp('2024-02-10')
ts.days_in_month
# 29
ts.is_leap_year
# True
ts.day_name()
# 'Saturday'
```

![Boundary Checks: is_month_end and is_month_start](../images/timestamp/1785442560611-476311702.png)

*Two boolean checks that save you from hand rolling month boundary math every time.*

These checks are exactly the kind of thing billing systems and reporting pipelines lean on constantly. Flagging the last day of the month to trigger a month end report or checking is_month_start to know a new billing cycle just began both come almost for free once you have a Timestamp in hand.

---

## 7. Converting Back to Python datetime

Section 2.3 showed that a Timestamp already passes as a datetime.datetime almost everywhere thanks to it being a subclass. But every so often you will run into a library that specifically wants the real plain standard library type and does not tolerate the extra precision or the subclass. For those cases .to_pydatetime() converts a Timestamp into an actual datetime.datetime instance.

```python
ts = pd.Timestamp('2024-01-15 09:30:00')
plain = ts.to_pydatetime()

type(ts)
# <class 'pandas.Timestamp'>
type(plain)
# <class 'datetime.datetime'>
```

![Converting Back to Python datetime](../images/timestamp/1785442560611-640385597.png)

*When a library insists on the real standard library type this is the one line fix.*

> **When You Actually Need This**
> 
> Most of the time you can hand a Timestamp straight to another library and it will work fine because of the subclass relationship. Reach for to_pydatetime() specifically when you hit an error tied to nanosecond precision or when a library does a strict type check with type() instead of isinstance() and rejects anything that is not exactly datetime.datetime.

---

## 8. Worked Example: Subscription Expiration

Put everything from this lesson together on a problem you will genuinely run into: a user signs up for a subscription and you need to compute exactly when it expires then check whether it already has.

```python
signup = pd.Timestamp('2024-01-15 10:00:00')

# a 30 day trial period
trial_length = pd.Timedelta(days=30)
expiration = signup + trial_length
expiration
# Timestamp('2024-02-14 10:00:00')

right_now = pd.Timestamp.now()
has_expired = right_now > expiration
has_expired
# True, if today is past 2024-02-14
```

![Worked Example: Subscription Expiration](../images/timestamp/1785442560611-287332007.png)

*Three ideas from this lesson working together: creation Timedelta arithmetic and a direct comparison.*

| Step | What runs | What it gives you |
|---|---|---|
| 1. Anchor the signup moment | pd.Timestamp applied to the signup string | A single Timestamp marking when the subscription started |
| 2. Compute the expiration | signup + pd.Timedelta(days=30) | A new Timestamp exactly 30 days later |
| 3. Capture the current moment | pd.Timestamp.now() | A Timestamp for right now |
| 4. Compare | right_now > expiration | A plain boolean expired or not |

Every one of those four steps is something this lesson covered on its own: building a Timestamp from a string doing Timedelta arithmetic on it capturing the current moment and comparing two Timestamps directly. Chained together they answer a real product question in four lines no loop and no manual date math anywhere in sight.

---

## 9. Recap and What Is Next

- A Timestamp is the single scalar version of a DatetimeIndex the same relationship a scalar has to a NumPy array.
- Build one from a string with pd.Timestamp() or capture the current moment with pd.Timestamp.now().
- Timestamp is a subclass of Python own datetime.datetime so it works almost everywhere a plain datetime does.
- year month day hour day_of_week and quarter all read directly off a single Timestamp no dt accessor required.
- Adding a Timedelta shifts a Timestamp forward subtracting two Timestamps gives you back a Timedelta.
- Timestamps compare directly with normal operators the standard way to check whether something is overdue.
- is_month_end and is_month_start answer common billing and reporting questions as plain booleans.
- to_pydatetime() converts back to a real standard library datetime.datetime for the rare library that insists on it.

This lesson stayed at the level of one single moment in time. The next lesson in this module Date Range builds the other direction. It generates an entire sequence of evenly spaced Timestamp objects at once with pd.date_range() which is exactly how a real DatetimeIndex gets constructed from scratch. Everything you just learned about one Timestamp still applies to every single one of the many Timestamps that sequence will contain.

