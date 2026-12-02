# Logical Operators

*C++ › Operators*

Source: https://algorithmxlr8.io/languages/cpp/module-3-operators/cpp-logical-operators

The previous topic covered **relational operators**, which each compare exactly two values and produce a single bool. **Logical operators** take that a step further: they combine or invert bool expressions themselves, letting a single condition express something like "the age is at least 18 **and** the form has been signed", rather than testing only one fact at a time.  
  
C++ provides three logical operators, &&, ||, and !, and one behavior of the first two, called short-circuit evaluation, is genuinely important to understand correctly, not just as a performance detail but as something real code actively depends on for safety.

---

## 1. The Three Logical Operators

**&&** (logical AND) produces true only when **both** of its operands are true. **||** (logical OR) produces true when **at least one** of its operands is true. **!** (logical NOT) is the only one of the three that takes a single operand, and it simply flips a true into a false or a false into a true.  
  
All three operators expect operands that can be evaluated as bool, and any nonzero numeric value or non-null pointer is treated as true, while zero or a null pointer is treated as false, a convention carried over directly from C.

![The three logical operators, AND combining two bool expressions, OR combining two bool expressions, and NOT flipping a single bool expression](images/cpp-logical-operators/1784627646275-493788157.png)

*AND and OR each combine two conditions, NOT inverts a single condition on its own.*

```cpp
#include <iostream>
using namespace std;

int main() {
    bool hasLicense = true;
    bool isOldEnough = true;

    cout << boolalpha;
    cout << "AND: "  << (hasLicense && isOldEnough) << endl; // true
    cout << "OR: "   << (hasLicense || isOldEnough) << endl; // true
    cout << "NOT: "  << (!hasLicense) << endl;               // false

    return 0;
}
```

| Operator | Meaning | True when |
|---|---|---|
| && | Logical AND | Both operands are true |
| \|\| | Logical OR | At least one operand is true |
| ! | Logical NOT | The single operand is false |

---

## 2. Logical AND: Every Condition Must Hold

&& is the natural choice whenever every one of several conditions must be satisfied at once. It reads left to right just like ordinary English "and", and evaluates to true only when nothing on either side is false.

```cpp
#include <iostream>
using namespace std;

int main() {
    int age = 20;
    bool hasTicket = true;

    if (age >= 18 && hasTicket) {
        cout << "Entry allowed" << endl;
    } else {
        cout << "Entry denied" << endl;
    }

    return 0;
}
```

---

## 3. Logical OR: Any One Condition Is Enough

|| fits situations where satisfying **any single one** of several conditions is enough, such as accepting a discount if a customer is either a student or a senior citizen. It only produces false when every operand on both sides is false.

```cpp
#include <iostream>
using namespace std;

int main() {
    bool isStudent = false;
    bool isSenior = true;

    if (isStudent || isSenior) {
        cout << "Discount applies" << endl;
    } else {
        cout << "No discount" << endl;
    }

    return 0;
}
```

![A true bool value being flipped by the NOT operator into a false result](images/cpp-logical-operators/1784627653453-198734213.png)

*The NOT operator is the only logical operator that works on a single operand, simply inverting it.*

```cpp
#include <iostream>
using namespace std;

int main() {
    bool isRaining = true;
    cout << boolalpha << "Not raining: " << (!isRaining) << endl; // false
    return 0;
}
```

---

## 4. Short-Circuit Evaluation

Both && and || in C++ are **short-circuiting**: the right-hand operand is not even evaluated once the overall result is already guaranteed by the left-hand operand alone. For &&, if the left side is false, the whole expression must be false no matter what the right side is, so the right side is skipped entirely. For ||, if the left side is true, the whole expression must be true, so the right side is again skipped entirely.  
  
This is not just an optimization detail, it is a guaranteed part of the C++ language rules, and, as the next section shows, real code deliberately relies on it for correctness, not just speed.

![A false left side of an AND expression causing the right side to be skipped entirely, with the overall result already false](images/cpp-logical-operators/1784627648311-70850943.png)

*Short circuiting means the second operand of AND is never evaluated once the first operand alone already decides the outcome.*

![A true left side of an OR expression causing the right side to be skipped entirely, with the overall result already true](images/cpp-logical-operators/1784627649952-292833346.png)

*The same short circuiting applies to OR in the opposite direction, a true first operand skips evaluating the second entirely.*

```cpp
#include <iostream>
using namespace std;

bool logCall(bool value, const char* label) {
    cout << label << " was evaluated" << endl;
    return value;
}

int main() {
    cout << "Testing AND short circuit:" << endl;
    bool result1 = logCall(false, "left") && logCall(true, "right");
    // Only "left" prints, "right" is never called, its side effect never happens

    cout << "Testing OR short circuit:" << endl;
    bool result2 = logCall(true, "left") || logCall(false, "right");
    // Only "left" prints again, "right" is skipped this time too

    return 0;
}
```

---

## 5. Why Short-Circuiting Matters: Guarding a Null Pointer

Here is the single most practically important reason short-circuit evaluation is not just a curiosity. C++ lets a variable hold a **pointer**, covered in full starting in a dedicated Pointers module later in this course, and a pointer that does not currently point at valid memory is called **null**. Attempting to dereference, or "follow", a null pointer is undefined behavior and crashes most real programs.  
  
Short-circuit evaluation lets a single && expression check that a pointer is not null **and** safely use it, all in one line, because the second half is never even evaluated when the first half already proves the pointer is null. This exact pattern appears constantly in real, professional C++ code, well before pointers themselves are formally introduced.

![Checking whether a pointer is null first, skipping a dereference entirely when it is null, and only dereferencing when it is confirmed safe](images/cpp-logical-operators/1784627651833-64016138.png)

*Short circuit AND is what makes it safe to check a pointer for null and dereference it in a single guarded condition.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int value = 42;
    int* ptr = &value;   // a pointer holding the address of value
    int* nullPtr = nullptr; // an empty pointer, covered fully in the Pointers module

    // Safe: ptr is checked for non-null first, dereference only runs if that holds
    if (ptr != nullptr && *ptr > 0) {
        cout << "Safe access, value is: " << *ptr << endl;
    }

    // Also safe: nullPtr is false, so short circuiting skips *nullPtr entirely,
    // which would otherwise be undefined behavior and likely crash the program
    if (nullPtr != nullptr && *nullPtr > 0) {
        cout << "This line never runs" << endl;
    } else {
        cout << "Null pointer safely avoided" << endl;
    }

    return 0;
}
```

> **A real, load-bearing safety pattern**
>
> Writing the null check first and relying on short circuit AND to skip an unsafe dereference is not a stylistic preference, it is a genuine safety mechanism used throughout real C++ code. Reversing the order, checking *ptr before ptr != nullptr, removes that protection entirely and can crash the program the moment ptr happens to be null.

---

## 6. Key Takeaways

- C++ has three **logical operators**, && (AND), || (OR), and ! (NOT), the first two combine bool expressions and the last inverts a single one.
- && is true only when **both** operands are true, || is true when **at least one** operand is true.
- Both && and || are **short-circuiting**, the right operand is skipped entirely once the left operand alone already decides the result.
- Short-circuit evaluation is genuinely relied on for safety, most notably checking a pointer is not null before dereferencing it in the same condition, a pattern this course revisits in the Pointers module.
- Reversing the order of a guarded condition, testing an unsafe operation before the check that protects it, removes the safety short-circuiting provides.
