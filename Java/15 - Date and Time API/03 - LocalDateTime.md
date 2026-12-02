# LocalDateTime

*Java › Date and Time API*

Source: https://algorithmxlr8.io/languages/java/module-15-date-and-time-api/localdatetime

LocalDate covers a date with no time, LocalTime covers a time with no date. Plenty of real values need **both at once**: an appointment scheduled for a specific day at a specific hour, a log entry, a reminder. **LocalDateTime** is exactly that combination, a date and a time fused into one immutable object, still with **no timezone** attached.

Everything LocalDate and LocalTime already established carries straight over: immutability, the same plus and minus method shapes, the same now/of/parse creation pattern. LocalDateTime does not introduce new ideas so much as it combines two familiar ones into a single type.

---

## 1. LocalDateTime Is LocalDate Plus LocalTime

A **LocalDateTime** holds every field LocalDate holds, year, month, day, together with every field LocalTime holds, hour, minute, second, nanosecond, in one object. Printing one shows both halves joined by a "T" separator, following the ISO-8601 convention: "2026-08-01T14:30".  
What LocalDateTime still does not hold is a timezone. "2026-08-01T14:30" by itself does not say whether that is 2:30 PM in Mumbai, New York, or London, it is simply a date and a time as read off a wall clock, with no location context at all. That gap is exactly what ZonedDateTime, covered in the last topic of this module, exists to close.

![LocalDate and LocalTime combining into a single LocalDateTime value](images/localdatetime/1784292032242-780943675.png)

*LocalDateTime fuses a LocalDate and a LocalTime into one object, nothing more.*

> **The T Separator Is Not a Typo**
>
> LocalDateTime's default String form, such as 2026-08-01T14:30, follows ISO-8601, which uses a literal capital T to separate the date part from the time part in a single unambiguous String. It is not meant to be shown to end users as-is; the Date Formatting topic later in this module covers producing a friendlier display format.

---

## 2. Creating a LocalDateTime

LocalDateTime supports the same now/of/parse pattern as its two component classes, plus a convenient overload that builds one directly out of an existing LocalDate and LocalTime. **LocalDateTime.now()** reads the current date and time from the system clock. **LocalDateTime.of(date, time)** combines two already-built values. **LocalDateTime.of(year, month, day, hour, minute)** builds one directly from raw numbers. **LocalDateTime.parse(text)** reads one from an ISO-8601 String.

```java
LocalDateTime now = LocalDateTime.now();
System.out.println(now); // e.g. 2026-07-17T14:07:52.113

LocalDate date = LocalDate.of(2026, 8, 1);
LocalTime time = LocalTime.of(14, 30);
LocalDateTime combined = LocalDateTime.of(date, time);
System.out.println(combined); // 2026-08-01T14:30

LocalDateTime direct = LocalDateTime.of(2026, 8, 1, 14, 30);
System.out.println(direct); // 2026-08-01T14:30

LocalDateTime parsed = LocalDateTime.parse("2026-08-01T14:30:00");
System.out.println(parsed); // 2026-08-01T14:30
```

![Four creation paths for LocalDateTime: now, of with a date and time, of with raw numbers, and parse](images/localdatetime/1784292034157-83475456.png)

*LocalDateTime adds a fourth creation path on top of the familiar now, of, and parse pattern: combining an existing LocalDate and LocalTime directly.*

---

## 3. Pulling the Date and Time Parts Back Apart

Since a LocalDateTime is built from a LocalDate and a LocalTime, it can hand either half back out on demand. **toLocalDate()** returns just the date part as a LocalDate, and **toLocalTime()** returns just the time part as a LocalTime. This is useful whenever only one half of a combined value is actually needed downstream.

```java
LocalDateTime appointment = LocalDateTime.of(2026, 8, 1, 14, 30);

LocalDate appointmentDate = appointment.toLocalDate();
LocalTime appointmentTime = appointment.toLocalTime();

System.out.println(appointmentDate); // 2026-08-01
System.out.println(appointmentTime); // 14:30
```

![toLocalDate and toLocalTime extracting the date and time halves back out of a LocalDateTime](images/localdatetime/1784292035784-336333217.png)

*toLocalDate() and toLocalTime() split a combined value back into its two familiar halves.*

---

## 4. When to Use LocalDateTime vs the Two Separate Classes

The choice comes down to what the value genuinely represents. If only a date matters and time of day is irrelevant, a birthday, a due date, an invoice date, **LocalDate** alone is the right, narrower type. If only a time of day matters and the date is irrelevant, a daily alarm, opening hours, **LocalTime** alone is right. When a value is genuinely a single point that needs both, an appointment, a log entry timestamp, a reminder, **LocalDateTime** is the correct fit.  
Reaching for LocalDateTime when only a date is actually needed is a common, avoidable mistake: it drags along an hour, minute, second, and nanosecond that the problem never asked for, and invites bugs like accidentally comparing two "same day, different time" values as unequal when only the date should have mattered.

![Three branches choosing LocalDate for date only, LocalTime for time only, and LocalDateTime for both together](images/localdatetime/1784292037251-255747915.png)

*Pick the narrowest class that actually matches what the value represents.*

> **Comparing LocalDateTime Values on the Same Day**
>
> Two LocalDateTime values from the same calendar day but different times of day are not equal, since equals() compares every field including hour, minute, and second. Code that only cares about "same day" should compare toLocalDate() results instead of comparing the full LocalDateTime values directly.

---

## 5. Common Methods: Shifting Both Date and Time Fields

LocalDateTime carries the full combined set of plus and minus methods: **plusYears**, **plusMonths**, **plusDays** from the date side, and **plusHours**, **plusMinutes**, **plusSeconds** from the time side, all on the same object. Adding enough hours to cross past midnight correctly rolls the date field forward too, unlike plain LocalTime, which just wraps back to 00:00 with no memory of the day changing.

```java
LocalDateTime start = LocalDateTime.of(2026, 8, 1, 9, 0);

LocalDateTime laterSameDay = start.plusHours(3);
System.out.println(laterSameDay); // 2026-08-01T12:00

LocalDateTime crossesMidnight = start.plusHours(20);
System.out.println(crossesMidnight); // 2026-08-02T05:00, the date rolled forward

LocalDateTime nextDay = start.plusDays(1);
System.out.println(nextDay); // 2026-08-02T09:00
```

![plusHours and plusDays shifting a LocalDateTime, with the date field correctly rolling forward when hours cross midnight](images/localdatetime/1784292038738-939399588.png)

*Because both fields live on one object, adding enough hours correctly rolls the date forward too.*

---

## 6. Real Example: Checking an Upcoming Appointment

A scheduling feature is a natural fit for LocalDateTime: an appointment is a single, specific point on the calendar, a date and a time together, with no timezone concerns for a purely local booking system.

```java
public class AppointmentChecker {
    public static void main(String[] args) {
        LocalDateTime appointment = LocalDateTime.of(2026, 7, 20, 10, 30);
        LocalDateTime now = LocalDateTime.now();

        if (now.isBefore(appointment)) {
            System.out.println("Appointment is upcoming: " + appointment);
        } else if (now.isAfter(appointment)) {
            System.out.println("Appointment has already passed");
        } else {
            System.out.println("Appointment is happening right now");
        }
    }
}
```

![now compared against an appointment LocalDateTime to decide whether it is upcoming or already passed](images/localdatetime/1784292040270-349864472.png)

*isBefore and isAfter on LocalDateTime answer scheduling questions in a single readable comparison.*

| Class | Holds | Use When |
|---|---|---|
| LocalDate | Year, month, day | Only the date matters: a birthday, a due date |
| LocalTime | Hour, minute, second, nanosecond | Only the time matters: opening hours, an alarm |
| LocalDateTime | Both, no timezone | A single point needs date and time together, and timezone is irrelevant |

---

## 7. Key Takeaways

- **LocalDateTime** combines a LocalDate and a LocalTime into one immutable object, formatted as date and time joined by a "T", such as 2026-08-01T14:30.
- It still carries **no timezone**, the same as LocalDate and LocalTime; ZonedDateTime, covered at the end of this module, is what adds that.
- Create one with **LocalDateTime.now()**, **LocalDateTime.of(date, time)**, **LocalDateTime.of(year, month, day, hour, minute)**, or **LocalDateTime.parse(text)**, and pull the halves back apart with **toLocalDate()** and **toLocalTime()**.
- Choose the narrowest class that matches what a value actually represents: LocalDate for date-only, LocalTime for time-only, LocalDateTime only when both genuinely belong together.
- Adding enough hours to a LocalDateTime correctly rolls the date field forward, unlike a plain LocalTime, which just wraps back to midnight with no memory of the day changing.
- The next two topics, Period and Duration, cover measuring the gap between two of these date and time values, a date-based gap and a time-based gap respectively.
