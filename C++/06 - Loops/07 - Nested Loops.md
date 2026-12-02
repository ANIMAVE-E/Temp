# Nested Loops

*C++ › Loops*

Source: https://algorithmxlr8.io/languages/cpp/module-6-loops/cpp-nested-loops

A loop body can contain anything, including another loop. **Nesting** is how you work with anything two dimensional: a grid, a table, every pair of items in a collection.  
  
It is also where performance stops being a theoretical concern, because the total work is the product of the two counts rather than their sum.

---

## 1. The Inner Loop Runs Completely Each Time

For every single iteration of the outer loop, the inner loop runs from start to finish. The inner counter is reinitialised each time round, which is what makes the pattern work.

![The inner loop running through all its iterations for every single iteration of the outer loop](images/cpp-nested-loops/1785587863637-129476539.png)

*One outer step means one complete pass of the inner loop.*

```cpp
#include <iostream>
using namespace std;

int main() {
    for (int i = 1; i <= 3; i++) {
        for (int j = 1; j <= 3; j++) {
            cout << i << "x" << j << "=" << (i * j) << "  ";
        }
        cout << endl;
    }
    // 1x1=1  1x2=2  1x3=3
    // 2x1=2  2x2=4  2x3=6
    // 3x1=3  3x2=6  3x3=9

    return 0;
}
```

Note the `cout << endl` placed in the outer loop, after the inner loop closes. That is what produces one line per outer iteration.

---

## 2. Working Through a Grid

The classic application is a two dimensional array. The outer counter is conventionally the row and the inner one the column, which matches how the array is laid out in memory and how it reads on the page.

![The outer index selecting a row and the inner index selecting a column so every cell is visited exactly once](images/cpp-nested-loops/1785587863639-867405728.png)

*Row outside, column inside, and every cell is reached once.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int grid[3][4] = {
        {1, 2, 3, 4},
        {5, 6, 7, 8},
        {9, 10, 11, 12}
    };

    int total = 0;
    for (int row = 0; row < 3; row++) {
        for (int col = 0; col < 4; col++) {
            cout << grid[row][col] << "\t";
            total += grid[row][col];
        }
        cout << endl;
    }
    cout << "Total: " << total << endl;

    return 0;
}
```

Iterating rows in the outer loop is also faster than the other way round, because a two dimensional array stores each row contiguously and that order matches how the CPU cache loads memory.

---

## 3. The Cost Multiplies

Two nested loops of `n` and `m` iterations perform `n × m` passes of the inner body. That growth is why an algorithm that looks harmless on ten items becomes unusable on ten thousand.

![Two loop counts multiplying rather than adding, so a thousand by a thousand becomes a million iterations](images/cpp-nested-loops/1785587863638-372325664.png)

*The counts multiply, which is what turns a fast program into a slow one.*

| Outer | Inner | Total iterations |
|---|---|---|
| 10 | 10 | 100 |
| 100 | 100 | 10,000 |
| 1,000 | 1,000 | 1,000,000 |
| 10,000 | 10,000 | 100,000,000 |

> **This is where big O notation starts to matter**
>
> Two nested loops over the same collection is O(n squared). It is fine for small inputs and it is the single most common reason a working program becomes unusably slow when the data grows.

---

## 4. Give the Counters Different Names

Reusing the same name for both counters is a real bug. If the inner loop is in a separate function without its own declaration, or if the counter is declared outside both loops, the inner loop overwrites the outer one's value and the outer loop misbehaves in ways that are hard to spot.

![One counter name shared by both loops, with the inner loop overwriting the outer counter and breaking the outer loop](images/cpp-nested-loops/1785587863639-215473141.png)

*Declaring each counter in its own loop header makes this impossible.*

```cpp
#include <iostream>
using namespace std;

int main() {
    // safe, each i is scoped to its own loop
    for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
            cout << i << j << " ";
        }
    }
    cout << endl;

    // dangerous, one shared counter
    int k;
    for (k = 0; k < 3; k++) {
        for (k = 0; k < 3; k++) { }   // outer counter destroyed
    }

    return 0;
}
```

Declaring the counter in each loop header, which is the default habit, removes this problem entirely. Descriptive names such as `row` and `col` help further.

---

## 5. Move Work Out of the Inner Loop

Anything inside the inner loop happens `n × m` times. If a calculation does not depend on the inner counter, moving it into the outer loop drops it to `n` times, which on a large grid is a very large saving for a very small change.

![A computation that does not depend on the inner index moved out of the inner loop so it runs far fewer times](images/cpp-nested-loops/1785587863639-554757285.png)

*If it does not use the inner index, it does not belong in the inner loop.*

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    vector<vector<int>> grid(1000, vector<int>(1000, 1));

    // rowSize computed a million times
    for (size_t r = 0; r < grid.size(); r++) {
        for (size_t c = 0; c < grid[r].size(); c++) {
            size_t rowSize = grid[r].size();
            (void)rowSize;
        }
    }

    // computed a thousand times
    for (size_t r = 0; r < grid.size(); r++) {
        size_t rowSize = grid[r].size();
        for (size_t c = 0; c < rowSize; c++) {
            // work
        }
    }

    return 0;
}
```

---

## 6. Key Takeaways

- In **nested loops**, the inner loop runs completely for every single iteration of the outer loop.
- The standard application is a **grid**, with the row in the outer loop and the column in the inner one, which also suits how memory is laid out.
- The costs **multiply**, so two loops of a thousand iterations is a million passes. This is where algorithmic complexity starts to matter.
- Give each loop **its own counter**, declared in its own header, or the inner loop can destroy the outer one's state.
- Move any work that does not depend on the inner counter **out of the inner loop**.

---
