# Fast Exponentiation

*Maths / Geometry › Fast Exponentiation*

> Compute a to the power b in about log b steps using binary exponentiation

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-fast-exponentiation

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-fast-exponentiation-09e93169ba8d659fd4e1.mp4)

[![Video lesson](images/maths-geometry-fast-exponentiation/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-fast-exponentiation-09e93169ba8d659fd4e1.mp4)

## Introduction

**Fast exponentiation** computes a number raised to a big power using very few multiplications. It is also called **binary exponentiation** or **exponentiation by squaring**. In this doc a^b means a multiplied by itself b times, so 3^4 = 3 × 3 × 3 × 3 = 81.

Think of folding a sheet of paper. Each fold doubles the number of layers. After only 10 folds you already have 1024 layers. Fast exponentiation works the same way. It keeps squaring the number, so the power doubles at every step instead of growing by one.

Large powers show up all the time in DSA. Counting problems ask for answers modulo 10^9 + 7. Hashing uses powers of a base. Modular inverses and matrix tricks for recurrences are built on it too. Interviewers like it because the naive O(b) loop turns into **O(log b)** with one clean idea.

By the end you will be able to compute a^b mod m by hand and in code for b as large as 10^18.

![Computing 3^13: the naive way needs 12 multiplications while the fast way uses 3^8 × 3^4 × 3^1 with 7 multiplications. Both give 1594323](images/maths-geometry-fast-exponentiation/01-overview-ff0a18c3.png)

*Both ways give 1594323, but the fast way needs far fewer multiplications.*

## 1. The Problem It Solves

Here is the example we will use through the whole doc. Compute **3^13**. Later we will also want it modulo 1000, and then a^b for a b as big as 10^18.

### The Naive Way

The obvious way starts with 3 and multiplies by 3 again and again. Each multiplication raises the power by exactly one.

![Chain 3^1 = 3, then times 3 gives 3^2 = 9, then 3^3 = 27, then 10 more multiplications reach 3^13 = 1594323](images/maths-geometry-fast-exponentiation/02-naive-f5acec16.png)

*The naive way climbs one power at a time: 12 multiplications for 3^13.*

Going from 3^1 to 3^13 takes 12 multiplications. In general a^b needs b − 1 multiplications, which is **O(b)** time.

### Why the Naive Way Is Slow

For b = 13 that is fine. For b = 10^9 it is a billion multiplications, which takes a few seconds. For b = 10^18 it would take hundreds of years on a normal computer.

There is a second problem. The numbers grow very fast. 3^13 is already 1594323. 3^40 is more than 10^19, which is too big for a signed 64 bit integer. So in practice we also need a **modulus**, a number m that we divide by and keep only the remainder.

| b | Naive multiplications | Fast multiplications (at most) |
|---|---|---|
| 13 | 12 | 8 |
| 10^9 | about 10^9 | 60 |
| 10^18 | about 10^18 | 120 |

## 2. The Core Idea

We do not have to climb one power at a time. If we already know 3^6, then 3^12 is just 3^6 × 3^6. One multiplication jumps from power 6 to power 12.

This gives two simple rules for a^b, plus a place to stop.

- If b is **even**, a^b = (a^(b/2))². Compute the half power once and square it.
- If b is **odd**, a^b = a × a^(b − 1). Now b − 1 is even, so the first rule applies next.
- If b is 0, a^0 = 1. This is where we stop.

![Decision: if b is even then a^b is the square of a^(b/2). If b is odd then a^b is a times a^(b − 1). Either way the exponent halves at least every 2 steps](images/maths-geometry-fast-exponentiation/03-core-idea-994d9e92.png)

*An even exponent is halved by one squaring. An odd one becomes even after one multiplication.*

> 💡 **a^b = (a^(b/2))² when b is even, and a^b = a × a^(b − 1) when b is odd.** Square to halve the exponent instead of multiplying one at a time.

### Why It Works

Both rules come from the basic law of powers: a^x × a^y = a^(x + y). With x = y = b/2 we get the even rule. With x = 1 and y = b − 1 we get the odd rule.

The even rule cuts the exponent in half. The odd rule only subtracts 1, but the result is even, so the very next step halves it. So the exponent halves at least once every 2 steps.

### The Rules on 3^13

Apply the rules from the top. 13 is odd, 12 is even and so on until the exponent reaches 0.

![Chain of rules for 3^13: 3^13 = 3 × 3^12, 3^12 = (3^6)², 3^6 = (3^3)², 3^3 = 3 × 3^2, 3^2 = (3^1)², 3^1 = 3 × 3^0, 3^0 = 1](images/maths-geometry-fast-exponentiation/04-recursion-chain-c1acb8bd.png)

*Blue boxes use the odd rule and white boxes use the even rule.*

Now come back up with the values. 3^0 = 1 and 3^1 = 3. Then 3^2 = 9 and 3^3 = 27. Then 3^6 = 27² = 729 and 3^12 = 729² = 531441. Finally 3^13 = 3 × 531441 = **1594323**.

That took 6 multiplications instead of 12. The gap grows huge as b grows, because the number of steps grows like log b and not like b.

## 3. Reading the Exponent in Binary

The recursive rules work. There is a neater way to see the same idea that leads to a short loop with no recursion. We write the exponent in **binary**, which means base 2.

Every whole number is a sum of distinct powers of 2. Each binary digit, called a **bit**, says whether that power of 2 is in the sum. Bit 0 stands for 1, bit 1 for 2, bit 2 for 4 and bit 3 for 8.

13 in binary is `1101`. Reading from the right, bits 0, 2 and 3 are 1 and bit 1 is 0. So 13 = 8 + 4 + 1.

### Split the Power Along the Bits

Because a^(x + y) = a^x × a^y, the sum 13 = 8 + 4 + 1 turns into a product: 3^13 = 3^8 × 3^4 × 3^1.

![Bits of 13 are 1, 1, 0, 1 for bits 3 to 0. Bits 3, 2 and 0 are used with values 3^8 = 6561, 3^4 = 81 and 3^1 = 3. Bit 1 with 3^2 = 9 is skipped. 3^13 = 6561 × 81 × 3 = 1594323](images/maths-geometry-fast-exponentiation/05-binary-13-93eaac28.png)

*Only the powers whose bit is 1 go into the answer.*

### Squaring Gives Every Needed Power

The powers 3^1, 3^2, 3^4 and 3^8 are easy to get. Each one is the square of the one before it: 3, then 3² = 9, then 9² = 81, then 81² = 6561.

So we walk through the bits from right to left. We keep squaring the base. Whenever the current bit is 1 we multiply that power into the answer. The check is 6561 × 81 × 3 = 1594323, the same as before.

> **Note:** A number b has about log₂ b + 1 bits. 13 has 4 bits and 10^18 has 60 bits. That is why the loop runs so few times.

## 4. How It Works

The loop keeps three variables. `result` holds the product of the powers picked so far and starts at 1. `a` holds the current power of the base: first 3^1, then 3^2, then 3^4 and so on. `b` holds the bits of the exponent that are still left to read.

### Two Bit Tricks

- `b & 1` gives the last bit of b. It is 1 when b is odd and 0 when b is even.
- `b >>= 1` shifts b right by one bit. This drops the last bit and is the same as dividing by 2 and rounding down. So 13 (1101) becomes 6 (110).

### One Round of the Loop

- If the last bit of `b` is 1, multiply `result` by `a`.
- Square `a` so that it holds the power for the next bit.
- Drop the last bit of `b`. When `b` becomes 0 the loop stops and `result` is the answer.

![Flowchart: start with result = 1. While b is greater than 0, if the last bit of b is 1 multiply result by a. Then square a and drop the last bit of b. When b is 0 return result](images/maths-geometry-fast-exponentiation/06-loop-c3bb4266.png)

*Each round reads one bit, squares a and moves to the next bit.*

### Why the Loop Is Correct

One fact stays true before every round: **result × a^b equals the answer we want**. A fact like this that never changes is called an **invariant**.

At the start result = 1 and a^b is the full power, so the fact holds. If b is even, a^b = (a²)^(b/2), and squaring a while halving b keeps the product the same. If b is odd, we first move one factor of a into result. The rest is even and works the same way.

When b reaches 0, a^0 = 1. So result alone is the answer.

## 5. Step by Step Example

Let us run the loop on 3^13. We start with `result = 1`, `a = 3` and `b = 13`, which is 1101 in binary.

### Round 1

The last bit of 13 is 1, so `result` = 1 × 3 = 3. Then `a` = 3 × 3 = 9 and `b` becomes 6, which is 110.

![Bits 1, 1, 0, 1 of 13. Bit 0 is current and equals 1. result = 1 × 3 = 3, a = 9 and b = 6](images/maths-geometry-fast-exponentiation/07-round-1-4409ad44.png)

*Round 1: bit 0 is 1, so 3^1 goes into result.*

### Round 2

The last bit of 6 is 0, so `result` stays 3. Then `a` = 9 × 9 = 81 and `b` becomes 3, which is 11.

![Bit 1 is current and equals 0. result stays 3, a = 81 and b = 3](images/maths-geometry-fast-exponentiation/08-round-2-85f0b529.png)

*Round 2: bit 1 is 0, so 3^2 = 9 is skipped.*

### Round 3

The last bit of 3 is 1, so `result` = 3 × 81 = 243. Then `a` = 81 × 81 = 6561 and `b` becomes 1.

![Bit 2 is current and equals 1. result = 3 × 81 = 243, a = 6561 and b = 1](images/maths-geometry-fast-exponentiation/09-round-3-086411f1.png)

*Round 3: bit 2 is 1, so 3^4 = 81 goes into result.*

### Round 4

The last bit of 1 is 1, so `result` = 243 × 6561 = 1594323. Then `a` = 6561 × 6561 = 43046721 and `b` becomes 0, so the loop stops.

![Bit 3 is current and equals 1. result = 243 × 6561 = 1594323 and b = 0, so the loop stops](images/maths-geometry-fast-exponentiation/10-round-4-e1285a49.png)

*Round 4: bit 3 is 1, so 3^8 = 6561 goes in and the answer is 1594323.*

| Round | b (binary) | Last bit | result | a after squaring |
|---|---|---|---|---|
| start | 13 (1101) | none | 1 | 3 |
| 1 | 13 (1101) | 1 | 1 × 3 = 3 | 9 |
| 2 | 6 (110) | 0 | 3 | 81 |
| 3 | 3 (11) | 1 | 3 × 81 = 243 | 6561 |
| 4 | 1 (1) | 1 | 243 × 6561 = 1594323 | 43046721 |

The answer is **3^13 = 1594323**, the same as the naive way. The invariant also checks out. After round 1, result × a^b = 3 × 9^6 = 3 × 3^12 = 3^13.

We did 4 rounds. They used 4 squarings and 3 multiplications into result, so 7 multiplications in total. The very last squaring is never used, but it costs only one step.

## 6. Working Under a Modulus

Real problems almost always ask for a^b **mod m**, the remainder after dividing by m. The power itself is far too big to store. 2^(10^18) has about 3 × 10^17 digits, far too many to store.

The trick is that we can take the remainder after every multiplication. The final answer does not change because of this rule:

> 💡 **(x × y) mod m = ((x mod m) × (y mod m)) mod m.** Reduce after every multiplication and the numbers never grow past m.

Let us redo 3^13 mod 1000 with this rule. Rounds 1 and 2 are the same as before. In round 3, `a` = 6561 becomes 6561 mod 1000 = 561.

| Round | Last bit | result | a after squaring and mod |
|---|---|---|---|
| start | none | 1 | 3 |
| 1 | 1 | 1 × 3 = 3 | 9 |
| 2 | 0 | 3 | 81 |
| 3 | 1 | 3 × 81 = 243 | 6561 mod 1000 = 561 |
| 4 | 1 | 243 × 561 = 136323 → 323 | 561² = 314721 → 721 |

![Without mod until the end, 243 × 6561 = 1594323 and mod 1000 gives 323. With mod after every step, 243 × 561 = 136323 and mod 1000 also gives 323](images/maths-geometry-fast-exponentiation/11-modulus-34a0785c.png)

*Reducing early gives the same remainder, 323, with much smaller numbers.*

Both paths end at **323**, and 1594323 mod 1000 is indeed 323. Reducing early only kept the numbers small.

### Why 64 Bit Is Enough

After every reduction `a` and `result` are below m. So any product is below m². With the common m = 10^9 + 7, m² is about 10^18. That fits in a signed 64 bit integer, whose limit is about 9.2 × 10^18.

> **Note:** If m can be larger than about 3 × 10^9, then m² no longer fits in 64 bits. Use a 128 bit type such as `__int128` in C++ or BigInteger in Java for the multiplication.

## 7. Code Implementation

`power(a, b, mod)` returns a^b mod `mod` with the loop from sections 4 and 6. `powerRecursive(a, b, mod)` returns the same value using the two rules from section 2. Both expect b ≥ 0 and mod ≥ 1.

C# uses PascalCase names `Power` and `PowerRecursive`. Python uses the snake_case name `power_recursive`.

**cpp**

```cpp
#include <iostream>
using namespace std;

long long power(long long a, long long b, long long mod) {
    long long result = 1 % mod;
    a = (a % mod + mod) % mod;
    while (b > 0) {
        if (b & 1) {
            result = result * a % mod;
        }
        a = a * a % mod;
        b >>= 1;
    }
    return result;
}

long long powerRecursive(long long a, long long b, long long mod) {
    if (b == 0) {
        return 1 % mod;
    }
    a = (a % mod + mod) % mod;
    if (b & 1) {
        return a * powerRecursive(a, b - 1, mod) % mod;
    }
    long long half = powerRecursive(a, b / 2, mod);
    return half * half % mod;
}

int main() {
    const long long MOD = 1000000007;
    cout << power(3, 13, MOD) << endl;
    cout << power(3, 13, 1000) << endl;
    cout << powerRecursive(3, 13, 1000) << endl;
    cout << power(2, 1000000000000000000LL, MOD) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static long power(long a, long b, long mod) {
        long result = 1 % mod;
        a = (a % mod + mod) % mod;
        while (b > 0) {
            if ((b & 1) == 1) {
                result = result * a % mod;
            }
            a = a * a % mod;
            b >>= 1;
        }
        return result;
    }

    static long powerRecursive(long a, long b, long mod) {
        if (b == 0) {
            return 1 % mod;
        }
        a = (a % mod + mod) % mod;
        if ((b & 1) == 1) {
            return a * powerRecursive(a, b - 1, mod) % mod;
        }
        long half = powerRecursive(a, b / 2, mod);
        return half * half % mod;
    }

    public static void main(String[] args) {
        final long MOD = 1000000007L;
        System.out.println(power(3, 13, MOD));
        System.out.println(power(3, 13, 1000));
        System.out.println(powerRecursive(3, 13, 1000));
        System.out.println(power(2, 1000000000000000000L, MOD));
    }
}

```

**python**

```python
def power(a, b, mod):
    result = 1 % mod
    a = (a % mod + mod) % mod
    while b > 0:
        if b & 1:
            result = result * a % mod
        a = a * a % mod
        b >>= 1
    return result


def power_recursive(a, b, mod):
    if b == 0:
        return 1 % mod
    a = (a % mod + mod) % mod
    if b & 1:
        return a * power_recursive(a, b - 1, mod) % mod
    half = power_recursive(a, b // 2, mod)
    return half * half % mod


if __name__ == "__main__":
    MOD = 1000000007
    print(power(3, 13, MOD))
    print(power(3, 13, 1000))
    print(power_recursive(3, 13, 1000))
    print(power(2, 1000000000000000000, MOD))

```

**csharp**

```csharp
using System;

class Program
{
    static long Power(long a, long b, long mod)
    {
        long result = 1 % mod;
        a = (a % mod + mod) % mod;
        while (b > 0)
        {
            if ((b & 1) == 1)
            {
                result = result * a % mod;
            }
            a = a * a % mod;
            b >>= 1;
        }
        return result;
    }

    static long PowerRecursive(long a, long b, long mod)
    {
        if (b == 0)
        {
            return 1 % mod;
        }
        a = (a % mod + mod) % mod;
        if ((b & 1) == 1)
        {
            return a * PowerRecursive(a, b - 1, mod) % mod;
        }
        long half = PowerRecursive(a, b / 2, mod);
        return half * half % mod;
    }

    static void Main()
    {
        const long MOD = 1000000007;
        Console.WriteLine(Power(3, 13, MOD));
        Console.WriteLine(Power(3, 13, 1000));
        Console.WriteLine(PowerRecursive(3, 13, 1000));
        Console.WriteLine(Power(2, 1000000000000000000L, MOD));
    }
}

```

**go**

```go
package main

import "fmt"

func power(a, b, mod int64) int64 {
	result := 1 % mod
	a = (a%mod + mod) % mod
	for b > 0 {
		if b&1 == 1 {
			result = result * a % mod
		}
		a = a * a % mod
		b >>= 1
	}
	return result
}

func powerRecursive(a, b, mod int64) int64 {
	if b == 0 {
		return 1 % mod
	}
	a = (a%mod + mod) % mod
	if b&1 == 1 {
		return a * powerRecursive(a, b-1, mod) % mod
	}
	half := powerRecursive(a, b/2, mod)
	return half * half % mod
}

func main() {
	const MOD int64 = 1000000007
	fmt.Println(power(3, 13, MOD))
	fmt.Println(power(3, 13, 1000))
	fmt.Println(powerRecursive(3, 13, 1000))
	fmt.Println(power(2, 1000000000000000000, MOD))
}

```

- `result = 1 % mod` starts the product at 1. Writing `1 % mod` makes the answer 0 when mod is 1, because every number is 0 mod 1.
- `a = (a % mod + mod) % mod` brings the base into the range 0 to mod − 1. Adding mod fixes a negative base. In C++ and Java −2 % 7 is −2 and not 5, and C# and Go behave the same.
- `if (b & 1)` checks the last bit. When it is 1 the current power goes into `result`.
- `a = a * a % mod` squares the base for the next bit, and `b >>= 1` drops the bit we just used.
- In `powerRecursive` an odd b uses a × a^(b − 1). An even b computes `half` once and returns `half * half`.
- In `main`, power(3, 13, 10^9 + 7) prints 1594323 and power(3, 13, 1000) prints 323, matching both dry runs. powerRecursive(3, 13, 1000) also prints 323. power(2, 10^18, 10^9 + 7) prints 719476260 after only 60 rounds.

## 8. Variations

The same square and halve loop solves several related tasks. Only what you multiply or what you do at the end changes.

### Negative Exponents

For a real number x and a negative n, x^n = 1 / x^(−n). Compute the positive power with the loop and then divide 1 by it. This is the LeetCode problem Pow(x, n).

Store n in a 64 bit variable before you negate it. In a 32 bit int the value −2147483648 has no positive partner, so −n overflows.

### Modular Inverse With Fermat

The **modular inverse** of a modulo m is the number y with a × y mod m = 1. It lets you divide under a modulus. When m is prime and a is not a multiple of m, Fermat's little theorem gives y = a^(m − 2) mod m.

For example, the inverse of 3 modulo 7 is 3^5 mod 7 = 243 mod 7 = 5. Check: 3 × 5 = 15, and 15 mod 7 = 1. This is how nCr mod 10^9 + 7 is computed with factorials.

### Matrix Exponentiation

The loop never needs the base to be a number. It only needs a multiply that is associative, so a matrix works too. Take the 2 × 2 matrix with rows (1 1) and (1 0). Its n th power holds the Fibonacci numbers F(n + 1), F(n) and F(n − 1). So F(n) is found in O(log n) steps even for n = 10^18.

> **Note:** Python has this built in. `pow(a, b, mod)` runs the same fast loop, and `pow(a, -1, mod)` gives the modular inverse in Python 3.8 and later.

## 9. Time and Space Complexity

The loop runs once per bit of b, and b has about log₂ b + 1 bits. Each round does at most 2 multiplications.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive loop | O(b) | O(1) | b − 1 multiplications |
| Fast power, loop | O(log b) | O(1) | One round per bit, at most 2 multiplications each |
| Fast power, recursive | O(log b) | O(log b) | Up to about 2 log₂ b calls wait on the stack |
| Matrix power (k × k) | O(k³ log b) | O(k²) | Each matrix multiply costs O(k³) |

For b = 10^18 the loop runs 60 rounds and does at most 120 multiplications. The naive loop would need about 10^18.

The loop version uses O(1) extra space. It keeps only `result`, `a` and `b`. The recursive version needs one stack frame per call. An odd exponent takes one extra call before it is halved, so the depth is at most about 2 log₂ b.

## 10. Common Mistakes

These are the bugs beginners hit most often with fast exponentiation.

- **Computing the half power twice.** Writing `power(a, b / 2) * power(a, b / 2)` makes two calls per level, so the work becomes O(b) again. Fix: compute `half` once and return `half * half`.
- **Overflow in a × a.** Using a 32 bit int or skipping `% mod` after a multiply lets the product overflow silently. Fix: use 64 bit integers and reduce after every multiplication.
- **Not reducing the base first.** If a = 10^18 then a × a overflows even with a small mod. A negative a gives a negative remainder in C++, Java, C# and Go. Fix: start with `a = (a % mod + mod) % mod`.
- **Returning 1 when mod is 1.** Any number mod 1 is 0, but `result = 1` returns 1 when b is 0. Fix: start with `result = 1 % mod`.
- **Using the floating point pow from the maths library.** A double keeps only about 15 to 17 correct digits, so big powers come out wrong and you cannot take a modulus. Fix: use the integer loop.
- **Negating a 32 bit negative exponent.** For n = −2147483648, −n overflows. Fix: copy n into a 64 bit variable before you negate it.

## 11. When To Use It

Look for these signals in the problem statement.

- The exponent is huge, like 10^9 or 10^18, so a simple loop is too slow.
- The answer must be printed **modulo** a number such as 10^9 + 7.
- You need to divide under a prime modulus. That means a modular inverse a^(m − 2) mod m.
- A sequence follows a fixed linear rule such as F(n) = F(n − 1) + F(n − 2) and n is huge. That calls for matrix exponentiation.

![Decision: if the exponent is huge, use matrix fast power when the thing you multiply is a matrix and number fast power with a modulus otherwise. If it is small a simple loop is enough](images/maths-geometry-fast-exponentiation/12-when-to-use-94bca2d0.png)

*First check the size of the exponent, then check what you multiply.*

### Classic Problems

- Pow(x, n), LeetCode 50 (fast power with a negative exponent)
- Super Pow, LeetCode 372 (a huge exponent given as an array of digits)
- Count Good Numbers, LeetCode 1922 (5^x × 4^y mod 10^9 + 7)
- nCr mod a prime using factorials and Fermat inverses
- N th Fibonacci number for n up to 10^18 (matrix exponentiation)

## 12. Key Takeaways

- Fast exponentiation computes a^b in O(log b) multiplications instead of the O(b) of the naive loop.
- The two rules: a^b = (a^(b/2))² when b is even, and a^b = a × a^(b − 1) when b is odd.
- In the loop version, read b bit by bit. Square `a` every round and multiply it into `result` only when the bit is 1.
- 3^13 = 3^8 × 3^4 × 3^1 = 1594323, because 13 is 1101 in binary.
- Under a modulus, reduce after every multiplication. With m = 10^9 + 7 every product fits in 64 bits.
- Start with `result = 1 % mod` and a reduced base, and never compute the half power twice.
- The same loop powers matrices for fast recurrences and gives modular inverses through a^(m − 2) mod m.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Pow(x, n)](https://leetcode.com/problems/powx-n/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/powx-n.md) |
| 2 | [Super Pow](https://leetcode.com/problems/super-pow/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/super-pow.md) |
| 3 | [Count Good Numbers](https://leetcode.com/problems/count-good-numbers/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/count-good-numbers.md) |
