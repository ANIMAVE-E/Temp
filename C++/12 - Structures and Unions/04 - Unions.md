# Unions

*C++ › Structures and Unions*

Source: https://algorithmxlr8.io/languages/cpp/module-12-structures-and-unions/cpp-unions

A **union** looks like a struct and behaves completely differently. Every member occupies the *same* memory, so the union holds one of its members at a time rather than all of them.  
  
It exists to save memory and to reinterpret bytes, and it is genuinely dangerous because nothing records which member is currently valid.

---

## 1. Members Share One Location

Writing to one member overwrites all the others, because they all start at the same address. Only the most recently written member holds a meaningful value.

![Every union member occupying the same memory so only one holds a valid value at a time](images/cpp-unions/1785592066530-638833825.png)

*One piece of storage viewed several different ways.*

```cpp
#include <iostream>
using namespace std;

union Value {
    int i;
    float f;
    char c;
};

int main() {
    Value v;
    v.i = 42;
    cout << v.i << endl;      // 42

    v.f = 3.14f;               // overwrites the same bytes
    cout << v.f << endl;       // 3.14
    cout << v.i << endl;       // garbage, the int is no longer valid
    return 0;
}
```

---

## 2. Size Is the Largest Member

A struct is at least the sum of its members. A union is the size of its **largest** member, which is exactly the memory saving it exists to provide.

![A struct sized by the sum of its members while a union is sized by its largest one](images/cpp-unions/1785592066530-997307497.png)

*The saving is real and it is the reason unions still exist.*

```cpp
#include <iostream>
using namespace std;

struct AsStruct { int i; double d; char c; };   // 24 bytes typically
union  AsUnion  { int i; double d; char c; };    // 8 bytes

int main() {
    cout << sizeof(AsStruct) << endl;
    cout << sizeof(AsUnion)  << endl;
    return 0;
}
```

---

## 3. Reading the Wrong Member

Writing one member and reading another is **undefined behaviour** in C++. It is widely done, it usually produces the bit pattern reinterpreted as the other type, and the standard does not promise it.

![Writing one union member and reading a different one producing undefined behaviour](images/cpp-unions/1785592066531-102644953.png)

*The bytes are there. Interpreting them as another type is not something the language promises.*

```cpp
#include <iostream>
#include <cstring>
#include <cstdint>
using namespace std;

union Bits { float f; uint32_t i; };

int main() {
    Bits b;
    b.f = 1.0f;
    cout << hex << b.i << endl;    // undefined behaviour in C++, works in practice

    // the defined way to reinterpret bytes
    float f = 1.0f;
    uint32_t bits;
    memcpy(&bits, &f, sizeof(f));
    cout << hex << bits << endl;    // well defined

    return 0;
}
```

> **Use memcpy or bit_cast to reinterpret**
>
> std::bit_cast in C++20 does this in one expression with no undefined behaviour and no runtime cost. Type punning through a union is legal in C and not in C++.

---

## 4. Tagged Unions

Since nothing records which member is live, the standard fix is to store a **tag** alongside the union saying what it currently holds. Every read then checks the tag first.

![A union paired with a tag field recording which member currently holds a valid value](images/cpp-unions/1785592066531-727150246.png)

*The tag is the missing information, added by hand.*

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Value {
    enum Type { Int, Float, Char } type;
    union { int i; float f; char c; };
};

void print(const Value& v) {
    switch (v.type) {
        case Value::Int:   cout << v.i << endl; break;
        case Value::Float: cout << v.f << endl; break;
        case Value::Char:  cout << v.c << endl; break;
    }
}

int main() {
    Value a{Value::Int}; a.i = 42;
    Value b{Value::Float}; b.f = 3.14f;
    print(a); print(b);
    return 0;
}
```

Keeping the tag and the union in step is entirely the programmer's responsibility, and getting it wrong produces exactly the undefined behaviour from the previous section.

---

## 5. Use std::variant Instead

`std::variant`, added in C++17, is a tagged union that tracks its own type. It throws rather than reading garbage, it handles members with constructors and destructors, and it needs no manual tag.

![A raw union requiring manual type tracking while std::variant tracks the active type itself](images/cpp-unions/1785592066532-987159415.png)

*Same memory idea, with the bookkeeping done by the library.*

```cpp
#include <iostream>
#include <variant>
#include <string>
using namespace std;

int main() {
    variant<int, float, string> v = 42;

    cout << get<int>(v) << endl;        // 42
    cout << v.index() << endl;           // 0

    v = string("hello");                  // safe, the int is destroyed properly
    cout << get<string>(v) << endl;

    try { get<int>(v); }
    catch (const bad_variant_access&) { cout << "not an int" << endl; }

    visit([](const auto& x) { cout << x << endl; }, v);
    return 0;
}
```

A raw union cannot hold a `std::string` without you writing placement new and explicit destructor calls. `std::variant` handles all of that.

---

## 6. Key Takeaways

- A **union** stores all its members at the same address, so only one is valid at any moment.
- Its size is that of its **largest member**, which is the memory saving it provides.
- Writing one member and **reading another is undefined behaviour** in C++. Use `memcpy` or `std::bit_cast` to reinterpret bytes.
- A **tagged union** adds a field recording which member is live, and keeping it correct is manual.
- **std::variant** is a type safe tagged union that tracks the active type and handles construction and destruction.

---
