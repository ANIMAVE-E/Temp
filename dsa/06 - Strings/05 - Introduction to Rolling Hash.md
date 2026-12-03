# Introduction to Rolling Hash

*Strings › Rolling Hash*

> Learn the general rolling hash technique for updating a substring hash in O(1) as a window slides, and how double hashing reduces collision risk

Source: https://algorithmxlr8.io/dsa-topic/strings-rolling-hash

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/strings-rolling-hash-8f1c0228e3ad2d828f7e.mp4)

[![Video lesson](images/strings-rolling-hash/video-poster.webp)](https://media.algorithmxlr8.io/dsa/strings-rolling-hash-8f1c0228e3ad2d828f7e.mp4)

## Introduction

A **rolling hash** turns every window of a string into one number. When the window moves one step, that number is updated in **O(1)** time without reading the whole window again.

Think of the number 123. To get 234 you do not write it again from the start. You drop the 1 in front, shift 23 one place to the left and put 4 at the end. A rolling hash treats a string the same way, as a number written in a bigger base.

Comparing two substrings letter by letter costs O(m) for length m. Comparing two hash numbers costs O(1). That is why rolling hash sits behind **Rabin Karp** string matching and problems like Longest Duplicate Substring.

By the end you will be able to roll a hash across a string by hand and in code.

![String abcab with a window of length 3 over a, b, c and the hash of abc equal to 16](images/strings-rolling-hash/01-overview-33c6de18.png)

*A window of length 3 slides over abcab and every window gets one number.*

## 1. The Problem It Solves

Here is the example we will use through the whole doc. Take `s = "abcab"` and a window length `m = 3`. We want one number for every substring of length 3.

That number is called a **hash**. It is computed from the letters, and equal strings always get equal hashes. So comparing two numbers can stand in for comparing two strings.

A string of length n has n − m + 1 windows of length m. For abcab that is 5 − 3 + 1 = 3 windows: abc, bca and cab.

### The Naive Way

The first idea is to hash each window from scratch. You read all m letters of the window every time. Section 3 shows how these hash values are made.

| Window | Letters read | Hash |
|---|---|---|
| 1: abc | a, b, c | 16 |
| 2: bca | b, c, a | 97 |
| 3: cab | c, a, b | 88 |

![Three windows each hashed from scratch: abc gives 16, bca gives 97 and cab gives 88, for 9 letter reads in total](images/strings-rolling-hash/02-naive-9d154b48.png)

*The naive way reads every letter of every window again.*

### Why the Naive Way Is Slow

Each window costs O(m) and there are about n windows. The total is **O(n × m)**.

For a text of 10⁶ letters and a window of 10³ letters that is about 10⁹ letter reads. That is far too slow for an interview or contest time limit.

Yet neighbouring windows share almost everything. Window abc and window bca share b and c. Only one letter leaves and one letter enters.

## 2. The Core Idea

Look at how numbers work in base 10. To go from 123 to 234 you remove the leading 1, which is worth 1 × 100. Then you multiply what is left by 10 to shift it one place and add the new digit 4.

![123 minus 1 × 100 gives 23, times 10 gives 230, plus 4 gives 234](images/strings-rolling-hash/03-core-idea-72beab82.png)

*Going from 123 to 234 takes three small steps, not a full rewrite.*

A rolling hash treats a string the same way. Each letter becomes a digit and the whole window becomes a number in some base `B`. Sliding the window is then the same three steps: remove the old first digit, shift, then add the new last digit.

> 💡 **New hash = (old hash − outgoing × B^(m−1)) × B + incoming**, all taken mod P. Remove the letter that left, shift, then add the letter that entered.

Why is the result always right? Every letter that stays just moves one place up. Multiplying by B does exactly that to all of them at once, so the result equals the hash you would get from scratch.

Each slide is a fixed number of arithmetic steps, however long the window is. So every slide is O(1) and a full pass over the string is O(n).

## 3. Building a Polynomial Hash

First give each letter a small number called its **character value**. We use a = 1, b = 2, c = 3 and so on up to z = 26.

The **polynomial hash** of a window multiplies each letter by a power of the base B. The first letter gets the biggest power and the last letter gets B⁰ = 1.

`hash = (s[0] × B^(m−1) + s[1] × B^(m−2) + ... + s[m−1] × B^0) mod P`

Here `s[i]` is the character value of the letter at index i. `mod P` means the remainder after dividing by a fixed number P called the **modulus**.

### Hash of cab by Hand

Take B = 31 and P = 101. For cab the values are 3, 1 and 2. The weights are 31² = 961, 31¹ = 31 and 31⁰ = 1.

![c, a and b with weights 961, 31 and 1, giving 2916 and then 2916 mod 101 = 88](images/strings-rolling-hash/04-polynomial-c05bff3c.png)

*Each letter is multiplied by its place value, just like digits in a number.*

So hash(cab) = (3 × 961 + 1 × 31 + 2 × 1) mod 101 = 2916 mod 101 = **88**. The order of letters matters. The string acb gets 1056 mod 101 = 46 instead.

### Why We Take mod P

Without a limit the number grows like B^m. For a window of 20 letters 31²⁰ is already far bigger than a 64 bit integer can hold.

Taking the remainder mod P keeps every hash between 0 and P − 1. Addition, subtraction and multiplication all still work on remainders. So the rolling steps stay correct.

### Why Values Start at 1

If a were 0, a leading a would add nothing to the hash. Then "b" and "ab" would both hash to 2. Starting at 1 means every letter always adds something.

> **Note:** We use the small P = 101 only so the numbers fit on paper. Real code uses a large prime such as 1000000007.

## 4. The Rolling Update Formula

Say the current window starts at index i and its hash is H. After one slide the letter `s[i]` leaves and the letter `s[i + m]` enters.

- **Remove**: subtract `s[i] × B^(m−1)`. This was the share of the leaving letter.
- **Shift**: multiply what is left by B. Every remaining letter moves one place up.
- **Add**: add `s[i + m]`. The new letter takes the last place with weight B⁰ = 1.

![Old hash H minus outgoing × B^(m−1), then times B, then plus incoming gives the new hash](images/strings-rolling-hash/05-rolling-steps-9f5906e1.png)

*Remove, shift and add: three O(1) steps per slide.*

We call `B^(m−1) mod P` **powHigh**. It depends only on m, so we compute it once before the first slide. After that every slide is O(1).

### Keep the Hash Non Negative

After the subtraction the value can drop below 0. The `%` operator in C++, Java, C# and Go keeps that minus sign. For example `-36 % 101` gives −36 and not 65.

The fix is one line: if the result is negative, add P. In Python `%` already returns a value from 0 to P − 1, so the Python code does not need this check.

## 5. Step by Step Example

Let us roll the hash across `s = "abcab"` with `m = 3`, `B = 31` and `P = 101`. The character values are 1, 2, 3, 1, 2.

First compute powHigh = 31² mod 101 = 961 mod 101 = **52**. We reuse 52 on every slide.

### Hash the First Window

Window abc is built from scratch once. 1 × 961 + 2 × 31 + 3 × 1 = 1026, and 1026 mod 101 = **16** because 101 × 10 = 1010.

![Window a, b, c at indices 0 to 2 with 1 × 961 + 2 × 31 + 3 × 1 = 1026 and 1026 mod 101 = 16](images/strings-rolling-hash/06-dry-start-44fd234b.png)

*The first window is hashed once from scratch. Its hash is 16.*

### Slide to bca

The a at index 0 leaves and the a at index 3 enters. Both have value 1.

- Remove: 16 − 1 × 52 = −36. It is negative, so add 101 to get 65.
- Shift: 65 × 31 = 2015, and 2015 mod 101 = 96.
- Add: 96 + 1 = **97**.

![The a at index 0 leaves and the a at index 3 enters. The hash goes from 16 to 65 to 96 to 97.](images/strings-rolling-hash/07-slide-1-46383e77.png)

*Slide 1: a leaves, a enters and the hash becomes 97.*

Check from scratch: 2 × 961 + 3 × 31 + 1 = 2016, and 2016 mod 101 = 97. It matches.

### Slide to cab

The b at index 1 leaves and the b at index 4 enters. Both have value 2.

- Remove: 97 − 2 × 52 = −7. Add 101 to get 94.
- Shift: 94 × 31 = 2914, and 2914 mod 101 = 86.
- Add: 86 + 2 = **88**.

![Index 0 is done. The b at index 1 leaves and the b at index 4 enters. The hash goes from 97 to 94 to 86 to 88.](images/strings-rolling-hash/08-slide-2-df25a3be.png)

*Slide 2: b leaves, b enters and the hash becomes 88.*

Check: 3 × 961 + 1 × 31 + 2 = 2916, and 2916 mod 101 = 88. This is the same 88 we got for cab in section 3.

| Step | Window (indices) | Leaves | Enters | Work | Hash |
|---|---|---|---|---|---|
| 0 | 0 to 2: abc | none | a, b, c | 1026 mod 101 | 16 |
| 1 | 1 to 3: bca | a = 1 | a = 1 | 16 − 52 → 65, × 31 → 96, + 1 | 97 |
| 2 | 2 to 4: cab | b = 2 | b = 2 | 97 − 104 → 94, × 31 → 86, + 2 | 88 |

The three windows hash to **16, 97 and 88**. Each slide used only the old hash, powHigh and the two letters at the edges. The letters in the middle were never read again.

## 6. Prefix Hashes for Any Substring

Rolling works when every window has the same length. Many problems need the hash of any substring `s[l..r]` instead. A **prefix hash** array answers each such question in O(1).

`prefixHash[i]` is the hash of the first i letters, so `prefixHash[0] = 0`. Each next value is the previous one times B plus the next letter. A second array `power[i]` stores B^i mod P.

![prefixHash for abcab is 0, 1, 33, 16, 93, 57 and power is 1, 31, 52, 97, 78, 95](images/strings-rolling-hash/09-prefix-e91824dd.png)

*One O(n) pass fills both arrays.*

For example `prefixHash[2]` = 1 × 31 + 2 = 33. Next `prefixHash[4]` = (16 × 31 + 1) mod 101 = 497 mod 101 = 93.

### Cut Out a Substring

`prefixHash[r + 1]` holds the letters from index 0 to r. Inside it the first l letters have been shifted up by r − l + 1 places. So we multiply `prefixHash[l]` by `power[r − l + 1]` and subtract it.

> 💡 **hash(s[l..r]) = prefixHash[r + 1] − prefixHash[l] × power[r − l + 1]**, taken mod P and made non negative.

This is like a prefix sum range query. The only difference is that the left part must be shifted up before you subtract it.

Take bca with l = 1 and r = 3. Its length is 3, so we need power[3] = 97.

![prefixHash4 = 93 minus prefixHash1 × power3 gives 93 − 1 × 97 = −4, plus 101 gives 97, the hash of bca](images/strings-rolling-hash/10-substring-query-662c9d46.png)

*The hash of bca comes out as 97, the same as the rolling result.*

93 − 1 × 97 = −4, and −4 + 101 = **97**. That is the same 97 that the rolling update gave for bca.

The two copies of ab also match. `substringHash(0, 1)` is 33. `substringHash(3, 4)` is 57 − (16 × 52 mod 101) = 57 − 24 = 33.

## 7. Choosing the Base and Modulus

Two different strings can still end up with the same hash. This is called a **collision**. With P = 101 there are only 101 possible values, and abc and aek both hash to 16.

- **Pick P large.** Primes like 1000000007 and 998244353 are common. Both are below 2³⁰, so the product of two values below P fits in a 64 bit integer.
- **Pick P prime.** With a composite P some power of B can become 0. For example with P = 100 and B = 10 we get 10² mod 100 = 0, so the first letter of a 3 letter window stops counting. A prime P never lets this happen.
- **Pick B bigger than the largest character value** and smaller than P. With values from 1 to 26 a base like 31 or 131 works.

### How Likely Is a Collision

For two different random strings the chance that their hashes match is about 1 in P. With P = 1000000007 that is about one in a billion.

But a problem often compares many hashes at once. With 10⁵ hashes in a set there are about 5 × 10⁹ pairs. With one modulus near 10⁹ you should expect around 5 false matches. This is called the **birthday effect**.

### Double Hashing

**Double hashing** runs two rolling hashes at the same time with different (B, P) pairs. Our code uses (131, 1000000007) and (137, 998244353). Two substrings count as equal only when both hashes match.

![Decision: if the first hashes differ the substrings differ, if the second hashes differ they differ, and only when both match are they treated as equal](images/strings-rolling-hash/11-double-hash-48c0490e.png)

*A match needs both hashes to agree.*

For one pair of strings the chance of a false match drops to about 1 in 10¹⁸. The cost is twice the arithmetic, and each query is still O(1).

> **Note:** Contest tests are sometimes built to break well known (B, P) pairs. Use double hashing there, or pick B at random when the program starts.

## 8. Code Implementation

`rollHash` does one slide. `windowHashes` returns the hash of every window of length m. `RollingHash` builds the prefix hash and power arrays and answers `substringHash(l, r)`. `DoubleHash` wraps two of them, and `equalSubstrings` compares two substrings with both.

C# uses PascalCase method names and calls the base parameter `baseValue` because `base` is a keyword there. Python uses snake_case names.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <utility>
#include <vector>
using namespace std;

long long charValue(char c) {
    return c - 'a' + 1;
}

long long rollHash(long long currentHash, long long outgoing, long long incoming,
                   long long powHigh, long long B, long long P) {
    long long h = (currentHash - outgoing * powHigh % P) % P;
    if (h < 0) h += P;
    h = h * B % P;
    h = (h + incoming) % P;
    return h;
}

vector<long long> windowHashes(const string& s, int m, long long B, long long P) {
    vector<long long> result;
    int n = s.size();
    if (m > n) return result;
    long long powHigh = 1;
    for (int i = 0; i < m - 1; i++) {
        powHigh = powHigh * B % P;
    }
    long long h = 0;
    for (int i = 0; i < m; i++) {
        h = (h * B + charValue(s[i])) % P;
    }
    result.push_back(h);
    for (int i = m; i < n; i++) {
        h = rollHash(h, charValue(s[i - m]), charValue(s[i]), powHigh, B, P);
        result.push_back(h);
    }
    return result;
}

class RollingHash {
    vector<long long> prefixHash;
    vector<long long> power;
    long long B, P;

public:
    RollingHash(const string& s, long long base, long long mod) : B(base), P(mod) {
        int n = s.size();
        prefixHash.assign(n + 1, 0);
        power.assign(n + 1, 1);
        for (int i = 0; i < n; i++) {
            prefixHash[i + 1] = (prefixHash[i] * B + charValue(s[i])) % P;
            power[i + 1] = power[i] * B % P;
        }
    }

    long long substringHash(int l, int r) const {
        long long high = prefixHash[r + 1];
        long long low = prefixHash[l] * power[r - l + 1] % P;
        long long result = (high - low) % P;
        if (result < 0) result += P;
        return result;
    }
};

struct DoubleHash {
    RollingHash h1, h2;

    DoubleHash(const string& s) : h1(s, 131, 1000000007), h2(s, 137, 998244353) {}

    pair<long long, long long> substringHash(int l, int r) const {
        return {h1.substringHash(l, r), h2.substringHash(l, r)};
    }
};

bool equalSubstrings(const DoubleHash& dh, int l1, int r1, int l2, int r2) {
    return dh.substringHash(l1, r1) == dh.substringHash(l2, r2);
}

int main() {
    string s = "abcab";
    for (long long h : windowHashes(s, 3, 31, 101)) {
        cout << h << " ";
    }
    cout << endl;
    RollingHash rh(s, 31, 101);
    cout << rh.substringHash(1, 3) << endl;
    cout << rh.substringHash(0, 1) << " " << rh.substringHash(3, 4) << endl;
    DoubleHash dh(s);
    cout << boolalpha << equalSubstrings(dh, 0, 1, 3, 4) << endl;
    cout << equalSubstrings(dh, 0, 2, 1, 3) << endl;
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.List;

public class Main {
    static long charValue(char c) {
        return c - 'a' + 1;
    }

    static long rollHash(long currentHash, long outgoing, long incoming,
                         long powHigh, long B, long P) {
        long h = (currentHash - outgoing * powHigh % P) % P;
        if (h < 0) h += P;
        h = h * B % P;
        h = (h + incoming) % P;
        return h;
    }

    static List<Long> windowHashes(String s, int m, long B, long P) {
        List<Long> result = new ArrayList<>();
        int n = s.length();
        if (m > n) return result;
        long powHigh = 1;
        for (int i = 0; i < m - 1; i++) {
            powHigh = powHigh * B % P;
        }
        long h = 0;
        for (int i = 0; i < m; i++) {
            h = (h * B + charValue(s.charAt(i))) % P;
        }
        result.add(h);
        for (int i = m; i < n; i++) {
            h = rollHash(h, charValue(s.charAt(i - m)), charValue(s.charAt(i)), powHigh, B, P);
            result.add(h);
        }
        return result;
    }

    static class RollingHash {
        long[] prefixHash;
        long[] power;
        long B, P;

        RollingHash(String s, long base, long mod) {
            B = base;
            P = mod;
            int n = s.length();
            prefixHash = new long[n + 1];
            power = new long[n + 1];
            power[0] = 1;
            for (int i = 0; i < n; i++) {
                prefixHash[i + 1] = (prefixHash[i] * B + charValue(s.charAt(i))) % P;
                power[i + 1] = power[i] * B % P;
            }
        }

        long substringHash(int l, int r) {
            long high = prefixHash[r + 1];
            long low = prefixHash[l] * power[r - l + 1] % P;
            long result = (high - low) % P;
            if (result < 0) result += P;
            return result;
        }
    }

    static class DoubleHash {
        RollingHash h1, h2;

        DoubleHash(String s) {
            h1 = new RollingHash(s, 131, 1000000007);
            h2 = new RollingHash(s, 137, 998244353);
        }

        long[] substringHash(int l, int r) {
            return new long[]{h1.substringHash(l, r), h2.substringHash(l, r)};
        }
    }

    static boolean equalSubstrings(DoubleHash dh, int l1, int r1, int l2, int r2) {
        long[] a = dh.substringHash(l1, r1);
        long[] b = dh.substringHash(l2, r2);
        return a[0] == b[0] && a[1] == b[1];
    }

    public static void main(String[] args) {
        String s = "abcab";
        for (long h : windowHashes(s, 3, 31, 101)) {
            System.out.print(h + " ");
        }
        System.out.println();
        RollingHash rh = new RollingHash(s, 31, 101);
        System.out.println(rh.substringHash(1, 3));
        System.out.println(rh.substringHash(0, 1) + " " + rh.substringHash(3, 4));
        DoubleHash dh = new DoubleHash(s);
        System.out.println(equalSubstrings(dh, 0, 1, 3, 4));
        System.out.println(equalSubstrings(dh, 0, 2, 1, 3));
    }
}
```

**python**

```python
def char_value(c):
    return ord(c) - ord('a') + 1


def roll_hash(current_hash, outgoing, incoming, pow_high, B, P):
    h = (current_hash - outgoing * pow_high) % P
    h = h * B % P
    h = (h + incoming) % P
    return h


def window_hashes(s, m, B, P):
    result = []
    n = len(s)
    if m > n:
        return result
    pow_high = 1
    for _ in range(m - 1):
        pow_high = pow_high * B % P
    h = 0
    for i in range(m):
        h = (h * B + char_value(s[i])) % P
    result.append(h)
    for i in range(m, n):
        h = roll_hash(h, char_value(s[i - m]), char_value(s[i]), pow_high, B, P)
        result.append(h)
    return result


class RollingHash:
    def __init__(self, s, base, mod):
        self.B = base
        self.P = mod
        n = len(s)
        self.prefix_hash = [0] * (n + 1)
        self.power = [1] * (n + 1)
        for i in range(n):
            self.prefix_hash[i + 1] = (self.prefix_hash[i] * self.B + char_value(s[i])) % self.P
            self.power[i + 1] = self.power[i] * self.B % self.P

    def substring_hash(self, l, r):
        high = self.prefix_hash[r + 1]
        low = self.prefix_hash[l] * self.power[r - l + 1] % self.P
        return (high - low) % self.P


class DoubleHash:
    def __init__(self, s):
        self.h1 = RollingHash(s, 131, 1000000007)
        self.h2 = RollingHash(s, 137, 998244353)

    def substring_hash(self, l, r):
        return (self.h1.substring_hash(l, r), self.h2.substring_hash(l, r))


def equal_substrings(dh, l1, r1, l2, r2):
    return dh.substring_hash(l1, r1) == dh.substring_hash(l2, r2)


if __name__ == "__main__":
    s = "abcab"
    print(" ".join(str(h) for h in window_hashes(s, 3, 31, 101)))
    rh = RollingHash(s, 31, 101)
    print(rh.substring_hash(1, 3))
    print(rh.substring_hash(0, 1), rh.substring_hash(3, 4))
    dh = DoubleHash(s)
    print("true" if equal_substrings(dh, 0, 1, 3, 4) else "false")
    print("true" if equal_substrings(dh, 0, 2, 1, 3) else "false")
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    static long CharValue(char c)
    {
        return c - 'a' + 1;
    }

    static long RollHash(long currentHash, long outgoing, long incoming,
                         long powHigh, long B, long P)
    {
        long h = (currentHash - outgoing * powHigh % P) % P;
        if (h < 0) h += P;
        h = h * B % P;
        h = (h + incoming) % P;
        return h;
    }

    static List<long> WindowHashes(string s, int m, long B, long P)
    {
        var result = new List<long>();
        int n = s.Length;
        if (m > n) return result;
        long powHigh = 1;
        for (int i = 0; i < m - 1; i++)
        {
            powHigh = powHigh * B % P;
        }
        long h = 0;
        for (int i = 0; i < m; i++)
        {
            h = (h * B + CharValue(s[i])) % P;
        }
        result.Add(h);
        for (int i = m; i < n; i++)
        {
            h = RollHash(h, CharValue(s[i - m]), CharValue(s[i]), powHigh, B, P);
            result.Add(h);
        }
        return result;
    }

    class RollingHash
    {
        private readonly long[] prefixHash;
        private readonly long[] power;
        private readonly long B, P;

        public RollingHash(string s, long baseValue, long mod)
        {
            B = baseValue;
            P = mod;
            int n = s.Length;
            prefixHash = new long[n + 1];
            power = new long[n + 1];
            power[0] = 1;
            for (int i = 0; i < n; i++)
            {
                prefixHash[i + 1] = (prefixHash[i] * B + CharValue(s[i])) % P;
                power[i + 1] = power[i] * B % P;
            }
        }

        public long SubstringHash(int l, int r)
        {
            long high = prefixHash[r + 1];
            long low = prefixHash[l] * power[r - l + 1] % P;
            long result = (high - low) % P;
            if (result < 0) result += P;
            return result;
        }
    }

    class DoubleHash
    {
        private readonly RollingHash h1, h2;

        public DoubleHash(string s)
        {
            h1 = new RollingHash(s, 131, 1000000007);
            h2 = new RollingHash(s, 137, 998244353);
        }

        public (long, long) SubstringHash(int l, int r)
        {
            return (h1.SubstringHash(l, r), h2.SubstringHash(l, r));
        }
    }

    static bool EqualSubstrings(DoubleHash dh, int l1, int r1, int l2, int r2)
    {
        return dh.SubstringHash(l1, r1) == dh.SubstringHash(l2, r2);
    }

    static void Main()
    {
        string s = "abcab";
        foreach (long h in WindowHashes(s, 3, 31, 101))
        {
            Console.Write(h + " ");
        }
        Console.WriteLine();
        var rh = new RollingHash(s, 31, 101);
        Console.WriteLine(rh.SubstringHash(1, 3));
        Console.WriteLine(rh.SubstringHash(0, 1) + " " + rh.SubstringHash(3, 4));
        var dh = new DoubleHash(s);
        Console.WriteLine(EqualSubstrings(dh, 0, 1, 3, 4) ? "true" : "false");
        Console.WriteLine(EqualSubstrings(dh, 0, 2, 1, 3) ? "true" : "false");
    }
}
```

**go**

```go
package main

import "fmt"

func charValue(c byte) int64 {
	return int64(c-'a') + 1
}

func rollHash(currentHash, outgoing, incoming, powHigh, B, P int64) int64 {
	h := (currentHash - outgoing*powHigh%P) % P
	if h < 0 {
		h += P
	}
	h = h * B % P
	h = (h + incoming) % P
	return h
}

func windowHashes(s string, m int, B, P int64) []int64 {
	result := []int64{}
	n := len(s)
	if m > n {
		return result
	}
	powHigh := int64(1)
	for i := 0; i < m-1; i++ {
		powHigh = powHigh * B % P
	}
	h := int64(0)
	for i := 0; i < m; i++ {
		h = (h*B + charValue(s[i])) % P
	}
	result = append(result, h)
	for i := m; i < n; i++ {
		h = rollHash(h, charValue(s[i-m]), charValue(s[i]), powHigh, B, P)
		result = append(result, h)
	}
	return result
}

type RollingHash struct {
	prefixHash []int64
	power      []int64
	B, P       int64
}

func newRollingHash(s string, base, mod int64) *RollingHash {
	n := len(s)
	rh := &RollingHash{
		prefixHash: make([]int64, n+1),
		power:      make([]int64, n+1),
		B:          base,
		P:          mod,
	}
	rh.power[0] = 1
	for i := 0; i < n; i++ {
		rh.prefixHash[i+1] = (rh.prefixHash[i]*rh.B + charValue(s[i])) % rh.P
		rh.power[i+1] = rh.power[i] * rh.B % rh.P
	}
	return rh
}

func (rh *RollingHash) substringHash(l, r int) int64 {
	high := rh.prefixHash[r+1]
	low := rh.prefixHash[l] * rh.power[r-l+1] % rh.P
	result := (high - low) % rh.P
	if result < 0 {
		result += rh.P
	}
	return result
}

type DoubleHash struct {
	h1, h2 *RollingHash
}

func newDoubleHash(s string) *DoubleHash {
	return &DoubleHash{
		h1: newRollingHash(s, 131, 1000000007),
		h2: newRollingHash(s, 137, 998244353),
	}
}

func (dh *DoubleHash) substringHash(l, r int) (int64, int64) {
	return dh.h1.substringHash(l, r), dh.h2.substringHash(l, r)
}

func equalSubstrings(dh *DoubleHash, l1, r1, l2, r2 int) bool {
	a1, a2 := dh.substringHash(l1, r1)
	b1, b2 := dh.substringHash(l2, r2)
	return a1 == b1 && a2 == b2
}

func main() {
	s := "abcab"
	for _, h := range windowHashes(s, 3, 31, 101) {
		fmt.Print(h, " ")
	}
	fmt.Println()
	rh := newRollingHash(s, 31, 101)
	fmt.Println(rh.substringHash(1, 3))
	fmt.Println(rh.substringHash(0, 1), rh.substringHash(3, 4))
	dh := newDoubleHash(s)
	fmt.Println(equalSubstrings(dh, 0, 1, 3, 4))
	fmt.Println(equalSubstrings(dh, 0, 2, 1, 3))
}
```

- `charValue` maps a to 1 and z to 26. No letter is worth 0.
- In `windowHashes` the first loop builds powHigh = B^(m−1) mod P once. The second loop hashes the first window from scratch.
- The last loop calls `rollHash` with `s[i − m]` as the letter that leaves and `s[i]` as the letter that enters. For abcab with m = 3, B = 31 and P = 101 it returns 16, 97 and 88.
- In `rollHash` the line `if (h < 0) h += P` fixes a negative remainder before the shift. Python does not need it.
- `prefixHash[i + 1] = (prefixHash[i] × B + charValue(s[i])) mod P` is the same shift and add used in rolling. `power[i + 1] = power[i] × B mod P` fills the powers.
- `substringHash` subtracts the shifted prefix. On abcab with B = 31 and P = 101 it returns 97 for (1, 3) and 33 for both (0, 1) and (3, 4).
- `equalSubstrings` returns true only when the first hashes match and the second hashes match too.
- `main` runs the abcab example. It prints 16 97 88, then 97, then 33 33, then true for the two copies of ab and false for abc against bca.

> **Note:** Every product in this code stays below P × P, which is under 2⁶⁰. Keep all hash values in 64 bit types like `long` or `int64`, never in a 32 bit `int`.

## 9. Applications

Once any two substrings can be compared in O(1), many string problems become a hash comparison plus a search.

### Pattern Matching With Rabin Karp

Hash the pattern once. Roll a window of the same length over the text and compare hashes. When two hashes match you compare the letters to be sure. This runs in O(n + m) on average.

### Longest Duplicate Substring

Binary search on the length L. For one L, put the hash of every window of length L into a set. If a hash shows up twice, a repeat of length L exists and you try a longer L. Otherwise you try a shorter one.

Each check is O(n) and there are O(log n) checks. The whole search is O(n log n).

### Longest Common Substring

The same binary search works for two strings of lengths n and k. For one L, put every window hash of the first string into a set and look up each window hash of the second. The total is O((n + k) log(min(n, k))).

### Rotation Check

Say s and t both have length n. Then t is a rotation of s exactly when t appears inside s + s. Slide a window of length n over s + s and compare each window hash with the hash of t. This takes O(n).

## 10. Time and Space Complexity

Let n be the length of the string and m the window length.

| Operation | Time | Space | Why |
|---|---|---|---|
| Naive hash of every window | O(n × m) | O(1) | m reads for each of n − m + 1 windows |
| Rolling over every window | O(n) | O(1) extra | O(m) for the first window, then O(1) per slide |
| Build prefixHash and power | O(n) | O(n) | One pass fills two arrays of n + 1 values |
| One substring hash query | O(1) | O(1) | Two lookups, one multiply, one subtract |
| Double hashing | 2 × the above | 2 × the above | Two independent hashes side by side |

Rolling across all windows costs O(m) for the first window. Then there are n − m slides of O(1) each, which adds up to O(n).

The prefix arrays spend O(n) memory to answer any substring query in O(1). If you only need windows of one length, plain rolling needs no arrays at all.

Equal hashes only mean the strings are *probably* equal. If you confirm every match letter by letter and there are many matches, the worst case grows back to O(n × m).

## 11. Common Mistakes

These are the bugs beginners hit most often with rolling hashes.

- **Forgetting the negative fix.** In C++, Java, C# and Go `(16 - 52) % 101` gives −36. Fix: add P whenever the result is below 0.
- **Mapping a letter to 0.** Then "b" and "ab" both hash to 2. Fix: start character values at 1.
- **Overflow.** Multiplying two values near 10⁹ in a 32 bit integer overflows. Fix: use 64 bit types and take mod after every multiply.
- **Recomputing B^(m−1) on every slide.** This turns each O(1) slide back into O(m) work. Fix: compute powHigh once before the loop.
- **Off by one in prefix hashes.** `prefixHash[i]` covers the first i letters, which is s[0..i − 1]. Fix: use `prefixHash[r + 1]` and `prefixHash[l]` for s[l..r].
- **Trusting one small hash.** A single modulus near 10⁹ can give false matches across many comparisons. Fix: use double hashing or check the letters on a match.

## 12. When To Use It

Look for these signals in the problem statement.

- You must compare many substrings with each other or find repeats among them.
- All windows have one fixed length, such as matching a pattern of length m.
- The answer length can be binary searched and each check needs fast substring equality.
- The strings are long, around 10⁵ letters or more. Then O(n × m) comparison is too slow.

![Decision: if many substrings are compared, roll the hash when windows have one fixed length and use prefix hashes otherwise](images/strings-rolling-hash/12-when-to-use-0c2b4e43.png)

*Fixed length windows roll. Any substring uses prefix hashes.*

### Classic Problems

- Find the Index of the First Occurrence in a String, LeetCode 28 (Rabin Karp)
- Repeated DNA Sequences, LeetCode 187 (fixed window of length 10)
- Longest Duplicate Substring, LeetCode 1044 (binary search on length plus rolling hash)
- Distinct Echo Substrings, LeetCode 1316 (compare the two halves with substring hashes)
- Find Substring With Given Hash Value, LeetCode 2156 (the first letter gets power 0, so roll from right to left)

## 13. Key Takeaways

- A rolling hash turns each window of a string into a number and updates it in O(1) when the window slides.
- The polynomial hash treats letters as digits in base B. The first letter gets B^(m−1) and the last gets B⁰, all taken mod P.
- One slide is three steps: subtract the outgoing letter times B^(m−1), multiply by B, then add the incoming letter.
- Prefix hashes and a power table give the hash of any substring in O(1) after O(n) setup.
- Start character values at 1, add P after a negative remainder and keep values in 64 bit integers.
- Equal hashes mean probably equal strings. Use a large prime P and double hashing when you make many comparisons.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Longest Duplicate Substring](https://leetcode.com/problems/longest-duplicate-substring/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Advanced%20Topics/longest-duplicate-substring.md) |
| 2 | [Distinct Echo Substrings](https://leetcode.com/problems/distinct-echo-substrings/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/distinct-echo-substrings.md) |
| 3 | [Find Substring With Given Hash Value](https://leetcode.com/problems/find-substring-with-given-hash-value/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/find-substring-with-given-hash-value.md) |
