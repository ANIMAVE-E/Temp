# Constants and Literals

*C++ › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/cpp/module-2-variables-and-data-types/cpp-constants-and-literals

Every code example so far in this module, from the shopping cart total in Variables in C++ to the temperature readings in Type Modifiers, has used **literal** values like 25, 3.14, or 'A' directly in code. This topic looks closely at those literals, and at **constants**, values that are deliberately locked in place so they can never be accidentally changed after being set.  
  
Constants are a genuinely important habit in real code, they turn an accidental typo that reassigns something that should never change into a compile time error instead of a silent, hard to trace bug.

---

## 1. const: Variables That Cannot Be Reassigned

The **const** keyword, placed before a variable's type, declares that variable's value as fixed once initialized. A const variable must be given a value at the point it is declared, and any later attempt to reassign it is a **compile time error**, caught before the program ever runs.

```cpp
#include <iostream>
using namespace std;

int main() {
    const double taxRate = 0.08; // must be initialized here, cannot change later
    cout << "Tax rate: " << taxRate << endl;

    // taxRate = 0.09; // this line would fail to compile, taxRate is const
    return 0;
}
```

![A const variable locked at its initial value, any later reassignment is rejected at compile time](images/cpp-constants-and-literals/1784626868562-78351831.png)

*Once a const variable is initialized, the compiler itself enforces that it can never be reassigned, turning a whole class of accidental mistakes into a build failure instead of a runtime bug.*

> **constexpr, a stricter cousin**
>
> Modern C++ also offers constexpr, which goes further than const by requiring the value to be known at compile time, not just fixed at run time. constexpr is covered in its own dedicated topic in the Modern C++ Features module later in this course, const is the right starting point for now.

---

## 2. #define: The Older, C-Style Macro Constant

Before const existed in C, programs commonly used the **preprocessor**, a text substitution step that runs before the actual compiler, to define constants with #define. Every occurrence of the defined name in the source file is textually replaced with its value before compilation even begins.

```cpp
#include <iostream>
#define MAX_USERS 100
using namespace std;

int main() {
    cout << "Max users allowed: " << MAX_USERS << endl;
    // the preprocessor has already replaced MAX_USERS with 100
    // by the time the compiler actually sees this line
    return 0;
}
```

![The preprocessor replacing every occurrence of a defined name with its literal text before compilation](images/cpp-constants-and-literals/1784626872039-250858014.png)

*hash define performs pure text substitution before the real compiler ever runs, MAX_USERS never actually exists as a typed value, it is simply replaced with the text 100 everywhere it appears.*

---

## 3. Why Modern C++ Prefers const and constexpr

#define macro constants are honestly discouraged in modern C++ style guides, for concrete reasons rather than mere convention. A #define name has **no type**, it is just text, so the compiler cannot type check how it is used. It also has **no scope**, it is visible everywhere from the point it is defined onward, ignoring the normal block and function scoping rules covered later in this module, and it cannot be safely stepped through in a debugger the way a real variable can.

| Aspect | #define | const |
|---|---|---|
| Has a real type | No, pure text substitution | Yes, fully typed like any variable |
| Respects scope | No, visible everywhere after it is defined | Yes, follows normal scoping rules |
| Checked by the compiler | No, the preprocessor runs before the compiler even sees it | Yes, type errors are caught at compile time |
| Visible to a debugger | No, already replaced with plain text by compile time | Yes, behaves like a normal variable |

![const and constexpr shown as typed and scoped, versus hash define shown as untyped text substitution](images/cpp-constants-and-literals/1784626874528-665823578.png)

*const and constexpr give the compiler real information to check, hash define gives it nothing but replaced text, which is exactly why modern style guides steer away from it for defining constants.*

> **#define still has real uses**
>
> This is not a claim that #define is useless, it remains the standard tool for conditional compilation and include guards, covered in the Preprocessor Directives topic later in this course. The guidance here is specifically about defining constant values, where const and constexpr are the safer, modern choice.

---

## 4. Literal Suffixes

A **literal** is a value written directly in code, like 100 or 3.14. By default, C++ assigns each literal a natural type based on its form, a whole number like 100 is an int, a decimal like 3.14 is a double. A **literal suffix**, a letter appended directly after the value, overrides that default and pins the literal to a specific type instead.

```cpp
long bigNumber = 100L;        // L suffix: this literal is a long
float shortPi = 3.14f;        // f suffix: this literal is a float, not a double
unsigned int count = 100u;    // u suffix: this literal is unsigned
long long hugeNumber = 100LL; // LL suffix: this literal is a long long
unsigned long long combo = 100ULL; // suffixes can combine
```

![Literal suffixes L, f, and u pinning 100L, 3.14f, and 100u to long, float, and unsigned int respectively](images/cpp-constants-and-literals/1784626876642-201132637.png)

*A suffix directly after a literal overrides its default type, this matters for correctness whenever a literal is used in a context that expects a specific, non-default type.*

| Suffix | Meaning | Example |
|---|---|---|
| L | long | 100L |
| LL | long long | 100LL |
| U or u | unsigned | 100u |
| F or f | float | 3.14f |
| ULL | unsigned long long, suffixes combine | 100ULL |

> **Why the f suffix genuinely matters**
>
> Without the f suffix, 3.14 is a double by default. Assigning double literal, 3.14, directly into a float variable still works through implicit conversion, but writing 3.14f is more precise and avoids a silent, unnecessary double to float narrowing on the literal itself, a small but genuine habit worth building.

---

## 5. String and Character Literals

C++ distinguishes sharply between two kinds of text literal based on the quote marks used. Text in **double quotes**, like "Hello", is a **string literal**. A single character in **single quotes**, like 'H', is a **char literal**. These are not interchangeable, a char literal must contain exactly one character, and mixing up the quote style is a real, common beginner mistake that produces a compile error.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    char initial = 'H';           // single quotes, exactly one character
    string name = "Himanshu";     // double quotes, a full string

    cout << initial << ". " << name << endl;
    return 0;
}
```

![A double quoted string literal contrasted with a single quoted char literal](images/cpp-constants-and-literals/1784626879227-73768323.png)

*Double quotes always produce a string style literal, single quotes always produce a single char, the two are genuinely different types under the hood.*

> **A preview of std::string**
>
> This example already uses std::string, C++'s standard library string type, ahead of its own dedicated topic in the Strings module later in this course. For now, the key point is simply the quoting distinction: double quotes for text, single quotes for one character.

---

## 6. A Real Example: Configuring a Program with Constants

Putting this topic together, here is a small, realistic program that uses const for values that genuinely should never change while it runs, a mix of literal suffixes for precision, and both quote styles for text.

```cpp
#include <iostream>
#include <string>
using namespace std;

int main() {
    const string appName = "InventoryTracker";
    const int maxItems = 500;
    const float lowStockThreshold = 0.1f; // 10 percent, kept as a float on purpose
    const char statusOk = 'K';

    cout << appName << " configuration:" << endl;
    cout << "Max items: " << maxItems << endl;
    cout << "Low stock threshold: " << lowStockThreshold << endl;
    cout << "Status code: " << statusOk << endl;
    return 0;
}
```

---

## 7. Key Takeaways

- **const** locks a variable's value after initialization, any later reassignment is caught as a compile time error.
- **#define** is the older, C-style way to name a constant, it is pure text substitution performed by the preprocessor before compilation, with no type and no scope.
- Modern C++ generally prefers **const** and **constexpr** over #define for constants, since both are typed, scoped, and checked by the compiler.
- **Literal suffixes** like L, f, and u pin a literal to a specific type, such as long, float, or unsigned, overriding its default type.
- Double quotes always produce a **string literal**, single quotes always produce a single **char literal**, and the two are not interchangeable.
- The next topic, sizeof Operator, shows how to query exactly how many bytes any of these types, or your own const variables, occupy on a given machine.
