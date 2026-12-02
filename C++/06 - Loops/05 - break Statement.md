# break Statement

*C++ › Loops*

Source: https://algorithmxlr8.io/languages/cpp/module-6-loops/cpp-break-statement

A loop normally runs until its condition says stop. **break** is the escape hatch: it ends the loop immediately, from anywhere inside the body, without evaluating the condition again.  
  
You have already met it in the `switch` topic, where it stops fall-through. In a loop it does something related but distinct, and knowing which construct a given `break` applies to matters.

---

## 1. Leaving Immediately

When `break` executes, the loop ends there and then. The rest of the body is skipped, the update section of a `for` loop does not run, and execution continues at the first statement after the loop.

![A break inside a loop body ending the loop immediately without re-evaluating the condition](images/cpp-break-statement/1785587863391-608366684.png)

*Nothing else in the iteration runs, and the condition is never checked again.*

```cpp
#include <iostream>
using namespace std;

int main() {
    for (int i = 0; i < 10; i++) {
        if (i == 5) break;
        cout << i << " ";
    }
    cout << endl;      // 0 1 2 3 4

    return 0;
}
```

---

## 2. Stopping a Search Early

The most common use is searching. Once the item is found there is no reason to keep looking, and on a large collection the saving is real rather than theoretical.

![A scan through an array stopping as soon as a match is found rather than continuing to the end](images/cpp-break-statement/1785587863392-969489372.png)

*Finding the answer and continuing to search is wasted work.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int arr[] = {4, 8, 15, 16, 23, 42};
    int target = 15;
    int foundAt = -1;

    for (int i = 0; i < 6; i++) {
        if (arr[i] == target) {
            foundAt = i;
            break;
        }
    }

    if (foundAt >= 0) cout << "Found at index " << foundAt << endl;
    else              cout << "Not found" << endl;

    return 0;
}
```

Note that `foundAt` is declared before the loop. The counter `i` does not exist afterwards, so the result has to be stored somewhere that outlives the loop.

---

## 3. It Only Leaves One Level

A `break` in a nested loop exits the **innermost** loop containing it. The outer loop carries on to its next iteration, which frequently surprises people expecting it to leave the whole structure.

![A break inside an inner loop leaving only that loop while the outer loop continues to its next iteration](images/cpp-break-statement/1785587863393-833354320.png)

*One level only. There is no labelled break in C++.*

```cpp
#include <iostream>
using namespace std;

int main() {
    for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
            if (j == 1) break;        // leaves the inner loop only
            cout << i << j << " ";
        }
    }
    cout << endl;      // 00 10 20

    return 0;
}
```

---

## 4. Escaping Nested Loops

Since C++ has no labelled break, leaving several levels at once takes one of three approaches. Extracting the loops into a function and using `return` is usually the cleanest, because it also gives the block a name.

![A flag variable, an extracted function with a return, and a goto as the three ways to leave nested loops](images/cpp-break-statement/1785587863393-546284419.png)

*Three options, and extracting a function is almost always the most readable.*

```cpp
#include <iostream>
using namespace std;

// cleanest: extract and return
pair<int,int> findValue(int grid[3][3], int target) {
    for (int i = 0; i < 3; i++)
        for (int j = 0; j < 3; j++)
            if (grid[i][j] == target) return {i, j};
    return {-1, -1};
}

int main() {
    int grid[3][3] = {{1,2,3},{4,5,6},{7,8,9}};

    // flag approach
    bool found = false;
    for (int i = 0; i < 3 && !found; i++) {
        for (int j = 0; j < 3; j++) {
            if (grid[i][j] == 5) { found = true; break; }
        }
    }

    auto [r, c] = findValue(grid, 5);
    cout << r << "," << c << endl;
    return 0;
}
```

> **goto is legal and occasionally defensible**
>
> A goto jumping forward to a label just after the loops does work and is the one place experienced C++ programmers sometimes accept it. Extracting a function achieves the same thing and gives the code a name, so try that first.

---

## 5. break in a switch Inside a Loop

A `break` applies to the **nearest enclosing loop or switch**. Inside a `switch` that sits within a loop, it ends the switch and the loop continues, which is not always what the code appears to say.

![A break binding to the nearest enclosing construct, ending a switch rather than the loop that contains it](images/cpp-break-statement/1785587863393-525804719.png)

*The nearest enclosing construct wins, and inside a switch that is the switch.*

```cpp
#include <iostream>
using namespace std;

int main() {
    while (true) {
        int cmd;
        cin >> cmd;

        switch (cmd) {
            case 1:
                cout << "Adding" << endl;
                break;              // leaves the switch, loop continues
            case 0:
                cout << "Quitting" << endl;
                return 0;            // leaves the whole function
        }
    }
}
```

Using `return`, or setting a flag that the loop condition tests, is how you actually leave the loop from inside a `switch`.

---

## 6. Key Takeaways

- **break** ends the enclosing loop immediately, skipping the rest of the body and the update section.
- The most common use is **stopping a search** once the item has been found.
- It leaves **only one level**. In nested loops the outer loop continues.
- C++ has no labelled break, so escaping nested loops means a **flag**, an **extracted function with return**, or a `goto`.
- Inside a `switch`, `break` leaves the **switch rather than the loop**, which is a genuinely easy mistake to read past.

---
