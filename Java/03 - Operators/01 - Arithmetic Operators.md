# Arithmetic Operators

*Java › Operators*

Source: https://algorithmxlr8.io/languages/java/module-3-operators/arithmetic-operators

Arithmetic operators are the five symbols Java uses to perform basic math directly inside expressions: **addition**, **subtraction**, **multiplication**, **division**, and **modulo**.  
They look identical to what you learned in school, but Java attaches very specific rules to them, especially around division and overflow, and those rules produce some of the most common bugs beginners write.

This topic walks through each operator, then focuses on the two places Java arithmetic surprises people the most: integer division silently throwing away the fractional part, and integer values silently wrapping around when they grow too large.

---

## 1. The Five Arithmetic Operators

Every arithmetic operator in Java is **binary**, meaning it takes exactly two operands, one on each side.  
They work on any numeric primitive type: **byte**, **short**, **int**, **long**, **float**, and **double**.

![The five arithmetic operators branching from a root node: addition, subtraction, multiplication, division, modulo](images/arithmetic-operators/1784216347248-119839337.png)

*All five operators share the same basic syntax: operand, operator, operand.*

| Operator | Name | Example | Result |
|---|---|---|---|
| + | Addition | 5 + 3 | 8 |
| - | Subtraction | 5 - 3 | 2 |
| * | Multiplication | 5 * 3 | 15 |
| / | Division | 5 / 3 | 1 (integer division) |
| % | Modulo (remainder) | 5 % 3 | 2 |

```java
public class ArithmeticBasics {
    public static void main(String[] args) {
        int a = 15;
        int b = 4;

        System.out.println(a + b); // 19
        System.out.println(a - b); // 11
        System.out.println(a * b); // 60
        System.out.println(a / b); // 3
        System.out.println(a % b); // 3
    }
}
```

---

## 2. Integer Division vs Floating Point Division

This is the single biggest surprise new Java developers run into. When **both** operands of the division operator are integer types, Java performs **integer division**, which throws away everything after the decimal point rather than rounding.  
If **either** operand is a **float** or **double**, Java performs floating point division instead, and the fractional part is preserved.

![Side by side comparison: 7 divided by 2 as integer division gives 3, the same numbers as floating point division give 3.5](images/arithmetic-operators/1784216349845-197222471.png)

*The only difference between the two results is the type of the operands, not the values themselves.*

```java
public class DivisionTypes {
    public static void main(String[] args) {
        System.out.println(7 / 2);     // 3, integer division truncates
        System.out.println(7.0 / 2);   // 3.5, one operand is a double
        System.out.println(7 / 2.0);   // 3.5, same rule applies
        System.out.println((double) 7 / 2); // 3.5, explicit cast forces it
    }
}
```

> **The classic average bug**
>
> A very common bug is computing an average like total / count when both are int variables. If total is 10 and count is 3, the result is 3, not 3.33. Cast at least one operand to double before dividing, for example (double) total / count, to get a correct fractional average.

---

## 3. The Modulo Operator

The **modulo operator** (%) returns the **remainder** left over after integer division, not the quotient itself.  
It is one of the most useful operators in everyday programming: checking whether a number is even or odd, wrapping an index around the size of an array, or converting a total number of seconds into hours, minutes, and seconds.

![17 modulo 5 first divides to get a quotient of 3, then returns the leftover remainder of 2](images/arithmetic-operators/1784216352227-427379043.png)

*Modulo answers the question, what is left over after dividing as many whole times as possible.*

```java
public class ModuloExamples {
    public static void main(String[] args) {
        System.out.println(17 % 5); // 2, since 17 = 5*3 + 2

        int number = 7;
        boolean isEven = (number % 2 == 0);
        System.out.println("Is even: " + isEven); // false

        int index = 9;
        int arraySize = 4;
        System.out.println(index % arraySize); // 1, wraps the index around
    }
}
```

> **Modulo with negative numbers**
>
> In Java, the sign of the result of % always matches the sign of the dividend (the left operand), not the divisor. So -7 % 3 evaluates to -1, not 2. This differs from some other languages, so it is worth testing explicitly if your logic depends on it.

---

## 4. Numeric Promotion in Mixed Type Expressions

When an arithmetic expression mixes different numeric types, Java automatically converts, or **promotes**, the smaller type to match the larger one before performing the operation. You never have to request this, it happens implicitly.  
The smallest integer types, **byte**, **short**, and **char**, are always promoted to **int** first, even in an expression with only those types.

![A mixed type expression showing byte, short and char always promoted to int, and results widening further to long or double when those types are present](images/arithmetic-operators/1784216353897-972607810.png)

*Promotion always moves toward the wider, more precise type, never the other way around, inside an expression.*

| Combination in an expression | Result type |
|---|---|
| byte + byte | int |
| short + char | int |
| int + long | long |
| long + float | float |
| int + double | double |

```java
public class PromotionExample {
    public static void main(String[] args) {
        byte b1 = 10;
        byte b2 = 20;
        int sum = b1 + b2; // both bytes promoted to int before adding
        System.out.println(sum); // 30

        int wholeNumber = 5;
        double preciseNumber = 2.0;
        double mixedResult = wholeNumber + preciseNumber; // int promoted to double
        System.out.println(mixedResult); // 7.0
    }
}
```

---

## 5. Integer Overflow: Java Does Not Warn You

Every integer type has a fixed size in memory, and therefore a maximum value it can hold. An **int** in Java is always 32 bits, giving it a range from **-2147483648** to **2147483647**.  
If an arithmetic operation pushes a value past that maximum, Java does not throw an exception and does not warn you. It silently **wraps around** to the most negative value and keeps counting from there.

![Integer.MAX_VALUE plus one wraps silently to Integer.MIN_VALUE instead of throwing an error](images/arithmetic-operators/1784216356488-281343206.png)

*This wraparound is one of the few places where correct looking Java code produces a wrong answer with no warning at all.*

```java
public class OverflowExample {
    public static void main(String[] args) {
        int max = Integer.MAX_VALUE;
        System.out.println(max);       // 2147483647
        System.out.println(max + 1);   // -2147483648, silently wraps around

        long safeMax = (long) Integer.MAX_VALUE;
        System.out.println(safeMax + 1); // 2147483648, correct, because long has more bits
    }
}
```

> **Guarding against silent overflow**
>
> For values that might legitimately grow large, such as counters accumulated over a long running program, prefer long over int, or use Math.addExact(a, b) and Math.multiplyExact(a, b), which throw an ArithmeticException the moment an overflow would occur instead of silently producing a wrong number.

---

## 6. The Plus Operator's Double Life: Addition and String Concatenation

The + operator is overloaded in Java: between two numbers it adds them, but if **either** side is a String, it concatenates instead.  
This matters because a chain of + operators is evaluated strictly **left to right**, so where the string appears in the chain changes the entire result.

![Evaluating 1 plus 2 plus a string produces 3x because the numbers add first, but a string plus 1 plus 2 produces x12 because concatenation happens first](images/arithmetic-operators/1784216358472-368948451.png)

*Once evaluation hits a String, every operator after it in that left to right chain becomes concatenation, not addition.*

```java
public class ConcatOrder {
    public static void main(String[] args) {
        System.out.println(1 + 2 + "x"); // "3x", numbers add first, then concatenate
        System.out.println("x" + 1 + 2); // "x12", concatenation happens immediately, left to right
        System.out.println("x" + (1 + 2)); // "x3", parentheses force addition first
    }
}
```

> **A real bug this causes**
>
> Code like System.out.println("Total: " + a + b) where a and b are ints does not add a and b together. It concatenates "Total: " with a first, then concatenates that whole string with b. Wrap the numeric part in parentheses, System.out.println("Total: " + (a + b)), whenever you actually want addition inside a print statement.

---

## 7. A Real-World Example: Calculating a Shopping Cart Total

A checkout screen is a natural place to see every arithmetic operator working together: multiplying price by quantity, applying a percentage tax with division, and using modulo to split a total into whole currency units and remaining cents.

```java
public class CheckoutCalculator {
    public static void main(String[] args) {
        double pricePerItem = 249.50;
        int quantity = 3;
        double subtotal = pricePerItem * quantity;

        double taxRate = 0.18; // 18 percent
        double tax = subtotal * taxRate;
        double total = subtotal + tax;

        System.out.println("Subtotal: " + subtotal);
        System.out.println("Tax: " + tax);
        System.out.println("Total: " + total);

        int totalCents = (int) Math.round(total * 100);
        int rupees = totalCents / 100;
        int cents = totalCents % 100;
        System.out.println("Amount: " + rupees + " rupees and " + cents + " cents");
    }
}
```

---

## 8. Key Takeaways

- Java has five arithmetic operators: **+**, **-**, *****, **/**, and **%**, and all five work on any numeric primitive type.
- **Integer division truncates**, it does not round. Division only produces a fractional result if at least one operand is a float or double.
- The **modulo operator** returns the remainder of integer division, and its sign always matches the dividend, not the divisor.
- In mixed type expressions, Java **automatically promotes** the smaller type to the larger one before evaluating, byte, short, and char always become int first.
- **Integer overflow wraps silently** with no exception and no warning. Use long or Math.addExact for values that might grow past the int range.
- The **+** operator concatenates instead of adding the moment a String appears in the expression, and evaluation order (left to right) decides which operators become concatenation.
