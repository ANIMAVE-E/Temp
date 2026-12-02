# String Concatenation and Comparison

*C++ › Strings*

Source: https://algorithmxlr8.io/languages/cpp/module-11-strings/cpp-string-concatenation-and-comparison

Joining strings and comparing them are the two things you do with strings most often. Both look trivial and both have a performance trap and a correctness trap worth knowing about.

---

## 1. Two Ways to Join

`a + b` produces a **new** string, leaving both operands untouched. `a += b` appends to `a` in place, reusing its buffer where there is room.

![The plus operator producing a new string while plus equals appends in place](images/cpp-string-concatenation-and-comparison/1785589170033-938703883.png)

*One allocates a result. The other usually does not allocate at all.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string a = "hello";
    string b = " world";

    string c = a + b;      // new string, a and b unchanged
    a += b;                 // a is modified in place

    a.append("!");          // same as +=
    a.push_back('?');        // one character

    cout << c << endl;       // hello world
    cout << a << endl;       // hello world!?
    return 0;
}
```

---

## 2. Building in a Loop

Using `+` repeatedly in a loop allocates a new string on every iteration and copies everything accumulated so far, which is quadratic. `+=` reuses the buffer and grows it geometrically, which is amortised linear.

![Repeated use of plus creating a new string each iteration while plus equals reuses and grows one buffer](images/cpp-string-concatenation-and-comparison/1785589170033-602232954.png)

*The difference is quadratic against linear, which on ten thousand iterations is very visible.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    // quadratic: a new string and a full copy each time
    string slow;
    for (int i = 0; i < 10000; i++) slow = slow + "x";

    // amortised linear
    string fast;
    fast.reserve(10000);          // better still: one allocation
    for (int i = 0; i < 10000; i++) fast += "x";

    cout << fast.size() << endl;
    return 0;
}
```

> **Reserve when you know the size**
>
> If you can estimate the final length, calling reserve first removes the reallocation entirely. It is one line and on large strings it is a measurable win.

---

## 3. Two Literals Cannot Be Added

`"a" + "b"` does not compile, because both operands are `const char*` and there is no `+` for two pointers. At least one side has to be a `std::string`.

![Two string literals failing to concatenate while converting one to a string makes it work](images/cpp-string-concatenation-and-comparison/1785589170034-709693059.png)

*The operator is defined on std::string, and two literals are just two pointers.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    // string bad = "hello" + " world";        // error

    string a = string("hello") + " world";      // fine
    string b = "hello" + string(" world");      // fine

    using namespace std::string_literals;
    string c = "hello"s + " world";              // C++14 literal suffix

    string d = "hello" " world";                 // adjacent literals, no +

    cout << a << endl;
    return 0;
}
```

The last line is worth knowing: adjacent string literals are joined by the compiler, which is how long literals are split across lines.

---

## 4. Comparison Is Lexicographic

`<` compares character by character until the first difference decides the result. If one string is a prefix of the other, the shorter one comes first. This is what makes strings sortable.

![Two strings compared character by character with the first difference deciding the order](images/cpp-string-concatenation-and-comparison/1785589170034-927314849.png)

*Dictionary order, decided by the first position where they differ.*

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;

int main() {
    cout << (string("apple") < "banana") << endl;   // 1
    cout << (string("app") < "apple") << endl;       // 1, prefix is shorter
    cout << (string("hello") == "hello") << endl;    // 1

    vector<string> v = {"pear", "apple", "fig"};
    sort(v.begin(), v.end());
    for (const auto& s : v) cout << s << " ";
    cout << endl;      // apple fig pear
    return 0;
}
```

---

## 5. Case Sensitivity

Comparison uses character codes, so every uppercase letter sorts before every lowercase one. `"Apple"` and `"apple"` are not equal, and `"Zebra"` sorts before `"apple"`, which is rarely what a user expects.

![Case sensitive comparison placing capitals before lowercase, requiring normalisation for user facing order](images/cpp-string-concatenation-and-comparison/1785589170034-650117158.png)

*ASCII order is not alphabetical order as a person would expect it.*

```cpp
#include <iostream>
#include <string>
#include <algorithm>
#include <cctype>
using namespace std;

string toLower(string s) {
    transform(s.begin(), s.end(), s.begin(),
              [](unsigned char c) { return tolower(c); });
    return s;
}

int main() {
    cout << (string("Apple") == "apple") << endl;    // 0
    cout << (string("Zebra") < "apple") << endl;      // 1, surprising

    cout << (toLower("Apple") == toLower("APPLE")) << endl;   // 1
    return 0;
}
```

Note the `unsigned char` cast in the lambda. Passing a negative `char` to `tolower` is undefined behaviour, which bites on non-ASCII input.

---

## 6. Key Takeaways

- `+` produces a **new string** while `+=` appends in place, reusing the existing buffer.
- Building a string with `+` in a loop is **quadratic**. Use `+=`, and `reserve` when the size is known.
- **Two string literals cannot be added**, because both are pointers. Make one a `std::string` or use the `s` suffix.
- Comparison is **lexicographic**, deciding on the first differing character, with a prefix sorting first.
- Comparison is **case sensitive** and follows character codes, so capitals sort before lowercase.

---
