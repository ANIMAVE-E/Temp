# Duration

*Java › Date and Time API*

Source: https://algorithmxlr8.io/languages/java/module-15-date-and-time-api/duration

Period measures the gap between two dates in **date-based** terms, years, months, and days. **Duration** answers the same kind of question, how far apart are two points, but in **time-based** terms instead: hours, minutes, seconds, and nanoseconds. Where Period is built for LocalDate, Duration is built for LocalTime, LocalDateTime, and Instant, anything that carries a time component.

The two classes get confused constantly, since both represent a gap and both come from a between() factory method with an almost identical shape. This topic covers Duration on its own terms first, then draws the Period versus Duration line explicitly enough that the distinction sticks.

---

## 1. What Duration Represents

A **Duration** is a **time-based amount of time**: a length measured in hours, minutes, seconds, and nanoseconds, stored internally as a total number of seconds plus a nanosecond adjustment. Unlike Period, which deliberately keeps years, months, and days as separate unnormalized fields, Duration **does** normalize: a Duration of 90 minutes and a Duration of 1 hour 30 minutes are the exact same internal value, since seconds, unlike months, have a fixed, uniform length.  
That single difference, normalize or do not normalize, is the root of almost everything else that separates Period from Duration, and it comes directly from the underlying units: a day is always 24 hours (outside of daylight saving edge cases handled separately by ZonedDateTime), but a month is not always the same number of days.

![Duration holding hours, minutes, seconds, and nanoseconds as a single normalized time-based amount](images/duration/1784292235887-218091836.png)

*Duration is a time-based amount of time, normalized to a total length rather than kept as separate unnormalized fields.*

> **Duration Normalizes, Period Does Not**
>
> Duration.ofMinutes(90) and Duration.ofHours(1).plusMinutes(30) print identically, as PT1H30M, because Duration always normalizes to its simplest total form. Period never does this: Period.of(0, 0, 35) stays "35 days", it is never automatically folded into "1 month, 5 days", because Period has no fixed idea of how many days are in a month.

---

## 2. Creating a Duration

Duration offers factory methods matching each unit directly: **Duration.ofHours(n)**, **Duration.ofMinutes(n)**, **Duration.ofSeconds(n)**, and **Duration.ofMillis(n)**. Just like Period.between for dates, the most common path is **Duration.between(start, end)**, which calculates the elapsed time between two time-based values, LocalTime, LocalDateTime, or Instant.

```java
Duration explicit = Duration.ofHours(2);
System.out.println(explicit); // PT2H

Duration fromMinutes = Duration.ofMinutes(90);
System.out.println(fromMinutes); // PT1H30M, normalized automatically

LocalTime start = LocalTime.of(9, 15);
LocalTime end = LocalTime.of(17, 45);
Duration worked = Duration.between(start, end);
System.out.println(worked); // PT8H30M
```

![Four creation paths for Duration: ofHours, ofMinutes, ofSeconds, and between two time-based points](images/duration/1784292242334-622438559.png)

*Duration.between works the same way Period.between does, just for time-based values instead of dates.*

![Duration.between called on a start and end LocalTime, producing an eight hour thirty minute Duration](images/duration/1784292239201-133900681.png)

*Duration.between calculates the elapsed time between two clock readings.*

---

## 3. Reading a Duration Back Out

Because Duration is normalized to a single total length, it can be read out in **any** unit, not just the one it was created with. **toHours()**, **toMinutes()**, **toSeconds()**, and **getSeconds()** all convert the same underlying total into different units. There is also **toMinutesPart()**, **toSecondsPart()**, and similar "Part" methods that return just the leftover portion within the next larger unit, useful for building a readable "Xh Ym" style display.

```java
Duration d = Duration.ofMinutes(150);

System.out.println(d.toHours());   // 2, whole hours only
System.out.println(d.toMinutes()); // 150, the full total in minutes
System.out.println(d.getSeconds()); // 9000

System.out.println(d.toHours() + "h " + d.toMinutesPart() + "m"); // 2h 30m
```

![A single Duration read out in three different units, hours, minutes, and seconds, all from the same normalized total](images/duration/1784292240866-684786175.png)

*toHours, toMinutes, and getSeconds all read the same underlying total, just in different units.*

---

## 4. Period vs Duration: The Distinction That Matters

This is the point in the module where the two classes need to be pulled fully apart. **Period** is date-based: years, months, days, built for LocalDate, kept unnormalized because calendar units are not a fixed length. **Duration** is time-based: hours, minutes, seconds, nanoseconds, built for LocalTime, LocalDateTime, and Instant, always normalized because clock units are a fixed length.  
A useful rule of thumb: if the question could be answered by looking at a calendar, reach for Period. If the question could be answered by looking at a stopwatch, reach for Duration. "How many years old" is a calendar question, Period. "How many milliseconds did that method take" is a stopwatch question, Duration.

![Period as date-based years months days next to Duration as time-based hours minutes seconds nanoseconds](images/duration/1784292237671-267100774.png)

*Period measures calendar gaps; Duration measures clock and stopwatch gaps. That is the whole distinction.*

|  | Period | Duration |
|---|---|---|
| Measures | Date-based amount: years, months, days | Time-based amount: hours, minutes, seconds, nanoseconds |
| Built for | LocalDate | LocalTime, LocalDateTime, Instant |
| Normalizes fields? | No, keeps years/months/days separate | Yes, always reduces to a single total length |
| between() factory | Period.between(date1, date2) | Duration.between(time1, time2) |
| Typical use | Age, lease length, days until a deadline | Elapsed execution time, shift length, timeout duration |

> **A Common Mixup: Calling Period.between on Times**
>
> Period.between only accepts LocalDate arguments, and Duration.between only accepts time-based arguments like LocalTime, LocalDateTime, or Instant, so this particular mistake usually fails to compile rather than silently producing a wrong answer. The confusion tends to show up instead as reaching for the wrong class conceptually, like using Duration to represent someone's age in years, which technically compiles if built from LocalDateTime values but is the wrong tool for a fundamentally calendar-based question.

---

## 5. Adding a Duration to a Time-Based Value

Just like Period can be added to a LocalDate, a Duration can be added to or subtracted from LocalTime, LocalDateTime, or Instant with **plus** and **minus**. This is the natural way to express things like a timeout, a cooldown, or a countdown built purely out of hours, minutes, and seconds.

```java
LocalDateTime requestSentAt = LocalDateTime.now();
Duration timeout = Duration.ofMinutes(5);

LocalDateTime timeoutAt = requestSentAt.plus(timeout);
System.out.println(timeoutAt); // requestSentAt plus exactly 5 minutes

boolean hasTimedOut = LocalDateTime.now().isAfter(timeoutAt);
System.out.println(hasTimedOut);
```

---

## 6. Real Example: Measuring Elapsed Execution Time

A textbook use of Duration is timing how long a block of code actually takes to run, using **Instant**, the machine timestamp class covered fully in the Time Zones topic later in this module, as the two measurement points.

```java
public class ExecutionTimer {
    public static void main(String[] args) throws InterruptedException {
        Instant start = Instant.now();

        runAlgorithm(); // whatever work is being timed

        Instant end = Instant.now();
        Duration elapsed = Duration.between(start, end);

        System.out.println("Elapsed: " + elapsed.toMillis() + " ms");
    }

    static void runAlgorithm() throws InterruptedException {
        Thread.sleep(120); // stand-in for real work
    }
}
```

![Instant.now called before and after a block of work, with Duration.between measuring the elapsed execution time](images/duration/1784292243818-947126241.png)

*Instant.now before and after a block of code, fed into Duration.between, is the standard way to time execution.*

> **Duration for Timing, Not System.currentTimeMillis Subtraction**
>
> Manually subtracting two System.currentTimeMillis() long values works, but produces a raw number with no unit safety, easy to mistakenly treat as seconds instead of milliseconds. Wrapping the same measurement in Instant and Duration keeps the unit explicit throughout, and the resulting Duration comes with toMillis(), toSeconds(), and every other readable conversion built in.

---

## 7. Key Takeaways

- **Duration** is a time-based amount of time, hours, minutes, seconds, and nanoseconds, always normalized to a single total length.
- Create one with **Duration.ofHours/ofMinutes/ofSeconds(n)**, or calculate one between two time-based points with **Duration.between(start, end)**.
- The core distinction from Period: **Period is date-based and unnormalized** (calendar questions), **Duration is time-based and normalized** (stopwatch questions). Reach for the one that matches how the question would actually be asked.
- **toHours()**, **toMinutes()**, **getSeconds()**, and the "Part" methods all read the same underlying Duration back out in different units.
- Duration can be added to or subtracted from LocalTime, LocalDateTime, and Instant, useful for timeouts, cooldowns, and countdowns.
- Wrapping Instant.now() calls before and after a block of code, then feeding both into Duration.between, is the standard, type-safe way to measure elapsed execution time.
