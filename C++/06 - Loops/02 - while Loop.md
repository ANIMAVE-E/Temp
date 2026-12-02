# while Loop

*C++ › Loops*

Source: https://algorithmxlr8.io/languages/cpp/module-6-loops/cpp-while-loop

A `for` loop suits repetition where you know in advance how many times to go round. A **while loop** suits the case where you do not: keep going as long as some condition holds, however many iterations that turns out to be.  
  
It is the simpler of the two constructs, with just a condition and a body, and that simplicity means the responsibility for making progress falls entirely on you.

---

## 1. Test, Then Run

The condition is evaluated before every iteration. If it is `true`, the body runs and control returns to the condition. If it is `false`, the loop ends and execution continues after it.

![A condition tested before each iteration, running the body when true and exiting when false](images/cpp-while-loop/1785587862578-885646962.png)

*The condition is always checked first, which is what distinguishes this from do-while.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int count = 0;

    while (count < 5) {
        cout << count << " ";
        count++;
    }
    cout << endl;    // 0 1 2 3 4

    return 0;
}
```

This particular example is better written as a `for` loop, because the count is known. It is shown here only to make the mechanics clear.

---

## 2. It Can Run Zero Times

Because the condition is checked before the first iteration, a `while` loop whose condition starts out false never executes its body at all. That is usually exactly the behaviour you want when processing a collection that might be empty.

![A condition that is false at the start causing the body to be skipped entirely](images/cpp-while-loop/1785587862578-420935753.png)

*Zero iterations is a normal, correct outcome rather than an edge case.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int remaining = 0;

    while (remaining > 0) {
        cout << "processing" << endl;   // never runs
        remaining--;
    }

    cout << "finished" << endl;
    return 0;
}
```

---

## 3. When to Use while Rather Than for

The distinction is about whether the number of iterations is known before the loop starts. Reading until end of input, searching until something is found, or looping until a user quits are all unknown counts, and those are `while` loops.

![A known iteration count suiting a for loop and an unknown count suiting a while loop](images/cpp-while-loop/1785587862578-867114702.png)

*Ask whether you can state the number of iterations before starting.*

| Situation | Loop |
|---|---|
| Iterate over an array of known size | for |
| Repeat a fixed number of times | for |
| Read until input runs out | while |
| Keep asking until the answer is valid | do-while |
| Process a queue until it is empty | while |

---

## 4. Reading Until Input Ends

The most idiomatic use of `while` in C++ is reading from a stream. Because `cin >> value` returns the stream, and a stream converts to `true` only while it is in a good state, the whole read and test fits naturally into the condition.

![A read attempt used directly as the loop condition, processing each successful read and stopping when a read fails](images/cpp-while-loop/1785587862579-236280836.png)

*Read and test in one expression, which is why this pattern is everywhere in C++.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int value;
    int total = 0;
    int count = 0;

    while (cin >> value) {        // stops at end of input or a bad value
        total += value;
        count++;
    }

    if (count > 0) {
        cout << "Average: " << (double)total / count << endl;
    }

    return 0;
}
```

Writing `while (!cin.eof())` instead is a classic mistake. The end of file flag is only set *after* a read fails, so that version processes the last value twice.

---

## 5. Infinite Loops

A `while` loop only ends when something in the body changes the condition. Forgetting to update the variable the condition depends on produces a loop that never terminates, and unlike a `for` loop there is no update section to remind you.

![A loop body that never changes the condition, leaving it permanently true and the loop running forever](images/cpp-while-loop/1785587862578-684997690.png)

*Nothing in the language guarantees progress. The body has to make it happen.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int i = 0;

    // infinite, i is never changed
    // while (i < 5) {
    //     cout << i << endl;
    // }

    // correct
    while (i < 5) {
        cout << i << endl;
        i++;
    }

    // deliberate infinite loop, exits via break
    while (true) {
        int cmd;
        cin >> cmd;
        if (cmd == 0) break;
    }

    return 0;
}
```

> **Check the condition variable before you finish writing**
>
> Every while loop should have an obvious answer to the question of what changes the condition. If you cannot point at the line that does it, the loop is infinite.

---

## 6. Key Takeaways

- A **while loop** tests its condition before every iteration and runs the body as long as it is true.
- It can run **zero times**, which is the correct behaviour when there is nothing to process.
- Use `while` when the **number of iterations is unknown** in advance and `for` when it is known.
- `while (cin >> value)` is the idiomatic read loop, because the extraction returns the stream and the stream converts to a bool.
- Nothing guarantees progress. The **body must change the condition**, or the loop never ends.

---
