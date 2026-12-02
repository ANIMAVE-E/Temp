# std::array

*C++ › Arrays*

Source: https://algorithmxlr8.io/languages/cpp/module-8-arrays/cpp-std-array

`std::array` is a fixed size array that behaves like a proper C++ object. It has exactly the same memory layout and performance as a raw array, and it fixes almost every problem raw arrays have.  
  
It was added in C++11 and there is very little reason to declare a raw array in new code once you know it exists.

---

## 1. A Thin Wrapper With Real Behaviour

Declared with the element type and the size as template parameters, it stores its elements inline exactly as a raw array does. There is no heap allocation and no size overhead, and it gains a full container interface.

![std::array occupying the same memory as a raw array while knowing its size and refusing to decay](images/cpp-std-array/1785588604984-97201159.png)

*Identical storage, identical speed, and it behaves like an object.*

```cpp
#include <iostream>
#include <array>
using namespace std;

int main() {
    array<int, 5> arr = {1, 2, 3, 4, 5};

    cout << arr[0] << endl;              // 1
    cout << arr.size() << endl;           // 5
    cout << sizeof(arr) << endl;          // 20, same as int[5]

    for (int n : arr) cout << n << " ";
    cout << endl;

    return 0;
}
```

---

## 2. It Knows Its Own Size

`size()` always returns the correct count, including inside a function. Because `std::array` does **not decay** to a pointer, the size information cannot be lost the way it is with a raw array.

![The size method always reporting correctly compared with the sizeof trick failing once a raw array decays](images/cpp-std-array/1785588604986-679434641.png)

*The size is part of the object rather than part of a type you have already lost.*

```cpp
#include <iostream>
#include <array>
using namespace std;

void f(const array<int, 5>& arr) {
    cout << arr.size() << endl;   // 5, correct
}

void g(const int* arr) {
    // no way to know the size here
}

int main() {
    array<int, 5> a = {1,2,3,4,5};
    f(a);
    return 0;
}
```

---

## 3. Checked Access With at()

`operator[]` behaves exactly like a raw array: fast, and unchecked. `at()` performs a bounds check and throws `std::out_of_range`, which turns a silent memory corruption into a catchable exception.

![The subscript operator performing no check while at throws an exception on an invalid index](images/cpp-std-array/1785588604987-664238467.png)

*You choose per access whether you want speed or a check.*

```cpp
#include <iostream>
#include <array>
#include <stdexcept>
using namespace std;

int main() {
    array<int, 3> arr = {1, 2, 3};

    cout << arr[1] << endl;      // 2, no check
    cout << arr.at(1) << endl;    // 2, checked

    try {
        cout << arr.at(10) << endl;
    } catch (const out_of_range& e) {
        cout << "Caught: " << e.what() << endl;
    }

    // arr[10];     // undefined behaviour, no exception
    return 0;
}
```

---

## 4. It Copies and Assigns Normally

A raw array cannot be assigned to another array or returned from a function. `std::array` is a normal value type, so it copies, assigns, compares and can be returned like anything else.

![std::array supporting copying and assignment where a raw array does not](images/cpp-std-array/1785588604987-988517163.png)

*It behaves like every other type in the language, which raw arrays never have.*

```cpp
#include <iostream>
#include <array>
using namespace std;

array<int, 3> makeArray() {
    return {1, 2, 3};          // returning a raw array is impossible
}

int main() {
    array<int, 3> a = {1,2,3};
    array<int, 3> b = a;        // copy, raw arrays cannot do this
    b[0] = 99;

    cout << (a == b) << endl;   // 0, comparison works elementwise

    auto c = makeArray();
    cout << c[2] << endl;        // 3
    return 0;
}
```

---

## 5. Against std::vector

`std::array` has a size fixed at compile time and lives wherever it is declared, usually the stack. `std::vector` has a runtime size and allocates on the heap. The choice is simply whether the size is known when you compile.

![std::array suiting a compile time size on the stack while vector suits a runtime size on the heap](images/cpp-std-array/1785588604988-780645676.png)

*Compile time size means array. Runtime size means vector.*

|  | std::array | std::vector |
|---|---|---|
| Size | Compile time, fixed | Runtime, changeable |
| Storage | Inline, usually the stack | Heap |
| Can grow | No | Yes |
| Allocation cost | None | One or more allocations |
| Overhead | None | Pointer and two sizes |

> **Watch the stack size**
>
> A large std::array is a large stack object, and stacks are typically only a few megabytes. array will overflow the stack where a vector of the same size is fine.

---

## 6. Key Takeaways

- **std::array** has identical memory layout and performance to a raw array while behaving like a proper object.
- It **knows its size** and does not decay, so the length is never lost when passing it around.
- `operator[]` is unchecked and `at()` **throws on an invalid index**.
- It **copies, assigns, compares and returns** normally, all of which raw arrays cannot do.
- Use **std::array for compile time sizes** and **std::vector when the size varies**, and mind the stack for very large arrays.

---
