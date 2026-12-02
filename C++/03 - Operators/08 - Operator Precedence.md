# Operator Precedence

*C++ › Operators*

Source: https://algorithmxlr8.io/languages/cpp/module-3-operators/cpp-operator-precedence

This final topic of **Module 3: Operators** ties together everything from arithmetic through the ternary operator covered in this module's earlier topics. Every one of those operators has a defined **precedence**, how strongly it binds compared to other operators in the same expression, and an **associativity**, the order operators of equal precedence are applied in.  
  
Without these rules, an expression mixing several operators, like 2 + 3 * 4, would be ambiguous. C++ resolves that ambiguity with a fixed, well defined precedence table, covered here for the operators introduced throughout this module.

---

## 1. What Precedence and Associativity Mean

**Precedence** determines which operator in a mixed expression is applied first, higher precedence operators bind more tightly and are evaluated before lower precedence ones, regardless of the order they were written in. **Associativity** is the tie-breaker used when two operators of the **same** precedence level appear next to each other, it decides whether evaluation proceeds left to right or right to left across them.  
  
Both rules together are exactly what let the compiler turn a single, flat looking expression like a + b * c minus d / e into one specific, unambiguous computation, without needing a single parenthesis anywhere.

![An expression with several operators, precedence deciding which operator runs first and associativity deciding the order among operators of equal precedence](images/cpp-operator-precedence/1784628155100-32970429.png)

*Precedence decides which operator wins between different operators, associativity decides order between operators that tie.*

---

## 2. Precedence Table for This Module

The table below lists the operators covered across this module, ordered from **highest** precedence at the top to **lowest** at the bottom. Operators listed on the same row share the same precedence level, and are resolved among themselves using associativity instead.

![A precedence hierarchy running from parentheses and postfix increment or decrement at the top down through multiplicative, additive, shift, relational, equality, bitwise, logical operators, the ternary operator, and assignment at the bottom](images/cpp-operator-precedence/1784628157450-269388921.png)

*Precedence forms a ladder, operators higher on the ladder are always applied before operators lower down, regardless of writing order.*

| Level | Operators | Description |
|---|---|---|
| 1 (highest) | ( ) [ ]  postfix ++ -- | Grouping, function call and array access, postfix increment/decrement |
| 2 | ! ~  unary + -  prefix ++ -- | Logical NOT, bitwise NOT, unary sign, prefix increment/decrement |
| 3 | *  /  % | Multiplication, division, modulo |
| 4 | +  - | Addition, subtraction |
| 5 | > | Left shift, right shift |
| 6 |   = | Relational comparisons |
| 7 | ==  != | Equality comparisons |
| 8 | & | Bitwise AND |
| 9 | ^ | Bitwise XOR |
| 10 | \| | Bitwise OR |
| 11 | && | Logical AND |
| 12 | \|\| | Logical OR |
| 13 | ?  : | Ternary conditional |
| 14 (lowest) | =  +=  -=  *=  /=  %= | Assignment and compound assignment |

> **This table covers this module only**
>
> C++'s full precedence table includes several more levels for operators covered later in this course, such as the scope resolution operator, member access, and the comma operator. This table is deliberately scoped to exactly the operators this module introduced, arithmetic through ternary.

---

## 3. Associativity: Left-to-Right vs Right-to-Left

Most of the operators in this module, including the multiplicative and additive operators, associate **left to right**: in the expression a minus b minus c, the leftmost subtraction happens first, giving (a minus b) minus c, matching ordinary left to right reading. Assignment and the ternary operator are the two notable exceptions in this module, both associate **right to left** instead, which is exactly why chained assignment, a = b = c = 5, covered in the Assignment Operators topic, evaluates starting from the rightmost = first.

![Multiplicative and additive operators associating left to right, while assignment and the ternary operator associate right to left instead](images/cpp-operator-precedence/1784628165449-437126176.png)

*Most operators in this module read left to right, assignment and the ternary operator are the two right to left exceptions.*

```cpp
#include <iostream>
using namespace std;

int main() {
    // Left to right associativity: evaluates as (20 - 5) - 3, not 20 - (5 - 3)
    int result1 = 20 - 5 - 3; // 12

    // Right to left associativity: evaluates as a = (b = (c = 5))
    int a, b, c;
    a = b = c = 5;

    cout << "result1: " << result1 << endl; // 12
    cout << "a: " << a << ", b: " << b << ", c: " << c << endl; // 5 5 5

    return 0;
}
```

---

## 4. A Tricky Example That Evaluates Differently Than Expected

A genuinely common beginner assumption is that C++ expressions evaluate strictly left to right, the way the characters appear on the page. Precedence overrides that assumption constantly. Take 2 + 3 * 4: reading purely left to right would suggest (2 + 3) * 4, which is 20, but multiplication has higher precedence than addition, so the actual result is 2 + (3 * 4), which is 14, the multiplication happens first regardless of where it sits in the expression.

![2 plus 3 times 4 evaluating with multiplication running first because it has higher precedence, turning 3 times 4 into 12 before the addition, giving 14 rather than 20](images/cpp-operator-precedence/1784628168300-781744467.png)

*Precedence, not left to right reading order, decides that the multiplication runs before the addition in this expression.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int result = 2 + 3 * 4;      // 14, not 20, multiplication runs first
    cout << "2 + 3 * 4 = " << result << endl;

    int trickier = 10 - 2 * 3 + 1; // (2 * 3) first = 6, then 10 - 6 + 1 = 5
    cout << "10 - 2 * 3 + 1 = " << trickier << endl;

    bool flag = 5 > 3 && 2 < 1; // relational runs before logical AND: true && false
    cout << boolalpha << "5 > 3 && 2 < 1 = " << flag << endl; // false

    return 0;
}
```

> **Precedence mistakes are a real, common source of bugs**
>
> Bitwise operators sitting lower in precedence than relational and equality operators, as shown in the table above, is a particularly common real trap: writing flags & MASK == 0 does not do what it looks like, == binds tighter than &, so this actually evaluates as flags & (MASK == 0). Parenthesizing bitwise expressions explicitly avoids this trap entirely.

---

## 5. Why Parentheses Beat Memory

Every example in this topic could technically be written correctly by memorizing this module's fourteen precedence levels and applying them perfectly every time. In practice, almost no working programmer, however experienced, keeps the full precedence table loaded in memory while reading unfamiliar code quickly, and neither does whoever reads that code after them.  
  
Adding **explicit parentheses** around the parts of an expression that matter, even when they are not strictly required by precedence, costs nothing at compile time and removes any doubt for a human reader. (2 + 3) * 4 and 2 + (3 * 4) both communicate their intent immediately, without asking anyone to recall where multiplication sits relative to addition.

![An expression relying purely on memorized precedence reading ambiguously, compared with the same expression using explicit parentheses reading correctly without needing to recall a table](images/cpp-operator-precedence/1784628171029-871898231.png)

*Explicit parentheses communicate intent directly, removing any need for a reader to reconstruct precedence rules from memory.*

```cpp
#include <iostream>
using namespace std;

int main() {
    // Technically correct without parentheses, relies on remembering precedence:
    bool canProceed = 5 > 3 && 2 < 1 || true;

    // The same logic, with parentheses making the grouping explicit:
    bool canProceedClear = (5 > 3 && 2 < 1) || true;

    cout << boolalpha << canProceed << " " << canProceedClear << endl; // true true

    return 0;
}
```

> **A genuinely good default habit**
>
> A reasonable, widely used guideline is to add parentheses any time an expression mixes more than two different kinds of operators, arithmetic with relational, or relational with logical, or bitwise with equality, even when the default precedence would already produce the intended result. The parentheses cost is small, the readability gain is real.

---

## 6. Key Takeaways

- **Precedence** decides which operator in a mixed expression runs first, **associativity** decides the order among operators that share the same precedence level.
- This module's operators run, from highest to lowest precedence, roughly: unary operators, then multiplicative, additive, shift, relational, equality, bitwise AND, XOR, OR, logical AND, logical OR, the ternary operator, and finally assignment.
- Most operators in this module associate **left to right**, assignment and the ternary operator are the two **right to left** exceptions covered in this module.
- Expressions like 2 + 3 * 4 do not evaluate strictly left to right, higher precedence operators such as multiplication run before lower precedence ones such as addition, regardless of writing order.
- **Explicit parentheses** cost nothing and remove any ambiguity for a human reader, a better everyday habit than relying on a memorized precedence table, especially once an expression mixes several different kinds of operators.
- This wraps up **Module 3, Operators**, from basic arithmetic through relational, logical, assignment, bitwise, increment and decrement, the ternary operator, and now the precedence rules that tie all of them together.
