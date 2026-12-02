# Type Modifiers (signed, unsigned, short, long)

*C++ › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/cpp/module-2-variables-and-data-types/cpp-type-modifiers-signed-unsigned-short-long

The previous topic, Fundamental Data Types, covered int, float, double, char, bool, and void as C++'s core building blocks. This topic covers **type modifiers**, keywords like signed, unsigned, short, and long that attach to a base type and adjust either its size or how its bits are interpreted.  
  
Modifiers matter for a genuinely practical reason: choosing the wrong one is a real, common source of bugs, from a counter silently wrapping around to a value simply not fitting in the space you gave it. This topic covers what each modifier does and walks through one of the most notorious footguns in C++, unsigned integer underflow, with real code.

---

## 1. What a Type Modifier Is

A **type modifier** is a keyword placed in front of a base type, most commonly int, to change either how large a value it can hold, or whether it can represent negative numbers at all. The four modifiers this topic covers are signed, unsigned, short, and long.

```cpp
signed int a;     // can hold negative and positive values, the default for int anyway
unsigned int b;   // can hold zero and positive values only
short int c;      // typically smaller than a plain int
long int d;       // typically at least as large as a plain int
```

![A base type combined with a modifier to produce a new, adjusted type](images/cpp-type-modifiers-signed-unsigned-short-long/1784626701744-165557558.png)

*A modifier attaches to a base type like int and produces a new type with an adjusted size or sign behavior.*

> **int can be dropped**
>
> When a modifier is combined with int specifically, the word int itself is optional, unsigned on its own means the same thing as unsigned int, and long on its own means the same thing as long int. Both styles are common in real code, this course generally spells out int for clarity.

---

## 2. signed vs unsigned

Every integer type in C++ is either **signed** or **unsigned**. A signed type can represent both negative and positive values, splitting its available bit patterns roughly evenly between the two. An unsigned type dedicates every one of those same bit patterns to non-negative values only, zero and upward, which roughly doubles its maximum positive value compared to the signed version of the same size.  
  
Plain int is signed by default, writing signed int is legal but redundant, almost nobody writes it explicitly in real code.

```cpp
#include <iostream>
using namespace std;

int main() {
    signed int temperature = -15; // signed is the default, this is the same as plain int
    unsigned int itemCount = 42;  // guaranteed never negative, by declaration

    cout << "Temperature: " << temperature << endl;
    cout << "Item count: " << itemCount << endl;
    return 0;
}
```

![A signed int spanning negative and positive values, an unsigned int spanning only zero and positive values](images/cpp-type-modifiers-signed-unsigned-short-long/1784626703719-304453387.png)

*Signed and unsigned int typically occupy the same 4 bytes, the difference is entirely in how those bits are interpreted, negative and positive versus zero and positive only.*

| Type | Typical size | Typical range |
|---|---|---|
| signed int | 4 bytes | About negative 2.1 billion to positive 2.1 billion |
| unsigned int | 4 bytes | 0 to about 4.29 billion |

---

## 3. short and long: Adjusting Size

**short** and **long** adjust how much memory an integer type occupies, and therefore what range of values it can hold. short typically shrinks int down to 2 bytes, useful when memory is genuinely tight and the values involved are known to be small. long typically guarantees at least as much size as int, and long long, added in C++11, guarantees an even larger minimum, typically 8 bytes, for values that plain int cannot comfortably hold.

```cpp
short int smallCount = 200;         // typically 2 bytes
long int bigCount = 3000000000;      // typically at least 4 bytes
long long int hugeCount = 9000000000000; // typically 8 bytes, for very large values
```

![short int, int, long int, and long long int shown side by side with their typical sizes](images/cpp-type-modifiers-signed-unsigned-short-long/1784626705469-182105337.png)

*Each step from short through long long typically widens the available storage, and with it, the range of values the type can represent.*

| Modifier combination | Typical size | Typical range (signed) |
|---|---|---|
| short int | 2 bytes | About negative 32,768 to positive 32,767 |
| int | 4 bytes | About negative 2.1 billion to positive 2.1 billion |
| long int | 4 or 8 bytes, platform dependent | At least as wide as int |
| long long int | 8 bytes | About negative 9.2 quintillion to positive 9.2 quintillion |

> **Sizes here are typical, not guaranteed**
>
> As the previous topic mentioned, the C plus plus standard only guarantees relative ordering between these types, for example that long is at least as large as int. The sizeof operator, covered later in this module, is the reliable way to confirm the exact size on a given machine and compiler.

---

## 4. Combining Modifiers

signed and unsigned combine freely with short and long, giving names like unsigned short int, unsigned long int, and unsigned long long int. Each combination means exactly what its parts suggest: the size comes from short or long, the sign behavior comes from signed or unsigned.

```cpp
unsigned short int smallPositive = 500;        // small, never negative
unsigned long long int veryLargePositive = 18000000000000000000ULL;
// the ULL suffix marks this literal as unsigned long long, covered in
// the Constants and Literals topic later in this module
```

![unsigned long long int offering an especially wide, non-negative range](images/cpp-type-modifiers-signed-unsigned-short-long/1784626708723-398753319.png)

*Combining unsigned with long long pushes both the size and the effective positive range about as far as C plus plus's fundamental integer types go.*

---

## 5. The Real Danger: Unsigned Integer Underflow

This is the single most important, genuinely dangerous behavior to understand about unsigned types. An unsigned integer can never go below zero, so what happens when a calculation tries to push it below zero anyway? It does not become negative and it does not raise an error, instead it **wraps around** to a huge positive number near the type's maximum value.  
  
This is called **unsigned integer underflow**, and it is a real, common source of bugs, especially when subtracting sizes, indices, or counts that a programmer assumed could never go negative but occasionally do.

```cpp
#include <iostream>
using namespace std;

int main() {
    unsigned int count = 3;
    count = count - 5; // 3 minus 5 mathematically is negative 2

    cout << "count: " << count << endl;
    // prints 4294967294, not negative 2, because unsigned int
    // wraps around instead of going below zero
    return 0;
}
```

![An unsigned int subtraction that would go below zero wrapping around to a huge positive number instead](images/cpp-type-modifiers-signed-unsigned-short-long/1784626707063-59300473.png)

*Subtracting past zero on an unsigned type does not produce a negative number, it wraps around near the type's maximum value instead, here landing at 4294967294.*

> **A classic real bug: counting down with an unsigned index**
>
> A frequent real world version of this bug looks like counting down from an unsigned size minus 1 while the loop condition checks that the index is still greater than or equal to zero. Once the index reaches 0 and the loop decrements it one more time, it does not become negative 1, it wraps around to a huge positive number, and the greater than or equal to zero condition is still true, since an unsigned value can never be less than zero in the first place. The loop runs far longer than intended instead of stopping.

> **How to avoid it**
>
> Prefer a signed type like int for any value that participates in subtraction or a countdown, even if you believe it will always stay non-negative in practice. Reserve unsigned specifically for values that are guaranteed by their very meaning to never need subtraction below zero, such as a fixed size returned by certain standard library functions.

---

## 6. Choosing the Right Modifier

With the underflow danger in mind, the practical guidance is straightforward. Default to plain, signed int for ordinary whole numbers, it is the type most C++ code, and most of the standard library's own examples, are written and tested around. Reach for unsigned only when a value's meaning genuinely guarantees it can never be negative and will never be subtracted past zero. Reach for short only under real memory pressure with values known to stay small. Reach for long long when a value may realistically exceed what a plain int or long can hold.

![A simple decision path for picking signed versus unsigned based on whether a value can ever be negative](images/cpp-type-modifiers-signed-unsigned-short-long/1784626710333-645085311.png)

*When in doubt, a plain signed type is the safer default, unsigned is best reserved for values whose meaning truly rules out ever going negative.*

| Situation | Reasonable modifier choice |
|---|---|
| An ordinary counter, index, or general purpose whole number | Plain int, signed by default |
| A value guaranteed by its meaning to never be negative and never subtracted past zero | unsigned |
| Many small values stored in a large array, memory genuinely matters | short |
| A value that may exceed a plain int's range, such as a large file size in bytes | long long |

---

## 7. Key Takeaways

- **Type modifiers**, signed, unsigned, short, and long, attach to a base type like int and adjust its size or sign behavior.
- **signed** types can represent negative and positive values, **unsigned** types dedicate their full range to zero and positive values only.
- **short** typically shrinks int to 2 bytes, **long** and **long long** typically widen it to at least 4 and 8 bytes respectively.
- Modifiers combine freely, for example unsigned long long int, meaning what each part suggests.
- **Unsigned integer underflow** is a genuine, common bug: subtracting past zero on an unsigned type wraps around to a huge positive number instead of going negative, a classic cause of runaway countdown loops.
- Default to plain signed int unless a value's meaning specifically rules out negativity, the next topic, Type Casting, covers what happens when values of different types like these mix in an expression.
