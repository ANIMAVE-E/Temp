# String Methods

*C++ › Strings*

Source: https://algorithmxlr8.io/languages/cpp/module-11-strings/cpp-string-methods

`std::string` has a large interface, and about a dozen members cover almost everything you will do day to day.  
  
This topic groups them by what they are for: reading characters, searching, modifying, managing capacity and converting to and from numbers.

---

## 1. Accessing Characters

`operator[]` is unchecked and fast, `at()` throws on an invalid index, and `front()` and `back()` reach the ends without an index at all.

![The subscript operator being unchecked, at throwing on a bad index, and front and back reaching the ends](images/cpp-string-methods/1785589169759-290042615.png)

*Choose per access between speed and a check.*

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
using namespace std;

int main() {
    string s = "hello";

    cout << s[0] << endl;        // h, unchecked
    cout << s.at(1) << endl;      // e, checked
    cout << s.front() << endl;    // h
    cout << s.back() << endl;     // o

    try { s.at(100); }
    catch (const out_of_range& e) { cout << "out of range" << endl; }

    for (char c : s) cout << c << '-';
    cout << endl;
    return 0;
}
```

---

## 2. Searching

`find` returns the index of the first match, or the special value `string::npos` when there is none. Comparing against `npos` is how you test for not found, and forgetting to do so is a common bug.

![The find method returning an index when the target is present and npos when it is not](images/cpp-string-methods/1785589169759-904381224.png)

*npos is a very large number, not minus one, so the test must be explicit.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string s = "hello world";

    size_t pos = s.find("world");
    if (pos != string::npos) cout << "found at " << pos << endl;   // 6

    cout << s.find('o') << endl;         // 4, first
    cout << s.rfind('o') << endl;         // 7, last
    cout << s.find_first_of("aeiou") << endl;   // 1

    if (s.find("xyz") == string::npos) cout << "not found" << endl;

    // C++20
    cout << s.starts_with("hello") << endl;
    cout << s.contains("lo w") << endl;
    return 0;
}
```

> **npos is not minus one**
>
> string::npos is the largest possible size_t. Writing if (pos >= 0) is always true and is a real bug, because size_t is unsigned. Always compare against string::npos explicitly.

---

## 3. Modifying

`insert`, `erase`, `replace` and `substr` cover most editing. The first three modify in place; `substr` returns a new string and leaves the original alone.

![Insert, erase and replace modifying the string in place and possibly reallocating its buffer](images/cpp-string-methods/1785589169760-42020637.png)

*In place means the buffer may grow, and any c_str pointer becomes invalid.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string s = "hello world";

    cout << s.substr(6) << endl;        // world, a new string
    cout << s.substr(0, 5) << endl;      // hello

    s.insert(5, ",");                     // hello, world
    s.erase(0, 6);                         // world
    s.replace(0, 5, "there");              // there

    cout << s << endl;
    s.clear();
    cout << s.empty() << endl;             // 1
    return 0;
}
```

---

## 4. Size and Capacity

`size()` is how many characters there are; `capacity()` is how many the current buffer could hold. `reserve()` allocates in advance, which avoids repeated reallocation when you know roughly how large the result will be.

![Size counting present characters, capacity describing allocated space and reserve allocating in advance](images/cpp-string-methods/1785589169760-337214438.png)

*Growing a string repeatedly reallocates. Reserving once does not.*

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    string s;
    cout << s.size() << " " << s.capacity() << endl;

    s.reserve(1000);                       // one allocation up front
    for (int i = 0; i < 1000; i++) s += 'x';
    cout << s.size() << " " << s.capacity() << endl;

    s.resize(5);                            // truncate
    s.shrink_to_fit();                       // release spare capacity
    cout << s.size() << endl;                // 5
    return 0;
}
```

---

## 5. Converting To and From Numbers

`stoi`, `stod` and friends parse a string into a number and **throw** on failure. `to_string` goes the other way. These replace the error prone `atoi` and `sprintf` from C.

![Conversion functions turning strings into numbers and numbers into strings](images/cpp-string-methods/1785589169760-256279244.png)

*Both directions covered, with exceptions rather than silent zeroes on failure.*

```cpp
#include <iostream>
#include <string>
#include <stdexcept>
using namespace std;

int main() {
    cout << stoi("42") + 1 << endl;         // 43
    cout << stod("3.14") * 2 << endl;        // 6.28

    cout << to_string(42) + "!" << endl;     // 42!

    try { stoi("not a number"); }
    catch (const invalid_argument&) { cout << "bad input" << endl; }

    try { stoi("99999999999999999999"); }
    catch (const out_of_range&) { cout << "too large" << endl; }

    return 0;
}
```

`atoi` returns 0 for invalid input, which is indistinguishable from a valid zero. `stoi` throwing is a genuine improvement worth using.

---

## 6. Key Takeaways

- `operator[]` is **unchecked** and `at()` **throws**, and `front()` and `back()` reach the ends.
- `find` returns **string::npos** when there is no match, and that must be tested explicitly because `npos` is a huge unsigned value.
- `insert`, `erase` and `replace` modify in place; `substr` returns a **new string**.
- `reserve()` allocates in advance and **avoids repeated reallocation** when building a large string.
- `stoi` and `to_string` convert in both directions, and unlike `atoi` they **throw on bad input**.

---
