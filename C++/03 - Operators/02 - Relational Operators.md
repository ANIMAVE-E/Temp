# Relational Operators

*C++ › Operators*

Source: https://algorithmxlr8.io/languages/cpp/module-3-operators/cpp-relational-operators

The previous topic covered the five **arithmetic operators** that compute new numeric values. **Relational operators** answer a different kind of question entirely: they compare two values and report how they relate to each other, producing a **bool** result, true or false, rather than a number.  
  
Relational operators sit at the heart of every conditional statement and loop condition covered later in this course. This topic also introduces one of the most important, genuinely dangerous pitfalls in all of C++: comparing floating point values with ==.

---

## 1. The Six Relational Operators

C++ provides six relational operators: **==** (equal to), **!=** (not equal to), **<** (less than), **>** (greater than), **<=** (less than or equal to), and **>=** (greater than or equal to). Each one takes two operands and always produces a value of type **bool**, either true or false, never anything else.  
  
These operators work on the same fundamental numeric types covered throughout Module 2, and, as later modules show, can also be used to compare characters and, with some caveats, strings.

![The six relational operators, equal to, not equal to, less than, greater than, less or equal, greater or equal, all producing a bool result](images/cpp-relational-operators/1784627569305-160995796.png)

*Every relational operator answers a true or false question about how two values relate.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int a = 5, b = 8;

    cout << boolalpha; // print true/false instead of 1/0
    cout << "a == b: " << (a == b) << endl; // false
    cout << "a != b: " << (a != b) << endl; // true
    cout << "a < b: "  << (a < b)  << endl; // true
    cout << "a > b: "  << (a > b)  << endl; // false
    cout << "a <= b: " << (a <= b) << endl; // true
    cout << "a >= b: " << (a >= b) << endl; // false

    return 0;
}
```

| Operator | Meaning | Example | Result |
|---|---|---|---|
| == | Equal to | 5 == 8 | false |
| != | Not equal to | 5 != 8 | true |
| < | Less than | 5 < 8 | true |
| > | Greater than | 5 > 8 | false |
| <= | Less than or equal to | 5 <= 8 | true |
| >= | Greater than or equal to | 5 >= 8 | false |

---

## 2. Every Comparison Produces a bool

It is worth stating plainly: the result of any relational comparison is always exactly **true** or **false**, a genuine bool value, not the numbers being compared. That bool can be stored in a variable, passed as a function argument, or, most commonly, used directly as the condition of an if statement or loop, covered in the next two modules.

![Five less than eight evaluating to true, five greater than eight evaluating to false](images/cpp-relational-operators/1784627573517-814328490.png)

*A relational comparison always collapses down to exactly one of two possible values, true or false.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int age = 20;
    bool isAdult = (age >= 18); // isAdult now holds true
    cout << boolalpha << "isAdult: " << isAdult << endl;
    return 0;
}
```

---

## 3. Comparing Different Numeric Types

Just like the arithmetic operators in the previous topic, relational operators trigger the same **implicit conversion** rules from Module 2's Type Casting topic whenever the two operands have different types. Comparing an int against a double converts the int up to double first, which is usually harmless.  
  
A genuinely more dangerous case is comparing a **signed** integer against an **unsigned** integer. The signed value gets implicitly converted to unsigned before the comparison happens, and a negative number reinterpreted as unsigned becomes an enormous positive value, the same wraparound behavior discussed for unsigned types back in Module 2. This produces comparisons that look obviously wrong to a human but are exactly what the language specifies.

![A negative signed int being converted to unsigned before a comparison, turning into a huge value and producing a surprising result](images/cpp-relational-operators/1784627575852-809924866.png)

*Comparing signed and unsigned integers silently converts the signed value, and a negative number becomes unexpectedly huge.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int signedValue = -1;
    unsigned int unsignedValue = 5;

    // signedValue is implicitly converted to unsigned before comparing,
    // and -1 as unsigned becomes the largest possible unsigned value
    if (signedValue < unsignedValue) {
        cout << "This does not print" << endl;
    } else {
        cout << "-1 compared as unsigned is actually huge" << endl;
    }

    return 0;
}
```

> **A real, common source of bugs**
>
> Comparing signed and unsigned integers is flagged by most compilers with a warning (often -Wsign-compare), and that warning should never be ignored. The safest fix is keeping both operands the same signedness, converting explicitly with static_cast when a genuine comparison across signedness is truly needed.

---

## 4. The Classic Pitfall: Comparing Floats with ==

This is one of the single most important gotchas in this entire course. Floating point types (float and double) store most real numbers as a close **approximation**, not an exact value, because binary floating point representation cannot exactly express most decimal fractions. The classic demonstration: 0.1 plus 0.2, mathematically 0.3, does not equal 0.3 when compared directly with == in C++, because both sides carry tiny representation errors that do not happen to cancel out exactly.  
  
The rule that follows is simple and should be treated as close to absolute: **never compare two floating point values directly with ==** expecting a mathematically exact answer, the comparison can quietly fail even when the values are, for all practical purposes, the same number.

![0.1 plus 0.2 stored as an approximation rather than exactly 0.3, causing the equality comparison to evaluate false](images/cpp-relational-operators/1784627578899-337767516.png)

*Floating point values are approximations, so direct equality comparison can fail even when two values look identical on paper.*

```cpp
#include <iostream>
using namespace std;

int main() {
    double a = 0.1 + 0.2;
    double b = 0.3;

    cout << boolalpha << "a == b: " << (a == b) << endl; // false, surprisingly
    cout.precision(20);
    cout << "a is actually: " << a << endl; // reveals the tiny representation error

    return 0;
}
```

> **This is not a bug in the compiler**
>
> This behavior is a direct, well understood consequence of the IEEE 754 floating point format nearly every C++ implementation uses, not a bug in any particular compiler or platform. Every mainstream language that uses binary floating point has this exact same characteristic.

---

## 5. A Safer Way: Comparing with an Epsilon Tolerance

The standard fix is comparing two floating point values by checking whether their **difference** is smaller than some small tolerance value, conventionally called **epsilon**, rather than checking for exact equality. If the absolute difference between the two values is below that tolerance, they are treated as equal for practical purposes.  
  
Choosing a good epsilon depends on the scale of the values involved and the precision actually needed, but a small fixed constant such as 1e-9 is a reasonable default for many everyday cases involving double values of ordinary magnitude.

![Computing the difference between two doubles, taking its absolute value, and comparing that against a small epsilon tolerance to decide equality](images/cpp-relational-operators/1784627580728-415495271.png)

*An epsilon based comparison treats two floating point values as equal when they are close enough, rather than demanding an exact bitwise match.*

```cpp
#include <iostream>
#include <cmath>
using namespace std;

bool nearlyEqual(double a, double b, double epsilon = 1e-9) {
    return fabs(a - b) < epsilon;
}

int main() {
    double a = 0.1 + 0.2;
    double b = 0.3;

    cout << boolalpha << "a == b: " << (a == b) << endl;               // false
    cout << "nearlyEqual(a, b): " << nearlyEqual(a, b) << endl;        // true

    return 0;
}
```

> **Only for floats, integers do not need this**
>
> This epsilon technique is specifically for floating point comparisons. Integer relational comparisons in C++ are always exact, there is no representation error to worry about with int, long, or their unsigned variants, == is perfectly safe and reliable on integer types.

---

## 6. Key Takeaways

- C++ has six **relational operators**, ==, !=, , =, each producing a bool result, never a number.
- Comparing different numeric types triggers the same **implicit conversion** rules covered in Module 2's Type Casting topic, comparing signed against unsigned is a real, common source of surprising bugs.
- Floating point values are stored as **approximations**, so directly comparing two doubles or floats with == can fail even for values that look identical.
- The safe approach for floating point equality is checking whether the **absolute difference** between two values is smaller than a small epsilon tolerance, not using == directly.
- Integer relational comparisons remain exact and safe, the epsilon technique is only needed for floating point types.
