# Bitwise Operators

*Java › Operators*

Source: https://algorithmxlr8.io/languages/java/module-3-operators/bitwise-operators

**Bitwise operators** work directly on the individual **bits** that make up a number, rather than treating it as a single value. Java has seven of them: **AND**, **OR**, **XOR**, **NOT**, and three shift operators, **left shift**, **signed right shift**, and **unsigned right shift**.  
Most application code never touches these directly, but they show up constantly in systems programming, permission systems, networking code, and performance-critical loops, and they are a near-guaranteed interview topic.

This topic explains how Java stores integers in binary, walks through each operator with real bit patterns, and finishes with two genuine real-world use cases: combining flags into a single number, and using shifts for fast arithmetic.

---

## 1. The Seven Bitwise Operators

Four of the seven operators are **bitwise logical** operators, they compare or flip individual bits using the same logic as the boolean AND, OR, and NOT you already know, just applied one bit at a time instead of to a single true or false. The remaining three are **shift** operators, which slide every bit left or right by a fixed number of positions.

![Four bitwise logical operators branching from a root node: AND, OR, XOR, and NOT, each described by its per-bit rule](images/bitwise-operators/1784216393770-57687007.png)

*AND, OR, and XOR each take two numbers and combine them bit by bit; NOT takes one number and flips every bit.*

| Operator | Name | Example | Result |
|---|---|---|---|
| & | AND | 12 & 10 | 8 |
| \| | OR | 12 \| 10 | 14 |
| ^ | XOR | 12 ^ 10 | 6 |
| ~ | NOT | ~5 | -6 |
| << | Left shift | 5 << 1 | 10 |
| >> | Signed right shift | -8 >> 1 | -4 |
| >>> | Unsigned right shift | -8 >>> 1 | 2147483644 |

---

## 2. How Java Stores Integers in Binary

Every **int** in Java occupies exactly **32 bits** of memory, and each of those bits is either a 0 or a 1. The decimal number 13, for example, is stored as the binary pattern 00001101, where reading right to left, the set bits represent 1, 4, and 8, which sum to 13.  
Bitwise operators are the tool that lets your code inspect and manipulate that raw pattern directly, instead of only working with the decimal value it represents.

![The decimal number 13 stored as the 32-bit binary pattern 00001101, with leading bits all zero](images/bitwise-operators/1784216395739-361648400.png)

*An int always uses all 32 bits internally, even though leading zeros are not usually written out.*

```java
public class BinaryRepresentation {
    public static void main(String[] args) {
        int number = 13;
        System.out.println(Integer.toBinaryString(number)); // 1101
        System.out.println(Integer.toBinaryString(255));    // 11111111
    }
}
```

---

## 3. AND, OR, and XOR: Combining Bits

**AND** (&), **OR** (|), and **XOR** (^) each look at two numbers one bit position at a time and produce a result bit at that same position, following the exact same logic as the boolean operators you already know.

| Bit A | Bit B | A AND B | A OR B | A XOR B |
|---|---|---|---|---|
| 0 | 0 | 0 | 0 | 0 |
| 0 | 1 | 0 | 1 | 1 |
| 1 | 0 | 0 | 1 | 1 |
| 1 | 1 | 1 | 1 | 0 |

```java
public class BitwiseLogical {
    public static void main(String[] args) {
        int a = 12; // 1100
        int b = 10; // 1010

        System.out.println(a & b); // 1000 = 8, set only where both have 1
        System.out.println(a | b); // 1110 = 14, set where either has 1
        System.out.println(a ^ b); // 0110 = 6, set where exactly one has 1
    }
}
```

> **XOR is a handy swap and toggle trick**
>
> XOR has a useful property: x ^ x always equals 0, and x ^ 0 always equals x. This is why XOR shows up in toggling a bit flag on and off, and in the classic swap-two-variables-without-a-temp trick, though in real production code a temporary variable is almost always clearer.

---

## 4. NOT and Two's Complement

The **NOT** operator (~) is unary, it takes a single number and flips every single bit, every 0 becomes a 1 and every 1 becomes a 0.  
Because Java represents negative numbers using a scheme called **two's complement**, flipping every bit of a positive number and interpreting the result under that same scheme produces a very specific negative number: ~x is always equal to -(x + 1).

![Decimal 5 as binary 00000101, NOT flips every bit to 11111010, which under twos complement interpretation equals -6](images/bitwise-operators/1784216397205-165564474.png)

*The relationship is always the same: NOT of x equals negative of x plus 1.*

```java
public class NotOperator {
    public static void main(String[] args) {
        int x = 5;
        System.out.println(~x); // -6, since ~x == -(x + 1)

        int y = 0;
        System.out.println(~y); // -1, flipping all zero bits gives all one bits
    }
}
```

---

## 5. Shift Operators

The three shift operators slide every bit in a number left or right by a fixed number of positions. **Left shift** (>) moves bits right and fills the vacated positions on the left with copies of the **sign bit**, preserving whether the number was negative. **Unsigned right shift** (>>>) moves bits right but always fills with zeros, ignoring the sign entirely.

![Left shift doubles a value by shifting bits left and filling with zero; signed right shift preserves the sign by copying the sign bit into new positions; unsigned right shift always fills with zero regardless of sign](images/bitwise-operators/1784216398667-428764714.png)

*The only difference between the two right shifts is what gets copied into the newly opened bit positions on the left.*

```java
public class ShiftOperators {
    public static void main(String[] args) {
        System.out.println(5 << 1);   // 10, bits move left, zero fills in
        System.out.println(-8 >> 1);  // -4, sign bit is preserved
        System.out.println(-8 >>> 1); // 2147483644, zero fills in, sign is lost
    }
}
```

> **Why >>> matters only for negative numbers**
>
> For positive numbers, >> and >>> always produce the exact same result, since the sign bit being copied in is already 0. The difference only becomes visible on negative numbers, where >> keeps the value negative and >>> produces a large positive number instead.

---

## 6. Real Use Case: Permission Flags and Bitmasks

A very common real-world pattern is packing several independent true or false **flags** into a single integer, one flag per bit, instead of using several separate boolean variables. File permission systems, HTTP header flags, and game engine state are all commonly built this way.  
Each flag is defined as a power of two, so it occupies exactly one bit. Flags are combined with **OR**, and checked with **AND** against the specific flag you care about.

![READ, WRITE, and EXECUTE flags each occupy one bit and are combined with OR into a single permissions value of 7, then checked with AND to confirm WRITE is granted](images/bitwise-operators/1784216400240-615932447.png)

*Combining with OR sets bits on; checking with AND asks whether a specific bit is currently on.*

```java
public class PermissionFlags {
    static final int READ = 1;    // 001
    static final int WRITE = 2;   // 010
    static final int EXECUTE = 4; // 100

    public static void main(String[] args) {
        int permissions = READ | WRITE | EXECUTE; // combine flags: 7
        System.out.println(permissions);

        boolean canWrite = (permissions & WRITE) != 0;
        System.out.println("Can write: " + canWrite); // true

        int readOnly = permissions & ~WRITE; // clear the WRITE flag
        System.out.println("Can write after revoke: " + ((readOnly & WRITE) != 0)); // false
    }
}
```

---

## 7. Real Use Case: Masking and Fast Arithmetic

**AND** combined with a fixed pattern, called a **mask**, is the standard way to extract a specific portion of a number's bits, such as isolating just the lowest byte of a larger value, something that comes up constantly in networking code and binary file formats.  
Shift operators are also a fast, exact way to multiply or divide by a power of two, since sliding bits left by n positions is mathematically identical to multiplying by 2 to the power of n, and modern JIT compilers already perform this optimization automatically, but understanding it helps you read low-level code.

![ANDing a larger hex value with the mask 0xFF keeps only its lowest byte and zeroes out everything above it](images/bitwise-operators/1784216401683-667751831.png)

*A mask of 0xFF is exactly eight 1 bits, which is why ANDing with it isolates only the lowest 8 bits of any number.*

![Shifting left by 2 is the same as multiplying by 4; shifting right by 1 is the same as dividing by 2](images/bitwise-operators/1784216403170-516155803.png)

*This equivalence only holds exactly for powers of two, shifting cannot multiply or divide by 3 or 5.*

```java
public class MaskingAndShifts {
    public static void main(String[] args) {
        int value = 0x1234AB;
        int lowestByte = value & 0xFF;
        System.out.println(Integer.toHexString(lowestByte)); // ab

        int n = 6;
        System.out.println(n << 2); // 24, same as n * 4
        System.out.println(n >> 1); // 3, same as n / 2
    }
}
```

---

## 8. Key Takeaways

- Java has seven bitwise operators: **AND (&), OR (|), XOR (^), NOT (~)**, and three shifts, **<<, >>, >>>**.
- Every int is stored as 32 bits. Bitwise operators inspect and manipulate that raw bit pattern directly, rather than the decimal value.
- **AND, OR, and XOR** compare two numbers one bit position at a time, following the same truth table logic as their boolean counterparts.
- **NOT** flips every bit, and because of two's complement, ~x always equals -(x + 1).
- **Signed right shift (>>)** preserves the sign of a negative number, **unsigned right shift (>>>)** always fills with zero and discards the sign.
- Real-world use cases include packing multiple boolean **flags** into one integer with OR and AND, and using shifts for fast multiplication or division by powers of two.
