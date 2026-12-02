# Pass by Reference

*C++ › Functions*

Source: https://algorithmxlr8.io/languages/cpp/module-7-functions/cpp-pass-by-reference

**Pass by reference** gives the function another name for the caller's variable rather than a copy of it. Writing to the parameter writes to the original, and no copying happens at all.  
  
It solves both problems from the previous topic in one step: functions can now modify their arguments, and large objects can be passed without cost. Module 10 covers references in full; this topic is about using them as parameters.

---

## 1. Another Name for the Same Object

An `&` after the parameter's type makes it a reference. The parameter is not a new object, it is an alias, so the function is operating directly on whatever the caller passed.

![A reference parameter acting as another name for the caller's variable so changes reach the original](images/cpp-pass-by-reference/1785588174520-910511467.png)

*There is no second object. The parameter and the argument are the same thing.*

```cpp
#include <iostream>
using namespace std;

void increment(int& n) {
    n++;                    // changes the caller's variable
}

int main() {
    int x = 5;
    increment(x);
    cout << x << endl;      // 6
    return 0;
}
```

---

## 2. Now swap Works

The broken swap from the previous topic becomes correct with two extra characters. Each parameter refers to the caller's variable, so exchanging their values exchanges the originals.

![A swap function taking references and therefore exchanging the caller's actual variables](images/cpp-pass-by-reference/1785588174521-779710170.png)

*Two ampersands turn a function that does nothing into one that works.*

```cpp
#include <utility>
#include <iostream>
using namespace std;

void swapValues(int& a, int& b) {
    int temp = a;
    a = b;
    b = temp;
}

int main() {
    int x = 1, y = 2;
    swapValues(x, y);
    cout << x << " " << y << endl;   // 2 1

    // the standard library already provides this
    std::swap(x, y);
    return 0;
}
```

---

## 3. const Reference: No Copy, No Modification

A **const reference** is the most useful parameter form in C++. It avoids the copy, which matters for large objects, and the `const` promises the function will not modify the argument, restoring the guarantee that pass by value gave.

![A const reference avoiding a copy while preventing modification, giving both efficiency and safety](images/cpp-pass-by-reference/1785588174521-764849773.png)

*The efficiency of a reference with the safety of a value, which is why it is the default for large types.*

```cpp
#include <iostream>
#include <vector>
#include <string>
using namespace std;

// no copy, cannot modify: the right signature for reading
int sum(const vector<int>& v) {
    int total = 0;
    for (int n : v) total += n;
    return total;
}

void printName(const string& name) {
    cout << name << endl;
    // name = "x";     // error, and rightly so
}

int main() {
    vector<int> nums(1000000, 1);
    cout << sum(nums) << endl;
    return 0;
}
```

A const reference also binds to temporaries, so `printName("literal")` works. A non-const reference does not, which is occasionally confusing and is a deliberate safety rule.

---

## 4. The Call Site Looks Identical

This is the genuine downside. `f(x)` looks exactly the same whether `f` takes its parameter by value or by non-const reference, so a reader cannot tell from the call whether `x` might change. Only the signature says.

![A call site looking identical for both by value and by reference, with only the signature revealing whether the argument can change](images/cpp-pass-by-reference/1785588174521-416510395.png)

*Nothing at the call site distinguishes them, which is why const matters so much.*

```cpp
#include <iostream>
using namespace std;

void a(int n);
void b(int& n);

int main() {
    int x = 5;
    a(x);      // x cannot change
    b(x);      // x might change, and the call looks the same
    return 0;
}
```

> **Use const everywhere you can**
>
> Marking every reference parameter const unless the function genuinely modifies it turns the signature into reliable documentation. A non-const reference then becomes a visible signal that something is being changed.

---

## 5. Never Return a Reference to a Local

A local variable is destroyed when the function returns. Returning a reference to one leaves the caller holding a reference to memory that no longer exists, which is undefined behaviour and frequently appears to work in testing.

![A reference returned to a local variable that is destroyed on return, leaving a dangling reference](images/cpp-pass-by-reference/1785588174522-776993803.png)

*The reference outlives what it refers to, which is the whole problem.*

```cpp
#include <iostream>
#include <vector>
using namespace std;

// broken: result is gone by the time the caller uses it
// int& bad() {
//     int result = 42;
//     return result;
// }

// fine: the parameter outlives the call
int& elementAt(vector<int>& v, size_t i) {
    return v[i];
}

int main() {
    vector<int> nums = {1, 2, 3};
    elementAt(nums, 1) = 99;
    cout << nums[1] << endl;    // 99
    return 0;
}
```

Returning a reference is safe when the referred-to object outlives the call, which is why `elementAt` works. Module 10 covers this rule in more detail.

---

## 6. Key Takeaways

- **Pass by reference** makes the parameter another name for the caller's variable, with no copy and no separate object.
- It is what lets a function **modify its arguments**, which is why a correct swap needs it.
- **const reference** is the best default for large types: no copy, and a promise not to modify.
- The **call site looks identical** to pass by value, so const is what makes the signature honest.
- Never **return a reference to a local**, because the local is destroyed when the function returns.

---
