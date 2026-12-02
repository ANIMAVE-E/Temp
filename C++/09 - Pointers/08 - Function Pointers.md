# Function Pointers

*C++ › Pointers*

Source: https://algorithmxlr8.io/languages/cpp/module-9-pointers/cpp-function-pointers

Functions live in memory too, so they have addresses, so you can have a pointer to one. A **function pointer** stores which function to call and lets that decision be made at runtime.  
  
It is the mechanism behind callbacks, and it is the C ancestor of the lambdas and `std::function` that modern C++ uses instead.

---

## 1. Storing a Function

A function pointer's type includes the return type and every parameter type, because those are what make one function callable in place of another. The function's name, used without parentheses, is its address.

![A function's address stored in a pointer and then called through that pointer](images/cpp-function-pointers/1785588605905-172126839.png)

*Assign the name, call through the variable, and the call site does not know which function it reached.*

```cpp
#include <iostream>
using namespace std;

int add(int a, int b)      { return a + b; }
int multiply(int a, int b) { return a * b; }

int main() {
    int (*op)(int, int) = add;

    cout << op(3, 4) << endl;       // 7
    op = multiply;
    cout << op(3, 4) << endl;       // 12

    cout << (*op)(3, 4) << endl;    // 12, older explicit form
    return 0;
}
```

---

## 2. The Syntax and Its Trap

The parentheses around `*fp` are essential. Without them, `int* fp(int)` declares a function returning a pointer, which is a completely different thing that happens to compile.

![Parentheses producing a pointer to a function while their absence produces a function returning a pointer](images/cpp-function-pointers/1785588605905-977405271.png)

*One pair of parentheses separates two entirely different declarations.*

```cpp
#include <iostream>
using namespace std;

int  square(int n)      { return n * n; }
int* makePointer(int n) { static int x; x = n; return &x; }

int main() {
    int (*fp)(int) = square;        // pointer to function
    int* (*fp2)(int) = makePointer;  // pointer to function returning int*

    // using an alias is far more readable
    using IntFunc = int(*)(int);
    IntFunc f = square;
    cout << f(5) << endl;            // 25

    return 0;
}
```

> **Use a type alias**
>
> Function pointer declarations become unreadable quickly. using Handler = void(*)(int, const char*); says the same thing and can be used everywhere the raw type would go.

---

## 3. Callbacks

The main use is letting a caller inject behaviour into a general purpose function. The algorithm handles the structure and calls back into code the caller supplied for the part that varies.

![A caller supplying a function that a general algorithm calls back into](images/cpp-function-pointers/1785588605905-651138597.png)

*The algorithm is fixed, the behaviour is passed in, and neither knows about the other.*

```cpp
#include <iostream>
using namespace std;

void forEach(int* arr, size_t n, void (*action)(int)) {
    for (size_t i = 0; i < n; i++) action(arr[i]);
}

void print(int n)  { cout << n << " "; }
void printSq(int n) { cout << n * n << " "; }

int main() {
    int arr[4] = {1,2,3,4};

    forEach(arr, 4, print);    cout << endl;   // 1 2 3 4
    forEach(arr, 4, printSq);  cout << endl;   // 1 4 9 16
    return 0;
}
```

C's `qsort` works exactly this way, taking a comparison function pointer. `std::sort` improves on it by taking any callable as a template parameter, which is why it can be inlined.

---

## 4. It Blocks Inlining

A direct call names one specific function, so the compiler can inline it. A call through a pointer does not name anything until runtime, so in most cases it cannot be inlined and costs an indirect jump.

![A direct call being inlinable while a call through a pointer generally is not](images/cpp-function-pointers/1785588605906-929065668.png)

*The compiler cannot inline what it cannot identify.*

```cpp
#include <iostream>
#include <algorithm>
#include <vector>
using namespace std;

int compare(const void* a, const void* b) {
    return *(const int*)a - *(const int*)b;
}

int main() {
    vector<int> v = {5,2,8,1};

    // qsort: comparison through a function pointer, not inlinable
    qsort(v.data(), v.size(), sizeof(int), compare);

    // std::sort: the comparator is a template argument and is inlined
    sort(v.begin(), v.end(), [](int a, int b) { return a < b; });

    return 0;
}
```

This is a measurable difference. `std::sort` is typically several times faster than `qsort` on the same data, and the inlined comparison is most of the reason.

---

## 5. What Modern C++ Uses Instead

A function pointer cannot carry state. A **lambda** can capture variables, and `std::function` can hold a lambda, a function pointer or anything else callable behind one type.

![Function pointers holding no state, lambdas capturing state, and std::function holding any callable](images/cpp-function-pointers/1785588605906-253688818.png)

*Each step adds capability, and the type erasure in std::function costs an indirect call.*

```cpp
#include <iostream>
#include <functional>
#include <vector>
#include <algorithm>
using namespace std;

int main() {
    int threshold = 3;

    // a lambda can capture, a function pointer cannot
    auto above = [threshold](int n) { return n > threshold; };

    vector<int> v = {1,2,3,4,5};
    cout << count_if(v.begin(), v.end(), above) << endl;   // 2

    // std::function holds anything callable
    function<int(int,int)> op = [](int a, int b) { return a + b; };
    cout << op(3,4) << endl;

    return 0;
}
```

A capture-less lambda still converts to a plain function pointer, which is what lets lambdas be passed to C APIs. Once it captures anything, that conversion is no longer possible.

---

## 6. Key Takeaways

- A **function pointer** stores a function's address, and its type includes the return type and every parameter type.
- The **parentheses matter**: `int (*fp)(int)` is a pointer to a function, `int* fp(int)` is not. Use a type alias.
- The main use is **callbacks**, letting a caller inject behaviour into a general algorithm.
- A call through a pointer generally **cannot be inlined**, which is why `std::sort` outperforms `qsort`.
- Modern C++ prefers **lambdas**, which can capture state, and **std::function**, which holds any callable behind one type.

---
