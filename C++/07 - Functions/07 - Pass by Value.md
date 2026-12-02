# Pass by Value

*C++ › Functions*

Source: https://algorithmxlr8.io/languages/cpp/module-7-functions/cpp-pass-by-value

**Pass by value** is what C++ does by default. The argument is copied into the parameter, so the function works on its own private duplicate and the caller's variable is untouched whatever the function does to it.  
  
That isolation is the feature. It is also a cost, and knowing when the cost matters is what this topic is really about.

---

## 1. The Function Gets a Copy

When the call happens, the argument's value is copied into the parameter. From that point they are two separate objects that happen to have started out equal.

![An argument copied into the parameter so the function operates on a duplicate rather than the original](images/cpp-pass-by-value/1785588174518-969206005.png)

*Two separate objects from the moment the call begins.*

```cpp
#include <iostream>
using namespace std;

void increment(int n) {
    n++;                     // changes the copy
    cout << "inside: " << n << endl;
}

int main() {
    int x = 5;
    increment(x);
    cout << "outside: " << x << endl;   // still 5
    return 0;
}
```

---

## 2. The Isolation Is Valuable

Because the function cannot reach the caller's variable, reading a call site tells you something definite: whatever else happens, `x` is unchanged afterwards. That guarantee makes code much easier to reason about, and it is the reason pass by value is the sensible default.

![A function unable to modify the caller's variable, making the call site easy to reason about](images/cpp-pass-by-value/1785588174519-683428949.png)

*You can read the call and know the variable survives it unchanged.*

```cpp
#include <iostream>
using namespace std;

int doubled(int n) {
    n *= 2;
    return n;
}

int main() {
    int value = 21;
    int result = doubled(value);

    cout << value << " " << result << endl;   // 21 42
    return 0;
}
```

---

## 3. The Copy Is Not Always Cheap

Copying an `int` is a single machine instruction. Copying a `vector` of a million elements allocates memory and copies a million values, and if that happens inside a loop the program becomes unusable.

![A small integer copying for free while a large container copies its entire contents](images/cpp-pass-by-value/1785588174519-768357941.png)

*The cost is proportional to what the type contains, not to how the call looks.*

```cpp
#include <iostream>
#include <vector>
#include <string>
using namespace std;

// copies the whole vector on every call
int sumSlow(vector<int> v) {
    int total = 0;
    for (int n : v) total += n;
    return total;
}

// no copy at all
int sumFast(const vector<int>& v) {
    int total = 0;
    for (int n : v) total += n;
    return total;
}

int main() {
    vector<int> big(1000000, 1);
    cout << sumFast(big) << endl;
    return 0;
}
```

> **The compiler cannot save you here**
>
> A by value parameter is part of the function's interface, so the copy has to happen. Changing it to a const reference is a one word change and can be the difference between milliseconds and seconds.

---

## 4. Why swap Cannot Work by Value

The classic demonstration is a swap function. Written with by value parameters it compiles, runs, swaps its two copies and has no effect whatsoever on the caller's variables.

![A swap function operating on copies, leaving the caller's variables in their original order](images/cpp-pass-by-value/1785588174520-971726009.png)

*It does swap something. Just not anything the caller can see.*

```cpp
#include <iostream>
using namespace std;

void swapBroken(int a, int b) {
    int temp = a;
    a = b;
    b = temp;
}

int main() {
    int x = 1, y = 2;
    swapBroken(x, y);
    cout << x << " " << y << endl;    // 1 2, unchanged
    return 0;
}
```

Fixing this needs pass by reference or pass by pointer, which are the next two topics. It is the standard motivating example for both.

---

## 5. When to Use It

Pass by value for small types that are cheap to copy, and for cases where the function genuinely wants its own modifiable copy. Everything large, and everything that must be modified in place, wants a reference.

![Small cheap types suiting pass by value while large types or those needing modification suit a reference](images/cpp-pass-by-value/1785588174520-838346114.png)

*Roughly: if it fits in a register or two, copy it.*

| Type | Pass as |
|---|---|
| int, double, char, bool | By value |
| A small struct of two or three ints | By value |
| std::string, std::vector, large objects | const reference |
| Anything the function must modify | Reference or pointer |
| An optional argument that may be absent | Pointer |

---

## 6. Key Takeaways

- **Pass by value** copies the argument into the parameter, so the function works on its own duplicate.
- The **isolation** it provides makes call sites easy to reason about, which is why it is the default.
- The copy costs whatever the type costs to copy, and for large containers that is **expensive**.
- A function taking parameters by value **cannot modify the caller's variables**, which is why a by value swap does nothing.
- Use it for **small, cheap types**, and use a const reference for anything large.

---
