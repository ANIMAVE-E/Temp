# Default Arguments

*C++ › Functions*

Source: https://algorithmxlr8.io/languages/cpp/module-7-functions/cpp-default-arguments

A **default argument** gives a parameter a value to use when the caller does not supply one. It lets a single function serve both the simple case and the configurable case without the caller writing anything extra.  
  
It is a small feature with a few rules that catch people out, particularly around where the default is written and how it interacts with overloading.

---

## 1. Optional Parameters

Write `= value` after a parameter and callers may omit it. When they do, the compiler inserts the default at the call site, which means it costs nothing at runtime.

![A call omitting the optional argument using the default and another call supplying its own value](images/cpp-default-arguments/1785588174129-588675455.png)

*Omitting the argument is not a different function, it is the same call with a value filled in.*

```cpp
#include <iostream>
#include <string>
using namespace std;

void greet(const string& name, const string& greeting = "Hello") {
    cout << greeting << ", " << name << endl;
}

int main() {
    greet("Asha");                // Hello, Asha
    greet("Asha", "Good morning"); // Good morning, Asha
    return 0;
}
```

---

## 2. Defaults Must Be Trailing

Once a parameter has a default, **every parameter after it must have one too**. This follows directly from positional matching: with a gap in the middle there would be no way to tell which argument the caller meant to supply.

![Defaults allowed only at the end of the parameter list, with a default before a non default being an error](images/cpp-default-arguments/1785588174131-302047661.png)

*Positional matching means the optional parameters have to be the last ones.*

```cpp
#include <iostream>
using namespace std;

// fine
void f(int a, int b = 2, int c = 3);

// error: a default cannot be followed by a non-default
// void g(int a = 1, int b);

int main() {
    f(1);          // b = 2, c = 3
    f(1, 5);       // c = 3
    f(1, 5, 9);
    // f(1, , 9);  // not possible, you cannot skip the middle
    return 0;
}
```

---

## 3. Put the Default in the Declaration Only

When a function is declared in a header and defined in a source file, the default goes in the **declaration**. Repeating it in the definition is a compile error, and putting it only in the definition means callers including the header cannot see it.

![The default value written in the header declaration and deliberately omitted from the definition in the source file](images/cpp-default-arguments/1785588174131-65775131.png)

*The default belongs where callers can see it, which is the header.*

```cpp
// logger.h
void log(const std::string& msg, int level = 1);

// logger.cpp
#include "logger.h"

void log(const std::string& msg, int level) {   // no default repeated here
    std::cout << "[" << level << "] " << msg << std::endl;
}
```

> **A default is part of the interface**
>
> It is resolved at the call site using whatever declaration is visible there. Changing a default in a header and not recompiling everything that includes it produces two behaviours in one program.

---

## 4. Default Arguments Against Overloading

Both let one name serve several call shapes. A default argument suits the case where the logic is **identical** and only a value varies. An overload suits the case where the behaviour is genuinely different for different types or arities.

![A default argument suiting identical logic with an optional value, and an overload suiting genuinely different behaviour](images/cpp-default-arguments/1785588174131-272389304.png)

*Same logic, optional value: default. Different behaviour: overload.*

```cpp
#include <iostream>
#include <string>
using namespace std;

// default: same logic, one value varies
void print(const string& s, int times = 1) {
    for (int i = 0; i < times; i++) cout << s << endl;
}

// overloads: genuinely different handling per type
void show(int n)          { cout << "int: " << n << endl; }
void show(double x)       { cout << "double: " << x << endl; }
void show(const string& s) { cout << "string: " << s << endl; }
```

---

## 5. Combining Them Causes Ambiguity

A default argument and an overload can produce two equally valid candidates for the same call, and the compiler will not choose between them. The error message is about ambiguity rather than about defaults, which makes it slower to diagnose.

![A default argument and an overload both matching a call, with neither being a better match so the call is ambiguous](images/cpp-default-arguments/1785588174132-182541666.png)

*Two valid candidates and no rule to prefer one, so it is a compile error.*

```cpp
#include <iostream>
using namespace std;

void f(int a, int b = 0) { cout << "two-param version" << endl; }
void f(int a)            { cout << "one-param version" << endl; }

int main() {
    // f(5);      // error: ambiguous, both are exact matches
    f(5, 1);      // fine, only one candidate takes two arguments
    return 0;
}
```

The fix is to pick one mechanism. If the overloads exist, drop the default; if the default is right, drop the redundant overload.

---

## 6. Key Takeaways

- A **default argument** is inserted by the compiler at the call site when the caller omits it, so it costs nothing at runtime.
- Defaults must be **trailing**, because positional matching offers no way to skip a middle argument.
- Write the default in the **declaration**, usually in the header, and never repeat it in the definition.
- Use a default when the **logic is identical** and a value varies. Use an **overload** when the behaviour genuinely differs.
- Combining a default with an overload of the same name easily produces an **ambiguous call**.

---
