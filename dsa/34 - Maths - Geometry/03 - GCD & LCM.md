# GCD & LCM

*Maths / Geometry › GCD & LCM*

> The greatest common divisor and least common multiple, and the fast Euclidean algorithm

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-gcd-lcm

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-gcd-lcm-a0533fdd6c8c1716389a.mp4)

[![Video lesson](images/maths-geometry-gcd-lcm/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-gcd-lcm-a0533fdd6c8c1716389a.mp4)

## Introduction

The **GCD** (greatest common divisor) of two numbers is the largest number that divides both of them exactly. The **LCM** (least common multiple) is the smallest positive number that both of them divide into.

Think of two ribbons that are 12 cm and 18 cm long. The longest measuring stick that fits both with nothing left over is 6 cm. That is the GCD. Now think of two buses that leave a stop every 4 and every 6 minutes. They leave together again after 12 minutes. That is the LCM.

These two ideas show up in fraction problems and in cycles that must line up. They also hide inside many array and string questions in interviews. The fast way to get them is the **Euclidean algorithm**, which needs only a few lines of code.

By the end of this doc you will be able to find the GCD and LCM of any two numbers by hand and in code, and explain why the method works.

![The numbers 12 and 18 both lead to GCD 6, the largest number that divides both, and LCM 36, the smallest number both divide into](images/maths-geometry-gcd-lcm/01-overview-9288952b.png)

*For 12 and 18 the GCD is 6 and the LCM is 36.*

## 1. The Problem It Solves

A **divisor** of a number divides it with no remainder. 3 is a divisor of 12 because 12 = 3 × 4. A **common divisor** of two numbers is a divisor of both.

Here is the first question for this doc. Find the GCD of `a = 12` and `b = 18`.

![Divisors of 12 are 1, 2, 3, 4, 6, 12 and divisors of 18 are 1, 2, 3, 6, 9, 18. The common ones are 1, 2, 3, 6 and the largest is 6](images/maths-geometry-gcd-lcm/02-common-divisors-6b3698d8.png)

*The common divisors of 12 and 18 are 1, 2, 3 and 6. The largest is the GCD.*

The common divisors of 12 and 18 are 1, 2, 3 and 6. The largest one is 6, so **gcd(12, 18) = 6**.

When the GCD of two numbers is 1, they share no factor except 1. Such numbers are called **coprime**. For example 8 and 15 are coprime.

A **multiple** of a number is that number times 1, 2, 3 and so on. The LCM is the smallest positive number that is a multiple of both. For 4 and 6 the first common multiple is 12, so **lcm(4, 6) = 12**.

![Multiples of 4 are 4, 8, 12, 16, 20, 24 and multiples of 6 are 6, 12, 18, 24. The common multiples are 12, 24, 36 and the smallest is 12](images/maths-geometry-gcd-lcm/03-common-multiples-a8ec5af6.png)

*The first number in both lists of multiples is the LCM.*

### The Naive Way

The GCD can never be bigger than the smaller number. So the first idea is to start at the smaller number and count down. The first number that divides both is the GCD.

Here **mod** means the remainder after division. It is written `%` in code. A number d divides x exactly when x mod d is 0.

| d | 12 mod d | 18 mod d | Divides both? |
|---|---|---|---|
| 12 | 0 | 6 | no |
| 11 | 1 | 7 | no |
| 10 | 2 | 8 | no |
| 9 | 3 | 0 | no |
| 8 | 4 | 2 | no |
| 7 | 5 | 4 | no |
| 6 | 0 | 0 | **yes** |

![Counting down from d = 12. The values 12 and 11 to 7 fail. Then d = 6 divides both, so the GCD is 6](images/maths-geometry-gcd-lcm/04-naive-92df487b.png)

*Counting down from 12 takes 7 tries before 6 divides both.*

### Why the Naive Way Is Slow

In the worst case the loop runs once for every number from the smaller input down to 1. That is **O(min(a, b))** work. For two coprime numbers near one billion it means about a billion checks.

The naive LCM is just as slow. You walk through the multiples of the bigger number until one of them is also a multiple of the smaller one. For coprime numbers that walk is as long as the smaller number.

## 2. The Core Idea

Write 18 as a multiple of 12 plus a remainder. 18 = 1 × 12 + 6, and the remainder 6 is `18 mod 12`.

Take any number d that divides both 18 and 12. It also divides 18 − 12, which is 6. Now go the other way. Any d that divides 12 and 6 also divides 12 + 6, which is 18.

So the pair (18, 12) and the pair (12, 6) have exactly the same common divisors. The same set has the same largest member. So their GCD is the same.

![18 = 1 × 12 + 6. The common divisors of 18 and 12 are 1, 2, 3, 6 and the common divisors of 12 and 6 are also 1, 2, 3, 6, so both pairs have GCD 6](images/maths-geometry-gcd-lcm/05-core-idea-4e843d2a.png)

*Replacing 18 by its remainder 6 keeps the common divisors the same.*

> 💡 **gcd(a, b) = gcd(b, a mod b)** and **gcd(a, 0) = a**. Keep replacing the pair until the second number is 0.

The rule works for any pair. In general a = q × b + r. Here q is how many times b fits into a and r = a mod b.

A number that divides a and b also divides a − q × b, which is r. A number that divides b and r also divides q × b + r, which is a. So the two pairs always share the same divisors.

Why does it stop with the answer? The remainder is always smaller than b. So the second number keeps shrinking until it reaches 0.

Every number divides 0. So the common divisors of a and 0 are just the divisors of a. The largest of those is a itself.

This is fast because the numbers drop by a big amount on every step. The naive loop only moves down by 1 each time.

## 3. How the Euclidean Algorithm Works

The **Euclidean algorithm** is the rule from the last section run in a loop. It is more than 2000 years old and it is still the standard way to compute a GCD.

### The Loop

- Check `b`. If it is 0, the answer is `a`.
- Otherwise find `r = a mod b`.
- Move `b` into `a` and `r` into `b`. Then go back to the check.

![Decision loop. If b is 0 the answer is a. If not, set r = a mod b and shift the pair to b and r. Then check again](images/maths-geometry-gcd-lcm/06-loop-31162092.png)

*One check and one remainder per round until b becomes 0.*

Each round needs one division. The pair (a, b) becomes (b, a mod b). Only three numbers are kept, so the loop uses O(1) extra space.

### The Order Does Not Matter

You do not need to put the bigger number first. If a is smaller than b, then a mod b is just a. So the first round simply swaps them. For (12, 18) the first round gives (18, 12).

### The Recursive Form

The same rule can be written as a function that calls itself. If `b` is 0 it returns `a`. Otherwise it returns `gcd(b, a % b)`.

Both forms do the same rounds. The loop avoids the extra stack frames, so most people use it in practice.

> **Note:** Some books teach a subtraction version. It replaces the bigger number by the bigger minus the smaller. The answer is the same but it is very slow. For (1000000, 1) it subtracts about a million times, while the mod version finishes in one round.

## 4. Step by Step Example

Let us run the loop on `a = 12` and `b = 18`, the pair from section 1. In each round we write the pair, the remainder and the new pair.

### Run on 12 and 18

| Round | a | b | r = a mod b | New pair |
|---|---|---|---|---|
| 1 | 12 | 18 | 12 mod 18 = 12 | (18, 12) |
| 2 | 18 | 12 | 18 mod 12 = 6 | (12, 6) |
| 3 | 12 | 6 | 12 mod 6 = 0 | (6, 0) |
| End | 6 | 0 | b is 0, stop | **answer 6** |

![The pair goes from (12, 18) to (18, 12) to (12, 6) to (6, 0), so the GCD is 6](images/maths-geometry-gcd-lcm/07-dry-run-12-18-4cb3435b.png)

*Three rounds take (12, 18) down to (6, 0).*

Round 1 only swapped the numbers. Round 2 did the real work. 12 fits into 18 once and leaves 6.

In round 3 the number 6 divides 12 exactly, so the remainder is 0. The loop stops and **gcd(12, 18) = 6**. This matches the naive way, which needed 7 tries.

### Run on 252 and 105

Now a bigger pair. Take `a = 252` and `b = 105`.

| Round | a | b | r = a mod b | New pair |
|---|---|---|---|---|
| 1 | 252 | 105 | 252 mod 105 = 42 | (105, 42) |
| 2 | 105 | 42 | 105 mod 42 = 21 | (42, 21) |
| 3 | 42 | 21 | 42 mod 21 = 0 | (21, 0) |
| End | 21 | 0 | b is 0, stop | **answer 21** |

![The pair goes from (252, 105) to (105, 42) to (42, 21) to (21, 0), so the GCD is 21](images/maths-geometry-gcd-lcm/08-dry-run-252-105-b6aba5be.png)

*Three rounds take (252, 105) down to (21, 0).*

In round 1, 105 fits into 252 twice. 2 × 105 = 210 and 252 − 210 = 42. In round 2, 42 fits into 105 twice. 2 × 42 = 84 and 105 − 84 = 21.

Check the answer. 252 = 21 × 12 and 105 = 21 × 5. 12 and 5 share no factor, so nothing bigger than 21 divides both. So **gcd(252, 105) = 21**.

The naive way would start at 105 and count down to 21. That is 85 tries against 3 rounds here.

## 5. Getting the LCM from the GCD

You do not need a separate search for the LCM. There is a neat link between the two. For any two positive numbers, gcd(a, b) × lcm(a, b) = a × b.

### Why the Formula Holds

Break both numbers into prime factors. 12 = 2 × 2 × 3 and 18 = 2 × 3 × 3. The part they share is 2 × 3 = 6, which is the GCD.

The LCM must contain all of 12 and all of 18. So it is the shared part times what is extra in each number. 12 has an extra 2 and 18 has an extra 3. So the LCM is 6 × 2 × 3 = 36.

![12 = 2 × 2 × 3 and 18 = 2 × 3 × 3 share 2 × 3 = 6, the GCD. The extras are 2 and 3, so the LCM is 6 × 2 × 3 = 36](images/maths-geometry-gcd-lcm/09-why-lcm-84e15622.png)

*The GCD is the shared part. The LCM is the shared part times the extras.*

Now multiply them. 6 × 36 = 216 and 12 × 18 = 216 too. The product a × b holds the shared part twice. The GCD and the LCM each hold it once, so the two products match.

> 💡 **lcm(a, b) = a / gcd(a, b) × b**. Divide first and then multiply.

### Compute the LCM of 4 and 6

First find gcd(4, 6). 4 mod 6 = 4, so the pair becomes (6, 4). Then 6 mod 4 = 2 gives (4, 2). Then 4 mod 2 = 0 gives (2, 0). So the GCD is 2.

Now 4 / 2 = 2 and 2 × 6 = 12. So **lcm(4, 6) = 12**. It matches the lists of multiples in section 1.

![a = 4 and b = 6 give gcd 2. Then 4 / 2 = 2 and 2 × 6 = 12, so the LCM is 12](images/maths-geometry-gcd-lcm/10-lcm-steps-e05fc52d.png)

*Find the GCD, divide a by it, then multiply by b.*

### Why Divide First

On paper a × b / gcd and a / gcd × b give the same value. In code the first one can **overflow**. That means the result is too big for its type and wraps around to a wrong number.

A 32 bit `int` holds values up to about 2.1 billion. Take a = b = 100000. Then a × b is 10 billion, which does not fit. But a / gcd is 100000 / 100000 = 1. And 1 × 100000 = 100000 fits easily.

![With a = b = 100000, multiplying first gives 10,000,000,000 which overflows int. Dividing first gives 1 × 100000 = 100000](images/maths-geometry-gcd-lcm/11-overflow-0fd49035.png)

*Multiplying first can overflow. Dividing first keeps the numbers small.*

a / gcd(a, b) is always a whole number because the GCD divides a. So dividing first loses nothing. Still use a 64 bit type for the result, because the LCM itself can be as big as a × b.

### More Than Two Numbers

GCD and LCM combine one pair at a time. For three numbers, take the GCD of the first two and then the GCD of that result with the third. The LCM works the same way.

For 12, 18 and 24 we get gcd(12, 18) = 6 and then gcd(6, 24) = 6. So the GCD of all three is 6. In code we start the result at 0, because gcd(0, x) = x.

> **Note:** The LCM of many numbers grows very fast. The LCM of 1 to 40 already passes 5 × 10¹⁵. Check for overflow or use big numbers when a list is long.

## 6. Code Implementation

`gcd` runs the Euclidean loop and `gcdRecursive` is the same rule as a recursive function. `lcm` uses the formula with the divide first order. `gcdOfArray` applies the GCD to a whole list one number at a time. The `main` function runs every example from this doc and prints the answers.

C# uses PascalCase names such as `Gcd`. Python uses snake_case names such as `gcd_recursive`. All versions use 64 bit integers so the LCM has room to grow.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

long long gcd(long long a, long long b) {
    while (b != 0) {
        long long r = a % b;
        a = b;
        b = r;
    }
    return a;
}

long long gcdRecursive(long long a, long long b) {
    if (b == 0) {
        return a;
    }
    return gcdRecursive(b, a % b);
}

long long lcm(long long a, long long b) {
    if (a == 0 || b == 0) {
        return 0;
    }
    return a / gcd(a, b) * b;
}

long long gcdOfArray(const vector<long long>& nums) {
    long long result = 0;
    for (long long x : nums) {
        result = gcd(result, x);
    }
    return result;
}

int main() {
    cout << gcd(12, 18) << endl;
    cout << gcd(252, 105) << endl;
    cout << gcdRecursive(252, 105) << endl;
    cout << lcm(4, 6) << endl;
    cout << lcm(12, 18) << endl;
    cout << gcdOfArray({12, 18, 24}) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static long gcd(long a, long b) {
        while (b != 0) {
            long r = a % b;
            a = b;
            b = r;
        }
        return a;
    }

    static long gcdRecursive(long a, long b) {
        if (b == 0) {
            return a;
        }
        return gcdRecursive(b, a % b);
    }

    static long lcm(long a, long b) {
        if (a == 0 || b == 0) {
            return 0;
        }
        return a / gcd(a, b) * b;
    }

    static long gcdOfArray(long[] nums) {
        long result = 0;
        for (long x : nums) {
            result = gcd(result, x);
        }
        return result;
    }

    public static void main(String[] args) {
        System.out.println(gcd(12, 18));
        System.out.println(gcd(252, 105));
        System.out.println(gcdRecursive(252, 105));
        System.out.println(lcm(4, 6));
        System.out.println(lcm(12, 18));
        System.out.println(gcdOfArray(new long[]{12, 18, 24}));
    }
}
```

**python**

```python
def gcd(a, b):
    while b != 0:
        r = a % b
        a = b
        b = r
    return a


def gcd_recursive(a, b):
    if b == 0:
        return a
    return gcd_recursive(b, a % b)


def lcm(a, b):
    if a == 0 or b == 0:
        return 0
    return a // gcd(a, b) * b


def gcd_of_array(nums):
    result = 0
    for x in nums:
        result = gcd(result, x)
    return result


if __name__ == "__main__":
    print(gcd(12, 18))
    print(gcd(252, 105))
    print(gcd_recursive(252, 105))
    print(lcm(4, 6))
    print(lcm(12, 18))
    print(gcd_of_array([12, 18, 24]))
```

**csharp**

```csharp
using System;

class Program
{
    static long Gcd(long a, long b)
    {
        while (b != 0)
        {
            long r = a % b;
            a = b;
            b = r;
        }
        return a;
    }

    static long GcdRecursive(long a, long b)
    {
        if (b == 0)
        {
            return a;
        }
        return GcdRecursive(b, a % b);
    }

    static long Lcm(long a, long b)
    {
        if (a == 0 || b == 0)
        {
            return 0;
        }
        return a / Gcd(a, b) * b;
    }

    static long GcdOfArray(long[] nums)
    {
        long result = 0;
        foreach (long x in nums)
        {
            result = Gcd(result, x);
        }
        return result;
    }

    static void Main()
    {
        Console.WriteLine(Gcd(12, 18));
        Console.WriteLine(Gcd(252, 105));
        Console.WriteLine(GcdRecursive(252, 105));
        Console.WriteLine(Lcm(4, 6));
        Console.WriteLine(Lcm(12, 18));
        Console.WriteLine(GcdOfArray(new long[] { 12, 18, 24 }));
    }
}
```

**go**

```go
package main

import "fmt"

func gcd(a, b int64) int64 {
	for b != 0 {
		r := a % b
		a = b
		b = r
	}
	return a
}

func gcdRecursive(a, b int64) int64 {
	if b == 0 {
		return a
	}
	return gcdRecursive(b, a%b)
}

func lcm(a, b int64) int64 {
	if a == 0 || b == 0 {
		return 0
	}
	return a / gcd(a, b) * b
}

func gcdOfArray(nums []int64) int64 {
	var result int64 = 0
	for _, x := range nums {
		result = gcd(result, x)
	}
	return result
}

func main() {
	fmt.Println(gcd(12, 18))
	fmt.Println(gcd(252, 105))
	fmt.Println(gcdRecursive(252, 105))
	fmt.Println(lcm(4, 6))
	fmt.Println(lcm(12, 18))
	fmt.Println(gcdOfArray([]int64{12, 18, 24}))
}
```

- The `while` loop runs until `b` is 0. Each round saves `a % b` in `r` and shifts the pair to (b, r), exactly as in the dry run.
- `gcdRecursive` has the base case `b == 0` first. Without it the recursion would divide by 0.
- `lcm` returns 0 when either input is 0. This also avoids a division by 0 when both inputs are 0.
- `a / gcd(a, b) * b` divides first, so the middle value never gets bigger than the final LCM.
- `gcdOfArray` starts at 0 because gcd(0, x) = x. The first number simply becomes the result.
- `main` prints 6, 21, 21, 12, 36 and 6. They are gcd(12, 18) and gcd(252, 105) from both versions. Then come lcm(4, 6) and lcm(12, 18). The last line is the GCD of 12, 18 and 24.

You can also use built in versions. C++17 has `std::gcd` and `std::lcm` in the `numeric` header. Python has `math.gcd`, and from Python 3.9 also `math.lcm`. Java, C# and Go have a built in GCD only for big integers.

> **Note:** The code assumes inputs that are not negative. With a negative input the `%` operator can give a negative remainder in every one of these languages. Then the loop may return a negative GCD. Take absolute values first if negatives are possible.

## 7. Time and Space Complexity

The Euclidean algorithm is fast because the first number at least halves every two rounds. Here is why. In one round (a, b) becomes (b, a mod b). Assume a ≥ b, which is always true after the first round. If b ≤ a / 2, the remainder is below b. So it is also below a / 2. If b > a / 2, b fits into a only once and the remainder a − b is below a / 2.

So after two rounds the first number is less than half of what it was. A number can be halved only about log₂ of itself times before it reaches 1. That gives O(log min(a, b)) rounds.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive count down | O(min(a, b)) | O(1) | Tries every number down to 1 |
| Euclid, loop | O(log min(a, b)) | O(1) | The first number halves every two rounds |
| Euclid, recursive | O(log min(a, b)) | O(log min(a, b)) | One stack frame per round |
| LCM with the formula | O(log min(a, b)) | O(1) | One GCD, one division and one product |
| GCD of n numbers | O(n log M) | O(1) | n GCD calls. M is the largest value |

The slowest inputs are neighbouring Fibonacci numbers such as 21 and 13. Each remainder is the Fibonacci number just below, so the pair goes (21, 13), (13, 8), (8, 5), (5, 3), (3, 2), (2, 1), (1, 0). That is 6 rounds, and it is still logarithmic.

Space is O(1) for the loop because it keeps only `a`, `b` and `r`. The recursive form keeps one frame per round on the call stack.

## 8. Common Mistakes

These are the bugs beginners hit most often with GCD and LCM.

- **Multiplying before dividing in the LCM.** `a * b / gcd(a, b)` can overflow even when the answer fits. Fix: write `a / gcd(a, b) * b`.
- **Storing the LCM in a 32 bit int.** The LCM can be as big as a × b. Fix: use `long long`, `long` or `int64`, and watch for overflow when you combine many numbers.
- **Forgetting the zero cases.** gcd(a, 0) is a and gcd(0, 0) is 0, so a later division by the GCD can crash. Fix: return 0 for the LCM when either input is 0.
- **Passing negative numbers.** The `%` operator can return a negative remainder, so the loop may return a negative GCD such as −6. Fix: take absolute values before calling `gcd`.
- **Using repeated subtraction.** It gives the right answer but needs about a million steps for (1000000, 1). Fix: use the mod form, which needs one round there.
- **Swapping the numbers by hand first.** It is not wrong but it is extra code. Fix: let the first round swap them, because a mod b = a when a is smaller than b.

## 9. When To Use It

Look for these signals in the problem statement.

- Something must be cut or grouped into **equal parts that are as large as possible**. That is the GCD.
- Two or more **repeating cycles** must happen at the same time again. That is the LCM.
- A fraction must be reduced to its **lowest terms**. Divide the top and the bottom by their GCD.
- The problem asks whether two numbers are **coprime**, or whether a value can be built from steps of size a and b. Both depend on the GCD.
- A string or array repeats a pattern, and you need the longest block that builds both inputs.

![Decision: if things must be split into equal biggest parts use GCD. If repeating cycles must line up use LCM. Otherwise try another pattern](images/maths-geometry-gcd-lcm/12-when-to-use-fea9b5b1.png)

*Equal biggest parts point to GCD. Cycles lining up point to LCM.*

### Classic Problems

- Find Greatest Common Divisor of Array, LeetCode 1979 (GCD of the smallest and largest value)
- Greatest Common Divisor of Strings, LeetCode 1071 (GCD of the two lengths)
- X of a Kind in a Deck of Cards, LeetCode 914 (GCD of all counts must be at least 2)
- Water and Jug Problem, LeetCode 365 (the target must be a multiple of the GCD)
- Simplified Fractions, LeetCode 1447 (keep a fraction only when its GCD is 1)

## 10. Key Takeaways

- The GCD is the largest number that divides both inputs. The LCM is the smallest positive number both inputs divide into.
- gcd(a, b) = gcd(b, a mod b), because both pairs have exactly the same common divisors. Stop when the second number is 0. The first number is then the answer.
- The Euclidean algorithm runs in O(log min(a, b)) time and O(1) space. The naive count down takes O(min(a, b)).
- gcd(a, b) × lcm(a, b) = a × b. Compute the LCM as a / gcd(a, b) × b so the middle value is never bigger than the answer.
- For many numbers, combine them one pair at a time. Start the GCD at 0.
- Think GCD for equal biggest parts and coprime checks. Think LCM for repeating cycles that must line up.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Greatest Common Divisor of Strings](https://leetcode.com/problems/greatest-common-divisor-of-strings/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/greatest-common-divisor-of-strings.md) |
| 2 | [Find Greatest Common Divisor of Array](https://leetcode.com/problems/find-greatest-common-divisor-of-array/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/find-greatest-common-divisor-of-array.md) |
| 3 | [Minimum Common Value](https://leetcode.com/problems/minimum-common-value/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/minimum-common-value.md) |
