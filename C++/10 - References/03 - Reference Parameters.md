# Reference Parameters

*C++ › References*

Source: https://algorithmxlr8.io/languages/cpp/module-10-references/cpp-reference-parameters

Module 7 introduced pass by reference. This topic goes deeper, because reference parameters are the single most common use of references in real C++ and there are several distinct reasons to reach for them.  
  
The two big ones are modifying the caller's data and avoiding a copy, and they call for different signatures.

---

## 1. Modifying the Caller's Variable

A non-const reference parameter lets the function write to what the caller passed. This is how a function returns more than one thing, and how in-place operations like sorting are expressed.

![A reference parameter operating directly on the caller's variable so changes are visible outside](images/cpp-reference-parameters/1785589169381-468992277.png)

*There is no copy, so every write lands on the caller's object.*

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

void normalise(vector<int>& v) {
    sort(v.begin(), v.end());
    v.erase(unique(v.begin(), v.end()), v.end());
}

int main() {
    vector<int> data = {3, 1, 3, 2, 1};
    normalise(data);

    for (int n : data) cout << n << " ";
    cout << endl;        // 1 2 3
    return 0;
}
```

---

## 2. Avoiding a Copy

For anything larger than a few bytes, passing by value copies the whole object. A `const` reference passes an address instead and copies nothing, while still promising the function will not modify it.

![A const reference parameter avoiding a copy while a by value parameter duplicates the whole object](images/cpp-reference-parameters/1785589169383-475651017.png)

*The larger the object, the more this matters, and it is one word of difference.*

```cpp
#include <iostream>
#include <vector>
#include <string>
using namespace std;

int sumSlow(vector<int> v) {           // copies a million ints
    int t = 0; for (int n : v) t += n; return t;
}

int sumFast(const vector<int>& v) {     // copies nothing
    int t = 0; for (int n : v) t += n; return t;
}

int main() {
    vector<int> big(1000000, 1);
    cout << sumFast(big) << endl;
    return 0;
}
```

---

## 3. Output Parameters

A function can only return one value directly. A reference parameter is the traditional way to hand back a second, though modern C++ often prefers returning a `pair`, a `tuple` or a small struct instead.

![A function returning one value directly and delivering a second through a reference parameter](images/cpp-reference-parameters/1785589169384-932457082.png)

*One value comes back, the other is written into something the caller supplied.*

```cpp
#include <iostream>
#include <string>
#include <utility>
using namespace std;

// traditional: success by return, value by reference
bool tryParse(const string& text, int& out) {
    try { out = stoi(text); return true; }
    catch (...) { return false; }
}

// modern: return both
pair<bool, int> parse(const string& text) {
    try { return {true, stoi(text)}; }
    catch (...) { return {false, 0}; }
}

int main() {
    int value;
    if (tryParse("42", value)) cout << value << endl;

    auto [ok, n] = parse("7");        // structured binding
    if (ok) cout << n << endl;
    return 0;
}
```

---

## 4. const References Bind to Temporaries

A non-const reference can only bind to a named object, because writing to a temporary would be pointless. A `const` reference binds to temporaries and literals happily, which is what lets you call a function with an expression rather than a variable.

![A non const reference rejecting a temporary while a const reference binds to one](images/cpp-reference-parameters/1785589169384-882664020.png)

*Const promises not to write, so binding to something short lived is safe.*

```cpp
#include <iostream>
#include <string>
using namespace std;

void modify(int& n)          { n *= 2; }
void inspect(const int& n)   { cout << n << endl; }
void show(const string& s)   { cout << s << endl; }

int main() {
    int x = 5;
    modify(x);
    // modify(10);            // error: cannot bind to a temporary

    inspect(10);              // fine
    inspect(x * 3);           // fine
    show("a literal");        // fine, creates a temporary string

    return 0;
}
```

> **This is why const matters for usability**
>
> A function taking string& cannot be called with a literal. Taking const string& lets callers pass literals, temporaries and named variables alike.

---

## 5. The Call Site Gives Nothing Away

`f(x)` looks identical whether the parameter is by value, by reference or by const reference. Only the declaration says whether `x` can change, which makes marking parameters `const` a genuine documentation duty.

![A call site revealing nothing about whether the argument can change, leaving const as the only signal](images/cpp-reference-parameters/1785589169385-810448617.png)

*Since the call site is silent, the signature has to speak.*

```cpp
#include <iostream>
using namespace std;

void a(int n);          // cannot change x
void b(const int& n);   // cannot change x
void c(int& n);         // can change x

int main() {
    int x = 5;
    a(x);
    b(x);
    c(x);      // identical at the call site, very different in effect
    return 0;
}
```

- Small type, read only: **by value**
- Large type, read only: **const reference**
- Must be modified: **non-const reference**
- May be absent: **pointer**

---

## 6. Key Takeaways

- A **non-const reference parameter** lets a function modify the caller's variable and is how in-place operations work.
- A **const reference** avoids copying large objects while promising not to modify them.
- Reference parameters can serve as **output parameters**, though returning a pair or struct is often clearer.
- Only a **const reference binds to a temporary**, which is what lets callers pass literals and expressions.
- The **call site looks the same** in every case, so marking parameters const is what makes the signature honest.

---
