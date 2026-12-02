# Returning References

*C++ › References*

Source: https://algorithmxlr8.io/languages/cpp/module-10-references/cpp-returning-references

A function can return a reference as well as take one. It avoids a copy on the way out, and it lets the call itself appear on the left of an assignment.  
  
It also has one way to go badly wrong, and that failure mode, the dangling reference, is worth understanding before using the feature at all.

---

## 1. When It Is Safe

Returning a reference is safe when the referred-to object **outlives the call**. That covers members of an object the caller owns, elements of a container, and anything passed in as a parameter.

![A reference returned to a member of an object that continues to exist after the call](images/cpp-returning-references/1785589169386-812865018.png)

*The object survives the call, so the reference stays valid.*

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class Person {
    string name_;
public:
    Person(string n) : name_(move(n)) {}
    const string& name() const { return name_; }   // member outlives the call
};

int& elementAt(vector<int>& v, size_t i) {
    return v[i];                                     // caller owns v
}

int main() {
    Person p("Asha");
    cout << p.name() << endl;

    vector<int> nums = {1,2,3};
    elementAt(nums, 1) = 99;
    cout << nums[1] << endl;                          // 99
    return 0;
}
```

---

## 2. The Dangling Reference

A local variable is destroyed when the function returns. A reference to it then refers to memory that has been reclaimed, and using it is **undefined behaviour**.

![A local variable destroyed on return leaving the returned reference pointing at reclaimed memory](images/cpp-returning-references/1785589169386-961568107.png)

*The reference outlives the object, which is the definition of dangling.*

```cpp
#include <iostream>
using namespace std;

// int& broken() {
//     int result = 42;
//     return result;          // result dies here
// }

int fine() {
    int result = 42;
    return result;              // returns a copy, perfectly safe
}

int main() {
    // int& r = broken();       // r refers to nothing
    // cout << r << endl;        // undefined behaviour

    cout << fine() << endl;      // 42
    return 0;
}
```

> **It often appears to work**
>
> The memory is not immediately overwritten, so the value frequently reads back correctly during testing and produces garbage in production. Compilers warn about the obvious cases with -Wall, and not about all of them.

---

## 3. The Call Becomes Assignable

A function returning a non-const reference produces an **lvalue**, meaning the call can appear on the left of an assignment. This is how `v[i] = x` works on a `vector`.

![A function returning a reference producing an lvalue that can be assigned to](images/cpp-returning-references/1785589169387-835446233.png)

*Returning a reference is what makes subscripting a container assignable.*

```cpp
#include <iostream>
#include <vector>
using namespace std;

class Grid {
    vector<int> data_;
    size_t cols_;
public:
    Grid(size_t r, size_t c) : data_(r * c, 0), cols_(c) {}
    int& at(size_t r, size_t c) { return data_[r * cols_ + c]; }
};

int main() {
    Grid g(3, 4);
    g.at(1, 2) = 7;                 // works because at returns int&
    cout << g.at(1, 2) << endl;      // 7
    return 0;
}
```

---

## 4. const or Not

Returning a non-const reference gives callers permission to modify your internal state. Returning a `const` reference gives them efficient read access and nothing more, which is usually what a getter should do.

![A const reference return allowing reading only while a non const return allows modification of the member](images/cpp-returning-references/1785589169388-49046896.png)

*Returning non-const is handing out a key to your internals.*

```cpp
#include <iostream>
#include <string>
using namespace std;

class Account {
    string owner_;
    double balance_;
public:
    Account(string o, double b) : owner_(move(o)), balance_(b) {}

    const string& owner() const { return owner_; }      // read only
    double balance() const { return balance_; }          // small, by value

    // double& balance() { return balance_; }            // lets anyone set it
    void deposit(double amount) { balance_ += amount; }   // controlled instead
};

int main() {
    Account a("Asha", 100.0);
    cout << a.owner() << endl;
    // a.owner() = "someone else";     // error, correctly
    a.deposit(50);
    cout << a.balance() << endl;         // 150
    return 0;
}
```

---

## 5. Enabling Chaining

Returning a reference to the object itself is what makes chained calls work. `cout << a << b` works because each insertion returns the stream, and the same technique gives fluent interfaces on your own classes.

![An operator returning a reference to the stream so the next insertion can continue from it](images/cpp-returning-references/1785589169388-809326540.png)

*Each call hands back the object, so the next call has something to act on.*

```cpp
#include <iostream>
#include <string>
using namespace std;

class Builder {
    string text_;
public:
    Builder& add(const string& s) { text_ += s; return *this; }
    Builder& space()              { text_ += ' '; return *this; }
    const string& str() const     { return text_; }
};

int main() {
    Builder b;
    b.add("Hello").space().add("world");
    cout << b.str() << endl;      // Hello world

    cout << 1 << " " << 2 << endl;  // the same idea, built in
    return 0;
}
```

`*this` is a reference to the object the member function was called on, which Module 13 covers in detail.

---

## 6. Key Takeaways

- Returning a reference is **safe when the object outlives the call**: members, container elements and parameters.
- Returning a reference to a **local variable** produces a dangling reference and undefined behaviour, and it often appears to work.
- A non-const reference return makes the call an **lvalue**, which is how `v[i] = x` works.
- Prefer returning a **const reference** from getters, so callers can read efficiently without modifying internals.
- Returning `*this` as a reference is what enables **chaining**, including `cout << a << b`.

---
