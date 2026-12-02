# Structured Bindings

*C++ › Modern C++ Features*

Source: https://algorithmxlr8.io/languages/cpp/module-23-modern-c-features/cpp-structured-bindings

Working with a std::pair or std::map entry has always meant reaching for .first and .second which are names that say nothing about what those values actually represent. Structured bindings let several meaningful names be introduced at once directly from a pair or tuple or struct in a single declaration.

This feature arrived in C++17 and it has quietly become one of the most common everyday improvements to ordinary loop and function code across the whole language.

---

## 1. What This Topic Means By Structured Bindings

A structured binding is a single declaration that unpacks a compound value such as a pair or tuple or struct into several individually named variables all at once. This replaces accessing each piece through a member name or an index.

---

## 2. Unpacking A std::pair

```cpp
#include <iostream>
#include <string>
#include <utility>
int main() {
    std::pair<std::string, int> entry = {"Asha", 30};
    auto [name, age] = entry;

    std::cout << name << " is " << age << std::endl;
    return 0;
}
```

> **Compare this to the old way**
>
> Before structured bindings the same code needed entry.first and entry.second everywhere. Those names carry no meaning about what the pair actually represents. name and age read far more clearly at every point they get used afterward.

![How a structured binding unpacks different kinds of values](images/cpp-structured-bindings/1789232776005-383976816.png)

*The same bracketed binding syntax maps to get() for pairs and tuples and to members for structs and to elements for raw arrays*

---

## 3. Unpacking A std::tuple

A tuple with any number of elements unpacks the exact same way with one name per position in the tuple. The number of names on the left has to match the tuple's size exactly.

```cpp
#include <iostream>
#include <string>
#include <tuple>

std::tuple<std::string, int, double> getRecord() {
    return {"Ravi", 25, 68.5};
}

int main() {
    auto [name, age, weight] = getRecord();
    std::cout << name << " " << age << " " << weight << std::endl;
    return 0;
}
```

---

## 4. Unpacking A Struct

A struct with public data members unpacks directly using those members in the order they were declared. No special support needs to be added to the struct itself for this to work.

```cpp
#include <iostream>
struct Point {
    int x;
    int y;
};

int main() {
    Point p{3, 4};
    auto [px, py] = p;
    std::cout << px << " " << py << std::endl;
    return 0;
}
```

> **Order matters not names**
>
> The binding names px and py on the left have nothing to do with the struct's own member names x and y. Structured bindings match purely by declaration order since the first name always binds to the first member.

---

## 5. Unpacking A Raw Array

```cpp
#include <iostream>
int main() {
    int coordinates[3] = {10, 20, 30};
    auto [x, y, z] = coordinates;

    std::cout << x << " " << y << " " << z << std::endl;
    return 0;
}
```

---

## 6. The Most Common Use Iterating A Map

Looping over a std::map without structured bindings means reaching for it->first and it->second on every single access. With them the key and value get real names right in the loop header.

```cpp
#include <iostream>
#include <string>
#include <map>
int main() {
    std::map<std::string, int> ages = {{"Asha", 30}, {"Ravi", 25}};

    for (const auto& [name, age] : ages) {
        std::cout << name << " is " << age << std::endl;
    }
    return 0;
}
```

> **This pattern alone is worth learning the feature for**
>
> Iterating a map's entries is extremely common. A reference binding to key and value reads dramatically better than it->first and it->second scattered throughout a loop body.

---

## 7. Reference And const Qualifiers Work As Expected

A plain auto binding copies out of the source by value. An auto& binding binds by reference to the original and lets the bound names actually modify the source. A const auto& binding is a read only reference that avoids a copy while still preventing modification.

```cpp
#include <iostream>
#include <utility>
int main() {
    std::pair<int, int> p = {1, 2};

    auto [copyA, copyB] = p;      // independent copies
    auto& [refA, refB] = p;       // references into p itself
    refA = 100;

    std::cout << p.first << std::endl; // 100, changed through the reference binding
    return 0;
}
```

---

## 8. Structured Bindings With A Function's Return Value

A function that needs to report more than one value used to either return a struct with named fields or a pair with anonymous ones. Structured bindings make the pair or tuple approach read almost as clearly as the named struct approach without needing to define a new type.

```cpp
#include <iostream>
#include <string>
#include <utility>
std::pair<bool, std::string> validateInput(const std::string& input) {
    if (input.empty()) {
        return {false, "input cannot be empty"};
    }
    return {true, ""};
}

int main() {
    auto [isValid, errorMessage] = validateInput("");
    if (!isValid) {
        std::cout << "Validation failed: " << errorMessage << std::endl;
    }
    return 0;
}
```

---

## 9. Structured Bindings With std::map::insert

insert() on a map returns a pair containing an iterator and a bool indicating whether the insertion actually happened. Structured bindings turn that combined result into two clearly named variables in one line.

```cpp
#include <iostream>
#include <string>
#include <map>
int main() {
    std::map<std::string, int> scores;
    auto [it, inserted] = scores.insert({"Asha", 90});

    if (inserted) {
        std::cout << "Inserted " << it->first << " with score " << it->second << std::endl;
    } else {
        std::cout << "Already existed" << std::endl;
    }
    return 0;
}
```

---

## 10. Ignoring A Binding You Do Not Need

C++ does not have a dedicated throwaway placeholder name the way some other languages do. A short unused name such as an underscore is the conventional stand in when one part of a binding genuinely is not needed.

```cpp
#include <iostream>
#include <string>
#include <map>
int main() {
    std::map<std::string, int> scores;
    auto [_, inserted] = scores.insert({"Asha", 90}); // iterator ignored, only care whether it worked

    std::cout << std::boolalpha << inserted << std::endl;
    return 0;
}
```

> **This is a naming convention not special language support**
>
> The underscore here is an ordinary variable name and nothing more. A future C++ standard has discussed adding real support for genuinely discarding a binding. As of the versions covered in this course it remains just a naming habit.

---

## 11. Structured Bindings Cannot Be Declared Without An Initializer

Exactly like auto on its own a structured binding always needs something on the right side to unpack. There is no way to declare the names first and assign into them afterward.

```cpp
#include <iostream>
#include <utility>
int main() {
    // auto [a, b]; // would not compile, nothing to unpack from

    std::pair<int, int> p = {1, 2};
    auto [a, b] = p; // fine, initialized immediately
    std::cout << a << " " << b << std::endl;
    return 0;
}
```

---

## 12. How Many Names Are Required

The number of names on the left must match the number of elements being unpacked exactly. Too few or too many names both fail to compile rather than silently ignoring or defaulting the extra ones.

```cpp
#include <iostream>
#include <tuple>
int main() {
    std::tuple<int, int, int> triple = {1, 2, 3};
    auto [a, b, c] = triple; // exactly three names for exactly three elements
    // auto [x, y] = triple; // would not compile, wrong number of names

    std::cout << a << " " << b << " " << c << std::endl;
    return 0;
}
```

---

## 13. Structured Bindings And Nested Loops

A map of vectors or any other nested container still benefits from structured bindings at every level that actually has a pair or tuple to unpack.

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
int main() {
    std::map<std::string, std::vector<int>> scoresByStudent = {
        {"Asha", {90, 85}},
        {"Ravi", {70, 75}},
    };

    for (const auto& [name, scores] : scoresByStudent) {
        std::cout << name << ": ";
        for (int score : scores) {
            std::cout << score << " ";
        }
        std::cout << std::endl;
    }
    return 0;
}
```

---

## 14. Structured Bindings With A Class That Provides get

A structured binding works on any type that provides a matching std::tuple_size and std::tuple_element specialization along with either member or free get functions. It is not limited to std::pair and std::tuple themselves. This is how many custom coordinate or result types gain structured binding support without inheriting from anything.

```cpp
#include <iostream>
#include <type_traits>
struct Vec2 {
    double x, y;

    template<std::size_t I>
    auto get() const {
        if constexpr (I == 0) return x;
        else return y;
    }
};

namespace std {
    template<> struct tuple_size<Vec2> : std::integral_constant<std::size_t, 2> {};
    template<std::size_t I> struct tuple_element<I, Vec2> { using type = double; };
}

int main() {
    Vec2 v{1.5, 2.5};
    auto [x, y] = v;
    std::cout << x << " " << y << std::endl;
    return 0;
}
```

> **This is an advanced niche worth knowing exists**
>
> Most day to day code will unpack an ordinary struct directly rather than writing this kind of customization. Knowing it is possible helps when reading a library type that supports structured bindings without being a plain struct or a std::pair.

---

## 15. A Second Worked Example Swapping Two Variables

Structured bindings combine naturally with std::tie for the classic problem of swapping or reordering several values at once without a temporary variable written out by hand.

```cpp
#include <iostream>
#include <utility>
#include <tuple>

int main() {
    int a = 1;
    int b = 2;
    std::tie(a, b) = std::make_pair(b, a); // swaps a and b in one line

    std::cout << a << " " << b << std::endl; // 2 1
    return 0;
}
```

> **std::tie versus a structured binding**
>
> std::tie creates references into existing variables for assignment while a structured binding introduces brand new names. They solve related but different problems: std::tie assigns into variables that already exist and a structured binding declares fresh ones.

---

## 16. Common Mistakes

- Forgetting that a plain binding copies by value and reaching for a reference binding when the source actually needed to be modified
- Assuming the left side binding names have to match the struct's real member names when they can be anything
- Trying to declare a structured binding without an initializer
- Providing the wrong number of names for the number of elements being unpacked
- Using a structured binding to unpack a pair returned by reference from a function and not realizing a plain auto binding still copies unless auto& is used

---

## 17. A Realistic Worked Example

A small program that reads a set of coordinates from a container of structs and reports statistics shows structured bindings replacing what would otherwise be repeated .x and .y access throughout the loop.

```cpp
#include <iostream>
#include <vector>
#include <cmath>
struct Point {
    double x;
    double y;
};

double distanceFromOrigin(const Point& p) {
    return std::sqrt(p.x * p.x + p.y * p.y);
}

int main() {
    std::vector<Point> points = {{3, 4}, {6, 8}, {1, 1}};

    for (const auto& [x, y] : points) {
        std::cout << "(" << x << ", " << y << ") is " << distanceFromOrigin({x, y})
                  << " away from the origin" << std::endl;
    }
    return 0;
}
```

Every use of x and y in the loop body reads as plain coordinate math rather than repeated member access through a struct name. Nothing about how Point itself is defined needed to change.

---

## 18. Structured Bindings Inside if Statements

Since C++17 an if statement can carry its own initializer before the condition. Combined with a structured binding this scopes the unpacked names tightly to just the if and its else branch instead of leaking into the surrounding function.

```cpp
#include <iostream>
#include <string>
#include <map>
#include <utility>
int main() {
    std::map<std::string, int> scores = {{"Asha", 90}};

    if (auto [it, found] = std::pair{scores.find("Asha"), true}; it != scores.end()) {
        std::cout << "Found score: " << it->second << std::endl;
    }
    return 0;
}
```

> **Keeps temporary names out of the wider function**
>
> it and found only exist for the duration of the if and its else branch here. That mirrors the same scoping benefit an immediately invoked lambda gave for setup variables covered in the previous topic.

---

## 19. When A Named Struct Is Still The Better Choice

Structured bindings work great for a value used right where it is unpacked. A value that gets passed around a codebase across many functions still benefits from a real named struct with documented member names rather than an anonymous pair or tuple that a structured binding just happens to make readable at one call site.

| Situation | Better Choice |
|---|---|
| A local result only used right after it is computed | A pair or tuple unpacked with a structured binding |
| A value passed across many functions in a codebase | A named struct with documented members |
| A quick two value return from a small helper function | A pair or tuple is usually fine here |
| A public API's return type | A named struct communicates intent far better |

> **A rule of thumb worth keeping in mind**
>
> If the same pair or tuple shape shows up in more than one or two places across a codebase that repetition is usually a sign a proper named struct would communicate the intent better than continuing to unpack an anonymous pair everywhere.

Treat structured bindings as a tool for local clarity rather than a substitute for designing a proper type once a value's shape starts mattering beyond a single function.

> **A small feature with a big everyday payoff**
>
> Almost every loop over a map in modern C++ code now reads through a structured binding rather than through it->first and it->second. That is a strong sign of how naturally this feature fits into everyday code.

A small syntax addition like this one is a good example of how modern C++ has focused as much on making existing patterns read better as on adding entirely new capabilities.

---

## 20. Key Takeaways

- Structured bindings unpack a pair or tuple or struct or raw array into several individually named variables at once
- Pairs and tuples unpack by position while structs unpack by member declaration order
- A plain auto binding copies by value while auto& binds by reference and const auto& binds as a read only reference
- Iterating a map with a const reference binding is the single most common place this feature shows up
- A structured binding always requires an initializer since there is no way to declare it empty
- The number of names must exactly match the number of elements being unpacked
- An underscore is a naming convention for an ignored binding rather than dedicated language support for discarding one
- std::map::insert and similar functions returning a pair combine naturally with this feature
- An if statement's own initializer combined with a structured binding scopes the unpacked names tightly
- Repeated use of the same pair or tuple shape across a codebase is usually a sign a named struct would fit better
