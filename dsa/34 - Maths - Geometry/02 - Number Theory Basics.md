# Number Theory Basics

*Maths / Geometry › Number Theory Basics*

> The core ideas of divisibility, factors, parity, and primes that power maths problems

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-number-theory-basics

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-number-theory-basics-75aea2b6ee861569b02f.mp4)

[![Video lesson](images/maths-geometry-number-theory-basics/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-number-theory-basics-75aea2b6ee861569b02f.mp4)

## Introduction

**Number theory** is the study of integers and how they relate to each other. An **integer** is a number with no fractional part, such as −2, 0, 7 and 100. Fractions and decimals are not part of it.

Think of sharing 12 laddoos among 4 friends. Each friend gets 3 and nothing is left over.

Try the same with 14 laddoos and 2 are left over. That leftover is exactly what number theory cares about.

Many coding problems quietly reduce to a few basic ideas. These are divisibility, factors and primes, plus even and odd numbers. Interviewers love them because the fast answer needs one small insight.

The harder maths topics such as GCD, the sieve and modular arithmetic all stand on these basics.

By the end of this doc you will be able to test divisibility, count the divisors of a number and check if it is prime in O(√n) time.

![The number 36 seen four ways. 36 % 4 = 0, it has 9 divisors, it is even and it is composite](images/maths-geometry-number-theory-basics/01-overview-53a718f5.png)

*One number and the four basic questions we ask about it.*

## 1. The Problem It Solves

Here is the problem we will use through the whole doc. Given `n = 36`, find **how many divisors it has**.

A **divisor** of n is a number that divides n with nothing left over. For example 4 is a divisor of 36 because 36 = 4 × 9. The word **factor** means the same thing.

### The Naive Way

The first idea is to try every number d from 1 to n. If n divided by d leaves no remainder, then d is a divisor and we count it.

| d | Divides 36? | Count so far |
|---|---|---|
| 1, 2, 3, 4 | yes | 4 |
| 5 | no | 4 |
| 6 | yes | 5 |
| 7, 8 | no | 5 |
| 9 | yes | 6 |
| 10, 11 | no | 6 |
| 12 | yes | 7 |
| 13 to 17 | no | 7 |
| 18 | yes | 8 |
| 19 to 35 | no | 8 |
| 36 | yes | **9** |

So 36 has **9 divisors**: 1, 2, 3, 4, 6, 9, 12, 18 and 36. It works, but we made 36 checks to find them.

![Trying every d from 1 to 36 takes 36 checks and finds 9 divisors. For n = 10¹² the same idea needs 10¹² checks](images/maths-geometry-number-theory-basics/02-naive-e0c1ca5f.png)

*The naive way makes one check for every number up to n.*

### Why the Naive Way Is Slow

The naive way makes n checks, so it runs in **O(n)** time. That is fine for 36. It is not fine when n is 10¹², which is a normal limit in contests.

A computer does roughly 10⁸ simple steps in one second. So 10¹² checks would take hours. We need a way to skip most of those numbers.

## 2. The Core Idea

Divisors always come in **pairs**. If d divides n, then n / d also divides n. For 36 the pairs are 1 × 36, 2 × 18, 3 × 12, 4 × 9 and 6 × 6.

Look at the left side of every pair. It is never bigger than 6.

And 6 is the **square root** of 36, written √36. The square root of n is the number that gives n when multiplied by itself. For 36 it is 6 because 6 × 6 = 36.

![The small factors 1, 2, 3, 4 and 6 each paired with 36, 18, 12, 9 and 6. The pair 6 and 6 is the same number twice](images/maths-geometry-number-theory-basics/03-factor-pairs-5085bc94.png)

*Every divisor pair has its small side at or below √36 = 6.*

So we only loop i from 1 while i × i ≤ n. Each time i divides n we get two divisors at once: i and n / i.

The only exception is when i × i = n. Then i and n / i are the same number, so we count it once.

> 💡 **Divisors come in pairs i and n / i, and the smaller one is always ≤ √n.** Loop only while i × i ≤ n.

Why is the small side always ≤ √n? Suppose both numbers of a pair were bigger than 6. Their product would then be bigger than 6 × 6 = 36. But the product must be exactly 36. So at least one of them is 6 or less.

![If both factors were bigger than 6 the product would be bigger than 36, so one factor is always at most 6](images/maths-geometry-number-theory-basics/04-why-sqrt-9a9cf327.png)

*Two numbers above √n always multiply to more than n.*

For n = 10¹² the loop now stops at √n = 10⁶. That is a million checks instead of a million million. The time drops from O(n) to **O(√n)**.

## 3. Divisibility and the Modulo Operator

We say **a divides b** when b splits into equal groups of size a with nothing left over. Maths writes this as a | b. For example 4 | 12 because 12 is exactly 3 groups of 4.

When you divide b by a, the number of whole groups is the **quotient**. The amount left over is the **remainder**. Dividing 14 by 4 gives quotient 3 and remainder 2, because 14 = 4 × 3 + 2.

### The Modulo Operator

In code the **modulo operator** `%` gives the remainder. So `14 % 4` is 2 and `12 % 4` is 0. Integer division `b / a` gives the quotient, and in Python you write it as `b // a`.

This turns every divisibility question into one check. The number a divides b exactly when `b % a == 0`.

![Decision on b % a == 0. Yes means a divides b as in 12 % 4 = 0. No means a does not divide b as in 14 % 4 = 2](images/maths-geometry-number-theory-basics/05-modulo-f0ee0d7b.png)

*A zero remainder means a divides b.*

| b | a | b % a | Does a divide b? |
|---|---|---|---|
| 12 | 4 | 0 | yes |
| 14 | 4 | 2 | no |
| 36 | 4 | 0 | yes |
| 37 | 6 | 1 | no |

> 💡 **a divides b exactly when b % a == 0.** This one check is the workhorse of number theory.

> **Note:** Never compute `b % 0`. Division by zero crashes the program in most languages. Every number a ≠ 0 divides 0, because 0 % a is 0.

## 4. Factors and Multiples

A **factor** of n is a number that divides n exactly. A **multiple** of n is what you get when you multiply n by a whole number. They are two views of the same fact.

Take 3 × 4 = 12. Here 3 and 4 are factors of 12. At the same time 12 is a multiple of 3 and also a multiple of 4.

![From 3 × 4 = 12 we get that 3 and 4 are factors of 12 and that 12 is a multiple of 3 and of 4](images/maths-geometry-number-theory-basics/06-factors-multiples-ee7c8e9f.png)

*If a is a factor of b, then b is a multiple of a.*

| Idea | Example for 12 | How many |
|---|---|---|
| Factors of 12 | 1, 2, 3, 4, 6, 12 | Few. All are ≤ 12 |
| Multiples of 3 | 3, 6, 9, 12, 15, ... | Endless. They keep growing |

### Factor Pairs

Factors of n come in pairs that multiply to n. For 12 the pairs are 1 × 12, 2 × 6 and 3 × 4. For 36 they are 1 × 36, 2 × 18, 3 × 12, 4 × 9 and 6 × 6.

A number has an **odd** count of divisors only when it is a **perfect square**. A perfect square is a number like 36 that equals some whole number times itself. Its middle pair 6 × 6 gives only one divisor. That is why 36 has 9 divisors while 12 has 6.

## 5. Even and Odd Numbers

**Parity** means whether a number is even or odd. A number is **even** when 2 divides it, so `n % 2 == 0`. Otherwise it is **odd**.

So 36 is even because 36 % 2 = 0. And 37 is odd because 37 % 2 = 1.

### Parity of a Sum

Even numbers never change the parity of a sum. Each odd number flips it. So a sum is odd exactly when it contains an odd count of odd numbers.

Take 3 + 5 + 8. It has two odd numbers, 3 and 5. Two is an even count, so the sum is even. Check it: 3 + 5 + 8 = 16, which is even.

![The numbers 3 and 5 are odd and 8 is even. With 2 odd numbers the sum 3 + 5 + 8 = 16 is even](images/maths-geometry-number-theory-basics/07-parity-sum-a8f7790f.png)

*Count the odd numbers. An even count gives an even sum.*

| Operation | Result |
|---|---|
| even + even | even |
| odd + odd | even |
| even + odd | odd |
| even × anything | even |
| odd × odd | odd |

Many puzzles have a one line answer once you look at parity. If each move changes a total by exactly 1, the parity flips on every move. So after an odd number of moves the parity is always different.

> **Note:** In C++, Java, C# and Go the remainder keeps the sign of the left number. So `-7 % 2` is −1, not 1. Test odd numbers with `n % 2 != 0`, which works for negative numbers too.

## 6. Prime and Composite Numbers

A **prime** is a whole number greater than 1 whose only divisors are 1 and itself. The first primes are 2, 3, 5, 7, 11 and 13.

A **composite** number is greater than 1 and has at least one more divisor. Examples are 4, 6, 9 and 36.

- A prime has exactly two divisors.
- A composite has more than two divisors.
- 1 has only one divisor, so it is neither prime nor composite.
- 2 is the only even prime. Every other even number has 2 as an extra divisor.

### Primes Build Every Number

Every integer greater than 1 can be written as a product of primes. This product is unique if you ignore the order. Splitting 36 gives 36 = 2 × 2 × 3 × 3.

![Factor tree of 36. 36 splits into 4 and 9, 4 splits into 2 and 2, 9 splits into 3 and 3](images/maths-geometry-number-theory-basics/08-prime-factor-tree-12cb2ecb.png)

*Keep splitting until only primes are left.*

### Checking If a Number Is Prime

A number n is prime when no i from 2 up to √n divides it. The pair idea tells us why. If n had a divisor d bigger than √n, its partner n / d would be smaller than √n. We would already have found that partner.

Check `n = 37`. We have 6 × 6 = 36 ≤ 37 but 7 × 7 = 49 > 37, so we test i from 2 to 6.

| i | i × i ≤ 37? | 37 % i | Result |
|---|---|---|---|
| 2 | 4, yes | 1 | keep going |
| 3 | 9, yes | 1 | keep going |
| 4 | 16, yes | 1 | keep going |
| 5 | 25, yes | 2 | keep going |
| 6 | 36, yes | 1 | keep going |
| 7 | 49, no | not checked | stop. 37 is **prime** |

![Remainders of 37 divided by 2, 3, 4, 5 and 6 are 1, 1, 1, 2 and 1. None is 0, so 37 is prime](images/maths-geometry-number-theory-basics/09-is-prime-37-eb44da7a.png)

*Only 5 checks are needed to prove that 37 is prime.*

Now check `n = 36`. At i = 2 we get 36 % 2 = 0. We stop at once and say 36 is **not prime**.

## 7. Step by Step Example

Let us count the divisors of `n = 36` with the pair idea. We keep one variable. `count` is the number of divisors found so far and it starts at 0.

At each step we check if i × i ≤ 36. If yes and 36 % i is 0, we found the pair i and 36 / i. We add 2, or only 1 when both numbers are the same.

### The First Four Pairs

At i = 1 the pair is 1 and 36, so `count = 2`. At i = 2 the pair is 2 and 18, so `count = 4`. At i = 3 the pair is 3 and 12, so `count = 6`. At i = 4 the pair is 4 and 9, so `count = 8`.

### A Miss and the Square Root

At i = 5 we get 36 % 5 = 1. That is not 0, so 5 is not a divisor and `count` stays 8.

At i = 6 we get 36 % 6 = 0 and 36 / 6 = 6. Both sides of the pair are the same number. So we add only 1 and `count = 9`.

### Stop at Seven

At i = 7 we get 7 × 7 = 49, which is bigger than 36. The loop stops here. Any divisor above 6 was already counted as the big side of a pair.

![i = 1 to 4 each find a pair and add 2. i = 5 finds no divisor. i = 6 finds 6 × 6 and adds 1. count is 9 and the loop stops at i = 7](images/maths-geometry-number-theory-basics/10-dry-run-fa5147d9.png)

*Six checks find all 9 divisors of 36.*

| Step | i | i × i ≤ 36? | 36 % i | Divisors found | count |
|---|---|---|---|---|---|
| 1 | 1 | 1, yes | 0 | 1 and 36 | 2 |
| 2 | 2 | 4, yes | 0 | 2 and 18 | 4 |
| 3 | 3 | 9, yes | 0 | 3 and 12 | 6 |
| 4 | 4 | 16, yes | 0 | 4 and 9 | 8 |
| 5 | 5 | 25, yes | 1 | none | 8 |
| 6 | 6 | 36, yes | 0 | 6 only | 9 |
| 7 | 7 | 49, no | not checked | stop | **9** |

The answer is **9**, the same as the naive way. This time the loop body ran only 6 times instead of 36.

## 8. Code Implementation

`countDivisors` returns how many divisors n has, using the pair idea. `isPrime` returns true when n is prime. The `main` function prints two remainders and runs both examples from the dry runs.

C# uses PascalCase names. Python uses snake_case names and writes the quotient as `n // i`, because `/` gives a decimal there.

**cpp**

```cpp
#include <iostream>
using namespace std;

int countDivisors(int n) {
    int count = 0;
    for (int i = 1; (long long)i * i <= n; i++) {
        if (n % i == 0) {
            count += (i == n / i) ? 1 : 2;
        }
    }
    return count;
}

bool isPrime(int n) {
    if (n < 2) {
        return false;
    }
    for (int i = 2; (long long)i * i <= n; i++) {
        if (n % i == 0) {
            return false;
        }
    }
    return true;
}

int main() {
    cout << "36 % 4 = " << 36 % 4 << endl;
    cout << "14 % 4 = " << 14 % 4 << endl;
    cout << "divisors of 36 = " << countDivisors(36) << endl;
    cout << "37 is prime: " << (isPrime(37) ? "true" : "false") << endl;
    cout << "36 is prime: " << (isPrime(36) ? "true" : "false") << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static int countDivisors(int n) {
        int count = 0;
        for (int i = 1; (long) i * i <= n; i++) {
            if (n % i == 0) {
                count += (i == n / i) ? 1 : 2;
            }
        }
        return count;
    }

    static boolean isPrime(int n) {
        if (n < 2) {
            return false;
        }
        for (int i = 2; (long) i * i <= n; i++) {
            if (n % i == 0) {
                return false;
            }
        }
        return true;
    }

    public static void main(String[] args) {
        System.out.println("36 % 4 = " + (36 % 4));
        System.out.println("14 % 4 = " + (14 % 4));
        System.out.println("divisors of 36 = " + countDivisors(36));
        System.out.println("37 is prime: " + isPrime(37));
        System.out.println("36 is prime: " + isPrime(36));
    }
}
```

**python**

```python
def count_divisors(n):
    count = 0
    i = 1
    while i * i <= n:
        if n % i == 0:
            count += 1 if i == n // i else 2
        i += 1
    return count


def is_prime(n):
    if n < 2:
        return False
    i = 2
    while i * i <= n:
        if n % i == 0:
            return False
        i += 1
    return True


if __name__ == "__main__":
    print("36 % 4 =", 36 % 4)
    print("14 % 4 =", 14 % 4)
    print("divisors of 36 =", count_divisors(36))
    print("37 is prime:", "true" if is_prime(37) else "false")
    print("36 is prime:", "true" if is_prime(36) else "false")
```

**csharp**

```csharp
using System;

public class Program
{
    static int CountDivisors(int n)
    {
        int count = 0;
        for (int i = 1; (long)i * i <= n; i++)
        {
            if (n % i == 0)
            {
                count += (i == n / i) ? 1 : 2;
            }
        }
        return count;
    }

    static bool IsPrime(int n)
    {
        if (n < 2)
        {
            return false;
        }
        for (int i = 2; (long)i * i <= n; i++)
        {
            if (n % i == 0)
            {
                return false;
            }
        }
        return true;
    }

    static void Main()
    {
        Console.WriteLine("36 % 4 = " + (36 % 4));
        Console.WriteLine("14 % 4 = " + (14 % 4));
        Console.WriteLine("divisors of 36 = " + CountDivisors(36));
        Console.WriteLine("37 is prime: " + (IsPrime(37) ? "true" : "false"));
        Console.WriteLine("36 is prime: " + (IsPrime(36) ? "true" : "false"));
    }
}
```

**go**

```go
package main

import "fmt"

func countDivisors(n int) int {
	count := 0
	for i := 1; i*i <= n; i++ {
		if n%i == 0 {
			if i == n/i {
				count += 1
			} else {
				count += 2
			}
		}
	}
	return count
}

func isPrime(n int) bool {
	if n < 2 {
		return false
	}
	for i := 2; i*i <= n; i++ {
		if n%i == 0 {
			return false
		}
	}
	return true
}

func main() {
	fmt.Println("36 % 4 =", 36%4)
	fmt.Println("14 % 4 =", 14%4)
	fmt.Println("divisors of 36 =", countDivisors(36))
	fmt.Println("37 is prime:", isPrime(37))
	fmt.Println("36 is prime:", isPrime(36))
}
```

- The loop condition is `i * i <= n` and not `i <= n`. This one change makes the code O(√n).
- In C++, Java and C# the product `i * i` is computed as a 64 bit number. For n close to 2³¹ the 32 bit product would overflow. In Go an int is 64 bits on modern machines and Python integers never overflow.
- The functions take an int, which holds values up to about 2 × 10⁹. For bigger n such as 10¹² use a 64 bit type like `long long` or `long`.
- `n % i == 0` means i divides n. Then `n / i` is its partner in the pair.
- When `i == n / i` the pair is one number like 6 × 6, so we add 1. Otherwise we add 2.
- `isPrime` returns false for any n below 2, so 0 and 1 are never called prime. It returns false at the first divisor it finds.
- The output is 36 % 4 = 0 and 14 % 4 = 2, then 9 divisors of 36. Last it prints true for 37 and false for 36. These match the dry runs.

## 9. Time and Space Complexity

Each check is one modulo operation, which takes O(1) time. So the cost is the number of times the loop runs.

| Operation | Time | Space | Why |
|---|---|---|---|
| Divisibility or parity test | O(1) | O(1) | One % operation |
| Count divisors, naive | O(n) | O(1) | Tries every d from 1 to n |
| Count divisors, pairs | O(√n) | O(1) | i stops once i × i > n |
| Prime check | O(√n) | O(1) | Tests i from 2 to √n at most |

The pair loop runs about √n times. For n = 10¹² that is 10⁶ steps, which finishes in a few milliseconds.

The prime check can stop early. For an even n it stops at i = 2. The worst case is a prime n, where every i up to √n is tested.

Space is O(1) because we only keep `i` and `count`. If you need to store all the divisors in a list, that list adds space for the divisors.

## 10. Common Mistakes

These are the slips beginners make most often with these basics.

- **Counting the square root twice.** For 36 the pair 6 × 6 is one divisor, not two. Fix: add 1 when `i == n / i` and add 2 otherwise.
- **Overflow in i * i.** With 32 bit ints the product can pass 2³¹ − 1 and turn negative. Fix: compute it as a 64 bit number or write the test as `i <= n / i`.
- **Calling 1 a prime.** 1 has only one divisor. Fix: return false for every n below 2 before the loop.
- **Testing odd with n % 2 == 1.** In C++, Java, C# and Go `-7 % 2` is −1, so the test fails for negative odd numbers. Fix: use `n % 2 != 0`.
- **Using a floating point square root as the limit.** `sqrt(n)` can round to a value just below the true root for big n. Then the loop misses the last divisor. Fix: keep the test in integers with `i * i <= n`.
- **Taking a remainder by zero.** `b % 0` crashes the program. Fix: check that the divisor is not 0 first.

## 11. When To Use It

Look for these signals in the problem statement.

- It asks if one number **divides** another or talks about a **remainder**.
- It asks for the **count** or **sum of divisors** of a number.
- It asks whether a number is **prime**.
- It mentions **even and odd** counts or a total that flips with every move.
- n can be as large as 10⁹ or 10¹². Then an O(n) loop is too slow and an O(√n) loop is the expected answer.

![Decision chart. If the problem is about divisors or remainders and needs all divisors or a prime test, loop while i × i ≤ n. Otherwise one % check is enough](images/maths-geometry-number-theory-basics/11-when-to-use-be148921.png)

*First check if the problem is about divisors. Then pick a loop or a single check.*

### Classic Problems

- Count the Digits That Divide a Number, LeetCode 2520 (divisibility with %)
- Perfect Number, LeetCode 507 (sum of divisors in O(√n))
- Three Divisors, LeetCode 1952 (count divisors)
- Four Divisors, LeetCode 1390 (divisor pairs)
- Ugly Number, LeetCode 263 (prime factors 2, 3 and 5)

## 12. Key Takeaways

- Number theory studies integers. Most questions come down to a remainder, and `b % a == 0` means a divides b.
- Factors and multiples are two views of one fact. If a is a factor of b, then b is a multiple of a.
- Divisors come in pairs i and n / i, and the smaller one is always ≤ √n. So loop only while i × i ≤ n and count each pair once.
- A perfect square has an odd number of divisors because its middle pair is one number. 36 has 9.
- Parity is `n % 2`. A sum is odd only when it has an odd count of odd numbers.
- A prime is greater than 1 and has exactly two divisors. 1 is not prime and 2 is the only even prime.
- Counting divisors and checking a prime both take O(√n) time and O(1) space instead of O(n).

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Divisor Game](https://leetcode.com/problems/divisor-game/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/divisor-game.md) |
| 2 | [Nim Game](https://leetcode.com/problems/nim-game/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/nim-game.md) |
| 3 | [Bulb Switcher](https://leetcode.com/problems/bulb-switcher/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/bulb-switcher.md) |
