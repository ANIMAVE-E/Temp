# Greatest Common Divisor of Strings

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: strings, math · Category: Maths Geometry

> Brute force to optimized: testing every prefix length versus the concatenation check plus the GCD of the lengths.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/greatest-common-divisor-of-strings  
Code editor: https://algorithmxlr8.io/solve-dsa/greatest-common-divisor-of-strings

## 1. Problem Statement

**Problem Summary:** Find the longest string x such that both str1 and str2 are made of x repeated a whole number of times.

| Aspect | Detail |
|---|---|
| Input | Two uppercase strings str1 and str2 |
| Output | The largest common divisor string, or "" |
| Key Insight | A common divisor exists only if str1 + str2 == str2 + str1, and then its length is gcd of the lengths |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "String repeated several times" | Think of periods and lengths |
| "Largest" divisor of two things | GCD on the lengths |
| Order matters in concatenation | Compare str1 + str2 with str2 + str1 |

---

## 3. Understand the Problem

If x divides both strings, then str1 is x repeated a times and str2 is x repeated b times. Then str1 + str2 and str2 + str1 are both x repeated a + b times, so they must be equal. On the other hand, if they are equal, both strings are built from a common block, and the longest such block has length gcd(len1, len2).

> **Analogy: Tiling Two Floors**
> 
> Two corridors are tiled with the same repeating pattern of coloured tiles. The longest repeating unit that fits both corridors exactly is like the GCD of their lengths, but only if the patterns really are made of the same unit.

---

## 4. Understand with Examples

### Example: str1 = "ABABAB", str2 = "ABAB"

str1 + str2 = "ABABABABAB" = str2 + str1. gcd(6, 4) = 2, so the answer is "AB".

### Example: str1 = "LEET", str2 = "CODE"

"LEETCODE" != "CODELEET", so the answer is "".

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Any common divisor's length divides both lengths.  
>   
> Observation 2: If a divisor of length L works, then a divisor of length gcd(len1, len2) works too.  
>   
> Observation 3: The concatenation test str1 + str2 == str2 + str1 is equivalent to both strings sharing a common block.

So one comparison and one GCD answer the question.

---

## 6. Brute Force Solution

Try every length L from min(len1, len2) down to 1. If L divides both lengths and the prefix of length L, repeated, rebuilds both strings, return it.

**python**

```python
def gcd_of_strings(str1, str2):
    for L in range(min(len(str1), len(str2)), 0, -1):
        if len(str1) % L or len(str2) % L:
            continue
        x = str1[:L]
        if x * (len(str1) // L) == str1 and x * (len(str2) // L) == str2:
            return x
    return ""
```

**java**

```java
class Solution {
    public String gcdOfStrings(String str1, String str2) {
        for (int L = Math.min(str1.length(), str2.length()); L >= 1; L--) {
            if (str1.length() % L != 0 || str2.length() % L != 0) continue;
            String x = str1.substring(0, L);
            if (x.repeat(str1.length() / L).equals(str1) && x.repeat(str2.length() / L).equals(str2)) return x;
        }
        return "";
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    bool divides(const string& s, const string& x) {
        if (s.size() % x.size()) return false;
        for (size_t i = 0; i < s.size(); i++) if (s[i] != x[i % x.size()]) return false;
        return true;
    }
public:
    string gcdOfStrings(string str1, string str2) {
        for (int L = min(str1.size(), str2.size()); L >= 1; L--) {
            string x = str1.substr(0, L);
            if (divides(str1, x) && divides(str2, x)) return x;
        }
        return "";
    }
};
```

### Why the code is written this way

- Any common divisor must be a prefix of both strings.
- Trying lengths from the longest down returns the largest one first.
- Skipping lengths that do not divide both string lengths avoids useless checks.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(min(n, m) * (n + m)) in the worst case.  
> **Space:** O(n + m) for the rebuilt strings.

**Limitation:** it may rebuild the strings for many candidate lengths, while math tells us the only candidate worth checking is gcd(n, m).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> First test str1 + str2 == str2 + str1. If false, no common divisor exists. If true, both strings are powers of a common block, and the largest common divisor has length gcd(len(str1), len(str2)). Return that prefix.

One concatenation comparison plus Euclid's algorithm on the lengths.

---

## 9. Optimized Solution

### Dry run for str1 = "ABABAB", str2 = "ABAB"

| Step | Value |
|---|---|
| str1 + str2 | ABABABABAB |
| str2 + str1 | ABABABABAB |
| Equal? | yes |
| gcd(6, 4) | 2 |
| Answer | str1[0:2] = "AB" |

**python**

```python
from math import gcd


def gcd_of_strings(str1, str2):
    if str1 + str2 != str2 + str1:
        return ""
    return str1[:gcd(len(str1), len(str2))]
```

**java**

```java
class Solution {
    private int gcd(int a, int b) {
        return b == 0 ? a : gcd(b, a % b);
    }

    public String gcdOfStrings(String str1, String str2) {
        if (!(str1 + str2).equals(str2 + str1)) return "";
        return str1.substring(0, gcd(str1.length(), str2.length()));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    string gcdOfStrings(string str1, string str2) {
        if (str1 + str2 != str2 + str1) return "";
        return str1.substr(0, gcd(str1.size(), str2.size()));
    }
};
```

### Why This Works

If x divides both, then str1 + str2 and str2 + str1 are the same number of copies of x, so they are equal. If the two concatenations are equal, a classic result on strings says both are powers of one common string, and then a block of length gcd(n, m) divides both. No longer common divisor can exist, because its length would have to divide both n and m.

> **Time and Space Complexity**
> 
> **Time:** O(n + m).  
> **Space:** O(n + m) for the concatenations.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every prefix length | O(min(n, m) * (n + m)) | O(n + m) | Good starting point. |
| Concatenation test + GCD | O(n + m) | O(n + m) | Recommended. |

---

## 11. Key Takeaways

Many string period questions mirror number theory. Here the string GCD is the prefix whose length is the numeric GCD of the lengths, once the concatenation test passes.

### Common Mistakes

- Returning the gcd length prefix without the concatenation check.
- Assuming the shorter string is always the answer.
- Forgetting to return an empty string when nothing divides both.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Identical strings | The answer is the string itself. |
| Different single letters | "". |
| One string is a prefix of the other but not a divisor | "ABAB" and "ABA" give "". |

### Interview Tips

Explain why the concatenation test works with a small example such as "AB" and "ABAB". It turns a clever trick into a convincing argument.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find the smallest repeating unit of one string"**, think: Repeated Substring Pattern, which checks whether s appears in (s + s) without its first and last characters.

### Interview Follow-up Questions

- How would you find the shortest period of a single string?
- How would you extend this to three or more strings?
- Can you prove the concatenation test without the general theorem?

### Pattern Connections

- Repeated Substring Pattern (string periods).
- Find Greatest Common Divisor of Array (numeric GCD).
- Shortest Palindrome (prefix function and periods).

> **Complexity Summary**
> 
> Trying every length can be quadratic; the concatenation test with a numeric GCD is linear.

---

## 12. Final Summary

- **Pattern:** string periods meet GCD.
- **Test:** str1 + str2 == str2 + str1.
- **Answer:** prefix of length gcd(n, m).
- **Time:** O(n + m).

---

# Practice in the code editor

## Problem

For two strings s and t, we say "t divides s" if and only if s = t + t + t + ... + t + t (i.e., t is concatenated with itself one or more times).

Given two strings str1 and str2, return the largest string x such that x divides both str1 and str2.

If no such string exists, return an empty string.

Input format: the first line is str1 and the second line is str2.

Output format: print the string x. If it does not exist, print an empty line.

## Examples

**Example 1**

```
Input:  str1 = "ABCABC", str2 = "ABC"
Output: "ABC"
```

"ABC" repeated twice gives str1 and once gives str2.
**Example 2**

```
Input:  str1 = "ABABAB", str2 = "ABAB"
Output: "AB"
```

"AB" divides both strings. "ABAB" does not divide str1.
**Example 3**

```
Input:  str1 = "LEET", str2 = "CODE"
Output: ""
```

No string divides both.

## Constraints

- `1 <= str1.length, str2.length <= 1000`
- `str1 and str2 consist of English uppercase letters.`

## Hints

<details><summary>Hint 1</summary>

If a common divisor exists, then str1 + str2 must equal str2 + str1.

</details>

<details><summary>Hint 2</summary>

When it does, the answer has length gcd(len(str1), len(str2)).

</details>

<details><summary>Hint 3</summary>

Return that prefix of str1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
ABCABC
ABC
```

Expected output:

```
ABC
```
**Test 2**

Input:

```
ABABAB
ABAB
```

Expected output:

```
AB
```
**Test 3**

Input:

```
LEET
CODE
```

Expected output:

```

```

