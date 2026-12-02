# Enhanced Switch Expression

*Java › Conditional Statements*

Source: https://algorithmxlr8.io/languages/java/module-5-conditional-statements/enhanced-switch-expression

Classic switch carried its fall through behavior and its verbose case, colon, break syntax largely unchanged for two decades. Java 14 introduced a genuinely redesigned alternative, the **enhanced switch expression**, with arrow syntax, no accidental fall through, and the ability to produce a value directly.  
This topic covers the arrow syntax, using switch as an expression, the **yield** keyword, a brief look at pattern matching in switch, and why this newer form is now generally preferred over classic switch for new code.

---

## 1. Why Switch Needed an Upgrade

Classic switch, covered in the previous topic, has two well known rough edges: fall through happens by default and has to be prevented with an explicit break in every case, and a switch statement cannot itself produce a value, so each case has to separately assign into a variable declared beforehand.  
The enhanced switch expression, introduced in Java 14, addresses both problems directly: cases end automatically with no break required, and the entire switch can be written as an expression that evaluates to a single value.

![Classic switch requires explicit break statements, falls through by default, and cannot directly return a value, while the enhanced switch expression fixes all three](images/enhanced-switch-expression/1784219738256-826540570.png)

*These are the exact three complaints that motivated the redesign in Java 14.*

---

## 2. Arrow Syntax and Multiple Labels Per Case

The enhanced form replaces the colon after each case label with an **arrow**, written as **->**, followed directly by either a single value, a single statement, or a block. There is no break to write, once the matched case's right hand side finishes, the switch automatically exits.  
Multiple values can also share one arrow by separating them with commas on the case label, replacing what used to require several stacked case labels in classic switch.

![A case label followed by an arrow and a value or block, execution exits the switch automatically once that right hand side finishes, no break needed](images/enhanced-switch-expression/1784219740722-291075838.png)

*The arrow itself is what removes the need for break, it is a structural guarantee, not just a style change.*

```java
public class ArrowSyntaxExample {
    public static void main(String[] args) {
        int day = 6;
        String type;

        switch (day) {
            case 1, 2, 3, 4, 5 -> type = "Weekday";
            case 6, 7 -> type = "Weekend";
            default -> type = "Invalid";
        }

        System.out.println(type);
    }
}
```

---

## 3. switch as an Expression That Returns a Value

The most significant change is that switch can now be used directly as an **expression**, one that produces a value you can assign, return, or pass along, instead of only being a statement that runs code with side effects. Each arrow's right hand side supplies the value for that branch, and the entire switch expression evaluates to whichever branch actually matched.

![A classic switch statement requires a variable declared beforehand that each case assigns into, while an enhanced switch expression is evaluated directly and its result assigned in one step](images/enhanced-switch-expression/1784219742454-164051734.png)

*The enhanced form removes an entire category of forgotten assignment bugs, since there is no separate variable to remember to update in every branch.*

```java
public class SwitchExpressionExample {
    public static void main(String[] args) {
        int day = 3;

        String dayName = switch (day) {
            case 1 -> "Monday";
            case 2 -> "Tuesday";
            case 3 -> "Wednesday";
            default -> "Unknown";
        };

        System.out.println(dayName);
    }
}
```

> **Do not forget the trailing semicolon**
>
> When switch is used as an expression assigned to a variable, the whole switch block still ends with a semicolon after its closing brace, just like any other expression assigned with an equals sign. It is easy to drop by habit if you are used to classic switch statements, which never end in a semicolon.

---

## 4. The yield Keyword for Multi-Statement Cases

Not every case is a single expression, sometimes a branch genuinely needs a few statements of logic before it knows what value to produce. For that, a case can open a **block** with braces after its arrow, and use the **yield** keyword to specify what value that block contributes to the overall switch expression.  
yield for a switch expression plays a similar role to return in a method, it hands back a value and ends that block, but it only exits the switch block, it does not exit the enclosing method the way return would.

![A case block runs one or more statements, then yield specifies the value that block contributes, and that value becomes the result of the whole switch expression](images/enhanced-switch-expression/1784219744588-722193224.png)

*yield is required inside any multi-statement case block used in a switch expression, the block has no other way to supply its result.*

```java
public class YieldExample {
    public static void main(String[] args) {
        int score = 85;

        String grade = switch (score / 10) {
            case 10, 9 -> "A";
            case 8 -> "B";
            case 7 -> "C";
            default -> {
                if (score < 0) {
                    yield "Invalid score";
                }
                yield "F";
            }
        };

        System.out.println(grade);
    }
}
```

> **yield is not the same as return**
>
> Inside a switch expression's block case, yield produces the value for that switch, execution continues right after the switch. return, if used inside that same block, would instead exit the entire enclosing method immediately, which is almost never what you actually want inside a case block.

---

## 5. No Fall Through, and Mandatory Exhaustiveness

Every arrow case in an enhanced switch is fully isolated, once its value or block finishes, the switch expression is done, there is no way for execution to continue into the next case, intentionally or otherwise. This removes the entire missing break bug class discussed in the previous topic.  
In exchange, the compiler enforces something classic switch never required: an enhanced switch expression must be **exhaustive**. Every possible input must be handled, either through a default branch, or, for a switch over an enum, by covering every single enum constant explicitly.

![Once the matching arrow case finishes running, the switch expression exits immediately, no other case is ever reached](images/enhanced-switch-expression/1784219746387-723567862.png)

*Fall through is not just discouraged in the enhanced form, it is structurally impossible to write by accident.*

> **A missing default can be a compile error**
>
> If a switch expression's value type is not an enum, or is an enum where not every constant is listed as a case, leaving out default is a compile time error, not a runtime surprise. The compiler is checking that every possible value produces a result.

---

## 6. Pattern Matching in switch: A Brief Look

Newer Java versions extended switch further with **pattern matching**, letting a case label test the actual runtime type of a value and bind it to a typed variable in the same step, rather than requiring a separate cast afterward. This is a large topic covered in full detail elsewhere in this course, this section is only a brief preview of the shape it takes inside a switch.

![A switch over an Object checks the runtime type against each case, binding a typed variable directly for use inside that branch](images/enhanced-switch-expression/1784219748288-295266305.png)

*Compare this to the classic approach of a chain of instanceof checks followed by a manual cast in every branch.*

```java
public class PatternMatchingSwitchExample {
    static String describe(Object obj) {
        return switch (obj) {
            case Integer i -> "An integer worth " + i;
            case String s -> "A string of length " + s.length();
            default -> "Something else";
        };
    }

    public static void main(String[] args) {
        System.out.println(describe(42));
        System.out.println(describe("hello"));
    }
}
```

---

## 7. Classic switch Versus Enhanced switch Expression

Both forms are fully valid, current Java, classic switch has not been deprecated or removed. In new code, the enhanced expression form is generally the better default, its structural safety around fall through and its ability to directly produce a value both remove common sources of bugs.

| Aspect | Classic switch statement | Enhanced switch expression |
|---|---|---|
| Case syntax | colon, then statements | arrow, then a value or block |
| Fall through | Happens by default unless break is used | Never happens, each case is isolated |
| Usable as an expression | No, each case must assign into a variable | Yes, the whole switch evaluates to a value |
| Multiple values per case | Stacked case labels, one per line | Comma separated values on one arrow |
| Producing a value from a block | Not applicable | The yield keyword |
| Exhaustiveness checking | Not enforced by the compiler | Enforced when used as an expression |

| Feature | Introduced in |
|---|---|
| Arrow syntax switch expressions, the yield keyword | Java 14 (standardized) |
| Pattern matching for switch (type patterns, record patterns) | Java 21 (standardized) |

---

## 8. A Real World Example: Days in a Month

Here is the same days in a month logic from the classic switch topic, rewritten as an enhanced switch expression. Notice there is no separate days variable declared beforehand, no break anywhere, and the method simply returns the switch expression's result directly.

```java
public class DaysInMonthEnhanced {
    static int daysInMonth(int month, boolean isLeapYear) {
        return switch (month) {
            case 1, 3, 5, 7, 8, 10, 12 -> 31;
            case 4, 6, 9, 11 -> 30;
            case 2 -> isLeapYear ? 29 : 28;
            default -> 0;
        };
    }

    public static void main(String[] args) {
        System.out.println(daysInMonth(2, true));  // 29
        System.out.println(daysInMonth(4, false)); // 30
    }
}
```

---

## 9. Key Takeaways

- The **enhanced switch expression**, introduced in Java 14, replaces colon and break with arrow syntax, and can be used directly as an expression that produces a value.
- Each arrow case is fully isolated, there is no fall through, once a matching case finishes, the switch expression exits immediately.
- A case that needs multiple statements can open a block and use the **yield** keyword to supply that block's result, yield only exits the switch block, not the enclosing method.
- Enhanced switch expressions must be **exhaustive**, every possible value needs a default branch or, for an enum, every constant explicitly covered, or the code fails to compile.
- Pattern matching extends switch further, letting a case test a value's runtime type and bind a typed variable in one step, covered in full detail in its own dedicated topic.
- Classic switch still compiles and runs fine, but the enhanced expression form is the generally preferred choice for new code today, thanks to its safety around fall through and its ability to directly return a value.
