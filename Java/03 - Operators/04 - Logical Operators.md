# Logical Operators

*Java › Operators*

Source: https://algorithmxlr8.io/languages/java/module-3-operators/logical-operators

**Logical operators** combine or invert boolean values. Java has three: **&&** (AND), **||** (OR), and **!** (NOT).  
They look simple, but && and || share a behavior called **short-circuit evaluation** that experienced Java developers rely on constantly, and beginners often do not realize is happening at all, sometimes writing code that would crash without it.

This topic covers the three operators and their truth tables, then focuses on short-circuiting, why it exists, and a concrete null-check pattern that only works safely because of it.

---

## 1. The Three Logical Operators

**&&** and **||** are binary operators that combine two boolean expressions. **!** is unary, it takes a single boolean and flips it.

![The three logical operators branching from a root node: AND requiring both sides true, OR requiring at least one side true, NOT flipping a single boolean](images/logical-operators/1784216383008-403183887.png)

*AND is strict, OR is permissive, NOT simply inverts.*

```java
public class LogicalBasics {
    public static void main(String[] args) {
        boolean isWeekend = true;
        boolean isHoliday = false;

        System.out.println(isWeekend && isHoliday); // false, both must be true
        System.out.println(isWeekend || isHoliday);  // true, at least one is true
        System.out.println(!isHoliday);               // true, flips false to true
    }
}
```

---

## 2. Truth Tables

The precise behavior of each operator is easiest to see laid out completely, since there are only four possible combinations of two boolean inputs.

| A | B | A && B | A \|\| B |
|---|---|---|---|
| true | true | true | true |
| true | false | false | true |
| false | true | false | true |
| false | false | false | false |

| A | !A |
|---|---|
| true | false |
| false | true |

---

## 3. Short-Circuit Evaluation

Both && and || are **short-circuit** operators, meaning Java does not always evaluate the right hand side. It evaluates the left side first, and if that result alone is already enough to determine the final answer, the right side is **skipped entirely**.  
For &&, if the left side is false, the whole expression must be false no matter what the right side is, so Java never bothers evaluating it. For ||, if the left side is true, the whole expression must be true, so the right side is skipped the same way.

![AND checks the left side first, and if it is false the right side is never evaluated because the result must already be false](images/logical-operators/1784216386142-447040491.png)

*Short-circuiting is not an optimization detail you can ignore, it changes whether the right side runs at all.*

![OR checks the left side first, and if it is true the right side is never evaluated because the result must already be true](images/logical-operators/1784216387821-305724544.png)

*The same short-circuit logic applies to OR, just with the condition flipped.*

```java
public class ShortCircuitDemo {
    static boolean expensiveCheck() {
        System.out.println("expensiveCheck ran");
        return true;
    }

    public static void main(String[] args) {
        boolean result = false && expensiveCheck();
        System.out.println(result);
        // prints only "false", expensiveCheck never runs because the left side already determined the answer
    }
}
```

---

## 4. Why It Matters: Safe Null Checks

The single most important practical use of short-circuiting is guarding against a **NullPointerException** before it can happen. A very common pattern is checking that a reference is not null **before** calling a method on it, in the same expression.  
This only works safely because of short-circuiting: if the reference is null, the left side of && is false, so Java never evaluates the right side, and the method call that would have crashed never runs.

![user is not null is checked first, and if user is actually null the check stops there, so user.isActive is never called and no crash happens](images/logical-operators/1784216389438-188765174.png)

*This single pattern is one of the most common lines of real Java code ever written.*

```java
public class SafeNullCheck {
    static boolean isActiveUser(User user) {
        return user != null && user.isActive();
    }

    static class User {
        boolean isActive() { return true; }
    }

    public static void main(String[] args) {
        User missingUser = null;
        System.out.println(isActiveUser(missingUser)); // false, no crash
        // if this were written as: user.isActive() && user != null
        // it would throw a NullPointerException when user is null
    }
}
```

> **Order matters**
>
> The null check has to come first. Writing user.isActive() && user != null puts the risky call before the safety check, and short-circuiting cannot protect you if the crash happens on the left side. Always put the guard condition first.

---

## 5. The Non-Short-Circuit Versions: & and |

Java also has **&** and **|**, which look almost identical to && and || but behave differently when used on booleans: they are **not** short-circuiting. Both sides are always evaluated, no matter what the left side already determined.  
These are the same & and | symbols used for bitwise operations on numbers, and on boolean operands they perform a logical AND or OR without the short-circuit optimization.

![false double AND a risky call never runs that call, but false single AND a risky call runs it anyway even though the result is already determined to be false](images/logical-operators/1784216390935-523859378.png)

*This is the entire practical difference between && and single AND on booleans, whether the right side is guaranteed to execute.*

```java
public class EagerVersusShortCircuit {
    static boolean riskyCall() {
        System.out.println("riskyCall ran");
        return true;
    }

    public static void main(String[] args) {
        System.out.println(false && riskyCall()); // riskyCall never prints
        System.out.println(false & riskyCall());  // riskyCall prints, then false
    }
}
```

> **When would you ever want the eager version**
>
> Almost always prefer && and ||. The single-character forms are occasionally used deliberately when you specifically need every side effect to run regardless of the left result, but that is rare and usually better expressed with explicit separate statements for clarity.

---

## 6. A Real-World Example: Chained Validation

Form validation is a natural place to combine several conditions with logical operators, relying on short-circuiting to stop checking as soon as one rule fails, and to avoid calling methods on data that has not been confirmed present yet.

```java
public class FormValidator {
    static boolean isValidSignup(String email, String password, int age) {
        return email != null
            && email.contains("@")
            && password != null
            && password.length() >= 8
            && age >= 13;
    }

    public static void main(String[] args) {
        System.out.println(isValidSignup(null, "whatever", 20)); // false, stops at the null check
        System.out.println(isValidSignup("a@b.com", "longenough", 20)); // true
    }
}
```

---

## 7. Key Takeaways

- Java has three logical operators: **&&** (AND), **||** (OR), and **!** (NOT), and all boolean combinations are simple to lay out in a truth table.
- **&&** and **||** are **short-circuit** operators: the right side is only evaluated when it could still change the result.
- Short-circuiting is what makes the pattern **reference != null && reference.method()** safe. The null check must come first.
- **&** and **|** perform the same logic on booleans but always evaluate both sides, they are not short-circuiting.
- Prefer **&&** and **||** in almost all real code, both for safety and for avoiding unnecessary work.
- Chained conditions with && read naturally as a list of requirements that all must hold, and stop checking as soon as one fails.
