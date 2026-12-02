# Passing Arrays to Functions

*C++ › Arrays*

Source: https://algorithmxlr8.io/languages/cpp/module-8-arrays/cpp-passing-arrays-to-functions

Arrays are the one thing in C++ that is never passed by value. Whatever syntax you write, an array parameter is a **pointer**, which has two consequences: nothing is copied, and the length does not come along.  
  
Both of those catch people out, and the second one is responsible for a large share of buffer overflows in real code.

---

## 1. The Parameter Is Always a Pointer

Writing `int arr[]` as a parameter looks like an array and is a pointer. The compiler rewrites it, which is why no copy happens no matter how large the array is.

![An array parameter being rewritten by the compiler as a pointer so no copy is made](images/cpp-passing-arrays-to-functions/1785588604588-885905894.png)

*The syntax says array. The type is pointer.*

```cpp
#include <iostream>
using namespace std;

void f(int arr[]) {
    cout << sizeof(arr) << endl;   // 8, it is a pointer
}

int main() {
    int big[1000000];
    f(big);        // instant, nothing is copied
    return 0;
}
```

---

## 2. The Three Spellings Are Identical

`int arr[]`, `int arr[10]` and `int* arr` all declare exactly the same parameter. The number in the second form is **ignored entirely** and does not constrain what may be passed.

![Three different parameter spellings all producing the same pointer parameter](images/cpp-passing-arrays-to-functions/1785588604590-104082232.png)

*The size in the brackets is documentation at best and misleading at worst.*

```cpp
#include <iostream>
using namespace std;

void a(int arr[]);
void b(int arr[10]);      // the 10 means nothing
void c(int* arr);
// all three are the same function signature

void b(int arr[10]) { }

int main() {
    int small[3] = {1,2,3};
    b(small);       // compiles fine despite the 10
    return 0;
}
```

> **The size in a parameter is a lie**
>
> Writing int arr[10] suggests the function requires ten elements and the compiler enforces nothing. Passing a three element array compiles cleanly and the function will happily read past the end.

---

## 3. Always Pass the Length

Since the size is lost, the function has no way to know how many elements it may safely touch. The length has to be a separate parameter, and keeping the two in sync is the caller's responsibility.

![An array losing its size when passed, requiring the length to be supplied as a separate argument](images/cpp-passing-arrays-to-functions/1785588604589-854563611.png)

*Two arguments that must agree, with nothing checking that they do.*

```cpp
#include <iostream>
using namespace std;

int sum(const int* arr, size_t n) {
    int total = 0;
    for (size_t i = 0; i < n; i++) total += arr[i];
    return total;
}

int main() {
    int arr[5] = {1,2,3,4,5};
    cout << sum(arr, 5) << endl;    // 15

    // cout << sum(arr, 10) << endl; // compiles, reads out of bounds

    return 0;
}
```

---

## 4. The Function Can Modify the Caller's Array

Because the parameter points at the caller's memory, any write inside the function changes the original. Adding `const` is how a function promises not to, and it makes the compiler enforce the promise.

![Writes through the parameter reaching the caller's array unless the parameter is marked const](images/cpp-passing-arrays-to-functions/1785588604589-794845337.png)

*There is no copy to protect the caller, so const is doing real work here.*

```cpp
#include <iostream>
using namespace std;

void doubleAll(int arr[], size_t n) {
    for (size_t i = 0; i < n; i++) arr[i] *= 2;
}

void printAll(const int arr[], size_t n) {
    for (size_t i = 0; i < n; i++) cout << arr[i] << " ";
    cout << endl;
    // arr[0] = 99;    // error, and correctly so
}

int main() {
    int nums[3] = {1,2,3};
    doubleAll(nums, 3);
    printAll(nums, 3);      // 2 4 6
    return 0;
}
```

---

## 5. Modern Alternatives

A pointer and a length is two pieces of information that must agree, with nothing enforcing it. `std::vector`, `std::array` and C++20's `std::span` all bundle the data and the size into one object that cannot get out of step.

![A raw pointer plus a separate length compared with a container or span where the size travels with the data](images/cpp-passing-arrays-to-functions/1785588604590-408372846.png)

*One object instead of two arguments removes the whole class of mismatch.*

```cpp
#include <array>
#include <iostream>
#include <vector>
#include <span>
using namespace std;

// C++20: works with arrays, vectors and std::array
int sum(span<const int> data) {
    int total = 0;
    for (int n : data) total += n;
    return total;
}

int main() {
    int raw[3] = {1,2,3};
    vector<int> vec = {4,5,6};

    cout << sum(raw) << endl;   // 6
    cout << sum(vec) << endl;   // 15
    return 0;
}
```

`std::span` is a non-owning view: it holds a pointer and a length together and copies nothing. It is the right modern replacement for a pointer and size pair.

---

## 6. Key Takeaways

- An array parameter is **always a pointer**, so nothing is copied however large the array is.
- `int arr[]`, `int arr[10]` and `int* arr` are **identical**, and the number in the brackets is ignored.
- The **length must be passed separately**, and nothing checks that the two arguments agree.
- The function writes directly into the caller's memory, so mark the parameter **const** when it should not.
- **std::vector, std::array and std::span** keep the size with the data and remove the mismatch entirely.

---
