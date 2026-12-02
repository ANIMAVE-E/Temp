# else-if Ladder

*C++ › Conditional Statements*

Source: https://algorithmxlr8.io/languages/cpp/module-5-conditional-statements/cpp-else-if-ladder

`if-else` handles two outcomes. Real decisions frequently have more, and the **else-if ladder** is how C++ expresses a chain of mutually exclusive possibilities.  
  
There is no `elseif` keyword in C++. What looks like one is just an `else` whose body happens to be another `if`, and understanding that explains exactly how the chain behaves.

---

## 1. Conditions Tested in Order

Each condition is evaluated in turn until one is `true`. That branch runs, and every remaining condition is skipped without being evaluated at all. A final `else` with no condition catches everything that matched nothing.

![A chain of conditions tested one after another, with the first true one running its block and the rest being skipped](images/cpp-else-if-ladder/1785587443371-372329058.png)

*Each condition is only reached when every condition above it was false.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int score = 78;

    if (score >= 90) {
        cout << "Grade A" << endl;
    } else if (score >= 80) {
        cout << "Grade B" << endl;
    } else if (score >= 70) {
        cout << "Grade C" << endl;
    } else if (score >= 50) {
        cout << "Pass" << endl;
    } else {
        cout << "Fail" << endl;
    }

    return 0;
}
```

---

## 2. Only the First Match Runs

This is what makes the ladder work with simple conditions. The third branch does not need to say `score >= 70 && score < 80`, because it is only reached when the two conditions above it were already false. The exclusivity is built into the structure.

![Conditions evaluated in sequence with the first true one winning and all later ones skipped entirely](images/cpp-else-if-ladder/1785587443371-886234524.png)

*Reaching a branch already tells you every earlier condition failed.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int score = 95;

    // the ladder: only the first match runs
    if (score >= 90) cout << "A" << endl;
    else if (score >= 80) cout << "B" << endl;
    else if (score >= 70) cout << "C" << endl;
    // prints A only

    // separate ifs: every true condition runs
    if (score >= 90) cout << "A" << endl;
    if (score >= 80) cout << "B" << endl;
    if (score >= 70) cout << "C" << endl;
    // prints A, B and C

    return 0;
}
```

Replacing `else if` with separate `if` statements is a genuine bug that produces three lines of output where one was intended, and it is easy to introduce while editing.

---

## 3. Order Is Part of the Logic

Because the first match wins, the **order of the conditions is not arbitrary**. With overlapping ranges, putting the broadest condition first means every later branch becomes unreachable, and the compiler will not warn you.

![A broad condition placed first swallowing every case, compared with the narrowest condition first producing correct results](images/cpp-else-if-ladder/1785587443371-73376141.png)

*With overlapping conditions, the order alone decides whether the code is right.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int score = 95;

    // wrong: the first branch catches everything from 50 up
    if (score >= 50) cout << "Pass" << endl;
    else if (score >= 90) cout << "A" << endl;   // unreachable
    // prints Pass

    // correct: narrowest first
    if (score >= 90) cout << "A" << endl;
    else if (score >= 50) cout << "Pass" << endl;
    // prints A

    return 0;
}
```

> **Order from most specific to least**
>
> Whenever the conditions overlap, arrange them so the narrowest comes first. If they are genuinely mutually exclusive, such as testing equality against distinct values, the order does not affect correctness and may still affect speed.

---

## 4. Always Have a Final else

A ladder without a closing `else` can fall through every branch and do nothing at all. Sometimes that is intended. More often it means an input nobody thought about produces silence rather than a message, which is much harder to debug than a wrong answer.

![A ladder without a final else doing nothing when no condition matches, compared with a final else providing a guaranteed default](images/cpp-else-if-ladder/1785587443372-79964029.png)

*A default branch turns an unnoticed gap into a visible message.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int code = 7;

    if (code == 1) cout << "Start" << endl;
    else if (code == 2) cout << "Stop" << endl;
    else if (code == 3) cout << "Pause" << endl;
    else cout << "Unknown code: " << code << endl;   // catches everything else

    return 0;
}
```

---

## 5. When a switch Is Better

An else-if ladder is the right tool for **ranges** and for conditions that test different things. When every branch compares the *same* variable against a distinct constant, a `switch` says the same thing more clearly and can compile to a faster jump table.

![Range based and mixed conditions suiting an else if ladder while a single value with many cases suits a switch](images/cpp-else-if-ladder/1785587443372-799762105.png)

*The shape of the conditions tells you which construct fits.*

| Situation | Use |
|---|---|
| Ranges, such as score >= 90 | else-if ladder |
| Different variables tested per branch | else-if ladder |
| Compound conditions with && or \|\| | else-if ladder |
| One variable against many constants | switch |
| Strings or doubles compared for equality | else-if ladder, switch does not allow them |

---

## 6. Key Takeaways

- An **else-if ladder** is a chain of conditions where the first true one runs and the rest are never evaluated.
- Because reaching a branch means every earlier condition failed, each condition only needs to state **its own lower bound**.
- Replacing `else if` with separate `if` statements changes the meaning entirely, running every matching branch.
- With overlapping conditions the **order is part of the logic**, and putting the broadest first makes later branches unreachable.
- A **final else** catches unexpected input, and a `switch` is clearer when every branch tests one variable against a constant.

---
