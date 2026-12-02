# constexpr

*C++ › Modern C++ Features*

Source: https://algorithmxlr8.io/languages/cpp/module-23-modern-c-features/cpp-constexpr

Some computations never need to wait for the program to actually run. An array's fixed size or a lookup table built from a formula or a conversion factor derived from other constants can all in principle be worked out once while the compiler is doing its job rather than every single time the program executes.

constexpr is the keyword that tells the compiler a value or a function is eligible to be evaluated at compile time. It moves work out of runtime entirely whenever the inputs allow it.

---

## 1. What This Topic Means By constexpr

constexpr marks a variable or function or constructor as usable in a context that requires a compile time constant. For a variable this means its value must be computable while the program is being compiled. For a function it means the compiler is allowed to evaluate it during compilation when its arguments are themselves compile time constants.

---

## 2. constexpr Variables

A constexpr variable must be initialized with an expression the compiler can fully evaluate while compiling. Anything that depends on runtime input such as user input or the current time cannot be used.

```cpp
#include <iostream>
int main() {
    constexpr int maxUsers = 100;
    constexpr double pi = 3.14159;
    constexpr int total = maxUsers * 2; // fine, computed from another constexpr

    std::cout << maxUsers << " " << pi << " " << total << std::endl;
    return 0;
}
```

> **Stronger than const**
>
> const only promises a value will not change after initialization. That initial value can still come from something only known at runtime such as a function call that reads a file. constexpr additionally promises the value is known during compilation itself.

---

## 3. constexpr Compared To const

```cpp
#include <iostream>
int getRuntimeValue() { return 42; } // pretend this reads from a file or similar

int main() {
    const int a = getRuntimeValue();      // fine, const does not require compile time evaluation
    // constexpr int b = getRuntimeValue(); // would not compile, not a compile time constant

    constexpr int c = 42; // fine, a literal is always a compile time constant
    std::cout << a << " " << c << std::endl;
    return 0;
}
```

| Aspect | const | constexpr |
|---|---|---|
| Value can change after initialization | No | No |
| Initializer can be a runtime value | Yes | No, must be known at compile time |
| Usable as an array size | Only if it happens to also be a compile time constant | Always |

![How a constexpr function gets evaluated](images/cpp-constexpr/1789233114027-291465101.png)

*The compiler evaluates it at compile time when possible and falls back to running it normally at runtime otherwise*

---

## 4. constexpr Functions

A constexpr function can be evaluated by the compiler at compile time when called with arguments that are themselves compile time constants. Called with a value only known at runtime the exact same function still works. It just runs normally like any ordinary function instead.

```cpp
#include <iostream>
constexpr int square(int n) {
    return n * n;
}

int main() {
    constexpr int compileTimeResult = square(5); // computed while compiling
    std::cout << compileTimeResult << std::endl;

    int x;
    std::cin >> x;
    int runtimeResult = square(x); // computed normally, x is not known until the program runs
    std::cout << runtimeResult << std::endl;
    return 0;
}
```

> **One function two possible execution times**
>
> square never changes. Whether it actually runs during compilation or during execution depends entirely on whether the compiler can prove its argument is a compile time constant at each specific call site.

---

## 5. Using constexpr For Array Sizes

An array's size in C++ must be a compile time constant. constexpr is the standard way to compute that size from a formula instead of hardcoding a plain literal number.

```cpp
#include <iostream>
constexpr int computeBufferSize(int itemCount, int itemSize) {
    return itemCount * itemSize;
}

int main() {
    constexpr int size = computeBufferSize(10, 4);
    int buffer[size]; // legal, size is a compile time constant
    std::cout << "Buffer holds " << size << " bytes" << std::endl;
    return 0;
}
```

---

## 6. Loops Inside constexpr Functions

The original C++11 rules for constexpr functions were extremely restrictive and limited to essentially a single return statement. C++14 relaxed this considerably and now allows loops and local variables and multiple statements inside a constexpr function body.

```cpp
#include <iostream>
constexpr int factorial(int n) {
    int result = 1;
    for (int i = 2; i <= n; i++) {
        result *= i;
    }
    return result;
}

int main() {
    constexpr int fact5 = factorial(5); // computed entirely at compile time
    std::cout << fact5 << std::endl; // 120
    return 0;
}
```

> **A meaningful jump in capability**
>
> Under the original C++11 rules factorial above would have needed to be rewritten as a single recursive expression instead of a loop. C++14's relaxed rules let constexpr functions read almost exactly like ordinary functions.

---

## 7. constexpr Constructors

A class can have a constexpr constructor which allows objects of that class to be created as compile time constants. This requires every member to be initialized from a compile time constant expression too.

```cpp
#include <iostream>
class Point {
public:
    constexpr Point(double xVal, double yVal) : x(xVal), y(yVal) {}
    constexpr double distanceSquaredFromOrigin() const {
        return x * x + y * y;
    }
    double x, y;
};

int main() {
    constexpr Point p(3.0, 4.0);
    constexpr double distSquared = p.distanceSquaredFromOrigin(); // computed at compile time
    std::cout << distSquared << std::endl; // 25
    return 0;
}
```

---

## 8. if constexpr For Compile Time Branching

if constexpr evaluates its condition at compile time and only compiles the branch that actually applies. It discards the other one entirely rather than generating code for both and choosing at runtime. This matters most inside template functions where the discarded branch might not even be valid code for every possible type.

```cpp
#include <iostream>
#include <type_traits>

template<typename T>
auto describe(T value) {
    if constexpr (std::is_integral<T>::value) {
        return value * 2;
    } else {
        return value + value;
    }
}

int main() {
    std::cout << describe(5) << std::endl;      // uses the integral branch
    std::cout << describe(2.5) << std::endl;    // uses the other branch
    return 0;
}
```

> **Different from an ordinary if**
>
> A plain if inside a template still has to compile both branches for every type even if one branch is never actually taken at runtime for a given type. if constexpr genuinely throws away the branch that does not apply. That is what allows each branch to contain code that would not even compile for the other type.

---

## 9. constexpr And Function Overloading

constexpr on a function does not create a separate overload from a non constexpr version with the same signature. It is the same single function. It just additionally qualifies for compile time evaluation when possible.

```cpp
#include <iostream>
constexpr int add(int a, int b) {
    return a + b;
}

int main() {
    constexpr int compileTime = add(2, 3); // compile time
    int x = 10, y = 20;
    int runtime = add(x, y); // same function, runs normally at runtime
    std::cout << compileTime << " " << runtime << std::endl;
    return 0;
}
```

---

## 10. consteval For Mandatory Compile Time Evaluation

Since C++20 consteval marks a function that must always be evaluated at compile time. Unlike constexpr there is no fallback to runtime execution. Calling a consteval function with anything that is not a compile time constant simply fails to compile.

```cpp
#include <iostream>
consteval int squareAlways(int n) {
    return n * n;
}

int main() {
    constexpr int result = squareAlways(5); // fine, compile time
    std::cout << result << std::endl;
    // int x; std::cin >> x; squareAlways(x); // would not compile, x is not known at compile time
    return 0;
}
```

> **Stronger guarantee than constexpr**
>
> constexpr offers compile time evaluation as a possibility. consteval demands it as a requirement. Reach for consteval specifically when a function's entire purpose depends on running during compilation such as generating a value that must feed into another compile time constant.

---

## 11. constinit For Guaranteed Static Initialization

Since C++20 constinit ensures a variable with static storage duration is initialized at compile time. This avoids the so called static initialization order problem where global variables in different files can be initialized in an unpredictable order relative to each other. Unlike constexpr a constinit variable is still allowed to change after initialization.

```cpp
#include <iostream>
constinit int globalCounter = 0; // guaranteed compile time initialization, but still mutable

void increment() {
    globalCounter++; // fine, constinit does not make it const
}

int main() {
    increment();
    increment();
    std::cout << globalCounter << std::endl; // 2
    return 0;
}
```

---

## 12. constexpr And Static Assertions

static_assert checks a condition at compile time and stops the build with a message if it fails. It pairs naturally with constexpr functions and variables since both operate in the same compile time world.

```cpp
#include <iostream>
constexpr int square(int n) { return n * n; }

static_assert(square(5) == 25, "square is broken");

int main() {
    std::cout << "Build succeeded, the assertion held" << std::endl;
    return 0;
}
```

> **A test that runs during compilation**
>
> If square(5) had produced anything other than 25 the program would fail to compile at all rather than fail a test later. This catches certain classes of bugs far earlier than a runtime test ever could.

---

## 13. constexpr Members Inside A Class

A class can declare a constexpr static data member directly. This gives it a fixed compile time value shared by every instance without needing a separate definition outside the class the way older static const members sometimes required.

```cpp
#include <iostream>
class Circle {
public:
    static constexpr double pi = 3.14159;

    constexpr explicit Circle(double r) : radius(r) {}
    constexpr double area() const { return pi * radius * radius; }

    double radius;
};

int main() {
    constexpr Circle c(2.0);
    constexpr double a = c.area(); // fully computed at compile time
    std::cout << a << std::endl;
    return 0;
}
```

---

## 14. Recursive constexpr Functions

Recursion remains a fully valid way to write a constexpr function even after C++14 allowed loops. Some computations still read more naturally as recursion than as a loop especially ones translated directly from a mathematical definition.

```cpp
#include <iostream>
constexpr int fibonacci(int n) {
    return n <= 1 ? n : fibonacci(n - 1) + fibonacci(n - 2);
}

int main() {
    constexpr int result = fibonacci(10);
    std::cout << result << std::endl; // 55
    return 0;
}
```

> **Compile time recursion still has limits**
>
> A compiler enforces a maximum recursion depth and a maximum number of steps for compile time evaluation. An extremely deep or expensive recursive constexpr computation can hit that limit and force a fallback to runtime evaluation or a compile error depending on the specific case.

---

## 15. Common Mistakes

- Expecting a constexpr function to always run at compile time when it only becomes eligible to when called with compile time constant arguments
- Confusing const with constexpr and assuming const alone guarantees compile time evaluation
- Writing a constexpr function with a loop and forgetting that this requires at least C++14
- Reaching for consteval when constexpr with its optional fallback to runtime was actually the better fit
- Using an ordinary if instead of if constexpr inside a template function and hitting a compile error from a branch that does not apply to every possible type
- Assuming constinit makes a variable immutable the way constexpr on a variable does

---

## 16. A Realistic Worked Example

A small lookup table generated entirely at compile time shows constexpr doing real work rather than just wrapping a trivial literal.

```cpp
#include <iostream>
#include <array>

constexpr int square(int n) { return n * n; }

constexpr std::array<int, 10> buildSquaresTable() {
    std::array<int, 10> table{};
    for (int i = 0; i < 10; i++) {
        table[i] = square(i);
    }
    return table;
}

int main() {
    constexpr auto squares = buildSquaresTable(); // entire table computed at compile time
    std::cout << squares[7] << std::endl; // 49
    return 0;
}
```

> **Nothing in this table costs anything at runtime**
>
> By the time the program actually runs squares is already a finished array baked directly into the compiled binary. No loop or multiplication happens while the program executes at all.

---

## 17. When constexpr Is Not Worth Reaching For

Not every function benefits from constexpr. A function whose arguments are essentially always runtime values such as user input or the results of a network call gains nothing from being marked constexpr since the compiler will never actually be able to evaluate it early.

| Situation | constexpr Worth It |
|---|---|
| A math formula used for both fixed configuration values and runtime data | Yes, benefits both use cases |
| A pure function computing an array size or lookup table | Yes, this is the ideal use case |
| A function that always reads from a file or the network | No, arguments are never compile time constants |
| A function with heavy side effects like printing or modifying global state | No, constexpr functions must be free of most side effects |

---

## 18. Checking Compile Time Evaluation Actually Happened

std::is_constant_evaluated from C++20 lets a function's body itself detect whether it is currently being evaluated at compile time. This allows one implementation to switch behavior depending on which context it runs in.

```cpp
#include <iostream>
#include <type_traits>

constexpr int compute(int n) {
    if (std::is_constant_evaluated()) {
        return n * n; // simple path used during compile time evaluation
    } else {
        return n * n; // could be a different runtime optimized path here instead
    }
}

int main() {
    constexpr int a = compute(5); // compile time path
    int x = 5;
    int b = compute(x); // runtime path
    std::cout << a << " " << b << std::endl;
    return 0;
}
```

> **A tool for advanced library code**
>
> Most everyday constexpr functions never need this check since the exact same logic works fine in both contexts. It matters for library authors optimizing a function differently for compile time versus runtime execution.

---

## 19. A Quick Reference Across This Family Of Keywords

Keeping these four straight avoids reaching for the wrong one out of habit once a codebase starts using every level of compile time guarantee available in modern C++.

> **This closes out Module 23**
>
> Multithreading is the next module in this course and it moves from compile time concerns entirely into concurrent execution at runtime.

| Keyword | What It Guarantees |
|---|---|
| const | The value will not change after initialization |
| constexpr | Eligible for compile time evaluation when possible, still works at runtime otherwise |
| consteval | Must always be evaluated at compile time, no runtime fallback exists |
| constinit | Static initialization happens at compile time, the variable can still change afterward |

---

## 20. Key Takeaways

- constexpr marks a variable or function as eligible for compile time evaluation
- A constexpr variable must be initialized from an expression fully computable during compilation
- const only promises immutability while constexpr additionally promises compile time evaluation
- A constexpr function still works normally at runtime when called with arguments that are not compile time constants
- C++14 relaxed constexpr function rules to allow loops and multiple statements instead of only a single return expression
- A constexpr constructor lets objects of a class be created as compile time constants
- if constexpr discards the branch that does not apply at compile time rather than compiling both branches for every type
- consteval requires compile time evaluation with no runtime fallback while constexpr allows one
- constinit guarantees compile time initialization for a static variable that is still allowed to change afterward
- constexpr functions must stay mostly free of side effects like printing or modifying global state
- static_assert combined with a constexpr function catches certain bugs during the build instead of at runtime
