# Nested Structures

*C++ › Structures and Unions*

Source: https://algorithmxlr8.io/languages/cpp/module-12-structures-and-unions/cpp-nested-structures

A struct member can be of any type, including another struct. **Nesting** is how you model something that genuinely contains something else, such as an employee who has an address.  
  
It composes naturally and it has one thing worth being deliberate about: how deep to go before the access chains stop being readable.

---

## 1. A Struct Inside a Struct

Declare the inner type first, then use it as a member type. The inner object is stored *inside* the outer one, not referred to by it.

![An outer struct containing another struct as one of its members](images/cpp-nested-structures/1785592065687-791040220.png)

*The inner struct is a member like any other, with its own members inside it.*

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Address {
    string street;
    string city;
    string postcode;
};

struct Employee {
    string name;
    int id;
    Address address;      // a struct member
};

int main() {
    Employee e;
    e.name = "Asha";
    e.address.city = "London";
    cout << e.address.city << endl;
    return 0;
}
```

---

## 2. Accessing Through the Chain

Each dot moves one level in. `e.address.city` reads as the city of the address of the employee, and there is no limit to how many levels the compiler will accept.

![A chain of dot operators reaching one level deeper with each step](images/cpp-nested-structures/1785592065687-888084887.png)

*One dot per level, reading left to right as containment.*

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Address { string city; };
struct Company { Address hq; };
struct Employee { string name; Company employer; };

int main() {
    Employee e;
    e.employer.hq.city = "Bristol";

    cout << e.employer.hq.city << endl;

    // a reference shortens a repeated chain
    Address& hq = e.employer.hq;
    hq.city = "Leeds";
    cout << e.employer.hq.city << endl;
    return 0;
}
```

---

## 3. Initialising the Whole Thing

Nested braces initialise a nested struct in one expression. The inner braces correspond to the inner struct, which keeps the structure of the data visible in the code that creates it.

![Nested braces initialising the inner struct as part of initialising the outer one](images/cpp-nested-structures/1785592065687-810640085.png)

*The shape of the braces mirrors the shape of the data.*

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Address { string street; string city; };
struct Employee { string name; int id; Address address; };

int main() {
    Employee e{"Asha", 101, {"12 High Street", "London"}};

    // C++20 designated, much clearer for anything larger
    Employee f{
        .name = "Ravindra",
        .id = 102,
        .address = {.street = "9 Mill Lane", .city = "Bristol"}
    };

    cout << e.address.city << " " << f.address.street << endl;
    return 0;
}
```

---

## 4. Nested by Value Is Stored Inline

A struct member is stored **inside** the outer struct's memory, not allocated separately. That keeps everything contiguous and cache friendly, and it means the outer struct's size includes the inner one.

![A nested struct stored inline within the outer object compared with a pointer member allocated separately](images/cpp-nested-structures/1785592065687-807194696.png)

*By value keeps one block. A pointer scatters the pieces.*

```cpp
#include <iostream>
using namespace std;

struct Inner { int a; int b; };
struct ByValue { Inner inner; int c; };     // one block
struct ByPointer { Inner* inner; int c; };   // two allocations

int main() {
    cout << sizeof(Inner)     << endl;   // 8
    cout << sizeof(ByValue)   << endl;   // 12
    cout << sizeof(ByPointer) << endl;   // 16, a pointer plus an int plus padding
    return 0;
}
```

Use a pointer only when the inner object is optional, shared, or polymorphic. Otherwise storing by value is simpler and faster.

---

## 5. Do Not Nest Too Deeply

Three or four levels produces access chains that are hard to read and hard to change. Adding a small accessor function or flattening the structure is usually better than living with the chain.

![Deep nesting producing long access chains that are better handled by accessors or a flatter structure](images/cpp-nested-structures/1785592065688-30538920.png)

*Every extra level makes both reading and refactoring harder.*

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Address { string city; };
struct Company { Address hq; };

struct Employee {
    string name;
    Company employer;

    const string& city() const { return employer.hq.city; }   // accessor
};

int main() {
    Employee e;
    e.employer.hq.city = "York";

    cout << e.city() << endl;      // instead of e.employer.hq.city
    return 0;
}
```

> **Deep chains couple your code to a shape**
>
> Every place writing e.employer.hq.city breaks if the structure changes. One accessor gives you a single place to update.

---

## 6. Key Takeaways

- A struct member can be **another struct**, which is how containment relationships are modelled.
- Access uses a **chain of dots**, one per level, and a reference can shorten a repeated chain.
- **Nested braces** initialise the whole structure at once, and designated initialisers make it readable.
- A nested struct by value is stored **inline**, keeping the object contiguous. A pointer member is a separate allocation.
- More than two or three levels produces **fragile access chains**. Add accessors or flatten the structure.

---
