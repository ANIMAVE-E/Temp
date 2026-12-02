# Structures and Functions

*C++ › Structures and Unions*

Source: https://algorithmxlr8.io/languages/cpp/module-12-structures-and-unions/cpp-structures-and-functions

Once data is grouped into a struct, functions can take it and return it as a single unit. That is a genuine improvement over passing five loose parameters that must be kept in the right order.  
  
C++ also allows functions to live *inside* a struct, which is the step from a plain data holder towards a class.

---

## 1. Passing a Struct

Passing by value copies every member, which for anything with a string or a container is expensive. A `const` reference copies nothing and promises not to modify.

![A by value parameter copying the whole struct while a const reference copies nothing](images/cpp-structures-and-functions/1785592066525-861794124.png)

*The same rule as Module 7, and it matters more here because structs are usually large.*

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Person { string name; int age; string city; };

void printSlow(Person p)          { cout << p.name << endl; }   // copies
void printFast(const Person& p)   { cout << p.name << endl; }   // no copy
void haveBirthday(Person& p)      { p.age++; }                   // modifies

int main() {
    Person asha{"Asha", 24, "London"};
    printFast(asha);
    haveBirthday(asha);
    cout << asha.age << endl;    // 25
    return 0;
}
```

---

## 2. Returning a Struct

Returning by value is the normal and correct thing to do. The compiler almost always constructs the object directly in the caller's storage, so the apparent copy does not happen.

![A struct built inside a function and returned by value with the copy elided](images/cpp-structures-and-functions/1785592066527-527691407.png)

*Return value optimisation means the obvious code is also the fast code.*

```cpp
#include <iostream>
#include <string>
using namespace std;

struct Person { string name; int age; };

Person makePerson(const string& name, int age) {
    Person p{name, age};
    return p;                 // no copy in practice
}

int main() {
    Person a = makePerson("Asha", 24);
    cout << a.name << endl;
    return 0;
}
```

> **Do not return a reference to a local**
>
> Returning Person& from a function that built a local Person gives a dangling reference. Return by value and let the compiler elide the copy.

---

## 3. Returning Several Values

A function can only return one thing, and a struct makes that one thing carry as many values as you need. Unlike a `pair` or `tuple`, the members have **names**.

![A struct used to return several named values from one function](images/cpp-structures-and-functions/1785592066529-824337694.png)

*Named fields at the call site rather than first and second.*

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

struct Stats { int min; int max; double mean; };

Stats analyse(const vector<int>& v) {
    if (v.empty()) return {0, 0, 0.0};
    int lo = *min_element(v.begin(), v.end());
    int hi = *max_element(v.begin(), v.end());
    double avg = 0; for (int n : v) avg += n; avg /= v.size();
    return {lo, hi, avg};
}

int main() {
    Stats s = analyse({4, 8, 15, 16, 23, 42});
    cout << s.min << " " << s.max << " " << s.mean << endl;

    auto [lo, hi, mean] = analyse({1, 2, 3});   // structured binding
    cout << lo << " " << hi << endl;
    return 0;
}
```

---

## 4. Member Functions

A function defined inside a struct is a **member function**. It has direct access to the members without needing them passed in, which keeps the data and the operations on it together.

![A free function taking a struct compared with a member function defined inside it](images/cpp-structures-and-functions/1785592066528-571565960.png)

*Both work. The member function keeps the behaviour next to the data.*

```cpp
#include <iostream>
#include <cmath>
using namespace std;

struct Point {
    double x = 0;
    double y = 0;

    double distanceFromOrigin() const {         // member function
        return sqrt(x * x + y * y);
    }
    void translate(double dx, double dy) {
        x += dx; y += dy;
    }
};

double distanceBetween(const Point& a, const Point& b) {   // free function
    return sqrt((a.x-b.x)*(a.x-b.x) + (a.y-b.y)*(a.y-b.y));
}

int main() {
    Point p{3, 4};
    cout << p.distanceFromOrigin() << endl;      // 5
    p.translate(1, 1);
    cout << distanceBetween(p, {0,0}) << endl;
    return 0;
}
```

The `const` after the parameter list promises the function will not modify the object, which lets it be called on a `const` struct.

---

## 5. Operators for Your Own Types

Defining `operator==` and `operator<` lets your struct work with the standard algorithms and containers. Since C++20, `= default` generates them member by member.

![Defining comparison operators making a struct usable with standard algorithms and sorting](images/cpp-structures-and-functions/1785592066529-975497332.png)

*The standard library asks for these operators, and providing them opens the whole toolbox.*

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
#include <string>
using namespace std;

struct Person {
    string name;
    int age;

    bool operator==(const Person&) const = default;   // C++20
    bool operator<(const Person& other) const {
        return age < other.age;
    }
};

int main() {
    vector<Person> people = {{"Asha",24},{"Ravindra",31},{"Priya",19}};

    sort(people.begin(), people.end());
    for (const auto& p : people) cout << p.name << " ";
    cout << endl;      // Priya Asha Ravindra

    cout << (people[0] == people[0]) << endl;   // 1
    return 0;
}
```

---

## 6. Key Takeaways

- Pass structs by **const reference** to read and by **non-const reference** to modify. By value copies every member.
- **Return by value** is correct and the copy is almost always elided by the compiler.
- A struct is the readable way to **return several values**, because the fields have names.
- A function defined inside a struct is a **member function** and has direct access to the members.
- Defining **comparison operators** makes a struct usable with the standard containers and algorithms.

---
