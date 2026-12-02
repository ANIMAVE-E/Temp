# const with Pointers

*C++ › Pointers*

Source: https://algorithmxlr8.io/languages/cpp/module-9-pointers/cpp-const-with-pointers

A pointer involves two things: the pointer itself and the object it points at. `const` can apply to either or both, which gives three distinct declarations that look almost identical.  
  
Getting them straight matters because `const` on a parameter is how a function documents and enforces what it will not touch.

---

## 1. Three Combinations

`const int* p` means the **value** is const. `int* const p` means the **pointer** is const. `const int* const p` means both.

![Const applying to the pointed-to value, to the pointer itself, or to both](images/cpp-const-with-pointers/1785588605903-905335404.png)

*Where the const sits relative to the asterisk decides which thing it protects.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int a = 1, b = 2;

    const int* p1 = &a;      // value const
    // *p1 = 5;               // error
    p1 = &b;                  // fine

    int* const p2 = &a;       // pointer const
    *p2 = 5;                   // fine
    // p2 = &b;                // error

    const int* const p3 = &a;  // both const
    // *p3 = 5;                // error
    // p3 = &b;                // error

    return 0;
}
```

---

## 2. Read the Declaration Right to Left

The reliable trick is to read the declaration from the variable name outwards, right to left. `int* const p` reads as p is a const pointer to int, and `const int* p` reads as p is a pointer to a const int.

![Reading a declaration from the name outwards to the left to determine what the const applies to](images/cpp-const-with-pointers/1785588605904-822307520.png)

*Start at the name and work outwards. It works for every declaration, however tangled.*

```cpp
// read from the name, leftwards
const int* p1;        // p1 is a pointer to an int that is const
int const* p2;        // identical to p1
int* const p3;        // p3 is a const pointer to an int
const int* const p4;  // p4 is a const pointer to a const int
```

> **const int and int const are the same**
>
> The const may sit on either side of the type it applies to. Writing int const* rather than const int* makes the right to left rule work uniformly, which is why some style guides prefer it.

---

## 3. const on Parameters

This is where it matters day to day. A `const` pointer parameter tells callers the function will not modify what they passed, and the compiler enforces it rather than trusting the comment.

![A const pointer parameter promising not to modify the data and allowing literals to be passed](images/cpp-const-with-pointers/1785588605904-447681222.png)

*The signature becomes a promise the compiler checks.*

```cpp
#include <iostream>
using namespace std;

size_t length(const char* s) {          // will not modify s
    size_t n = 0;
    while (s[n]) n++;
    // s[0] = 'x';                        // error, correctly
    return n;
}

void toUpper(char* s) {                   // will modify s
    for (size_t i = 0; s[i]; i++)
        if (s[i] >= 'a' && s[i] <= 'z') s[i] -= 32;
}

int main() {
    cout << length("hello") << endl;      // literal, needs const
    char buf[] = "hello";
    toUpper(buf);
    cout << buf << endl;                    // HELLO
    return 0;
}
```

Note that a string literal cannot be passed to `char*`. Literals are const, and the function that modifies its argument must take a modifiable buffer.

---

## 4. Conversions Only Go One Way

A `int*` converts to `const int*` implicitly, because adding a restriction is always safe. The reverse throws a guarantee away and requires an explicit `const_cast`.

![A non const pointer converting to a const one implicitly while the reverse requires an explicit cast](images/cpp-const-with-pointers/1785588605904-319848054.png)

*Adding const is free. Removing it has to be deliberate and visible.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int x = 5;
    int* p = &x;

    const int* cp = p;          // fine, adding const
    // int* back = cp;           // error, would silently remove it

    int* forced = const_cast<int*>(cp);   // legal, and a warning sign
    *forced = 10;

    const int y = 5;
    // modifying y through a const_cast is undefined behaviour

    return 0;
}
```

`const_cast` on something that was genuinely declared `const` is undefined behaviour. Its only legitimate use is removing const from something that was not const to begin with, usually to call a badly written older API.

---

## 5. Make It const by Default

The practical rule is to mark everything `const` unless there is a reason not to. It costs nothing at runtime, it lets the compiler catch mistakes, and it turns the signature into documentation that cannot go out of date.

![Marking things const by default so the compiler catches mistakes and the signature documents intent](images/cpp-const-with-pointers/1785588605904-481891517.png)

*The cost is one word. The benefit is a check that never lapses.*

```cpp
#include <iostream>
#include <vector>
#include <string>
using namespace std;

// reads only: const everywhere it can go
int countChar(const string& text, char target) {
    int count = 0;
    for (const char c : text) if (c == target) count++;
    return count;
}

// modifies: the absence of const is now meaningful
void appendSuffix(string& text, const string& suffix) {
    text += suffix;
}

int main() {
    string s = "hello";
    cout << countChar(s, 'l') << endl;   // 2
    appendSuffix(s, "!");
    cout << s << endl;                     // hello!
    return 0;
}
```

---

## 6. Key Takeaways

- `const int* p` makes the **value** const, `int* const p` makes the **pointer** const, and both together makes neither changeable.
- Read a declaration **right to left from the name** to work out what the const applies to.
- `const` on a parameter is a **compiler enforced promise** not to modify the caller's data.
- Adding const converts **implicitly**; removing it needs an explicit `const_cast`, which is a warning sign.
- Make everything **const by default**, so that the absence of const carries real meaning.

---
