# Inline Functions

*C++ › Functions*

Source: https://algorithmxlr8.io/languages/cpp/module-7-functions/cpp-inline-functions

Calling a function is not free. The arguments have to be set up, control jumps elsewhere, and a stack frame is created and torn down. For a function whose body is one line, that overhead can exceed the work being done.  
  
**Inlining** is the compiler's answer: replace the call with the function's body. The `inline` keyword is how you suggest it, and in modern C++ its more important meaning is something else entirely.

---

## 1. Replacing the Call With the Body

When a function is inlined, the compiler pastes its body at the call site instead of generating a call. There is no jump, no stack frame and no return, and the surrounding code can then be optimised together with the pasted body.

![A normal call jumping to a function and returning, compared with an inlined call where the body appears at the call site](images/cpp-inline-functions/1785588174323-821288866.png)

*The saving is the call machinery, and the bigger win is what the optimiser can then do.*

```cpp
#include <iostream>
using namespace std;

inline int square(int n) {
    return n * n;
}

int main() {
    int result = square(5);
    // the compiler may generate this instead:
    // int result = 5 * 5;    which it then folds to 25

    cout << result << endl;
    return 0;
}
```

---

## 2. The Keyword Is Only a Hint

`inline` does not force anything. The compiler decides for itself, and modern compilers routinely inline functions never marked `inline` and decline to inline ones that are. With link time optimisation they make that decision across the whole program.

![The inline keyword acting as a suggestion with the compiler making the final decision](images/cpp-inline-functions/1785588174324-742640321.png)

*It is advice. The compiler has better information than you do about the call sites.*

```cpp
#include <iostream>
using namespace std;

// marked inline, may not be inlined
inline int expensive(int n) {
    int total = 0;
    for (int i = 0; i < n; i++) total += i * i;
    return total;
}

// not marked, will almost certainly be inlined
int tiny(int n) { return n + 1; }
```

> **Do not reach for inline for speed**
>
> Compilers have made this decision better than humans for two decades. Measure first, and if a function really is a bottleneck the answer is usually an algorithmic change rather than a keyword.

---

## 3. Its Real Job: Allowing Definitions in Headers

The **one definition rule** says a function may be defined only once across the whole program. A function defined in a header and included in three source files would therefore be defined three times and fail at link time. Marking it `inline` tells the linker the duplicates are intentional and identical.

![A function defined in a header included by several source files, permitted only when it is marked inline](images/cpp-inline-functions/1785588174325-157413753.png)

*This is why inline appears in headers far more often than for performance.*

```cpp
// maths.h
#pragma once

inline int square(int n) {     // without inline: duplicate symbol
    return n * n;
}

// a.cpp and b.cpp both #include "maths.h" and both link cleanly
```

Functions defined inside a class body are implicitly `inline`, which is why header-only class definitions work without the keyword appearing anywhere.

---

## 4. The Trade-off

Inlining a one line function shrinks the code and speeds it up. Inlining a large function called from fifty places duplicates the body fifty times, which grows the binary and can push useful code out of the instruction cache, making the program *slower*.

![Inlining a small function reducing overhead while inlining a large one grows the binary and harms cache use](images/cpp-inline-functions/1785588174325-182846275.png)

*Bigger is not always faster, and the instruction cache is the reason.*

| Function | Inlining |
|---|---|
| One line getter or arithmetic | Almost always a win |
| Called from one place | Usually a win |
| Large body, many call sites | Grows the binary, may be slower |
| Recursive | Cannot be fully inlined |
| Called through a pointer | Usually cannot be inlined |

---

## 5. Against a Macro

Before `inline` existed, people used preprocessor macros to avoid call overhead. A macro is pure text substitution with no type checking, no scope and famously surprising behaviour with arguments that have side effects. An inline function has none of those problems.

![A macro performing untyped text substitution compared with an inline function that is type checked and properly scoped](images/cpp-inline-functions/1785588174325-474796950.png)

*Same performance, none of the ways a macro can go wrong.*

```cpp
#include <iostream>
using namespace std;

#define SQUARE_MACRO(x) ((x) * (x))

inline int squareFn(int x) { return x * x; }

int main() {
    int i = 5;
    cout << SQUARE_MACRO(i++) << endl;   // i incremented twice, undefined

    i = 5;
    cout << squareFn(i++) << endl;        // 25, i is 6, well defined

    return 0;
}
```

---

## 6. Key Takeaways

- **Inlining** replaces a call with the function's body, removing the call overhead and letting the optimiser see through it.
- The `inline` keyword is a **hint the compiler may ignore**, and modern compilers make the decision well on their own.
- Its more important role today is allowing a function to be **defined in a header** without breaking the one definition rule.
- Inlining a large function into many call sites **grows the binary** and can be slower through worse cache behaviour.
- An inline function is **always better than a macro**, because it is type checked, properly scoped and evaluates its arguments once.

---
