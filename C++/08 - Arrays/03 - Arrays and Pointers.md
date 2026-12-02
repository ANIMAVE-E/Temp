# Arrays and Pointers

*C++ › Arrays*

Source: https://algorithmxlr8.io/languages/cpp/module-8-arrays/cpp-arrays-and-pointers

Arrays and pointers in C++ are closely related and they are not the same thing. Understanding exactly where they overlap explains a large number of otherwise baffling behaviours.  
  
The key idea is **decay**: in most contexts an array's name is automatically converted to a pointer to its first element, and the length information is lost in the process.

---

## 1. Array Decay

Use an array's name in almost any expression and you get a pointer to element zero. This is why an array can be assigned to a pointer with no cast and no ceremony.

![An array name converting to a pointer to its first element, with the length information not carried across](images/cpp-arrays-and-pointers/1785588604585-278802720.png)

*The conversion is silent and automatic, and the size does not come with it.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int arr[5] = {10, 20, 30, 40, 50};

    int* p = arr;               // decay, no & needed
    cout << *p << endl;          // 10
    cout << p[2] << endl;        // 30

    cout << (arr == &arr[0]) << endl;   // 1, they are the same address

    return 0;
}
```

---

## 2. Indexing Is Pointer Arithmetic

The subscript operator is **defined** as `arr[i]` meaning `*(arr + i)`. It is not an approximation or an implementation detail, it is the specification, which is why the two forms are completely interchangeable.

![The subscript operator being defined as pointer addition followed by a dereference](images/cpp-arrays-and-pointers/1785588604587-300046897.png)

*Subscripting is syntactic sugar over pointer arithmetic, by definition.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int arr[5] = {10, 20, 30, 40, 50};

    cout << arr[2] << endl;      // 30
    cout << *(arr + 2) << endl;   // 30, identical

    cout << 2[arr] << endl;       // 30, legal and horrible

    return 0;
}
```

The last line works because addition commutes: `2[arr]` means `*(2 + arr)`. Nobody should write it and knowing why it compiles confirms you have understood the rule.

---

## 3. sizeof Behaves Differently on Each

This is the clearest demonstration that an array is not a pointer. `sizeof` on an actual array gives the total bytes; on a pointer it gives the size of the pointer, typically eight bytes on a 64 bit system.

![sizeof reporting the whole array where it is declared but only a pointer size once the array has decayed](images/cpp-arrays-and-pointers/1785588604587-586273148.png)

*The moment it decays, sizeof stops telling you anything about the array.*

```cpp
#include <iostream>
using namespace std;

void f(int arr[]) {
    cout << sizeof(arr) << endl;              // 8, it is a pointer here
    // cout << sizeof(arr)/sizeof(arr[0]);     // gives 2, badly wrong
}

int main() {
    int arr[5] = {1,2,3,4,5};
    cout << sizeof(arr) << endl;               // 20
    cout << sizeof(arr)/sizeof(arr[0]) << endl; // 5, correct here
    f(arr);
    return 0;
}
```

> **The sizeof idiom only works locally**
>
> sizeof(arr)/sizeof(arr[0]) is a valid way to count elements in the scope where the array is declared, and it silently gives the wrong answer anywhere the array has decayed. Prefer std::size, which refuses to compile on a pointer.

---

## 4. They Are Genuinely Different Types

`int[5]` and `int*` are distinct types. An array cannot be reassigned to point elsewhere, cannot be copied by assignment, and carries its length in its type. A pointer can be reassigned freely and knows nothing about length.

![An array being a distinct type that decays into a pointer rather than being one](images/cpp-arrays-and-pointers/1785588604588-730485485.png)

*Decay is a conversion between two different types, not an equivalence.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int a[3] = {1,2,3};
    int b[3];

    // b = a;          // error, arrays cannot be assigned

    int* p = a;
    int* q = b;
    q = p;              // fine, pointers can be reassigned

    // a = p;           // error, an array is not assignable

    return 0;
}
```

---

## 5. Iterating With a Pointer

Because an array decays to a pointer to its first element and pointer arithmetic is scaled by element size, walking an array with a pointer is straightforward. This is precisely what an STL iterator generalises.

![A pointer starting at the first element and advancing until it reaches one past the end](images/cpp-arrays-and-pointers/1785588604588-116350674.png)

*Start, compare against one past the end, advance. This is the iterator pattern.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int arr[5] = {10,20,30,40,50};

    for (int* p = arr; p < arr + 5; ++p) {
        cout << *p << " ";
    }
    cout << endl;

    // the same idea, with the standard library
    for (int* p = begin(arr); p != end(arr); ++p) cout << *p << " ";
    cout << endl;

    return 0;
}
```

`arr + 5` is **one past the end**. Forming that address is legal and dereferencing it is not, which is the same convention every STL container uses.

---

## 6. Key Takeaways

- In most expressions an array **decays** to a pointer to its first element, and the length is lost.
- `arr[i]` is **defined as** `*(arr + i)`, which is why subscripting and pointer arithmetic are interchangeable.
- **sizeof** reports the whole array where it is declared and only a pointer size after decay.
- An array and a pointer are **different types**: an array cannot be assigned or reseated and carries its size in its type.
- Iterating with a pointer from `arr` to `arr + n` is the **half open range** convention the whole STL uses.

---
