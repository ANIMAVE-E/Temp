# Null Pointers and nullptr

*C++ › Pointers*

Source: https://algorithmxlr8.io/languages/cpp/module-9-pointers/cpp-null-pointers-and-nullptr

A pointer has to hold something. When it should not currently point at any object, the value to use is **nullptr**, which represents pointing at nothing.  
  
It is a small feature with real consequences: it gives a pointer a testable not set state, and dereferencing it is the single most common crash in C++ programs.

---

## 1. A Pointer to Nothing

`nullptr` is a value no valid object will ever have. Comparing against it is always safe and tells you whether the pointer currently refers to anything.

![A null pointer that is safe to compare against but never safe to dereference](images/cpp-null-pointers-and-nullptr/1785588605404-944240876.png)

*Testing it is always fine. Following it never is.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int* p = nullptr;

    if (p == nullptr) cout << "not pointing anywhere" << endl;
    if (!p)           cout << "same test, shorter" << endl;

    int x = 5;
    p = &x;
    if (p) cout << *p << endl;    // 5

    return 0;
}
```

A pointer converts to `bool`, giving `false` for null and `true` otherwise, which is why `if (p)` is the idiomatic check.

---

## 2. nullptr Against NULL and 0

Older code uses `NULL`, a macro that expands to `0`, or the literal `0` directly. Both are integers, so they can select the wrong overload. `nullptr` has its own distinct type and cannot be mistaken for a number.

![nullptr having its own type while NULL and zero are integers that confuse overload resolution](images/cpp-null-pointers-and-nullptr/1785588605405-782306422.png)

*The problem NULL causes is entirely about types, and nullptr fixes it.*

```cpp
#include <iostream>
using namespace std;

void f(int n)     { cout << "int version" << endl; }
void f(char* p)   { cout << "pointer version" << endl; }

int main() {
    f(NULL);      // calls the int version, almost certainly not what you meant
    f(0);         // int version
    f(nullptr);   // pointer version, correctly
    return 0;
}
```

> **Use nullptr in all new code**
>
> It was added in C++11 specifically to fix this. NULL still works and still has the overload problem, and 0 as a pointer value is legacy C style that adds nothing.

---

## 3. Check Before Dereferencing

Any pointer that could be null must be tested before it is followed. This applies particularly to function parameters, where the caller decides what to pass and the function has no control over it.

![A pointer tested for null before use, with the absent case handled separately](images/cpp-null-pointers-and-nullptr/1785588605405-978818269.png)

*The check is the function's contract with its callers made explicit.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int length(const char* s) {
    if (s == nullptr) return 0;      // decide what null means
    int n = 0;
    while (s[n] != '\0') n++;
    return n;
}

int main() {
    cout << length("hello") << endl;   // 5
    cout << length(nullptr) << endl;    // 0, no crash
    return 0;
}
```

---

## 4. What Happens If You Do Not

Dereferencing null is **undefined behaviour**. In practice it usually produces a segmentation fault, because address zero is deliberately left unmapped by the operating system, and that is the best outcome available.

![A null dereference producing undefined behaviour and typically a segmentation fault](images/cpp-null-pointers-and-nullptr/1785588605405-629932591.png)

*A crash is the good case. Undefined behaviour does not promise you one.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int* p = nullptr;
    // cout << *p << endl;      // segmentation fault
    // *p = 42;                  // segmentation fault

    // this one is worse: no crash, silently wrong
    // if (p->field == 5) { }

    return 0;
}
```

The compiler is permitted to assume you never dereference null, so optimisers sometimes remove null checks that appear *after* a dereference, producing behaviour that makes no sense from reading the source.

---

## 5. Always Give a Pointer a Value

The rule is simple: a pointer should be initialised at the point of declaration, either to a real address or to `nullptr`. Leaving it indeterminate is strictly worse, because there is no value you can test for.

![Every pointer initialised either to a real address or to nullptr so it is never indeterminate](images/cpp-null-pointers-and-nullptr/1785588605405-159451061.png)

*Null is a state you can detect. Garbage is not.*

```cpp
#include <iostream>
using namespace std;

int main() {
    // int* bad;              // indeterminate, cannot be tested

    int* p = nullptr;         // testable
    int x = 5;
    int* q = &x;              // valid immediately

    delete p;                  // deleting nullptr is safe and does nothing
    p = nullptr;               // reset after deleting, so it stays testable

    return 0;
}
```

Setting a pointer back to `nullptr` after `delete` is a good habit. It turns a dangling pointer, which is undetectable, into a null one, which is not.

---

## 6. Key Takeaways

- **nullptr** represents a pointer that refers to nothing, and it is safe to compare against.
- It has its **own distinct type**, unlike `NULL` and `0`, which are integers and can select the wrong overload.
- Any pointer that might be null must be **checked before dereferencing**, especially function parameters.
- Dereferencing null is **undefined behaviour**, usually a segmentation fault, and the optimiser is allowed to assume it never happens.
- **Always initialise** a pointer, and reset it to `nullptr` after deleting so it stays testable.

---
