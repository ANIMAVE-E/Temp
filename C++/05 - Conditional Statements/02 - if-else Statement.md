# if-else Statement

*C++ › Conditional Statements*

Source: https://algorithmxlr8.io/languages/cpp/module-5-conditional-statements/cpp-if-else-statement

A plain `if` gives you one optional block: it either runs or nothing happens. Adding **else** gives you two blocks and a guarantee that *exactly one* of them runs.  
  
That guarantee is the real difference. It changes the statement from something that may do nothing into something that always produces one of two outcomes, which is what you need whenever a value has to be set on both paths.

---

## 1. Two Blocks, One Runs

The `else` block runs whenever the condition is `false`. There is no condition on the `else` itself, it is simply everything the `if` did not cover, which is why the two branches together are exhaustive.

![A condition splitting into an if block and an else block, with exactly one of the two always running](images/cpp-if-else-statement/1785587443369-429978035.png)

*There is no path through this that runs neither block and no path that runs both.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int score = 42;

    if (score >= 50) {
        cout << "Passed" << endl;
    } else {
        cout << "Failed" << endl;
    }

    return 0;
}
```

---

## 2. Why the Guarantee Matters

With a bare `if`, a variable assigned only inside the block keeps whatever value it had before when the condition is false. With `if-else`, both paths assign, so the variable is always definitely set.

![A bare if running zero or one branch compared with an if else always running exactly one](images/cpp-if-else-statement/1785587443370-328897493.png)

*Exhaustiveness is what lets the compiler and the reader both know a value was set.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    int score = 42;

    // risky, result is left uninitialised when the condition is false
    string result;
    if (score >= 50) {
        result = "pass";
    }

    // safe, both paths assign
    string verdict;
    if (score >= 50) {
        verdict = "pass";
    } else {
        verdict = "fail";
    }

    cout << verdict << endl;
    return 0;
}
```

> **Uninitialised is worse than wrong**
>
> A local variable that is never assigned holds an unpredictable value in C++, and reading it is undefined behaviour. It often works during testing and fails somewhere else, which is why an exhaustive if-else is safer than a bare if plus an assumption.

---

## 3. Against the Ternary Operator

Module 3 covered the ternary operator, which also chooses between two things. The difference is that a ternary is an **expression** that produces a value, while `if-else` is a **statement** that runs code. When the entire purpose is picking one of two values, the ternary is shorter and clearer.

![An if else running statements compared with a ternary directly producing a value](images/cpp-if-else-statement/1785587443370-268375456.png)

*Use the one that matches what you are actually doing: running code or producing a value.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    int score = 42;

    // if-else, four lines to set one value
    string a;
    if (score >= 50) a = "pass"; else a = "fail";

    // ternary, says the same thing in one
    string b = (score >= 50) ? "pass" : "fail";

    // if-else is right when the branches do more than produce a value
    if (score >= 50) {
        cout << "Passed" << endl;
        recordResult(score);
    } else {
        cout << "Failed" << endl;
        scheduleRetake(score);
    }

    return 0;
}
```

---

## 4. Guard Clauses Instead of a Big else

When the `else` branch is short and the `if` branch contains all the real work, inverting the condition and returning early usually reads better. The main logic then sits at the left margin rather than indented inside a block.

![A guard clause returning early on the invalid case, leaving the main logic unindented below](images/cpp-if-else-statement/1785587443370-393440420.png)

*Handling the exceptional case first keeps the normal case flat and easy to follow.*

```cpp
#include <iostream>
#include <string>
using namespace std;

void process(const string& input) {
    // nested version
    if (!input.empty()) {
        if (input.size() < 100) {
            cout << "Processing " << input << endl;
        }
    }
}

void processBetter(const string& input) {
    if (input.empty()) return;
    if (input.size() >= 100) return;

    cout << "Processing " << input << endl;   // the real work, unindented
}
```

This becomes more valuable the more conditions there are. Four guard clauses stay readable where four levels of nesting do not.

---

## 5. The Dangling else

When an `if` is nested inside another `if` and there is only one `else`, the language binds that `else` to the **nearest unmatched if**. Without braces, that is frequently not the one the indentation suggests.

![An else binding to the nearest inner if rather than the outer one, with braces removing the ambiguity](images/cpp-if-else-statement/1785587443371-723710847.png)

*The compiler follows the rule, not the indentation, and braces make the two agree.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int a = 5, b = 20;

    // the else belongs to the inner if, despite the indentation
    if (a > 0)
        if (b > 100)
            cout << "big" << endl;
    else
        cout << "this runs when b <= 100, not when a <= 0" << endl;

    // unambiguous
    if (a > 0) {
        if (b > 100) {
            cout << "big" << endl;
        }
    } else {
        cout << "a is not positive" << endl;
    }

    return 0;
}
```

---

## 6. Key Takeaways

- **if-else** guarantees that exactly one of two blocks runs, unlike a bare `if` which may run nothing.
- That guarantee is what makes it safe for **assigning a value on every path**, avoiding uninitialised variables.
- Prefer the **ternary operator** when the whole point is producing one of two values, and `if-else` when the branches do real work.
- **Guard clauses** that return early keep the main logic unindented and scale better than nesting.
- An `else` binds to the **nearest unmatched if**, so nested conditionals need braces to mean what they look like.

---
