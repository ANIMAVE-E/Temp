# Date Formatting

*Java › Date and Time API*

Source: https://algorithmxlr8.io/languages/java/module-15-date-and-time-api/date-formatting

Every class so far in this module, LocalDate, LocalTime, LocalDateTime, Period, Duration, prints in a compact, machine-friendly ISO-8601 form by default: "2026-07-17", "PT8H30M". That form is exactly right for logs and APIs, and exactly wrong for a user interface. **DateTimeFormatter** is the class that bridges the two: turning a date or time object into a human-friendly display String, and turning user-typed text back into a real date or time object.

Formatting and parsing are two directions of the same operation, and DateTimeFormatter handles both. This topic covers the predefined constant formatters java.time ships out of the box, then custom pattern-based formatters for anything those do not already cover, then both directions, display and parsing.

---

## 1. The Role of DateTimeFormatter

A **DateTimeFormatter** sits between a date/time object and a String, in both directions. **Formatting** converts a LocalDate, LocalTime, or LocalDateTime into a display String, "17 Jul 2026" instead of "2026-07-17". **Parsing** does the reverse, reading a String, typically from user input, and converting it into a real date or time object.  
Every LocalDate, LocalTime, and LocalDateTime object has a **format(DateTimeFormatter)** method, and each of those classes also has a static **parse(text, formatter)** overload that accepts a custom formatter alongside the default ISO one already covered in earlier topics.

![A date time object formatted into a display String, and a user typed String parsed back into a date time object, both through a DateTimeFormatter](images/date-formatting/1784304175781-787821133.png)

*DateTimeFormatter works in both directions: object to String for display, String to object for parsing.*

---

## 2. Predefined Formatters

DateTimeFormatter ships a set of ready-made constants for the most common standard formats. **ISO_LOCAL_DATE** matches LocalDate's own default toString output, "2026-07-17". **ISO_LOCAL_TIME** matches LocalTime's default, "14:30:00". **ISO_LOCAL_DATE_TIME** matches LocalDateTime's default, "2026-07-17T14:30". These exist mainly for explicitness and for interoperating with other ISO-8601-based systems, since calling format() with no formatter at all already produces the same ISO output by default.

```java
LocalDate date = LocalDate.of(2026, 7, 17);

String isoForm = date.format(DateTimeFormatter.ISO_LOCAL_DATE);
System.out.println(isoForm); // 2026-07-17

LocalDateTime dateTime = LocalDateTime.of(2026, 7, 17, 14, 30);
String isoDateTime = dateTime.format(DateTimeFormatter.ISO_LOCAL_DATE_TIME);
System.out.println(isoDateTime); // 2026-07-17T14:30
```

![ISO_LOCAL_DATE and ISO_LOCAL_DATE_TIME predefined formatters producing their standard ISO output strings](images/date-formatting/1784304177713-782718690.png)

*Predefined formatters like ISO_LOCAL_DATE reproduce the same ISO-8601 form these classes already use by default.*

---

## 3. Custom Pattern Formatters with ofPattern

For anything beyond the default ISO shape, a display format matching a specific country's convention, a friendlier "17 Jul 2026" style, **DateTimeFormatter.ofPattern(pattern)** builds a formatter from a pattern String made of specific letters. **yyyy** is a 4-digit year, **MM** a 2-digit month, **dd** a 2-digit day, **HH** a 2-digit 24-hour hour, **mm** a 2-digit minute, and **MMM** a short month name like "Jul".

```java
DateTimeFormatter slashFormat = DateTimeFormatter.ofPattern("dd/MM/yyyy");
DateTimeFormatter friendlyFormat = DateTimeFormatter.ofPattern("d MMM yyyy");
DateTimeFormatter fullFormat = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

LocalDate date = LocalDate.of(2026, 7, 17);
System.out.println(date.format(slashFormat));    // 17/07/2026
System.out.println(date.format(friendlyFormat)); // 17 Jul 2026

LocalDateTime dateTime = LocalDateTime.of(2026, 7, 17, 14, 30);
System.out.println(dateTime.format(fullFormat));  // 2026-07-17 14:30
```

![Pattern letters yyyy, MM, dd, and HH colon mm mapped to a 4-digit year, 2-digit month, 2-digit day, and 24-hour time](images/date-formatting/1784304179393-880259857.png)

*Each pattern letter group maps to a specific piece of a date or time, combined freely into any display order.*

| Pattern | Meaning | Example |
|---|---|---|
| yyyy | 4-digit year | 2026 |
| MM | 2-digit month | 07 |
| MMM | Short month name | Jul |
| dd | 2-digit day of month | 17 |
| HH | 2-digit hour, 24-hour clock | 14 |
| mm | 2-digit minute | 30 |
| EEEE | Full day-of-week name | Friday |

> **Pattern Letters Are Case-Sensitive and Meaning-Specific**
>
> Lowercase mm is minutes, but uppercase MM is month, mixing them up is a common and easy-to-miss mistake since both produce a plausible-looking 2-digit number. Similarly, lowercase hh is a 12-hour hour (needing an "a" pattern letter for AM/PM) while uppercase HH is a 24-hour hour. Always double-check pattern letter case against the official DateTimeFormatter documentation rather than guessing from memory.

---

## 4. Formatting: Object to Display String

Calling **format()** on a date or time object with a chosen formatter produces the display String. This is the direction used constantly in real applications: rendering a date on a receipt, a dashboard, an email, anywhere a person is going to read it rather than a machine parsing it back out.

```java
LocalDate invoiceDate = LocalDate.of(2026, 7, 17);
DateTimeFormatter displayFormat = DateTimeFormatter.ofPattern("d MMMM yyyy");

String forDisplay = invoiceDate.format(displayFormat);
System.out.println(forDisplay); // 17 July 2026
```

![A LocalDate combined with a custom pattern formatter through format, producing a friendly display String](images/date-formatting/1784304180999-932785246.png)

*format() turns a machine-friendly date object into the exact display String a user should see.*

---

## 5. Parsing: String Back to a Date or Time Object

The reverse direction matters just as much: turning text a user typed, or text read from an external file or API, back into a real LocalDate, LocalTime, or LocalDateTime. Passing a formatter into **LocalDate.parse(text, formatter)** tells java.time exactly which shape to expect, instead of only accepting the default ISO form.

```java
DateTimeFormatter inputFormat = DateTimeFormatter.ofPattern("dd/MM/yyyy");

String userInput = "17/07/2026";
LocalDate parsedDate = LocalDate.parse(userInput, inputFormat);

System.out.println(parsedDate); // 2026-07-17, back to the standard ISO form internally
```

![User typed text in dd slash MM slash yyyy form parsed with a matching formatter into a real LocalDate object](images/date-formatting/1784304182507-171612518.png)

*parse() with a matching formatter turns exactly-shaped user input back into a real date object.*

> **parse() Throws When the Text Does Not Match the Formatter**
>
> LocalDate.parse("2026/07/17", inputFormat) throws a DateTimeParseException if inputFormat expects "dd/MM/yyyy", since the separators do not match. Any code parsing genuinely untrusted user input should wrap the parse call in a try-catch for DateTimeParseException and show a validation message, rather than letting the exception propagate.

---

## 6. Real Example: Displaying vs Accepting a Date

A form that both shows a date to a user and accepts one back needs both directions working with formatters that make sense for each side: a friendly format for display, and a strict, predictable format for parsing input.

```java
public class DateFormattingExample {
    public static void main(String[] args) {
        DateTimeFormatter displayFormat = DateTimeFormatter.ofPattern("d MMMM yyyy");
        DateTimeFormatter inputFormat = DateTimeFormatter.ofPattern("dd/MM/yyyy");

        LocalDate storedDate = LocalDate.of(2026, 7, 17);
        System.out.println("Showing user: " + storedDate.format(displayFormat));
        // Showing user: 17 July 2026

        String typedByUser = "20/07/2026";
        try {
            LocalDate accepted = LocalDate.parse(typedByUser, inputFormat);
            System.out.println("Accepted: " + accepted);
        } catch (DateTimeParseException e) {
            System.out.println("Please enter a date as dd/MM/yyyy");
        }
    }
}
```

![A LocalDate formatted into a display String and the same string parsed back into an equal LocalDate object](images/date-formatting/1784304184045-512931618.png)

*A formatter used consistently on both sides makes format and parse exact inverses of each other.*

---

## 7. Key Takeaways

- **DateTimeFormatter** converts date and time objects to display Strings with **format()**, and converts Strings back to objects with **parse(text, formatter)**.
- Predefined constants like **ISO_LOCAL_DATE** and **ISO_LOCAL_DATE_TIME** reproduce the standard ISO-8601 form these classes already use by default.
- **DateTimeFormatter.ofPattern(pattern)** builds a custom formatter from pattern letters like **yyyy**, **MM**, **dd**, and **HH:mm**, letting a date or time be displayed in any format needed.
- Pattern letters are case-sensitive with distinct meanings, lowercase mm is minutes while uppercase MM is month, so always verify against the official documentation rather than guessing.
- **parse()** throws DateTimeParseException when the input text does not match the expected pattern, worth wrapping in a try-catch whenever the text comes from an untrusted source like user input.
- The final topic in this module, Time Zones, builds on formatting by covering ZonedDateTime, ZoneId, and Instant, and where in a real application timezone-aware date and time handling actually matters.
