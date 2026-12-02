# Primitive Data Types

*Java › Variables and Data Types*

Source: https://algorithmxlr8.io/languages/java/module-2-variables-and-data-types/primitive-data-types

Java ships with exactly eight **primitive data types**, the most basic building blocks a variable can be declared with. They are not objects, they hold their raw value directly in memory, which makes them fast and predictable.  
Every one of these eight types has a fixed size, a fixed range of values it can represent, and a default value it starts with if you never explicitly assign one.

---

## 1. The Eight Primitive Types

Java's eight primitives fall into three natural groups: four types for **whole numbers** of increasing size, two types for **decimal (floating-point) numbers**, one type for a single **character**, and one type for a **true or false** value.

![Eight primitive types grouped into numeric whole numbers, numeric decimals, character, and boolean](images/primitive-data-types/1784202923543-595297363.png)

*The eight primitives split cleanly into whole numbers, decimals, a single character type, and a boolean.*

- **byte, short, int, long**: whole numbers of increasing size and range.
- **float, double**: decimal (floating-point) numbers of increasing precision.
- **char**: a single 16-bit Unicode character.
- **boolean**: exactly two possible values, true or false.

---

## 2. Whole Numbers: byte, short, int, long

These four types all store whole numbers with no decimal point, and differ only in how many bits of memory they use, which directly determines the range of values they can hold. The bigger the type, the larger the range, but also the more memory it consumes.

![byte at 8 bits, short at 16 bits, int at 32 bits, long at 64 bits, increasing left to right](images/primitive-data-types/1784202925904-369607277.png)

*Each whole-number type doubles the storage of the one before it: 8, 16, 32, then 64 bits.*

| Type | Size | Range | Default value |
|---|---|---|---|
| byte | 8 bits | -128 to 127 | 0 |
| short | 16 bits | -32,768 to 32,767 | 0 |
| int | 32 bits | -2,147,483,648 to 2,147,483,647 | 0 |
| long | 64 bits | -9,223,372,036,854,775,808 to 9,223,372,036,854,775,807 | 0L |

![Visual comparison of the four integer ranges growing from byte to long](images/primitive-data-types/1784202930271-345186307.png)

*byte and short are rarely used for everyday values, since int already comfortably covers most real-world whole numbers.*

```java
byte smallCount = 100;
short roomNumber = 4520;
int population = 8_000_000;
long worldPopulation = 8_100_000_000L; // note the trailing L
```

> **Why int is the default choice**
>
> In practice, **int** is used for the vast majority of whole-number variables, loop counters, array indices, ordinary counts. Reach for **byte** or **short** only when memory is genuinely tight (for example, huge arrays), and reach for **long** only when a value can realistically exceed about 2.1 billion, like a millisecond timestamp or a database row count.

---

## 3. Decimal Numbers: float and double

**float** and **double** store numbers with a fractional part. They differ in size and precision: **float** is 32 bits with roughly 7 decimal digits of precision, while **double** is 64 bits with roughly 15 decimal digits of precision.  
Java treats any decimal literal like **3.14** as a **double** by default. To store a value as a **float** instead, you must append an **f** suffix to the literal, otherwise the compiler rejects it as a type mismatch.

![float needs an f suffix and has less precision, double is the default decimal type with more precision](images/primitive-data-types/1784202932134-101062312.png)

*double is the default for decimal literals in Java. float requires an explicit f suffix on every literal.*

```java
float price = 19.99f;   // f suffix required
double distance = 384400.0; // no suffix needed, double is the default

// double gpa = 3.9f; // this line is fine, float widens to double automatically
```

> **Never use float or double for money**
>
> Both types use binary floating-point representation, which cannot exactly represent many decimal fractions like 0.1. Adding prices as doubles can produce tiny rounding errors that accumulate. For currency or any value that must be exact, use **java.math.BigDecimal** instead.

---

## 4. char and boolean

**char** holds exactly one 16-bit Unicode character, written in single quotes, like **char grade = 'A';**. Internally it is stored as an unsigned integer from 0 to 65,535, which is why char values can actually participate in arithmetic.  
**boolean** is the simplest primitive: it holds only **true** or **false**, nothing else, and it is the type every condition in an if statement or loop ultimately evaluates to.

```java
char initial = 'H';
char nextLetter = (char) (initial + 1); // I, char arithmetic uses Unicode values

boolean isEligible = age >= 18;
if (isEligible) {
    System.out.println("Allowed");
}
```

| Type | Size | Example literal | Default value |
|---|---|---|---|
| char | 16 bits | 'A' | null character (\u0000) |
| boolean | 1 bit (JVM dependent) | true | false |

---

## 5. Default Values

Every primitive type has a well-defined **default value** it is set to automatically, but this default only applies to **instance fields** (variables declared inside a class but outside any method) and array elements, never to local variables inside a method, which must always be explicitly initialized before use.

![Instance fields default to type-specific values: int to 0, boolean to false, char to the null character](images/primitive-data-types/1784202936440-731201661.png)

*Numeric fields default to 0 or 0.0, boolean defaults to false, and char defaults to the invisible null character.*

```java
public class Counter {
    int total;       // defaults to 0, this is an instance field
    boolean active;   // defaults to false

    void printDefaults() {
        System.out.println(total);  // 0
        System.out.println(active); // false
    }
}
```

---

## 6. Overflow: What Happens When a Value Exceeds Its Range

Each numeric primitive can only hold values within its fixed range. If an operation pushes a value past the maximum (or below the minimum), Java does not throw an error, it silently **wraps around** to the opposite end of the range. This behavior is called **overflow**, and it is a common source of subtle bugs.

![A byte at its maximum value 127, adding 1 wraps around to -128 instead of producing 128](images/primitive-data-types/1784202934181-731287000.png)

*Overflow is silent in Java, the value simply wraps to the other end of the range with no warning or exception.*

```java
byte max = 127;
byte wrapped = (byte) (max + 1);
System.out.println(wrapped); // -128, not 128
```

> **A real production bug pattern**
>
> A common mistake is using **int** to accumulate a sum that can realistically exceed about 2.1 billion, like a total byte count across millions of files. The sum silently overflows into a negative number instead of throwing an exception. Use **long** whenever a running total could plausibly grow that large.

---

## 7. Choosing the Right Type

In everyday Java code, you will reach for a small subset of these eight types almost all the time: **int** for whole numbers, **double** for decimals, **boolean** for flags and conditions, and occasionally **long** for very large counts or timestamps. The remaining types, **byte**, **short**, **float**, and **char**, are used for specific situations rather than as everyday defaults.

![A decision guide: int for ordinary counts, BigDecimal for money instead of float or double, long for very large whole numbers](images/primitive-data-types/1784202938255-394202518.png)

*Picking the right primitive is mostly about matching the range and precision you actually need, without over-allocating memory unnecessarily.*

---

## 8. Key Takeaways

- Java has exactly eight primitive types: **byte, short, int, long, float, double, char, boolean**.
- Each numeric type has a fixed size in bits and a fixed range. Larger types hold larger ranges but use more memory.
- Decimal literals default to **double**. Writing a **float** literal requires an **f** suffix, and a **long** literal typically uses an **L** suffix.
- Instance fields and array elements get automatic default values (0, false, the null character). Local variables never do, they must be explicitly initialized.
- Exceeding a numeric type's range causes silent **overflow**, wrapping to the opposite end of the range rather than raising an error.
- Default to **int** for whole numbers and **double** for decimals unless you have a specific reason to choose otherwise, and never use float or double for exact currency values.
