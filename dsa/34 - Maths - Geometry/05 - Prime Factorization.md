# Prime Factorization

*Maths / Geometry › Prime Factorization*

> Break a number into its prime building blocks, quickly and for many queries

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-prime-factorization

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-prime-factorization-99239cbd411a3cd709ac.mp4)

[![Video lesson](images/maths-geometry-prime-factorization/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-prime-factorization-99239cbd411a3cd709ac.mp4)

## Introduction

**Prime factorization** means writing a number as a product of prime numbers. For example, 60 = 2 × 2 × 3 × 5. A **prime** is a whole number greater than 1 whose only divisors are 1 and itself, like 2, 3, 5 and 7.

Think of LEGO bricks. Every model is built from a few basic bricks. Primes are the basic bricks of whole numbers. Break any number apart far enough and only primes are left.

Many maths questions in interviews and contests become easy once you know these bricks. Counting divisors and finding the GCD or LCM all start here. So does checking whether a number is a perfect square.

By the end of this doc you will be able to factorize one big number in O(√n) and many numbers in O(log n) each.

![A factor tree that splits 60 into 2 and 30, then 30 into 2 and 15, then 15 into 3 and 5.](images/maths-geometry-prime-factorization/01-overview-84aae359.png)

*The factor tree of 60 ends in the primes 2, 2, 3 and 5.*

## 1. The Problem It Solves

Given a whole number `n`, list its prime factors from smallest to largest. For `n = 60` the answer is 2, 2, 3, 5. For `n = 97` the answer is just 97, because 97 is itself prime.

Repeated primes are shorter to write with a power: 60 = 2² × 3 × 5. The small raised number is called the **exponent**. It says how many times that prime appears.

Every whole number greater than 1 has exactly one prime factorization, apart from the order of the factors. This fact is called the **fundamental theorem of arithmetic**. Whichever way you split 60, you always end with two 2s, one 3 and one 5.

### The Naive Way

The first idea is to try every number d = 2, 3, 4 and so on. Whenever d divides n, record d and divide n by it. Keep going until n becomes 1.

This always gives the right answer. The trouble is how far d may have to go.

### Why the Naive Way Is Slow

Take n = 97. No number from 2 to 96 divides it. The loop only ends when d reaches 97 itself, after 96 tries.

![For n = 97 the naive way tries 2 to 97 while the square root way tries only 2 to 9.](images/maths-geometry-prime-factorization/02-naive-55c78abf.png)

*The naive way needs 96 tries for 97. Stopping at √97 needs only 8.*

In the worst case n is prime and the naive loop runs about n times. That is **O(n)**. For n = 1,000,000,007 that means about a billion divisions for a single number.

## 2. The Core Idea

Divisors come in pairs. If d divides n then n / d also divides n, because d × (n / d) = n.

Look at the pairs of 60: 2 × 30, 3 × 20, 4 × 15, 5 × 12 and 6 × 10. In every pair one side is at most √60 ≈ 7.7. Both sides cannot be bigger than √n. Their product would then be bigger than n.

![The divisor pairs of 60 with the smaller side of each pair at most 7.](images/maths-geometry-prime-factorization/03-divisor-pairs-b5ffab2b.png)

*Every divisor pair of 60 has one side that is 7 or smaller.*

So if n has any divisor other than 1 and itself, it has one that is at most √n. If no number up to √n divides n, then n must be prime.

> 💡 **Try divisors only while i × i ≤ n. Whatever is left above 1 at the end is a prime factor.**

### Divide Each Factor Out Fully

The second part of the idea is to divide a factor out completely before moving on. When 2 divides 60 we divide by 2 again and again until it no longer divides.

![60 divided by 2 gives 30, divided by 2 gives 15, divided by 3 gives the prime 5.](images/maths-geometry-prime-factorization/04-divide-out-2c5e3dc8.png)

*60 shrinks to 30 and then 15. Dividing by 3 leaves the prime 5.*

This helps in two ways. First, n gets smaller and so the limit √n drops quickly.

Second, every number we record is prime. A **composite** number such as 4, 6 or 9 is a product of smaller primes. By the time `i` reaches it, those smaller primes are already gone from n. So a composite `i` never divides n and only primes get recorded.

## 3. How Trial Division Works

This method is called **trial division**. We keep two variables. `n` is the part of the number not yet factored. `i` is the divisor we are trying now.

- Start with `i = 2`.
- While `i × i ≤ n`, check `n % i == 0`. If it is true, record `i` and divide `n` by it. Repeat until it is false.
- Then increase `i` by 1 and check the loop condition again.
- When the loop ends and `n > 1`, that leftover `n` is a prime factor. Record it.

![A flow chart of trial division with the checks i × i ≤ n, n % i == 0 and n > 1.](images/maths-geometry-prime-factorization/05-algorithm-d8dca1a8.png)

*Divide out i while it divides, then try the next i.*

The loop compares i × i with the current n, not the original number. n shrinks as factors come out, so the loop can stop early.

### Why the Leftover Is Prime

The loop ends when i × i > n. Every prime smaller than `i` has already been divided out of n.

If the leftover were composite, it would have a prime factor no bigger than its square root. That prime would be smaller than `i`. But all such primes are gone. So the leftover can only be 1 or a prime.

This also means a number has at most one prime factor bigger than its square root. In 60 that factor is 5.

> **Note:** Write the check as `i * i <= n` and not `i <= sqrt(n)`. `sqrt` works with decimals and can be off by one for big numbers. Multiplying whole numbers stays exact.

## 4. Step by Step Example

Let us factorize `n = 60` by hand. We start with `i = 2` and an empty list of factors.

### Divide Out the 2s

2 × 2 = 4 and 4 ≤ 60, so we try 2. 60 % 2 = 0, so record 2 and n becomes 30.

30 % 2 = 0 again, so record 2 and n becomes 15. 15 % 2 = 1, so 2 is done and i moves to 3.

![With i = 2 the number 60 is divided twice and becomes 15.](images/maths-geometry-prime-factorization/06-try-2-466e17f1.png)

*i = 2 divides twice. n drops from 60 to 15.*

### Divide Out the 3

3 × 3 = 9 and 9 ≤ 15, so we try 3. 15 % 3 = 0, so record 3 and n becomes 5.

5 % 3 = 2, so 3 is done and i moves to 4.

![With i = 3 the number 15 is divided once and becomes 5.](images/maths-geometry-prime-factorization/07-try-3-9988786c.png)

*i = 3 divides once. n drops from 15 to 5.*

### The Loop Stops

4 × 4 = 16 and 16 > 5, so the loop stops. We never even try 4.

n is now 5. It is greater than 1, so 5 is a prime factor and we record it.

![At i = 4 the check 16 > 5 ends the loop and the leftover 5 is recorded.](images/maths-geometry-prime-factorization/08-stop-02795ea2.png)

*The loop ends at i = 4 and the leftover 5 is the last factor.*

| Step | i | Check | Action | n after | factors |
|---|---|---|---|---|---|
| 1 | 2 | 60 % 2 = 0 | record 2 | 30 | 2 |
| 2 | 2 | 30 % 2 = 0 | record 2 | 15 | 2, 2 |
| 3 | 2 | 15 % 2 = 1 | move to i = 3 | 15 | 2, 2 |
| 4 | 3 | 15 % 3 = 0 | record 3 | 5 | 2, 2, 3 |
| 5 | 3 | 5 % 3 = 2 | move to i = 4 | 5 | 2, 2, 3 |
| 6 | 4 | 16 > 5 | loop ends, record leftover 5 | 5 | 2, 2, 3, 5 |

The answer is **60 = 2 × 2 × 3 × 5 = 2² × 3 × 5**. We tried only i = 2 and i = 3 instead of every number up to 60.

Try 84 the same way. 2 divides twice and leaves 21. 3 divides once and leaves 7. At i = 4 we have 16 > 7, so 7 is the leftover prime and 84 = 2² × 3 × 7.

## 5. Smallest Prime Factor Sieve

Trial division costs up to O(√n) for each number. Now imagine 100,000 queries, each one asking to factorize a number up to 1,000,000. That is up to 1,000 tries per query and 100 million tries in total.

The **smallest prime factor** of a number, written **spf**, is the smallest prime that divides it. For example, spf[12] = 2 and spf[15] = 3. spf[7] = 7 because 7 is prime.

If we know spf for every number in advance, factorizing becomes a short chain of lookups.

### Build the Table Once

We fill an array `spf` for every number up to a `limit`. This is a small change to the **Sieve of Eratosthenes**, the classic method that crosses out the multiples of each prime.

- Start with `spf[x] = x` for every x. For now each number is its own smallest factor.
- Go through i = 2, 3, 4 and so on while `i × i ≤ limit`. If `spf[i] == i` then nothing smaller divides i, so i is prime.
- For a prime i, visit its multiples j = i × i, i × i + i and so on. If `spf[j] == j` then no smaller prime has claimed j yet, so set `spf[j] = i`.

We start at i × i because a smaller multiple like 2 × i also has a smaller prime factor. That smaller prime has already set it.

Take `limit = 20`. The pass for i = 2 sets every even number from 4 to 20 to 2. The pass for i = 3 visits 9, 12, 15 and 18.

![In the pass for i = 3 the cells 9 and 15 are set to 3 while 12 and 18 keep 2.](images/maths-geometry-prime-factorization/09-spf-mark-3-e171ecb9.png)

*In the pass for 3, cells 9 and 15 get 3. Cells 12 and 18 keep 2.*

i = 4 is skipped because spf[4] = 2 ≠ 4. Then i = 5 gives 25 > 20, so building stops. Here is the finished table.

| Numbers | spf |
|---|---|
| 2, 4, 6, 8, 10, 12, 14, 16, 18, 20 | 2 |
| 3, 9, 15 | 3 |
| 5 | 5 |
| 7 | 7 |
| 11, 13, 17, 19 | the number itself |

### Answer a Query

To factorize n, record spf[n] and divide n by it. Repeat until n becomes 1.

Take n = 18. spf[18] = 2, so record 2 and n becomes 9. spf[9] = 3, so record 3 and n becomes 3. spf[3] = 3, so record 3 and n becomes 1. The factors are 2, 3, 3.

![18 divided by spf 2 gives 9, by spf 3 gives 3, by spf 3 gives 1.](images/maths-geometry-prime-factorization/10-spf-query-430b0279.png)

*Each step divides by the smallest prime factor until n is 1.*

Every division at least halves n, since the smallest prime is 2. So a query takes at most log₂ n steps. For n up to 1,000,000 that is at most 19 steps.

> 💡 **Build the spf table once in O(N log log N). After that each number factorizes in O(log n).**

> **Note:** The table needs one int per number. For a limit of 10⁷ that is about 40 MB, so the sieve suits limits up to about 10⁷. For bigger single numbers use trial division.

## 6. Code Implementation

`factorize` returns the prime factors of one number by trial division. `buildSpf` builds the smallest prime factor table up to `limit`. `factorizeWithSpf` uses that table to factorize any n ≤ limit. `main` runs the examples from this doc and prints the factors.

C# uses PascalCase names and Python uses snake_case names. Trial division keeps n in a 64 bit type, so it also works for numbers like 10¹². Go uses `int`, which is 64 bit on modern machines.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

vector<long long> factorize(long long n) {
    vector<long long> factors;
    for (long long i = 2; i * i <= n; i++) {
        while (n % i == 0) {
            factors.push_back(i);
            n /= i;
        }
    }
    if (n > 1) factors.push_back(n);
    return factors;
}

vector<int> buildSpf(int limit) {
    vector<int> spf(limit + 1);
    for (int i = 0; i <= limit; i++) spf[i] = i;
    for (int i = 2; (long long)i * i <= limit; i++) {
        if (spf[i] == i) {
            for (int j = i * i; j <= limit; j += i) {
                if (spf[j] == j) spf[j] = i;
            }
        }
    }
    return spf;
}

vector<int> factorizeWithSpf(int n, const vector<int>& spf) {
    vector<int> factors;
    while (n > 1) {
        factors.push_back(spf[n]);
        n /= spf[n];
    }
    return factors;
}

template <typename T>
void show(long long n, const vector<T>& factors) {
    cout << n << ":";
    for (T f : factors) cout << " " << f;
    cout << "\n";
}

int main() {
    show(60, factorize(60));
    show(84, factorize(84));
    show(97, factorize(97));
    vector<int> spf = buildSpf(100);
    show(18, factorizeWithSpf(18, spf));
    show(60, factorizeWithSpf(60, spf));
    return 0;
}

```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static List<Long> factorize(long n) {
        List<Long> factors = new ArrayList<>();
        for (long i = 2; i * i <= n; i++) {
            while (n % i == 0) {
                factors.add(i);
                n /= i;
            }
        }
        if (n > 1) factors.add(n);
        return factors;
    }

    static int[] buildSpf(int limit) {
        int[] spf = new int[limit + 1];
        for (int i = 0; i <= limit; i++) spf[i] = i;
        for (int i = 2; (long) i * i <= limit; i++) {
            if (spf[i] == i) {
                for (int j = i * i; j <= limit; j += i) {
                    if (spf[j] == j) spf[j] = i;
                }
            }
        }
        return spf;
    }

    static List<Integer> factorizeWithSpf(int n, int[] spf) {
        List<Integer> factors = new ArrayList<>();
        while (n > 1) {
            factors.add(spf[n]);
            n /= spf[n];
        }
        return factors;
    }

    static void show(long n, List<? extends Number> factors) {
        StringBuilder sb = new StringBuilder();
        sb.append(n).append(":");
        for (Number f : factors) sb.append(" ").append(f);
        System.out.println(sb);
    }

    public static void main(String[] args) {
        show(60, factorize(60));
        show(84, factorize(84));
        show(97, factorize(97));
        int[] spf = buildSpf(100);
        show(18, factorizeWithSpf(18, spf));
        show(60, factorizeWithSpf(60, spf));
    }
}

```

**python**

```python
def factorize(n):
    factors = []
    i = 2
    while i * i <= n:
        while n % i == 0:
            factors.append(i)
            n //= i
        i += 1
    if n > 1:
        factors.append(n)
    return factors


def build_spf(limit):
    spf = list(range(limit + 1))
    i = 2
    while i * i <= limit:
        if spf[i] == i:
            for j in range(i * i, limit + 1, i):
                if spf[j] == j:
                    spf[j] = i
        i += 1
    return spf


def factorize_with_spf(n, spf):
    factors = []
    while n > 1:
        factors.append(spf[n])
        n //= spf[n]
    return factors


def show(n, factors):
    print(str(n) + ":", " ".join(str(f) for f in factors))


if __name__ == "__main__":
    show(60, factorize(60))
    show(84, factorize(84))
    show(97, factorize(97))
    spf = build_spf(100)
    show(18, factorize_with_spf(18, spf))
    show(60, factorize_with_spf(60, spf))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static List<long> Factorize(long n)
    {
        var factors = new List<long>();
        for (long i = 2; i * i <= n; i++)
        {
            while (n % i == 0)
            {
                factors.Add(i);
                n /= i;
            }
        }
        if (n > 1) factors.Add(n);
        return factors;
    }

    static int[] BuildSpf(int limit)
    {
        int[] spf = new int[limit + 1];
        for (int i = 0; i <= limit; i++) spf[i] = i;
        for (int i = 2; (long)i * i <= limit; i++)
        {
            if (spf[i] == i)
            {
                for (int j = i * i; j <= limit; j += i)
                {
                    if (spf[j] == j) spf[j] = i;
                }
            }
        }
        return spf;
    }

    static List<int> FactorizeWithSpf(int n, int[] spf)
    {
        var factors = new List<int>();
        while (n > 1)
        {
            factors.Add(spf[n]);
            n /= spf[n];
        }
        return factors;
    }

    static void Show<T>(long n, List<T> factors)
    {
        Console.WriteLine(n + ": " + string.Join(" ", factors));
    }

    static void Main()
    {
        Show(60, Factorize(60));
        Show(84, Factorize(84));
        Show(97, Factorize(97));
        int[] spf = BuildSpf(100);
        Show(18, FactorizeWithSpf(18, spf));
        Show(60, FactorizeWithSpf(60, spf));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

func factorize(n int) []int {
	factors := []int{}
	for i := 2; i*i <= n; i++ {
		for n%i == 0 {
			factors = append(factors, i)
			n /= i
		}
	}
	if n > 1 {
		factors = append(factors, n)
	}
	return factors
}

func buildSpf(limit int) []int {
	spf := make([]int, limit+1)
	for i := 0; i <= limit; i++ {
		spf[i] = i
	}
	for i := 2; i*i <= limit; i++ {
		if spf[i] == i {
			for j := i * i; j <= limit; j += i {
				if spf[j] == j {
					spf[j] = i
				}
			}
		}
	}
	return spf
}

func factorizeWithSpf(n int, spf []int) []int {
	factors := []int{}
	for n > 1 {
		factors = append(factors, spf[n])
		n /= spf[n]
	}
	return factors
}

func show(n int, factors []int) {
	parts := make([]string, len(factors))
	for k, f := range factors {
		parts[k] = fmt.Sprint(f)
	}
	fmt.Printf("%d: %s\n", n, strings.Join(parts, " "))
}

func main() {
	show(60, factorize(60))
	show(84, factorize(84))
	show(97, factorize(97))
	spf := buildSpf(100)
	show(18, factorizeWithSpf(18, spf))
	show(60, factorizeWithSpf(60, spf))
}

```

- In `factorize` the outer loop runs while `i * i <= n`. n shrinks inside the loop, so the bound shrinks too.
- The inner `while` divides i out completely. That is why only primes are ever recorded.
- The final `if (n > 1)` catches the one prime factor bigger than √n. For 60 that is 5 and for 97 it is 97 itself.
- In `buildSpf` the check `spf[j] == j` keeps the first prime that reaches j. Primes are visited in increasing order, so that is the smallest one.
- `factorizeWithSpf` divides by `spf[n]` until n is 1. It works only for n ≤ limit.
- The program prints `60: 2 2 3 5`, `84: 2 2 3 7`, `97: 97`, `18: 2 3 3` and `60: 2 2 3 5`. These match the dry runs.

## 7. Using the Prime Factors

Once a number is written as primes with exponents, several common questions turn into short formulas. We use 60 = 2² × 3 × 5 for each one.

### Count the Divisors

A divisor of 60 picks a power of each prime. For 2 it can take 2⁰, 2¹ or 2². That is 3 choices. For 3 and for 5 there are 2 choices each.

So 60 has 3 × 2 × 2 = **12** divisors. In general, add 1 to every exponent and multiply the results.

![60 = 2² × 3 × 5 gives 3, 2 and 2 choices of power, and 3 × 2 × 2 = 12 divisors.](images/maths-geometry-prime-factorization/11-divisor-count-780d1489.png)

*Each exponent plus 1 gives the choices. Multiply them to count divisors.*

Check by listing them: 1, 2, 3, 4, 5, 6, 10, 12, 15, 20, 30, 60. That is 12 divisors.

### Sum of the Divisors

For each prime add up all its allowed powers. Then multiply those sums. For 60 that is (1 + 2 + 4) × (1 + 3) × (1 + 5) = 7 × 4 × 6 = **168**. Adding the 12 divisors above also gives 168.

### GCD and LCM

Factorize both numbers. The **GCD** (greatest common divisor) takes the smaller exponent of each prime. The **LCM** (least common multiple) takes the bigger one.

| Prime | Exponent in 60 | Exponent in 84 | GCD takes | LCM takes |
|---|---|---|---|---|
| 2 | 2 | 2 | 2 | 2 |
| 3 | 1 | 1 | 1 | 1 |
| 5 | 1 | 0 | 0 | 1 |
| 7 | 0 | 1 | 0 | 1 |

So GCD = 2² × 3 = **12** and LCM = 2² × 3 × 5 × 7 = **420**. Check: 12 × 420 = 5040 and 60 × 84 = 5040.

### Perfect Squares

A number is a perfect square when every exponent is even. 36 = 2² × 3² is a square. 60 = 2² × 3 × 5 is not, because 3 and 5 have exponent 1.

> **Note:** For the GCD of just two numbers, Euclid's algorithm is faster and needs no factors. Factorize when you need several facts about the same number.

## 8. Time and Space Complexity

Here n is the number we factorize and N is the limit of the spf table.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive, try up to n | O(n) | O(log n) | A prime n needs about n tries |
| Trial division | O(√n) | O(log n) | i stops once i × i > n |
| Build spf table | O(N log log N) | O(N) | Same work as the Sieve of Eratosthenes |
| Query with spf | O(log n) | O(log n) | Each step at least halves n |

The worst case for trial division is a prime n. Then the loop runs all the way to √n. When n has small factors it shrinks fast and the loop ends much sooner. For 2⁴⁰ only i = 2 is ever tried.

The O(log n) space is for the list of factors. A number n has at most log₂ n prime factors counted with repeats, because each one is at least 2.

log log N grows very slowly. For N = 10⁶ building the table takes only a few million steps. Each query after that is almost free.

## 9. Common Mistakes

These are the slips beginners make most often with prime factorization.

- **Forgetting the leftover prime.** Without the final `if (n > 1)`, 60 gives 2, 2, 3 and loses the 5. Fix: after the loop, record n if it is still greater than 1.
- **Using if instead of while.** An `if` divides by each i only once. Then 60 gives 2, 3, 10 and 10 is not prime. Fix: divide each factor out fully in a `while` loop.
- **Overflow in i × i.** With a 32 bit int, i × i can overflow when n is close to 2³¹. Fix: use a 64 bit type for i, or write the check as `i <= n / i`.
- **Using sqrt with decimals.** `i <= sqrt(n)` can be off by one for big n because of rounding. Fix: compare `i * i <= n` with whole numbers.
- **Querying past the sieve limit.** `spf[n]` for n > limit reads outside the array. Fix: build the table up to the biggest number in the input, or use trial division for bigger values.
- **Treating 1 as a prime.** 1 has no prime factors, so the answer for n = 1 is an empty list. Fix: start i at 2 and never record 1.

## 10. When To Use It

Look for these signals in the problem statement.

- It asks about the **divisors** of a number, such as how many there are or their sum.
- It asks for the **GCD or LCM** of several numbers, or for numbers that share a prime.
- It asks whether a number is a **perfect square** or a power of one prime.
- It gives **many numbers up to about 10⁷** and asks something about the primes of each one. That points to the spf sieve.

![A decision chart that picks the spf sieve for many numbers and trial division otherwise.](images/maths-geometry-prime-factorization/12-when-to-use-f5a7d63e.png)

*Use trial division for a few numbers and the sieve for many.*

### Classic Problems

- Count the divisors of n from its exponents
- Ugly Number, LeetCode 263 (only the primes 2, 3 and 5 are allowed)
- 2 Keys Keyboard, LeetCode 650 (the answer is the sum of the prime factors)
- Distinct Prime Factors of Product of Array, LeetCode 2521
- Largest Component Size by Common Factor, LeetCode 952 (spf sieve with union find)

## 11. Key Takeaways

- Every whole number greater than 1 is a product of primes in exactly one way, apart from order.
- Trial division tries i = 2, 3, 4 and so on while i × i ≤ n. It divides each factor out fully.
- Whatever is left above 1 after the loop is the one prime factor bigger than √n.
- Trial division takes O(√n) time for one number. A prime n is the worst case.
- For many queries build a smallest prime factor table once. Then each number factorizes in O(log n).
- The exponents give the divisor count and the divisor sum. Comparing exponents of two numbers gives the GCD and LCM.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Ugly Number II](https://leetcode.com/problems/ugly-number-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/ugly-number-ii.md) |
| 2 | [Super Ugly Number](https://leetcode.com/problems/super-ugly-number/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/super-ugly-number.md) |
| 3 | [Count Ways to Make Array With Product](https://leetcode.com/problems/count-ways-to-make-array-with-product/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/count-ways-to-make-array-with-product.md) |
