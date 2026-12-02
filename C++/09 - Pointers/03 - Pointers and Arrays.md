# Pointers and Arrays

*C++ › Pointers*

Source: https://algorithmxlr8.io/languages/cpp/module-9-pointers/cpp-pointers-and-arrays

Module 8 introduced array decay from the array's side. This topic looks at the same relationship from the pointer's side, because a great deal of C++ code manipulates arrays entirely through pointers.  
  
The relationship is close enough that the two are often described as the same thing, and they are not. Knowing exactly where the equivalence holds is what stops the differences from surprising you.

---

## 1. The Array Name Is an Address

Used in an expression, an array's name yields the address of its first element. That is why a pointer can be initialised from an array directly, with no `&` and no cast.

![An array name yielding the address of its first element so a pointer can be initialised from it directly](images/cpp-pointers-and-arrays/1785588605402-216516332.png)

*The name and the address of element zero have the same value.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int arr[5] = {10,20,30,40,50};

    int* p = arr;
    cout << (p == &arr[0]) << endl;    // 1
    cout << *p << endl;                 // 10

    cout << (void*)arr << endl;
    cout << (void*)&arr[0] << endl;     // same address
    cout << (void*)&arr << endl;        // same address, different type

    return 0;
}
```

Note that `&arr` has type `int(*)[5]`, a pointer to the whole array. It prints the same address and adding one to it moves by twenty bytes rather than four.

---

## 2. Indexing Works on Both

Because `a[i]` is defined as `*(a + i)`, the subscript operator works identically on an array and on a pointer. A function receiving a pointer can index it exactly as the caller indexed the array.

![Subscripting an array and a pointer producing the same result because both mean pointer addition and dereference](images/cpp-pointers-and-arrays/1785588605403-184246063.png)

*The subscript operator does not care whether it started from an array or a pointer.*

```cpp
#include <iostream>
using namespace std;

void show(int* p, size_t n) {
    for (size_t i = 0; i < n; i++) cout << p[i] << " ";   // subscript a pointer
    cout << endl;
}

int main() {
    int arr[5] = {1,2,3,4,5};

    cout << arr[2] << endl;       // 3
    cout << *(arr + 2) << endl;    // 3

    show(arr, 5);
    return 0;
}
```

---

## 3. Where They Differ

An array **owns storage**, has its size in its type, and cannot be reassigned. A pointer is a separate variable holding an address, can point anywhere and can be changed at any time.

![An array owning fixed storage while a pointer is a separate variable that can be reassigned freely](images/cpp-pointers-and-arrays/1785588605404-882284757.png)

*One is the storage. The other is a way of referring to storage.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int a[3] = {1,2,3};
    int b[3] = {4,5,6};
    int* p = a;

    p = b;              // fine, pointers move
    // a = b;           // error, arrays do not

    cout << sizeof(a) << endl;   // 12, the array
    cout << sizeof(p) << endl;   // 8, the pointer

    return 0;
}
```

---

## 4. begin and end

Given an array and its length, `arr` and `arr + n` form a **half open range**. Every standard algorithm takes exactly this pair, which is why `std::sort` and friends work directly on raw arrays.

![A pointer to the first element and one past the last forming the half open range the standard library expects](images/cpp-pointers-and-arrays/1785588605404-688915550.png)

*This pair is the interface every STL algorithm is written against.*

```cpp
#include <iostream>
#include <algorithm>
#include <numeric>
using namespace std;

int main() {
    int arr[5] = {42, 7, 19, 3, 88};

    sort(arr, arr + 5);
    cout << accumulate(arr, arr + 5, 0) << endl;      // 159

    // std::begin and std::end do the same, more safely
    sort(begin(arr), end(arr));
    cout << *max_element(begin(arr), end(arr)) << endl;  // 88

    return 0;
}
```

> **Prefer std::begin and std::end**
>
> They work on raw arrays, std::array and containers alike, and they refuse to compile on a pointer, which catches the case where the array has already decayed.

---

## 5. Two Dimensional Arrays Through Pointers

A two dimensional array decays to a pointer to its first *row*, which is itself an array. That is why `grid[i][j]` expands to a double dereference, and why the column count is needed to do the arithmetic.

![A two dimensional subscript expanding into a row pointer followed by an element lookup](images/cpp-pointers-and-arrays/1785588605404-813172758.png)

*First index selects a row, second selects within it, and both are pointer arithmetic.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int grid[2][3] = {{1,2,3},{4,5,6}};

    cout << grid[1][2] << endl;                 // 6
    cout << *(*(grid + 1) + 2) << endl;          // 6, the same thing

    int (*rowPtr)[3] = grid;      // pointer to an array of 3 ints
    cout << rowPtr[1][2] << endl;  // 6

    int* flat = &grid[0][0];
    cout << flat[5] << endl;       // 6, using the row major layout

    return 0;
}
```

The `int (*rowPtr)[3]` declaration is exactly the type a two dimensional array decays to, and it is why the parameter form `int grid[][3]` requires the three.

---

## 6. Key Takeaways

- An **array name in an expression** yields the address of its first element, so a pointer initialises from it directly.
- **Subscripting works identically** on arrays and pointers, because it is defined as pointer addition and dereference.
- An array **owns storage and cannot be reassigned**. A pointer is a separate variable that can be pointed anywhere.
- `arr` and `arr + n` form the **half open range** every standard algorithm expects.
- A two dimensional array decays to a **pointer to a row**, which is why the column count is part of the type.

---
