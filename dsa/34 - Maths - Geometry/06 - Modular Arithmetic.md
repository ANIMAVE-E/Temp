# Modular Arithmetic

*Maths / Geometry › Modular Arithmetic*

> Arithmetic that wraps around a modulus, the key to avoiding overflow in maths problems

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-modular-arithmetic

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-modular-arithmetic-f98b4c6604041741c48d.mp4)

[![Video lesson](images/maths-geometry-modular-arithmetic/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-modular-arithmetic-f98b4c6604041741c48d.mp4)

## Introduction

**Modular arithmetic** is arithmetic where numbers wrap around after they reach a fixed value called the **modulus**. Every result is replaced by its remainder after division by the modulus.

Think of a 12 hour clock. Four hours after 11 o'clock is not 15 o'clock. It is 3 o'clock, because the hours start again after 12. That wrapping is exactly modular arithmetic with modulus 12.

In DSA it shows up whenever the true answer is too big to store. Counting problems often say **return the answer modulo 10⁹ + 7**. Modular arithmetic gives you that answer while every number in your program stays small.

By the end of this doc you will be able to add, subtract, multiply and even divide under a modulus without overflow or wrong signs.

![11 o'clock plus 4 hours gives 15, and 15 mod 12 gives 3 o'clock](images/maths-geometry-modular-arithmetic/01-overview-4c4b4672.png)

*On a clock, 11 + 4 wraps around to 3.*

## 1. The Problem It Solves

Here is a typical task. Find **25! modulo 1000000007**. The symbol 25! means 25 factorial. That is the product 1 × 2 × 3 × ... × 25.

The word **modulo** (written mod) means the remainder after division. So 15 mod 12 = 3, because 15 = 1 × 12 + 3. When the modulus is m the answer always lies between 0 and m − 1.

### The Naive Way

The first idea is to multiply all 25 numbers and take the remainder once at the end. That works on paper. In code it breaks long before 25.

| n | n! | Fits in 64 bits? |
|---|---|---|
| 18 | 6,402,373,705,728,000 | yes |
| 19 | 121,645,100,408,832,000 | yes |
| 20 | 2,432,902,008,176,640,000 | yes |
| 21 | 51,090,942,171,709,440,000 | **no** |

![20! is about 2.43 × 10¹⁸ and fits in 64 bits. Multiplying by 21 gives about 5.11 × 10¹⁹. That is above the 64 bit limit of 9.22 × 10¹⁸ and it overflows](images/maths-geometry-modular-arithmetic/02-naive-overflow-11bb582a.png)

*21! is already too big for a 64 bit integer.*

### Why the Naive Way Fails

The largest value a signed 64 bit integer can hold is 9,223,372,036,854,775,807. That is about 9.22 × 10¹⁸ and 21! is bigger. The value **overflows**. It silently wraps into a wrong number, and the remainder of a wrong number is a wrong answer.

Python has big integers, so it does not overflow. But 1000! has 2568 digits. Multiplying numbers that long is slow, and a real problem may need millions of such steps.

## 2. The Core Idea

Take the remainder after **every** step, not only at the end. The final remainder comes out the same and every number stays small.

Let us try it with a small modulus m = 7 and compute 6! mod 7. The true value of 6! is 720. Since 720 = 102 × 7 + 6, the answer is 6.

| i | Value before | Value × i | mod 7 |
|---|---|---|---|
| 1 | 1 | 1 | 1 |
| 2 | 1 | 2 | 2 |
| 3 | 2 | 6 | 6 |
| 4 | 6 | 24 | 3 |
| 5 | 3 | 15 | 1 |
| 6 | 1 | 6 | **6** |

We got 6 again. The biggest number we ever held was 24, not 720.

![4! = 24 becomes 3 after mod 7. Multiplying by 5 gives 15, and 15 mod 7 gives 5! mod 7 = 1](images/maths-geometry-modular-arithmetic/03-core-idea-9a139755.png)

*Reduce, multiply and reduce again. The numbers stay small.*

> 💡 **Take mod after every addition, subtraction and multiplication.** The final remainder does not change and the numbers stay small.

### Why It Works

Any whole number a can be written as a = q × m + r. Here q is the **quotient** and r is the **remainder**, with 0 ≤ r < m. The q × m part is a multiple of m.

Now multiply a = q₁ × m + r₁ by b = q₂ × m + r₂. Every piece of the product that contains m is a multiple of m and leaves remainder 0. Only r₁ × r₂ is left to decide the remainder.

So (a × b) mod m = (r₁ × r₂) mod m. The same reasoning works for addition and subtraction.

Two numbers with the same remainder are called **congruent** modulo m. We write 24 ≡ 3 (mod 7). Congruent numbers behave the same in every sum and product under that modulus.

## 3. The Modulo Operator and Negatives

In code the modulo operator is the percent sign `%`. For positive numbers it gives the remainder you expect. For example `12 % 7` is 5.

Negative numbers are a trap. In C++, Java, C# and Go the result of `%` takes the sign of the left side. So `-3 % 7` gives −3, not 4. Python is different and gives 4.

| Language | -3 % 7 | Needs the fix? |
|---|---|---|
| C++ | −3 | yes |
| Java | −3 | yes |
| C# | −3 | yes |
| Go | −3 | yes |
| Python | 4 | no |

The correct remainder is 4. That is because −3 = −1 × 7 + 4 and 4 lies between 0 and 6.

![−3 % 7 gives −3 in C++, Java, C# and Go. Adding 7 gives 4 and taking % 7 again keeps 4](images/maths-geometry-modular-arithmetic/04-negative-dddba1b4.png)

*Add m and take % m again to pull a negative result into range.*

### The Fix

Write a small helper `mod(a, m)` that returns `((a % m) + m) % m`. The inner `%` brings a into the range −(m − 1) to m − 1. Adding m makes it non negative. The outer `%` brings it back below m.

Check it on both signs. For a = −3 we get (−3 + 7) % 7 = 4. For a = 12 we get (5 + 7) % 7 = 5, so positive values do not change.

> **Note:** In Python `%` already returns a value between 0 and m − 1 when m is positive. The helper there is just `a % m`.

## 4. Add, Subtract and Multiply

These three rules let you reduce the inputs first and reduce again at the end. We will check each one with a = 12, b = 9 and m = 7. First, 12 mod 7 = 5 and 9 mod 7 = 2.

| Operation | Rule | With 12 and 9 | Direct check |
|---|---|---|---|
| Addition | (a mod m + b mod m) mod m | (5 + 2) mod 7 = 0 | 21 mod 7 = 0 |
| Subtraction | (a mod m − b mod m + m) mod m | b − a: (2 − 5 + 7) mod 7 = 4 | −3 → 4 |
| Multiplication | (a mod m × b mod m) mod m | (5 × 2) mod 7 = 3 | 108 mod 7 = 3 |

For subtraction we take b − a = 9 − 12 = −3 on purpose. It shows what happens when the difference is negative.

![12 becomes 5 and 9 becomes 2 under mod 7. From these the sum gives 0. The difference b − a gives 4 and the product gives 3](images/maths-geometry-modular-arithmetic/05-rules-dd9377b3.png)

*Reduce the inputs first. Then combine and reduce again.*

### Why Subtraction Adds m

After reducing, both values are between 0 and m − 1. Their difference can be as low as −(m − 1). Adding m first makes it non negative, so `%` never sees a negative number. Here 2 − 5 = −3 and −3 + 7 = 4.

### Why Multiplication Needs a Wide Type

Each reduced value is below m, so their product is below m × m. With m = 10⁹ + 7 that is about 10¹⁸. It is far too big for a 32 bit `int`.

Store values in a 64 bit type before you multiply. Use `long long` in C++, `long` in Java and C# and `int64` in Go.

> **Note:** Division does not follow these rules. 12 / 3 = 4, but (12 mod 7) / (3 mod 7) = 5 / 3 is not even a whole number. Section 6 shows the right way.

## 5. Why 10⁹ + 7

Most problems use the modulus 1000000007, written 10⁹ + 7. It is not a random choice. It is a large prime just above 10⁹ and it gives you these guarantees.

- **It is a prime number.** A prime has no divisors except 1 and itself. With a prime modulus every value from 1 to m − 1 has a modular inverse. That is what makes division possible.
- **The sum of two reduced values fits in a 32 bit int.** Each reduced value is at most 1000000006. Two of them add up to at most 2000000012. That is below the 32 bit limit of 2147483647.
- **The product of two reduced values fits in a 64 bit integer.** 1000000006 × 1000000006 is about 1.0 × 10¹⁸. The signed 64 bit limit is about 9.22 × 10¹⁸.

![When a and b are below 10⁹ + 7 the sum is below 2.2 × 10⁹ and fits a 32 bit int. The product is below 1.1 × 10¹⁸ and fits a 64 bit int](images/maths-geometry-modular-arithmetic/06-why-fits-33714f86.png)

*Reduced values keep sums inside 32 bits and products inside 64 bits.*

Another prime you will meet is 998244353. It has the same properties and is common in problems on polynomial multiplication.

> **Note:** Even with this modulus `a * b` overflows if a and b are 32 bit `int` values. The product is computed in 32 bits before the mod runs. In Java write `(long) a * b % MOD`.

## 6. Division and the Modular Inverse

Dividing remainders does not work. We saw that 12 / 3 = 4 while (12 mod 7) / (3 mod 7) = 5 / 3 is not a whole number.

Instead of dividing by b we multiply by the **modular inverse** of b. The inverse of b modulo m is the number x between 1 and m − 1 with (b × x) mod m = 1. It plays the role of 1 / b. Multiplying by b and then by x brings you back to where you started.

### Find the Inverse of 3 Mod 7

Try every x from 1 to 6 and look at 3 × x mod 7. Only x = 5 gives 1, since 3 × 5 = 15 = 2 × 7 + 1. So the inverse of 3 is 5.

![3 × x mod 7 for x = 1 to 6 gives 3, 6, 2, 5, 1 and 4. Only x = 5 gives 1, so the inverse of 3 is 5](images/maths-geometry-modular-arithmetic/07-inverse-table-0760037b.png)

*3 × 5 mod 7 = 1, so 5 is the inverse of 3.*

### Divide 12 by 3

Now 12 / 3 mod 7 = (12 mod 7) × 5 mod 7 = 5 × 5 mod 7 = 25 mod 7 = 4. That matches 12 / 3 = 4.

![12 mod 7 = 5. Multiplied by the inverse 5 it gives 25, and 25 mod 7 = 4](images/maths-geometry-modular-arithmetic/08-division-2d0094f0.png)

*Dividing by 3 is the same as multiplying by its inverse 5.*

### Fermat's Little Theorem

Trying every x takes O(m) time. That is far too slow for m = 10⁹ + 7. A shortcut exists when m is prime.

**Fermat's little theorem** says this. If m is prime and a is not a multiple of m, then a^(m − 1) mod m = 1. Here ^ means power. Split a^(m − 1) as a × a^(m − 2) and the second part is exactly the inverse of a.

Check with a = 3 and m = 7. 3⁶ = 729 and 729 = 104 × 7 + 1, so 3⁶ mod 7 = 1. The inverse is 3⁵ mod 7 = 243 mod 7 = 5. That is the same answer as the table.

> 💡 **When m is prime, the inverse of a is a^(m − 2) mod m.** It exists only when a is not a multiple of m.

Computing a^(m − 2) by multiplying a again and again would take about 10⁹ steps. The next section shows how to do it in about 30.

## 7. Fast Power by Squaring

**Fast exponentiation** computes base^exp mod m in O(log exp) steps instead of O(exp). It is also called binary exponentiation.

The trick is to write the exponent in binary. Take 3⁵ mod 7. In binary 5 is 101, which means 5 = 4 + 1. So 3⁵ = 3⁴ × 3¹.

We get the powers 3¹, 3², 3⁴ by squaring the previous one and reducing each time. We multiply into the answer only the powers whose bit is 1.

![Bits of 5 are 1, 0 and 1. 3¹ mod 7 = 3 and 3⁴ mod 7 = 4 are used while 3² mod 7 = 2 is skipped. 4 × 3 = 12 and 12 mod 7 = 5](images/maths-geometry-modular-arithmetic/09-fast-power-763373fb.png)

*Square to get the next power. Multiply in only the powers whose bit is 1.*

### The Loop

- Start with `result = 1` and reduce `base` mod m.
- While `exp` is above 0, look at its lowest bit. If `exp` is odd, multiply `result` by `base` and reduce.
- Square `base` and reduce. It now holds the next power. For base 3 that is 3¹ then 3² then 3⁴.
- Halve `exp` with integer division. This drops the lowest bit.

Each round halves `exp`. A number like 1000000005 has 30 bits in binary, so it needs only 30 rounds.

## 8. Step by Step Example

Let us run `powMod(3, 5, 7)` by hand to find the inverse of 3. Then we use it to divide 12 by 3 under mod 7.

### Run the Loop

We start with `result = 1`, `base = 3` and `exp = 5`.

In round 1 `exp` is 5, which is odd. So `result` = 1 × 3 = 3. Then `base` = 3 × 3 = 9 and 9 mod 7 = 2. `exp` becomes 5 / 2 = 2 with integer division.

In round 2 `exp` is 2, which is even. So `result` stays 3. `base` = 2 × 2 = 4 and `exp` becomes 1.

In round 3 `exp` is 1, which is odd. So `result` = 3 × 4 = 12 and 12 mod 7 = 5. `base` becomes 16 mod 7 = 2 and `exp` becomes 0. The loop stops.

![Start with result 1, base 3 and exp 5. After three rounds result is 5 and exp is 0](images/maths-geometry-modular-arithmetic/10-dry-run-aea5a1e2.png)

*Two odd rounds multiply into result. The even round only squares base.*

| Round | exp at start | exp odd? | result | base after squaring | exp after |
|---|---|---|---|---|---|
| 1 | 5 | yes | 1 × 3 = 3 | 3 × 3 = 9 → 2 | 2 |
| 2 | 2 | no | 3 | 2 × 2 = 4 | 1 |
| 3 | 1 | yes | 3 × 4 = 12 → 5 | 4 × 4 = 16 → 2 | 0 |

The answer is **3⁵ mod 7 = 5**. Direct check: 3⁵ = 243 and 243 = 34 × 7 + 5.

### Use the Inverse

`powMod(3, 5, 7)` returned 5, so `modInverse(3, 7)` is 5. Now `divMod(12, 3, 7)` = (12 mod 7) × 5 mod 7 = 25 mod 7 = **4**.

Check it. 4 × 3 = 12 is exactly the number we divided, so the answer is right.

The same code with m = 1000000007 finds 25! mod m = **440732388** without any overflow.

## 9. Code Implementation

The program below has one helper per operation. `mod` fixes negative results. `addMod`, `subMod` and `mulMod` reduce and combine. `powMod` is fast exponentiation.

`modInverse` and `divMod` use Fermat's little theorem, so m must be prime. `factMod` computes n! mod m by reducing after each multiply. The `main` function runs every example from this doc.

C# uses PascalCase names and calls the base `baseValue`, because `base` is a keyword there. Python uses snake_case names. Its fast power is `pow_mod` so that it does not shadow the built in `pow`.

**cpp**

```cpp
#include <iostream>
using namespace std;

const long long MOD = 1000000007;

long long mod(long long a, long long m) {
    return ((a % m) + m) % m;
}

long long addMod(long long a, long long b, long long m) {
    return ((a % m) + (b % m)) % m;
}

long long subMod(long long a, long long b, long long m) {
    return ((a % m) - (b % m) + m) % m;
}

long long mulMod(long long a, long long b, long long m) {
    return (a % m) * (b % m) % m;
}

long long powMod(long long base, long long exp, long long m) {
    long long result = 1;
    base %= m;
    while (exp > 0) {
        if (exp % 2 == 1) {
            result = result * base % m;
        }
        base = base * base % m;
        exp /= 2;
    }
    return result;
}

long long modInverse(long long a, long long m) {
    return powMod(a, m - 2, m);
}

long long divMod(long long a, long long b, long long m) {
    return mulMod(a, modInverse(b, m), m);
}

long long factMod(int n, long long m) {
    long long result = 1;
    for (int i = 1; i <= n; i++) {
        result = result * i % m;
    }
    return result;
}

int main() {
    cout << mod(-3, 7) << endl;
    cout << addMod(12, 9, 7) << endl;
    cout << subMod(9, 12, 7) << endl;
    cout << mulMod(12, 9, 7) << endl;
    cout << powMod(3, 5, 7) << endl;
    cout << modInverse(3, 7) << endl;
    cout << divMod(12, 3, 7) << endl;
    cout << factMod(6, 7) << endl;
    cout << factMod(25, MOD) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static final long MOD = 1000000007L;

    static long mod(long a, long m) {
        return ((a % m) + m) % m;
    }

    static long addMod(long a, long b, long m) {
        return ((a % m) + (b % m)) % m;
    }

    static long subMod(long a, long b, long m) {
        return ((a % m) - (b % m) + m) % m;
    }

    static long mulMod(long a, long b, long m) {
        return (a % m) * (b % m) % m;
    }

    static long powMod(long base, long exp, long m) {
        long result = 1;
        base %= m;
        while (exp > 0) {
            if (exp % 2 == 1) {
                result = result * base % m;
            }
            base = base * base % m;
            exp /= 2;
        }
        return result;
    }

    static long modInverse(long a, long m) {
        return powMod(a, m - 2, m);
    }

    static long divMod(long a, long b, long m) {
        return mulMod(a, modInverse(b, m), m);
    }

    static long factMod(int n, long m) {
        long result = 1;
        for (int i = 1; i <= n; i++) {
            result = result * i % m;
        }
        return result;
    }

    public static void main(String[] args) {
        System.out.println(mod(-3, 7));
        System.out.println(addMod(12, 9, 7));
        System.out.println(subMod(9, 12, 7));
        System.out.println(mulMod(12, 9, 7));
        System.out.println(powMod(3, 5, 7));
        System.out.println(modInverse(3, 7));
        System.out.println(divMod(12, 3, 7));
        System.out.println(factMod(6, 7));
        System.out.println(factMod(25, MOD));
    }
}

```

**python**

```python
MOD = 1000000007


def mod(a, m):
    return a % m


def add_mod(a, b, m):
    return (a % m + b % m) % m


def sub_mod(a, b, m):
    return (a % m - b % m + m) % m


def mul_mod(a, b, m):
    return (a % m) * (b % m) % m


def pow_mod(base, exp, m):
    result = 1
    base %= m
    while exp > 0:
        if exp % 2 == 1:
            result = result * base % m
        base = base * base % m
        exp //= 2
    return result


def mod_inverse(a, m):
    return pow_mod(a, m - 2, m)


def div_mod(a, b, m):
    return mul_mod(a, mod_inverse(b, m), m)


def fact_mod(n, m):
    result = 1
    for i in range(1, n + 1):
        result = result * i % m
    return result


if __name__ == "__main__":
    print(mod(-3, 7))
    print(add_mod(12, 9, 7))
    print(sub_mod(9, 12, 7))
    print(mul_mod(12, 9, 7))
    print(pow_mod(3, 5, 7))
    print(mod_inverse(3, 7))
    print(div_mod(12, 3, 7))
    print(fact_mod(6, 7))
    print(fact_mod(25, MOD))

```

**csharp**

```csharp
using System;

class Program
{
    const long MOD = 1000000007L;

    static long Mod(long a, long m)
    {
        return ((a % m) + m) % m;
    }

    static long AddMod(long a, long b, long m)
    {
        return ((a % m) + (b % m)) % m;
    }

    static long SubMod(long a, long b, long m)
    {
        return ((a % m) - (b % m) + m) % m;
    }

    static long MulMod(long a, long b, long m)
    {
        return (a % m) * (b % m) % m;
    }

    static long PowMod(long baseValue, long exp, long m)
    {
        long result = 1;
        baseValue %= m;
        while (exp > 0)
        {
            if (exp % 2 == 1)
            {
                result = result * baseValue % m;
            }
            baseValue = baseValue * baseValue % m;
            exp /= 2;
        }
        return result;
    }

    static long ModInverse(long a, long m)
    {
        return PowMod(a, m - 2, m);
    }

    static long DivMod(long a, long b, long m)
    {
        return MulMod(a, ModInverse(b, m), m);
    }

    static long FactMod(int n, long m)
    {
        long result = 1;
        for (int i = 1; i <= n; i++)
        {
            result = result * i % m;
        }
        return result;
    }

    static void Main()
    {
        Console.WriteLine(Mod(-3, 7));
        Console.WriteLine(AddMod(12, 9, 7));
        Console.WriteLine(SubMod(9, 12, 7));
        Console.WriteLine(MulMod(12, 9, 7));
        Console.WriteLine(PowMod(3, 5, 7));
        Console.WriteLine(ModInverse(3, 7));
        Console.WriteLine(DivMod(12, 3, 7));
        Console.WriteLine(FactMod(6, 7));
        Console.WriteLine(FactMod(25, MOD));
    }
}

```

**go**

```go
package main

import "fmt"

const MOD int64 = 1000000007

func mod(a, m int64) int64 {
	return ((a % m) + m) % m
}

func addMod(a, b, m int64) int64 {
	return ((a % m) + (b % m)) % m
}

func subMod(a, b, m int64) int64 {
	return ((a % m) - (b % m) + m) % m
}

func mulMod(a, b, m int64) int64 {
	return (a % m) * (b % m) % m
}

func powMod(base, exp, m int64) int64 {
	result := int64(1)
	base %= m
	for exp > 0 {
		if exp%2 == 1 {
			result = result * base % m
		}
		base = base * base % m
		exp /= 2
	}
	return result
}

func modInverse(a, m int64) int64 {
	return powMod(a, m-2, m)
}

func divMod(a, b, m int64) int64 {
	return mulMod(a, modInverse(b, m), m)
}

func factMod(n int, m int64) int64 {
	result := int64(1)
	for i := 1; i <= n; i++ {
		result = result * int64(i) % m
	}
	return result
}

func main() {
	fmt.Println(mod(-3, 7))
	fmt.Println(addMod(12, 9, 7))
	fmt.Println(subMod(9, 12, 7))
	fmt.Println(mulMod(12, 9, 7))
	fmt.Println(powMod(3, 5, 7))
	fmt.Println(modInverse(3, 7))
	fmt.Println(divMod(12, 3, 7))
	fmt.Println(factMod(6, 7))
	fmt.Println(factMod(25, MOD))
}

```

The program prints 4, 0, 4, 3, 5, 5, 4, 6 and 440732388, one per line.

- `mod` adds m after the first `%` so a negative remainder becomes positive. `mod(-3, 7)` prints 4.
- `subMod` adds m before the last `%`. That keeps 9 − 12 from going negative and `subMod(9, 12, 7)` prints 4.
- `mulMod` reduces both inputs first. The product is then below m × m and fits in 64 bits for m = 10⁹ + 7.
- In `powMod` the check `exp % 2 == 1` reads the lowest bit. `exp /= 2` drops it, so the loop runs about log₂(exp) times.
- `modInverse` is one line that returns `powMod(a, m - 2, m)`. It is correct only when m is prime and a is not a multiple of m.
- `factMod` reduces after every multiply. That is the core idea, and it is why `factMod(25, MOD)` prints 440732388 with no overflow.

> **Note:** These helpers expect m ≥ 2. Apart from `mod` they also expect a and b to be non negative. Pass negative inputs through `mod` first.

## 10. Time and Space Complexity

Every helper uses a fixed number of variables. Only the loops in `powMod` and `factMod` depend on the input.

| Operation | Time | Space | Why |
|---|---|---|---|
| mod, addMod, subMod, mulMod | O(1) | O(1) | A few arithmetic steps |
| powMod(base, exp, m) | O(log exp) | O(1) | exp halves every round |
| Naive power | O(exp) | O(1) | One multiply per unit of exp |
| modInverse(a, m) | O(log m) | O(1) | One powMod with exp = m − 2 |
| Inverse by trying every x | O(m) | O(1) | Tests up to m − 1 values |
| factMod(n, m) | O(n) | O(1) | One multiply and one mod per number |

For m = 10⁹ + 7 the fast inverse needs about 30 rounds. Trying every x would need up to 10⁹ tests.

Space is O(1) because we keep only `result`, `base` and `exp`. Big integer arithmetic is different. There the numbers themselves get longer as they grow.

## 11. Common Mistakes

These are the bugs that cost marks most often.

- **Taking mod only at the end.** The value overflows long before the last step. Fix: reduce after every addition and multiplication.
- **Trusting `%` with negatives.** In C++, Java, C# and Go `-3 % 7` is −3. Fix: use `((a % m) + m) % m` and add m in every subtraction.
- **Multiplying in 32 bits.** Two values near 10⁹ give about 10¹⁸. That overflows an `int` before the mod runs. Fix: use a 64 bit type, or cast first in Java with `(long) a * b`.
- **Dividing remainders directly.** (12 mod 7) / (3 mod 7) is not 4. Fix: multiply by the modular inverse.
- **Using Fermat with a modulus that is not prime.** For m = 6 the inverse of 5 is 5, but 5⁴ mod 6 = 1. Fix: use a^(m − 2) only for a prime m. For other m use the extended Euclidean algorithm. The inverse exists only when the greatest common divisor of a and m is 1.
- **Writing the modulus as `1e9 + 7`.** In C++, Java and Python `1e9` is a floating point number. The code then loses precision or does not compile. Fix: write the integer `1000000007`.

## 12. When To Use It

Look for these signals in the problem statement.

- It says **return the answer modulo 10⁹ + 7** or modulo some other number.
- The answer is a count of ways or paths that grows very fast.
- Values move around a cycle, such as clock hours or days of the week. A circular array where index `i` moves to `(i + 1) % n` is another example.
- It asks about remainders or divisibility, such as subarray sums divisible by k.
- It needs division under a prime modulus. A common case is nCr, the number of ways to choose r items from n.

![If the answer is asked modulo m or values wrap around a cycle, reduce after every step. If you also need to divide, multiply by the modular inverse](images/maths-geometry-modular-arithmetic/11-when-to-use-ce429d49.png)

*First check for a modulus or a cycle. Then check whether you need to divide.*

### Classic Problems

- Subarray Sums Divisible by K, LeetCode 974 (prefix sums with the negative mod fix)
- Count Good Numbers, LeetCode 1922 (fast power modulo 10⁹ + 7)
- Super Pow, LeetCode 372 (fast power with modulus 1337)
- Smallest Integer Divisible by K, LeetCode 1015 (keep only the remainder)
- nCr modulo a prime using factorials and inverse factorials

## 13. Key Takeaways

- Modular arithmetic keeps only the remainder after division by m. Every value stays between 0 and m − 1.
- Reduce after every addition, subtraction and multiplication. The final answer does not change and numbers never overflow.
- `%` can return a negative value in C++, Java, C# and Go. Use `((a % m) + m) % m` to fix it.
- 10⁹ + 7 is prime. Sums of two reduced values fit in 32 bits and products fit in 64 bits.
- To divide, multiply by the modular inverse. For a prime m it is a^(m − 2) mod m by Fermat's little theorem.
- Fast exponentiation squares the base and halves the exponent, so a power takes O(log exp) time.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Check if Array Pairs Are Divisible by k](https://leetcode.com/problems/check-if-array-pairs-are-divisible-by-k/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/check-if-array-pairs-are-divisible-by-k.md) |
| 2 | [Water and Jug Problem](https://leetcode.com/problems/water-and-jug-problem/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/water-and-jug-problem.md) |
| 3 | [Sum of Digits in Base K](https://leetcode.com/problems/sum-of-digits-in-base-k/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/sum-of-digits-in-base-k.md) |
