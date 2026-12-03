# Permutations & Combinations

*Maths / Geometry › Permutations & Combinations*

> Counting arrangements and selections, the foundation of combinatorics problems

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-permutations-combinations

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-permutations-combinations-cdc8f028f769a22d9dd9.mp4)

[![Video lesson](images/maths-geometry-permutations-combinations/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-permutations-combinations-cdc8f028f769a22d9dd9.mp4)

## Introduction

**Permutations and combinations** are the two basic ways of counting. A **permutation** counts arrangements, where the order of the items matters. A **combination** counts selections, where only the group matters.

Think of four friends A, B, C and D. Picking a captain and a vice captain from them is an arrangement. A as captain with B as vice captain is not the same as B as captain with A as vice captain. Picking 2 of them to go and buy snacks is a selection. The pair A and B is the same pair in any order.

Counting questions come up all over DSA. Grid paths, probability and many "how many ways" questions reduce to these formulas. Interviews and contests also ask for nCr modulo 10^9 + 7 very often.

By the end of this doc you will be able to tell the two apart in seconds and compute either count correctly in code, even for large n.

![Picking 2 of A, B, C and D. If order matters it is a permutation with 12 ways. If not it is a combination with 6 ways](images/maths-geometry-permutations-combinations/01-overview-1484afd6.png)

*The one question to ask first is whether the order matters.*

## 1. The Problem It Solves

Take the four friends A, B, C and D again. We want to answer two questions.

- In how many ways can we pick a **captain and a vice captain**? Here the order matters.
- In how many ways can we pick a **team of 2**? Here the order does not matter.

### The Naive Way

The first idea is to write out every option and count them. For the captain question we list every ordered pair of two different friends.

| Captain | Vice captain | Count |
|---|---|---|
| A | B or C or D | 3 |
| B | A or C or D | 3 |
| C | A or B or D | 3 |
| D | A or B or C | 3 |
| All | every ordered pair | **12** |

That gives **12** ordered pairs. For teams, AB and BA are the same team. Crossing out the repeats leaves **6** teams: `AB, AC, AD, BC, BD, CD`.

### Why Listing Breaks Down

Listing works for 4 friends. It does not work for 20. The number of ways to line up 20 people is 2,432,902,008,176,640,000 and no program can write out that many lines.

Even when listing is possible, it takes time in proportion to the count itself. We want a formula that gives the count directly with a few multiplications.

## 2. The Core Idea

All counting grows from one rule called the **multiplication principle**. If a first choice can be made in A ways and a second choice can then be made in B ways, the two choices together can be made in A × B ways.

The rule needs B to stay the same whatever was picked first. For example, 3 shirts and 4 trousers give 3 × 4 = 12 outfits. Each shirt can go with each of the 4 trousers.

![Three shirts, each joined to 4 trousers, giving 3 × 4 = 12 outfits](images/maths-geometry-permutations-combinations/02-multiplication-e11a7670.png)

*Every shirt pairs with all 4 trousers, so 3 × 4 = 12 outfits.*

Now apply it to the captain question. There are 4 choices for captain. Once the captain is fixed, 3 friends are left for vice captain. So there are 4 × 3 = 12 ordered pairs. That is the same 12 we listed.

![First place has 4 choices and second place has 3 choices, so 4 × 3 = 12 ordered pairs](images/maths-geometry-permutations-combinations/03-slots-94f1dbbf.png)

*Fill the places one by one and multiply the choices.*

For teams we do not care about order. Every team of 2 was counted twice in those 12 pairs, once as AB and once as BA. So the number of teams is 12 ÷ 2 = 6.

> 💡 **Count the ordered ways first with the multiplication principle. If order does not matter, divide by the number of orders each group has.**

Why does dividing work? Every group of r items can be put in order in the same number of ways. So every group appears the same number of times in the ordered count. Dividing by that number counts each group exactly once.

## 3. Permutations

A **permutation** is an arrangement of items in a definite order. In this section every item is **distinct**, which means no two items are the same.

### Factorial

The **factorial** of n, written n!, is the product of all whole numbers from 1 to n. So 4! = 4 × 3 × 2 × 1 = 24.

By definition **0! = 1**. There is exactly one way to arrange nothing. This also keeps the formulas below correct when r = 0 or r = n.

### Arranging All n Items

To line up all n items, the first place has n choices. The second place has n − 1 choices and the third has n − 2. This goes on until the last place has 1 choice.

By the multiplication principle the count is **n!**. For A, B, C and D that is 4! = 24 different line ups.

### Arranging Only r Items

Often we fill only r places from n items. The first place has n choices and each next place has one fewer. We stop after r places, so the last place has n − r + 1 choices.

This count is written **nPr** or P(n, r).

**nPr = n × (n − 1) × ... × (n − r + 1) = n! ÷ (n − r)!**

The second form works because dividing n! by (n − r)! cancels every factor from n − r down to 1. Only the top r factors stay.

| n | r | Product | nPr |
|---|---|---|---|
| 4 | 2 | 4 × 3 | 12 |
| 4 | 4 | 4 × 3 × 2 × 1 | 24 |
| 10 | 5 | 10 × 9 × 8 × 7 × 6 | 30,240 |
| 5 | 0 | no factors | 1 |

> **Note:** nPr = 1 when r = 0 because there is one way to place nothing. nPr = 0 when r > n because you run out of items.

## 4. Combinations

A **combination** is a selection of r items out of n where the order does not matter. Only which items are in the group counts.

The count is written **nCr** or C(n, r) and read as "n choose r". These numbers are also called **binomial coefficients**. They are the numbers that appear when you expand (a + b)^n.

### From Permutations to Combinations

Take any one group of r items. It can be put in order in r! ways. So the nPr ordered arrangements contain every group exactly r! times.

**nCr = nPr ÷ r! = n! ÷ (r! × (n − r)!)**

![Orders AB and BA both map to team A, B and orders AC and CA both map to team A, C. Each team is counted 2 times so 12 ÷ 2 = 6](images/maths-geometry-permutations-combinations/04-merge-orders-60ef8e50.png)

*Every team of 2 shows up as 2! = 2 orders, so divide by 2.*

For 4 friends and teams of 2: 4P2 = 12 and 2! = 2. So 4C2 = 12 ÷ 2 = **6**. This matches the 6 teams we listed by hand.

### Symmetry

Choosing r items to take is the same as choosing n − r items to leave behind. So **C(n, r) = C(n, n − r)**.

For example, C(7, 4) = C(7, 3) = 35. Code uses this to keep loops short. It always works with the smaller of r and n − r.

| C(n, r) | Value | Why |
|---|---|---|
| C(4, 0) | 1 | take nobody |
| C(4, 1) | 4 | pick any one friend |
| C(4, 2) | 6 | the 6 teams |
| C(4, 4) | 1 | take everybody |
| C(7, 3) | 35 | same as C(7, 4) |

> **Note:** Quick test: swap the order of your picks. If the outcome changes it is a permutation. If it stays the same it is a combination.

## 5. Pascal Triangle

There is a second way to get C(n, r) that uses only addition. It is called **Pascal's identity**.

**C(n, r) = C(n − 1, r − 1) + C(n − 1, r)**

### Why the Identity Holds

Fix one item, say D. Every group of r items out of n either contains D or it does not.

- If D is in the group, we still need r − 1 more items from the other n − 1. That is C(n − 1, r − 1) ways.
- If D is out, all r items come from the other n − 1. That is C(n − 1, r) ways.

The two cases never overlap and together they cover every group. So we add them.

![Choosing 2 of A, B, C and D splits into two cases. D in gives C(3, 1) = 3 ways. D out gives C(3, 2) = 3 ways. Together C(4, 2) = 6](images/maths-geometry-permutations-combinations/05-pascal-why-ffbde47b.png)

*Split on one item: groups with D plus groups without D.*

With 4 friends and r = 2, the teams with D are AD, BD and CD. The teams without D are AB, AC and BC. That is 3 + 3 = 6.

### Building the Triangle

Write C(n, r) for r = 0 to n in row n. Both ends of a row are 1 because C(n, 0) = C(n, n) = 1. Every inside number is the sum of the two numbers just above it.

![Rows 0 to 4 of Pascal triangle: 1, then 1 1, then 1 2 1, then 1 3 3 1, then 1 4 6 4 1](images/maths-geometry-permutations-combinations/06-pascal-rows-7f837169.png)

*Row 4 holds C(4, 0) to C(4, 4). Its middle 6 is 3 + 3 from row 3.*

| Row n | Values | Inside numbers |
|---|---|---|
| 0 | 1 | none |
| 1 | 1 1 | none |
| 2 | 1 2 1 | 2 = 1 + 1 |
| 3 | 1 3 3 1 | 3 = 1 + 2 and 3 = 2 + 1 |
| 4 | 1 4 6 4 1 | 4 = 1 + 3, 6 = 3 + 3, 4 = 3 + 1 |

> 💡 **Each number in Pascal's triangle is the sum of the two numbers above it.** Row n lists C(n, 0) to C(n, n).

Building rows 0 to n gives every C(i, j) with i ≤ n using only additions. There is no division and no factorial. So it is a good choice when n is small and you need many values.

## 6. Step by Step Example

Let us compute C(7, 3) with the multiplicative loop that the code uses. The loop builds C(7, 1) first, then C(7, 2) and then C(7, 3).

First use symmetry. Here r = 3 and n − r = 4, so r stays 3. A variable `result` starts at 1.

### The Update Rule

The loop counter i starts at 0. In step i we set `result = result × (n − i) ÷ (i + 1)`. After step i the value of `result` is C(n, i + 1).

Why is this right? Write C(n, k) as n × (n − 1) × ... × (n − k + 1) ÷ k!. Going from k = i to k = i + 1 adds one factor n − i on top and one factor i + 1 at the bottom.

### Walk Through the Steps

| Step i | result before | × (n − i) | ÷ (i + 1) | result after | Meaning |
|---|---|---|---|---|---|
| 0 | 1 | 1 × 7 = 7 | 7 ÷ 1 = 7 | 7 | C(7, 1) |
| 1 | 7 | 7 × 6 = 42 | 42 ÷ 2 = 21 | 21 | C(7, 2) |
| 2 | 21 | 21 × 5 = 105 | 105 ÷ 3 = 35 | 35 | C(7, 3) |

![Start at 1. Times 7 divided by 1 gives 7. Times 6 divided by 2 gives 21. Times 5 divided by 3 gives 35](images/maths-geometry-permutations-combinations/07-dry-run-312bb28b.png)

*Three steps take result from 1 to C(7, 3) = 35.*

The answer is **C(7, 3) = 35**. Check it with the formula: 7! ÷ (3! × 4!) = 5040 ÷ 144 = 35.

### Why Every Division Is Exact

After the multiply in step i, the value is C(n, i) × (n − i). That is the same as C(n, i + 1) × (i + 1). So it is always a multiple of i + 1 and the division leaves no remainder.

> **Note:** Always multiply first and divide second. Writing `result * ((n - i) / (i + 1))` divides too early. In the last step that would turn 5 ÷ 3 into 1 and give 21 instead of 35.

## 7. Counting With Repetition

So far every item was used at most once. Many problems allow repeats or have identical items. Two questions pick the formula. Does the order matter? Can an item be picked again?

![Decision tree. Order with repeats gives n^r. Order without repeats gives nPr. No order and no repeats gives nCr. No order with repeats gives C(n + r − 1, r)](images/maths-geometry-permutations-combinations/08-cases-495df56f.png)

*Two yes or no questions pick one of four formulas.*

| Order matters | Repeats allowed | Formula | n = 4, r = 2 |
|---|---|---|---|
| yes | no | nPr | 12 |
| yes | yes | n^r | 4^2 = 16 |
| no | no | nCr | 6 |
| no | yes | C(n + r − 1, r) | C(5, 2) = 10 |

### Repeats Allowed With Order

Each of the r places can take any of the n items. By the multiplication principle that is n × n × ... × n. We write it as n^r, which means n multiplied by itself r times.

A 4 digit PIN made from the digits 0 to 9 has 10^4 = 10,000 options.

### Repeats Allowed Without Order

Suppose we pick 2 scoops from 4 flavours A, B, C and D. The same flavour may come twice. The 10 choices are `AA, AB, AC, AD, BB, BC, BD, CC, CD, DD`.

The formula is **C(n + r − 1, r)**. With n = 4 and r = 2 that is C(5, 2) = 10, which matches the list.

This is called **stars and bars**. Draw r stars for the scoops and n − 1 bars that split them into n flavour groups. That is n + r − 1 symbols in a row. Choosing which r of them are stars gives the count.

### Identical Items in a Line

If some items are the same, swapping two equal items gives the same line. So divide n! by the factorial of each group of equal items.

The letters of AAB can be arranged in 3! ÷ 2! = 3 ways: `AAB, ABA, BAA`.

## 8. Computing nCr Modulo a Prime

Binomial coefficients grow very fast. C(66, 33) still fits in a signed 64 bit integer but C(67, 33) does not. So contest problems ask for the answer modulo a prime p, usually p = 1,000,000,007 which is written 10^9 + 7.

Remainders work fine with + and ×. They do not work with ÷. For example 10 mod 7 = 3, but you cannot get 10 ÷ 2 = 5 by halving 3.

### The Modular Inverse

The **modular inverse** of a number a modulo p is the number x with a × x mod p = 1. Multiplying by x has the same effect as dividing by a.

The inverse of 2 modulo 7 is 4 because 2 × 4 = 8 and 8 mod 7 = 1.

When p is prime, **Fermat's little theorem** gives the inverse directly. It is a^(p − 2) mod p for any a that is not a multiple of p. Fast exponentiation computes this power in O(log p) steps.

### Precompute Factorials

Store `fact[i]` = i! mod p for every i up to the largest n. Then store `invFact[i]`, the inverse of `fact[i]`. Now each query needs only three multiplications.

**C(n, r) mod p = fact[n] × invFact[r] × invFact[n − r] mod p**

### A Small Example

Take C(5, 2) modulo 7. The factorials mod 7 are fact[2] = 2 and fact[3] = 6. Also fact[5] = 120 and 120 mod 7 = 1.

The inverse of 2 is 4 because 2 × 4 = 8 and 8 mod 7 = 1. The inverse of 6 is 6 because 6 × 6 = 36 and 36 mod 7 = 1.

![fact5 mod 7 is 1, the inverse of 2 is 4 and the inverse of 6 is 6. Their product 24 mod 7 is 3, which equals C(5, 2) = 10 mod 7](images/maths-geometry-permutations-combinations/09-mod-example-ac344a3a.png)

*Three stored values multiply to 24, and 24 mod 7 = 3.*

So the answer is 1 × 4 × 6 = 24 and 24 mod 7 = **3**. Check: C(5, 2) = 10 and 10 mod 7 = 3.

> 💡 **Never divide under a modulo.** Multiply by the modular inverse instead.

> **Note:** This needs n < p. If n ≥ p then n! has p as a factor. So fact[n] mod p = 0 and it has no inverse. With p = 10^9 + 7 and n up to a few million this never happens.

## 9. Code Implementation

`nPr` and `nCr` compute exact counts with a loop. `pascal` builds Pascal's triangle up to row n. `buildFactorials` and `nCrMod` answer C(n, r) modulo a prime with the help of `power`, which is fast exponentiation.

The `main` function runs the examples from this doc. C# uses PascalCase names. Python uses `build_factorials` and `nCr_mod` in snake case.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

long long nPr(int n, int r) {
    if (r < 0 || r > n) return 0;
    long long result = 1;
    for (int i = 0; i < r; i++) {
        result *= (n - i);
    }
    return result;
}

long long nCr(int n, int r) {
    if (r < 0 || r > n) return 0;
    r = min(r, n - r);
    long long result = 1;
    for (int i = 0; i < r; i++) {
        result = result * (n - i) / (i + 1);
    }
    return result;
}

vector<vector<long long>> pascal(int n) {
    vector<vector<long long>> C(n + 1);
    for (int i = 0; i <= n; i++) {
        C[i].assign(i + 1, 1);
        for (int j = 1; j < i; j++) {
            C[i][j] = C[i - 1][j - 1] + C[i - 1][j];
        }
    }
    return C;
}

long long power(long long base, long long exp, long long mod) {
    long long result = 1;
    base %= mod;
    while (exp > 0) {
        if (exp & 1) result = result * base % mod;
        base = base * base % mod;
        exp >>= 1;
    }
    return result;
}

void buildFactorials(int maxN, long long mod, vector<long long>& fact, vector<long long>& invFact) {
    fact.assign(maxN + 1, 1);
    invFact.assign(maxN + 1, 1);
    for (int i = 1; i <= maxN; i++) {
        fact[i] = fact[i - 1] * i % mod;
    }
    for (int i = 0; i <= maxN; i++) {
        invFact[i] = power(fact[i], mod - 2, mod);
    }
}

long long nCrMod(int n, int r, const vector<long long>& fact, const vector<long long>& invFact, long long mod) {
    if (r < 0 || r > n) return 0;
    return fact[n] * invFact[r] % mod * invFact[n - r] % mod;
}

int main() {
    cout << "nPr(4, 2) = " << nPr(4, 2) << endl;
    cout << "nCr(4, 2) = " << nCr(4, 2) << endl;
    cout << "nCr(7, 3) = " << nCr(7, 3) << endl;
    vector<vector<long long>> C = pascal(4);
    cout << "row 4:";
    for (long long v : C[4]) cout << " " << v;
    cout << endl;
    vector<long long> fact, invFact;
    buildFactorials(5, 7, fact, invFact);
    cout << "C(5, 2) mod 7 = " << nCrMod(5, 2, fact, invFact, 7) << endl;
    const long long MOD = 1000000007;
    buildFactorials(1000, MOD, fact, invFact);
    cout << "C(1000, 500) mod 1e9+7 = " << nCrMod(1000, 500, fact, invFact, MOD) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    static long nPr(int n, int r) {
        if (r < 0 || r > n) return 0;
        long result = 1;
        for (int i = 0; i < r; i++) {
            result *= (n - i);
        }
        return result;
    }

    static long nCr(int n, int r) {
        if (r < 0 || r > n) return 0;
        r = Math.min(r, n - r);
        long result = 1;
        for (int i = 0; i < r; i++) {
            result = result * (n - i) / (i + 1);
        }
        return result;
    }

    static long[][] pascal(int n) {
        long[][] C = new long[n + 1][];
        for (int i = 0; i <= n; i++) {
            C[i] = new long[i + 1];
            C[i][0] = 1;
            C[i][i] = 1;
            for (int j = 1; j < i; j++) {
                C[i][j] = C[i - 1][j - 1] + C[i - 1][j];
            }
        }
        return C;
    }

    static long power(long base, long exp, long mod) {
        long result = 1;
        base %= mod;
        while (exp > 0) {
            if ((exp & 1) == 1) result = result * base % mod;
            base = base * base % mod;
            exp >>= 1;
        }
        return result;
    }

    static long[][] buildFactorials(int maxN, long mod) {
        long[] fact = new long[maxN + 1];
        long[] invFact = new long[maxN + 1];
        fact[0] = 1;
        for (int i = 1; i <= maxN; i++) {
            fact[i] = fact[i - 1] * i % mod;
        }
        for (int i = 0; i <= maxN; i++) {
            invFact[i] = power(fact[i], mod - 2, mod);
        }
        return new long[][]{fact, invFact};
    }

    static long nCrMod(int n, int r, long[] fact, long[] invFact, long mod) {
        if (r < 0 || r > n) return 0;
        return fact[n] * invFact[r] % mod * invFact[n - r] % mod;
    }

    public static void main(String[] args) {
        System.out.println("nPr(4, 2) = " + nPr(4, 2));
        System.out.println("nCr(4, 2) = " + nCr(4, 2));
        System.out.println("nCr(7, 3) = " + nCr(7, 3));
        long[][] C = pascal(4);
        StringBuilder row = new StringBuilder("row 4:");
        for (long v : C[4]) row.append(" ").append(v);
        System.out.println(row);
        long[][] small = buildFactorials(5, 7);
        System.out.println("C(5, 2) mod 7 = " + nCrMod(5, 2, small[0], small[1], 7));
        final long MOD = 1000000007L;
        long[][] big = buildFactorials(1000, MOD);
        System.out.println("C(1000, 500) mod 1e9+7 = " + nCrMod(1000, 500, big[0], big[1], MOD));
    }
}
```

**python**

```python
def nPr(n, r):
    if r < 0 or r > n:
        return 0
    result = 1
    for i in range(r):
        result *= n - i
    return result


def nCr(n, r):
    if r < 0 or r > n:
        return 0
    r = min(r, n - r)
    result = 1
    for i in range(r):
        result = result * (n - i) // (i + 1)
    return result


def pascal(n):
    C = []
    for i in range(n + 1):
        row = [1] * (i + 1)
        for j in range(1, i):
            row[j] = C[i - 1][j - 1] + C[i - 1][j]
        C.append(row)
    return C


def power(base, exp, mod):
    result = 1
    base %= mod
    while exp > 0:
        if exp & 1:
            result = result * base % mod
        base = base * base % mod
        exp >>= 1
    return result


def build_factorials(max_n, mod):
    fact = [1] * (max_n + 1)
    for i in range(1, max_n + 1):
        fact[i] = fact[i - 1] * i % mod
    inv_fact = [power(f, mod - 2, mod) for f in fact]
    return fact, inv_fact


def nCr_mod(n, r, fact, inv_fact, mod):
    if r < 0 or r > n:
        return 0
    return fact[n] * inv_fact[r] % mod * inv_fact[n - r] % mod


if __name__ == "__main__":
    print("nPr(4, 2) =", nPr(4, 2))
    print("nCr(4, 2) =", nCr(4, 2))
    print("nCr(7, 3) =", nCr(7, 3))
    C = pascal(4)
    print("row 4:", " ".join(str(v) for v in C[4]))
    fact, inv_fact = build_factorials(5, 7)
    print("C(5, 2) mod 7 =", nCr_mod(5, 2, fact, inv_fact, 7))
    MOD = 1000000007
    fact, inv_fact = build_factorials(1000, MOD)
    print("C(1000, 500) mod 1e9+7 =", nCr_mod(1000, 500, fact, inv_fact, MOD))
```

**csharp**

```csharp
using System;

public class Program
{
    static long NPr(int n, int r)
    {
        if (r < 0 || r > n) return 0;
        long result = 1;
        for (int i = 0; i < r; i++)
        {
            result *= (n - i);
        }
        return result;
    }

    static long NCr(int n, int r)
    {
        if (r < 0 || r > n) return 0;
        r = Math.Min(r, n - r);
        long result = 1;
        for (int i = 0; i < r; i++)
        {
            result = result * (n - i) / (i + 1);
        }
        return result;
    }

    static long[][] Pascal(int n)
    {
        long[][] C = new long[n + 1][];
        for (int i = 0; i <= n; i++)
        {
            C[i] = new long[i + 1];
            C[i][0] = 1;
            C[i][i] = 1;
            for (int j = 1; j < i; j++)
            {
                C[i][j] = C[i - 1][j - 1] + C[i - 1][j];
            }
        }
        return C;
    }

    static long Power(long baseValue, long exp, long mod)
    {
        long result = 1;
        baseValue %= mod;
        while (exp > 0)
        {
            if ((exp & 1) == 1) result = result * baseValue % mod;
            baseValue = baseValue * baseValue % mod;
            exp >>= 1;
        }
        return result;
    }

    static void BuildFactorials(int maxN, long mod, out long[] fact, out long[] invFact)
    {
        fact = new long[maxN + 1];
        invFact = new long[maxN + 1];
        fact[0] = 1;
        for (int i = 1; i <= maxN; i++)
        {
            fact[i] = fact[i - 1] * i % mod;
        }
        for (int i = 0; i <= maxN; i++)
        {
            invFact[i] = Power(fact[i], mod - 2, mod);
        }
    }

    static long NCrMod(int n, int r, long[] fact, long[] invFact, long mod)
    {
        if (r < 0 || r > n) return 0;
        return fact[n] * invFact[r] % mod * invFact[n - r] % mod;
    }

    static void Main()
    {
        Console.WriteLine("nPr(4, 2) = " + NPr(4, 2));
        Console.WriteLine("nCr(4, 2) = " + NCr(4, 2));
        Console.WriteLine("nCr(7, 3) = " + NCr(7, 3));
        long[][] C = Pascal(4);
        Console.WriteLine("row 4: " + string.Join(" ", C[4]));
        BuildFactorials(5, 7, out long[] fact, out long[] invFact);
        Console.WriteLine("C(5, 2) mod 7 = " + NCrMod(5, 2, fact, invFact, 7));
        const long MOD = 1000000007;
        BuildFactorials(1000, MOD, out fact, out invFact);
        Console.WriteLine("C(1000, 500) mod 1e9+7 = " + NCrMod(1000, 500, fact, invFact, MOD));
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

func nPr(n, r int) int64 {
	if r < 0 || r > n {
		return 0
	}
	var result int64 = 1
	for i := 0; i < r; i++ {
		result *= int64(n - i)
	}
	return result
}

func nCr(n, r int) int64 {
	if r < 0 || r > n {
		return 0
	}
	if n-r < r {
		r = n - r
	}
	var result int64 = 1
	for i := 0; i < r; i++ {
		result = result * int64(n-i) / int64(i+1)
	}
	return result
}

func pascal(n int) [][]int64 {
	C := make([][]int64, n+1)
	for i := 0; i <= n; i++ {
		C[i] = make([]int64, i+1)
		C[i][0] = 1
		C[i][i] = 1
		for j := 1; j < i; j++ {
			C[i][j] = C[i-1][j-1] + C[i-1][j]
		}
	}
	return C
}

func power(base, exp, mod int64) int64 {
	var result int64 = 1
	base %= mod
	for exp > 0 {
		if exp&1 == 1 {
			result = result * base % mod
		}
		base = base * base % mod
		exp >>= 1
	}
	return result
}

func buildFactorials(maxN int, mod int64) ([]int64, []int64) {
	fact := make([]int64, maxN+1)
	invFact := make([]int64, maxN+1)
	fact[0] = 1
	for i := 1; i <= maxN; i++ {
		fact[i] = fact[i-1] * int64(i) % mod
	}
	for i := 0; i <= maxN; i++ {
		invFact[i] = power(fact[i], mod-2, mod)
	}
	return fact, invFact
}

func nCrMod(n, r int, fact, invFact []int64, mod int64) int64 {
	if r < 0 || r > n {
		return 0
	}
	return fact[n] * invFact[r] % mod * invFact[n-r] % mod
}

func main() {
	fmt.Println("nPr(4, 2) =", nPr(4, 2))
	fmt.Println("nCr(4, 2) =", nCr(4, 2))
	fmt.Println("nCr(7, 3) =", nCr(7, 3))
	C := pascal(4)
	parts := make([]string, len(C[4]))
	for i, v := range C[4] {
		parts[i] = fmt.Sprint(v)
	}
	fmt.Println("row 4:", strings.Join(parts, " "))
	fact, invFact := buildFactorials(5, 7)
	fmt.Println("C(5, 2) mod 7 =", nCrMod(5, 2, fact, invFact, 7))
	const MOD int64 = 1000000007
	fact, invFact = buildFactorials(1000, MOD)
	fmt.Println("C(1000, 500) mod 1e9+7 =", nCrMod(1000, 500, fact, invFact, MOD))
}
```

- `nPr` multiplies the r factors n, n − 1 and so on down to n − r + 1. These are the choices for each place.
- `nCr` first sets r to the smaller of r and n − r. Then each step does `result * (n - i) / (i + 1)` in that order, so every division is exact.
- Both return 0 when r is below 0 or above n. There is no way to pick that many items.
- `pascal` puts 1 at both ends of every row. Each inside cell adds the two cells above it: `C[i - 1][j - 1] + C[i - 1][j]`.
- `power` squares the base and halves the exponent each round. So it needs only about log₂(exp) rounds.
- `buildFactorials` fills `fact` with i! mod p and `invFact` with the inverse of each one. `nCrMod` multiplies three stored values and takes the remainder after each multiply so nothing overflows.
- In `main` the program prints 12, 6 and 35. Then it prints row 4 as 1 4 6 4 1. Last it prints 3 for C(5, 2) mod 7 and 159835829 for C(1000, 500) mod 10^9 + 7. These match the hand work above.

> **Note:** `nCr` uses 64 bit integers. Its middle product overflows once n goes past about 61. For larger n use `nCrMod`, or big integers as Python does on its own.

## 10. Time and Space Complexity

Here n is the size of the set and r is how many we pick. For the modulo method N is the largest n we precompute and p is the prime.

| Approach | Time | Space | Why |
|---|---|---|---|
| Listing every ordered pick | O(nPr × r) | O(r) | writes out each of the nPr picks |
| nPr loop | O(r) | O(1) | one multiply per place |
| nCr loop | O(min(r, n − r)) | O(1) | symmetry keeps the loop short |
| Pascal table up to row n | O(n²) | O(n²) | about n²/2 cells, one addition each |
| Precompute factorials and inverses | O(N log p) | O(N) | one power call per inverse |
| nCrMod query | O(1) | O(1) | three lookups and multiplies |

The nCr loop does one multiply and one divide per step. Symmetry means it never runs more than n ÷ 2 steps.

The Pascal table fills about n²/2 cells with one addition each. If you only need row n you can keep a single row of size n + 1. That brings space down to O(n).

The precompute can drop to O(N + log p). Compute only invFact[N] with `power`. Then walk down with invFact[i − 1] = invFact[i] × i mod p. Each query after that is O(1).

## 11. Common Mistakes

These are the slips beginners make most often with counting.

- **Mixing up the two.** Using nCr when the order matters gives an answer that is too small. Fix: ask whether swapping two picks gives a different outcome.
- **Dividing too early.** `result * ((n - i) / (i + 1))` drops the remainder. Fix: multiply first and then divide.
- **Overflow.** 21! is already too big for a 64 bit integer. The nCr loop overflows once n passes about 61. Fix: use the modulo method or big integers.
- **Dividing under a modulo.** `fact[n] / (fact[r] * fact[n - r]) % p` gives wrong answers because the stored values are remainders. Fix: multiply by modular inverses.
- **Skipping the edge cases.** C(n, 0) = 1 and C(n, r) = 0 when r > n or r < 0. Fix: check them at the start of the function and remember that 0! = 1.
- **Not reducing after each multiply.** In `fact[n] * invFact[r] * invFact[n - r]` the first product can be close to 10^18. The next multiply then overflows. Fix: take `% mod` after every multiply.

## 12. When To Use It

Look for these signals in the problem statement.

- It asks **how many ways** something can be done, chosen or arranged.
- Words like **arrange**, **order** or **rank** point to permutations.
- Words like **choose**, **select** or **subset of size k** point to combinations.
- The answer is asked **modulo 10^9 + 7**. That hints at precomputed factorials and inverses.
- A grid walk allows only right and down moves. Every path is a choice of which moves go down.

![Decision: if the answer is modulo a prime use factorials and inverses, else if many values for small n are needed use Pascal triangle, else use the multiplicative loop](images/maths-geometry-permutations-combinations/10-when-to-use-18bcc3fd.png)

*Pick the method by the modulo and by how many values you need.*

### Classic Problems

- Unique Paths, LeetCode 62. An m × n grid needs m + n − 2 moves and you choose which m − 1 go down. So the answer is C(m + n − 2, m − 1) and a 3 × 3 grid gives C(4, 2) = 6.
- Pascal's Triangle, LeetCode 118 (build the rows with the identity)
- Pascal's Triangle II, LeetCode 119 (one row in O(r) space)
- Number of Ways to Reach a Position After Exactly k Steps, LeetCode 2400 (one nCr modulo 10^9 + 7)
- Count Sorted Vowel Strings, LeetCode 1641 (combinations with repetition, the answer is C(n + 4, 4))

## 13. Key Takeaways

- The multiplication principle is the base of all counting. A ways and then B ways gives A × B ways.
- A permutation counts orders. All n items line up in n! ways and r of them in nPr = n! ÷ (n − r)! ways.
- A combination counts groups. nCr = nPr ÷ r! because every group appears r! times among the orders.
- C(n, r) = C(n, n − r) and C(n, r) = C(n − 1, r − 1) + C(n − 1, r). The second rule builds Pascal's triangle with additions only.
- For an exact nCr multiply first and divide second with r = min(r, n − r). For an answer modulo a prime use factorials and modular inverses.
- With repeats allowed use n^r when order matters and C(n + r − 1, r) when it does not.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Permutations](https://leetcode.com/problems/permutations/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/permutations.md) |
| 2 | [Combinations](https://leetcode.com/problems/combinations/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Recursion%20And%20Backtracking/combinations.md) |
| 3 | [Unique Paths](https://leetcode.com/problems/unique-paths/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Dynamic%20Programming/unique-paths.md) |
