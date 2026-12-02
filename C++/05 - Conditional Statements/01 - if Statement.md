# if Statement

*C++ › Conditional Statements*

Source: https://algorithmxlr8.io/languages/cpp/module-5-conditional-statements/cpp-if-statement

Every program up to this point has run straight through from top to bottom. The **if statement** is the first thing that changes that, letting a block of code run only when some condition holds.  
  
It builds directly on the relational and logical operators from Module 3. Those operators produce a `bool`, and `if` is what turns that `bool` into a decision about which code executes.

---

## 1. The Basic Form

An `if` takes a condition in parentheses and a statement or block after it. The condition is evaluated once, and the block runs only if the result is `true`. If it is `false`, the block is skipped entirely and execution continues after it.

![A condition being evaluated once, with the block running when true and being skipped when false, both paths continuing afterwards](images/cpp-if-statement/1785587442473-486477362.png)

*One evaluation, two paths, and both rejoin immediately after the block.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int score = 75;

    if (score >= 50) {
        cout << "Passed" << endl;
    }

    cout << "Done" << endl;   // always runs
    return 0;
}
```

Note that there is no semicolon after the closing brace. Writing `if (x) { }` followed by a semicolon is harmless here and becomes a real bug in other contexts, which section three covers.

---

## 2. Any Value Can Be a Condition

The condition does not have to be a `bool`. C++ converts whatever you give it, and the rule is simple: **zero is false and everything else is true**. That applies to integers, floating point values and pointers alike.

![An arbitrary expression converted to bool, with zero becoming false and every other value becoming true](images/cpp-if-statement/1785587442474-931577094.png)

*Zero is the only false value. Negative numbers are true, which surprises people.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int count = 5;
    if (count) {              // true, count is not zero
        cout << "There are items" << endl;
    }

    int zero = 0;
    if (zero) {               // false
        cout << "never printed" << endl;
    }

    int negative = -3;
    if (negative) {           // true, -3 is not zero
        cout << "negative is truthy" << endl;
    }

    return 0;
}
```

> **Convenient and easy to misread**
>
> Writing if (count) instead of if (count > 0) is idiomatic C++ and it means something different. A negative count passes the first test and fails the second, which is a real bug if the value can go below zero.

---

## 3. Braces Are Optional and You Should Use Them

If the body is a single statement, the braces can be omitted. Doing so is legal and it is the source of a well known class of bug, because adding a second line later does not extend the `if`. Only the first statement is conditional and the second always runs.

![An if without braces covering only the next statement, so a second line added later runs unconditionally](images/cpp-if-statement/1785587442474-365475274.png)

*Without braces, the if ends at the first semicolon, whatever the indentation suggests.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int score = 30;

    // looks like both lines are conditional, only the first is
    if (score >= 50)
        cout << "Passed" << endl;
        cout << "Well done" << endl;   // always runs

    // correct
    if (score >= 50) {
        cout << "Passed" << endl;
        cout << "Well done" << endl;
    }

    return 0;
}
```

The indentation in the first version is misleading, and the compiler does not care about indentation at all. Always writing braces removes the whole category of problem, which is why almost every style guide requires them.

---

## 4. Assignment Instead of Comparison

`=` assigns and `==` compares. Writing `if (x = 5)` is valid C++: it assigns 5 to `x`, and the value of an assignment expression is the value assigned, so the condition becomes 5, which is not zero, so it is always **true**.

![A single equals sign performing an assignment inside a condition and always evaluating to true, compared with a correct comparison](images/cpp-if-statement/1785587442474-346658697.png)

*One character apart, and one of them silently makes the condition constant.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int x = 10;

    if (x = 5) {              // assigns, always true, x is now 5
        cout << "always runs" << endl;
    }

    if (x == 5) {             // compares, this is what you meant
        cout << "x really is 5" << endl;
    }

    return 0;
}
```

> **Turn the warning on**
>
> Most compilers can catch this. Building with -Wall on GCC or Clang produces a warning about a suggested parenthesis around an assignment used as a truth value, and it is worth having on from the very first program you write.

---

## 5. Declaring a Variable in the Condition

Since C++17 an `if` can contain an initialiser before the condition, separated by a semicolon. The variable it declares exists only inside the `if` and its `else`, which keeps it out of the surrounding scope and stops it being used by accident later.

![A variable declared inside an if statement, visible within the if and its else and gone immediately afterwards](images/cpp-if-statement/1785587442474-99872483.png)

*The variable lives exactly as long as the decision that needs it.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string text = "hello world";

    if (size_t pos = text.find("world"); pos != string::npos) {
        cout << "Found at " << pos << endl;
    }
    // pos does not exist here

    return 0;
}
```

This connects back to the scope rules from Module 2. Narrowing a variable's scope to the smallest block that needs it is one of the most reliable ways to keep code easy to reason about.

---

## 6. Key Takeaways

- An **if statement** evaluates a condition once and runs its block only when the result is true.
- Any value works as a condition, because **zero converts to false and everything else to true**, including negative numbers.
- **Braces are optional and should always be written**, because without them only the first statement is conditional however the code is indented.
- `if (x = 5)` **assigns** rather than compares and is always true. Compiler warnings catch it.
- Since C++17 an **initialiser in the if** declares a variable scoped to the if and its else, keeping it out of the surrounding block.

---
