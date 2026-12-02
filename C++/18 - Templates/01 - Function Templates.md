# Function Templates

*C++ › Templates*

Source: https://algorithmxlr8.io/languages/cpp/module-18-templates/cpp-function-templates

Module 15's Function Overloading Recap showed writing separate printValue functions for int double and string all doing conceptually the same thing. A **function template** lets one single function definition work across any type at all instead of writing a near identical overload by hand for every type that might ever be needed.

---

## 1. The Problem Templates Solve

Writing a max function for int then a nearly identical one for double then another for every other comparable type means repeating the exact same logic over and over with only the type changing. A function template lets that logic be written exactly once and reused for any type the compiler is asked to generate it for.

```cpp
int maxInt(int a, int b) { return a > b ? a : b; }
double maxDouble(double a, double b) { return a > b ? a : b; }
// the logic is identical every time, only the type changes
```

---

## 2. Declaring a Function Template

A function template is declared with template followed by a placeholder type name in angle brackets written right before the function itself. That placeholder is conventionally named T and stands in for whatever real type gets used at each call site.

![A single max function template instantiated three different ways for int double and string depending on what arguments are passed at each call site](images/cpp-function-templates/1789104778060-705694280.png)

*One template definition can be instantiated for many different types without rewriting the logic for each one.*

```cpp
#include <iostream>
#include <string>
template <typename T>
T maxValue(T a, T b) {
    return a > b ? a : b;
}

int main() {
    std::cout << maxValue(3, 7) << std::endl;       // T becomes int
    std::cout << maxValue(3.5, 7.2) << std::endl;    // T becomes double
    std::cout << maxValue<std::string>("a", "b") << std::endl; // T explicitly set to string
    return 0;
}
```

---

## 3. typename Versus class in a Template Parameter

template  and template  mean exactly the same thing in this position. Both keywords are accepted interchangeably here even though class also has its ordinary unrelated meaning elsewhere in C++. typename is the more modern and more commonly preferred style in template parameter lists.

---

## 4. Template Argument Deduction

In most cases nothing needs to be written to tell the compiler what T should be. The compiler looks at the actual arguments passed at a call site and deduces T automatically from them. That is exactly what happened with the earlier maxValue call using two ints where T was deduced to be int without anyone writing it explicitly.

```cpp
maxValue(3, 7);        // T deduced as int automatically
maxValue<int>(3, 7);   // T specified explicitly, same result, rarely needed
```

---

## 5. When Explicit Template Arguments Are Needed

Sometimes deduction alone cannot work out what T should be such as when a template has a return type that never appears in its parameters at all. In that situation the template argument has to be supplied explicitly in angle brackets right at the call site.

```cpp
template <typename T>
T getDefault() {
    return T();
}

int main() {
    int x = getDefault<int>();       // T cannot be deduced, must be explicit
    double y = getDefault<double>(); // same here
    return 0;
}
```

---

## 6. A Template Only Generates Code When Actually Used

A function template by itself does not produce any actual compiled code. Only when it is called with a specific type does the compiler generate a real function for that specific type in a process called **instantiation**. Calling maxValue with int and then with double produces two completely separate compiled functions behind the scenes even though only one template was ever written.

---

## 7. A Template Requires the Type to Support Its Operations

maxValue only compiles for a type T that actually supports the > operator. Calling maxValue with a type that has no comparison operator defined at all still produces a compile error but a considerably less friendly one than an ordinary function's error message tends to be since it points into the template's own internals.

```cpp
struct Point { int x, y; }; // no operator> defined

int main() {
    Point p1{1, 2}, p2{3, 4};
    // maxValue(p1, p2); // compile error, Point has no operator>
    return 0;
}
```

> **Template error messages can look intimidating**
>
> A failed template instantiation often produces a long error message mentioning the template's own internal code rather than just the call site. Reading the very first line of such an error usually names the actual missing operator or function and is generally the fastest way to understand what went wrong.

---

## 8. Function Templates Can Still Be Overloaded

A function template can coexist with an ordinary non template function of the same name and it can also be overloaded with other templates taking a different number of parameters following the exact same overload resolution rules Module 15's recap already covered.

```cpp
#include <iostream>
template <typename T>
T maxValue(T a, T b) { return a > b ? a : b; }

template <typename T>
T maxValue(T a, T b, T c) { // overload with three parameters
    return maxValue(maxValue(a, b), c);
}

int main() {
    std::cout << maxValue(3, 7, 5) << std::endl; // calls the three parameter overload
    return 0;
}
```

---

## 9. A Second Worked Example: A Generic Swap Function

A swap function template shows a genuinely common everyday utility written once and reused for any type at all which is exactly the kind of small reusable building block templates are meant for.

```cpp
#include <iostream>
template <typename T>
void swapValues(T& a, T& b) {
    T temp = a;
    a = b;
    b = temp;
}

int main() {
    int x = 1, y = 2;
    swapValues(x, y); // T deduced as int
    std::cout << x << " " << y << std::endl; // 2 1
    return 0;
}
```

---

## 10. A Third Worked Example: A Generic Print Function

A printAll function template working over a vector of any type shows templates combining naturally with other generic tools like std::vector which is exactly how most real template code in C++ actually gets used day to day.

```cpp
#include <iostream>
#include <vector>
template <typename T>
void printAll(const std::vector<T>& items) {
    for (const T& item : items) {
        std::cout << item << " ";
    }
    std::cout << std::endl;
}

int main() {
    std::vector<int> numbers = {1, 2, 3};
    printAll(numbers); // 1 2 3
    return 0;
}
```

---

## 11. Common Mistakes with Function Templates

- Calling a template with a type that does not support an operation the template's body relies on and being confused by the resulting error.
- Writing maxValue explicitly out of habit when deduction would have worked perfectly well on its own.
- Assuming a function template produces one single compiled function when it actually generates a separate one for every distinct type it gets instantiated with.
- Mixing argument types in a single call such as passing one int and one double to maxValue which fails to deduce a single consistent T.

---

## 12. A Fourth Worked Example: A Generic Comparison Function

An isEqual function template shows a template used purely for a boolean check reused across any comparable type at all without duplicating the same one line function body for every type that might ever need it.

```cpp
#include <iostream>
template <typename T>
bool isEqual(T a, T b) {
    return a == b;
}

int main() {
    std::cout << isEqual(3, 3) << std::endl;       // true
    std::cout << isEqual(3.0, 3.1) << std::endl;    // false
    return 0;
}
```

---

## 13. Templates Are Resolved Entirely at Compile Time

> **No runtime cost for the genericity itself**
>
> Every template instantiation is a real ordinary function or class generated fully at compile time. Calling a template instantiated function costs nothing extra at runtime compared to writing that same function by hand for that one specific type, the genericity is entirely a compile time convenience.

---

## 14. One Sentence Summary Worth Memorizing

A function template lets one definition serve any type that supports the operations its body actually needs and the compiler generates a real specific function only for the types it is actually called with.

---

## 15. A Fifth Worked Example: A Generic Minimum of Three

Combining a template with the earlier two argument overload shows how naturally templates and overloading work together to build up a small family of related generic utilities from simple building blocks.

```cpp
#include <iostream>
template <typename T>
T minValue(T a, T b) { return a < b ? a : b; }

template <typename T>
T minOfThree(T a, T b, T c) { return minValue(minValue(a, b), c); }

int main() {
    std::cout << minOfThree(5, 2, 8) << std::endl; // 2
    return 0;
}
```

---

## 16. Where Templates Lead Next in This Course

Class Templates right after this topic applies the exact same generic idea to entire classes rather than individual functions. Template Specialization then covers customizing a template's behavior for one particular type when the generic version genuinely is not appropriate for it.

---

## 17. A Quick Self Check

Whenever the exact same logic gets written for two or more different types in a row it is worth pausing and asking whether a single function template could replace all of them at once.

---

## 18. One Sentence Closing Thought

That single question turns a repeated maintenance burden into one definition that only ever needs updating in exactly one place.

---

## 19. Key Takeaways

- A **function template** lets one function definition work across many different types instead of duplicating logic per type.
- template  declares a placeholder type T right before the function that uses it.
- The compiler usually deduces T automatically from the arguments at each call site.
- A function template only generates real compiled code once it is actually instantiated for a specific type.
- A type used with a template must support whatever operations the template's body actually relies on.
- Function templates can be overloaded with each other and with ordinary functions following the usual overload resolution rules.
