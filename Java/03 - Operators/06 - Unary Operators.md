# Unary Operators

*Java › Operators*

Source: https://algorithmxlr8.io/languages/java/module-3-operators/unary-operators

**Unary operators** act on a single operand, unlike arithmetic or relational operators which need two. Java has four: **+** and **-** for sign, and **++** and **--** for incrementing and decrementing by exactly one.  
The increment and decrement operators come in two flavors each, **pre** and **post**, and the difference between them is one of the most frequently misunderstood details in the entire language, especially once they appear inside a larger expression.

This topic walks through all four operators, then dedicates real depth to the pre versus post distinction with a concrete side-by-side example, since that is exactly the kind of thing that shows up in technical interviews disguised as "what does this print".

---

## 1. The Four Unary Operators

Unary **+** and **-** operate on a single number: **-** flips its sign, **+** exists mostly for symmetry and readability, since it does not actually change a numeric value. **++** and **--** add or subtract exactly 1 from a variable.

![The four unary operators branching from a root node: unary plus, unary minus, increment, and decrement](images/unary-operators/1784216405902-681322837.png)

*Unary plus and minus act on any single numeric value; increment and decrement only work on a variable, since they modify it.*

```java
public class UnaryBasics {
    public static void main(String[] args) {
        int a = 5;
        System.out.println(-a); // -5, unary minus negates
        System.out.println(+a); // 5, unary plus has no real effect

        int b = 5;
        b++;
        System.out.println(b); // 6
        b--;
        System.out.println(b); // back to 5
    }
}
```

---

## 2. Unary Plus and Minus

Unary minus is used constantly, to represent negative numbers directly, like **int temperature = -10;**, and to flip the sign of an existing variable, like **int reversed = -distance;**.  
Unary plus is rarely written explicitly in real code, since **+5** and **5** mean exactly the same thing. It mainly exists for symmetry with unary minus and occasionally for visual clarity when listing signed values next to each other.

```java
public class SignFlip {
    public static void main(String[] args) {
        int gain = 50;
        int loss = -gain;
        System.out.println(loss); // -50

        int backToPositive = -loss;
        System.out.println(backToPositive); // 50
    }
}
```

---

## 3. Pre-Increment vs Post-Increment: The Core Difference

Both **x++** (post-increment) and **++x** (pre-increment) end up doing the same thing to the variable itself, x is always 1 larger afterward. The difference only matters when the increment is used as part of a **larger expression**, because the two forms evaluate to different values at the exact moment they are used.  
**Post-increment (x++)** evaluates to the variable's **current** value, and only increments it afterward. **Pre-increment (++x)** increments the variable **first**, then evaluates to that new value.

![Post increment reads the current value, uses it in the expression, then increments; pre increment increments first, then uses the new value in the expression](images/unary-operators/1784216407715-269479487.png)

*The variable ends up the same either way, only the value handed back to the surrounding expression differs.*

---

## 4. A Concrete Example Showing the Output Difference

The clearest way to see this is to assign the result of each form to a second variable and print both variables afterward.

![Starting with x equal to 5, y equals x post increment gives y the old value 5 while x becomes 6, but y equals pre increment x increments x to 6 first and gives y that new value 6](images/unary-operators/1784216409352-485907983.png)

*Same starting value, same final value of x, but a different value captured in y depending on which form was used.*

```java
public class PrePostDemo {
    public static void main(String[] args) {
        int x = 5;
        int y = x++; // y gets the OLD value of x, then x increments
        System.out.println("x = " + x + ", y = " + y); // x = 6, y = 5

        int a = 5;
        int b = ++a; // a increments FIRST, then b gets the NEW value
        System.out.println("a = " + a + ", b = " + b); // a = 6, b = 6
    }
}
```

> **The easy way to remember it**
>
> Read x++ literally left to right: x is used first, the ++ happens after. Read ++x the same way: the ++ happens before x is used. The symbol's position relative to the variable tells you exactly when the increment takes effect.

---

## 5. The Classic Interview Pitfall: Combining Increments in One Expression

Mixing multiple increment or decrement operators on the same variable inside a single expression is legal Java, but it is genuinely hard to read, and is exactly the kind of code real style guides tell you to avoid writing, even though understanding it is a common interview question.

![Starting with x equal to 5, x post increment evaluates to 5 and leaves x at 6, then pre increment x evaluates to 7 and leaves x at 7, so the sum 5 plus 7 equals 12 while the final value of x is 7](images/unary-operators/1784216410835-255256471.png)

*Each operator is evaluated left to right, and each one immediately affects what the next one sees.*

```java
public class TrickyIncrementExpression {
    public static void main(String[] args) {
        int x = 5;
        int result = x++ + ++x;
        // x++ evaluates to 5, x becomes 6
        // ++x increments x to 7, evaluates to 7
        // result = 5 + 7 = 12
        System.out.println("result = " + result); // 12
        System.out.println("x = " + x);            // 7
    }
}
```

> **Why real code should avoid this**
>
> This expression is completely well-defined by the Java Language Specification, but a reader has to trace the exact order of evaluation to know what it does. In production code, prefer writing each increment as a separate statement on its own line rather than packing several into one expression, readability matters more than cleverness here.

---

## 6. A Real-World Example: Loop Counters

The single most common place increment and decrement operators appear in everyday code is controlling a loop, incrementing a counter once per iteration until some condition is no longer true.

![A loop starts with i equal to 0, checks whether i is less than 5, runs the loop body if true, increments i, and repeats until the condition becomes false](images/unary-operators/1784216412354-578704317.png)

*This exact shape, initialize, check, run, increment, is the standard structure behind almost every counting loop in Java.*

```java
public class LoopCounterExample {
    public static void main(String[] args) {
        for (int i = 0; i < 5; i++) {
            System.out.println("Iteration: " + i);
        }
        // prints Iteration: 0 through Iteration: 4
    }
}
```

---

## 7. Key Takeaways

- Java has four unary operators: **+** (unary plus, rarely needed), **-** (negates a value), **++** (increment by 1), and **--** (decrement by 1).
- **Post-increment (x++)** evaluates to the current value, then increments. **Pre-increment (++x)** increments first, then evaluates to the new value.
- The variable itself ends up identical either way, the difference only shows up when the increment is used as part of a larger expression.
- Combining multiple ++ or -- operators on the same variable in a single expression is legal but hard to read, prefer separate statements in real code.
- The most common real-world use of ++ and -- is controlling loop counters, where the increment happens once per iteration.
