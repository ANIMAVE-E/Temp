# Period

*Java › Date and Time API*

Source: https://algorithmxlr8.io/languages/java/module-15-date-and-time-api/period

LocalDate, LocalTime, and LocalDateTime all represent a **single point** on a calendar or clock. None of them, on their own, answer a different kind of question: how far apart are two of these points? **Period** is the first of two classes built to answer exactly that, and it answers it in **date-based** terms, years, months, and days.

Period is the natural tool for anything measured the way people actually talk about date gaps: someone's age in years, how many months are left on a lease, how many years of experience a candidate has. It deliberately does not deal in hours, minutes, or seconds at all, that side of the gap belongs to Duration, covered in the next topic.

---

## 1. What Period Represents

A **Period** is a **date-based amount of time**: some number of years, some number of months, and some number of days, kept as three separate fields rather than collapsed into a single total. A Period of "1 year, 2 months, 10 days" stays exactly that, it is never silently normalized into "434 days" or any other flattened form, because calendar months and years do not have a fixed, uniform length in days.  
This distinction matters more than it looks. February has 28 or 29 days, April has 30, and Period respects that irregularity by keeping its year/month/day breakdown intact rather than trying to force it into a single number.

![Period holding three separate fields, years, months, and days, as a date-based amount of time](images/period/1784292153968-61999339.png)

*Period keeps years, months, and days as three distinct fields, not one flattened total.*

> **Period Is Not a Point in Time**
>
> Where LocalDate represents a specific date, a Period represents a length, a gap, an amount, entirely independent of which actual dates it was measured between. A Period of 6 months means the same thing whether it came from January to July or from March to September; only the field values matter, not the original endpoints.

---

## 2. Creating a Period

A Period can be built directly with **Period.of(years, months, days)**, or one of the narrower factory methods **Period.ofYears(n)**, **Period.ofMonths(n)**, or **Period.ofDays(n)** when only one field is needed. Far more commonly, a Period is produced by **Period.between(startDate, endDate)**, which calculates the calendar-based gap between two LocalDate values automatically.

```java
Period explicit = Period.of(1, 2, 10); // 1 year, 2 months, 10 days
System.out.println(explicit); // P1Y2M10D

Period sixMonths = Period.ofMonths(6);
System.out.println(sixMonths); // P6M

LocalDate start = LocalDate.of(2024, 1, 15);
LocalDate end = LocalDate.of(2024, 7, 20);
Period gap = Period.between(start, end);
System.out.println(gap); // P6M5D, 6 months and 5 days
```

![Period.between called on a start and end LocalDate, producing a Period broken into years, months, and days](images/period/1784292155752-193652110.png)

*Period.between calculates the calendar gap between two dates as years, months, and days.*

> **Reading Period's Compact ISO Form**
>
> A printed Period like P1Y2M10D follows ISO-8601: P marks the start, then a number followed by Y for years, M for months, and D for days, only the fields that are non-zero appear. P6M5D means 6 months and 5 days; a Period of only days, like P10D, simply omits the Y and M sections entirely.

---

## 3. Reading a Period's Fields

Once a Period exists, **getYears()**, **getMonths()**, and **getDays()** read its three components back out individually. There is deliberately no getTotalDays() style method, because converting a mixed years/months/days Period into a single day count would require knowing exactly which calendar dates it applies to, months and years are not a fixed number of days.

```java
Period p = Period.of(2, 3, 10);

System.out.println(p.getYears());  // 2
System.out.println(p.getMonths()); // 3
System.out.println(p.getDays());   // 10

System.out.println("Total: " + p.getYears() + " years, "
    + p.getMonths() + " months, " + p.getDays() + " days");
```

![A Period exposing its years, months, and days fields individually through getYears, getMonths, and getDays](images/period/1784292158851-628897890.png)

*getYears, getMonths, and getDays read a Period back apart into its three separate components.*

---

## 4. Adding a Period to a LocalDate

A Period is not only for measuring gaps, it can also be added to or subtracted from a LocalDate to shift it. **date.plus(period)** and **date.minus(period)** apply every field of the Period at once, correctly handling month-length differences along the way.

```java
LocalDate leaseStart = LocalDate.of(2026, 1, 15);
Period leaseLength = Period.ofMonths(6);

LocalDate leaseEnd = leaseStart.plus(leaseLength);
System.out.println(leaseEnd); // 2026-07-15

LocalDate renewalReminder = leaseEnd.minus(Period.ofDays(30));
System.out.println(renewalReminder); // 2026-06-15
```

![A LocalDate shifted forward by adding a six month Period, landing on the correctly calculated new date](images/period/1784292161082-529658724.png)

*plus(Period) shifts a date forward while correctly handling differing month lengths.*

---

## 5. Real Example: Calculating Someone's Age

Calculating an age is the textbook use case for Period: it needs a whole number of years, and getting it right means correctly accounting for whether this year's birthday has actually happened yet, exactly the kind of calendar-aware arithmetic Period was built to handle.

```java
public class AgeCalculator {
    public static void main(String[] args) {
        LocalDate birthDate = LocalDate.of(1998, 3, 20);
        LocalDate today = LocalDate.now();

        Period age = Period.between(birthDate, today);

        System.out.println("Age: " + age.getYears() + " years, "
            + age.getMonths() + " months, " + age.getDays() + " days");
        System.out.println("Just the year count: " + age.getYears());
    }
}
```

![Period.between calculating the gap from a birth date to today, then getYears extracting the age in years](images/period/1784292157322-312233024.png)

*Period.between plus getYears is the direct, correct way to compute an age from a birth date.*

> **Period.between Handles the Birthday-Not-Yet-Reached Case Correctly**
>
> Given a birth date of March 20th, 1998 and a today of February 1st, 2026, Period.between correctly reports 27 years, not 28, since this year's birthday has not happened yet. Manually subtracting year numbers, today.getYear() minus birthDate.getYear(), gets this wrong whenever today falls before the birthday's month and day, which is exactly the kind of off-by-one bug Period exists to avoid.

---

## 6. Period Can Be Negative

If Period.between is called with the earlier date second, the result is a **negative Period**, with negative field values, rather than throwing an exception. This is worth checking for explicitly whenever the two dates passed in are not guaranteed to already be in the right order.

![Period.between producing a negative result when the earlier date is passed second, versus a positive result when the order is correct](images/period/1784292162838-541043243.png)

*Passing dates in the wrong order to Period.between produces a negative Period rather than an error.*

> **Checking for a Negative Period**
>
> Period has an isNegative() method that checks whether any of its fields are negative. Code that calls Period.between with two dates whose order is not already guaranteed should check isNegative() and handle it deliberately, rather than assuming the result is always a forward-looking gap.

| Method | Purpose | Example |
|---|---|---|
| Period.of(y, m, d) | Builds a Period from explicit fields | Period.of(1, 2, 10) |
| Period.between(start, end) | Calculates the calendar gap between two dates | Period.between(birthDate, today) |
| getYears / getMonths / getDays | Reads a field back out individually | age.getYears() |
| date.plus(period) | Shifts a LocalDate forward by a Period | leaseStart.plus(sixMonths) |
| isNegative() | Checks whether any field is negative | gap.isNegative() |

---

## 7. Key Takeaways

- **Period** is a date-based amount of time, years, months, and days, kept as three separate fields rather than one flattened total.
- Build one directly with **Period.of(years, months, days)**, or calculate one between two dates with **Period.between(start, end)**.
- **getYears()**, **getMonths()**, and **getDays()** read the fields back individually; there is no total-days method, since months and years do not have a fixed length in days.
- A Period can be added to or subtracted from a LocalDate with **plus** and **minus**, correctly handling differing month lengths along the way.
- Period.between correctly handles age-style calculations, including the case where this year's birthday has not happened yet, and can produce a **negative Period** if the two dates are passed in the wrong order.
- The next topic, Duration, is Period's direct counterpart for the other kind of gap, a time-based amount measured in hours, minutes, seconds, and nanoseconds instead of years, months, and days.
