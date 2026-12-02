# Reference Basics

*C++ › References*

Source: https://algorithmxlr8.io/languages/cpp/module-10-references/cpp-reference-basics

A **reference** is another name for an existing object. Not a copy, not a pointer to it, but a second label attached to the same piece of memory.  
  
References were added in C++ specifically to make pass by reference and operator overloading readable. They do most of what pointers do for those jobs, with none of the syntax and none of the null.

---

## 1. An Alias for an Object

A reference is declared with `&` after the type and must be given something to refer to immediately. From then on, using the reference is indistinguishable from using the original.

![A reference bound to a variable so both names refer to the same object](images/cpp-reference-basics/1785589168333-695569089.png)

*One object, two names, and nothing in the generated code to tell them apart.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int x = 42;
    int& r = x;          // r is another name for x

    cout << r << endl;    // 42
    r = 99;
    cout << x << endl;    // 99, they are the same object

    x = 7;
    cout << r << endl;    // 7
    return 0;
}
```

---

## 2. It Must Be Initialised

A reference cannot exist without something to refer to. Declaring one without an initialiser is a compile error, which is exactly the guarantee that makes references safer than pointers.

![An uninitialised reference failing to compile while an initialised one is bound permanently](images/cpp-reference-basics/1785589168335-853421010.png)

*There is no uninitialised state for a reference to be in.*

```cpp
#include <iostream>
using namespace std;

int main() {
    // int& bad;         // error: declared as reference but not initialised

    int x = 5;
    int& r = x;           // fine

    const int& lit = 42;   // const references may bind to a temporary
    cout << lit << endl;    // 42

    return 0;
}
```

---

## 3. It Cannot Be Rebound

Once bound, a reference refers to that object forever. Assigning to it does **not** point it somewhere new, it copies a value into the object it already refers to, which is a genuinely surprising distinction the first time.

![Assignment through a reference copying a value into the original object rather than rebinding the reference](images/cpp-reference-basics/1785589168336-545246111.png)

*Assignment goes through the reference. It never changes what the reference is.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int x = 1, y = 2;
    int& r = x;

    r = y;                 // copies y's value into x
    cout << x << endl;     // 2
    cout << y << endl;     // 2

    y = 100;
    cout << r << endl;     // 2, r still refers to x
    return 0;
}
```

> **This trips up everyone once**
>
> int& r = x; then r = y; reads like pointing r at y and does not do that. There is no syntax in C++ for rebinding a reference, which is the point of them.

---

## 4. There Is No Null Reference

A reference is always bound to a real object. That removes the entire category of null checks that pointer code requires, and it is the main reason to prefer a reference wherever one will do.

![A reference always referring to a real object while a pointer may be null](images/cpp-reference-basics/1785589168336-954127031.png)

*No null means no null check, and no null dereference.*

```cpp
#include <iostream>
using namespace std;

void useRef(int& r) {
    cout << r << endl;      // no check needed, r is always valid
}

void usePtr(int* p) {
    if (!p) return;          // every pointer parameter needs this
    cout << *p << endl;
}

int main() {
    int x = 5;
    useRef(x);
    usePtr(&x);
    usePtr(nullptr);
    return 0;
}
```

It is technically possible to create a dangling reference by binding to something that is later destroyed. The language does not offer a way to make one that refers to nothing at all.

---

## 5. A Reference Has No Identity of Its Own

Taking the address of a reference gives the address of the *referred-to object*. There is nothing to point at separately, and in the generated code a reference usually does not exist as a distinct object at all.

![Taking the address of a reference yielding the original object's address rather than the reference's](images/cpp-reference-basics/1785589168336-725649807.png)

*The reference is a name, and names do not have addresses.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int x = 42;
    int& r = x;

    cout << (&r == &x) << endl;      // 1, the same address
    cout << sizeof(r) << endl;        // 4, the size of an int not a reference

    // int&* p = &r;                   // error: no pointer to a reference
    int* p = &r;                        // just a pointer to x

    return 0;
}
```

---

## 6. Key Takeaways

- A **reference** is another name for an existing object, indistinguishable from the original in use.
- It **must be initialised** at declaration, so there is no uninitialised state.
- It **cannot be rebound**. Assigning to a reference copies a value into the object it already refers to.
- There is **no null reference**, which removes the null checks pointer code requires.
- A reference has **no address or size of its own**, and `&r` gives the address of the referred-to object.

---
