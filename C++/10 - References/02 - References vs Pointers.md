# References vs Pointers

*C++ › References*

Source: https://algorithmxlr8.io/languages/cpp/module-10-references/cpp-references-vs-pointers

Both give you access to an object you do not own. They overlap enough that choosing between them feels arbitrary until you see the differences laid out.  
  
The short answer is: use a reference unless you need something only a pointer can do. This topic covers what those things are.

---

## 1. The Differences That Matter

Every practical difference comes from two properties. A reference is **always bound** and **never rebound**. A pointer is neither.

![A reference always bound and fixed compared with a pointer that is nullable and rebindable](images/cpp-references-vs-pointers/1785589168337-799569667.png)

*Two properties, and every other difference follows from them.*

|  | Reference | Pointer |
|---|---|---|
| Must be initialised | Yes | No |
| Can be null | No | Yes |
| Can be rebound | No | Yes |
| Has its own address | No | Yes |
| Arithmetic | No | Yes |
| Can be stored in a container | No | Yes |

---

## 2. Syntax at the Point of Use

A reference is used exactly like the object it refers to. A pointer needs `*` to read through and `&` at the call site, which is more visible and more noise.

![A reference used directly like the object while a pointer requires dereference and address of operators](images/cpp-references-vs-pointers/1785589168337-991487567.png)

*The reference disappears into the code. The pointer is always visible.*

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Person { string name; int age; };

void byRef(Person& p) {
    p.age++;                 // natural
}

void byPtr(Person* p) {
    if (!p) return;
    p->age++;                 // arrow, plus a null check
}

int main() {
    Person asha{"Asha", 24};
    byRef(asha);
    byPtr(&asha);
    cout << asha.age << endl;   // 26
    return 0;
}
```

---

## 3. Choosing Between Them

Use a reference when the thing is always present and never changes. Use a pointer when it might be absent, or when it needs to be reseated during its lifetime.

![A reference suiting an always present fixed target and a pointer suiting an optional or reseatable one](images/cpp-references-vs-pointers/1785589168337-817933425.png)

*Ask whether it could be absent, and whether it needs to change what it refers to.*

- A parameter that is always supplied: **reference**
- A parameter that may be absent: **pointer**, or `std::optional`
- A member that always refers to one collaborator: **reference**
- A member that changes what it points at: **pointer**
- Something stored in a container: **pointer**
- Ownership of a heap object: **smart pointer**

---

## 4. They Compile to the Same Thing

A reference is typically implemented as an address, exactly like a pointer. There is no runtime cost to preferring one over the other, so the choice is entirely about what the code communicates and what the compiler can check.

![References and pointers both compiling down to an address with no runtime difference between them](images/cpp-references-vs-pointers/1785589168337-793195236.png)

*The difference is what the compiler enforces, not what the CPU does.*

```cpp
#include <iostream>
using namespace std;

void a(int& r)  { r = 42; }
void b(int* p)  { *p = 42; }

int main() {
    int x = 0, y = 0;
    a(x);
    b(&y);
    cout << x << " " << y << endl;    // 42 42
    return 0;
}
```

The generated assembly for these two functions is usually identical. What differs is that the reference version cannot be handed a null and cannot be pointed elsewhere.

---

## 5. References Cannot Go in Containers

A container needs to store, assign and copy its elements, and references cannot be assigned or default constructed. This is the most common practical reason to reach for a pointer.

![A container of references being impossible while pointers and reference wrappers work](images/cpp-references-vs-pointers/1785589168338-936952109.png)

*Containers need assignable elements, and a reference is not one.*

```cpp
#include <iostream>
#include <vector>
#include <functional>
using namespace std;

int main() {
    int a = 1, b = 2;

    // vector<int&> bad;                     // error

    vector<int*> ptrs = {&a, &b};             // fine
    *ptrs[0] = 99;

    vector<reference_wrapper<int>> refs = {a, b};   // also fine
    refs[1].get() = 88;

    cout << a << " " << b << endl;             // 99 88
    return 0;
}
```

`std::reference_wrapper` is a small object that holds a reference and is assignable, which is how you get reference semantics into a container when you need them.

---

## 6. Key Takeaways

- A reference is **always bound and never rebound**. A pointer is neither, and every other difference follows.
- A reference is **used like the object itself**, where a pointer needs dereferencing and a null check.
- Prefer a **reference** when the target is always present and fixed, and a **pointer** when it may be absent or must change.
- They compile to **the same machine code**, so the choice is about clarity and compiler enforcement.
- **Containers cannot hold references**, which is why pointers or `std::reference_wrapper` are used there.

---
