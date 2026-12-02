# if-else

*Java › Conditional Statements*

Source: https://algorithmxlr8.io/languages/java/module-5-conditional-statements/if-else

A plain **if** statement only knows how to do one thing: run its body, or do nothing at all. Most real decisions need a second path, an explicit action to take when the condition does not hold, and that is exactly what **if-else** provides.  
This topic covers the syntax, exactly when the else branch fires, how if-else differs from writing two separate if statements, and a very common style mistake involving else right after a return statement.

---

## 1. What Is an if-else Statement

An if-else statement pairs an **if** block with a second, alternate block introduced by the keyword **else**. Java evaluates the condition exactly once, and runs exactly one of the two blocks depending on the result, never both, never neither.

![A condition is checked once, the if block runs when it is true and the else block runs when it is false, both paths continue afterward](images/if-else/1784217221351-144603318.png)

*Unlike a plain if, an if-else guarantees that some block of code always runs.*

```java
public class BasicIfElseExample {
    public static void main(String[] args) {
        int number = -5;

        if (number >= 0) {
            System.out.println("Non negative");
        } else {
            System.out.println("Negative");
        }
    }
}
```

| Statement | What happens when the condition is false |
|---|---|
| if alone | Nothing runs, execution simply continues after the if |
| if-else | The else block runs instead of the if block |

---

## 2. When Does the else Branch Actually Run

The else branch runs whenever the if condition evaluates to **false**, and for no other reason. It does not need, and cannot have, its own condition, it is Java's way of saying run this in every situation the if did not already handle.  
This matters most when the if condition itself is complex. The else does not represent one specific alternate case, it represents everything that is not the if case, however that condition was built up.

```java
public class ElseCatchesEverythingElse {
    public static void main(String[] args) {
        int age = 15;
        boolean hasGuardianConsent = false;

        if (age >= 18 || hasGuardianConsent) {
            System.out.println("Allowed to proceed");
        } else {
            System.out.println("Not allowed");
        }
    }
}
```

> **else always pairs with the if right before it**
>
> An else is never a standalone statement, it must directly follow the closing brace of an if block (or another else if). There is no way to write a lone else that is not attached to a preceding if.

---

## 3. if-else Versus Two Separate if Statements

A subtle but genuinely important distinction: writing two independent **if** statements back to back is **not** the same as writing one **if-else**. With two separate ifs, Java checks each condition on its own, and if both happen to be true at the same time, both blocks run.  
With a single if-else, only one branch can ever run for a given evaluation, because the else is defined in terms of the if's condition being false, not as a second, independently checked condition.

![Two separate if statements can both execute if their conditions overlap, while a single if-else guarantees exactly one branch runs](images/if-else/1784217225238-745958263.png)

*This is a common source of subtle bugs when a developer intends mutually exclusive branches but writes two plain if statements instead.*

```java
public class TwoIfsVersusIfElse {
    static void checkTemperatureBuggy(int temperature) {
        if (temperature > 30) {
            System.out.println("It is hot");
        }
        if (temperature <= 35) {
            System.out.println("It is comfortable enough to be outside");
        }
        // with temperature = 32, BOTH lines print, even though
        // they read as if they should be mutually exclusive
    }

    static void checkTemperatureCorrect(int temperature) {
        if (temperature > 30) {
            System.out.println("It is hot");
        } else {
            System.out.println("It is comfortable enough to be outside");
        }
    }

    public static void main(String[] args) {
        checkTemperatureBuggy(32);
        checkTemperatureCorrect(32);
    }
}
```

> **A quick test for whether you need else**
>
> If two conditions can genuinely be true at the same time and you want both blocks to run, keep them as separate if statements. If exactly one of two outcomes should ever happen, use if-else, it enforces that guarantee for you instead of relying on the conditions never overlapping by accident.

---

## 4. The Unnecessary else After return Mistake

A very common, and mostly harmless, style habit is writing an else block right after an if block that already ends in a **return** statement. It works correctly, but the else is redundant: once the if branch returns, the method has already exited, so any code after the if, else included, only ever runs when the if branch did not.  
Removing the else in this exact situation, sometimes called a **guard clause** style, keeps the remaining logic at a flatter indentation level and is generally considered clearer by most style guides and static analysis tools.

![When the if branch already returns, wrapping the remaining logic in else adds an unnecessary level of nesting compared to just letting it continue at the normal indent level](images/if-else/1784217227294-992655836.png)

*Both versions behave identically, the guard clause version is simply easier to read as the method grows.*

```java
public class UnnecessaryElseAfterReturn {
    // works, but the else is not actually necessary here
    static String describeVerbose(int score) {
        if (score >= 40) {
            return "Pass";
        } else {
            return "Fail";
        }
    }

    // once the if branch returns, no else is needed at all
    static String describeGuardClause(int score) {
        if (score >= 40) {
            return "Pass";
        }
        return "Fail";
    }

    public static void main(String[] args) {
        System.out.println(describeVerbose(85));
        System.out.println(describeGuardClause(30));
    }
}
```

> **This is a style preference, not a bug**
>
> Both versions of describeScore above are completely correct and behave identically. Many teams still adopt the guard clause style as a convention because it scales better once a method has several early exit conditions in a row.

---

## 5. When Two Branches Are Not Enough

if-else is a perfect fit when a decision has exactly two outcomes, but plenty of real decisions have three, four, or more possible outcomes: a letter grade, a shipping tier, a day of the week. Stacking multiple if-else statements to handle that is possible but gets unwieldy fast.

![When more than two outcomes are possible, if-else alone is not enough, chaining else if adds as many branches as needed](images/if-else/1784217230489-535617072.png)

*The next topic in this course builds directly on if-else to cover exactly this case.*

| Number of possible outcomes | Right tool |
|---|---|
| Exactly two | if-else |
| Three or more, evaluated in order | else if ladder (next topic) |
| One value compared against many fixed constants | switch statement (later in this module) |

---

## 6. A Real World Example: Even or Odd

A classic, genuinely useful if-else example is classifying a number as even or odd using the modulo operator. Exactly one of the two outcomes is always correct for any given integer, which makes it a textbook fit for if-else rather than two separate if statements.

![A number is checked with modulo 2, printing even when the remainder is 0 and odd otherwise](images/if-else/1784217229030-819059559.png)

*Every integer is either even or odd, never both, which is exactly the guarantee if-else is built to express.*

```java
public class EvenOrOdd {
    public static void main(String[] args) {
        int number = 17;

        if (number % 2 == 0) {
            System.out.println(number + " is even");
        } else {
            System.out.println(number + " is odd");
        }
    }
}
```

---

## 7. Key Takeaways

- An **if-else** statement runs exactly one of its two blocks, the if block when the condition is true, the else block when it is false.
- The else branch never has its own condition, it represents every case the if condition did not already cover.
- Two separate if statements are not equivalent to one if-else, both separate ifs can run together if their conditions overlap, while if-else guarantees only one branch runs.
- An else placed right after an if block that already ends in return is technically unnecessary, dropping it (the guard clause style) keeps code flatter and is a common team convention.
- Use if-else whenever exactly one of two outcomes should happen for a given condition, like classifying a number as even or odd.
