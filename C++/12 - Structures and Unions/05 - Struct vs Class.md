# Struct vs Class

*C++ › Structures and Unions*

Source: https://algorithmxlr8.io/languages/cpp/module-12-structures-and-unions/cpp-struct-vs-class

In C++, `struct` and `class` are almost the same keyword. There is exactly **one** technical difference between them, and everything else is convention.  
  
Knowing that the difference is so small, and knowing what the conventions are, is what lets you read other people's code and make a sensible choice in your own.

---

## 1. The Only Real Difference

Members of a `struct` are **public** by default. Members of a `class` are **private** by default. That is the entire difference the language defines.

![Struct members defaulting to public while class members default to private](images/cpp-struct-vs-class/1785592066891-955755078.png)

*One default, and nothing else in the language distinguishes them.*

```cpp
#include <iostream>
using namespace std;

struct S {
    int x;                 // public
};

class C {
    int x;                 // private
public:
    void set(int v) { x = v; }
    int  get() const { return x; }
};

int main() {
    S s; s.x = 5;          // fine
    C c; c.set(5);          // c.x would not compile
    cout << s.x << " " << c.get() << endl;
    return 0;
}
```

---

## 2. Everything Else Is Shared

A `struct` can have constructors, destructors, member functions, access specifiers, inheritance and virtual functions. Anything a class can do, a struct can do.

![Structs and classes both supporting constructors, member functions and inheritance](images/cpp-struct-vs-class/1785592066893-832314356.png)

*The full feature set is available to both, which surprises people from C.*

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Account {
private:
    double balance_ = 0;

public:
    string owner;

    Account(string o, double b) : balance_(b), owner(move(o)) {}
    ~Account() = default;

    void deposit(double amount) { if (amount > 0) balance_ += amount; }
    double balance() const { return balance_; }
};

int main() {
    Account a("Asha", 100);
    a.deposit(50);
    cout << a.balance() << endl;   // 150
    return 0;
}
```

---

## 3. The Convention

Since the language barely distinguishes them, the choice is a signal to whoever reads the code. Use `struct` for plain data with no invariants to protect, and `class` when the object has rules about its own state.

![Plain data suiting a struct while a type with invariants to protect suits a class](images/cpp-struct-vs-class/1785592066893-282210518.png)

*The keyword tells the reader whether the members can be trusted to be sensible.*

| Use | When |
|---|---|
| struct | A bundle of values with no rules between them |
| struct | A point, a colour, a configuration record |
| class | The object must keep an invariant, such as a non-negative balance |
| class | There is behaviour and the data is an implementation detail |

> **It is a signal, not a rule**
>
> Nothing stops a struct having private members and complex behaviour. Following the convention means a reader can tell at a glance which kind of type they are looking at.

---

## 4. Aggregates and Brace Initialisation

A type with no private members, no user-provided constructors and no virtual functions is an **aggregate**, and it can be initialised with braces member by member. Adding a constructor or a private member removes that ability.

![A type with no private members or constructors being an aggregate that supports brace initialisation](images/cpp-struct-vs-class/1785592066894-742310064.png)

*Aggregate initialisation is a convenience you lose the moment you add a constructor.*

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Point { int x; int y; };            // aggregate

struct Named {
    string name;
    Named(string n) : name(move(n)) {}     // has a constructor, not an aggregate
};

int main() {
    Point p{1, 2};                          // aggregate initialisation
    // Named n{"Asha"};                      // uses the constructor, not aggregate init

    cout << p.x << endl;
    return 0;
}
```

---

## 5. Inheritance Defaults Too

The same default applies to inheritance. `struct D : Base` inherits publicly and `class D : Base` inherits privately, which is almost never what anyone intends.

![Struct inheritance defaulting to public while class inheritance defaults to private](images/cpp-struct-vs-class/1785592066894-210184308.png)

*Private inheritance by default is a very common accidental bug with classes.*

```cpp
#include <iostream>
using namespace std;

struct Base { void show() { cout << "base" << endl; } };

struct DerivedS : Base { };            // public inheritance
class  DerivedC : Base { };            // private, almost certainly a mistake
class  DerivedOk : public Base { };     // explicit, correct

int main() {
    DerivedS a; a.show();
    // DerivedC b; b.show();             // error, show is private here
    DerivedOk c; c.show();
    return 0;
}
```

Always write `public` explicitly when inheriting with `class`. It costs one word and prevents a confusing error.

---

## 6. Key Takeaways

- The **only technical difference** is the default access: public for `struct`, private for `class`.
- A struct can have **everything a class has**: constructors, destructors, member functions, inheritance and virtual functions.
- By convention, use **struct for plain data** and **class when there are invariants** to protect.
- A type with no private members and no user-provided constructors is an **aggregate** and supports brace initialisation.
- The default applies to **inheritance** too, so always write `public` explicitly when inheriting with `class`.

---
