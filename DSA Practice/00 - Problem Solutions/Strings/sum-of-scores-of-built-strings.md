# Sum of Scores of Built Strings

Difficulty: **Advanced** · Level 3 · 8 min read · Tags: strings, z algorithm, string matching · Category: Strings

> Brute force to optimized: comparing every suffix with the whole string versus the Z algorithm in linear time.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sum-of-scores-of-built-strings  
Code editor: https://algorithmxlr8.io/solve-dsa/sum-of-scores-of-built-strings

## 1. Problem Statement

**Problem Summary:** For every suffix of s, find the length of its longest common prefix with s, and return the sum of these lengths.

| Aspect | Detail |
|---|---|
| Input | A lowercase string s of length up to 10^5 |
| Output | Sum over all suffixes of their longest common prefix with s |
| Key Insight | The longest common prefix of s and the suffix starting at j is the Z value z[j] |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Longest common prefix with the whole string" for every position | Z algorithm |
| n up to 10^5 | O(n^2) comparisons are too slow on repetitive strings |
| Prepending characters builds suffixes | s_i is just the suffix of length i |

---

## 3. Understand the Problem

Building the string by prepending characters means s_i is the last i characters of s, the suffix starting at index n - i. Its score is how far it agrees with s from the start. For the suffix starting at j, that is the largest k with s[0..k) == s[j..j+k). The Z array stores exactly this value for every j, and the whole string itself scores n.

> **Analogy: Matching a Song's Opening**
> 
> Imagine checking, for every moment in a song, how long the music from that moment sounds exactly like the opening. The Z algorithm keeps a window it has already matched to the opening, so it can reuse earlier comparisons instead of re listening from scratch each time.

---

## 4. Understand with Examples

### Example: s = "babab"

Suffixes from index 0 to 4: "babab" scores 5, "abab" 0, "bab" 3, "ab" 0, "b" 1. Total 9.

### Example: s = "azbazbzaz"

Only the suffixes "azbazbzaz" (9), "azbzaz" (3) and "az" (2) share a prefix with s. Total 14.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The score of s_i is the longest common prefix of s and the suffix starting at n - i.  
>   
> Observation 2: That is the definition of z[n - i], with z[0] defined as n.  
>   
> Observation 3: On strings like "aaaa...a" a direct comparison repeats almost the same work for every suffix.

So the answer is n plus the sum of the Z array, and the Z array takes O(n) to compute.

---

## 6. Brute Force Solution

For every starting index j, compare s[j..] with s from the beginning character by character until they differ, and add the matched length.

**python**

```python
class Solution:
    def sumScores(self, s):
        n = len(s)
        total = 0
        for j in range(n):
            k = 0
            while j + k < n and s[k] == s[j + k]:
                k += 1
            total += k
        return total
```

**java**

```java
class Solution {
    public long sumScores(String s) {
        int n = s.length();
        long total = 0;
        for (int j = 0; j < n; j++) {
            int k = 0;
            while (j + k < n && s.charAt(k) == s.charAt(j + k)) k++;
            total += k;
        }
        return total;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    long long sumScores(string s) {
        int n = s.size();
        long long total = 0;
        for (int j = 0; j < n; j++) {
            int k = 0;
            while (j + k < n && s[k] == s[j + k]) k++;
            total += k;
        }
        return total;
    }
};
```

### Why the code is written this way

- Each j is one suffix, so the loop covers every s_i.
- The inner loop measures the common prefix directly.
- j = 0 compares s with itself and adds n.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case, for example on "aaaa...a".  
> **Space:** O(1).

**Limitation:** on repetitive strings every suffix matches for a long way and the comparisons overlap heavily. The Z algorithm reuses those matches.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Compute the Z array. Keep the rightmost window [l, r) that is known to equal a prefix of s. For a new index i inside the window, the prefix match starting at i is at least min(r - i, z[i - l]), because s[i..r) is a copy of s[i - l..r - l). Then extend character by character only past what is already known, and move the window when it grows. Each extension moves r to the right, so the total work is linear. The answer is n + sum(z[1..n-1]).

The Z algorithm computes every suffix's prefix match in O(n) total.

---

## 9. Optimized Solution

### Dry run for s = "babab"

| i | Window [l, r) before | Start value | z[i] | Running sum |
|---|---|---|---|---|
| 0 |  | defined as n | 5 | 5 |
| 1 | [0, 0) | 0 | 0 | 5 |
| 2 | [0, 0) | 0, extend to 3 | 3 | 8 |
| 3 | [2, 5) | min(2, z[1]) = 0 | 0 | 8 |
| 4 | [2, 5) | min(1, z[2]) = 1 | 1 | 9 |

**python**

```python
class Solution:
    def sumScores(self, s):
        n = len(s)
        z = [0] * n
        l = r = 0
        for i in range(1, n):
            if i < r:
                z[i] = min(r - i, z[i - l])
            while i + z[i] < n and s[z[i]] == s[i + z[i]]:
                z[i] += 1
            if i + z[i] > r:
                l, r = i, i + z[i]
        return n + sum(z)
```

**java**

```java
class Solution {
    public long sumScores(String s) {
        int n = s.length();
        int[] z = new int[n];
        int l = 0, r = 0;
        long total = n;
        for (int i = 1; i < n; i++) {
            if (i < r) z[i] = Math.min(r - i, z[i - l]);
            while (i + z[i] < n && s.charAt(z[i]) == s.charAt(i + z[i])) z[i]++;
            if (i + z[i] > r) {
                l = i;
                r = i + z[i];
            }
            total += z[i];
        }
        return total;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    long long sumScores(string s) {
        int n = s.size();
        vector<int> z(n, 0);
        int l = 0, r = 0;
        long long total = n;
        for (int i = 1; i < n; i++) {
            if (i < r) z[i] = min(r - i, z[i - l]);
            while (i + z[i] < n && s[z[i]] == s[i + z[i]]) z[i]++;
            if (i + z[i] > r) {
                l = i;
                r = i + z[i];
            }
            total += z[i];
        }
        return total;
    }
};
```

### Why This Works

Inside the window, s[i..r) equals s[i - l..r - l), so the prefix match at i is at least the smaller of z[i - l] and the room left in the window. The explicit extension then finds the exact value. Every successful extension pushes r further right and r never moves left, so all extensions together take O(n). Summing z[i] over i >= 1 and adding n for the whole string gives the sum of the scores.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(n) for the Z array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Compare every suffix directly | O(n^2) | O(1) | Too slow on repetitive strings. |
| Suffix array + LCP | O(n log n) | O(n) | Works, but heavier to write. |
| Z algorithm | O(n) | O(n) | Recommended. |

---

## 11. Key Takeaways

Whenever a problem asks for the longest common prefix of the whole string with every suffix, that is the Z array. Learn it once and many string problems become linear.

### Common Mistakes

- Forgetting to add n for the whole string (z[0] is usually left as 0).
- Using a 32 bit integer for the sum, which can reach about 5 * 10^9.
- Reading the labels backwards: s_i is the suffix of length i, not the prefix.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single character | The answer is 1. |
| All characters equal, length n | n + (n - 1) + ... + 1 = n(n + 1) / 2. |
| All characters distinct | Only the whole string scores, the answer is n. |

### Interview Tips

Say why the answer needs a 64 bit integer before you code: for "aaaa...a" of length 10^5 the sum is about 5 * 10^9.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"use the prefix function instead"**, think: KMP's prefix function answers a related question (longest border of each prefix); the Z array is the direct tool here.

### Interview Follow-up Questions

- How would you find all occurrences of a pattern with the Z algorithm?
- How is the Z array related to the KMP prefix function?
- How would you answer the same question for many query strings?

### Pattern Connections

- Find the Index of the First Occurrence in a String (Z or KMP).
- Shortest Palindrome (prefix matching).
- Longest Happy Prefix (borders of a string).

> **Complexity Summary**
> 
> Direct comparison is O(n^2); the Z algorithm computes all scores in O(n).

---

## 12. Final Summary

- **Pattern:** Z algorithm.
- **Observation:** s_i is a suffix; its score is z[n - i].
- **Answer:** n + sum of z[1..n-1], in 64 bits.
- **Time:** O(n).

---

# Practice in the code editor

## Problem

You are building a string s of length n one character at a time, prepending each new character to the front of the string. The strings are labeled from 1 to n, where the string with length i is labeled s_i.

For example, for s = "abaca", s_1 == "a", s_2 == "ca", s_3 == "aca", etc.

The score of s_i is the length of the longest common prefix between s_i and s_n (Note that s == s_n).

Given the final string s, return the sum of the score of every s_i.

In other words, s_i is the suffix of s of length i, and you must add up, over all suffixes, how many characters each suffix shares with the start of s.

Input format: one line containing the string s.

Output format: a single integer, the sum of the scores.

## Examples

**Example 1**

```
Input:  s = "babab"
Output: 9
```

For s_1 == "b", the longest common prefix is "b" which has a score of 1. For s_2 == "ab", there is no common prefix so the score is 0. For s_3 == "bab", the longest common prefix is "bab" which has a score of 3. For s_4 == "abab", there is no common prefix so the score is 0. For s_5 == "babab", the longest common prefix is "babab" which has a score of 5. The sum of the scores is 1 + 0 + 3 + 0 + 5 = 9, so we return 9.
**Example 2**

```
Input:  s = "azbazbzaz"
Output: 14
```

For s_2 == "az", the longest common prefix is "az" with a score of 2. For s_6 == "azbzaz", the longest common prefix is "azb" with a score of 3. For s_9 == "azbazbzaz", the longest common prefix is "azbazbzaz" with a score of 9. For all other s_i, the score is 0. The sum of the scores is 2 + 3 + 9 = 14, so we return 14.

## Constraints

- `1 <= s.length <= 10^5`
- `s consists of lowercase English letters.`

## Hints

<details><summary>Hint 1</summary>

s_i is the suffix of s that starts at index n - i.

</details>

<details><summary>Hint 2</summary>

The score of the suffix starting at index j is the length of the longest common prefix of s and s[j:]. That is exactly the Z value z[j].

</details>

<details><summary>Hint 3</summary>

Compute the Z array in O(n) and return n + the sum of z[1..n-1].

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
babab
```

Expected output:

```
9
```
**Test 2**

Input:

```
azbazbzaz
```

Expected output:

```
14
```

