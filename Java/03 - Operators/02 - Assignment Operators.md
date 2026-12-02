# Assignment Operators

*Java › Operators*

Source: https://algorithmxlr8.io/languages/java/module-3-operators/assignment-operators

**Assignment operators** store a value into a variable. The plain **=** operator does this directly, while five **compound assignment** operators, **+=**, **-=**, ***=**, **/=**, and **%=**, combine an arithmetic operation with an assignment in a single step.  
They look like simple shorthand, and most of the time they are, but one of them hides a genuinely surprising rule around implicit type casting that catches even experienced developers off guard.

This topic covers all six assignment operators, then spends real time on that casting gotcha, since it is one of the most commonly asked "what does this print" interview questions.

---

## 1. Simple Assignment

The **=** operator takes the value on its right side and stores it into the variable on its left side. The variable must already be declared with a compatible type before you can assign to it.  
Assignment in Java always flows in one direction: right side evaluated first, then stored into the left side.

```java
public class SimpleAssignment {
    public static void main(String[] args) {
        int age;
        age = 25;
        System.out.println(age); // 25

        int score = 10; // declaration and assignment combined
        score = score + 1; // reads score, adds 1, stores it back
        System.out.println(score); // 11
    }
}
```

---

## 2. Compound Assignment Operators

Writing **score = score + 5** every time you want to increase a variable gets repetitive, so Java provides five **compound assignment** operators that fold the operation and the assignment into one symbol: **+=**, **-=**, ***=**, **/=**, and **%=**.

![The six assignment operators branching from a root node: simple assignment plus five compound forms](images/assignment-operators/1784216363260-984955943.png)

*Each compound operator pairs one arithmetic operation with an assignment.*

![score plus equals 5 expands conceptually to score equals score plus 5](images/assignment-operators/1784216365485-152545016.png)

*Mentally expanding a compound operator back to its longhand form is the easiest way to reason about what it does.*

| Operator | Shorthand | Equivalent to |
|---|---|---|
| += | x += 5 | x = x + 5 |
| -= | x -= 5 | x = x - 5 |
| *= | x *= 5 | x = x * 5 |
| /= | x /= 5 | x = x / 5 |
| %= | x %= 5 | x = x % 5 |

```java
public class CompoundAssignment {
    public static void main(String[] args) {
        int x = 20;
        x += 5;  // 25
        x -= 3;  // 22
        x *= 2;  // 44
        x /= 4;  // 11
        x %= 4;  // 3
        System.out.println(x); // 3
    }
}
```

---

## 3. The Implicit Cast Gotcha

Here is the surprising part. If **x** is a **byte** or a **short**, writing **x = x + 5** does not compile, because arithmetic on a byte first promotes it to **int**, and Java refuses to assign an int back into a byte without an explicit cast, since information could be lost.  
But writing the compound form, **x += 5**, compiles perfectly fine on that exact same byte variable. That is not a special exception for compound operators, it is because the Java Language Specification defines every compound assignment operator as including a **hidden, automatic cast** back to the variable's original type.

![byte b = 10; b = b + 5; fails to compile with a lossy conversion error, but byte b = 10; b += 5; compiles because a hidden cast back to byte is applied automatically](images/assignment-operators/1784216366976-317739074.png)

*The compound operator is not just shorthand, it silently inserts a cast that the longhand version does not have.*

```java
public class CompoundCastGotcha {
    public static void main(String[] args) {
        byte b = 10;

        // b = b + 5;  // compile error: incompatible types, possible lossy conversion from int to byte

        b += 5; // compiles fine, equivalent to: b = (byte)(b + 5)
        System.out.println(b); // 15
    }
}
```

> **Where this actually bites people**
>
> This same hidden cast means x *= 1.5 on an int variable x silently truncates the fractional result back to an int instead of failing to compile, so int x = 10; x *= 1.5; quietly gives you 15, not a compile error you might expect from mixing int and double. Compound assignment always casts back to the left side's original type, even when that cast throws away precision.

---

## 4. Chained Assignment

Assignment is itself an expression that evaluates to the value being assigned, which means you can chain several assignments together in a single statement. Java evaluates a chain like **a = b = c = 5** from **right to left**: c gets 5 first, then b gets the value of c, then a gets the value of b.

![a = b = c = 5 evaluated right to left, first assigning 5 to c, then c to b, then b to a](images/assignment-operators/1784216368539-928415133.png)

*Every variable in the chain ends up holding the same value, but the assignments happen right to left, not left to right.*

```java
public class ChainedAssignment {
    public static void main(String[] args) {
        int a, b, c;
        a = b = c = 5;
        System.out.println(a + " " + b + " " + c); // 5 5 5
    }
}
```

---

## 5. Assignment as an Expression

Because **=** evaluates to a value, not just a command, you will sometimes see it used inside a larger expression, most commonly inside the condition of a **while** loop that reads until some sentinel value appears.  
This is powerful but easy to misuse: writing **=** when you meant **==** inside an if condition is a classic beginner typo, though modern Java requires the assignment expression itself to be a boolean for this to even compile in most cases, which catches many of these mistakes at compile time.

```java
import java.util.Scanner;

public class AssignmentAsExpression {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);
        String line;
        // the assignment (line = scanner.nextLine()) evaluates to the assigned value
        while (!(line = scanner.nextLine()).equals("quit")) {
            System.out.println("You typed: " + line);
        }
    }
}
```

---

## 6. A Real-World Example: Accumulating a Running Total

Compound assignment shows up constantly in loops that build up a result across many iterations, such as summing prices in a shopping cart. Using **+=** here instead of the longhand form is not just shorter, it is the idiomatic way experienced Java developers write this pattern.

![total starts at 0, then three iterations each use total += price to accumulate a final total](images/assignment-operators/1784216369992-435635188.png)

*Each iteration reads the current total, adds the next price, and stores the result back, exactly what += does in one step.*

```java
public class RunningTotal {
    public static void main(String[] args) {
        double[] prices = { 249.50, 89.00, 15.75 };
        double total = 0;

        for (double price : prices) {
            total += price;
        }

        System.out.println("Cart total: " + total); // 354.25
    }
}
```

---

## 7. Key Takeaways

- The **=** operator stores the value of its right side into the variable on its left, and itself evaluates to that stored value.
- The five compound operators, **+=**, **-=**, ***=**, **/=**, **%=**, combine an arithmetic operation with an assignment in one symbol.
- Compound assignment operators include a **hidden implicit cast** back to the variable's original type. This is why byte b = 10; b += 5; compiles, while byte b = 10; b = b + 5; does not.
- That hidden cast can silently **truncate precision**, for example int x = 10; x *= 1.5; compiles and quietly discards the fractional part.
- Chained assignment like a = b = c = 5 evaluates **right to left**.
- Compound assignment is the idiomatic way to accumulate a running total or build up a result across loop iterations.
