# else-if

*Java › Conditional Statements*

Source: https://algorithmxlr8.io/languages/java/module-5-conditional-statements/else-if

if-else covers exactly two outcomes, but most real classification logic has more than two: a letter grade, a shipping tier, a temperature category. Chaining **else if** onto an if statement lets you test any number of conditions in sequence, in one connected ladder.  
This topic covers the exact syntax of an else if ladder, the evaluation order it guarantees (first match wins), and a worked grading system example that shows exactly why the order you write conditions in actually matters.

---

## 1. What Is an else if Ladder

An **else if ladder** is a chain of conditions: an initial if, followed by as many else if blocks as needed, optionally ending in a plain else. Java checks each condition **in the order it is written**, top to bottom, stopping at the first one that evaluates to true.

![Each condition in the ladder is checked in order, and the first one that evaluates true runs its branch while the rest of the ladder is skipped](images/else-if/1784217352618-401118215.png)

*A ladder with three conditions and a final else has exactly four possible outcomes, only one of which ever runs.*

```java
public class ElseIfLadderExample {
    public static void main(String[] args) {
        int temperature = 72;

        if (temperature >= 90) {
            System.out.println("Very hot");
        } else if (temperature >= 70) {
            System.out.println("Warm");
        } else if (temperature >= 50) {
            System.out.println("Cool");
        } else {
            System.out.println("Cold");
        }
    }
}
```

---

## 2. Evaluation Order: First Match Wins

Java evaluates an else if ladder strictly top to bottom, and stops the moment it finds a condition that is true. Every condition after that point is never evaluated at all, not just skipped in the sense of not running its branch, the condition expression itself is never even checked.  
This matters beyond just performance: if a condition further down the ladder calls a method with a visible side effect, like printing something or modifying state, that method genuinely never runs once an earlier branch has already matched.

![Once the first true condition is found its branch runs, and every remaining condition in the ladder is never evaluated at all](images/else-if/1784217355658-849029661.png)

*This is why a method call used as a later condition can be completely skipped, not just have its result ignored.*

```java
public class FirstMatchWinsExample {
    static boolean checkA() {
        System.out.println("checking A");
        return true;
    }

    static boolean checkB() {
        System.out.println("checking B");
        return true;
    }

    public static void main(String[] args) {
        if (checkA()) {
            System.out.println("branch A ran");
        } else if (checkB()) {
            System.out.println("branch B ran");
        }
        // checkB is never called and its message never prints,
        // because checkA already matched first
    }
}
```

---

## 3. Why the Order You Write Conditions In Matters

When ranges in a ladder overlap, and threshold based ranges very often do, the order the conditions are written in changes the actual result. A score of **95** satisfies score at least 60, score at least 70, score at least 80, and score at least 90, all four are true at once, so whichever one is checked **first** is the one that wins.  
The fix is simple once you know to look for it: order the conditions from the **most specific or strictest** to the **most general or loosest**, so the narrowest matching range always gets first refusal.

![Checking the loosest condition first makes a high score of 95 incorrectly match a low grade branch, while checking the strictest condition first correctly matches grade A](images/else-if/1784217359562-975699577.png)

*The same set of four conditions produces a completely different, wrong result just by reordering them.*

```java
public class WrongOrderBug {
    // BUG: checks the loosest condition first
    static char gradeWrong(int score) {
        if (score >= 60) return 'D';
        else if (score >= 70) return 'C';
        else if (score >= 80) return 'B';
        else if (score >= 90) return 'A';
        return 'F';
    }

    public static void main(String[] args) {
        System.out.println(gradeWrong(95)); // prints D, should be A
    }
}
```

> **This bug compiles cleanly and never crashes**
>
> Wrong-order else if ladders are especially dangerous because they produce no error, no warning, and no exception, they just silently return the wrong answer for some inputs while looking completely correct for others.

---

## 4. A Real World Example: A Grading System

A grading system is the textbook use case for an else if ladder: a single numeric score maps to exactly one of several letter grades, and the ranges are naturally ordered from strictest to loosest.

![A score is checked against descending thresholds of 90, 80, and 70, falling through to a lower grade whenever the current threshold is not met](images/else-if/1784217364848-387299688.png)

*Ordering from the highest threshold down is what makes this ladder produce correct results for every possible score.*

```java
public class GradingSystem {
    static char gradeCorrect(int score) {
        if (score >= 90) {
            return 'A';
        } else if (score >= 80) {
            return 'B';
        } else if (score >= 70) {
            return 'C';
        } else if (score >= 60) {
            return 'D';
        } else {
            return 'F';
        }
    }

    public static void main(String[] args) {
        System.out.println(gradeCorrect(95)); // A
        System.out.println(gradeCorrect(62)); // D
        System.out.println(gradeCorrect(40)); // F
    }
}
```

| Score range | Grade |
|---|---|
| 90 and above | A |
| 80 to 89 | B |
| 70 to 79 | C |
| 60 to 69 | D |
| Below 60 | F |

---

## 5. The Final else as a Catch All

Just like in a plain if-else, the final **else** at the bottom of a ladder has no condition of its own, it runs whenever **none** of the conditions above it matched. It is optional, a ladder can end after its last else if with nothing to catch the remaining case, but leaving it off means that if none of the conditions match, execution simply continues past the whole ladder having done nothing.

![When none of the conditions earlier in the ladder matched, the final else runs unconditionally as a catch all](images/else-if/1784217368938-560436497.png)

*Omitting the final else is legal, it just means unmatched input silently falls through with no branch running at all.*

> **Include a final else as a safety net**
>
> Even when you believe every possible value is covered by your else if conditions, adding a final else that logs or handles an unexpected value is a cheap way to catch bugs or bad input you did not anticipate, rather than having them silently do nothing.

---

## 6. else if Versus Nested if

It is easy to mix up an else if ladder with a **nested if**, an if statement placed inside another if's body, but they answer different questions. A ladder repeatedly narrows down **one** value against a series of alternatives. A nested if instead combines **two or more independent conditions** that both need to hold at once.

![An else if ladder is a flat chain of alternatives for one variable, while a nested if combines two or more independent conditions inside each other](images/else-if/1784217370798-495751092.png)

*The next topic in this module covers nested if in depth, including when it can be flattened using the logical AND operator instead.*

| Shape of the decision | Right tool |
|---|---|
| One value, several alternative ranges or cases | else if ladder |
| Two or more independent conditions that must both hold | nested if (next topic) |

---

## 7. Common Mistakes to Avoid

- Ordering overlapping conditions from loosest to strictest instead of strictest to loosest, which silently produces the wrong branch for many inputs.
- Assuming a later condition in the ladder still gets evaluated after an earlier one matched, it does not, evaluation stops entirely at the first match.
- Leaving off the final else and assuming every case is handled, when in fact unmatched values just fall through doing nothing.
- Letting a ladder grow past five or six branches on a single value, at that point a switch statement, covered later in this module, is usually clearer.

---

## 8. Key Takeaways

- An **else if** ladder chains multiple conditions together, checked strictly top to bottom, with the first true condition winning.
- Once a condition matches, every remaining condition in the ladder is skipped entirely, it is never even evaluated.
- When ranges overlap, order the conditions from strictest to loosest, otherwise a wide early condition can incorrectly capture values meant for a later, narrower one.
- The final else is optional and has no condition of its own, it catches every value none of the earlier conditions matched.
- A grading system, mapping a numeric score to a letter grade, is a classic, genuinely correct use case for an else if ladder.
