# Arithmetic Operators

*C++ › Operators*

Source: https://algorithmxlr8.io/languages/cpp/module-3-operators/cpp-arithmetic-operators

This is the first topic of **Module 3: Operators**, and it builds directly on the fundamental data types covered in the previous module. **Arithmetic operators** are the five symbols C++ provides for performing basic numeric computation on values of those types: addition, subtraction, multiplication, division, and modulo.  
  
They look simple at first glance, and mostly behave the way anyone who has done basic math would expect. But two of them, division and modulo, hide real C++ specific rules that trip up beginners constantly, and this topic covers those rules honestly rather than glossing over them.

---

## 1. The Five Arithmetic Operators

C++ provides five binary arithmetic operators, meaning each one takes exactly **two operands**, one on the left and one on the right: **+** for addition, **-** for subtraction, ***** for multiplication, **/** for division, and **%** for modulo (remainder). All five work on the fundamental numeric types introduced in Module 2, int, double, float, and their variants.  
  
Each of these operators produces a new value, it does not modify either operand. The result can be stored in a variable, passed to a function, or used directly inside a larger expression.

![The five arithmetic operators, addition, subtraction, multiplication, division, and modulo, branching from a shared arithmetic operators root](images/cpp-arithmetic-operators/1784627488490-630891608.png)

*All five arithmetic operators take two operands and produce a new value without changing either one.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int a = 17;
    int b = 5;

    cout << "a + b = " << (a + b) << endl; // 22
    cout << "a - b = " << (a - b) << endl; // 12
    cout << "a * b = " << (a * b) << endl; // 85
    cout << "a / b = " << (a / b) << endl; // 3, integer division
    cout << "a % b = " << (a % b) << endl; // 2, remainder

    return 0;
}
```

| Operator | Meaning | Example | Result |
|---|---|---|---|
| + | Addition | 17 + 5 | 22 |
| - | Subtraction | 17 - 5 | 12 |
| * | Multiplication | 17 * 5 | 85 |
| / | Division | 17 / 5 | 3 (integer division) |
| % | Modulo | 17 % 5 | 2 (remainder) |

---

## 2. Division Behaves Differently Depending on Operand Types

The **division operator** is the first genuine C++ specific gotcha in this topic. When both operands of / are **integer types**, C++ performs **integer division**: the true mathematical result is computed and then the fractional part is simply discarded, truncated toward zero, not rounded. 17 / 5 is not 3.4, it is exactly 3, silently.  
  
When at least **one** operand is a floating-point type (double or float), the whole expression is instead evaluated as **floating-point division**, and the fractional part is kept. This means the exact same numbers can produce two different answers depending purely on the declared types of the variables involved, not on the numbers themselves.

![Seven divided by two with two integer operands truncating to three, versus seven point zero divided by two keeping the fraction as three point five](images/cpp-arithmetic-operators/1784627490708-265473052.png)

*Integer operands truncate the fractional part of a division silently, floating point operands keep it.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int wholeResult = 7 / 2;        // 3, fraction dropped, both operands are int
    double exactResult = 7.0 / 2;   // 3.5, fraction kept, one operand is double

    cout << "7 / 2 = " << wholeResult << endl;
    cout << "7.0 / 2 = " << exactResult << endl;

    // A common fix when both operands started as int but a fractional
    // answer is actually wanted: cast one operand to double first
    int x = 7, y = 2;
    double fixedResult = static_cast<double>(x) / y; // 3.5
    cout << "static_cast<double>(x) / y = " << fixedResult << endl;

    return 0;
}
```

> **A very common silent bug**
>
> Writing int average = total / count when total and count are both int is one of the most common accidental bugs in C++ code, the division truncates every time with no warning from the compiler. As shown in the code above, casting one operand to double first (the same static_cast introduced in Module 2's Type Casting topic) is the standard fix when a fractional answer is actually wanted.

---

## 3. Modulo: An Integer-Only Operator

The **modulo operator** % returns the **remainder** left over after integer division. 17 % 5 is 2, because 17 divided by 5 is 3 with 2 left over. This is genuinely useful for tasks like checking whether a number is even (n % 2 == 0), cycling an index back to the start of a range, or splitting a total into denominations, shown practically later in this topic.  
  
Here is a real C++ specific restriction worth knowing clearly: **% only accepts integer operand types**. Unlike some other languages that let a modulo style operator work directly on floating point values, C++'s % simply will not compile if either operand is a double or float. To get a remainder from floating point values, C++ instead provides a separate function, std::fmod, declared in the <cmath> header.

![The percent operator accepting two int operands and returning a remainder, but rejecting a float operand in favor of std colon colon fmod](images/cpp-arithmetic-operators/1784627493303-285003384.png)

*Modulo is restricted to integer operands in C++, a real language specific rule rather than a stylistic convention.*

```cpp
#include <iostream>
#include <cmath>
using namespace std;

int main() {
    int remainder = 17 % 5;       // 2, both operands are int, this compiles fine
    cout << "17 % 5 = " << remainder << endl;

    // 17.5 % 5 would fail to compile, % does not accept double operands
    double floatRemainder = fmod(17.5, 5.0); // 2.5, the floating point equivalent
    cout << "fmod(17.5, 5.0) = " << floatRemainder << endl;

    return 0;
}
```

> **A genuine C++ restriction, not just a style choice**
>
> Attempting float % 5 or 17.5 % 5 is a compiler error in C++, not a warning and not undefined behavior, the compiler simply refuses because % is defined only for integral types. std::fmod from  is the correct tool whenever a remainder is needed from floating point values.

---

## 4. Mixed-Type Arithmetic and Usual Arithmetic Conversions

What happens when an expression mixes an int and a double, like int count combined with double price? C++ does not refuse this or silently pick one type arbitrarily. Instead it applies what the standard calls the **usual arithmetic conversions**: the operand with the narrower or lower ranked type is implicitly converted up to match the wider type before the operation runs, so an int operand becomes a double before the addition happens, and the overall result is a double.  
  
This is the same **implicit conversion** mechanism introduced in Module 2's Type Casting topic, arithmetic operators are simply one of the most common places implicit conversion happens automatically, without the programmer writing any cast at all.

![An int value being converted up to double while a double value stays as it is, then the addition happening as double plus double](images/cpp-arithmetic-operators/1784627496073-97665199.png)

*Mixed type arithmetic promotes the narrower operand upward automatically before computing the result.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int quantity = 3;
    double unitPrice = 2.5;

    // quantity is implicitly converted to double before the multiplication
    double total = quantity * unitPrice; // 7.5
    cout << "Total: " << total << endl;

    return 0;
}
```

---

## 5. Overflow: When a Result Does Not Fit

Every integer type has a fixed range, covered when Module 2 introduced fundamental data types and their modifiers. Arithmetic operators do not check whether a result actually fits inside that range before storing it. When a computed value exceeds what a type can hold, the behavior depends entirely on whether the type is signed or unsigned, and the difference here is genuinely important.  
  
For an **unsigned** integer type, overflow is well defined: the result wraps around using modulo arithmetic based on the type's bit width, the exact same wraparound behavior described as unsigned integer underflow in Module 2's Type Modifiers topic, just approached from the opposite direction. For a **signed** integer type, overflow is **undefined behavior**: the standard makes no guarantee at all about the result, and a compiler is legally permitted to assume signed overflow never happens when optimizing code, which can produce surprising results far beyond a simple wraparound.

![Signed integer overflow leading to undefined behavior, contrasted with unsigned integer overflow wrapping around to zero as defined by the standard](images/cpp-arithmetic-operators/1784627498673-390312814.png)

*Unsigned overflow wraps around predictably, signed overflow is undefined behavior with no such guarantee.*

```cpp
#include <iostream>
#include <climits>
using namespace std;

int main() {
    unsigned int u = UINT_MAX; // largest possible unsigned int
    u = u + 1;                 // well defined, wraps around to 0
    cout << "unsigned wraparound: " << u << endl;

    int s = INT_MAX; // largest possible signed int
    // int overflowed = s + 1; // undefined behavior, avoid relying on this at all
    cout << "signed max was: " << s << endl;

    return 0;
}
```

> **Do not rely on signed overflow at all**
>
> Unsigned wraparound is at least predictable and occasionally used deliberately, but signed integer overflow being undefined behavior means it is never safe to rely on, even if a particular compiler happens to wrap it the same way today. The honest fix is choosing a wide enough type up front, such as long long for values that might grow large, rather than depending on overflow behavior.

---

## 6. Putting It Together: A Cash Register Change Calculator

A small, concrete example shows integer division and modulo working together the way they actually get used in real code. Given an amount owed in whole cents, repeatedly dividing by a coin's value gives how many of that coin are needed, and the modulo of the same division gives the leftover amount still owed, ready to feed into the next, smaller denomination.

![An amount in cents being divided by twenty five for quarters, the remainder then divided by ten for dimes, leaving pennies as the final remainder](images/cpp-arithmetic-operators/1784627500624-231944472.png)

*Integer division and modulo working together to break an amount down into coin denominations, a genuinely practical use case for both operators.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int amountOwed = 87; // in cents

    int quarters = amountOwed / 25;
    amountOwed = amountOwed % 25;

    int dimes = amountOwed / 10;
    amountOwed = amountOwed % 10;

    int pennies = amountOwed;

    cout << "Quarters: " << quarters << endl; // 3
    cout << "Dimes: " << dimes << endl;       // 1
    cout << "Pennies: " << pennies << endl;   // 2

    return 0;
}
```

---

## 7. Key Takeaways

- C++ has five **arithmetic operators**, addition, subtraction, multiplication, division, and modulo, each taking exactly two operands and producing a new value.
- **Division** truncates silently to an integer result when both operands are integer types, and only produces a fractional result when at least one operand is floating point.
- **Modulo** only works on integer operands, a genuine C++ restriction, std::fmod from <cmath> is the correct tool for a floating point remainder.
- Mixing an int and a double in the same expression triggers an **implicit conversion**, the same mechanism covered in Module 2's Type Casting topic, promoting the narrower operand upward before computing.
- **Unsigned overflow wraps around** predictably, the same idea as the unsigned underflow discussed in Module 2, but **signed overflow is undefined behavior** and should never be relied on.
- Integer division and modulo are genuinely useful together in real programs, such as breaking a total amount down into coin or unit denominations.
