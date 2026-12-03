# Longest Common Subsequence

Difficulty: **Beginner** · Level 2 · 8 min read · Tags: dynamic programming, string · Category: Dynamic Programming

> Brute force to optimized: unmemoized recursive match/drop exploration versus a 2D bottom-up DP grid.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-common-subsequence  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-common-subsequence

## 1. Problem Statement

**Problem Summary:** Given two strings text1 and text2, return the length of their longest common subsequence (a sequence appearing in both strings in the same relative order, not necessarily contiguous); return 0 if there is none.

![](../images/longest-common-subsequence/1785433342379-227081546.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | text1, text2 |
| Output | Length of their longest common subsequence |
| Goal | dp[i][j] = LCS length of text1's first i characters and text2's first j characters |
| Constraints | Up to 1000 characters each |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Longest common subsequence between two strings" | The classic 2D string-matching DP: comparing the LAST characters of both prefixes decides whether to extend diagonally or take the best of dropping one character from either string |

---

## 3. Understand the Problem

Define dp[i][j] as the LCS length between the first i characters of text1 and the first j characters of text2. If the LAST characters of these two prefixes MATCH, they can both be included in the subsequence, so dp[i][j] = dp[i-1][j-1] + 1. If they do NOT match, at least one of the two last characters cannot be part of the optimal subsequence ending here, so dp[i][j] is the BETTER of dropping the last character of text1 (dp[i-1][j]) or dropping the last character of text2 (dp[i][j-1]).

> **Analogy: Finding the Longest Shared Storyline Between Two Different Retellings**
> 
> Picture comparing two different retellings of a story, looking for the longest sequence of shared plot points that appear in the same order in both (though other details may differ or be skipped). If both retellings' latest plot point matches, it extends a shared storyline found earlier; if not, the best shared storyline so far is whichever retelling, with its very last point dropped, gives a longer match.

![](../images/longest-common-subsequence/1785433344410-154878552.png)

*Matching last characters extend the diagonal LCS by 1; otherwise take the best of dropping one character from either string*

---

## 4. Understand with Examples

### Example: text1 = "abcde", text2 = "ace"

Result: 3 (the subsequence "ace").

### Example: text1 = "abc", text2 = "abc"

Result: 3 (the strings are identical).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: dp[i][0] and dp[0][j] are always 0, since an empty string shares no subsequence with anything.  
>   
> Observation 2: If text1[i-1] equals text2[j-1] (the last characters of the current prefixes), this shared character can extend whatever LCS existed between the prefixes BEFORE it, so dp[i][j] = dp[i-1][j-1] + 1.  
>   
> Observation 3: If they do NOT match, the LCS at this point cannot use BOTH of these last characters together, so the best answer is the larger of dp[i-1][j] (drop text1's last character) and dp[i][j-1] (drop text2's last character).  
>   
> Observation 4: Filling this 2D grid row by row (or column by column) builds the answer up to dp[m][n], the final result.

This leads to a 2D bottom-up DP grid, comparing characters and either extending diagonally or taking the better of the top and left neighbors.

---

## 6. Brute Force Solution

Recursively try including or excluding characters from both strings, without memoization, exploring every possible way to align a common subsequence.

**python**

```python
def lcs_brute(text1, text2, i, j):
    if i == len(text1) or j == len(text2):
        return 0
    if text1[i] == text2[j]:
        return 1 + lcs_brute(text1, text2, i + 1, j + 1)          # extend the match
    return max(lcs_brute(text1, text2, i + 1, j), lcs_brute(text1, text2, i, j + 1))   # drop one side
```

**java**

```java
// Conceptually: recursively try matching the current characters (if
// equal, advance both), or dropping a character from either string (if
// not equal), without memoization. Correct, but recomputes the same
// (i, j) sub-positions repeatedly, costing exponential time.
```

### Why the code is written this way

- Recursively exploring match/drop choices directly implements the definition.
- This recomputes the same (i, j) sub-positions repeatedly across different recursive paths, costing exponential time; a 2D DP grid computes each sub-position exactly once.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2 raised to (m+n)) without memoization.  
> **Space:** O(m+n) recursion depth.

**Limitation:** a 2D DP grid computes each (i, j) sub-position exactly once, reusing smaller sub-positions directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build a (m+1) by (n+1) DP grid, with the first row and column all 0. For i from 1 to m and j from 1 to n: if text1[i-1] equals text2[j-1], set dp[i][j] = dp[i-1][j-1] + 1; otherwise, set dp[i][j] = max(dp[i-1][j], dp[i][j-1]). Return dp[m][n].

Use a 2D bottom-up DP grid, extending diagonally on a match or taking the better of the top and left neighbors otherwise.

---

## 9. Optimized Solution

### Dry run for text1 = "abcde", text2 = "ace"

| Comparison | Match? | dp value |
|---|---|---|
| a vs a | yes | dp[1][1] = dp[0][0]+1 = 1 |
| b vs c (no match with a further along) | no | best of neighbors |
| c vs c | yes | dp[3][2] = dp[2][1]+1 = 2 |
| e vs e (final) | yes | dp[5][3] = dp[4][2]+1 = 3 |

**python**

```python
def longest_common_subsequence(text1, text2):
    m, n = len(text1), len(text2)
    dp = [[0] * (n + 1) for _ in range(m + 1)]
    for i in range(1, m + 1):
        for j in range(1, n + 1):
            if text1[i - 1] == text2[j - 1]:
                dp[i][j] = dp[i - 1][j - 1] + 1                    # extend the diagonal match
            else:
                dp[i][j] = max(dp[i - 1][j], dp[i][j - 1])            # best of dropping one side
    return dp[m][n]
```

**java**

```java
public class Main {
    static int longestCommonSubsequence(String text1, String text2) {
        int m = text1.length(), n = text2.length();
        int[][] dp = new int[m + 1][n + 1];
        for (int i = 1; i <= m; i++) {
            for (int j = 1; j <= n; j++) {
                if (text1.charAt(i - 1) == text2.charAt(j - 1)) {
                    dp[i][j] = dp[i - 1][j - 1] + 1;                      // extend the diagonal match
                } else {
                    dp[i][j] = Math.max(dp[i - 1][j], dp[i][j - 1]);        // best of dropping one side
                }
            }
        }
        return dp[m][n];
    }
}
```

**cpp**

```cpp
int longestCommonSubsequence(string text1, string text2) {
    int m = text1.size(), n = text2.size();
    vector<vector<int>> dp(m + 1, vector<int>(n + 1, 0));
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (text1[i - 1] == text2[j - 1]) {
                dp[i][j] = dp[i - 1][j - 1] + 1;                         // extend the diagonal match
            } else {
                dp[i][j] = max(dp[i - 1][j], dp[i][j - 1]);                 // best of dropping one side
            }
        }
    }
    return dp[m][n];
}
```

### Why This Works

Comparing the last characters of the two current prefixes at every (i, j) correctly captures whether a shared character can extend a previously found common subsequence (diagonal case), or whether the best answer must come from ignoring the last character of one string or the other (the max of the top and left neighbors); building this bottom-up guarantees all smaller sub-positions a cell depends on are already correctly computed.

> **Time and Space Complexity**
> 
> **Time:** O(m times n).  
> **Space:** O(m times n), reducible to O(min(m,n)) using a rolling row.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive, match/drop choices, no memoization | O(2^(m+n)) | O(m+n) recursion depth | Correct, but exponential. |
| 2D bottom-up DP grid | O(m times n) | O(m times n), reducible to O(min(m,n)) | The expected, efficient solution. |

---

## 11. Key Takeaways

Longest Common Subsequence is the foundational two-string comparison DP problem, underlying diff tools, DNA sequence alignment, and many other string-matching techniques.

### Common Mistakes

- Confusing subsequence (order preserved, not necessarily contiguous) with substring (must be contiguous), leading to an entirely different, incorrect algorithm.
- Off-by-one errors when indexing text1[i-1] and text2[j-1] versus the DP grid's 1-indexed dimensions.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| One string is empty | The LCS length is 0. |
| The two strings are identical | The LCS length equals the full string length. |

### Interview Tips

Explicitly stating "matching last characters extend diagonally, otherwise take the best of dropping one character from either string" is the exact recurrence to communicate clearly and quickly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"longest common subsequence between two strings"**, think: a 2D DP grid comparing characters, extending diagonally on a match.

### Interview Follow-up Questions

- How would you also reconstruct the actual longest common subsequence string, not just its length, by backtracking through the DP grid?

### Pattern Connections

- Edit Distance and Longest Common Substring, both closely related two-string DP problems using a similar grid structure.

> **Complexity Summary**
> 
> The unmemoized recursive approach costs O(2^(m+n)); the 2D DP grid costs O(m times n), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** 2D bottom-up dynamic programming comparing two strings character by character.
- **Core Idea:** matching characters extend the diagonal by 1; mismatched characters take the best of dropping one character from either string.
- **Time:** O(2^(m+n)) for the brute force, O(m times n) for the DP approach.
- **Space:** O(m+n) recursion depth for the brute force, O(m times n) (reducible to O(min(m,n))) for the DP approach.
- **Most Important Observation:** subsequence means order-preserved, not necessarily contiguous, a key distinction from substring problems.
- **Interview Difficulty:** a very frequently asked, foundational medium-level DP problem.
- **One line memory trick:** match extends the diagonal; mismatch takes the better neighbor.

---

# Practice in the code editor

## Problem

Given two strings text1 and text2, return the length of their longest common subsequence. If there is no common subsequence, return 0.

A subsequence of a string is a new string generated from the original string with some characters (can be none) deleted without changing the relative order of the remaining characters. For example, "ace" is a subsequence of "abcde".

A common subsequence of two strings is a subsequence that is common to both strings. The characters do not need to be next to each other in either string, only in the same order.

Input format: The first line contains text1 and the second line contains text2.

Output format: Print a single integer, the length of the longest common subsequence.

## Examples

**Example 1**

```
Input:  text1 = "abcde", text2 = "ace"
Output: 3
```

The longest common subsequence is "ace" and its length is 3.
**Example 2**

```
Input:  text1 = "abc", text2 = "abc"
Output: 3
```

The longest common subsequence is "abc", the whole string, and its length is 3.

## Constraints

- `1 <= text1.length, text2.length <= 1000`
- `text1 and text2 consist of only lowercase English characters`

## Hints

<details><summary>Hint 1</summary>

dp[i][j] is the LCS length of the first i and first j characters.

</details>

<details><summary>Hint 2</summary>

Matching last characters: dp[i][j] = dp[i-1][j-1] + 1.

</details>

<details><summary>Hint 3</summary>

Otherwise: dp[i][j] = max(dp[i-1][j], dp[i][j-1]).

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
abcde
ace
```

Expected output:

```
3
```

