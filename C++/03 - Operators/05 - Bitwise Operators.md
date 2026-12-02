# Bitwise Operators

*C++ › Operators*

Source: https://algorithmxlr8.io/languages/cpp/module-3-operators/cpp-bitwise-operators

Every value discussed so far in this course, from a plain int through the arithmetic, relational, logical, and assignment operators covered earlier in this module, has been treated as a single meaningful number or bool. **Bitwise operators** step down one level lower and work directly on the individual **binary digits**, or bits, that make up an integer's representation in memory.  
  
They look unfamiliar at first, but they power real, common techniques still used throughout systems level and performance sensitive C++ code today: flag sets, bit masks, and fast multiplication or division by powers of two.

---

## 1. Binary Representation Basics

Every integer type in C++ is ultimately stored in memory as a fixed number of **bits**, each one either 0 or 1. An 8 bit unsigned type, for example, can represent the decimal value 5 as the binary pattern 00000101, reading each position from the rightmost bit (worth 1) up through each successive position worth double the one before it (2, 4, 8, 16, and so on).  
  
Bitwise operators work directly on these individual positions, independently of what the overall decimal number means, which is exactly what makes them useful for tasks that are naturally about individual on/off flags rather than pure arithmetic.

![An eight bit unsigned char made of eight binary digits, each either zero or one, with the value five stored as the pattern 00000101](images/cpp-bitwise-operators/1784627821660-681751730.png)

*Every integer is ultimately a fixed sequence of bits in memory, bitwise operators manipulate those bits directly.*

---

## 2. The Six Bitwise Operators

C++ provides six bitwise operators: **&** (bitwise AND), **|** (bitwise OR), **^** (bitwise XOR, exclusive or), **~** (bitwise NOT, or complement), **<<** (left shift), and **>>** (right shift). They only operate on integer types, never on float or double.  
  
It is worth being deliberate about a common point of confusion: & and | here are **single** ampersand and pipe characters, entirely different operators from the logical && and || covered earlier in this module, which only ever produce a bool. Bitwise operators instead produce a full integer result built bit by bit.

![The six bitwise operators, AND, OR, XOR, NOT, left shift, and right shift, each operating directly on individual bits of an integer](images/cpp-bitwise-operators/1784627824767-588160346.png)

*Bitwise operators work on the raw binary representation of an integer, one bit position at a time.*

> **Do not confuse & and | with && and ||**
>
> A single & or | is a bitwise operator producing a full integer, while a doubled && or || is a logical operator producing only true or false. Using the wrong one by accident still compiles in many cases, but produces a completely different, and usually wrong, result.

---

## 3. AND, OR, and XOR: Combining Bits

**&** compares its two operands bit by bit, and each resulting bit is 1 only when both corresponding input bits are 1. **|** instead sets each resulting bit to 1 when at least one of the two input bits is 1. **^** (XOR) sets each resulting bit to 1 when the two input bits differ from each other, one being 0 and the other 1.

![5 in binary 0101 combined with 3 in binary 0011 using bitwise AND, producing 1 in binary 0001](images/cpp-bitwise-operators/1784627827373-965045072.png)

*Bitwise AND keeps only the bit positions where both operands already have a 1.*

![5 OR 3 producing 7, and 5 XOR 3 producing 6, shown as two separate bitwise combinations](images/cpp-bitwise-operators/1784627828986-7961439.png)

*OR sets a bit whenever either operand has it set, XOR sets a bit only when the two operands disagree at that position.*

```cpp
#include <iostream>
using namespace std;

int main() {
    int a = 5; // binary 0101
    int b = 3; // binary 0011

    cout << "a & b = " << (a & b) << endl; // 1, binary 0001
    cout << "a | b = " << (a | b) << endl; // 7, binary 0111
    cout << "a ^ b = " << (a ^ b) << endl; // 6, binary 0110

    return 0;
}
```

| Operator | Name | Result bit is 1 when |
|---|---|---|
| & | Bitwise AND | Both input bits are 1 |
| \| | Bitwise OR | At least one input bit is 1 |
| ^ | Bitwise XOR | The two input bits differ |
| ~ | Bitwise NOT | The single input bit was 0 (it flips every bit) |

---

## 4. NOT and the Shift Operators

**~** is the only bitwise operator that takes a single operand, and it flips every bit in that operand, every 0 becomes a 1 and every 1 becomes a 0, producing what is called the bitwise complement.  
  
**<<** shifts every bit in the left operand toward the higher end by the number of positions given on the right, filling the newly opened low positions with zeros. **>>** shifts bits toward the lower end instead. Shifting left by one position has a genuinely useful side effect worth knowing: it is mathematically equivalent to multiplying by 2, and shifting left by n positions multiplies by 2 to the power of n. Shifting right similarly divides by a power of two, for non-negative values.

![1 in binary 0001 shifted left by two positions producing 4 in binary 0100, the same result as multiplying by four](images/cpp-bitwise-operators/1784627831732-255975807.png)

*A left shift by n positions is equivalent to multiplying by 2 raised to the power of n, a fast alternative to ordinary multiplication.*

```cpp
#include <iostream>
using namespace std;

int main() {
    unsigned char value = 5;      // binary 00000101
    cout << "~value: " << (int)(unsigned char)(~value) << endl; // 250, every bit flipped

    int x = 1;
    cout << "x << 2: " << (x << 2) << endl; // 4, same as 1 times 2 to the power of 2
    cout << "x << 3: " << (x << 3) << endl; // 8, same as 1 times 2 to the power of 3

    int y = 16;
    cout << "y >> 2: " << (y >> 2) << endl; // 4, same as 16 divided by 2 to the power of 2

    return 0;
}
```

> **Shifts are fast, but readability has a cost**
>
> Bit shifts as a stand in for multiplication or division by a power of two used to be a meaningful performance trick, modern compilers now perform this same optimization automatically whenever it is safe to do so. Writing value << 1 instead of value * 2 in ordinary application code today is usually a readability tradeoff more than a real performance gain, and is best reserved for code that is already explicitly working at the bit level.

---

## 5. A Real Practical Use Case: Bit Flags and Masks

One of the most genuinely common real uses of bitwise operators is packing several independent true/false **flags** into the individual bits of a single integer, rather than using a separate bool variable for each one. Each bit position is treated as one flag, turned on with | (OR), turned off with & combined with ~ (AND with the complement), and tested with & against a single bit position, called a **mask**.  
  
This pattern is genuinely still used today in real systems level code: file permission flags, configuration option sets, and hardware register access all commonly represent multiple boolean settings inside one compact integer this way.

![A single int used as a set of permission flags, with individual bits representing read, write, and execute permissions, turned on and off with OR and AND NOT](images/cpp-bitwise-operators/1784627833409-363585367.png)

*Packing several boolean flags into individual bits of one integer is a genuine, still common real world use of bitwise operators.*

```cpp
#include <iostream>
using namespace std;

const unsigned int READ_FLAG    = 1 << 0; // 0001
const unsigned int WRITE_FLAG   = 1 << 1; // 0010
const unsigned int EXECUTE_FLAG = 1 << 2; // 0100

int main() {
    unsigned int permissions = 0;

    permissions = permissions | READ_FLAG;  // turn read on
    permissions = permissions | WRITE_FLAG; // turn write on

    bool canRead = (permissions & READ_FLAG) != 0;
    bool canExecute = (permissions & EXECUTE_FLAG) != 0;

    cout << boolalpha << "canRead: " << canRead << endl;       // true
    cout << "canExecute: " << canExecute << endl;              // false

    permissions = permissions & (~WRITE_FLAG); // turn write off
    bool canWrite = (permissions & WRITE_FLAG) != 0;
    cout << "canWrite after removal: " << canWrite << endl;    // false

    return 0;
}
```

> **Readable alternatives exist for most everyday code**
>
> Bit flags are compact and fast, but a std::bitset or a small set of named bool member variables is often clearer for application level code where a handful of flags is enough. Bitwise flag packing remains the right tool specifically when memory is tight, when interfacing with hardware or an external binary format, or when working inside an existing codebase that already uses this pattern.

---

## 6. Key Takeaways

- **Bitwise operators**, &, |, ^, ~, >, work directly on the individual binary digits of an integer, unlike the arithmetic and logical operators covered earlier in this module.
- A single & or | is a completely different operator from the logical && or ||, one works bit by bit and produces an integer, the other short circuits and produces only a bool.
- **AND, OR, and XOR** combine two integers bit by bit, while **NOT** flips every bit of a single operand.
- **Left shift** and **right shift** move bits by a given number of positions, and are mathematically equivalent to multiplying or dividing by a power of two.
- A genuinely common real use case is packing multiple boolean **flags** into one integer, setting them with OR, clearing them with AND against a complemented mask, and testing them with AND against the original mask.
