# Multi-Dimensional Arrays

*C++ › Arrays*

Source: https://algorithmxlr8.io/languages/cpp/module-8-arrays/cpp-multi-dimensional-arrays

A one dimensional array is a row. A **two dimensional array** is a grid, and C++ builds it as an array whose elements are themselves arrays.  
  
That construction explains everything about how it behaves: how it sits in memory, why one loop order is faster than the other, and why passing one to a function needs the column count.

---

## 1. An Array of Arrays

Two sets of brackets in the declaration give you rows and columns. Indexing uses the same two brackets, conventionally row first.

![A two dimensional array declared as three rows of four columns](images/cpp-multi-dimensional-arrays/1785588603509-557951259.png)

*Three rows, each of which is itself an array of four ints.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int grid[3][4] = {
        {1,  2,  3,  4},
        {5,  6,  7,  8},
        {9, 10, 11, 12}
    };

    cout << grid[1][2] << endl;   // 7
    grid[0][0] = 99;

    for (int r = 0; r < 3; r++) {
        for (int c = 0; c < 4; c++) cout << grid[r][c] << "\t";
        cout << endl;
    }

    return 0;
}
```

---

## 2. It Is Flat in Memory

Despite looking like a grid, a two dimensional array is one contiguous block. C++ uses **row major order**, meaning the whole of row 0 comes first, then the whole of row 1, and so on.

![Row major layout placing each complete row one after another in a single flat block of memory](images/cpp-multi-dimensional-arrays/1785588603509-234021720.png)

*The grid is a picture in your head. In memory it is one straight line.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int grid[2][3] = {{1,2,3},{4,5,6}};

    int* flat = &grid[0][0];
    for (int i = 0; i < 6; i++) cout << flat[i] << " ";
    cout << endl;      // 1 2 3 4 5 6

    cout << sizeof(grid) << endl;      // 24 bytes, six ints
    cout << sizeof(grid[0]) << endl;   // 12 bytes, one row

    return 0;
}
```

---

## 3. Loop Order Affects Speed

Because the layout is row major, iterating rows in the outer loop walks memory sequentially. Iterating columns in the outer loop jumps a whole row's width on every step, which defeats the CPU cache and can be several times slower on a large grid.

![Row then column iteration walking memory sequentially while column then row jumps around and misses the cache](images/cpp-multi-dimensional-arrays/1785588603510-644869573.png)

*Same elements, same count, very different memory access pattern.*

```cpp
#include <iostream>
using namespace std;

int main() {
    static int grid[2000][2000];

    // fast: sequential in memory
    for (int r = 0; r < 2000; r++)
        for (int c = 0; c < 2000; c++)
            grid[r][c] = r + c;

    // slow: jumps 8000 bytes each step
    for (int c = 0; c < 2000; c++)
        for (int r = 0; r < 2000; r++)
            grid[r][c] = r + c;

    return 0;
}
```

> **A real and measurable difference**
>
> On a large grid the second loop can take several times longer for exactly the same work. It is one of the clearest demonstrations that how memory is accessed matters as much as how many operations are performed.

---

## 4. Passing One to a Function

When a two dimensional array is passed, it decays to a pointer to its first *row*. To compute the address of any element the compiler needs the row's width, which is why **every dimension except the first must be stated**.

![A function parameter requiring the column count while the row count may be omitted](images/cpp-multi-dimensional-arrays/1785588603510-231310802.png)

*The column count is arithmetic the compiler needs. The row count is not.*

```cpp
#include <iostream>
using namespace std;

// column count required, row count optional
void printGrid(int grid[][4], int rows) {
    for (int r = 0; r < rows; r++) {
        for (int c = 0; c < 4; c++) cout << grid[r][c] << " ";
        cout << endl;
    }
}

int main() {
    int g[2][4] = {{1,2,3,4},{5,6,7,8}};
    printGrid(g, 2);
    return 0;
}
```

This rigidity is the main practical problem with raw two dimensional arrays. A function written for four columns cannot handle five.

---

## 5. Prefer a vector of vectors

For anything whose dimensions are not known at compile time, a `vector` of `vector`s is far more workable. It resizes, it knows its own dimensions, and it can be passed to a function without hard coding a width.

![A raw two dimensional array with a fixed size compared with a vector of vectors that resizes and knows its dimensions](images/cpp-multi-dimensional-arrays/1785588603510-774050396.png)

*The flexibility costs one extra indirection per row, which is usually worth it.*

```cpp
#include <iostream>
#include <vector>
using namespace std;

void printGrid(const vector<vector<int>>& g) {
    for (const auto& row : g) {
        for (int n : row) cout << n << " ";
        cout << endl;
    }
}

int main() {
    int rows = 3, cols = 4;
    vector<vector<int>> grid(rows, vector<int>(cols, 0));

    grid[1][2] = 7;
    printGrid(grid);
    return 0;
}
```

The one downside is that each row is allocated separately, so the rows are not contiguous with each other. Where that matters, a single flat `vector` indexed as `v[r * cols + c]` gives you both.

---

## 6. Key Takeaways

- A **two dimensional array** is an array of arrays, declared and indexed with two sets of brackets.
- Memory layout is **row major**: one flat contiguous block with each complete row following the last.
- Iterating **rows outside, columns inside** walks memory sequentially and is significantly faster on large grids.
- Passing one to a function requires **every dimension except the first**, because the compiler needs the row width.
- A **vector of vectors** is far more flexible for runtime sizes, and a flat vector preserves contiguity.

---
