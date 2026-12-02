# Function Objects (Functors)

*C++ › STL Algorithms and Iterators*

Source: https://algorithmxlr8.io/languages/cpp/module-20-stl-algorithms-and-iterators/cpp-function-objects-functors

Lambda expressions from the previous topic are the modern way to package a small piece of behavior as a value. Before lambdas existed in C++11 the standard way to do this same thing was a **function object** also called a **functor** and this older technique still shows up throughout real STL code today.

---

## 1. What a Function Object Actually Is

A function object is an ordinary class or struct that overloads operator() from Module 15's Operator Overloading topic letting an object of that class be called using the exact same parentheses syntax as an ordinary function. Under the hood a function object is a regular object. It just happens to also be callable.

![An IsAbove object holding a stored threshold of 50 that gets called with parentheses and compares that stored threshold against whatever argument it receives](images/cpp-function-objects-functors/1789191513950-808986725.png)

*A function object is a regular object that overloads operator() so it can be called with parentheses like a function.*

```cpp
#include <iostream>
class IsAbove {
public:
    IsAbove(int t) : threshold(t) {} // stores state, unlike a plain function

    bool operator()(int n) const { // overloads the call operator
        return n > threshold;
    }

private:
    int threshold;
};

int main() {
    IsAbove isAbove50(50);
    std::cout << isAbove50(60) << std::endl; // 1, true, called just like a function
    return 0;
}
```

---

## 2. The Key Advantage Over a Plain Function: Carrying State

An ordinary function like isEven from the previous topic cannot remember anything between calls or hold configuration set up ahead of time. A function object genuinely is an object. It can carry member variables just like IsAbove's threshold above which is something a plain function simply has no way to do on its own.

---

## 3. Using a Function Object With an Algorithm

A function object works anywhere the previous topic used a lambda or a plain function since std::sort std::find_if and every other algorithm covered in this module only care that whatever gets passed in can be called with the right arguments rather than what kind of thing it actually is.

```cpp
std::vector<int> numbers = {30, 60, 10, 80};
IsAbove isAbove50(50);

int count = std::count_if(numbers.begin(), numbers.end(), isAbove50);
std::cout << count << std::endl; // 2
```

---

## 4. Function Objects Versus Lambdas

A lambda with a capture list is really the compiler automatically generating a function object behind the scenes. Writing IsAbove by hand above and writing an equivalent lambda capturing threshold accomplish nearly the same thing. The lambda syntax is simply far more compact for a one off use.

```cpp
int threshold = 50;
auto isAboveLambda = [threshold](int n) { return n > threshold; }; // does the same job as IsAbove
```

| Approach | Reusable across multiple call sites | Verbosity | Introduced |
|---|---|---|---|
| Function object | Yes, define once and reuse the class | More verbose | Original C++ |
| Lambda | Less naturally, usually written inline each time | Very compact | C++11 |

---

## 5. Why Function Objects Still Matter Today

> **Lambdas did not fully replace them**
>
> Every lambda with a capture is secretly a function object under the hood which is exactly why understanding function objects makes lambdas themselves less mysterious. The standard library itself also still defines several function objects directly such as std::greater and std::less used constantly as comparators.

---

## 6. Standard Library Function Objects

The  header provides ready made function objects like std::greater and std::less that work as comparators without needing to write a custom one by hand at all covering the most common comparison needs directly.

```cpp
#include <functional>

std::vector<int> numbers = {30, 10, 20};
std::sort(numbers.begin(), numbers.end(), std::greater<int>()); // descending, using a built in function object
// numbers becomes 30 20 10
```

---

## 7. A Function Object Can Have Multiple Overloaded Call Operators

Since operator() is an ordinary member function it can itself be overloaded exactly the way Module 15 already covered for constructors and ordinary functions letting one function object type handle several different argument shapes at once.

```cpp
#include <iostream>
#include <string>
class Printer {
public:
    void operator()(int n) { std::cout << "int: " << n << std::endl; }
    void operator()(std::string s) { std::cout << "string: " << s << std::endl; }
};

int main() {
    Printer print;
    print(42);      // calls the int version
    print("hello"); // calls the string version
    return 0;
}
```

---

## 8. A Second Worked Example: A Configurable Formatter

A NumberFormatter function object holding a stored number of decimal places shows a function object doing something a lambda could technically also do but with the configuration made explicit as a named reusable type rather than a captured value tucked inside a bracket.

```cpp
#include <iostream>
#include <string>
class NumberFormatter {
public:
    NumberFormatter(int decimals) : decimals(decimals) {}

    std::string operator()(double value) {
        char buffer[32];
        snprintf(buffer, sizeof(buffer), "%.*f", decimals, value);
        return std::string(buffer);
    }

private:
    int decimals;
};

int main() {
    NumberFormatter twoDecimals(2);
    std::cout << twoDecimals(3.14159) << std::endl; // 3.14
    return 0;
}
```

---

## 9. A Third Worked Example: A Running Accumulator

A function object that tracks a running sum across repeated calls shows exactly the kind of persistent state a plain function or even most lambda uses cannot express as naturally since each call genuinely needs to remember what happened in every call before it.

```cpp
#include <iostream>
class RunningTotal {
public:
    int operator()(int n) {
        total += n;
        return total;
    }

private:
    int total = 0;
};

int main() {
    RunningTotal accumulate;
    std::cout << accumulate(10) << std::endl; // 10
    std::cout << accumulate(5) << std::endl;  // 15
    std::cout << accumulate(20) << std::endl; // 35
    return 0;
}
```

---

## 10. Choosing Between a Lambda and a Function Object

A lambda is almost always the better choice for a small piece of logic used once or twice inline. A function object earns its place once the same logic needs to be reused across several call sites under one clear name or once it genuinely needs to carry meaningful configuration or state the way RunningTotal and NumberFormatter both do above.

---

## 11. Common Mistakes with Function Objects

- Writing a function object from scratch for a simple one off case where a lambda would have been far more compact.
- Forgetting to mark operator() const when the function object never actually needs to modify its own stored state.
- Assuming a lambda and a function object are fundamentally different mechanisms rather than recognizing a lambda as a compiler generated function object underneath.
- Overlooking std::greater and std::less already provided in  and writing a custom comparator that duplicates them.

---

## 12. A Fourth Worked Example: A Function Object as a Template Parameter

A container that accepts a function object type as one of its own template parameters shows a genuinely common real pattern. std::set and std::map both do exactly this internally to decide how their keys get ordered.

```cpp
#include <iostream>
#include <set>
struct ReverseCompare {
    bool operator()(int a, int b) const { return a > b; }
};

int main() {
    std::set<int, ReverseCompare> numbers = {10, 30, 20};
    for (int n : numbers) std::cout << n << " "; // 30 20 10
    return 0;
}
```

---

## 13. Function Objects and Templates Together

A generic function template can itself accept a function object as one of its own parameters the exact same way it accepts any other value, which is precisely how std::sort's own comparator argument works underneath since it is really just a generic parameter of some callable type.

---

## 14. Common Mistakes Revisited With Concrete Fixes

- Writing a full function object class for a one time comparator when a lambda would have been far shorter and just as clear.
- Forgetting operator() needs to match the exact signature an algorithm expects such as taking two arguments and returning bool for a comparator.

---

## 15. A Quick Reference for This Topic

| Feature | Lambda | Function object |
|---|---|---|
| Best for | A quick one off use inline | Reusable or stateful behavior under a clear name |
| Syntax | Very compact | A full class definition |
| Underlying mechanism | Compiler generated function object | Written directly by hand |

---

## 16. This Topic Closes Out Module 20

Iterators sort find lambdas and function objects together form the algorithm side of the STL this course set out to cover. Module 21 shifts to exception handling covering what happens when an operation like a search or an allocation genuinely fails.

---

## 17. One Sentence Summary Worth Memorizing

A function object is any type that overloads operator() and a lambda with a capture is simply one the compiler writes automatically on demand.

---

## 18. A Quick Self Check

Before writing a lambda that captures the same values every single time it gets used across a codebase it is worth asking whether a small named function object would actually communicate that reuse more clearly than repeating the same capture list everywhere.

That small habit keeps a codebase's callable pieces easy to find and easy to reuse rather than scattered across dozens of near identical capture lists.

Carrying both tools forward completes the algorithm toolkit this module set out to build.

---

## 19. Key Takeaways

- A **function object** is a class or struct that overloads operator() so its objects can be called with parentheses like a function.
- Unlike a plain function a function object can carry state through its own member variables.
- A lambda with a capture is really a compiler generated function object underneath.
- The  header provides ready made function objects like std::greater and std::less.
- operator() can itself be overloaded to let one function object handle multiple argument shapes.
- A lambda fits a small inline use best while a function object fits reusable or stateful behavior best.
