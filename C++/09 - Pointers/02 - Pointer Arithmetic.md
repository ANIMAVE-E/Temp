# Pointer Arithmetic

*C++ › Pointers*

Source: https://algorithmxlr8.io/languages/cpp/module-9-pointers/cpp-pointer-arithmetic

Pointers support addition, subtraction and comparison, and the arithmetic is **scaled by the size of the pointed-to type**. Adding one to a pointer moves it to the next element, not the next byte.  
  
That scaling is what makes array indexing work, and it is also the source of the rule that pointer arithmetic is only meaningful inside a single array.

---

## 1. Arithmetic Is Scaled

`p + 1` advances by `sizeof(*p)` bytes. On an `int*` that is four bytes, on a `char*` one byte, and on a pointer to a large struct it is the whole struct.

![Adding one to pointers of different types advancing by different numbers of bytes](images/cpp-pointer-arithmetic/1785588605189-602124287.png)

*The number of bytes depends on the type, which is why the type is part of the pointer.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int arr[3] = {10, 20, 30};
    int* p = arr;

    cout << p     << endl;    // base address
    cout << p + 1 << endl;    // base + 4 bytes
    cout << *(p + 1) << endl; // 20

    char c[3] = {'a','b','c'};
    char* cp = c;
    cout << static_cast<void*>(cp + 1) << endl;   // base + 1 byte

    return 0;
}
```

---

## 2. Subtracting Two Pointers

Subtracting one pointer from another gives the number of **elements** between them, not bytes. The result has type `std::ptrdiff_t`, and it is only meaningful when both point into the same array.

![The difference of two pointers giving a count of elements rather than a byte count](images/cpp-pointer-arithmetic/1785588605189-764306571.png)

*Scaled in both directions: addition uses element size and so does subtraction.*

```cpp
#include <iostream>
#include <algorithm>
using namespace std;

int main() {
    int arr[5] = {1,2,3,4,5};

    int* first = arr;
    int* third = arr + 2;
    cout << (third - first) << endl;    // 2, elements not bytes

    int* found = find(begin(arr), end(arr), 4);
    cout << (found - arr) << endl;       // 3, the index

    return 0;
}
```

Computing an index by subtracting the base pointer is the standard way to turn an iterator or pointer result back into a position.

---

## 3. Only Legal Inside One Array

The standard permits pointer arithmetic within an array and to the position **one past the end**. Forming a pointer anywhere else, even without dereferencing it, is undefined behaviour.

![Arithmetic being legal within the array and to one past the end, and undefined anywhere else](images/cpp-pointer-arithmetic/1785588605190-99291474.png)

*One past the end is legal to form and never legal to read.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int arr[5] = {1,2,3,4,5};

    int* p = arr + 5;      // legal: one past the end
    // cout << *p;          // undefined: reading it is not

    // int* q = arr + 10;   // undefined even without dereferencing
    // int* r = arr - 1;    // also undefined

    for (int* it = arr; it != arr + 5; ++it) cout << *it << " ";
    cout << endl;
    return 0;
}
```

> **This is why the STL uses half open ranges**
>
> begin to end, where end is one past the last element, is exactly the range the standard guarantees you may form. It also makes the element count a simple subtraction.

---

## 4. Precedence With Increment

`*p++` and `(*p)++` do different things and both appear in real code. Postfix `++` binds tighter than `*`, so `*p++` dereferences the pointer and then advances the *pointer*.

![The dereference and increment combination advancing the pointer while parentheses instead increment the value](images/cpp-pointer-arithmetic/1785588605190-553202074.png)

*One moves the pointer, the other changes the value. Parentheses decide which.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int arr[3] = {10, 20, 30};
    int* p = arr;

    cout << *p++ << endl;    // prints 10, p now points at 20
    cout << *p   << endl;    // 20

    p = arr;
    (*p)++;                   // increments the value
    cout << arr[0] << endl;   // 11

    return 0;
}
```

---

## 5. Comparison

Two pointers into the same array can be compared with `<`, `>` and the rest, and the ordering matches their positions. Comparing pointers into *different* objects is not meaningful, though `==` and `!=` are always well defined.

![Ordered comparison being valid within one array and not meaningful between unrelated pointers](images/cpp-pointer-arithmetic/1785588605190-95565384.png)

*Equality always works. Ordering only makes sense within one allocation.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int arr[5] = {1,2,3,4,5};
    int* p = arr + 1;
    int* q = arr + 3;

    cout << (p < q) << endl;      // 1
    cout << (q - p) << endl;      // 2

    int other = 0;
    int* r = &other;
    cout << (p == r) << endl;      // 0, always well defined
    // p < r is not meaningful

    return 0;
}
```

Use `!=` rather than `<` in loop conditions over iterators. It is the convention the STL follows and it works for iterator types that do not support ordering at all.

---

## 6. Key Takeaways

- Pointer arithmetic is **scaled by the element size**, so `p + 1` moves to the next element rather than the next byte.
- Subtracting two pointers gives a count of **elements**, which is how you recover an index.
- Arithmetic is only defined **within one array and one past its end**, and forming any other pointer is undefined behaviour.
- `*p++` advances the **pointer** while `(*p)++` increments the **value**.
- Ordered comparison is meaningful within a single array, and `==` and `!=` are always well defined.

---
