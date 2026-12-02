# Pass by Pointer

*C++ › Functions*

Source: https://algorithmxlr8.io/languages/cpp/module-7-functions/cpp-pass-by-pointer

**Pass by pointer** is the third option: the function takes an address, and dereferences it to reach the caller's object. It achieves the same thing as pass by reference and it does so more explicitly and with more ways to go wrong.  
  
It is inherited from C, where references do not exist, and in modern C++ it has one clear remaining use that references cannot cover.

---

## 1. Passing an Address

The parameter is a pointer, so the caller passes `&x` rather than `x`, and the function uses `*p` to reach the object. Module 9 covers pointers properly; here they are simply a way of giving a function access to something.

![An address passed into the function and dereferenced to reach the caller's object](images/cpp-pass-by-pointer/1785588174826-622354412.png)

*The pointer itself is copied. What it points at is not.*

```cpp
#include <iostream>
using namespace std;

void increment(int* p) {
    (*p)++;                 // dereference, then increment
}

int main() {
    int x = 5;
    increment(&x);          // pass the address
    cout << x << endl;      // 6
    return 0;
}
```

Note the parentheses in `(*p)++`. Without them, `*p++` increments the pointer rather than the value, which is a genuine and easily missed bug.

---

## 2. Against a Reference

A reference is simpler wherever it applies. A pointer can be **null** and can be **reassigned** to point somewhere else, both of which are sometimes useful and are both extra things that can be wrong.

![A pointer that can be null and reseated compared with a reference that is always bound and never changes target](images/cpp-pass-by-pointer/1785588174827-483475463.png)

*Every extra capability a pointer has is also an extra failure mode.*

|  | Reference | Pointer |
|---|---|---|
| Can be null | No | Yes |
| Can be reseated | No | Yes |
| Syntax at the call | f(x) | f(&x) |
| Syntax inside | x | *p |
| Needs a null check | No | Yes |

---

## 3. The Null Check Is Mandatory

A reference is guaranteed to refer to something. A pointer parameter might be null, and dereferencing null is undefined behaviour, usually a crash. Any function taking a pointer has to decide what a null means and handle it.

![A pointer parameter checked for null before use, with an unchecked dereference crashing](images/cpp-pass-by-pointer/1785588174827-848778157.png)

*Either check it or document that null is not allowed. Assuming is not an option.*

```cpp
#include <iostream>
using namespace std;

void increment(int* p) {
    if (p == nullptr) return;    // decide what null means
    (*p)++;
}

int main() {
    int x = 5;
    increment(&x);
    increment(nullptr);          // safe, does nothing
    cout << x << endl;           // 6
    return 0;
}
```

> **Use nullptr, not NULL or 0**
>
> nullptr was added in C++11 and has a distinct type, so it cannot be mistaken for the integer zero during overload resolution. NULL is a macro for 0 and produces genuinely surprising results with overloaded functions.

---

## 4. It Is Visible at the Call Site

This is the one real advantage over a non-const reference. Writing `f(&x)` makes it obvious to anyone reading the call that `x` is being handed over for modification, where `f(x)` reveals nothing.

![An ampersand at the call site making it clear that the argument is being handed over for modification](images/cpp-pass-by-pointer/1785588174827-533614178.png)

*The call itself signals what is happening, which a reference cannot do.*

```cpp
#include <iostream>
using namespace std;

void byRef(int& n)   { n = 99; }
void byPtr(int* p)   { *p = 99; }

int main() {
    int a = 1, b = 1;

    byRef(a);     // does this change a? cannot tell from here
    byPtr(&b);    // the ampersand says yes

    cout << a << " " << b << endl;   // 99 99
    return 0;
}
```

Some style guides, including Google's, prefer pointers for output parameters for exactly this reason. Others prefer references everywhere and rely on `const` to mark the read-only ones. Both are defensible and consistency matters more than the choice.

---

## 5. When a Pointer Is Genuinely Required

The case a reference cannot cover is an **optional** argument. A reference must always be bound to something, so there is no way to express not supplied. A pointer expresses it naturally with `nullptr`.

![A genuinely optional argument requiring a pointer where null means absent, while a required argument suits a reference](images/cpp-pass-by-pointer/1785588174828-180259049.png)

*Optional is the one thing a reference cannot express.*

```cpp
#include <iostream>
#include <string>
using namespace std;

// errorMsg is optional: pass nullptr to ignore it
bool parse(const string& text, int& result, string* errorMsg = nullptr) {
    try {
        result = stoi(text);
        return true;
    } catch (...) {
        if (errorMsg) *errorMsg = "not a number: " + text;
        return false;
    }
}

int main() {
    int value;
    string err;

    if (!parse("abc", value, &err)) cout << err << endl;
    parse("abc", value);           // caller does not care why
    return 0;
}
```

Since C++17, `std::optional` covers many of these cases more expressively. A raw pointer parameter remains common in existing code and in interfaces shared with C.

---

## 6. Key Takeaways

- **Pass by pointer** hands the function an address, which it dereferences to reach the caller's object.
- A pointer **can be null and can be reseated**, where a reference is always bound to exactly one object.
- Any pointer parameter needs a **null check** or an explicit contract saying null is not allowed.
- The `&` at the call site makes modification **visible**, which a non-const reference cannot do.
- The one thing only a pointer can express is an **optional argument**, and prefer a reference everywhere else.

---
