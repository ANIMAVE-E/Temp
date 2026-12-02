# std::string Basics

*C++ › Strings*

Source: https://algorithmxlr8.io/languages/cpp/module-11-strings/cpp-std-string-basics

`std::string` is a class that owns and manages a sequence of characters. It grows as needed, frees its own memory, knows its own length and compares by content.  
  
Every one of those is a direct answer to a problem from the previous topic. In new C++ code there is essentially no reason to reach for a raw character array.

---

## 1. It Manages Its Own Memory

A `std::string` allocates whatever storage it needs, reallocates when it grows and releases the memory when it goes out of scope. There is no buffer to size in advance and nothing to free.

![A string owning its buffer, growing automatically and releasing its memory on destruction](images/cpp-std-string-basics/1785589169757-336733030.png)

*The whole memory management problem disappears into the class.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string s = "hello";
    s += " world";                 // grows automatically
    s += ", and quite a lot more text besides";

    cout << s << endl;
    cout << s.size() << endl;

    return 0;
}   // memory released here, automatically
```

---

## 2. Length Is Stored

`size()` returns a value the string already holds, so it is constant time. That single difference removes the accidental quadratic loops that `strlen` causes.

![A string returning its stored length in constant time compared with strlen counting each call](images/cpp-std-string-basics/1785589169758-667164585.png)

*Stored against computed, and in a loop condition that difference is enormous.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string s = "hello world";

    cout << s.size()   << endl;   // 11, constant time
    cout << s.length() << endl;    // identical, both names exist
    cout << s.empty()  << endl;    // 0

    for (size_t i = 0; i < s.size(); i++) { }   // no penalty at all

    return 0;
}
```

---

## 3. Short String Optimisation

Most standard library implementations store short strings **inside the string object itself** rather than on the heap. That means a short string costs no allocation at all, which is why `std::string` is fast enough for everyday use.

![A short string stored inside the object while a longer one requires a heap allocation](images/cpp-std-string-basics/1785589169758-478775445.png)

*Below a threshold, typically fifteen characters, there is no allocation to pay for.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    cout << sizeof(string) << endl;    // typically 32 bytes

    string small = "short";             // no allocation, stored inline
    string large(1000, 'x');            // heap allocated

    cout << small.capacity() << endl;    // around 15 on libstdc++
    cout << large.capacity() << endl;    // at least 1000

    return 0;
}
```

> **It is an implementation detail**
>
> The standard does not require it and every mainstream implementation does it. The threshold differs, so do not write code that depends on a particular capacity.

---

## 4. Talking to C APIs

`c_str()` returns a null terminated `const char*` pointing at the string's internal buffer. It is how you pass a `std::string` to a function that expects a C string, and the pointer becomes invalid as soon as the string is modified.

![The c_str method producing a null terminated pointer that becomes invalid once the string changes](images/cpp-std-string-basics/1785589169758-721139957.png)

*The pointer is borrowed. Modifying the string can reallocate and invalidate it.*

```cpp
#include <iostream>
#include <string>
#include <cstdio>
using namespace std;

int main() {
    string path = "/tmp/data.txt";

    FILE* f = fopen(path.c_str(), "r");    // C API needs a const char*
    if (f) fclose(f);

    const char* p = path.c_str();
    path += "/more";                        // may reallocate
    // cout << p;                             // p may now dangle

    cout << path.data() << endl;             // same thing, since C++11
    return 0;
}
```

---

## 5. Operators Do What You Expect

`==` compares contents, `+` concatenates, and `<` orders lexicographically. All of these are what the C string equivalents required a function call to achieve.

![Equality comparing contents, plus concatenating and less than ordering lexicographically](images/cpp-std-string-basics/1785589169759-248073338.png)

*The operators mean what they look like they mean, which char* never managed.*

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
using namespace std;

int main() {
    string a = "hello";
    string b = "hello";

    cout << (a == b) << endl;         // 1, contents
    cout << (a + " world") << endl;    // hello world
    cout << ("apple" < string("banana")) << endl;   // 1

    vector<string> v = {"pear", "apple", "fig"};
    sort(v.begin(), v.end());          // works because < is defined
    for (const auto& s : v) cout << s << " ";
    cout << endl;
    return 0;
}
```

---

## 6. Key Takeaways

- **std::string** owns its buffer, grows automatically and releases its memory when it goes out of scope.
- The **length is stored**, so `size()` is constant time and cannot cause an accidental quadratic loop.
- **Short string optimisation** stores short strings inside the object, so they cost no allocation.
- `c_str()` gives a null terminated pointer for C APIs, and it is **invalidated by modifying the string**.
- `==`, `+` and `<` all **work on contents**, which is what makes strings usable in containers and algorithms.

---
