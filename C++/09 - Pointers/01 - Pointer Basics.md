# Pointer Basics

*C++ › Pointers*

Source: https://algorithmxlr8.io/languages/cpp/module-9-pointers/cpp-pointer-basics

Every variable lives somewhere in memory, at a numeric **address**. A **pointer** is a variable whose value is one of those addresses.  
  
That is the whole idea. Everything else about pointers, including the syntax that makes them look complicated, follows from it. They are the mechanism behind dynamic memory, polymorphism, and the way arrays and functions actually work.

---

## 1. Address and Dereference

A pointer is declared with a `*` after the type it points at. `&x` produces the address of `x`, and `*p` reaches the value stored at whatever address `p` holds.

![A variable at some address, a pointer holding that address, and a dereference reading the value back](images/cpp-pointer-basics/1785588605185-160969175.png)

*The pointer holds an address. Dereferencing follows it to the value.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int x = 42;
    int* p = &x;          // p holds the address of x

    cout << x  << endl;   // 42, the value
    cout << &x << endl;   // 0x7ffd..., the address
    cout << p  << endl;   // the same address
    cout << *p << endl;   // 42, following the pointer

    *p = 99;              // writes through the pointer
    cout << x << endl;    // 99

    return 0;
}
```

---

## 2. Two Operators That Look Alike

The `*` symbol does two different jobs. In a *declaration* it means this is a pointer. In an *expression* it means follow this pointer. Similarly, `&` in a declaration means reference and in an expression means address of.

![The address of operator producing an address and the dereference operator producing the value at one](images/cpp-pointer-basics/1785588605186-872886811.png)

*Context decides which meaning applies, which is why the syntax feels ambiguous at first.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int x = 10;

    int* p = &x;      // declaration: * makes a pointer, & takes an address
    int y = *p;       // expression: * follows the pointer
    int& r = x;       // declaration: & makes a reference

    cout << y << " " << r << endl;   // 10 10
    return 0;
}
```

> **Where to put the asterisk**
>
> int* p and int *p are identical to the compiler. int* p, q declares one pointer and one plain int, which surprises people, so declare one pointer per line.

---

## 3. The Pointed-To Type Matters

A pointer is not just an address, it also carries the **type** of what it points at. That type tells the compiler how many bytes to read when dereferencing and how far to move when doing arithmetic.

![An int pointer reading four bytes as an integer while a char pointer reads a single byte](images/cpp-pointer-basics/1785588605187-125234227.png)

*The address may be the same. What is read there depends entirely on the type.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int x = 1;
    int*  ip = &x;
    char* cp = reinterpret_cast<char*>(&x);

    cout << *ip << endl;                    // 1, four bytes as an int
    cout << static_cast<int>(*cp) << endl;   // 1 or 0, one byte

    cout << sizeof(ip) << " " << sizeof(cp) << endl;   // 8 8, both are addresses
    return 0;
}
```

Note that every pointer is the same size, typically eight bytes on a 64 bit system, because they all hold an address. The type affects interpretation, not storage.

---

## 4. Always Initialise

An uninitialised pointer holds whatever happened to be in that memory. Dereferencing it is undefined behaviour and may corrupt something entirely unrelated. Set it to a real address or to `nullptr`.

![An uninitialised pointer holding an arbitrary address compared with one explicitly set to nullptr](images/cpp-pointer-basics/1785588605188-407786678.png)

*nullptr is a value you can test. Garbage is not.*

```cpp
#include <iostream>
using namespace std;

int main() {
    // int* bad;          // holds garbage
    // *bad = 42;          // undefined behaviour, may corrupt anything

    int* p = nullptr;      // explicit, testable
    if (p != nullptr) cout << *p << endl;

    int x = 5;
    p = &x;
    if (p) cout << *p << endl;   // 5

    return 0;
}
```

---

## 5. Why Pointers Exist

It is worth being clear about what they are for. Pointers let a function reach the caller's data, they are how memory allocated at runtime is referred to, and they are the mechanism behind runtime polymorphism in Module 15.

![Pointers enabling modification of a caller's data, dynamic memory and polymorphism](images/cpp-pointer-basics/1785588605188-432216782.png)

*Three distinct jobs, all of which need an address rather than a copy.*

```cpp
#include <iostream>
using namespace std;

void setTo42(int* p) { if (p) *p = 42; }        // reach the caller

int main() {
    int x = 0;
    setTo42(&x);
    cout << x << endl;                            // 42

    int* heap = new int(7);                        // dynamic memory
    cout << *heap << endl;
    delete heap;

    return 0;
}
```

In modern C++ the first job is usually better done with a reference and the second with a smart pointer. The underlying mechanism is a pointer in every case, which is why they are worth understanding properly.

---

## 6. Key Takeaways

- A **pointer** is a variable holding the address of another object.
- `&x` gives an **address** and `*p` **dereferences**, reading or writing the value at that address.
- The **pointed-to type** determines how many bytes are read and how pointer arithmetic is scaled, while every pointer is the same size.
- **Always initialise** a pointer, to a real address or to `nullptr`. An uninitialised pointer is undefined behaviour waiting to happen.
- Pointers exist for **modifying a caller's data, dynamic memory and polymorphism**.

---
