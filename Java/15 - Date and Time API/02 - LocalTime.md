# LocalTime

*Java › Date and Time API*

Source: https://algorithmxlr8.io/languages/java/module-15-date-and-time-api/localtime

LocalDate covered the date half of a timestamp: year, month, day, with no time of day attached at all. **LocalTime** is its mirror image, a time of day, hour, minute, second, and nanosecond, with **no date and no timezone** attached. The two classes share the same core design: both are immutable, both use a fluent set of plus and minus methods, and both deliberately leave out whatever concept they were not built to represent.

LocalTime is the right tool whenever a concept is naturally a clock reading rather than a specific calendar moment: store opening hours, a daily alarm, the time a train departs every day, a recurring meeting slot. None of these care what date it is, only what time.

---

## 1. What LocalTime Represents

A **LocalTime** holds an hour (0-23), a minute (0-59), a second (0-59), and a nanosecond (0-999,999,999), and nothing else. It has no year, no month, no day, and no timezone. Printing a LocalTime shows just the clock reading, such as "14:30" or "09:15:30".  
This is the same narrowing LocalDate applied to dates, now applied to the other half of a timestamp. A LocalTime answering "what time is it" never has to also answer "what day" or "in which timezone", because those questions were never part of what it represents.

![LocalTime holding only hour, minute, second, and nanosecond, with no date and no timezone attached](images/localtime/1784291954135-990524457.png)

*LocalTime is a pure clock reading: no date, no timezone.*

> **LocalTime Is Not a Duration**
>
> LocalTime represents a point on a 24-hour clock, like 09:15, not a length of time. Two LocalTime values can be compared or subtracted to find a length of time between them, using Duration, covered later in this module, but a single LocalTime by itself is always a specific clock reading.

---

## 2. Creating a LocalTime: now, of, and parse

Just like LocalDate, LocalTime offers three familiar creation paths. **LocalTime.now()** reads the current time of day from the system clock. **LocalTime.of(hour, minute)** or the longer overload **LocalTime.of(hour, minute, second)** builds a specific time directly. **LocalTime.parse(text)** reads a time out of a String formatted as "HH:mm:ss" or "HH:mm".

```java
LocalTime now = LocalTime.now();
System.out.println(now); // e.g. 14:07:52.113045

LocalTime openingTime = LocalTime.of(9, 0); // 9:00 AM, hour 0-23, minute 0-59
System.out.println(openingTime); // 09:00

LocalTime closingTime = LocalTime.of(17, 30, 0);
System.out.println(closingTime); // 17:30

LocalTime parsedTime = LocalTime.parse("09:15:30");
System.out.println(parsedTime); // 09:15:30
```

![Three creation paths, now, of, and parse, all producing a LocalTime instance](images/localtime/1784291956041-103357675.png)

*now(), of(), and parse() build a LocalTime the same way their LocalDate equivalents do.*

> **LocalTime Uses 24-Hour, Not 12-Hour, Clock Values**
>
> LocalTime.of takes an hour from 0 to 23, so 5:00 PM is LocalTime.of(17, 0), not LocalTime.of(5, 0). There is no built-in AM/PM concept on LocalTime itself; formatting a time as 12-hour with AM/PM is handled separately by DateTimeFormatter, covered in the Date Formatting topic later in this module.

---

## 3. Useful Constants: MIDNIGHT, NOON, MIN, MAX

LocalTime ships a handful of predefined constants for common clock readings. **LocalTime.MIDNIGHT** and **LocalTime.MIN** both represent 00:00, the very start of a day. **LocalTime.NOON** represents 12:00. **LocalTime.MAX** represents the last representable instant before midnight, 23:59:59.999999999, which is genuinely useful for building an inclusive end-of-day boundary in range checks.

```java
System.out.println(LocalTime.MIDNIGHT); // 00:00
System.out.println(LocalTime.NOON);     // 12:00
System.out.println(LocalTime.MIN);      // 00:00
System.out.println(LocalTime.MAX);      // 23:59:59.999999999

LocalTime someTime = LocalTime.of(23, 59, 59);
boolean withinToday = someTime.isBefore(LocalTime.MAX) || someTime.equals(LocalTime.MAX);
System.out.println(withinToday); // true
```

![The four LocalTime constants, MIDNIGHT, NOON, MIN, and MAX, mapped to their clock values](images/localtime/1784291957630-338465177.png)

*These constants give readable names to the clock readings that come up most often.*

---

## 4. Common Methods: Adding, Subtracting, and Comparing

LocalTime carries the same shape of API as LocalDate: **plusHours**, **plusMinutes**, **plusSeconds** move a time forward, **minusHours**, **minusMinutes**, **minusSeconds** move it back, and **isBefore**, **isAfter** compare two LocalTime values. One quirk unique to LocalTime is worth knowing: adding hours **wraps around midnight** instead of overflowing, since a clock only has 24 distinct hours to cycle through.

```java
LocalTime start = LocalTime.of(9, 30);

LocalTime later = start.plusHours(2);       // 11:30
LocalTime wrapped = start.plusHours(20);    // 05:30, wraps past midnight

System.out.println(start.isBefore(later));  // true
System.out.println(start.getHour());        // 9
System.out.println(start.getMinute());      // 30

LocalTime deadline = LocalTime.of(17, 0);
System.out.println(later.isAfter(deadline)); // false, 11:30 is before 17:00
```

![plusHours applied to a LocalTime returning a new value, alongside isBefore and isAfter comparisons](images/localtime/1784291959141-921562988.png)

*The same immutable plus, minus, and comparison pattern from LocalDate carries over to LocalTime.*

> **Adding Hours Wraps Around Midnight**
>
> LocalTime.of(22, 0).plusHours(4) does not produce "26:00", it wraps around to 02:00 the next clock cycle, since LocalTime has no concept of which day it is on. If code needs to track that a wrap actually crossed into a new day, LocalDateTime, covered next, is the right class instead.

---

## 5. Measuring the Gap Between Two Times

A single LocalTime is a point on the clock, but comparing two of them naturally raises a follow-up question: how much time separates them? That is answered with **Duration.between(start, end)**, which produces a Duration object representing the elapsed time-based amount between two LocalTime values. Duration gets its own full topic later in this module; the short version here is enough to make LocalTime immediately useful.

```java
LocalTime start = LocalTime.of(9, 15);
LocalTime end = LocalTime.of(17, 45);

Duration worked = Duration.between(start, end);
System.out.println(worked);              // PT8H30M
System.out.println(worked.toHours());    // 8
System.out.println(worked.toMinutes());  // 510
```

![Duration.between called on a start and end LocalTime, producing an eight hour thirty minute gap](images/localtime/1784291960607-91086586.png)

*Duration.between turns two LocalTime readings into the elapsed time-based amount separating them.*

---

## 6. Real Example: Hours Worked So Far Today

A practical use of LocalTime is a simple shift tracker: given a fixed shift start time and the current time of day, compute how long someone has been on shift, entirely without caring what today's date is.

```java
public class ShiftTracker {
    public static void main(String[] args) {
        LocalTime shiftStart = LocalTime.of(9, 0);
        LocalTime now = LocalTime.now();

        if (now.isBefore(shiftStart)) {
            System.out.println("Shift has not started yet");
            return;
        }

        Duration workedSoFar = Duration.between(shiftStart, now);
        System.out.println("Worked " + workedSoFar.toHours() + " hours and "
            + (workedSoFar.toMinutes() % 60) + " minutes so far");
    }
}
```

![shiftStart compared against now with Duration.between producing hours and minutes worked so far](images/localtime/1784291962084-422593303.png)

*A fixed start time and the current clock reading are enough to compute elapsed shift time.*

| Method | Purpose | Example |
|---|---|---|
| LocalTime.now() | Current time of day from the system clock | LocalTime.now() |
| LocalTime.of(h, m, s) | Builds a specific clock reading, 24-hour hour | LocalTime.of(17, 30, 0) |
| plusHours / minusHours | Shifts a time, wraps around midnight | start.plusHours(2) |
| isBefore / isAfter | Compares two clock readings | start.isBefore(end) |
| Duration.between(a, b) | Elapsed time-based amount between two times | Duration.between(start, end) |

---

## 7. Key Takeaways

- **LocalTime** represents a time of day only, hour, minute, second, and nanosecond, with no date and no timezone attached.
- Create one with **LocalTime.now()**, **LocalTime.of(hour, minute, second)** using 24-hour hours, or **LocalTime.parse(text)** from an "HH:mm:ss" String.
- Constants like **LocalTime.MIDNIGHT**, **LocalTime.NOON**, and **LocalTime.MAX** give readable names to common clock readings, and MAX is especially useful for inclusive end-of-day range checks.
- LocalTime is **immutable** just like LocalDate, and adding hours past 23 wraps around midnight instead of overflowing, since a clock has no concept of which day it is on.
- **Duration.between(start, end)** measures the elapsed time-based amount between two LocalTime values, useful for anything shaped like a shift length or a gap between two clock readings.
- The next topic, LocalDateTime, combines LocalDate and LocalTime into one class for whenever both a date and a time of day are genuinely needed together, still with no timezone involved.
