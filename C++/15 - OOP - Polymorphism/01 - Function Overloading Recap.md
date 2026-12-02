# Function Overloading Recap

*C++ › OOP - Polymorphism*

Source: https://algorithmxlr8.io/languages/cpp/module-15-oop-polymorphism/cpp-function-overloading-recap

Module 7 introduced **function overloading**: writing several functions that share a name but differ in their parameter list with the compiler picking the right one at compile time based on the arguments used at each call site. Module 13 then reused the exact same idea for constructor overloading. This topic connects that idea to the bigger concept this module is built around: **polymorphism** meaning one name behaving differently depending on context.

---

## 1. A Quick Recap of the Rules

Two or more functions sharing a name count as overloads of each other as long as their parameter lists differ in number of parameters or in parameter types. The return type alone is not enough to distinguish two overloads from each other. That detail Module 7 already covered but it is worth restating here since it trips up plenty of programmers coming back to this idea later.

```cpp
#include <iostream>
#include <string>
void printValue(int value) { std::cout << "int: " << value << std::endl; }
void printValue(double value) { std::cout << "double: " << value << std::endl; }
void printValue(std::string value) { std::cout << "string: " << value << std::endl; }

int main() {
    printValue(42);      // compiler picks the int version here, decided at compile time
    printValue(3.14);    // compiler picks the double version here
    printValue("hello"); // compiler picks the string version here
    return 0;
}
```

---

## 2. Overloading Is Resolved at Compile Time

Every version of an overloaded function actually exists in the compiled program as a separate distinct function. The compiler looks at each call site while compiling and decides right then which overload that particular call matches based on the number and types of arguments. This is why function overloading gets called **compile time polymorphism** or **static polymorphism**: the decision is fully settled before the program ever runs.

---

## 3. Why the Term Polymorphism Even Applies Here

Polymorphism literally means many forms. printValue behaves like many different functions depending purely on what gets passed to it which is exactly the many forms idea even though nothing about it happens while the program is actually running. Keeping this compile time flavor of polymorphism in mind makes the runtime flavor covered starting a few topics from now much easier to place in contrast.

---

## 4. What This Module Adds: Runtime Polymorphism

Every remaining topic in this module builds toward a different kind of polymorphism where the decision about which function actually runs gets made while the program is running rather than while it is compiling. That is called **runtime polymorphism** and it depends on virtual functions covered starting two topics from now.

| Kind of polymorphism | When the decision is made | Mechanism |
|---|---|---|
| Compile time polymorphism | While compiling | Function overloading and operator overloading |
| Runtime polymorphism | While the program runs | Virtual functions covered later in this module |

---

## 5. A Second Worked Example: Overloaded Area Calculations

A small geometry example reinforces the idea in a fresh domain. Three overloaded calculateArea functions each work with a different shape's measurements while sharing one intuitive name that reads naturally at every call site.

```cpp
#include <iostream>
double calculateArea(double radius) { return 3.14159 * radius * radius; } // circle
double calculateArea(double width, double height) { return width * height; } // rectangle
double calculateArea(double base, double height, bool isTriangle) { return 0.5 * base * height; } // triangle

int main() {
    std::cout << calculateArea(5.0) << std::endl;        // circle version
    std::cout << calculateArea(4.0, 3.0) << std::endl;    // rectangle version
    return 0;
}
```

---

## 6. Overloading Combined With Default Arguments Recap

Module 7 also showed default arguments sometimes replacing the need for a separate overload entirely which Module 13's Constructor Overloading topic revisited for constructors specifically. The same trade off applies here: reach for a genuine overload when the underlying logic truly differs and reach for a default argument when it is really the same logic with an optional trailing value.

---

## 7. Overload Resolution Preference Recap

Module 7 established a preference order the compiler follows when more than one overload could technically match a call. An exact type match wins first. A match reachable only through a numeric promotion such as float widening to double comes next. A match reachable only through a standard conversion such as int converting to double comes last. Module 13's Constructor Overloading topic later reused this exact same ranking for constructors specifically.

| Preference rank | Kind of match | Example |
|---|---|---|
| Best | Exact type match | Calling printValue(5) matches printValue(int) exactly |
| Middle | Promotion | A char argument promoting to match an int parameter |
| Last resort | Standard conversion | An int argument converting to match a double parameter |

---

## 8. Ambiguous Overloaded Calls Recap

An argument that could convert toward more than one overload equally well produces a call that fails to compile as ambiguous rather than the compiler guessing which one was meant. This is the exact same ambiguity rule Module 13's Constructor Overloading topic covered for constructors since a constructor really is just a function with a special calling convention.

```cpp
void show(int v) {}
void show(long v) {}

int main() {
    show(5);   // exact match with int
    show(5L);  // exact match with long
    // show(5.0); // this specific case can be genuinely ambiguous depending on the types involved
    return 0;
}
```

---

## 9. A Third Worked Example: Overloaded Logging Functions

A small logging themed example shows overloading solving a genuinely common real world need: accepting a plain message some of the time and a message paired with a severity level other times without forcing every caller to specify a severity they may not care about.

```cpp
#include <iostream>
#include <string>
void logMessage(std::string message) {
    std::cout << "[INFO] " << message << std::endl;
}

void logMessage(std::string message, std::string severity) {
    std::cout << "[" << severity << "] " << message << std::endl;
}

int main() {
    logMessage("Server started");                 // uses the plain version
    logMessage("Disk almost full", "WARNING");     // uses the severity version
    return 0;
}
```

---

## 10. Where Overloading Shows Up Again Later in This Course

Function overloading is not a topic that gets left behind once this course moves on. Module 18's function templates generalize the exact same idea to work across many types at once with a single definition. Module 20's function objects and Module 21's exception handling both lean on overload resolution rules exactly like the ones recapped here.

---

## 11. Overload Resolution Preference Recap

Module 7 established a preference order the compiler follows when more than one overload could technically match a call. An exact type match wins first. A match reachable only through a numeric promotion such as float widening to double comes next. A match reachable only through a standard conversion such as int converting to double comes last. Module 13's Constructor Overloading topic later reused this exact same ranking for constructors specifically.

| Preference rank | Kind of match | Example |
|---|---|---|
| Best | Exact type match | Calling printValue(5) matches printValue(int) exactly |
| Middle | Promotion | A char argument promoting to match an int parameter |
| Last resort | Standard conversion | An int argument converting to match a double parameter |

---

## 12. Ambiguous Overloaded Calls Recap

An argument that could convert toward more than one overload equally well produces a call that fails to compile as ambiguous rather than the compiler guessing which one was meant. This is the exact same ambiguity rule Module 13's Constructor Overloading topic covered for constructors since a constructor really is just a function with a special calling convention.

```cpp
void show(int v) {}
void show(long v) {}

int main() {
    show(5);   // exact match with int
    show(5L);  // exact match with long
    // show(5.0); // this specific case can be genuinely ambiguous depending on the types involved
    return 0;
}
```

---

## 13. A Third Worked Example: Overloaded Logging Functions

A small logging themed example shows overloading solving a genuinely common real world need. It accepts a plain message some of the time and a message paired with a severity level other times without forcing every caller to specify a severity they may not care about.

```cpp
#include <iostream>
#include <string>
void logMessage(std::string message) {
    std::cout << "[INFO] " << message << std::endl;
}

void logMessage(std::string message, std::string severity) {
    std::cout << "[" << severity << "] " << message << std::endl;
}

int main() {
    logMessage("Server started");                 // uses the plain version
    logMessage("Disk almost full", "WARNING");     // uses the severity version
    return 0;
}
```

---

## 14. A Fourth Worked Example: Overloaded Distance Calculations

A distance function overloaded for two dimensional and three dimensional points shows the same idea used in a physics flavored context where the underlying formula genuinely differs enough between the two versions to justify separate overloads rather than a single function with optional parameters.

```cpp
#include <iostream>
#include <cmath>
double distance(double x1, double y1, double x2, double y2) {
    return std::sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1));
}

double distance(double x1, double y1, double z1, double x2, double y2, double z2) {
    return std::sqrt((x2 - x1) * (x2 - x1) + (y2 - y1) * (y2 - y1) + (z2 - z1) * (z2 - z1));
}

int main() {
    std::cout << distance(0, 0, 3, 4) << std::endl;          // 2D version, 5
    std::cout << distance(0, 0, 0, 3, 4, 0) << std::endl;    // 3D version, also 5
    return 0;
}
```

---

## 15. Where Overloading Shows Up Again Later in This Course

Function overloading is not a topic that gets left behind once this course moves on. Module 18's function templates generalize the exact same idea to work across many types at once with a single definition. Module 20's function objects and Module 21's exception handling both lean on overload resolution rules exactly like the ones recapped here.

---

## 16. A Fifth Worked Example: Overloaded Discount Calculations

A retail themed pair of overloads shows calculateDiscount handling a plain percentage case and a fixed amount case under one shared name that reads naturally regardless of which kind of discount a particular call actually applies.

```cpp
#include <iostream>
double calculateDiscount(double price, double percentOff) {
    return price * (percentOff / 100.0);
}

double calculateDiscount(double price, double percentOff, bool isFixedAmount) {
    return isFixedAmount ? percentOff : price * (percentOff / 100.0);
}

int main() {
    std::cout << calculateDiscount(200.0, 10.0) << std::endl; // 20, percentage version
    return 0;
}
```

---

## 17. Overloading and Readability

> **The real test worth applying**
>
> The strongest signal a set of overloads is well designed is whether every version genuinely represents the same underlying action performed on different kinds of input. printValue printing three different types passes this test easily. A hypothetical printValue that secretly deleted a file for one particular overload would fail it badly no matter how convenient the shared name felt while writing it.

---

## 18. A Mental Checklist Before Adding a New Overload

- Does this new version perform genuinely the same conceptual action as the existing overloads under the same name.
- Could a default argument on an existing function cover this case more simply instead of a whole new overload.
- Will the parameter list actually be distinct enough that the compiler can always tell the overloads apart without ambiguity.

Keeping this checklist in mind before adding a new overload avoids the two most common overloading mistakes covered throughout this recap.

---

## 19. Key Takeaways

- **Function overloading** lets several functions share a name while differing in their parameter list with the compiler choosing the match.
- Overload resolution happens entirely at compile time which is why it is called compile time or static polymorphism.
- Return type alone never distinguishes two overloads from each other. Only the parameter list does.
- This module's remaining topics build toward runtime polymorphism where the decision instead happens while the program is running.
