# Distinct Subsequences

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: strings, dynamic-programming · Category: Dynamic Programming

> Generating every subsequence directly versus 2D dynamic programming counting matches over both prefixes.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/distinct-subsequences  
Code editor: https://algorithmxlr8.io/solve-dsa/distinct-subsequences

## 1. Problem Statement

**Problem Summary:** Given two strings s and t, return the number of distinct subsequences of s that equal t.

![](../images/distinct-subsequences/1786177031605-364479073.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | s, the source string, and t, the target string being searched for as a subsequence. |
| Output | An integer, the count of distinct ways t can be formed by deleting some characters from s. |
| Constraint | Different choices of which characters of s to use, even if they spell the same result, count as separate distinct subsequences. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Two dimensional dynamic programming over prefixes of both strings, similar in structure to Longest Common Subsequence, but counting matches instead of finding the longest one. |
| Difficulty | Advanced |
| Tags | Strings, Dynamic Programming |
| Interview Focus | Correctly combining the two possible contributions at a matching character, using it as part of the subsequence, or skipping it and looking further in s. |

---

## 3. Understand the Problem

This problem counts, not just checks, how many different ways characters can be selected from s, in order, to exactly spell out t. Repeated characters in s that could each independently complete a match all count separately.

> **Imagine a long row of letter tiles, and wanting to spell a shorter target word by picking tiles from left to right, in order, skipping over any tiles not needed. If the row has multiple tiles of the same needed letter at different positions, each different choice of which specific tile to use counts as a separate, distinct way of spelling the word.**
> 
> Analogy: Counting Ways To Spell A Word Using Letter Tiles From A Longer Row

![](../images/distinct-subsequences/1786177032272-84675301.png)

*Different choices of which matching characters to use count as separate distinct subsequences*

---

## 4. Understand with Examples

### Example: s equal to rabbbit, t equal to rabbit

| Step | Result |
|---|---|
| Three different bs in s could each be the one skipped to spell rabbit | 3 distinct ways |
| Answer | 3 |

### Example: s equal to babgbag, t equal to bag

| Step | Result |
|---|---|
| Several different combinations of positions spell bag | 5 distinct ways |
| Answer | 5 |

### Edge case: t is an empty string

There is exactly one way to form an empty target from any string, by choosing no characters at all, so the answer is always 1.

---

## 5. How Should We Think?

Trying every possible subsequence of s and comparing it to t directly works, but the same partial matches get rebuilt many times across different subsequence choices.

> 💡 **How Should We Think?**
> 
> Observation 1: Define the count of ways to form the first j characters of t using the first i characters of s, building this up progressively as both prefixes grow.  
>   
> Observation 2: If the current character of s matches the character of t needed next, there are two ways to contribute, either use this character of s for that match, carrying forward the count from one fewer character in both strings, or skip this character of s entirely, carrying forward the count using one fewer character of s but the same amount of t.  
>   
> Observation 3: If the current character of s does not match, only the skip option applies, since this character of s cannot possibly be part of matching the current needed character of t.  
>   
> Observation 4: The base case is that there is always exactly one way to match an empty target using any prefix of s, corresponding to choosing no characters at all.

![](../images/distinct-subsequences/1786177032956-504751419.png)

*Each character of s either matches and extends the count, or is simply skipped over*

Building up counts progressively across prefixes of both strings reuses overlapping partial matches instead of ever generating full subsequences directly.

---

## 6. Brute Force Solution

Generate every possible subsequence of s directly, and count how many of them exactly equal t.

### Step by step algorithm

- For every character of s, try including it in the subsequence being built or excluding it.
- Once every character of s has been considered, check whether the resulting subsequence exactly equals t.
- Count how many of these generated subsequences match t exactly.

![](../images/distinct-subsequences/1786177033638-9162258.png)

*Brute force, generate every subsequence of s and count the ones matching t exactly*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void generate(string& s, int index, string current, string& t, int& count) {
    if (index == (int)s.size()) {
        if (current == t) count++;
        return;
    }
    generate(s, index + 1, current + s[index], t, count);   // include this character
    generate(s, index + 1, current, t, count);                 // exclude this character
}

int numDistinct(string s, string t) {
    int count = 0;
    generate(s, 0, "", t, count);
    return count;
}
```

**java**

```java
public class Main {
    void generate(String s, int index, String current, String t, int[] count) {
        if (index == s.length()) {
            if (current.equals(t)) count[0]++;
            return;
        }
        generate(s, index + 1, current + s.charAt(index), t, count);   // include this character
        generate(s, index + 1, current, t, count);                       // exclude this character
    }

    int numDistinct(String s, String t) {
        int[] count = {0};
        generate(s, 0, "", t, count);
        return count[0];
    }
}
```

**python**

```python
def generate(s, index, current, t, count):
    if index == len(s):
        if current == t:
            count[0] += 1
        return
    generate(s, index + 1, current + s[index], t, count)   # include this character
    generate(s, index + 1, current, t, count)                # exclude this character


def num_distinct(s, t):
    count = [0]
    generate(s, 0, "", t, count)
    return count[0]
```

### Why the code is written this way

- Every character of s is either included or excluded, guaranteeing every possible subsequence is generated exactly once.
- Comparing the final built subsequence against t directly counts every exact match, matching the problem definition precisely.

---

## 7. Analyze the Brute Force

This correctly counts every distinct subsequence matching t, since every possible subsequence of s is generated and compared.

> **Note**
> 
> **Time:** O of 2 to the power n, where n is the length of s, for generating every subsequence.  
> **Space:** O(n), for the recursion depth and the subsequence being built.

**Limitation:** the same partial matches between prefixes of s and t are rebuilt over and over across different subsequence choices, without ever being reused.

---

## 8. Optimize the Solution

> 💡 **Why Building Up Prefix Counts Together Is Far More Efficient**
> 
> Why generating every subsequence directly is unnecessary: the count of ways to match a given prefix of t using a given prefix of s only depends on smaller versions of the same two prefixes, exactly the kind of overlapping structure dynamic programming is designed to reuse.  
>   
> What changes: build a 2D table where each entry counts the ways to form a prefix of t using a prefix of s, filling it progressively from the smallest prefixes upward, combining the match and skip contributions at each character.

Create a table where entry at row i and column j represents the number of ways to form the first j characters of t using the first i characters of s. Every row's first column is 1, since an empty target is always matched exactly once. For each cell, if the corresponding characters of s and t match, add the count from one fewer character in both, plus the count from one fewer character of s alone. If they do not match, only carry forward the count from one fewer character of s alone.

---

## 9. Optimized Solution

Each table entry is computed once, directly from smaller prefix counts already filled in earlier in the table.

### Dry run for s equal to rabbbit, t equal to rabbit, focusing on the three b characters

| Position In s | Matches Current t Character | Contribution |
|---|---|---|
| first b | yes, matches the b needed in rabbit | adds a new way using this b |
| second b | yes, also matches | adds another new way using this b instead |
| third b | yes, also matches | adds yet another way, giving 3 total distinct ways |

![](../images/distinct-subsequences/1786177034273-991344511.png)

*Matching characters branch into two contributing counts, non matching characters only skip forward*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numDistinct(string s, string t) {
    int m = (int)s.size(), n = (int)t.size();
    vector<vector<unsigned long long>> dp(m + 1, vector<unsigned long long>(n + 1, 0));
    for (int i = 0; i <= m; i++) dp[i][0] = 1;      // an empty target is always matched exactly once
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            dp[i][j] = dp[i - 1][j];                  // always allowed to skip this character of s
            if (s[i - 1] == t[j - 1]) {
                dp[i][j] += dp[i - 1][j - 1];           // this character of s can also be used for a match
            }
        }
    }
    return (int)dp[m][n];
}

int main() {
    cout << numDistinct("rabbbit", "rabbit") << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int numDistinct(String s, String t) {
        int m = s.length(), n = t.length();
        long[][] dp = new long[m + 1][n + 1];
        for (int i = 0; i <= m; i++) dp[i][0] = 1;       // an empty target is always matched exactly once
        for (int i = 1; i <= m; i++) {
            for (int j = 1; j <= n; j++) {
                dp[i][j] = dp[i - 1][j];                   // always allowed to skip this character of s
                if (s.charAt(i - 1) == t.charAt(j - 1)) {
                    dp[i][j] += dp[i - 1][j - 1];            // this character of s can also be used for a match
                }
            }
        }
        return (int) dp[m][n];
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.numDistinct("rabbbit", "rabbit"));
    }
}
```

**python**

```python
def num_distinct(s, t):
    m, n = len(s), len(t)
    dp = [[0] * (n + 1) for _ in range(m + 1)]
    for i in range(m + 1):
        dp[i][0] = 1                     # an empty target is always matched exactly once
    for i in range(1, m + 1):
        for j in range(1, n + 1):
            dp[i][j] = dp[i - 1][j]        # always allowed to skip this character of s
            if s[i - 1] == t[j - 1]:
                dp[i][j] += dp[i - 1][j - 1]   # this character of s can also be used for a match
    return dp[m][n]


if __name__ == "__main__":
    print(num_distinct("rabbbit", "rabbit"))
```

### Why This Works

Every table entry correctly accounts for both ways a subsequence match count could grow, skipping the current character of s entirely, always valid, and additionally using it as a match when it equals the needed character of t. Since the table is filled with increasing prefix lengths of both strings, every entry only ever depends on entries already computed earlier, guaranteeing the final entry correctly reflects the total count of distinct ways t appears as a subsequence of the full s.

> **Note**
> 
> **Time:** O of m times n, where m and n are the lengths of s and t.  
> **Space:** O of m times n, for the full table, though it can be reduced to O(n) with careful row reuse.

---

## 10. Complexity Comparison

![](../images/distinct-subsequences/1786177034938-387311412.png)

*Counting matches through overlapping smaller subproblems avoids ever generating actual subsequences*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Generate every subsequence of s directly | O of 2 to the power n | O(n) | Correct but exponential, far too slow for longer strings. |
| 2D dynamic programming over prefixes | O of m times n | O of m times n | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a natural extension of Longest Common Subsequence style dynamic programming, shifted from finding the best match to counting every distinct way a match can occur.

### Common Mistakes

- Forgetting the base case that an empty target always has exactly one matching way, for every prefix of s, including the empty prefix.
- Adding the match contribution even when the characters do not actually match, incorrectly inflating the count.
- Using a fixed size integer type that can overflow for longer strings with many repeated matching characters, since counts can grow very large.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| t longer than s | No subsequence of s can match it, the answer is 0. |
| t empty | Exactly one way, choosing nothing, so the answer is always 1. |
| s and t identical | Exactly one way, using every character of s in order. |

### Interview Tips

Draw a small table by hand, since seeing exactly how the skip and match contributions combine at each cell makes the recurrence far easier to explain and verify correct.

> **Note**
> 
> If the interviewer asks **"how would this differ if repeated results counting the same final string only once were wanted instead"**, think: that would actually change the problem into checking whether t is a subsequence at all, a much simpler existence check, since this problem specifically wants every distinct choice of characters counted separately, even if they spell the same result.

### Interview Follow-up Questions

- How would you reduce the space usage from O of m times n down to O(n)?
- How does this problem relate to Longest Common Subsequence, and can you explain the difference in what each one computes?
- How would you also list a few example subsequences that match, not just count them?

### Pattern Connections

- Longest Common Subsequence, the closely related problem finding the length of the best match instead of counting every distinct one.
- Edit Distance, another two string dynamic programming problem using a very similarly structured 2D table.

> **Note**
> 
> Brute force: O of 2 to the power n time, O(n) space. Optimized: O of m times n time, O of m times n space, reducible to O(n).

---

## 12. Final Summary

- **Pattern:** two dimensional dynamic programming over prefixes of both strings, counting distinct matching subsequences.
- **Core Idea:** each character of s either matches the current needed character of t, contributing an extra way, or is simply skipped, and both contributions are added together.
- **Time:** O of 2 to the power n for the brute force, O of m times n for the optimized version.
- **Space:** O(n) for the brute force, O of m times n for the optimized version, reducible to O(n).
- **Most Important Observation:** an empty target always has exactly one matching way, for any prefix of s, which anchors the entire table.
- **Interview Difficulty:** hard, correctly combining the match and skip contributions is the main subtlety.
- **One line memory trick:** always carry forward the skip count, add the match count only when the characters actually agree.

---

# Practice in the code editor

## Problem

Given two strings s and t, return the number of distinct subsequences of s which equals t.

A subsequence of a string is a new string formed from the original string by deleting some (possibly zero) of the characters without changing the relative order of the remaining characters. Two subsequences are counted as different if they use a different set of positions in s, even when they spell the same string.

If t cannot be formed from s at all, the answer is 0.

The test cases are generated so that the answer fits on a 32-bit signed integer.

Input format: the first line is s and the second line is t.

Output format: print a single integer, the number of distinct subsequences of s equal to t.

## Examples

**Example 1**

```
Input:  s = "rabbbit", t = "rabbit"
Output: 3
```

s has three b's in a row and t needs two of them. Choosing which b to leave out gives 3 different ways: drop the first, the second or the third b.
**Example 2**

```
Input:  s = "babgbag", t = "bag"
Output: 5
```

Using 0 based positions in s, the ways are (0,1,3), (0,1,6), (0,5,6), (2,5,6) and (4,5,6), each picking a b, then an a, then a g in order.
**Example 3**

```
Input:  s = "abc", t = "d"
Output: 0
```

The letter d does not occur in s, so t cannot be formed.

## Constraints

- `1 <= s.length, t.length <= 1000`
- `s and t consist of English letters`

## Hints

<details><summary>Hint 1</summary>

dp[j] = ways to form the first j characters of t so far.

</details>

<details><summary>Hint 2</summary>

Scan s; for each character, update j from right to left.

</details>

<details><summary>Hint 3</summary>

When s's character equals t[j - 1], add dp[j - 1] to dp[j].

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
rabbbit
rabbit
```

Expected output:

```
3
```

