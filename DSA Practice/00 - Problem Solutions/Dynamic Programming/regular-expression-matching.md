# Regular Expression Matching

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: dynamic programming, string · Category: Dynamic Programming

> Brute force to optimized: unmemoized recursive exploration of star branches versus a 2D bottom-up DP grid.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/regular-expression-matching  
Code editor: https://algorithmxlr8.io/solve-dsa/regular-expression-matching

## 1. Problem Statement

**Problem Summary:** Given a string s and a pattern p containing "." (matches any single character) and "*" (matches zero or more of the PRECEDING element), implement regular expression matching that covers the ENTIRE string s (not just a partial match).

![](../images/regular-expression-matching/1785433861661-198486879.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | s, pattern p |
| Output | true if p matches all of s |
| Key Insight | A pattern character followed by "*" can either be skipped entirely (zero occurrences) or consume one matching s character while staying at the same pattern position (to allow repeating) |
| Constraints | Up to 20 characters each |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Full-string pattern matching with wildcard-like repetition" | The classic 2D string-matching DP: dp[i][j] tracks whether s's first i characters match pattern's first j characters, with a special branching rule for "*" |

---

## 3. Understand the Problem

Define dp[i][j] as true if the first i characters of s match the first j characters of pattern. If pattern[j-1] is a normal character or ".", it must directly match s[i-1] (or be "."), extending dp[i-1][j-1]. If pattern[j-1] is "*", it refers to the character BEFORE it, and there are two options: use ZERO occurrences of that preceding character (skip both it and the "*", checking dp[i][j-2]), or, if that preceding character matches s[i-1] (or is "."), use ONE MORE occurrence, checking dp[i-1][j] (staying at the same pattern position, since "*" can match many characters).

> **Analogy: A Stamp That Can Be Used Zero, One, or Many Times in a Row**
> 
> Picture matching a document against a template where certain template elements are marked "repeatable" (usable zero, one, or many times in a row). At each point, either that repeatable element is skipped entirely, or one more repetition is consumed from the document while still allowing further repetitions afterward.

![](../images/regular-expression-matching/1785433863881-604107461.png)

*A pattern-char-plus-star can be skipped (zero uses) or extended by one matching character (staying at the same pattern position)*

---

## 4. Understand with Examples

### Example: s = "aa", p = "a"

Result: false (pattern "a" cannot cover the entire "aa").

### Example: s = "aa", p = "a*"

Result: true ("a*" matches zero or more "a"s, covering "aa").

### Example: s = "ab", p = ".*"

Result: true (".*" matches any sequence of any characters).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: dp[0][0] is true (empty matches empty). dp[0][j] (empty s against a pattern prefix) can only be true if that prefix consists entirely of "x*" pairs each reducible to zero occurrences.  
>   
> Observation 2: If pattern[j-1] is a normal character or ".", it must directly match s[i-1], extending dp[i-1][j-1] only if that direct match succeeds.  
>   
> Observation 3: If pattern[j-1] is "*", dp[i][j] is true if EITHER dp[i][j-2] is true (use zero occurrences of the preceding element, skip both it and the star), OR the preceding pattern element matches s[i-1] (or is ".") AND dp[i-1][j] is true (use one more occurrence, staying at the same pattern position for potentially even more repetitions).  
>   
> Observation 4: Filling this grid row by row (or via memoized recursion) builds up to dp[m][n], the final answer.

This leads to a 2D bottom-up DP grid, with a special branching rule wherever the pattern has a "*", combining a skip option and an extend option.

---

## 6. Brute Force Solution

Recursively try both branches of a "*" (skip it, or consume one matching character and recurse without advancing the pattern), without memoization.

**python**

```python
def is_match_brute(s, p, i, j):
    if j == len(p):
        return i == len(s)
    first_match = i < len(s) and (p[j] == '.' or p[j] == s[i])
    if j + 1 < len(p) and p[j + 1] == '*':
        return (is_match_brute(s, p, i, j + 2)                    # skip: zero occurrences
                or (first_match and is_match_brute(s, p, i + 1, j)))  # extend: one more occurrence
    return first_match and is_match_brute(s, p, i + 1, j + 1)
```

**java**

```java
// Conceptually: recursively try the two branches of a '*' (skip it
// entirely, or consume one matching character and stay at the same
// pattern position), without memoization. Correct, but recomputes the
// same (i, j) sub-positions repeatedly, costing exponential time.
```

### Why the code is written this way

- Recursively trying both star branches directly implements the definition.
- This recomputes the same (i, j) sub-positions repeatedly across different branches, costing exponential time; a 2D DP grid computes each sub-position exactly once.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential without memoization, in the worst case.  
> **Space:** O(m+n) recursion depth.

**Limitation:** a 2D DP grid computes each (i, j) sub-position exactly once, reusing smaller sub-positions directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build a (m+1) by (n+1) boolean DP grid, with dp[0][0] = true. Fill dp[0][j] for patterns that could match an empty string (only possible via trailing "x*" pairs reducible to zero occurrences). For i from 1 to m and j from 1 to n: if pattern[j-1] is "*", set dp[i][j] = dp[i][j-2] (skip) OR (the preceding pattern element matches s[i-1] AND dp[i-1][j]) (extend); otherwise, if pattern[j-1] matches s[i-1] directly (equal or "."), set dp[i][j] = dp[i-1][j-1]. Return dp[m][n].

Use a 2D bottom-up DP grid, with a special branching rule (skip or extend) wherever the pattern has a "*".

---

## 9. Optimized Solution

### Dry run for s = "aa", p = "a*"

| Cell | Reasoning |
|---|---|
| dp[0][0] | true, empty matches empty |
| dp[0][2] ("a*") | true, zero occurrences of "a" |
| dp[1][2] | true, extend using dp[0][2] since "a" matches s[0] |
| dp[2][2] (final) | true, extend using dp[1][2] since "a" matches s[1] |

**python**

```python
def is_match(s, p):
    m, n = len(s), len(p)
    dp = [[False] * (n + 1) for _ in range(m + 1)]
    dp[0][0] = True
    for j in range(1, n + 1):
        if p[j - 1] == '*':
            dp[0][j] = dp[0][j - 2]                              # zero occurrences
    for i in range(1, m + 1):
        for j in range(1, n + 1):
            if p[j - 1] == '*':
                dp[i][j] = dp[i][j - 2] or (                        # skip (zero occurrences)
                    (p[j - 2] == '.' or p[j - 2] == s[i - 1]) and dp[i - 1][j]   # extend (one more)
                )
            elif p[j - 1] == '.' or p[j - 1] == s[i - 1]:
                dp[i][j] = dp[i - 1][j - 1]                          # direct character/dot match
    return dp[m][n]
```

**java**

```java
public class Main {
    static boolean isMatch(String s, String p) {
        int m = s.length(), n = p.length();
        boolean[][] dp = new boolean[m + 1][n + 1];
        dp[0][0] = true;
        for (int j = 1; j <= n; j++) {
            if (p.charAt(j - 1) == '*') dp[0][j] = dp[0][j - 2];        // zero occurrences
        }
        for (int i = 1; i <= m; i++) {
            for (int j = 1; j <= n; j++) {
                if (p.charAt(j - 1) == '*') {
                    boolean skip = dp[i][j - 2];
                    boolean extend = (p.charAt(j - 2) == '.' || p.charAt(j - 2) == s.charAt(i - 1)) && dp[i - 1][j];
                    dp[i][j] = skip || extend;
                } else if (p.charAt(j - 1) == '.' || p.charAt(j - 1) == s.charAt(i - 1)) {
                    dp[i][j] = dp[i - 1][j - 1];                             // direct character/dot match
                }
            }
        }
        return dp[m][n];
    }
}
```

**cpp**

```cpp
bool isMatch(string s, string p) {
    int m = s.size(), n = p.size();
    vector<vector<bool>> dp(m + 1, vector<bool>(n + 1, false));
    dp[0][0] = true;
    for (int j = 1; j <= n; j++) {
        if (p[j - 1] == '*') dp[0][j] = dp[0][j - 2];                   // zero occurrences
    }
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (p[j - 1] == '*') {
                bool skip = dp[i][j - 2];
                bool extend = (p[j - 2] == '.' || p[j - 2] == s[i - 1]) && dp[i - 1][j];
                dp[i][j] = skip || extend;
            } else if (p[j - 1] == '.' || p[j - 1] == s[i - 1]) {
                dp[i][j] = dp[i - 1][j - 1];                                // direct character/dot match
            }
        }
    }
    return dp[m][n];
}
```

### Why This Works

For a normal pattern character (or "."), a direct match simply extends the diagonal sub-problem, exactly as expected. For a "*", correctly modeling BOTH possible uses, zero occurrences (skip, checking two positions back in the pattern) and one additional occurrence (extend, staying at the same pattern column while advancing s by one character), correctly captures every valid way the repeated element could account for zero or more matching characters, with the OR of these two branches giving the correct overall result at every cell.

> **Time and Space Complexity**
> 
> **Time:** O(m times n).  
> **Space:** O(m times n), reducible to O(n) using a rolling row.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive, try both star branches, no memoization | Exponential worst case | O(m+n) recursion depth | Correct, but far too slow. |
| 2D bottom-up DP grid | O(m times n) | O(m times n), reducible to O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Regular Expression Matching is a hallmark hard 2D string DP problem, requiring careful handling of the "*" quantifier's two distinct possible uses (skip or extend).

### Common Mistakes

- Forgetting the "zero occurrences" (skip) branch of "*", handling only the "extend" branch and missing valid matches.
- Incorrectly indexing the character BEFORE the "*" (at position j-2, not j-1) when checking if it matches the current s character.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Pattern is entirely reducible to empty via trailing "x*" pairs | Can match an empty string. |
| Pattern ".*" | Matches any string, since "." matches anything and "*" allows any repeat count. |

### Interview Tips

Explicitly stating "a star has two uses: use it zero times (skip), or use it one more time (extend, staying at the same pattern position)" is the exact recurrence to communicate precisely.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"regular expression matching with wildcard characters and repetition"**, think: 2D DP with a special skip-or-extend branch for the "*" quantifier.

### Interview Follow-up Questions

- How would you extend this to support additional regex features, like "+" (one or more) or character classes like "[abc]"?

### Pattern Connections

- Wildcard Matching, a very closely related problem using "?" and "*" with slightly different (simpler) semantics.

> **Complexity Summary**
> 
> The unmemoized recursive approach costs exponential time in the worst case; the 2D DP grid costs O(m times n), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** 2D bottom-up dynamic programming with a special skip-or-extend branch for the "*" quantifier.
- **Core Idea:** a "*" can be used zero times (skip two pattern positions back) or one more time (extend, staying at the same pattern position).
- **Time:** exponential worst case for the brute force, O(m times n) for the DP approach.
- **Space:** O(m+n) recursion depth for the brute force, O(m times n) (reducible to O(n)) for the DP approach.
- **Most Important Observation:** "*" always refers to the SINGLE character immediately preceding it in the pattern.
- **Interview Difficulty:** a very challenging, classic hard-tier DP problem.
- **One line memory trick:** star means skip it, or use one more and stay put.

---

# Practice in the code editor

## Problem

Given an input string s and a pattern p, implement regular expression matching with support for '.' and '*' where:
- '.' Matches any single character.
- '*' Matches zero or more of the preceding element.

The matching should cover the entire input string (not partial).

A '*' always applies to the single character (or '.') directly before it, never to a longer group. So "a*" matches "", "a", "aa" and so on, ".*" matches any string including the empty one, and "c*a*b" matches "aab" because "c*" can match zero characters. Every other character in p must match the same character in s. A pattern can match only if, after using all of p, every character of s has been matched.

Input format: the first line contains the string s and the second line contains the pattern p.

Output format: print true if p matches the entire string s, otherwise print false (lowercase).

## Examples

**Example 1**

```
Input:  s = "aa", p = "a"
Output: false
```

"a" does not match the entire string "aa": the pattern has one character and cannot match two.
**Example 2**

```
Input:  s = "ab", p = ".*"
Output: true
```

".*" means "zero or more (*) of any character (.)", so it matches "ab".

## Constraints

- `1 <= s.length <= 20`
- `1 <= p.length <= 20`
- `s contains only lowercase English letters`
- `p contains only lowercase English letters, '.', and '*'`
- `It is guaranteed for each appearance of the character '*', there will be a previous valid character to match`

## Hints

<details><summary>Hint 1</summary>

A normal pattern character must directly match, extending the diagonal.

</details>

<details><summary>Hint 2</summary>

A "*" refers to the character before it: it can be used zero times (skip) or one more time (extend, staying put).

</details>

<details><summary>Hint 3</summary>

dp[i][j] combines these cases; the answer is dp[m][n].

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
aa
a
```

Expected output:

```
false
```

