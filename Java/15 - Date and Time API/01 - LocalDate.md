# LocalDate

*Java › Date and Time API*

Source: https://algorithmxlr8.io/languages/java/module-15-date-and-time-api/localdate

Module 14 closed out Java 8's functional style. Module 15 turns to a different Java 8 addition that gets used just as often: the **java.time** package, commonly called the Date and Time API. It replaced the old **java.util.Date** and **java.util.Calendar** classes, which had earned a reputation as two of the most poorly designed parts of the original Java API.

This topic starts with **LocalDate**, the simplest and most commonly used class in java.time. A LocalDate represents a date, a year, a month, and a day, with no time of day and no timezone attached at all. Understanding LocalDate well sets up every other class in this module, since LocalTime, LocalDateTime, Period, and Duration all build on the same design ideas it introduces first.

---

## 1. What LocalDate Represents

A **LocalDate** is a date-only value: a year, a month, and a day of month, following the ISO-8601 calendar system. It deliberately carries **no time-of-day component** and **no timezone**. A LocalDate representing March 15th, 2024 is the same object regardless of what time it is or which part of the world is asking.  
That narrow scope is the whole point. A birthday, an invoice date, a project deadline, a holiday, all of these are naturally date-only concepts. Forcing them into a class that also carries a time and a timezone, the way the old java.util.Date effectively did, added complexity that was never needed for the problem being solved.

![LocalDate holding only year, month, and day, with no time of day and no timezone attached](images/localdate/1784291865501-128084532.png)

*LocalDate is deliberately narrow: a date, and nothing else.*

> **The Old java.util.Date Was Not Really a Date**
>
> Despite its name, java.util.Date actually stored a timestamp, milliseconds since 1970, and had no real concept of a calendar date at all. Printing it always applied the JVM's default timezone, so the same Date object could display a different day depending on where the code ran. LocalDate fixes this by not touching timezones at all.

---

## 2. Creating a LocalDate: now, of, and parse

There are three common ways to obtain a LocalDate. **LocalDate.now()** reads the current date from the system clock. **LocalDate.of(year, month, day)** builds a specific date directly, where month runs from **1 to 12**, January is 1, not 0. **LocalDate.parse(text)** reads a date out of a String formatted as ISO-8601, "yyyy-MM-dd", such as "2024-03-15".

```java
LocalDate today = LocalDate.now();
System.out.println(today); // e.g. 2026-07-17, whatever the system clock says

LocalDate meetingDay = LocalDate.of(2026, 8, 1); // year, month (1-12), day
System.out.println(meetingDay); // 2026-08-01

LocalDate parsedDay = LocalDate.parse("2026-12-25");
System.out.println(parsedDay); // 2026-12-25
```

![Three creation paths, now, of, and parse, all producing a LocalDate instance](images/localdate/1784291867304-542763317.png)

*now(), of(), and parse() are the three everyday ways to get a LocalDate.*

> **Months Are 1-Indexed, Unlike the Old Calendar Class**
>
> The old java.util.Calendar infamously numbered months 0 through 11, so Calendar.JANUARY was 0, a constant source of off-by-one bugs. LocalDate.of() fixes this: January is 1 and December is 12, matching how humans actually count months. There is also an overload, LocalDate.of(year, Month.JANUARY, day), that takes the Month enum directly and sidesteps the numbering question entirely.

---

## 3. Immutability: Why It Matters

Every LocalDate is **immutable**. Once created, its year, month, and day never change. Methods like plusDays or minusMonths do not modify the object they are called on, they return a **brand new LocalDate** with the result, leaving the original untouched.  
This single design decision fixes a whole category of bugs that plagued java.util.Date. Date was mutable, so passing a Date into another method and having that method quietly call setTime() on it would corrupt the original object for every other piece of code still holding a reference to it. That kind of silent, action-at-a-distance bug simply cannot happen with LocalDate.

```java
LocalDate date = LocalDate.of(2024, 3, 15);
LocalDate later = date.plusDays(10);

System.out.println(date);  // 2024-03-15, unchanged
System.out.println(later); // 2024-03-25, a new object

// A common mistake: calling plusDays without capturing the result
date.plusDays(5); // does nothing useful, the return value is discarded
System.out.println(date); // still 2024-03-15
```

![plusDays called on a LocalDate returning a new LocalDate while the original stays 2024-03-15](images/localdate/1784291868758-392067886.png)

*Every date-changing method on LocalDate returns a new object; the original never mutates.*

> **Immutability Means Thread Safety for Free**
>
> Because a LocalDate can never change after construction, it can be freely shared across multiple threads without any synchronization, locking, or defensive copying. The old Calendar class, being mutable, was not thread-safe, and sharing a single Calendar instance across threads was a well-known way to introduce subtle, hard-to-reproduce bugs.

> **Forgetting to Capture the Return Value**
>
> date.plusDays(5) on its own line does nothing useful, since LocalDate never mutates itself. The result has to be captured: date = date.plusDays(5). This is the single most common mistake developers coming from the old, mutable Date API make when they first switch to java.time.

---

## 4. Common Methods: Adding, Subtracting, and Querying

LocalDate ships a rich set of methods for shifting a date and asking questions about it. **plusDays**, **plusWeeks**, **plusMonths**, and **plusYears** move a date forward; **minusDays**, **minusWeeks**, **minusMonths**, and **minusYears** move it backward. **isAfter**, **isBefore**, and **isEqual** compare two dates. **getDayOfWeek()** returns a DayOfWeek enum value, MONDAY through SUNDAY, rather than a raw integer.

```java
LocalDate date = LocalDate.of(2026, 7, 17);

LocalDate nextWeek = date.plusWeeks(1);      // 2026-07-24
LocalDate lastMonth = date.minusMonths(1);   // 2026-06-17

System.out.println(date.getDayOfWeek());     // FRIDAY
System.out.println(date.getMonth());         // JULY
System.out.println(date.getDayOfMonth());    // 17
System.out.println(date.getYear());          // 2026
System.out.println(date.isLeapYear());       // false

LocalDate other = LocalDate.of(2026, 8, 1);
System.out.println(date.isBefore(other));    // true
System.out.println(date.isAfter(other));     // false
```

| Method | Purpose | Example |
|---|---|---|
| plusDays(long) | Returns a new date shifted forward by days | date.plusDays(10) |
| minusMonths(long) | Returns a new date shifted back by months | date.minusMonths(3) |
| isBefore(LocalDate) | Compares two dates chronologically | date.isBefore(other) |
| isAfter(LocalDate) | Compares two dates chronologically | date.isAfter(other) |
| getDayOfWeek() | Returns a DayOfWeek enum value | date.getDayOfWeek() |
| isLeapYear() | Checks whether the date falls in a leap year | date.isLeapYear() |

![getDayOfWeek called on a LocalDate, returning the DayOfWeek enum value FRIDAY](images/localdate/1784291872955-267875369.png)

*getDayOfWeek returns a type-safe enum, not a raw, easy-to-misread integer.*

---

## 5. Comparing Dates

Because LocalDate implements **Comparable<LocalDate>**, dates can be compared directly with isBefore, isAfter, isEqual, or compareTo, without any of the manual millisecond arithmetic the old Date API required. These reads naturally, close to how the comparison would be described in plain language.

![today compared against a deadline using isBefore and isAfter, producing true or false](images/localdate/1784291870308-335951891.png)

*isBefore and isAfter turn date comparisons into simple, readable boolean checks.*

> **equals() vs isEqual()**
>
> LocalDate overrides equals() to compare year, month, and day, so it behaves as expected for a date-only type. isEqual() exists separately for comparing across different chronology implementations and is rarely needed for everyday ISO-calendar code; equals() and isEqual() give the same result for two plain LocalDate values.

---

## 6. Real Example: A Deadline Tracker

A common, concrete use of LocalDate is checking whether something is overdue. Given a project deadline and today's date, a single isAfter comparison answers the question directly, with no manual date math involved.

```java
public class DeadlineTracker {
    public static void main(String[] args) {
        LocalDate deadline = LocalDate.of(2026, 8, 1);
        LocalDate today = LocalDate.now();

        if (today.isAfter(deadline)) {
            System.out.println("Overdue by " + deadline.until(today).getDays() + " days");
        } else if (today.isEqual(deadline)) {
            System.out.println("Due today");
        } else {
            System.out.println("On track, due " + deadline);
        }
    }
}
```

![A deadline tracker checking today against a project deadline and branching into overdue or on track](images/localdate/1784291874475-633064352.png)

*A single isAfter check is all it takes to decide whether a deadline has passed.*

---

## 7. Key Takeaways

- **LocalDate** represents a date only, a year, a month, and a day, with no time of day and no timezone at all.
- Create one with **LocalDate.now()** for today, **LocalDate.of(year, month, day)** for a specific date (months are 1 to 12), or **LocalDate.parse(text)** from an ISO-8601 String.
- LocalDate is **immutable**: every plus or minus method returns a new instance instead of modifying the original, which is what makes LocalDate safe to share freely across threads.
- **isBefore**, **isAfter**, and **isEqual** give readable comparisons between two dates, and **getDayOfWeek()** returns a type-safe DayOfWeek enum rather than a raw integer.
- LocalDate fixes the biggest complaints about the old java.util.Date and Calendar classes: mutability, 0-indexed months, and timezone confusion baked into a class that should not have cared about timezones at all.
- The next topic, LocalTime, applies this same immutable, single-purpose design to the other half of a timestamp, time of day without a date attached.
