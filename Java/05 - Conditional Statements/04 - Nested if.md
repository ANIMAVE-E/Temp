# Nested if

*Java › Conditional Statements*

Source: https://algorithmxlr8.io/languages/java/module-5-conditional-statements/nested-if

Sometimes one decision depends entirely on another decision already having been true. A **nested if** is simply an if statement placed inside the body of another if statement, letting you check a second condition only once the first one has already passed.  
This topic covers the syntax, why deeply nested if statements hurt readability fast, when a nested if can be flattened into a single condition using **&&** instead, and when nesting is genuinely the right structure to keep.

---

## 1. What Is a Nested if

A nested if is exactly what it sounds like, an **if statement inside the body of another if statement**. The inner if is only ever reached, and its condition is only ever evaluated, when the outer if's condition has already evaluated to true.

![The inner if condition is only checked when the outer condition is true, and the innermost code only runs when both the outer and inner conditions are true](images/nested-if/1784217453574-45444325.png)

*If the outer condition is false, the inner if is never even reached, its condition is never evaluated.*

```java
public class NestedIfExample {
    public static void main(String[] args) {
        int age = 25;
        double income = 45000;

        if (age >= 18) {
            if (income >= 30000) {
                System.out.println("Eligible for the loan");
            }
        }
    }
}
```

---

## 2. Syntax and How It Executes

There is no special syntax for nesting, an inner if is just an ordinary if statement, written as one of the statements inside an outer if's block. Java executes it exactly like any other statement inside that block: only reached if the outer condition allowed execution to enter the block at all.  
Nesting can go as deep as you like, an if inside an if inside an if compiles and runs correctly no matter how many levels deep it goes, the language places no limit on it.

```java
public class LoanEligibility {
    static void checkEligibility(int age, double income, int creditScore) {
        if (age >= 18) {
            if (income >= 30000) {
                if (creditScore >= 650) {
                    System.out.println("Approved");
                }
            }
        }
    }

    public static void main(String[] args) {
        checkEligibility(25, 45000, 700);
    }
}
```

---

## 3. Readability Concerns as Nesting Grows

While Java places no limit on nesting depth, human readers do. Each additional level of nesting adds another layer of indentation and another condition the reader has to hold in their head to understand what the innermost code actually depends on.  
Beyond three or four levels, this shape of code is commonly nicknamed the **pyramid of doom**, the deeper indentation on the right visually resembles a staircase, and the real logic ends up buried at the bottom, far from the conditions that guard it.

![Four levels of nested if statements bury the actual logic deep on the right side of the screen, behind an increasing wall of indentation](images/nested-if/1784217457450-187515024.png)

*Each extra level makes it harder to answer a simple question: under exactly what combined conditions does this line actually run.*

```java
public class PyramidOfDoom {
    static void processOrder(boolean loggedIn, boolean itemInStock,
                              boolean paymentValid, boolean addressValid) {
        if (loggedIn) {
            if (itemInStock) {
                if (paymentValid) {
                    if (addressValid) {
                        System.out.println("Order placed");
                    } else {
                        System.out.println("Invalid address");
                    }
                } else {
                    System.out.println("Payment failed");
                }
            } else {
                System.out.println("Out of stock");
            }
        } else {
            System.out.println("Please log in");
        }
    }
}
```

> **This code is correct, just hard to maintain**
>
> The pyramid of doom above works perfectly, the concern is entirely about how quickly a future reader, including you in six months, can understand and safely modify it.

---

## 4. Flattening With && Instead

When a nested if exists purely to check that **all** of its conditions are true before running a single piece of code, with no distinct handling needed at each level, it can be flattened into one if statement joined with the logical **AND** operator, **&&**.  
This works because **&&** short circuits exactly the way nested ifs do: Java only evaluates the right hand side of a **&&** expression if the left hand side was already true, which is the exact same evaluation order a nested if produces.

![A nested if where the body only runs when both conditions are true is functionally identical to a single if statement joining both conditions with AND](images/nested-if/1784217455930-235794339.png)

*Both versions evaluate the second condition only when the first is true, and both run the body only when both are true.*

```java
public class FlattenedWithAnd {
    public static void main(String[] args) {
        int age = 25;
        double income = 45000;

        // exactly equivalent to the nested version, one condition
        if (age >= 18 && income >= 30000) {
            System.out.println("Eligible for the loan");
        }
    }
}
```

| Situation | Best approach |
|---|---|
| Both conditions must hold, with one combined outcome and no distinct handling per level | Flatten into a single if using && |
| Each level needs its own distinct branch, message, or fallback | Keep nested, or refactor with guard clauses (early returns) |

---

## 5. When Nesting Is Still the Right Choice

Not every nested if should be flattened. If the outer and inner conditions genuinely need **different responses**, not just a single combined true or false outcome, collapsing them into one && condition would actually lose information, since a single if with && can only tell you the combined result was false, not which specific condition failed.  
A login check is the classic example: failing because the username does not exist and failing because the password is wrong are different situations that deserve different messages, which a flattened && condition cannot distinguish between on its own.

![When the outer and inner conditions need genuinely different handling, not just a single combined outcome, nesting communicates that distinction clearly](images/nested-if/1784217459059-778401112.png)

*Flattening this particular shape with && would still tell you the combined check failed, but not which specific condition was the cause.*

> **An alternative to nesting: guard clauses**
>
> Instead of nesting deeper, many teams prefer returning early for each failing condition in sequence, an if (!loggedIn) return...  style, one guard per line, followed by the success path at the end with no nesting at all. This keeps every case distinct while staying visually flat.

```java
public class GuardClauseRefactor {
    static String processOrder(boolean loggedIn, boolean itemInStock,
                                boolean paymentValid, boolean addressValid) {
        if (!loggedIn) return "Please log in";
        if (!itemInStock) return "Out of stock";
        if (!paymentValid) return "Payment failed";
        if (!addressValid) return "Invalid address";
        return "Order placed";
    }
}
```

---

## 6. A Real World Example: Login Validation

Here is a small, complete nested if example where nesting is the right call, exactly because the username check and the password check each need a distinct, separate outcome, not one combined true or false result.

![The username is checked first, only when it is found does the password get checked at all, and each of the three outcomes has its own distinct message](images/nested-if/1784217460657-592060849.png)

*This is the shape of decision where flattening with && would actually lose useful information about which check failed.*

```java
public class LoginCheck {
    static void login(String username, String password) {
        String storedUser = "alice";
        String storedPass = "secret123";

        if (username.equals(storedUser)) {
            if (password.equals(storedPass)) {
                System.out.println("Login successful");
            } else {
                System.out.println("Incorrect password");
            }
        } else {
            System.out.println("User not found");
        }
    }

    public static void main(String[] args) {
        login("alice", "wrongpass");
    }
}
```

---

## 7. Key Takeaways

- A **nested if** is an if statement inside the body of another if, the inner condition is only reached, and only evaluated, once the outer condition is already true.
- Java allows unlimited nesting depth, but readability drops sharply past three or four levels, a pattern often called the pyramid of doom.
- A nested if that only checks that all its conditions hold, with one combined outcome, can be flattened into a single if using the **&&** operator, which short circuits the same way nested ifs evaluate.
- Keep conditions nested (or use guard clauses instead) when each level genuinely needs its own distinct response, flattening those with && would lose which specific condition actually failed.
- A login check, verifying the username first and only then the password, with a different message for each failure, is a real example where nesting communicates something && flattening cannot.
