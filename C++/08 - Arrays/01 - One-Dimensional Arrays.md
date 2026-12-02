# One-Dimensional Arrays

*C++ › Arrays*

Source: https://algorithmxlr8.io/languages/cpp/module-8-arrays/cpp-one-dimensional-arrays

Every variable so far has held a single value. An **array** holds many values of the same type, stored one after another in memory and reached by a numeric index.  
  
Raw arrays are the foundation everything else is built on, and they are also the least forgiving construct in the language: there is no bounds checking, no stored length, and no protection at all against getting an index wrong.

---

## 1. Declaring and Indexing

An array declaration states the element type, the name and the number of elements. Indices run from **0 to size minus one**, and the first element is at index 0 rather than 1.

![An array of five elements with each slot addressed by an index starting at zero](images/cpp-one-dimensional-arrays/1785588603505-975823673.png)

*Five elements means indices 0 through 4, and index 5 does not belong to the array.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int scores[5];              // five ints, uninitialised
    scores[0] = 90;
    scores[1] = 85;
    scores[4] = 72;

    cout << scores[0] << endl;   // 90
    cout << scores[4] << endl;   // 72

    return 0;
}
```

The size must be a compile time constant. `int arr[n];` where `n` is a runtime variable is not standard C++, though several compilers accept it as an extension.

---

## 2. Why Indexing Is Instant

Elements are stored **contiguously**, with no gaps. That means the address of element `i` is simply the array's starting address plus `i` times the element size, which is a single multiplication and addition however large the array is.

![Elements stored back to back so an address can be computed directly from the index](images/cpp-one-dimensional-arrays/1785588603508-936285999.png)

*The address is computed rather than searched for, which is why access is constant time.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int arr[4] = {10, 20, 30, 40};

    cout << &arr[0] << endl;     // some address
    cout << &arr[1] << endl;     // four bytes further on
    cout << &arr[2] << endl;     // eight bytes further on

    cout << sizeof(arr) << endl;         // 16, four ints
    cout << sizeof(arr) / sizeof(arr[0]) << endl;   // 4 elements

    return 0;
}
```

Contiguity is also why arrays are fast to iterate. The CPU cache loads memory in blocks, so walking an array in order brings the next elements in before they are asked for.

---

## 3. There Is No Bounds Checking

Reading or writing outside the array is **undefined behaviour**. C++ does not check, does not throw, and frequently does not crash. It reads or writes whatever memory happens to be at the computed address.

![An out of range index producing no check at all and reading whatever memory lies at that address](images/cpp-one-dimensional-arrays/1785588603508-203778879.png)

*Nothing stops you. That is the entire safety model for a raw array.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int arr[5] = {1, 2, 3, 4, 5};

    cout << arr[10] << endl;    // undefined, prints some garbage value
    // arr[10] = 99;             // undefined, may corrupt other variables

    return 0;
}
```

> **This is the classic C++ security bug**
>
> Writing past the end of an array is how buffer overflow vulnerabilities happen. std::array and std::vector both offer at(), which throws instead, and the sanitisers built into GCC and Clang catch it at runtime during development.

---

## 4. Initialisation

An array with no initialiser contains **garbage** if it is a local variable. Supplying an initialiser list sets the values you give and **zero initialises the rest**, which makes `{}` a convenient way to zero the whole thing.

![A partial initialiser list zeroing the remaining elements while an uninitialised array holds arbitrary values](images/cpp-one-dimensional-arrays/1785588603509-155345438.png)

*A partial list is fully specified. No list at all is not.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int a[5];                  // garbage values
    int b[5] = {1, 2, 3};      // 1 2 3 0 0
    int c[5] = {};             // all zeros
    int d[5] = {0};            // also all zeros
    int e[] = {1, 2, 3};       // size deduced as 3

    for (int n : c) cout << n << " ";
    cout << endl;              // 0 0 0 0 0

    return 0;
}
```

---

## 5. The Size Is Fixed and Not Stored

An array's size is part of its type and cannot change. More importantly, the size is **not stored anywhere at runtime**, so once an array is passed to a function, the length information is gone and must be supplied separately.

![An array with a compile time size that cannot grow and carries no size information at runtime](images/cpp-one-dimensional-arrays/1785588603509-798323139.png)

*The size exists only in the type, which is why it disappears when the array decays.*

```cpp
#include <iostream>
#include <vector>
using namespace std;

int main() {
    int fixed[5] = {1, 2, 3, 4, 5};
    // fixed has exactly 5 elements, always

    vector<int> flexible = {1, 2, 3, 4, 5};
    flexible.push_back(6);          // grows
    cout << flexible.size() << endl; // 6, and it knows

    return 0;
}
```

For almost all new code, `std::vector` is the right choice. Raw arrays remain important because they are what the language is built on and what you meet in existing code.

---

## 6. Key Takeaways

- An **array** holds a fixed number of same-typed elements stored contiguously, indexed from **0 to size minus one**.
- Contiguous storage is why indexing is **constant time** and why iteration is cache friendly.
- There is **no bounds checking**. Going out of range is undefined behaviour, not an error.
- An uninitialised local array holds **garbage**, and a partial initialiser list zeroes the remaining elements.
- The size is **fixed and not stored at runtime**, so it must be passed separately to any function.

---
