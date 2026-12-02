# switch

*Java › Conditional Statements*

Source: https://algorithmxlr8.io/languages/java/module-5-conditional-statements/switch

When one variable needs to be compared against many fixed, known values, writing a long else if ladder works, but it repeats the same variable name over and over and gets harder to scan with every extra branch. The **switch** statement exists exactly for this shape of decision.  
This topic covers switch syntax with case, break, and default, the fall through behavior that catches nearly every beginner at least once, and switching on the three kinds of values Java actually supports: int, String, and enum.

---

## 1. What Is a switch Statement

A **switch** statement takes a single value and compares it against a list of constant **case** labels, running the code under whichever label matches. If nothing matches, an optional **default** label runs instead.  
Unlike an else if ladder, which repeats a full condition for every branch, a switch states the value being compared exactly once, at the top, then lists only the possible outcomes underneath it.

![A value is compared against case labels in turn, the matching case runs its code and then break exits the switch, or default runs if nothing matched](images/switch/1784217562658-618487655.png)

*A break statement at the end of each case is what actually stops execution from continuing into the next case.*

```java
public class BasicSwitchExample {
    public static void main(String[] args) {
        int day = 3;
        String dayName;

        switch (day) {
            case 1:
                dayName = "Monday";
                break;
            case 2:
                dayName = "Tuesday";
                break;
            case 3:
                dayName = "Wednesday";
                break;
            default:
                dayName = "Unknown";
                break;
        }

        System.out.println(dayName);
    }
}
```

---

## 2. Syntax: case, break, and default

Each **case** label must be a **compile time constant**, a literal value or a final constant, never a variable that could change at runtime. The optional **break** statement at the end of a case's code is what tells Java to exit the switch immediately rather than continuing on to the next case. The optional **default** label runs when no case label matched anything, and conventionally, though not strictly required, appears last.

| Keyword | Role |
|---|---|
| case value | Defines one branch, value must be a compile time constant |
| break | Exits the switch immediately, without it execution falls into the next case |
| default | Runs when no case label matched the switch value, optional but recommended |

> **default does not have to be last**
>
> Java allows default to appear anywhere among the case labels, even first. It will still only run if nothing else matched, but placing it anywhere other than last is unusual and generally considered confusing to read.

---

## 3. Fall Through Behavior Explained

This is the single most important thing to understand about classic switch: without a **break**, Java does not stop after running a matching case's code, it keeps executing every statement in every case **below** it too, regardless of whether their labels match anything. This is called **fall through**, and it is switch's default behavior, not an edge case.

![Once a case matches and runs its code, execution keeps flowing downward into every following case unless a break statement stops it](images/switch/1784217564760-523939346.png)

*Fall through is not a bug in the language, it is the documented default behavior of every classic switch statement.*

---

## 4. Why Forgetting break Is Dangerous

Because fall through is the default, forgetting a single **break** statement produces code that compiles cleanly, runs without any exception, and still silently does the wrong thing. This is exactly the kind of bug that is easy to miss in a code review and painful to track down later.

![Day equals 2 correctly matches case 2 and prints Tuesday, but a missing break lets execution fall through into case 3 and print Wednesday as well](images/switch/1784217566399-862438294.png)

*Only one println should have run here, the missing break is the entire cause of the extra output.*

```java
public class MissingBreakBug {
    public static void main(String[] args) {
        int day = 2;

        switch (day) {
            case 1:
                System.out.println("Monday");
                break;
            case 2:
                System.out.println("Tuesday");
                // BUG: missing break here, execution falls through
            case 3:
                System.out.println("Wednesday");
                break;
            default:
                System.out.println("Unknown");
        }
        // with day = 2, this incorrectly prints both Tuesday and Wednesday
    }
}
```

> **A simple habit that prevents this entirely**
>
> Write the break statement for every case as you write the case itself, before filling in its body, rather than adding breaks as an afterthought at the end. Most IDEs and linters can also be configured to warn on a case with no break and no comment explaining that the fall through is intentional.

---

## 5. Intentional Fall Through: Grouping Cases

Fall through is not always a bug, it is occasionally used **deliberately** to run the same code for several different case values, by stacking case labels with no code and no break between them. Every stacked label shares the single block of code that follows the last one in the group.

![Two case labels, SATURDAY and SUNDAY, stacked with no break between them share the exact same code that runs for either value](images/switch/1784217568319-141323506.png)

*This is the one common, accepted use of fall through, grouping multiple values that should all trigger identical behavior.*

```java
public class IntentionalFallThrough {
    public static void main(String[] args) {
        int day = 6;
        String type;

        switch (day) {
            case 1:
            case 2:
            case 3:
            case 4:
            case 5:
                type = "Weekday";
                break;
            case 6:
            case 7:
                type = "Weekend";
                break;
            default:
                type = "Invalid";
        }

        System.out.println(type);
    }
}
```

---

## 6. switch on String

Since Java 7, switch also accepts a **String** value, comparing it against String literal case labels using content equality, the same comparison **String.equals** performs, not reference identity. Case sensitivity applies exactly as it does with equals, "Start" and "start" are treated as different values entirely.

![A String switch value is compared to each case label using content equality, matching cases run normally and a null value throws instead of quietly falling to default](images/switch/1784217569817-340867244.png)

*A String switch behaves like an int switch in every way except how the comparison itself is performed.*

```java
public class SwitchOnString {
    public static void main(String[] args) {
        String command = "start";

        switch (command) {
            case "start":
                System.out.println("Starting the engine");
                break;
            case "stop":
                System.out.println("Stopping the engine");
                break;
            default:
                System.out.println("Unknown command");
        }
    }
}
```

> **A null String or enum throws, it does not just skip to default**
>
> Switching on a String or enum reference that is null throws a NullPointerException the moment the switch statement runs, before any case is even compared. Always check for null ahead of time if the value switching on could reasonably be null.

---

## 7. switch on enum

Switch also works directly on **enum** values, and this is one of the most common, genuinely idiomatic uses of switch in real Java code. Case labels for an enum switch use just the bare constant name, like **MONDAY**, never the fully qualified **Day.MONDAY** form, since Java already knows the type from the switch value itself.

![An enum value is switched on using bare constant names as case labels, without repeating the enum type name in each label](images/switch/1784217571367-690112086.png)

*Writing Day.MONDAY as a case label instead of just MONDAY is a compile error, the type is already implied.*

```java
public class SwitchOnEnum {
    enum Day { MONDAY, TUESDAY, WEDNESDAY, THURSDAY, FRIDAY, SATURDAY, SUNDAY }

    public static void main(String[] args) {
        Day today = Day.SATURDAY;

        switch (today) {
            case SATURDAY:
            case SUNDAY:
                System.out.println("Weekend");
                break;
            default:
                System.out.println("Weekday");
        }
    }
}
```

| Type | Supported in a classic switch |
|---|---|
| byte, short, char, int (and their wrapper classes) | Yes, always supported |
| String | Yes, since Java 7 |
| enum | Yes, using bare constant names as case labels |
| long, float, double, boolean | No, not supported by switch at all |

---

## 8. A Real World Example: Days in a Month

Calculating how many days are in a given month is a genuinely common piece of real logic, and it is a textbook fit for switch with intentional fall through, since several months legitimately share the same day count.

```java
public class DaysInMonth {
    static int daysInMonth(int month, boolean isLeapYear) {
        int days;
        switch (month) {
            case 1: case 3: case 5: case 7: case 8: case 10: case 12:
                days = 31;
                break;
            case 4: case 6: case 9: case 11:
                days = 30;
                break;
            case 2:
                days = isLeapYear ? 29 : 28;
                break;
            default:
                days = 0;
        }
        return days;
    }

    public static void main(String[] args) {
        System.out.println(daysInMonth(2, true));  // 29
        System.out.println(daysInMonth(4, false));  // 30
    }
}
```

> **A cleaner alternative exists in modern Java**
>
> Java 14 introduced an enhanced switch expression, using arrow syntax instead of colons and break, that removes fall through entirely by default. The next topic in this module covers it in full, including why it is generally preferred over classic switch in new code today.

---

## 9. Key Takeaways

- A **switch** statement compares one value against a list of constant case labels, running the matching case's code, or default if nothing matched.
- Fall through is the default behavior of classic switch, without a **break**, execution keeps running into every case below the matched one.
- A missing break compiles and runs with no exception, silently executing extra cases, which makes it a genuinely dangerous, easy to miss bug.
- Stacking case labels with no code between them is the one accepted, intentional use of fall through, sharing one block of code across multiple values.
- Classic switch supports byte, short, char, int (and their wrapper types), String (since Java 7), and enum, but not long, float, double, or boolean.
- Switching on a null String or enum reference throws a NullPointerException immediately, it does not simply fall through to default.
