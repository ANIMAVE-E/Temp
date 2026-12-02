# Preprocessor Directives

*C++ › Advanced Topics*

Source: https://algorithmxlr8.io/languages/cpp/module-25-advanced-topics/cpp-preprocessor-directives

Before a single line of actual C++ gets compiled a completely separate step runs over the source text first. That step is the preprocessor and it understands nothing about types or classes or scope. It only performs text substitution based on lines starting with a hash symbol.

Every #include already used throughout this entire course is a preprocessor directive. This topic covers what else that same mechanism can do and where modern C++ has replaced older preprocessor tricks with safer language features.

---

## 1. What This Topic Means By A Preprocessor Directive

A preprocessor directive is a line starting with # that the preprocessor acts on before the compiler ever sees the resulting text. Directives can include other files and define text substitutions and conditionally include or exclude entire blocks of code based on simple checks.

![Where the preprocessor fits in building a program](images/cpp-preprocessor-directives/1789235734421-148130691.png)

*The preprocessor runs first and produces plain expanded source text with no directives left for the compiler to see*

---

## 2. Header Guards

A header file included by more than one source file either directly or indirectly risks having its contents processed twice which usually causes a redefinition error. A header guard uses conditional directives to make sure a header's contents are only ever processed once per translation unit.

```cpp
// somefile.h
#ifndef SOMEFILE_H
#define SOMEFILE_H

int addTwo(int x);

#endif
```

> **Why the specific name matters**
>
> SOMEFILE_H needs to be unique across the entire project. Two different headers accidentally using the same guard name would cause the second one to be silently skipped entirely. That is a bug that can be very confusing to track down.

---

## 3. pragma once As A Modern Alternative

#pragma once achieves the exact same effect as a header guard with a single line and no need to invent a unique macro name at all. It is not officially part of the C++ standard but every major compiler in wide use today supports it.

```cpp
// somefile.h
#pragma once

int addTwo(int x);
```

> **Nearly universal in practice despite not being standard**
>
> Every major compiler supports pragma once and it removes an entire category of naming collisions. Most modern C++ codebases use it by default over the traditional ifndef guard pattern.

---

## 4. Object Like Macros

#define can create a simple text substitution with no parameters. It replaces every later occurrence of a name with the given text before compilation even begins.

```cpp
#include <iostream>
#define MAX_USERS 100

int main() {
    int limit = MAX_USERS; // literally becomes int limit = 100; before compiling
    std::cout << limit << std::endl;
    return 0;
}
```

> **constexpr is almost always the better choice today**
>
> A macro constant has no type and is invisible to the debugger by name and follows none of the scoping rules covered throughout this course. A real constexpr constant gives a typed variable that respects scope and shows up correctly in a debugger with none of a macro's downsides.

---

## 5. Function Like Macros

A macro can also take parameters and substitute them directly into the replacement text wherever they appear. Every parameter and the entire expansion should be wrapped in parentheses to avoid surprises from operator precedence.

```cpp
#include <iostream>
#define SQUARE(x) ((x) * (x))

int main() {
    std::cout << SQUARE(5) << std::endl;     // 25
    std::cout << SQUARE(2 + 3) << std::endl; // still 25, the parentheses protect this
    return 0;
}
```

> **What happens without the parentheses**
>
> A careless #define SQUARE(x) x * x would expand SQUARE(2 + 3) into 2 + 3 * 2 + 3 which evaluates to 11 instead of the intended 25. Every macro parameter and the overall expansion need their own parentheses specifically to prevent this class of bug.

---

## 6. The Multiple Evaluation Trap

Even with correct parentheses a function like macro still textually substitutes its argument everywhere the parameter appears in the macro body. An argument with a side effect ends up running that side effect multiple times.

```cpp
#include <iostream>
#define SQUARE(x) ((x) * (x))

int sideEffectCounter = 0;

int nextValue() {
    sideEffectCounter++;
    return sideEffectCounter;
}

int main() {
    int result = SQUARE(nextValue()); // nextValue() actually runs twice here
    std::cout << result << std::endl;          // 1 * 2, not 1 * 1
    std::cout << sideEffectCounter << std::endl; // 2, not 1
    return 0;
}
```

> **A real function or template has no such problem**
>
> A real constexpr square function evaluates its argument exactly once no matter what that argument does since it is a genuine function call rather than a textual substitution. This is one of the strongest reasons modern C++ prefers small inline functions or templates over function like macros.

---

## 7. Conditional Compilation

ifdef and ifndef and if and elif and else and endif let entire blocks of code be included or excluded from compilation based on whether a macro is defined or a condition evaluates to true. This is commonly used for platform specific code.

```cpp
#include <iostream>
int main() {
#ifdef _WIN32
    std::cout << "Compiling on Windows" << std::endl;
#elif defined(__APPLE__)
    std::cout << "Compiling on macOS" << std::endl;
#else
    std::cout << "Compiling on some other platform" << std::endl;
#endif
    return 0;
}
```

---

## 8. Predefined Macros

The compiler automatically defines several useful macros without any #define needed. These give code access to information about its own location or the current compilation environment.

| Macro | Expands To |
|---|---|
| __FILE__ | The current source file's name as a string |
| __LINE__ | The current line number as an integer |
| __func__ | The name of the current function as a string, technically a compiler provided variable rather than a macro but used the same way |
| __cplusplus | A number identifying which C++ standard is being used to compile |
| NDEBUG | Defined by build systems for a release build, commonly used to strip out debug only code |

```cpp
#include <iostream>
int main() {
    std::cout << "File: " << __FILE__ << std::endl;
    std::cout << "Line: " << __LINE__ << std::endl;
    std::cout << "Function: " << __func__ << std::endl;
    std::cout << "C++ standard: " << __cplusplus << std::endl;
    return 0;
}
```

---

## 9. error And warning Directives

#error deliberately stops compilation with a custom message. This is useful for catching an invalid configuration early rather than letting it fail confusingly much later.

```cpp
#include <iostream>
#if !defined(SUPPORTS_FEATURE_X)
// #error "This code requires SUPPORTS_FEATURE_X to be defined"
#endif

int main() {
    std::cout << "Compiled successfully" << std::endl;
    return 0;
}
```

> **Left commented out deliberately in this example**
>
> Uncommenting the #error line above would immediately stop this example from compiling which is exactly the point of the directive. It is shown commented out here purely so this topic's own code can still compile cleanly.

---

## 10. The Stringizing Operator

The # operator inside a macro definition turns its argument into a string literal exactly as written rather than substituting its value. This is useful for turning a variable name itself into text for debugging or error messages.

```cpp
#include <iostream>
#define PRINT_VAR(x) std::cout << #x << " = " << (x) << std::endl

int main() {
    int score = 95;
    PRINT_VAR(score); // expands to std::cout << "score" << " = " << (score) << std::endl
    return 0;
}
```

> **Captures the exact source text**
>
> #x turns whatever was literally typed as the argument into a quoted string. This is different from just printing x's value since it captures the variable's name itself as text.

---

## 11. The Token Pasting Operator

The ## operator glues two tokens together into a single new token. This is useful for generating a family of related names from a pattern.

```cpp
#include <iostream>
#define MAKE_GETTER(name) int get##name() { return name##Value; }

int widthValue = 10;
MAKE_GETTER(width) // expands to: int getwidth() { return widthValue; }

int main() {
    std::cout << getwidth() << std::endl;
    return 0;
}
```

> **A niche tool best used sparingly**
>
> Token pasting can generate a lot of repetitive boilerplate from a short pattern but it also makes code much harder to search for and step through in a debugger. Most modern codebases reach for templates instead whenever the same underlying problem can be solved that way.

---

## 12. Variadic Macros

A macro can accept a variable number of arguments using an ellipsis in its parameter list. __VA_ARGS__ then stands in for whatever was actually passed.

```cpp
#include <iostream>
#define LOG_ITEMS(...) std::cout << __VA_ARGS__ << std::endl

int main() {
    LOG_ITEMS("Value: " << 42);
    return 0;
}
```

---

## 13. Common Mistakes

- Forgetting parentheses around a function like macro's parameters or its overall expansion
- Passing an expression with a side effect into a macro and being surprised it runs more than once
- Reaching for #define to create a constant instead of constexpr
- Reaching for a function like macro instead of a small inline function or template
- Two different headers accidentally using the same header guard name
- Forgetting that macros have no scope at all and can silently rename an identifier anywhere later in the same translation unit

---

## 14. A Realistic Worked Example

A small debug logging macro combining several ideas from this topic shows one of the few places function like macros still earn their place in modern code. __FILE__ and __LINE__ can only be captured correctly through the preprocessor at the exact call site.

```cpp
#include <iostream>
#define LOG_DEBUG(msg) \
    std::cout << "[" << __FILE__ << ":" << __LINE__ << "] " << msg << std::endl

int main() {
    LOG_DEBUG("Starting up");
    int x = 5;
    LOG_DEBUG("x is " << x);
    return 0;
}
```

A regular function could never see __FILE__ or __LINE__ for its caller's own source location and only sees wherever the function itself was written. The macro expands directly at each call site which is exactly why this is one of the legitimate remaining uses for a function like macro.

---

## 15. Why Modern C++ Reaches For The Preprocessor Less Often

constexpr replaces macro constants with real typed values. Templates and inline functions replace most function like macros with genuine type checked code. Enums and enum classes replace groups of related #define flags. What remains for the preprocessor is mostly header guards and conditional platform code and the rare case like source location logging that only the preprocessor can actually see.

| Old Preprocessor Approach | Modern Replacement |
|---|---|
| #define PI 3.14159 | constexpr double pi = 3.14159; |
| #define SQUARE(x) ((x) * (x)) | constexpr int square(int x) { return x * x; } |
| #define RED 0, #define GREEN 1 | enum class Color { Red, Green }; |
| #ifdef DEBUG for conditional logic | if constexpr or a runtime flag, where the branching does not need to happen before compilation |

---

## 16. Using NDEBUG For Debug Only Code

Build systems commonly define NDEBUG automatically for a release build and leave it undefined for a debug build. Code wrapped in a check for NDEBUG can include expensive checks or extra logging that only exist while developing and disappear entirely from the final release binary.

```cpp
#include <iostream>
int main() {
#ifndef NDEBUG
    std::cout << "Debug build, extra checks enabled" << std::endl;
#endif
    std::cout << "Program running" << std::endl;
    return 0;
}
```

> **assert is built on exactly this idea**
>
> The standard assert macro from the cassert header expands to nothing at all when NDEBUG is defined. That is why assertions add real overhead during development but cost nothing in a properly configured release build.

---

## 17. Include Guards Are Per File Not Per Class

A header guard protects an entire header file from being processed twice. It says nothing about whether the same class or function might be declared in two different headers that both happen to get included. That is a separate problem header guards do not solve on their own.

> **Good project organization still matters**
>
> Keeping one class declared in exactly one header and never duplicating a declaration across multiple headers avoids this entirely. Header guards protect against re-inclusion of the same file rather than against genuinely duplicate declarations spread across different files.

---

## 18. A Table Of Directives Covered In This Topic

| Directive | Purpose |
|---|---|
| #include | Copies another file's contents in at this point |
| #define | Creates an object like or function like macro |
| #ifdef, #ifndef, #if, #elif, #else, #endif | Conditionally includes or excludes source text |
| #pragma once | Prevents a header from being processed more than once, a modern alternative to ifndef guards |
| #error | Stops compilation immediately with a custom message |

---

## 19. Key Takeaways

- The preprocessor performs pure text substitution before the compiler proper ever runs
- Header guards or pragma once prevent a header's contents from being processed more than once per file
- Object like macros create untyped text substitutions and constexpr is almost always the safer modern alternative
- Function like macros need careful parentheses around every parameter and the whole expansion
- A macro argument with a side effect can run that side effect more than once since macros substitute text rather than evaluate values
- Conditional compilation with ifdef and if lets code branch based on what is defined before the compiler even runs
- Predefined macros like __FILE__ and __LINE__ give access to source location information no ordinary function can see
- constexpr and templates and enum classes have replaced most traditional uses of the preprocessor in modern C++
- Logging macros that need __FILE__ and __LINE__ at the caller's own location remain a legitimate reason to still reach for a macro

> **A closing thought on this topic**
>
> The preprocessor was once the primary way C++ handled configuration and code generation. Modern language features have taken over most of that job and left the preprocessor with a smaller but still genuinely useful role.

Recognizing which job still genuinely belongs to the preprocessor and which job a modern language feature now handles better is the real skill this topic builds toward.

> **Up next**
>
> The following topic covers const correctness which shifts back to type level guarantees the compiler enforces during the actual compilation stage rather than before it.
