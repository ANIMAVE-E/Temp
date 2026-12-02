# Type Casting

*C++ › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/cpp/module-2-variables-and-data-types/cpp-type-casting

Earlier topics in this module, Fundamental Data Types and Type Modifiers, established that C++ has many distinct numeric types, each with its own size and range. Real programs constantly mix these types together in the same expression, an int added to a double, a double assigned into an int variable, and C++ needs a consistent set of rules for what happens when that mixing occurs.  
  
This topic covers **type casting**, the process of converting a value from one type to another, both the conversions C++ performs automatically and the ones you request explicitly yourself.

---

## 1. What Type Casting Is

**Type casting**, also called **type conversion**, is the act of converting a value of one type into an equivalent value of another type. C++ performs some conversions **implicitly**, without being asked, and requires others to be requested **explicitly**, written directly in your code.

![Values of different types meeting in an expression, resolved either by implicit conversion or an explicit cast](images/cpp-type-casting/1784626781542-643717292.png)

*Whenever two different types meet in an expression or an assignment, C plus plus either converts automatically, or expects you to say explicitly what conversion you want.*

---

## 2. Implicit Conversion

**Implicit conversion** happens automatically, without any special syntax, whenever an expression mixes compatible types. The classic example is an int combined with a float or double in the same arithmetic expression, C++ automatically promotes the int to match the wider type before performing the operation, so no information about the decimal part is lost by the promotion itself.

```cpp
#include <iostream>
using namespace std;

int main() {
    int wholeNumber = 5;
    double result = wholeNumber + 2.5; // wholeNumber is implicitly promoted to double
    cout << "Result: " << result << endl; // prints 7.5
    return 0;
}
```

![An int automatically promoted to a float before an arithmetic operation runs](images/cpp-type-casting/1784626784067-319652542.png)

*Implicit conversion here promotes the int up to a wider type first, so the operation can run without losing the decimal part.*

> **Widening conversions are usually safe**
>
> Converting a smaller or less precise type into a larger, more precise one, like int into double, is generally safe and loses nothing meaningful. The genuinely risky direction, covered next, is going the other way.

---

## 3. Implicit Conversion Can Be Lossy

Implicit conversion is not always safe. Assigning a double into an int, for example, is also implicit, C++ will not stop you or warn you at compile time by default, but the assignment **truncates** the value, it simply discards the entire fractional part rather than rounding to the nearest whole number.

```cpp
#include <iostream>
using namespace std;

int main() {
    double preciseValue = 9.8;
    int wholeValue = preciseValue; // implicit, but truncates, not rounds
    cout << "Whole value: " << wholeValue << endl; // prints 9, not 10
    return 0;
}
```

![A double being assigned into an int, silently dropping its fractional part instead of rounding](images/cpp-type-casting/1784626786153-564619827.png)

*Assigning 9.8 into an int does not round to 10, it truncates to 9, simply discarding everything after the decimal point.*

> **A genuinely common source of bugs**
>
> Because C++ performs this narrowing conversion silently by default, code that expects rounding but gets truncation is a real, recurring source of subtle bugs, especially in financial or averaging calculations. If rounding is what you actually want, round explicitly first, for example with a standard library rounding function, rather than relying on an implicit int assignment.

| Conversion direction | Example | Generally safe |
|---|---|---|
| Smaller or less precise into larger or more precise | int into double | Yes, usually safe |
| Larger or more precise into smaller or less precise | double into int | No, truncates or can overflow the smaller type |

---

## 4. Explicit Casting: C-Style Casts

When you want a conversion to happen deliberately, rather than relying on C++'s implicit rules, you write an **explicit cast**. The oldest style, inherited directly from C, is the **C-style cast**: the target type written in parentheses directly in front of the value.

```cpp
double preciseValue = 9.8;
int wholeValue = (int)preciseValue; // C style cast, still truncates to 9
cout << "Whole value: " << wholeValue << endl;
```

![A C style cast written as the target type in parentheses in front of a value](images/cpp-type-casting/1784626788393-933106564.png)

*The C style cast is terse, just a type name in parentheses, but that terseness is exactly what makes it risky in larger codebases, covered in section 6.*

---

## 5. Explicit Casting: static_cast

Modern C++ provides a safer, more deliberate alternative: **static_cast**. It performs the same kind of everyday conversions a C-style cast does, int to double, double to int, and similar, but it is checked more carefully by the compiler and is unmistakably a cast when reading the code, since static_cast never means anything else.

```cpp
double preciseValue = 9.8;
int wholeValue = static_cast<int>(preciseValue); // modern, explicit, truncates to 9
cout << "Whole value: " << wholeValue << endl;
```

![static_cast explicitly converting a value while the compiler checks the conversion is sensible](images/cpp-type-casting/1784626790491-906048131.png)

*static_cast says exactly what is happening, converting to int, and lets the compiler catch conversions that do not make sense, unlike a bare C style cast.*

> **static_cast is the modern, idiomatic choice**
>
> This course recommends static_cast over a C style cast for ordinary conversions like this one. It is not just a matter of style, static_cast is more restrictive in what it allows, which means it catches more genuine mistakes at compile time.

---

## 6. Why Modern C++ Prefers static_cast

A C-style cast is honestly discouraged in modern C++ for two concrete reasons. First, it is **less safe**, a single C-style cast can silently perform several very different kinds of conversion depending on the types involved, including some genuinely dangerous ones covered in later modules, and it does not clearly say which kind is happening. Second, it is **harder to search for**, a parenthesized type name blends into ordinary code and cannot be grepped for reliably, while static_cast is a unique, unmistakable keyword.

| Aspect | C-style cast | static_cast |
|---|---|---|
| Syntax | Type name in parentheses in front of a value | static_cast with the type in angle brackets around the value |
| Clarity of intent | Terse, easy to overlook while reading | Explicit, unmistakably a cast |
| Compiler checking | Looser, can silently allow a wider range of conversions | Stricter, rejects conversions that do not make sense |
| Searchability in a large codebase | Difficult, blends into normal syntax | Easy, a unique, greppable keyword |

![A C style cast described as terse and less safe, static_cast described as explicit and compiler checked](images/cpp-type-casting/1784626792640-671132640.png)

*The practical tradeoff in one picture: static_cast trades a little extra typing for real safety and clarity that pays off as a codebase grows.*

> **A brief look ahead**
>
> static_cast is only one of several named casts modern C++ offers, dynamic_cast, const_cast, and reinterpret_cast each handle a different, more specialized situation and are covered in depth in the Type Casting in Depth topic later in the course, alongside dynamic_cast's role in polymorphism.

---

## 7. Key Takeaways

- **Type casting** converts a value from one type to another, either **implicitly**, automatically by the compiler, or **explicitly**, requested directly in code.
- Implicit conversion from a smaller or less precise type into a larger one, like int into double, is generally safe.
- Implicit conversion the other way, like double into int, silently truncates the fractional part rather than rounding, a genuine, common source of bugs.
- A **C-style cast**, the target type in parentheses, is the older syntax inherited from C.
- **static_cast** is the modern, idiomatic choice for ordinary conversions, it is more explicit, more strictly checked by the compiler, and far easier to search for across a large codebase.
- The next topic, Constants and Literals, covers values that never change once set, and the literal suffixes, like f for float and u for unsigned, that pin down a literal's exact type.
