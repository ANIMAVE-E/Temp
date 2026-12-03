# Primes & Sieve of Eratosthenes

*Maths / Geometry › Primes & Sieve of Eratosthenes*

> Test a single number for primality, and find all primes up to n with the sieve

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-primes-sieve

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-primes-sieve-203777338aeb335efb66.mp4)

[![Video lesson](images/maths-geometry-primes-sieve/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-primes-sieve-203777338aeb335efb66.mp4)

## Introduction

A **prime number** is a whole number greater than 1 that only 1 and the number itself can divide exactly. The first few primes are 2, 3, 5, 7, 11 and 13.

Think of a chalni in the kitchen. You pour in rice and shake it. The dust and broken bits fall through the holes and the clean grains stay on top. The **Sieve of Eratosthenes** does the same with numbers. It shakes out every number that has a smaller prime factor, and only the primes stay.

Primes come up often in interviews and contests. Some questions ask if one number is prime. Others ask you to count primes below n or to answer many prime queries quickly. A slow prime check inside a loop is a common reason for a time limit error.

By the end of this doc you will be able to test one number in O(√n) and find every prime up to n with the sieve.

![Two prime questions. Checking one number uses trial division up to the square root of n. Finding all primes up to n uses the Sieve of Eratosthenes](images/maths-geometry-primes-sieve/01-overview-04d20d41.png)

*One number needs trial division. All primes up to n need the sieve.*

## 1. The Problem It Solves

There are two questions. Is a given number n prime? And which numbers from 2 to n are prime?

A number d **divides** n when `n % d == 0`, which means the remainder is 0. Such a d is called a **divisor** or **factor** of n.

A number greater than 1 that is not prime is **composite**. It has a divisor other than 1 and itself. For example 91 = 7 × 13 is composite.

Remember two special cases. 1 is neither prime nor composite. 2 is the only even prime, because every other even number has 2 as a divisor.

### The Naive Way

The direct idea follows the definition. Try every i from 2 to n − 1. If any of them divides n, then n is not prime.

For n = 97 that means 95 divisions. None of them divides 97, so 97 is prime. We got the right answer but did a lot of work for it.

![The naive check of 97 tries every i from 2 to 96, which is 95 divisions, and finds no divisor](images/maths-geometry-primes-sieve/02-naive-2d6994ae.png)

*The naive way tries all 95 values from 2 to 96 before it can say 97 is prime.*

### Why the Naive Way Is Slow

One check costs up to n − 2 divisions. That is **O(n)** for a single number.

To list all primes up to n we repeat that check for every number. In the worst case this is about n × n work, written **O(n²)**. For n = one million that is far too slow.

We need two ideas. The first stops each check early. The second shares work between numbers.

## 2. The Core Idea

Divisors come in pairs. If d divides n then n / d also divides n, because d × (n / d) = n.

Look at 36. Its pairs are 1 × 36, 2 × 18, 3 × 12, 4 × 9 and 6 × 6. As the left factor grows, the right factor shrinks. The two meet at √36 = 6.

![Divisor pairs of 36: 1 × 36, 2 × 18, 3 × 12 and 4 × 9 have the smaller factor below 6, and 6 × 6 meets at the square root](images/maths-geometry-primes-sieve/03-divisor-pairs-dcc9db66.png)

*Every divisor pair of 36 has one factor that is at most √36 = 6.*

In every pair at least one factor is ≤ √n. If both factors were bigger than √n, their product would be bigger than √n × √n = n. That cannot happen.

So if n has any divisor other than 1 and n, it has one that is ≤ √n. If we try every number from 2 to √n and none divides n, there is nothing left to find.

> 💡 **If no number from 2 to √n divides n, then n is prime.** Stop the search as soon as i × i > n.

### Sharing Work Between Numbers

For many numbers we flip the question. We do not ask each number who divides it. Instead each prime walks over its own multiples and marks them as not prime.

A **multiple** of p is p × k for a whole number k. For p = 2 the multiples bigger than 2 are 4, 6, 8 and so on. Each of them has p as a divisor, so none of them can be prime.

A number that no smaller prime ever marks has no smaller prime divisor. So it must be prime. This is the idea behind the sieve.

## 3. Checking a Single Number

Testing divisors one by one is called **trial division**. Using the core idea, we try `i` from 2 and keep going only while `i * i <= n`.

We write the test as `i * i <= n` and not `i <= sqrt(n)`. Multiplying whole numbers is exact. A floating point square root can be slightly off for large n.

### Test 29

Try i = 2, 3, 4 and 5. The remainders of 29 are 1, 2, 1 and 4. None of them is 0.

The next value is i = 6. But 6 × 6 = 36 is bigger than 29, so we stop. Only 4 divisions tell us that **29 is prime**.

![Trial division of 29: i = 2, 3, 4 and 5 leave remainders 1, 2, 1 and 4. i = 6 is not checked because 36 is bigger than 29, so 29 is prime](images/maths-geometry-primes-sieve/04-trial-29-0c0046a7.png)

*No divisor up to 5 and 6 × 6 > 29, so 29 is prime.*

### Test 91

Now try 91. For i = 2 to 6 the remainders are 1, 1, 3, 1 and 1. At i = 7 the remainder is 0 because 91 = 7 × 13.

We return false at once, so **91 is not prime**. Note that 7 × 7 = 49 ≤ 91. So 7 was inside the range we check.

![Trial division of 91: i = 2 to 6 leave non zero remainders and i = 7 leaves remainder 0, so 91 = 7 × 13 is not prime](images/maths-geometry-primes-sieve/05-trial-91-7e74c6c7.png)

*At i = 7 the remainder is 0, so 91 = 7 × 13 is not prime.*

| Number | Values of i tried | Why it stops | Result |
|---|---|---|---|
| 29 | 2, 3, 4, 5 | 6 × 6 = 36 > 29 | prime |
| 91 | 2, 3, 4, 5, 6, 7 | 91 % 7 = 0 | not prime |
| 97 | 2 to 9 | 10 × 10 = 100 > 97 | prime |

For 97 the naive way needed 95 divisions. Trial division needs only 8, because it stops after i = 9.

> **Note:** Numbers below 2 are never prime. The function returns false for 0, 1 and negative numbers before the loop starts.

## 4. The Sieve of Eratosthenes

Trial division is fine for one number. When you need every prime up to n, the **Sieve of Eratosthenes** is much faster. It is named after a Greek mathematician who lived over two thousand years ago.

We keep a boolean array `prime` of size n + 1. Index k stands for the number k. `prime[k]` stays true while k is still thought to be prime.

### The Steps

- Set every entry to true. Then set `prime[0]` and `prime[1]` to false, because 0 and 1 are not prime.
- Start with p = 2. If `prime[p]` is still true, then p is prime.
- Cross out the multiples of p by setting them to false. Start at p × p and jump by p each time.
- Move to p + 1 and repeat while p × p ≤ n.
- Every k with `prime[k]` still true at the end is prime.

![Sieve loop that starts at p = 2. While p × p ≤ n it checks if p is still marked prime and crosses p × p, p × p + p and so on. Then it moves to p + 1. When p × p > n every number still marked is prime](images/maths-geometry-primes-sieve/06-sieve-loop-4ea12168.png)

*The sieve loop runs while p × p ≤ n and crosses multiples only for primes.*

Why is p prime when `prime[p]` is still true? If p had a smaller divisor, it would also have a smaller prime divisor q. When we handled q we crossed out p. So a number that is still true when we reach it has no smaller prime factor.

### Why Start at p × p

Take p = 5. Its smaller multiples are 10, 15 and 20. Each one is 5 times a number below 5, so it also has a prime factor smaller than 5.

10 and 20 were crossed by 2. 15 was crossed by 3. The first multiple that no smaller prime touched is 5 × 5 = 25, so the inner loop starts there.

![Multiples of 5: 10 and 20 were crossed by 2, 15 was crossed by 3, and 25 = 5 × 5 is the first new one](images/maths-geometry-primes-sieve/07-start-at-square-46091c8c.png)

*Smaller multiples of 5 are already crossed, so p = 5 starts at 25.*

### Why Stop at the Square Root

Any composite k ≤ n has a prime factor that is ≤ √k, and √k ≤ √n. That prime has already crossed k out. So once p × p > n no new number can be crossed, and we stop.

> 💡 **For each p with p × p ≤ n that is still marked prime, cross out p × p, p × p + p and so on up to n.** What is left is prime.

## 5. Step by Step Example

Let us run the sieve with `n = 30`. In the pictures a blue box is a confirmed prime and red means crossed in this round. Grey means crossed earlier and white means not crossed yet.

The dashed box is 1, which is never prime. Since √30 is about 5.48, p only goes through 2, 3, 4 and 5.

### Cross Out Multiples of 2

`prime[2]` is true, so 2 is prime. Start at 2 × 2 = 4 and step by 2. That crosses 4, 6, 8 and every even number up to 30, which is 14 numbers.

![Grid of 1 to 30 after p = 2. 2 is a prime and all 14 even numbers from 4 to 30 are crossed in red](images/maths-geometry-primes-sieve/08-after-2-4a86249e.png)

*p = 2 crosses the 14 even numbers from 4 to 30.*

### Cross Out Multiples of 3

`prime[3]` is still true, so 3 is prime. Start at 3 × 3 = 9 and step by 3: 9, 12, 15, 18, 21, 24, 27, 30.

12, 18, 24 and 30 were already crossed by 2. Setting them to false again changes nothing. The 4 new ones are 9, 15, 21 and 27.

![Grid of 1 to 30 after p = 3. 2 and 3 are primes, even numbers are crossed earlier, and 9, 15, 21 and 27 are newly crossed](images/maths-geometry-primes-sieve/09-after-3-fb6f263c.png)

*p = 3 starts at 9 and adds 4 new crossings: 9, 15, 21 and 27.*

### Skip 4

`prime[4]` is false because 2 crossed it. Every multiple of 4 is also a multiple of 2, so there is nothing new to cross. We skip it.

### Cross Out Multiples of 5

`prime[5]` is true, so 5 is prime. Start at 5 × 5 = 25 and step by 5. That visits 25 and 30, and only 25 is new.

![Grid of 1 to 30 after p = 5. 2, 3 and 5 are primes and 25 is the only new crossing](images/maths-geometry-primes-sieve/10-after-5-00ea527e.png)

*p = 5 starts at 25. Only 25 is new because 30 was already crossed.*

### Stop at 6

The next value is p = 6, but 6 × 6 = 36 is bigger than 30. The loop ends. Every number still marked true is prime.

![Final grid of 1 to 30. The primes 2, 3, 5, 7, 11, 13, 17, 19, 23 and 29 are blue and every other number from 4 to 30 is crossed](images/maths-geometry-primes-sieve/11-final-f25c4d5b.png)

*The sieve stops at p = 6 and leaves 10 primes up to 30.*

| p | prime[p] | Cells visited | New crossed | Total crossed |
|---|---|---|---|---|
| 2 | true | 4, 6, 8 up to 30 | 14 | 14 |
| 3 | true | 9, 12, 15 up to 30 | 4 | 18 |
| 4 | false | skipped | 0 | 18 |
| 5 | true | 25, 30 | 1 | 19 |
| 6 | stop, 36 > 30 | none | 0 | 19 |

The numbers from 2 to 30 are 29 numbers. 19 of them were crossed, so 29 − 19 = **10 primes** remain: 2, 3, 5, 7, 11, 13, 17, 19, 23 and 29.

The sieve never used 7, 11 or 13 as p, yet they are marked correctly. No prime up to 5 divides them, and that is enough because √30 is less than 6.

## 6. Code Implementation

`isPrime` uses trial division and returns true when n is prime. `sieve` returns a boolean array in which `prime[k]` is true exactly when k is prime, for every k from 0 to n. The `main` function tests 29 and 91 and prints the primes up to 30.

C# uses PascalCase names and Python uses `is_prime`. The loop counters in C++, Java and C# are 64 bit. So `i * i` cannot overflow when n is close to the largest int.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

bool isPrime(int n) {
    if (n < 2) {
        return false;
    }
    for (long long i = 2; i * i <= n; i++) {
        if (n % i == 0) {
            return false;
        }
    }
    return true;
}

vector<bool> sieve(int n) {
    vector<bool> prime(n + 1, true);
    prime[0] = false;
    if (n >= 1) {
        prime[1] = false;
    }
    for (long long i = 2; i * i <= n; i++) {
        if (prime[i]) {
            for (long long j = i * i; j <= n; j += i) {
                prime[j] = false;
            }
        }
    }
    return prime;
}

int main() {
    cout << "isPrime(29) = " << (isPrime(29) ? "true" : "false") << endl;
    cout << "isPrime(91) = " << (isPrime(91) ? "true" : "false") << endl;
    int n = 30;
    vector<bool> prime = sieve(n);
    cout << "Primes up to " << n << ":";
    for (int k = 2; k <= n; k++) {
        if (prime[k]) {
            cout << " " << k;
        }
    }
    cout << endl;
    return 0;
}

```

**java**

```java
import java.util.Arrays;

public class Main {
    static boolean isPrime(int n) {
        if (n < 2) {
            return false;
        }
        for (long i = 2; i * i <= n; i++) {
            if (n % i == 0) {
                return false;
            }
        }
        return true;
    }

    static boolean[] sieve(int n) {
        boolean[] prime = new boolean[n + 1];
        Arrays.fill(prime, true);
        prime[0] = false;
        if (n >= 1) {
            prime[1] = false;
        }
        for (long i = 2; i * i <= n; i++) {
            if (prime[(int) i]) {
                for (long j = i * i; j <= n; j += i) {
                    prime[(int) j] = false;
                }
            }
        }
        return prime;
    }

    public static void main(String[] args) {
        System.out.println("isPrime(29) = " + isPrime(29));
        System.out.println("isPrime(91) = " + isPrime(91));
        int n = 30;
        boolean[] prime = sieve(n);
        StringBuilder sb = new StringBuilder("Primes up to " + n + ":");
        for (int k = 2; k <= n; k++) {
            if (prime[k]) {
                sb.append(" ").append(k);
            }
        }
        System.out.println(sb);
    }
}

```

**python**

```python
def is_prime(n):
    if n < 2:
        return False
    i = 2
    while i * i <= n:
        if n % i == 0:
            return False
        i += 1
    return True


def sieve(n):
    prime = [True] * (n + 1)
    prime[0] = False
    if n >= 1:
        prime[1] = False
    i = 2
    while i * i <= n:
        if prime[i]:
            for j in range(i * i, n + 1, i):
                prime[j] = False
        i += 1
    return prime


if __name__ == "__main__":
    print("isPrime(29) =", "true" if is_prime(29) else "false")
    print("isPrime(91) =", "true" if is_prime(91) else "false")
    n = 30
    prime = sieve(n)
    found = [str(k) for k in range(2, n + 1) if prime[k]]
    print("Primes up to " + str(n) + ": " + " ".join(found))

```

**csharp**

```csharp
using System;
using System.Text;

class Program
{
    static bool IsPrime(int n)
    {
        if (n < 2)
        {
            return false;
        }
        for (long i = 2; i * i <= n; i++)
        {
            if (n % i == 0)
            {
                return false;
            }
        }
        return true;
    }

    static bool[] Sieve(int n)
    {
        bool[] prime = new bool[n + 1];
        Array.Fill(prime, true);
        prime[0] = false;
        if (n >= 1)
        {
            prime[1] = false;
        }
        for (long i = 2; i * i <= n; i++)
        {
            if (prime[i])
            {
                for (long j = i * i; j <= n; j += i)
                {
                    prime[j] = false;
                }
            }
        }
        return prime;
    }

    static void Main()
    {
        Console.WriteLine("isPrime(29) = " + (IsPrime(29) ? "true" : "false"));
        Console.WriteLine("isPrime(91) = " + (IsPrime(91) ? "true" : "false"));
        int n = 30;
        bool[] prime = Sieve(n);
        StringBuilder sb = new StringBuilder("Primes up to " + n + ":");
        for (int k = 2; k <= n; k++)
        {
            if (prime[k])
            {
                sb.Append(" ").Append(k);
            }
        }
        Console.WriteLine(sb.ToString());
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
)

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

func sieve(n int) []bool {
	prime := make([]bool, n+1)
	for k := range prime {
		prime[k] = true
	}
	prime[0] = false
	if n >= 1 {
		prime[1] = false
	}
	for i := 2; i*i <= n; i++ {
		if prime[i] {
			for j := i * i; j <= n; j += i {
				prime[j] = false
			}
		}
	}
	return prime
}

func main() {
	fmt.Println("isPrime(29) =", isPrime(29))
	fmt.Println("isPrime(91) =", isPrime(91))
	n := 30
	prime := sieve(n)
	line := "Primes up to " + strconv.Itoa(n) + ":"
	for k := 2; k <= n; k++ {
		if prime[k] {
			line += " " + strconv.Itoa(k)
		}
	}
	fmt.Println(line)
}

```

- `if (n < 2)` returns false for 0, 1 and negative numbers in one check.
- `i * i <= n` is the same test as i ≤ √n, done with whole numbers only.
- `n % i == 0` means i divides n. So n is not prime and we return at once.
- In `sieve` the array has n + 1 entries so that index n exists.
- The `n >= 1` guard avoids writing `prime[1]` when n is 0 and the array has only one cell.
- The outer loop runs while `i * i <= n` and works only when `prime[i]` is still true.
- The inner loop starts at `i * i` and adds `i` each time. It visits i × i, i × i + i and so on up to n.
- The output is isPrime(29) = true, then isPrime(91) = false, then Primes up to 30: 2 3 5 7 11 13 17 19 23 29.

## 7. Time and Space Complexity

For `isPrime` n is the number being tested. For `sieve` n is the upper limit.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive check of one n | O(n) | O(1) | Tries every i from 2 to n − 1 |
| Trial division of one n | O(√n) | O(1) | Stops once i × i > n |
| Trial division for every k ≤ n | O(n√n) | O(1) | Up to √k divisions for each k |
| Sieve of Eratosthenes | O(n log log n) | O(n) | Prime p crosses about n / p cells |
| Lookup after the sieve | O(1) | O(n) | Just read prime[k] |

Where does n log log n come from? Prime p crosses about n / p cells. Adding this over the primes gives n × (1/2 + 1/3 + 1/5 + 1/7 + ...). That sum of 1 / p over primes grows like log log n.

log log n grows very slowly. For n = one million it is only about 2.6. So in practice the sieve is close to linear.

For n = 30 the inner loop wrote 14 + 8 + 2 = 24 times. That is fewer writes than the 29 numbers from 2 to 30.

The sieve needs O(n) space for the array. Up to about 10⁷ this fits easily in memory. For 10⁹ it does not. Then test single numbers with trial division, or use a **segmented sieve** that sieves one block of numbers at a time.

## 8. Common Mistakes

These are the bugs beginners hit most often with primes.

- **Calling 1 prime.** 1 has only one divisor. Fix: return false for every n < 2 and set `prime[0]` and `prime[1]` to false.
- **Stopping one step early.** Writing `i * i < n` misses perfect squares. 25 would pass as prime because i = 5 is never tried. Fix: use `i * i <= n`.
- **Trusting a floating point square root.** For large n `sqrt(n)` can be a tiny bit too small and skip the last divisor. Fix: compare `i * i <= n` with whole numbers.
- **Overflow in i * i.** With a 32 bit int and n near the largest int, `i * i` can overflow and turn negative. Fix: use a 64 bit counter such as long long or long.
- **Making the sieve array of size n.** Then `prime[n]` is out of range and n itself is never checked. Fix: allocate n + 1 entries.
- **Starting the inner loop at p.** That marks p itself as not prime. Fix: start at p × p, since every smaller multiple is already crossed.

## 9. When To Use It

Look for these signals in the problem statement.

- It asks whether a number is **prime**, or talks about prime factors or composite numbers.
- It asks you to **count or list** the primes up to n.
- You must answer **many** prime questions for numbers up to a fixed limit such as 10⁶ or 10⁷. Build a sieve once.
- Only one or a few numbers need checking, even large ones up to about 10¹². Trial division is enough because √10¹² = 10⁶.

![Decision: if the problem needs primes, use trial division for a few numbers and build a sieve once for many numbers or all primes up to n](images/maths-geometry-primes-sieve/12-when-to-use-9c66cbf8.png)

*A few numbers need trial division. Many numbers or all primes up to n need a sieve.*

### Classic Problems

- Count Primes, LeetCode 204 (sieve)
- Prime Arrangements, LeetCode 1175 (count the primes up to n)
- Prime In Diagonal, LeetCode 2614 (trial division on each value)
- Closest Prime Numbers in Range, LeetCode 2523 (sieve and then one scan)
- Prime factorisation of many numbers with a smallest prime factor sieve

## 10. Key Takeaways

- A prime is a whole number greater than 1 with no divisor other than 1 and itself. 1 is not prime and 2 is the only even prime.
- Divisors come in pairs and one of each pair is ≤ √n. So trial division only tries i while i × i ≤ n.
- Trial division tests one number in O(√n) time and O(1) space.
- The sieve crosses out multiples of each prime p starting at p × p. It stops once p × p > n.
- The sieve finds every prime up to n in O(n log log n) time and O(n) space. After that each lookup is O(1).
- Use trial division for a few numbers and a sieve when you need many answers up to a fixed limit.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Count Primes](https://leetcode.com/problems/count-primes/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/count-primes.md) |
| 2 | [Prime Arrangements](https://leetcode.com/problems/prime-arrangements/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/prime-arrangements.md) |
| 3 | [Four Divisors](https://leetcode.com/problems/four-divisors/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/four-divisors.md) |
