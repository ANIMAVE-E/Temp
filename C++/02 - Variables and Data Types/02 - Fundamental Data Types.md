# Fundamental Data Types

*C++ › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/cpp/module-2-variables-and-data-types/cpp-fundamental-data-types

The previous topic, Variables in C++, established that every variable needs a type. This topic looks closely at C++'s **fundamental data types**, the small set of built-in building blocks that every C++ program is ultimately made of: whole numbers, decimals, single characters, true or false values, and the special case of no value at all.  
  
Understanding exactly what each fundamental type can hold, and roughly how much memory it occupies, is not academic trivia. Picking the wrong type is a genuinely common source of real bugs, from a counter silently wrapping around to a price losing precision after too many calculations.

One honest caveat before diving in: the exact size, in bytes, of most fundamental types is not fixed by the C++ standard, it is **platform-dependent**, decided by the compiler and target machine. The sizes shown throughout this topic are the typical values on a modern 64-bit desktop system, which is what the overwhelming majority of C++ development targets today, but a different platform is technically free to differ.

---

## 1. The Six Fundamental Types at a Glance

C++ ships with a small set of **fundamental types** built directly into the language, no library or include needed. The core six that this topic covers are int, float, double, char, bool, and void.

![The six fundamental C plus plus types: int, float, double, char, bool, and void](images/cpp-fundamental-data-types/1784626583019-41309727.png)

*Every C plus plus program is ultimately built from these six fundamental types, each suited to a different kind of value.*

```cpp
int itemCount = 12;        // a whole number
float weightKg = 2.5f;     // a single-precision decimal
double priceUsd = 19.999;  // a double-precision decimal
char grade = 'A';          // a single character
bool inStock = true;       // true or false
// void has no variables of its own, it means "no value", see section 6
```

| Type | Typical size | Holds |
|---|---|---|
| int | 4 bytes | Whole numbers, positive or negative |
| float | 4 bytes | Decimal numbers, single precision |
| double | 8 bytes | Decimal numbers, double precision |
| char | 1 byte | A single character or small integer |
| bool | 1 byte | Exactly one of two values, true or false |
| void | Not applicable | The explicit absence of a value |

---

## 2. Integer Types: int and Its Range

**int** is the default type for whole numbers in C++. On the vast majority of modern desktop and server platforms, an int occupies **4 bytes**, 32 bits, which gives it a typical range of roughly negative 2.1 billion to positive 2.1 billion.  
  
The next topic in this module, Type Modifiers, covers how keywords like unsigned, short, and long combine with int to shrink, grow, or change how that range is interpreted, int on its own is the plain, signed, everyday default.

```cpp
#include <iostream>
using namespace std;

int main() {
    int temperature = -12;
    int population = 8000000;
    cout << "Temperature: " << temperature << endl;
    cout << "Population: " << population << endl;
    return 0;
}
```

![A number line showing the typical range of a 4 byte int, from about minus 2.1 billion to positive 2.1 billion](images/cpp-fundamental-data-types/1784626584856-543491581.png)

*A typical 4 byte int can represent whole numbers across this entire range, roughly plus or minus 2.1 billion.*

> **Checking the real size on your machine**
>
> The sizeof operator, covered in detail later in this module, lets you check the exact size of int, or any other type, on your own machine at compile time, for example sizeof(int). Relying on the typical value shown here is fine for learning, but production code that truly depends on an exact size should verify it rather than assume it.

---

## 3. Floating-Point Types: float vs double

C++ offers two fundamental types for decimal numbers, and the choice between them is a genuine, practical tradeoff. **float** typically occupies 4 bytes and stores roughly 7 accurate decimal digits of precision. **double** typically occupies 8 bytes and stores roughly 15 accurate decimal digits, twice the precision at twice the storage cost.

```cpp
float shortPi = 3.14159f;      // the trailing f marks this as a float literal
double longPi = 3.14159265358979; // no suffix needed, double is the default

cout << "float pi: " << shortPi << endl;
cout << "double pi: " << longPi << endl;
```

![float trading less precision for less memory, double trading more memory for more precision](images/cpp-fundamental-data-types/1784626586387-571877370.png)

*float and double both store decimals, the real difference is how much precision each one can hold and how much memory it costs to get it.*

| Type | Typical size | Approximate precision | When to reach for it |
|---|---|---|---|
| float | 4 bytes | About 7 significant digits | Large arrays of decimals where memory matters more than precision, such as graphics or sensor data |
| double | 8 bytes | About 15 significant digits | The default choice for everyday decimal math, financial style calculations, scientific work |

> **double is the sensible default**
>
> Unless memory is genuinely tight, such as inside a huge array on an embedded device, prefer double over float for ordinary decimal math. It costs little extra and avoids precision problems that float can silently introduce after several calculations.

---

## 4. The char Type: Characters and Small Integers

**char** typically occupies just 1 byte and is normally used to store a single character, written in single quotes, like 'A' or '7' or '$'. Internally, though, a char is genuinely just a small integer, the character it displays is simply a numeric code, most commonly following the ASCII standard, that gets interpreted as a printable character.

```cpp
#include <iostream>
using namespace std;

int main() {
    char grade = 'A';
    cout << "Grade: " << grade << endl;
    cout << "As a number: " << static_cast<int>(grade) << endl; // prints 65

    char nextGrade = grade + 1; // ordinary integer arithmetic works on a char
    cout << "Next grade up: " << nextGrade << endl; // prints B
    return 0;
}
```

![The character A stored internally as the number 65, with ordinary arithmetic working on that number](images/cpp-fundamental-data-types/1784626587956-95005513.png)

*A char is a small integer underneath. The character A is really the number 65, which is why ordinary arithmetic like adding 1 to it works and moves to the next letter.*

> **Explicit casting used above**
>
> The example uses static_cast(grade) to print grade's underlying numeric code instead of the character itself. static_cast is covered in full in the Type Casting topic later in this module, for now it is enough to know a char and a small int are, underneath, the same kind of value.

---

## 5. The bool Type: True and False

**bool** is C++'s dedicated type for logical values, it can hold exactly one of two values, true or false. It typically occupies 1 byte in memory, where true is stored as 1 and false is stored as 0, though the language guarantees only that the two values are distinct and behave correctly in logical contexts.

```cpp
#include <iostream>
using namespace std;

int main() {
    bool isLoggedIn = true;
    bool hasPermission = false;

    if (isLoggedIn) {
        cout << "Welcome back!" << endl;
    }
    cout << "Has permission: " << hasPermission << endl; // prints 0
    return 0;
}
```

![A bool variable holding either true, stored as 1, or false, stored as 0](images/cpp-fundamental-data-types/1784626589512-534233452.png)

*A bool always holds exactly one of two states. Printed directly with cout, true and false show up as 1 and 0 rather than the words themselves.*

---

## 6. The void Type: Absence of a Value

**void** is different from the other five types covered here, you can never declare a variable of type void, there is no such thing as a void x. Instead, void is used to explicitly mark the **absence** of a value, most commonly as a function's return type, to say plainly that a function performs an action but hands nothing back to its caller.

```cpp
#include <iostream>
using namespace std;

void logMessage(string text) {
    cout << "[LOG] " << text << endl;
    // no return statement is needed, this function returns nothing
}

int main() {
    logMessage("Server started");
    return 0;
}
```

![Calling a function whose return type is void, which runs but returns nothing at all](images/cpp-fundamental-data-types/1784626591273-485372654.png)

*A void return type is a promise to the caller: this function does something useful but does not hand back a value to use afterward.*

---

## 7. Platform-Dependent Sizes: Why Typical Matters

Every size mentioned throughout this topic has been described as **typical** rather than fixed, and that wording is deliberate. The C++ standard guarantees only relative facts, for example that a double is at least as large as a float, and that a char is at least 1 byte, it deliberately leaves the exact byte counts up to each compiler and target platform.  
  
In practice, on the overwhelming majority of modern 64-bit systems (Windows, macOS, and Linux, using mainstream compilers), the sizes shown in this topic's tables hold true consistently. Older, smaller, or more specialized platforms, like certain embedded microcontrollers, can genuinely differ.

> **How to check for certain**
>
> The sizeof operator, the subject of its own topic later in this module, answers this question precisely and reliably for any given machine and compiler, at compile time, rather than relying on assumed typical values.

---

## 8. Key Takeaways

- C++'s six core fundamental types are **int**, **float**, **double**, **char**, **bool**, and **void**, each suited to a different kind of value.
- int typically occupies 4 bytes and holds whole numbers roughly between negative and positive 2.1 billion.
- float trades precision for smaller size, double is the safer everyday default with roughly double the precision at double the memory cost.
- A char is, underneath, a small integer, its character appearance comes from a numeric code such as ASCII, which is why arithmetic on a char works.
- void marks the deliberate absence of a value, most commonly as a function's return type, no variable can ever be declared of type void itself.
- Every size discussed here is a typical value, not a guarantee, the sizeof operator, covered later in this module, gives the exact answer on any given machine.
