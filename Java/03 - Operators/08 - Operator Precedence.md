# Operator Precedence

*Java › Operators*

Source: https://algorithmxlr8.io/languages/java/module-3-operators/operator-precedence

When an expression contains more than one operator, Java needs a fixed rule for deciding which operator runs first. That rule is called **operator precedence**, and it is exactly the same idea as "multiplication before addition" from school math, just extended to cover every operator in the language.  
Alongside precedence, **associativity** decides the order in which operators of the **same** precedence are evaluated when several appear side by side. Getting both wrong, or simply not thinking about them, is one of the most common sources of quietly incorrect Java code, since the compiler never warns you, it just silently applies the rule.

This topic lays out the full precedence table, explains associativity, and walks through concrete examples where the default evaluation order produces a genuinely different result than a beginner would predict.

---

## 1. What Precedence and Associativity Actually Mean

**Precedence** determines which operator binds more tightly when two different operators appear in the same expression without parentheses. Higher precedence operators are evaluated before lower precedence ones, exactly like multiplication being evaluated before addition in **2 + 3 * 4**, which equals 14, not 20.  
**Associativity** only matters when operators of the **same** precedence appear next to each other, and it decides whether evaluation groups from the left or from the right.

```java
public class PrecedenceIntro {
    public static void main(String[] args) {
        int result = 2 + 3 * 4;
        System.out.println(result); // 14, multiplication runs before addition
    }
}
```

---

## 2. The Full Precedence Table

Java defines a strict ordering across every operator category. This table lists them from **highest** precedence (evaluated first) to **lowest** (evaluated last).

![A chain from postfix and unary operators at the highest precedence, down through multiplicative, additive, shift, relational and equality, bitwise and logical, to assignment at the lowest precedence](images/operator-precedence/1784216425473-808056241.png)

*Operators higher in this chain always bind before operators lower in the chain, regardless of the order they are written in the source code.*

| Precedence | Category | Operators |
|---|---|---|
| 1 (highest) | Postfix | expr++, expr-- |
| 2 | Unary | ++expr, --expr, +expr, -expr, ~, ! |
| 3 | Multiplicative | *, /, % |
| 4 | Additive | +, - |
| 5 | Shift | >, >>> |
| 6 | Relational | , =, instanceof |
| 7 | Equality | ==, != |
| 8 | Bitwise AND | & |
| 9 | Bitwise XOR | ^ |
| 10 | Bitwise OR | \| |
| 11 | Logical AND | && |
| 12 | Logical OR | \|\| |
| 13 | Ternary | ?: |
| 14 (lowest) | Assignment | =, +=, -=, *=, /=, %=, and others |

> **You do not need to memorize all fourteen rows**
>
> What matters in practice is the handful of relationships that actually cause bugs: multiplicative and additive operators run before shift operators, shift and additive operators run before relational and equality operators, and every bitwise and logical operator runs before assignment. When in doubt about anything more specific, use parentheses.

---

## 3. Associativity: Which Direction Same-Precedence Operators Group

Most binary operators in Java, including all of the multiplicative, additive, shift, relational, and logical operators, are **left-to-right associative**. When several of the same precedence appear in a row, evaluation groups starting from the left.  
Unary operators, the ternary operator, and every assignment operator are the exception, they are **right-to-left associative**.

![Most binary operators group left to right, while unary, ternary, and assignment operators group right to left](images/operator-precedence/1784216427414-587490284.png)

*Associativity direction is fixed per operator category, not something you choose per expression.*

```java
public class AssociativityExample {
    public static void main(String[] args) {
        System.out.println(10 - 2 - 3); // 5, groups as (10 - 2) - 3, left to right

        int a, b, c;
        a = b = c = 5; // groups as a = (b = (c = 5)), right to left
        System.out.println(a + " " + b + " " + c); // 5 5 5
    }
}
```

---

## 4. Why Parentheses Matter

Parentheses do exactly one thing: they force a specific part of an expression to be evaluated first, overriding whatever the default precedence rules would have done. They cost nothing at run time and remove any ambiguity for the next person reading the code, including a future version of yourself.  
The remainder operator **%** shares the same precedence level as ***** and **/**, both higher than **+**, which surprises people who expect addition-shaped expressions to evaluate strictly left to right regardless of which operators are involved.

![10 plus 5 modulo 3 evaluates the remainder first because it shares multiplicative precedence, giving 5 modulo 3 equals 2, then 10 plus 2 equals 12](images/operator-precedence/1784216429217-428003336.png)

*Without parentheses, remainder binds before addition here, exactly like multiplication would.*

```java
public class WhyParenthesesMatter {
    public static void main(String[] args) {
        System.out.println(10 + 5 % 3);   // 12, remainder runs before addition
        System.out.println((10 + 5) % 3); // 0, parentheses force addition first
    }
}
```

---

## 5. A Tricky Real Example: Shift vs Addition

Here is a genuinely surprising one. Shift operators (>) sit **below** additive operators in the precedence table, meaning addition and subtraction are always evaluated before a shift, even when the shift is written closer to one of the operands.  
A beginner reading **1 + 2 << 3** often assumes the shift applies to the 2 directly, since it sits right next to it, but that is not how Java parses it at all.

![A beginner might guess 2 shifted left by 3 happens first giving 16 then 1 plus 16 equals 17, but Java actually evaluates 1 plus 2 first because addition has higher precedence than shift, giving 3, then shifts that by 3 to get 24](images/operator-precedence/1784216430821-844441431.png)

*The correct result is 24, not the 17 a reasonable first guess would produce, purely because addition outranks shift in the precedence table.*

```java
public class ShiftPrecedenceTrap {
    public static void main(String[] args) {
        int result = 1 + 2 << 3;
        // additive runs first: 1 + 2 = 3
        // then shift: 3 << 3 = 24
        System.out.println(result); // 24, not 17

        int intended = 1 + (2 << 3); // if you actually wanted the shift first
        System.out.println(intended); // 17
    }
}
```

---

## 6. A Real Debugging Pitfall: Bitwise vs Equality Precedence

This exact precedence relationship causes a real, well-known bug when checking bit flags. **&** sits **below** **==** in the precedence table, so a check like **flags & MASK == 1**, written without parentheses, does not do what it looks like it does.  
Java evaluates **== first**, so this parses as **flags & (MASK == 1)**, which combines an int with a boolean using &, something the compiler flatly rejects. When flags and MASK are both int variables, this fails to compile with a clear type error, which is the language protecting you, but the fix is understanding precedence, not guessing at parentheses.

![flags AND 1 equals 1 is parsed with equality binding tighter than bitwise AND, so it becomes flags AND the result of 1 equals 1, mixing an int with a boolean and failing to compile](images/operator-precedence/1784216432953-503257180.png)

*This is a real bug pattern in flag-checking code, always wrap the bitwise part in its own parentheses.*

```java
public class BitmaskPrecedenceBug {
    public static void main(String[] args) {
        int flags = 5;
        int READ_MASK = 1;

        // if (flags & READ_MASK == 1) { ... }
        // fails to compile: equality runs first, producing flags & (boolean), a type error

        if ((flags & READ_MASK) == 1) { // correct: parentheses force the AND first
            System.out.println("Read flag is set");
        }
    }
}
```

> **The habit that avoids this entirely**
>
> Whenever you mix a bitwise operator with a relational or equality operator in the same expression, wrap the bitwise part in explicit parentheses. It costs nothing, and it removes any dependence on remembering exactly where bitwise operators sit in the precedence table.

---

## 7. Key Takeaways

- **Precedence** decides which operator binds first when different operators appear together; **associativity** decides grouping direction when operators of the same precedence appear together.
- Multiplicative operators (***, /, %**) outrank additive operators (**+, -**), which outrank shift operators, which outrank relational and equality operators.
- Most binary operators are **left-to-right** associative; unary, ternary, and assignment operators are **right-to-left** associative.
- Shift operators sit below addition in precedence, so **1 + 2 << 3** evaluates the addition first, giving 24, not the 17 a quick guess might produce.
- Bitwise operators sit below equality in precedence, so unparenthesized checks like **flags & MASK == 1** parse incorrectly and typically fail to compile.
- When any expression mixes operator categories, adding **explicit parentheses** costs nothing and removes all ambiguity for the next reader.
