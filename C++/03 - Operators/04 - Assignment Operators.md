# Assignment Operators

*C++ › Operators*

Source: https://algorithmxlr8.io/languages/cpp/module-3-operators/cpp-assignment-operators

Every variable used in the previous three topics has to actually receive its value somehow, and that is the job of **assignment operators**. The plain = operator has already appeared constantly throughout this course without much comment, this topic looks at it properly, alongside the shorthand **compound assignment operators** C++ provides for the common case of updating a variable based on its own current value.  
  
Assignment also hides two genuine gotchas worth knowing well: the fact that assignment itself is an expression with a value, not just a statement, and the narrowing conversions that can sneak in unnoticed through compound assignment.

---

## 1. The Basic Assignment Operator

The **=** operator stores the value of whatever expression is on its right-hand side into the variable named on its left-hand side. The right-hand side is always fully evaluated first, and the resulting value is what actually gets stored, the variable on the left is never read as part of computing that right-hand side (compound assignment, covered shortly, is the one place that changes).

![An expression on the right side being fully evaluated first, then the resulting value being stored into the variable on the left](images/cpp-assignment-operators/1784627718644-770887409.png)

*Assignment always evaluates the right hand side completely before storing the result into the left hand variable.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int score;
    score = 10 + 5; // right side evaluates to 15 first, then 15 is stored
    cout << "score: " << score << endl;
    return 0;
}
```

---

## 2. Assignment Is an Expression, Not Just a Statement

A detail that surprises many newcomers: an assignment in C++ is itself an **expression** that produces a value, the value being the amount that was just assigned. This is exactly what makes chained assignment possible, covered in a later section, and it is also the root cause of one of the most common real bugs in C++ code.  
  
Because = is an expression, it can legally appear inside an if condition, where a relational == was almost certainly intended instead. if (x = 5) does not test whether x equals 5, it **assigns** 5 to x, and then tests the resulting expression's value, 5, which is nonzero and therefore always true. Most compilers warn about this with a flag such as -Wparentheses, and that warning should never be ignored.

![Assignment producing the newly assigned value as its own result, and mistyping a single equal sign for a double equal sign inside a condition being a real pitfall](images/cpp-assignment-operators/1784627730468-286582545.png)

*Because assignment is itself an expression, accidentally writing a single equal sign inside a condition compiles fine but does something completely different than intended.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int x = 0;

    if (x = 5) { // BUG: assigns 5 to x, does not compare, this branch always runs
        cout << "This always prints, x is now: " << x << endl;
    }

    if (x == 5) { // correct: compares x against 5
        cout << "x really does equal 5" << endl;
    }

    return 0;
}
```

> **Enable compiler warnings and read them**
>
> Nearly every modern compiler flags a bare assignment inside an if condition as a likely mistake when warnings are enabled (-Wall at minimum). Wrapping a deliberate assignment in extra parentheses, if ((x = 5)), is the conventional way to tell both the compiler and future readers that the assignment was genuinely intentional.

---

## 3. Compound Assignment Operators

C++ provides five **compound assignment operators** as shorthand for the extremely common pattern of updating a variable based on its own current value: **+=**, **-=**, ***=**, **/=**, and **%=**. Each one, total += 5, means exactly the same thing as total = total + 5, but reads the variable's name only once and is generally considered clearer for this specific pattern.

![The five compound assignment operators, plus equals, minus equals, times equals, divide equals, and percent equals](images/cpp-assignment-operators/1784627732086-357022028.png)

*Each compound assignment operator combines an arithmetic operator with assignment, updating a variable based on its own current value.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int total = 10;

    total += 5;  // same as total = total + 5, now 15
    total -= 3;  // same as total = total - 3, now 12
    total *= 2;  // same as total = total * 2, now 24
    total /= 4;  // same as total = total / 4, now 6
    total %= 4;  // same as total = total % 4, now 2

    cout << "final total: " << total << endl;
    return 0;
}
```

| Operator | Equivalent to | Example (starting from x = 10) |
|---|---|---|
| += | x = x + value | x += 5 makes x 15 |
| -= | x = x - value | x -= 3 makes x 7 |
| *= | x = x * value | x *= 2 makes x 20 |
| /= | x = x / value | x /= 5 makes x 2 |
| %= | x = x % value | x %= 3 makes x 1 |

---

## 4. Chained Assignment: Right-to-Left Evaluation

Because assignment is an expression that produces the value it just assigned, as shown earlier, it is legal to chain several assignments together in a single statement, such as a = b = c = 5. This works, and evaluates strictly **right to left**: first c = 5 runs, producing 5, then b = 5 runs using that result, producing 5 again, and finally a = 5 runs the same way. All three variables end up holding 5.

![c equals 5 evaluating first, then b receiving the result of that assignment, then a receiving the result of that assignment, right to left](images/cpp-assignment-operators/1784627733752-220266839.png)

*Chained assignment evaluates right to left, the rightmost assignment happens first and its result feeds every assignment to its left.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int a, b, c;

    a = b = c = 5; // evaluates right to left: c = 5, then b = 5, then a = 5

    cout << "a: " << a << ", b: " << b << ", c: " << c << endl; // all 5

    return 0;
}
```

> **Fine for simple cases, best kept short**
>
> Chained assignment among a few plain variables of the same type, as shown above, is common and perfectly readable. Chaining across variables of very different types, or mixing it with compound assignment, is legal but reads far less clearly, and is generally best avoided in real code for that reason alone.

---

## 5. Compound Assignment and Implicit Narrowing Conversions

This is the genuine gotcha of this topic. Because a compound assignment such as intValue += someDouble is really shorthand for intValue = intValue + someDouble, and the result of that addition is a double (the same mixed-type promotion rule from the Arithmetic Operators topic), storing it back into an int variable triggers a **narrowing conversion**, the same category of implicit conversion covered in Module 2's Type Casting topic. The fractional part is silently dropped, with no compiler error and, depending on warning settings, sometimes no warning at all.

![A double value with a fractional part being compound assigned into an int variable, silently dropping the fraction with no warning](images/cpp-assignment-operators/1784627736285-838033999.png)

*Compound assignment can hide a narrowing conversion, a double result gets silently truncated the moment it is stored back into an int.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int total = 10;
    double bonus = 2.75;

    total += bonus; // total becomes 12, the 0.75 is silently dropped

    cout << "total: " << total << endl; // 12, not 12.75

    return 0;
}
```

> **The exact same rule as ordinary assignment**
>
> This is not a special danger unique to compound assignment, plain assignment of a double into an int truncates the same way. It is worth calling out here specifically because += and its relatives visually hide the conversion behind a single symbol, making it easier to miss than an explicit assignment would be.

---

## 6. Key Takeaways

- The plain **=** operator fully evaluates its right-hand side first, then stores that value into the left-hand variable.
- Assignment is itself an **expression** that produces the assigned value, which is exactly why writing = instead of == inside an if condition compiles but silently does the wrong thing.
- C++ provides five **compound assignment operators**, +=, -=, *=, /=, and %=, each a shorthand for updating a variable based on its own current value.
- **Chained assignment**, a = b = c = 5, evaluates strictly right to left, the rightmost assignment happens first and feeds every assignment to its left.
- Compound assignment can hide a **narrowing conversion**, assigning a double result into an int variable silently drops the fractional part, the same rule as ordinary assignment but easier to miss.
