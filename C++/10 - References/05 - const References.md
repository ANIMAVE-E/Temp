# const References

*C++ › References*

Source: https://algorithmxlr8.io/languages/cpp/module-10-references/cpp-const-references

A `const` reference combines the efficiency of a reference with the safety of a value. It is the most useful single construct in C++ parameter passing, and it deserves a topic of its own.  
  
It has one property that surprises people and is genuinely useful: binding a temporary to a const reference *extends the temporary's lifetime*.

---

## 1. Three Properties at Once

A `const T&` copies nothing, cannot modify what it refers to, and accepts temporaries as well as named objects. No other parameter form gives you all three.

![A const reference providing no copying, no modification and binding to temporaries](images/cpp-const-references/1785589169566-996101288.png)

*Three separate benefits from one declaration.*

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

void show(const string& s) {
    cout << s << endl;
    // s += "x";        // error, cannot modify
}

int main() {
    string named = "hello";
    show(named);           // no copy
    show("literal");       // temporary, still fine
    show(named + "!");     // temporary from an expression
    return 0;
}
```

---

## 2. Lifetime Extension

Normally a temporary is destroyed at the end of the full expression that created it. Binding it to a `const` reference **extends its life** to match the reference, which is what makes passing a temporary safe.

![A temporary bound to a const reference living as long as that reference rather than being destroyed immediately](images/cpp-const-references/1785589169567-795685647.png)

*The compiler keeps the temporary alive because something is still referring to it.*

```cpp
#include <iostream>
#include <string>
using namespace std;

string makeGreeting() { return "hello"; }

int main() {
    const string& r = makeGreeting();    // temporary lives as long as r
    cout << r << endl;                    // safe

    // string& bad = makeGreeting();      // error, non-const cannot bind

    return 0;
}   // temporary destroyed here
```

> **It does not extend through a function return**
>
> Returning a const reference to a temporary does not keep it alive past the return. Lifetime extension applies to direct binding, not to a reference passed back out.

---

## 3. Not for Small Types

For an `int` or a `double`, a reference is an address, which is the same size or larger than the value itself and adds an indirection. Passing small built-in types by value is both simpler and faster.

![Small built in types being cheaper by value while large objects benefit from a const reference](images/cpp-const-references/1785589169568-611273963.png)

*The reference costs an address plus a dereference, which for an int is a net loss.*

```cpp
#include <string>
#include <vector>
using namespace std;

void good1(int n);                       // by value, correct
void good2(const string& s);              // const ref, correct
void good3(const vector<int>& v);         // const ref, correct

void odd1(const int& n);                  // works, pointlessly indirect
void odd2(string s);                      // copies for no reason

// rule of thumb: by value if it fits in two registers
```

| Type | Pass as |
|---|---|
| int, double, char, bool | By value |
| Small struct, a few bytes | By value |
| std::string, std::vector | const reference |
| Any class with a non-trivial copy | const reference |
| Something the function will keep a copy of | By value, then move |

---

## 4. Hidden Conversions

A `const T&` parameter accepts anything convertible to `T`, and the conversion creates a temporary. That is convenient and it means a call that looks free can quietly allocate.

![A literal being converted into a temporary object to bind to a const reference parameter](images/cpp-const-references/1785589169568-611617421.png)

*The conversion is silent, and for a string in a loop it is a real cost.*

```cpp
#include <iostream>
#include <string>
#include <string_view>
using namespace std;

void takesString(const string& s) { }
void takesView(string_view s) { }

int main() {
    const char* raw = "hello";

    for (int i = 0; i < 1000000; i++) {
        takesString(raw);      // constructs a temporary string each time
        takesView(raw);         // no allocation at all
    }
    return 0;
}
```

`std::string_view`, added in C++17, is a non-owning view of character data. For a parameter that only reads a string, it avoids the conversion entirely.

---

## 5. In Range-Based Loops

The same reasoning applies inside a loop. `const auto&` as the loop variable avoids copying every element, which for a container of strings or structs is the difference between a fast loop and a slow one.

![A const reference loop variable avoiding a copy per element where a by value variable copies each one](images/cpp-const-references/1785589169568-845215302.png)

*One copy per element, multiplied by however many elements there are.*

```cpp
#include <iostream>
#include <vector>
#include <string>
using namespace std;

int main() {
    vector<string> names(100000, "a fairly long name here");

    for (const auto& n : names) { }    // no copies
    for (auto n : names) { }            // 100,000 string copies
    for (auto& n : names) n += "!";     // modifying, no copies

    return 0;
}
```

The habit worth forming is `const auto&` by default, `auto&` when modifying, and plain `auto` only for small types or when a copy is genuinely wanted.

---

## 6. Key Takeaways

- A **const reference** copies nothing, cannot modify, and binds to temporaries as well as named objects.
- Binding a temporary to a const reference **extends its lifetime** to match the reference.
- Use it for **large types**. Small built-in types are cheaper and simpler passed by value.
- It accepts **implicit conversions**, which silently create temporaries. `std::string_view` avoids that for string parameters.
- `const auto&` is the right default in a **range-based for loop**, avoiding a copy per element.

---
