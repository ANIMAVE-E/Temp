# Introduction to Rabin Karp

*Strings › Rabin Karp*

> Learn how Rabin Karp uses a rolling hash to find pattern matches in a string faster than naive comparison

Source: https://algorithmxlr8.io/dsa-topic/strings-rabin-karp

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/strings-rabin-karp-762d29c655035a1ea8ec.mp4)

[![Video lesson](images/strings-rabin-karp/video-poster.webp)](https://media.algorithmxlr8.io/dsa/strings-rabin-karp-762d29c655035a1ea8ec.mp4)

## Introduction

**Rabin Karp** is a string matching algorithm. It finds every place where a short string appears inside a longer string. The short string is the **pattern** and the long one is the **text**. Rabin Karp compares numbers called **hashes** before it compares any characters.

Think of looking for one book on a long shelf. Instead of reading every title letter by letter, you first glance at the colour of each spine. Only when the colour is right do you read the title, so most books are ruled out at a glance.

Finding a pattern in a text is one of the most common string tasks in interviews. Rabin Karp does it in **O(n + m)** average time, and unlike KMP it extends easily to many patterns at once and to finding repeated substrings.

By the end you will be able to search a text with a rolling hash and trace every step of it by hand.

![Text a b a b a b with a window of size 3 over a b a; the window hash 14 equals the hash of aba, 14](images/strings-rabin-karp/01-overview-72e65ac4.png)

*A window as long as the pattern slides over the text, and its hash is compared with the pattern hash.*

## 1. The Problem It Solves

Here is the example we will use through the whole doc. Given `text = "ababab"` and `pattern = "aba"`, find every index where the pattern starts. The answer is **[0, 2]**.

We call the text length `n` (here 6) and the pattern length `m` (here 3). A **window** is a block of m neighbouring characters of the text. There are n − m + 1 = 4 windows, starting at indices 0, 1, 2 and 3.

### The Naive Way

Try every start index and compare the window with the pattern character by character, stopping at the first mismatch. `matchAt` does one such check, and `main` calls it for every start index.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

bool matchAt(const string& text, const string& pattern, int start) {
    for (int j = 0; j < (int)pattern.size(); j++) {
        if (text[start + j] != pattern[j]) return false;
    }
    return true;
}

int main() {
    string text = "ababab";
    string pattern = "aba";
    int n = text.size();
    int m = pattern.size();
    for (int i = 0; i + m <= n; i++) {
        if (matchAt(text, pattern, i)) {
            cout << "Match at index " << i << "\n";
        }
    }
    return 0;
}
```

**java**

```java
public class Main {
    static boolean matchAt(String text, String pattern, int start) {
        for (int j = 0; j < pattern.length(); j++) {
            if (text.charAt(start + j) != pattern.charAt(j)) return false;
        }
        return true;
    }

    public static void main(String[] args) {
        String text = "ababab";
        String pattern = "aba";
        int n = text.length();
        int m = pattern.length();
        for (int i = 0; i + m <= n; i++) {
            if (matchAt(text, pattern, i)) {
                System.out.println("Match at index " + i);
            }
        }
    }
}
```

**python**

```python
def match_at(text, pattern, start):
    for j in range(len(pattern)):
        if text[start + j] != pattern[j]:
            return False
    return True


if __name__ == "__main__":
    text = "ababab"
    pattern = "aba"
    for i in range(len(text) - len(pattern) + 1):
        if match_at(text, pattern, i):
            print(f"Match at index {i}")
```

**csharp**

```csharp
using System;

class Program
{
    static bool MatchAt(string text, string pattern, int start)
    {
        for (int j = 0; j < pattern.Length; j++)
        {
            if (text[start + j] != pattern[j]) return false;
        }
        return true;
    }

    static void Main()
    {
        string text = "ababab";
        string pattern = "aba";
        int n = text.Length;
        int m = pattern.Length;
        for (int i = 0; i + m <= n; i++)
        {
            if (MatchAt(text, pattern, i))
            {
                Console.WriteLine("Match at index " + i);
            }
        }
    }
}
```

**go**

```go
package main

import "fmt"

func matchAt(text, pattern string, start int) bool {
	for j := 0; j < len(pattern); j++ {
		if text[start+j] != pattern[j] {
			return false
		}
	}
	return true
}

func main() {
	text := "ababab"
	pattern := "aba"
	for i := 0; i+len(pattern) <= len(text); i++ {
		if matchAt(text, pattern, i) {
			fmt.Println("Match at index", i)
		}
	}
}
```

| Start i | Window | Compares | Result |
|---|---|---|---|
| 0 | aba | 3 | match |
| 1 | bab | 1 (b ≠ a) | no |
| 2 | aba | 3 | match |
| 3 | bab | 1 (b ≠ a) | no |

That is 8 character compares, and the answer is [0, 2].

![Four windows compared from scratch: aba matches with 3 compares, bab fails after 1, aba matches with 3, bab fails after 1, 8 compares in total](images/strings-rabin-karp/02-naive-2911f2ea.png)

*The naive way starts again at every index: 4 windows, 8 compares.*

### Why the Naive Way Is Slow

Each of the n − m + 1 windows can cost up to m compares, so the worst case is **O(n × m)**.

The bad case is a text of a million `a`s and a pattern of a thousand `a`s followed by one `b`. At almost every start the first thousand characters match and only the last one fails, which adds up to about a billion compares.

## 2. The Core Idea

Give every string a number, its **hash**, computed by one fixed rule called a **hash function**. Equal strings always get equal hashes, because the rule sees the same characters in the same order.

Now turn this around. If the hash of a window is different from the hash of the pattern, the two strings are **definitely different**, and we skip the window after one number compare.

If the two hashes are equal, the strings are only **probably** equal. Two different strings can share a hash, and that is called a **collision**. Only in this case do we compare the characters to be sure.

![Decision: if the window hash differs from the pattern hash skip in O(1); if equal compare all m characters, equal means a real match, otherwise a collision](images/strings-rabin-karp/03-core-idea-0fa87082.png)

*Unequal hashes reject a window in O(1). Equal hashes are checked character by character.*

> 💡 **Hash first, verify second.** Compare characters only when the window hash equals the pattern hash.

Why is this fast? In most texts almost every window has a different hash from the pattern, so almost every window costs one number compare instead of up to m character compares.

One problem is left. Computing a window hash from scratch reads all m characters, which is O(m) per window again. The next two sections fix that with a hash that updates in O(1).

## 3. Turning a String Into a Number

Read the string like a number written in some **base**, which we call `BASE`. In base 10 the digits 3, 1, 4 mean 3 × 10² + 1 × 10 + 4 = 314. In a string each character is one digit, and the leftmost character has the highest place value.

For a string `s` of length m the hash is s[0] × BASE^(m − 1) + s[1] × BASE^(m − 2) + ... + s[m − 1] × BASE⁰. Here s[i] is the number for that character and BASE^k means BASE multiplied by itself k times.

Order matters in this rule. "ab" and "ba" get different numbers, because each character is multiplied by a different power of BASE.

For hand work we use small numbers: a = 1, b = 2 and `BASE = 31`. Then hash("aba") = 1 × 31² + 2 × 31 + 1 × 1 = 961 + 62 + 1 = 1024.

### Keeping the Number Small With Mod

These numbers grow very fast. With BASE = 256 a pattern of only 9 characters can pass 2⁶⁴, which no 64 bit integer can hold.

So we keep only the remainder after dividing by a number `MOD`, written **mod**. For hand work `MOD = 101`: 1024 mod 101 = **14**, because 101 × 10 = 1010 and 1024 − 1010 = 14.

![a b a with values 1, 2, 1 multiplied by 961, 31 and 1 gives 961 + 62 + 1 = 1024, and 1024 mod 101 = 14](images/strings-rabin-karp/04-string-as-number-8ce7aa73.png)

*Each character is a digit in base 31. The sum 1024 becomes 14 after mod 101.*

Taking mod after every multiply and add gives the same final remainder, so the numbers never grow big. Real code uses `BASE = 256` (one digit per byte value) and a large prime `MOD = 1000000007`.

> **Note:** The same hash can be built left to right with hash = hash × BASE + next character: 0 → 1 → 1 × 31 + 2 = 33 → 33 × 31 + 1 = 1024. This is exactly how the code builds it.

## 4. The Rolling Hash

A **rolling hash** is a hash you can update in O(1) when the window slides one step, instead of computing it again from all m characters.

When the window moves from start i to start i + 1, the character `text[i]` leaves on the left and `text[i + m]` enters on the right. The m − 1 characters in between stay.

### The Three Steps of a Roll

- **Remove**: subtract `text[i] × highOrder`. Here **`highOrder`** = BASE^(m − 1) mod MOD, the place value of the leftmost character.
- **Shift**: multiply by BASE, so every remaining character moves up one place.
- **Add**: add `text[i + m]` as the new last digit.

It works like turning the number 314 into 142. Remove the 3: 314 − 300 = 14. Shift: 14 × 10 = 140. Add the 2: 140 + 2 = 142.

### One Roll by Hand

Roll from "aba" (hash 14) to "bab". With m = 3, highOrder = 31² mod 101 = 961 mod 101 = 52. The leaving character is a = 1 and the entering character is b = 2.

| Step | Calculation | Result |
|---|---|---|
| Remove a | 14 − 1 × 52 = −38, then + 101 | 63 |
| Shift | 63 × 31 = 1953, mod 101 | 34 |
| Add b | 34 + 2 | 36 |

![Old hash 14, minus 1 × 52 gives 63, times 31 gives 34, plus 2 gives the new hash 36](images/strings-rabin-karp/05-roll-steps-436896de.png)

*Remove, shift, add: 14 becomes 36 in three O(1) steps.*

Check it directly: hash("bab") = 2 × 961 + 1 × 31 + 2 = 1955, and 1955 mod 101 = 36. The rolled value is correct.

> 💡 **newHash = (oldHash − leaving × highOrder) × BASE + entering**, all taken mod MOD. Every slide costs O(1), whatever m is.

> **Note:** The subtraction can go below zero, as 14 − 52 did. The % of a negative number is negative in C++, Java, C# and Go. So add MOD before taking % again.

## 5. Step by Step Example

Now run the whole search on `text = "ababab"` and `pattern = "aba"` with a = 1, b = 2, BASE = 31, MOD = 101 and highOrder = 52. We keep three things. `patternHash` is the hash of the pattern and `windowHash` is the hash of the current window. `matches` holds the start indices found so far.

### Hash the Pattern and First Window

`patternHash = 14`, as computed in section 3. The first window covers indices 0 to 2 and reads "aba". So `windowHash = 14` too. The hashes are equal, so we compare the characters one by one. All three are equal: a with a, b with b and a with a. It is a real match, and `matches = [0]`.

![First window a b a at indices 0 to 2 with hash 14, equal to the pattern hash, characters equal, match at 0](images/strings-rabin-karp/06-window-0-cc234905.png)

*Window 0: equal hashes and equal characters, a match.*

### Roll to Index 1

a at index 0 leaves and b at index 3 enters. `windowHash` becomes 36, exactly the roll from section 4. 36 ≠ 14, so the window "bab" is skipped without comparing any characters.

![Window b a b at indices 1 to 3: a leaves, b enters, hash 14 becomes 36, not equal to 14, skip](images/strings-rabin-karp/07-window-1-a1d5a742.png)

*Window 1: hash 36 ≠ 14, rejected in O(1).*

### Roll to Index 2

b at index 1 leaves and a at index 4 enters. Remove: 36 − 2 × 52 = −68, then + 101 = 33. Shift: 33 × 31 = 1023, and 1023 mod 101 = 13. Add: 13 + 1 = 14.

14 equals `patternHash` and the characters match too. So `matches = [0, 2]`.

![Window a b a at indices 2 to 4. b leaves and a enters. The hash 36 becomes 14, which equals the pattern hash. Match at 2](images/strings-rabin-karp/08-window-2-33b2c669.png)

*Window 2: the hash is back to 14 and the characters match.*

### Roll to Index 3

a at index 2 leaves and b at index 5 enters. Remove: 14 − 1 × 52 = −38, then + 101 = 63. Shift: 63 × 31 mod 101 = 34. Add: 34 + 2 = 36. 36 ≠ 14, skip.

This was the last window, because it ends at index 5, the end of the text.

![Window b a b at indices 3 to 5. a leaves and b enters. The hash 14 becomes 36 and the window is skipped. Matches are 0 and 2](images/strings-rabin-karp/09-window-3-8ea2bf35.png)

*Window 3: hash 36, skipped. The search ends with matches 0 and 2.*

| Step | Window (indices) | Leaves | Enters | windowHash | Equal to 14? | matches |
|---|---|---|---|---|---|---|
| 0 | 0 to 2: aba | none | a, b, a | 14 | yes, chars equal | [0] |
| 1 | 1 to 3: bab | a | b | 36 | no | [0] |
| 2 | 2 to 4: aba | b | a | 14 | yes, chars equal | [0, 2] |
| 3 | 3 to 5: bab | a | b | 36 | no | [0, 2] |

The answer is **[0, 2]**, the same as the naive way. Characters were compared only for the 2 windows whose hash matched. The other 2 windows were rejected by one number compare each.

The code in section 7 uses BASE = 256, MOD = 1000000007 and the real character codes, so its hash values are much bigger. The steps are the same and it also returns [0, 2].

## 6. Hash Collisions

MOD squeezes huge numbers into only MOD possible remainders, 0 to MOD − 1. There are far more strings than remainders, so some different strings must share a hash. This is a **collision**.

With our small MOD = 101 a collision is easy to find. hash("eec") = 5 × 961 + 5 × 31 + 3 = 4805 + 155 + 3 = 4963, and 4963 mod 101 = 14, the same as "aba".

Search for "aba" in the text "eecaba". At index 0 the window "eec" has hash 14, equal to the pattern hash. The character check fails at once because e ≠ a. So index 0 is not reported. The only real match is at index 3.

![Window e e c at indices 0 to 2 has hash 4963 mod 101 = 14, the same as aba, but e is not a, a collision](images/strings-rabin-karp/10-collision-d82e6675.png)

*Same hash, different string: the character check catches the collision.*

> 💡 A hash match is a **candidate**, never a proof. Always compare the characters before you report a match.

### Choosing BASE and MOD

- **MOD**: use a large prime such as 1000000007. With MOD = 101 collisions are common. With about a billion remainders, two different random windows share a hash with a chance of about 1 in a billion.
- **BASE**: make it bigger than the largest character value you use, such as 256 for raw bytes, or 31 when letters are mapped to 1 to 26.
- **Position must count**: a hash that only adds character codes gives "ab" = 97 + 98 = 195 and "ba" = 98 + 97 = 195. Multiplying by powers of BASE gives each position its own weight.
- **Double hashing**: when you cannot afford to verify every hit, compute two hashes with two different MOD values and treat windows as equal only when both agree. A collision then becomes far less likely.

## 7. Code Implementation

`rabinKarp` returns every start index where `pattern` occurs in `text`, in increasing order. It returns an empty list when the pattern is empty or longer than the text.

C# uses PascalCase (`RabinKarp`) and Python uses snake_case (`rabin_karp`, `high_order`). Characters are used by their codes: `ord(c)` in Python, the byte value in Go and the char value in the other languages.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

const long long BASE = 256;
const long long MOD = 1000000007;

vector<int> rabinKarp(const string& text, const string& pattern) {
    int n = text.size();
    int m = pattern.size();
    vector<int> matches;
    if (m == 0 || m > n) return matches;
    long long patternHash = 0;
    long long windowHash = 0;
    long long highOrder = 1;
    for (int i = 0; i < m - 1; i++) {
        highOrder = (highOrder * BASE) % MOD;
    }
    for (int i = 0; i < m; i++) {
        patternHash = (patternHash * BASE + pattern[i]) % MOD;
        windowHash = (windowHash * BASE + text[i]) % MOD;
    }
    for (int i = 0; i + m <= n; i++) {
        if (patternHash == windowHash && text.compare(i, m, pattern) == 0) {
            matches.push_back(i);
        }
        if (i + m < n) {
            windowHash = (windowHash - text[i] * highOrder % MOD + MOD) % MOD;
            windowHash = (windowHash * BASE + text[i + m]) % MOD;
        }
    }
    return matches;
}

int main() {
    string text = "ababab";
    string pattern = "aba";
    vector<int> hits = rabinKarp(text, pattern);
    for (int idx : hits) {
        cout << "Match at index " << idx << "\n";
    }
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static final long BASE = 256;
    static final long MOD = 1000000007;

    static List<Integer> rabinKarp(String text, String pattern) {
        int n = text.length();
        int m = pattern.length();
        List<Integer> matches = new ArrayList<>();
        if (m == 0 || m > n) return matches;
        long patternHash = 0;
        long windowHash = 0;
        long highOrder = 1;
        for (int i = 0; i < m - 1; i++) {
            highOrder = (highOrder * BASE) % MOD;
        }
        for (int i = 0; i < m; i++) {
            patternHash = (patternHash * BASE + pattern.charAt(i)) % MOD;
            windowHash = (windowHash * BASE + text.charAt(i)) % MOD;
        }
        for (int i = 0; i + m <= n; i++) {
            if (patternHash == windowHash && text.startsWith(pattern, i)) {
                matches.add(i);
            }
            if (i + m < n) {
                windowHash = (windowHash - text.charAt(i) * highOrder % MOD + MOD) % MOD;
                windowHash = (windowHash * BASE + text.charAt(i + m)) % MOD;
            }
        }
        return matches;
    }

    public static void main(String[] args) {
        String text = "ababab";
        String pattern = "aba";
        List<Integer> hits = rabinKarp(text, pattern);
        for (int idx : hits) {
            System.out.println("Match at index " + idx);
        }
    }
}
```

**python**

```python
BASE = 256
MOD = 1000000007


def rabin_karp(text, pattern):
    n, m = len(text), len(pattern)
    matches = []
    if m == 0 or m > n:
        return matches
    pattern_hash = 0
    window_hash = 0
    high_order = 1
    for _ in range(m - 1):
        high_order = (high_order * BASE) % MOD
    for i in range(m):
        pattern_hash = (pattern_hash * BASE + ord(pattern[i])) % MOD
        window_hash = (window_hash * BASE + ord(text[i])) % MOD
    for i in range(n - m + 1):
        if pattern_hash == window_hash and text[i:i + m] == pattern:
            matches.append(i)
        if i + m < n:
            window_hash = (window_hash - ord(text[i]) * high_order % MOD + MOD) % MOD
            window_hash = (window_hash * BASE + ord(text[i + m])) % MOD
    return matches


if __name__ == "__main__":
    text = "ababab"
    pattern = "aba"
    hits = rabin_karp(text, pattern)
    for idx in hits:
        print(f"Match at index {idx}")
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    const long BASE = 256;
    const long MOD = 1000000007;

    static List<int> RabinKarp(string text, string pattern)
    {
        int n = text.Length;
        int m = pattern.Length;
        var matches = new List<int>();
        if (m == 0 || m > n) return matches;
        long patternHash = 0;
        long windowHash = 0;
        long highOrder = 1;
        for (int i = 0; i < m - 1; i++)
        {
            highOrder = (highOrder * BASE) % MOD;
        }
        for (int i = 0; i < m; i++)
        {
            patternHash = (patternHash * BASE + pattern[i]) % MOD;
            windowHash = (windowHash * BASE + text[i]) % MOD;
        }
        for (int i = 0; i + m <= n; i++)
        {
            if (patternHash == windowHash && text.Substring(i, m) == pattern)
            {
                matches.Add(i);
            }
            if (i + m < n)
            {
                windowHash = (windowHash - text[i] * highOrder % MOD + MOD) % MOD;
                windowHash = (windowHash * BASE + text[i + m]) % MOD;
            }
        }
        return matches;
    }

    static void Main()
    {
        string text = "ababab";
        string pattern = "aba";
        List<int> hits = RabinKarp(text, pattern);
        foreach (int idx in hits)
        {
            Console.WriteLine("Match at index " + idx);
        }
    }
}
```

**go**

```go
package main

import "fmt"

const BASE int64 = 256
const MOD int64 = 1000000007

func rabinKarp(text, pattern string) []int {
	n, m := len(text), len(pattern)
	matches := []int{}
	if m == 0 || m > n {
		return matches
	}
	var patternHash, windowHash int64
	var highOrder int64 = 1
	for i := 0; i < m-1; i++ {
		highOrder = (highOrder * BASE) % MOD
	}
	for i := 0; i < m; i++ {
		patternHash = (patternHash*BASE + int64(pattern[i])) % MOD
		windowHash = (windowHash*BASE + int64(text[i])) % MOD
	}
	for i := 0; i+m <= n; i++ {
		if patternHash == windowHash && text[i:i+m] == pattern {
			matches = append(matches, i)
		}
		if i+m < n {
			windowHash = (windowHash - int64(text[i])*highOrder%MOD + MOD) % MOD
			windowHash = (windowHash*BASE + int64(text[i+m])) % MOD
		}
	}
	return matches
}

func main() {
	text := "ababab"
	pattern := "aba"
	hits := rabinKarp(text, pattern)
	for _, idx := range hits {
		fmt.Println("Match at index", idx)
	}
}
```

- The first loop builds `highOrder` = BASE^(m − 1) mod MOD once, because every roll needs it to remove the leaving character.
- The second loop builds `patternHash` and the first `windowHash` with hash = hash × BASE + next character, the rule from section 3.
- In the main loop the characters are compared only when `patternHash == windowHash`. That check protects the answer from collisions.
- The roll runs only while `i + m < n`, so it never reads past the end of the text.
- `+ MOD` before the last `% MOD` keeps the hash from going negative after the subtraction.
- `main` prints Match at index 0 and Match at index 2, the same as the dry run. `rabinKarp("eecaba", "aba")` returns [3], as in the collision example.

## 8. Multiple Patterns and Duplicate Substrings

A hash is just a number, so it fits in a hash map. That lets one pass over the text look for many patterns at once.

Put the hash of every pattern in a map from hash to pattern indices. Slide one rolling window over the text and look up each window hash in the map. Compare characters only on a hit. All patterns must have the same length m, because the window has one size.

![Patterns aba and bab are hashed once into a map; one rolling window over the text looks up its hash; a hit is compared character by character, a miss slides on](images/strings-rabin-karp/11-multi-963f8561.png)

*Hash the patterns once, then scan the text once.*

`rabinKarpMulti` returns pairs (text index, pattern index). For text "ababab" and patterns ["aba", "bab"] it returns (0, 0), (1, 1), (2, 0) and (3, 1). `main` prints each pair as the index and the pattern found there.

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <unordered_map>
using namespace std;

const long long BASE = 256;
const long long MOD = 1000000007;

vector<pair<int, int>> rabinKarpMulti(const string& text, const vector<string>& patterns) {
    vector<pair<int, int>> matches;
    if (patterns.empty()) return matches;
    int n = text.size();
    int m = patterns[0].size();
    if (m == 0 || m > n) return matches;
    long long highOrder = 1;
    for (int i = 0; i < m - 1; i++) {
        highOrder = (highOrder * BASE) % MOD;
    }
    unordered_map<long long, vector<int>> hashToPatterns;
    for (int p = 0; p < (int)patterns.size(); p++) {
        long long h = 0;
        for (char c : patterns[p]) {
            h = (h * BASE + c) % MOD;
        }
        hashToPatterns[h].push_back(p);
    }
    long long windowHash = 0;
    for (int i = 0; i < m; i++) {
        windowHash = (windowHash * BASE + text[i]) % MOD;
    }
    for (int i = 0; i + m <= n; i++) {
        auto it = hashToPatterns.find(windowHash);
        if (it != hashToPatterns.end()) {
            for (int p : it->second) {
                if (text.compare(i, m, patterns[p]) == 0) {
                    matches.push_back({i, p});
                }
            }
        }
        if (i + m < n) {
            windowHash = (windowHash - text[i] * highOrder % MOD + MOD) % MOD;
            windowHash = (windowHash * BASE + text[i + m]) % MOD;
        }
    }
    return matches;
}

int main() {
    string text = "ababab";
    vector<string> patterns = {"aba", "bab"};
    for (auto& hit : rabinKarpMulti(text, patterns)) {
        cout << "Index " << hit.first << " matches " << patterns[hit.second] << "\n";
    }
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static final long BASE = 256;
    static final long MOD = 1000000007;

    static List<int[]> rabinKarpMulti(String text, List<String> patterns) {
        List<int[]> matches = new ArrayList<>();
        if (patterns.isEmpty()) return matches;
        int n = text.length();
        int m = patterns.get(0).length();
        if (m == 0 || m > n) return matches;
        long highOrder = 1;
        for (int i = 0; i < m - 1; i++) {
            highOrder = (highOrder * BASE) % MOD;
        }
        Map<Long, List<Integer>> hashToPatterns = new HashMap<>();
        for (int p = 0; p < patterns.size(); p++) {
            long h = 0;
            for (char c : patterns.get(p).toCharArray()) {
                h = (h * BASE + c) % MOD;
            }
            hashToPatterns.computeIfAbsent(h, key -> new ArrayList<>()).add(p);
        }
        long windowHash = 0;
        for (int i = 0; i < m; i++) {
            windowHash = (windowHash * BASE + text.charAt(i)) % MOD;
        }
        for (int i = 0; i + m <= n; i++) {
            List<Integer> candidates = hashToPatterns.get(windowHash);
            if (candidates != null) {
                for (int p : candidates) {
                    if (text.startsWith(patterns.get(p), i)) {
                        matches.add(new int[]{i, p});
                    }
                }
            }
            if (i + m < n) {
                windowHash = (windowHash - text.charAt(i) * highOrder % MOD + MOD) % MOD;
                windowHash = (windowHash * BASE + text.charAt(i + m)) % MOD;
            }
        }
        return matches;
    }

    public static void main(String[] args) {
        String text = "ababab";
        List<String> patterns = Arrays.asList("aba", "bab");
        for (int[] hit : rabinKarpMulti(text, patterns)) {
            System.out.println("Index " + hit[0] + " matches " + patterns.get(hit[1]));
        }
    }
}
```

**python**

```python
BASE = 256
MOD = 1000000007


def rabin_karp_multi(text, patterns):
    matches = []
    if not patterns:
        return matches
    n, m = len(text), len(patterns[0])
    if m == 0 or m > n:
        return matches
    high_order = 1
    for _ in range(m - 1):
        high_order = (high_order * BASE) % MOD
    hash_to_patterns = {}
    for p, pat in enumerate(patterns):
        h = 0
        for c in pat:
            h = (h * BASE + ord(c)) % MOD
        hash_to_patterns.setdefault(h, []).append(p)
    window_hash = 0
    for i in range(m):
        window_hash = (window_hash * BASE + ord(text[i])) % MOD
    for i in range(n - m + 1):
        for p in hash_to_patterns.get(window_hash, []):
            if text[i:i + m] == patterns[p]:
                matches.append((i, p))
        if i + m < n:
            window_hash = (window_hash - ord(text[i]) * high_order % MOD + MOD) % MOD
            window_hash = (window_hash * BASE + ord(text[i + m])) % MOD
    return matches


if __name__ == "__main__":
    text = "ababab"
    patterns = ["aba", "bab"]
    for idx, p in rabin_karp_multi(text, patterns):
        print(f"Index {idx} matches {patterns[p]}")
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Program
{
    const long BASE = 256;
    const long MOD = 1000000007;

    static List<int[]> RabinKarpMulti(string text, List<string> patterns)
    {
        var matches = new List<int[]>();
        if (patterns.Count == 0) return matches;
        int n = text.Length;
        int m = patterns[0].Length;
        if (m == 0 || m > n) return matches;
        long highOrder = 1;
        for (int i = 0; i < m - 1; i++)
        {
            highOrder = (highOrder * BASE) % MOD;
        }
        var hashToPatterns = new Dictionary<long, List<int>>();
        for (int p = 0; p < patterns.Count; p++)
        {
            long h = 0;
            foreach (char c in patterns[p])
            {
                h = (h * BASE + c) % MOD;
            }
            if (!hashToPatterns.ContainsKey(h))
            {
                hashToPatterns[h] = new List<int>();
            }
            hashToPatterns[h].Add(p);
        }
        long windowHash = 0;
        for (int i = 0; i < m; i++)
        {
            windowHash = (windowHash * BASE + text[i]) % MOD;
        }
        for (int i = 0; i + m <= n; i++)
        {
            if (hashToPatterns.TryGetValue(windowHash, out List<int> candidates))
            {
                foreach (int p in candidates)
                {
                    if (text.Substring(i, m) == patterns[p])
                    {
                        matches.Add(new int[] { i, p });
                    }
                }
            }
            if (i + m < n)
            {
                windowHash = (windowHash - text[i] * highOrder % MOD + MOD) % MOD;
                windowHash = (windowHash * BASE + text[i + m]) % MOD;
            }
        }
        return matches;
    }

    static void Main()
    {
        string text = "ababab";
        var patterns = new List<string> { "aba", "bab" };
        foreach (int[] hit in RabinKarpMulti(text, patterns))
        {
            Console.WriteLine("Index " + hit[0] + " matches " + patterns[hit[1]]);
        }
    }
}
```

**go**

```go
package main

import "fmt"

const BASE int64 = 256
const MOD int64 = 1000000007

func rabinKarpMulti(text string, patterns []string) [][2]int {
	matches := [][2]int{}
	if len(patterns) == 0 {
		return matches
	}
	n, m := len(text), len(patterns[0])
	if m == 0 || m > n {
		return matches
	}
	var highOrder int64 = 1
	for i := 0; i < m-1; i++ {
		highOrder = (highOrder * BASE) % MOD
	}
	hashToPatterns := map[int64][]int{}
	for p, pat := range patterns {
		var h int64
		for j := 0; j < len(pat); j++ {
			h = (h*BASE + int64(pat[j])) % MOD
		}
		hashToPatterns[h] = append(hashToPatterns[h], p)
	}
	var windowHash int64
	for i := 0; i < m; i++ {
		windowHash = (windowHash*BASE + int64(text[i])) % MOD
	}
	for i := 0; i+m <= n; i++ {
		for _, p := range hashToPatterns[windowHash] {
			if text[i:i+m] == patterns[p] {
				matches = append(matches, [2]int{i, p})
			}
		}
		if i+m < n {
			windowHash = (windowHash - int64(text[i])*highOrder%MOD + MOD) % MOD
			windowHash = (windowHash*BASE + int64(text[i+m])) % MOD
		}
	}
	return matches
}

func main() {
	text := "ababab"
	patterns := []string{"aba", "bab"}
	for _, hit := range rabinKarpMulti(text, patterns) {
		fmt.Println("Index", hit[0], "matches", patterns[hit[1]])
	}
}
```

Hashing k patterns costs O(k × m), and the single pass over the text costs O(n) on average, plus O(m) for each real match. Running naive matching once per pattern would cost O(n × m) for each of the k patterns.

### Detecting Duplicate Substrings

The same rolling hash finds a repeated substring of a fixed length L. Hash every window of length L into a set. When a hash shows up twice, compare the two windows to rule out a collision.

Longest Duplicate Substring, LeetCode 1044, binary searches on L and runs this O(n) average check for each L, about O(n log n) in total.

## 9. Time and Space Complexity

Here n is the text length and m is the pattern length. Building the first hashes reads m characters, and each slide does a constant number of operations.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive matching | O(n × m) | O(1) | n − m + 1 windows, up to m compares each |
| Rabin Karp, average | O(n + m) | O(1) | O(m) to build hashes, O(1) per slide, few checks |
| Rabin Karp, worst case | O(n × m) | O(1) | Every window needs an O(m) character check |
| k patterns of length m | O(n + k × m) average | O(k) | One pass over the text, a map of k hashes |

The worst case can happen in two ways. With a weak MOD almost every window collides. With text "aaaaaa" and pattern "aaa" every window is a real match, so every window needs m compares. A large prime MOD makes the first case very rare.

Space is O(1) besides the list of matches: just a few numbers. The Python slice and the C# Substring make a short lived copy of m characters during a check.

**KMP** (Knuth Morris Pratt) guarantees O(n + m) even in the worst case. Rabin Karp gives up that guarantee for simpler code and easy support for many patterns.

## 10. Common Mistakes

These are the bugs beginners hit most often with Rabin Karp.

- **Trusting the hash alone.** A collision then becomes a wrong answer. Fix: always compare the characters when the hashes are equal.
- **Forgetting the mod.** The hash overflows after a few characters. Fix: take `% MOD` after every multiply and add, and store hashes in 64 bit integers.
- **A negative hash after the subtraction.** In C++, Java, C# and Go, `-38 % 101` is −38, not 63. Fix: add MOD before the last `% MOD`.
- **The wrong power for the leaving character.** Using BASE^m instead of BASE^(m − 1). Fix: build `highOrder` with a loop that runs m − 1 times; for m = 3, BASE = 31 and MOD = 101 it must be 52.
- **Rolling past the end.** Reading `text[i + m]` when i + m = n crashes or reads garbage. Fix: roll only while `i + m < n`.
- **A small or weak MOD.** MOD = 101 or a power of two makes collisions frequent, so most windows need a full check. Fix: use a large prime such as 1000000007, or two hashes.

## 11. When To Use It

Look for these signals in the problem statement.

- You must find **every occurrence** of a pattern in a text.
- **Many patterns** of the same length must be searched in one text.
- You must compare **many substrings for equality**, such as finding repeated or duplicate substrings.
- A substring check sits inside a **binary search on length**, so each check must run in O(n).

![Decision: for pattern search or substring comparison, use Rabin Karp when there are many patterns or many substring checks; otherwise KMP, Z or Rabin Karp all work](images/strings-rabin-karp/12-when-to-use-9f62cd74.png)

*Rabin Karp shines when there are many patterns or many substring checks.*

### Classic Problems

- Find the Index of the First Occurrence in a String, LeetCode 28 (single pattern search)
- Repeated String Match, LeetCode 686 (search inside a repeated text)
- Longest Duplicate Substring, LeetCode 1044 (binary search plus rolling hash)
- Shortest Palindrome, LeetCode 214 (compare a prefix hash with its reverse hash)
- Distinct Echo Substrings, LeetCode 1316 (compare two halves of a substring by hash)

## 12. Key Takeaways

- Rabin Karp finds a pattern in a text by comparing hashes first and characters only when the hashes are equal.
- A string becomes a number in base BASE, kept small with mod MOD.
- The rolling hash updates in O(1) per slide: newHash = (oldHash − leaving × highOrder) × BASE + entering, mod MOD.
- A hash match is only a candidate. Collisions happen, so always verify the characters.
- It runs in O(n + m) average time and O(1) extra space, with an O(n × m) worst case. KMP guarantees O(n + m).
- Its real strength is many patterns at once and duplicate substring problems.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Find the Index of the First Occurrence in a String](https://leetcode.com/problems/find-the-index-of-the-first-occurrence-in-a-string/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/find-the-index-of-the-first-occurrence-in-a-string.md) |
| 2 | [Repeated String Match](https://leetcode.com/problems/repeated-string-match/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Strings/repeated-string-match.md) |
| 3 | [Longest Duplicate Substring](https://leetcode.com/problems/longest-duplicate-substring/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Advanced%20Topics/longest-duplicate-substring.md) |
