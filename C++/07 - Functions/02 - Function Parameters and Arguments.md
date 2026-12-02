# Function Parameters and Arguments

*C++ › Functions*

Source: https://algorithmxlr8.io/languages/cpp/module-7-functions/cpp-function-parameters-and-arguments

The two words are used loosely in conversation and they mean different things. A **parameter** is the variable named in the function's definition. An **argument** is the actual value supplied at the call site.  
  
Getting the distinction straight makes the rest of this module considerably easier, because pass by value, reference and pointer are all statements about how an argument becomes a parameter.

---

## 1. Parameters Are Declared, Arguments Are Supplied

Parameters appear once, in the function's signature, and behave like local variables inside the body. Arguments appear at every call, and there is one for each parameter unless the function has defaults.

![Parameters named in the function signature and arguments supplied at the call site](images/cpp-function-parameters-and-arguments/1785588173336-101001841.png)

*Parameters are written once. Arguments are written at every call.*

```cpp
#include <iostream>
using namespace std;

// a and b are parameters
int add(int a, int b) {
    return a + b;
}

int main() {
    int x = 3, y = 7;

    cout << add(3, 7) << endl;        // 3 and 7 are arguments
    cout << add(x, y) << endl;         // x and y are arguments
    cout << add(x + 1, y * 2) << endl; // expressions are fine too

    return 0;
}
```

---

## 2. Matching Is by Position

Arguments are bound to parameters strictly **left to right**. The names have nothing to do with it, so passing variables whose names happen to match the parameters gives you no protection at all against getting the order wrong.

![Arguments bound to parameters strictly by position with the names playing no part](images/cpp-function-parameters-and-arguments/1785588173336-864830673.png)

*The compiler counts positions. It does not read your variable names.*

```cpp
#include <iostream>
using namespace std;

void printRange(int start, int end) {
    for (int i = start; i <= end; i++) cout << i << " ";
    cout << endl;
}

int main() {
    int start = 1, end = 5;

    printRange(start, end);   // 1 2 3 4 5
    printRange(end, start);   // prints nothing, and compiles fine

    return 0;
}
```

> **C++ has no named arguments**
>
> Unlike Python or Kotlin, you cannot write printRange(end: 5, start: 1). Order is the only thing that binds an argument to a parameter, which is why long parameter lists are risky.

---

## 3. Implicit Conversions Happen Silently

If an argument's type does not match the parameter's, C++ applies an implicit conversion where one exists. That is often convenient and it means a `double` passed to an `int` parameter is **truncated without any warning**.

![A floating point argument being silently truncated when the parameter is an integer type](images/cpp-function-parameters-and-arguments/1785588173337-633627582.png)

*The call compiles, the value changes, and nothing tells you.*

```cpp
#include <iostream>
using namespace std;

void show(int n) { cout << n << endl; }

int main() {
    show(42);        // 42
    show(3.9);       // 3, truncated silently
    show('A');       // 65, the character code
    show(true);      // 1

    return 0;
}
```

Compiling with `-Wconversion` turns these into warnings. Marking a constructor or function `explicit`, covered in Module 13, is how you refuse the conversion entirely for your own types.

---

## 4. Evaluation Order of Arguments

Before C++17, the order in which arguments were evaluated was **unspecified**. A compiler could evaluate them in any order, so a call whose arguments had side effects could behave differently on different compilers.

![Two function call arguments whose evaluation order is not fixed, making side effects unreliable](images/cpp-function-parameters-and-arguments/1785588173337-501677274.png)

*Two compilers, two orders, two different results from the same source.*

```cpp
#include <iostream>
using namespace std;

int counter = 0;
int next() { return ++counter; }

void show(int a, int b) { cout << a << " " << b << endl; }

int main() {
    show(next(), next());   // could print 1 2 or 2 1 before C++17

    // unambiguous
    int first = next();
    int second = next();
    show(first, second);

    return 0;
}
```

C++17 tightened this for some cases and the safe habit has not changed: if an argument has a side effect, evaluate it into a named variable first.

---

## 5. Too Many Parameters

Because matching is positional and there are no named arguments, a function with five or six parameters of similar types is genuinely dangerous. Swapping two is easy to do, compiles cleanly and produces wrong behaviour.

![A long positional parameter list allowing two arguments to be swapped by mistake, compared with a struct of named fields](images/cpp-function-parameters-and-arguments/1785588173337-717282603.png)

*A struct turns a positional mistake into something you cannot write.*

```cpp
#include <iostream>
#include <string>
using namespace std;

// risky: four ints in a row
void createUser(string name, int age, int height, int weight, int score);

// safer: the names are at the call site
struct UserData {
    string name;
    int age;
    int height;
    int weight;
    int score;
};

void createUser(const UserData& data);

int main() {
    createUser({.name = "Asha", .age = 24, .height = 165,
                .weight = 58, .score = 91});   // designated initialisers, C++20
    return 0;
}
```

---

## 6. Key Takeaways

- A **parameter** is declared in the function signature. An **argument** is the value supplied at the call.
- Matching is **strictly positional**, and C++ has no named arguments, so variable names give no protection against a wrong order.
- **Implicit conversions** are applied silently, including truncating a double to an int.
- Argument **evaluation order** is not something to rely on. Evaluate side effects into named variables first.
- Long parameter lists of similar types are error prone, and a **struct** puts the names back at the call site.

---
