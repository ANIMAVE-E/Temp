# Increment and Decrement Operators

*C++ › Operators*

Source: https://algorithmxlr8.io/languages/cpp/module-3-operators/cpp-increment-and-decrement-operators

The previous topic covered bitwise operators, which work on the raw bits inside an integer. This topic returns to something far more commonly used day to day: **increment** (++) and **decrement** (--), the two operators C++ provides purely as shorthand for adding or subtracting exactly 1 from a variable.  
  
They look almost too simple to need a whole topic, but each one actually comes in **two distinct forms**, prefix and postfix, and the difference between those two forms is a genuine, visible part of C++'s behavior, not a stylistic detail, along with one honest, important pitfall involving using a variable more than once in the same expression.

---

## 1. What Increment and Decrement Do

**++** adds exactly 1 to its operand, and **--** subtracts exactly 1. count++ means the same thing, in terms of the final stored value, as count = count + 1, and count-- means the same as subtracting 1 from count. Both operators only apply to a variable, never to a plain literal value or the result of another expression, since incrementing something requires a place to store the updated value back into.

![Increment and decrement operators, each existing in a prefix form and a postfix form](images/cpp-increment-and-decrement-operators/1784627930900-411047659.png)

*Both increment and decrement come in two forms, prefix and postfix, which behave differently even though both change the variable by 1.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int count = 5;

    count++; // count becomes 6
    cout << "after increment: " << count << endl;

    count--; // count becomes 5 again
    cout << "after decrement: " << count << endl;

    return 0;
}
```

---

## 2. Prefix Form: Increment Then Return

In the **prefix** form, ++count, the variable is incremented **first**, and the expression ++count itself then evaluates to that new, already updated value. If count starts at 5, the expression ++count both changes count to 6 and evaluates to 6 as its own result, in that order.

![Prefix increment incrementing the variable first, then returning the new, already updated value as the result of the expression](images/cpp-increment-and-decrement-operators/1784627932893-160855290.png)

*Prefix increment changes the variable before the expression produces its result, so the result is always the new value.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int count = 5;
    int result = ++count; // count becomes 6 first, then result is set to 6

    cout << "count: " << count << endl;   // 6
    cout << "result: " << result << endl; // 6, the new value

    return 0;
}
```

---

## 3. Postfix Form: Return Original Then Increment

In the **postfix** form, count++, the expression instead evaluates to the variable's **original** value, before any change, and only afterward does the variable actually get incremented. If count starts at 5, the expression count++ evaluates to 5, the original value, and only after that has been used does count become 6 behind the scenes.  
  
This is the single most important, genuinely visible difference between the two forms: prefix hands back the **new** value, postfix hands back the **old** value, even though both leave the variable itself one higher afterward.

![Postfix increment saving and returning the original value first, then incrementing the variable afterward](images/cpp-increment-and-decrement-operators/1784627934625-358707560.png)

*Postfix increment produces the original value as its result, and only changes the variable afterward, behind the scenes.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int count = 5;
    int result = count++; // result is set to 5 first, then count becomes 6

    cout << "count: " << count << endl;   // 6
    cout << "result: " << result << endl; // 5, the original value

    return 0;
}
```

| Form | Syntax | Expression evaluates to | Variable after |
|---|---|---|---|
| Prefix | ++count | The new, incremented value | Incremented |
| Postfix | count++ | The original, pre-increment value | Incremented |

---

## 4. Seeing the Difference Clearly: An Array Index

The clearest place to actually **see** the difference between prefix and postfix is an expression that both reads a variable's value and increments it in the same line, such as using it directly as an array index. This makes the abstract difference concrete: postfix uses the array position exactly where the programmer is standing before moving on, while prefix moves to the next position first and only then reads from there.

![An array being indexed with postfix i plus plus, using the original value of i as the index and only incrementing i afterward, ready for the next access](images/cpp-increment-and-decrement-operators/1784627936218-753257477.png)

*Using postfix increment as an array index accesses the current position first, then advances the index for next time.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int values[5] = {10, 20, 30, 40, 50};
    int i = 0;

    cout << "postfix: " << values[i++] << endl; // reads values[0], which is 10, i becomes 1
    cout << "i is now: " << i << endl;           // 1

    int j = 0;
    cout << "prefix: " << values[++j] << endl;   // j becomes 1 first, then reads values[1], which is 20
    cout << "j is now: " << j << endl;           // 1

    return 0;
}
```

> **Why postfix is the common choice in ordinary loops**
>
> A typical for loop like for (int i = 0; i < size; i++) almost always uses postfix by convention, since the returned value of i++ is discarded entirely there, only the side effect of incrementing matters. In that specific situation, prefix and postfix produce identical observable behavior, and either is safe to use, postfix simply remains the long standing convention.

---

## 5. A Genuine Gotcha: Multiple Unsequenced Increments

Here is an honest, important pitfall. Writing an expression like i++ + i++, where the **same variable** is modified more than once without a defined order between those modifications, is **undefined behavior** in C++. The language standard does not guarantee what order the two increments happen in relative to when each side's value gets read, so different compilers, or even the same compiler with different optimization settings, are permitted to produce different, inconsistent results.  
  
This is a real, well known C++ pitfall, not a rare edge case invented for a textbook, code that looks clever by packing multiple increments of the same variable into one expression is a genuine bug waiting to surface, often invisibly, until a different compiler or build setting is used.

![The expression i plus plus plus i plus plus containing two unsequenced modifications of the same variable, resulting in undefined behavior](images/cpp-increment-and-decrement-operators/1784627938045-612135533.png)

*Modifying the same variable more than once in a single expression without a defined sequence between the modifications is undefined behavior, a genuine C++ pitfall to avoid.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int i = 1;

    // int result = i++ + i++; // undefined behavior, avoid writing this,
    // different compilers may legally produce different answers here

    // The safe, equivalent way to express the same intent, one step at a time:
    int a = i++; // a = 1, i becomes 2
    int b = i++; // b = 2, i becomes 3
    int result = a + b; // 3, and always exactly 3, on every compiler

    cout << "result: " << result << endl;
    cout << "i: " << i << endl;

    return 0;
}
```

> **The fix is always to split it across separate statements**
>
> Whenever a variable needs to be incremented more than once as part of computing a larger result, the reliable fix is exactly what the code above shows, split the increments into separate, clearly sequenced statements first, and only then combine the resulting values. This removes any ambiguity about ordering entirely.

---

## 6. Key Takeaways

- **++** and **--** add or subtract exactly 1 from a variable, and each exists in a **prefix** form and a **postfix** form.
- **Prefix** (++count) increments the variable first and returns the new, updated value as the expression's result.
- **Postfix** (count++) returns the variable's original value first, and only increments it afterward.
- The difference is clearest in an expression that both reads and increments a variable in the same line, such as using it as an array index while advancing it for the next access.
- Modifying the **same variable more than once** in a single expression without a defined sequence between the modifications, such as i++ + i++, is genuine **undefined behavior** and should always be split across separate statements instead.
