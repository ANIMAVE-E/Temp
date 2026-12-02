# Structures Basics

*C++ › Structures and Unions*

Source: https://algorithmxlr8.io/languages/cpp/module-12-structures-and-unions/cpp-structures-basics

Every type so far has held one kind of value. A **struct** groups several values of different types under one name, creating a new type of your own.  
  
It is the first step from writing code that manipulates loose variables to writing code that manipulates *things*, and in C++ it is also the foundation that classes are built on.

---

## 1. Grouping Related Data

A struct definition names the type and lists its **members**. Each member has its own type, and every object of that struct type gets its own copy of all of them.

![A struct grouping several differently typed members under one type name](images/cpp-structures-basics/1785592065684-597628349.png)

*One name for a group of values that belong together.*

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Person {
    string name;
    int age;
    string city;
};

int main() {
    Person p;
    p.name = "Asha";
    p.age = 24;
    p.city = "London";

    cout << p.name << ", " << p.age << endl;
    return 0;
}
```

Note the semicolon after the closing brace. A struct definition is a statement, and leaving it out produces an error message about the following line rather than this one.

---

## 2. A Definition Is a Type, Not an Object

Defining a struct creates nothing at runtime. It describes a shape, and each declared variable of that type is an independent object with its own values.

![A struct definition acting as a template from which many independent objects are created](images/cpp-structures-basics/1785592065686-639075783.png)

*The definition is a description. The objects are what exist.*

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

struct Point { int x; int y; };

int main() {
    Point a{1, 2};
    Point b{3, 4};
    b.x = 99;

    cout << a.x << " " << b.x << endl;   // 1 99, independent

    vector<Point> points = {{0,0}, {1,1}, {2,4}};
    cout << points[2].y << endl;           // 4
    return 0;
}
```

---

## 3. Initialisation

A struct with no initialiser leaves built-in members holding **garbage**. Braces fix that: empty braces value-initialise everything, and a list initialises members in declaration order.

![Default declaration leaving members uninitialised while braces value initialise or aggregate initialise them](images/cpp-structures-basics/1785592065686-630759549.png)

*The braces are what turn indeterminate values into defined ones.*

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Point { int x; int y; };

int main() {
    Point a;             // x and y are garbage
    Point b{};           // both zero
    Point c{1, 2};       // x = 1, y = 2
    Point dd{1};         // x = 1, y = 0

    // C++20 designated initialisers, named and order independent
    Point e{.x = 5, .y = 7};

    cout << b.x << " " << c.y << " " << e.x << endl;
    return 0;
}
```

> **Give members default values**
>
> Writing struct Point { int x = 0; int y = 0; }; means even Point a; is safe. It costs nothing and removes the uninitialised case entirely.

---

## 4. Padding and Size

A struct's size is often **larger than the sum of its members**. The compiler inserts padding so each member sits at an address its type requires, which is what the hardware needs for efficient access.

![Padding bytes inserted between members for alignment, making the struct larger than the sum of its parts](images/cpp-structures-basics/1785592065686-305801547.png)

*The gaps are alignment, and reordering members can remove them.*

```cpp
#include <iostream>
using namespace std;

struct Bad  { char a; int b; char c; };   // likely 12 bytes
struct Good { int b; char a; char c; };   // likely 8 bytes

int main() {
    cout << sizeof(Bad)  << endl;
    cout << sizeof(Good) << endl;

    cout << sizeof(char) + sizeof(int) + sizeof(char) << endl;   // 6
    return 0;
}
```

Ordering members from largest to smallest usually minimises padding. It rarely matters, and on a struct stored in an array of millions it can matter a great deal.

---

## 5. Structs Copy by Value

Assigning one struct to another copies **every member**. The two objects are then completely independent, which is the same value semantics every built-in type has.

![Assignment copying every member so the two structs become independent objects](images/cpp-structures-basics/1785592065686-828325061.png)

*A member by member copy, giving two objects that share nothing.*

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Person { string name; int age; };

int main() {
    Person a{"Asha", 24};
    Person b = a;         // full copy
    b.name = "Ravindra";

    cout << a.name << endl;   // Asha, unchanged
    cout << b.name << endl;   // Ravindra
    return 0;
}
```

This is why large structs should be passed by `const` reference. Passing by value copies every member on every call, which the next topics cover in detail.

---

## 6. Key Takeaways

- A **struct** groups differently typed members under one name, creating a new type.
- The definition is a **type description**; each declared variable is an independent object with its own members.
- Without braces, built-in members are **uninitialised**. Use `{}`, an initialiser list, or default member values.
- The size is often larger than the sum of the members because of **alignment padding**.
- Structs have **value semantics**: assignment copies every member and the objects become independent.

---
