# continue Statement

*C++ › Loops*

Source: https://algorithmxlr8.io/languages/cpp/module-6-loops/cpp-continue-statement

`break` ends a loop entirely. **continue** is its milder counterpart: it abandons the current iteration and moves straight to the next one, leaving the loop itself running.  
  
It is the tool for filtering inside a loop, and it lets you skip unwanted items without wrapping the whole body in an `if`.

---

## 1. Skip the Rest of This Iteration

When `continue` executes, everything after it in the body is skipped. Control moves to the loop's next step, which for a `for` loop means the update section and then the condition, and for a `while` loop means the condition directly.

![A continue skipping the remainder of the current iteration and moving straight to the next one](images/cpp-continue-statement/1785587863393-196058184.png)

*The iteration is abandoned. The loop is not.*

```cpp
#include <iostream>
using namespace std;

int main() {
    for (int i = 0; i < 10; i++) {
        if (i % 2 != 0) continue;    // skip odd numbers
        cout << i << " ";
    }
    cout << endl;      // 0 2 4 6 8

    return 0;
}
```

---

## 2. Against break

The two are easy to mix up and the difference is straightforward. `continue` means skip this one, `break` means stop altogether.

![continue skipping one iteration and carrying on compared with break ending the loop entirely](images/cpp-continue-statement/1785587863394-227121057.png)

*One abandons an iteration, the other abandons the loop.*

```cpp
#include <iostream>
using namespace std;

int main() {
    for (int i = 0; i < 5; i++) {
        if (i == 2) continue;
        cout << i << " ";
    }
    cout << endl;      // 0 1 3 4

    for (int i = 0; i < 5; i++) {
        if (i == 2) break;
        cout << i << " ";
    }
    cout << endl;      // 0 1

    return 0;
}
```

---

## 3. It Flattens the Body

The real value of `continue` is structural. Filtering with a guard at the top keeps the actual work of the loop at the left margin, rather than nested inside an `if` that grows deeper with every condition.

![Skip conditions handled at the top of the body with a continue, leaving the real work unindented below](images/cpp-continue-statement/1785587863394-662737802.png)

*Each skip condition stands alone, and the work is not buried inside them.*

```cpp
#include <iostream>
#include <vector>
#include <string>
using namespace std;

int main() {
    vector<string> lines = {"# comment", "", "data=1", "# another", "data=2"};

    // nested
    for (const auto& line : lines) {
        if (!line.empty()) {
            if (line[0] != '#') {
                cout << line << endl;
            }
        }
    }

    // flat, using continue
    for (const auto& line : lines) {
        if (line.empty()) continue;
        if (line[0] == '#') continue;
        cout << line << endl;
    }

    return 0;
}
```

With two conditions the difference is modest. With five it is the difference between readable code and a pyramid, and it is the same principle as the guard clauses from Module 5.

---

## 4. The while Loop Trap

In a `while` loop, `continue` jumps straight to the condition. If the statement that advances the counter sits *after* the `continue`, it is skipped, the condition never changes, and the loop runs forever.

![A continue in a while loop skipping the counter update and leaving the condition unchanged, causing an infinite loop](images/cpp-continue-statement/1785587863395-729824920.png)

*The counter update is part of the body, and continue skips the rest of the body.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int i = 0;

    // infinite: when i is 2 the increment is skipped
    // while (i < 5) {
    //     if (i == 2) continue;
    //     cout << i << " ";
    //     i++;
    // }

    // correct: increment before any continue
    while (i < 5) {
        int current = i;
        i++;
        if (current == 2) continue;
        cout << current << " ";
    }
    cout << endl;

    return 0;
}
```

> **A common way to hang a program**
>
> This loop compiles cleanly and produces no output at all, because it never gets past the skipped iteration. In a while loop, always advance the condition variable before any continue can be reached.

---

## 5. for Loops Are Safe

A `for` loop does not have this problem. `continue` jumps to the **update section**, which still runs, so the loop always makes progress. This is one of several good reasons to prefer `for` whenever the iteration is counted.

![A continue in a for loop still running the update section so the loop always progresses](images/cpp-continue-statement/1785587863395-459337998.png)

*The update is part of the loop header, not the body, so continue cannot skip it.*

```cpp
#include <iostream>
using namespace std;

int main() {
    for (int i = 0; i < 5; i++) {
        if (i == 2) continue;    // i++ still runs
        cout << i << " ";
    }
    cout << endl;      // 0 1 3 4

    return 0;
}
```

---

## 6. Key Takeaways

- **continue** abandons the current iteration and moves to the next, leaving the loop itself running.
- `continue` means skip this one, `break` means stop entirely.
- Using it as a **filter at the top of the body** keeps the real work unindented and scales far better than nesting.
- In a **while loop** it skips the counter update if that comes afterwards, producing an infinite loop.
- In a **for loop** the update section still runs, so the loop always progresses.

---
