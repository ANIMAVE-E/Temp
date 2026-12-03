# Longest Palindromic Subsequence

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: strings, dynamic-programming · Category: Dynamic Programming

> Generating every subsequence directly versus interval dynamic programming over string ranges.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-palindromic-subsequence  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-palindromic-subsequence

## 1. Problem Statement

**Problem Summary:** Given a string s, return the length of the longest palindromic subsequence in s. A subsequence is a sequence derived by deleting some or no characters, without changing the order of the remaining characters.

![](../images/longest-palindromic-subsequence/1786177026905-962852560.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | s, a string. |
| Output | An integer, the length of the longest subsequence of s that reads the same forward and backward. |
| Constraint | The characters used do not need to be consecutive in s, only their relative order must be preserved. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Interval dynamic programming, building up the answer for progressively wider ranges of the string from smaller, already solved ranges. |
| Difficulty | Intermediate |
| Tags | Strings, Dynamic Programming |
| Interview Focus | Recognising the recursive relationship, matching outer characters extend the answer by two, mismatched ones require dropping one side and taking the better result. |

---

## 3. Understand the Problem

Unlike a substring, a subsequence can skip characters freely, as long as the relative order is kept. This gives much more flexibility in forming a palindrome, since characters do not need to be adjacent.

> **Imagine a string of beads in a fixed order, and picking out some of them, without rearranging, to form a smaller necklace that reads the same from both ends. Beads left in between the chosen ones can simply be skipped, as long as the picked beads themselves, in their original order, form a palindrome.**
> 
> Analogy: Picking Beads Off A String To Form A Symmetric Necklace

![](../images/longest-palindromic-subsequence/1786177027656-109307236.png)

*A subsequence does not need to use consecutive characters, only preserve their relative order*

---

## 4. Understand with Examples

### Example: s equal to bbbab

| Step | Result |
|---|---|
| Picking b, b, b, b out of order forms a palindrome | length 4 |
| Answer | 4 |

### Example: s equal to cbbd

| Step | Result |
|---|---|
| The best palindromic subsequence is bb | length 2 |
| Answer | 2 |

### Edge case: s already a palindrome, such as racecar

The entire string itself is already the best possible palindromic subsequence, so the answer equals the full length of s.

---

## 5. How Should We Think?

Comparing the first and last characters of a range, and deciding whether they can both be included, naturally builds the answer from smaller ranges upward.

> 💡 **How Should We Think?**
> 
> Observation 1: For any range of the string, if its first and last characters match, they can both be part of the palindrome, contributing 2 to the length, plus whatever the best palindromic subsequence is for the range strictly between them.  
>   
> Observation 2: If the first and last characters do not match, at least one of them cannot be part of the same outer pair, so the best answer for this range is the better of the answer for the range excluding the first character, or the range excluding the last character.  
>   
> Observation 3: A range of length 1 is trivially a palindrome of length 1 by itself, and an empty range has a palindromic subsequence length of 0, giving the base cases this recursion builds up from.  
>   
> Observation 4: Since this recursion depends only on smaller, contained ranges of the string, computing it for progressively wider ranges, from length 1 up to the full string, reuses previously computed smaller answers directly.

![](../images/longest-palindromic-subsequence/1786177028505-481280278.png)

*Comparing outer characters and recursing inward builds the answer from smaller ranges upward*

Solving for every range of the string, from the smallest up to the full string, reuses overlapping smaller ranges instead of ever generating subsequences directly.

---

## 6. Brute Force Solution

Generate every possible subsequence of the string directly, check which ones are palindromes, and keep the length of the longest one found.

### Step by step algorithm

- Generate every possible subsequence of s by choosing, for each character, whether to include it or not.
- Check whether each generated subsequence reads the same forward and backward.
- Keep the length of the longest one that is a valid palindrome.

![](../images/longest-palindromic-subsequence/1786177029188-736697419.png)

*Brute force, generate every subsequence directly and check each one for the palindrome property*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isPalindrome(string& s) {
    int left = 0, right = (int)s.size() - 1;
    while (left < right) {
        if (s[left] != s[right]) return false;
        left++; right--;
    }
    return true;
}

void generate(string& s, int index, string current, int& best) {
    if (index == (int)s.size()) {
        if (isPalindrome(current)) best = max(best, (int)current.size());
        return;
    }
    generate(s, index + 1, current + s[index], best);   // include this character
    generate(s, index + 1, current, best);                // exclude this character
}

int longestPalindromeSubseq(string s) {
    int best = 0;
    generate(s, 0, "", best);
    return best;
}
```

**java**

```java
public class Main {
    boolean isPalindrome(String s) {
        int left = 0, right = s.length() - 1;
        while (left < right) {
            if (s.charAt(left) != s.charAt(right)) return false;
            left++; right--;
        }
        return true;
    }

    void generate(String s, int index, String current, int[] best) {
        if (index == s.length()) {
            if (isPalindrome(current)) best[0] = Math.max(best[0], current.length());
            return;
        }
        generate(s, index + 1, current + s.charAt(index), best);   // include this character
        generate(s, index + 1, current, best);                       // exclude this character
    }

    int longestPalindromeSubseq(String s) {
        int[] best = {0};
        generate(s, 0, "", best);
        return best[0];
    }
}
```

**python**

```python
def is_palindrome(s):
    return s == s[::-1]


def generate(s, index, current, best):
    if index == len(s):
        if is_palindrome(current):
            best[0] = max(best[0], len(current))
        return
    generate(s, index + 1, current + s[index], best)   # include this character
    generate(s, index + 1, current, best)                # exclude this character


def longest_palindrome_subseq(s):
    best = [0]
    generate(s, 0, "", best)
    return best[0]
```

### Why the code is written this way

- Every character is either included or excluded, guaranteeing every possible subsequence is generated exactly once.
- The palindrome check is applied only once a full subsequence has been built, keeping the generation and validation steps clearly separate.

---

## 7. Analyze the Brute Force

This finds the correct longest palindromic subsequence, since every possible subsequence is generated and checked.

> **Note**
> 
> **Time:** O of 2 to the power n, times n for the palindrome check on each generated subsequence.  
> **Space:** O(n), for the recursion depth and the current subsequence being built.

**Limitation:** the exact same sub ranges of the string get reconsidered repeatedly across different subsequence choices, without ever reusing that overlapping work.

---

## 8. Optimize the Solution

> 💡 **Why Building Up From Smaller Ranges Is Far More Efficient**
> 
> Why generating every subsequence directly is wasteful: the answer for a given range of the string only depends on smaller ranges contained within it, and this relationship repeats constantly across different starting points, exactly the kind of overlap dynamic programming is built to exploit.  
>   
> What changes: build a table where each entry represents the longest palindromic subsequence length for a specific range of the string, filling it in from the smallest ranges up to the full string, using the outer character matching rule at each step.

Create a 2D table where entry at row left and column right represents the longest palindromic subsequence length within that range. Every single character range has length 1. For wider ranges, if the first and last characters match, the answer is 2 plus the answer for the range strictly inside them, otherwise it is the better of dropping the first or the last character. Fill the table by increasing range width, so smaller ranges are always ready before they are needed.

---

## 9. Optimized Solution

Each range's answer is computed exactly once, directly from smaller ranges already computed earlier in the fill order.

### Dry run for s equal to bbbab, focusing on the range covering the whole string

| Range | Outer Characters | Result |
|---|---|---|
| single characters | each is its own palindrome | length 1 each |
| b, b at the two ends | match | 2 plus the inner range's best |
| full string bbbab | b matches b at both ends | builds up to 4 |

![](../images/longest-palindromic-subsequence/1786177029857-929486652.png)

*Answers for small ranges are reused to build up the answer for progressively larger ranges*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int longestPalindromeSubseq(string s) {
    int n = (int)s.size();
    vector<vector<int>> dp(n, vector<int>(n, 0));
    for (int i = 0; i < n; i++) dp[i][i] = 1;          // single character ranges
    for (int len = 2; len <= n; len++) {
        for (int left = 0; left + len - 1 < n; left++) {
            int right = left + len - 1;
            if (s[left] == s[right]) {
                dp[left][right] = 2 + (len == 2 ? 0 : dp[left + 1][right - 1]);   // both outer characters match
            } else {
                dp[left][right] = max(dp[left + 1][right], dp[left][right - 1]);   // drop one side
            }
        }
    }
    return dp[0][n - 1];
}

int main() {
    cout << longestPalindromeSubseq("bbbab") << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int longestPalindromeSubseq(String s) {
        int n = s.length();
        int[][] dp = new int[n][n];
        for (int i = 0; i < n; i++) dp[i][i] = 1;          // single character ranges
        for (int len = 2; len <= n; len++) {
            for (int left = 0; left + len - 1 < n; left++) {
                int right = left + len - 1;
                if (s.charAt(left) == s.charAt(right)) {
                    dp[left][right] = 2 + (len == 2 ? 0 : dp[left + 1][right - 1]);   // both outer characters match
                } else {
                    dp[left][right] = Math.max(dp[left + 1][right], dp[left][right - 1]);   // drop one side
                }
            }
        }
        return dp[0][n - 1];
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.longestPalindromeSubseq("bbbab"));
    }
}
```

**python**

```python
def longest_palindrome_subseq(s):
    n = len(s)
    dp = [[0] * n for _ in range(n)]
    for i in range(n):
        dp[i][i] = 1                      # single character ranges
    for length in range(2, n + 1):
        for left in range(0, n - length + 1):
            right = left + length - 1
            if s[left] == s[right]:
                dp[left][right] = 2 + (0 if length == 2 else dp[left + 1][right - 1])   # both outer characters match
            else:
                dp[left][right] = max(dp[left + 1][right], dp[left][right - 1])          # drop one side
    return dp[0][n - 1]


if __name__ == "__main__":
    print(longest_palindrome_subseq("bbbab"))
```

### Why This Works

Every range's answer is built entirely from smaller ranges that were already computed earlier, since the table is filled in order of increasing range width. Matching outer characters always safely extend the best inner answer by two, since they can always be added as the new outermost pair of the palindrome, and when they do not match, dropping either side and taking the better remaining option correctly covers every possibility without missing any valid palindrome.

> **Note**
> 
> **Time:** O of n squared, filling a table of n squared ranges, each computed in constant time from smaller ranges.  
> **Space:** O of n squared, for the full 2D table, though it can be reduced to O(n) with careful row reuse.

---

## 10. Complexity Comparison

![](../images/longest-palindromic-subsequence/1786177030505-626648300.png)

*Building up from smaller ranges reuses work instead of generating every subsequence separately*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Generate every subsequence directly | O of 2 to the power n times n | O(n) | Correct but exponential, far too slow beyond short strings. |
| Interval dynamic programming | O of n squared | O of n squared | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is the standard introduction to interval dynamic programming over strings, a pattern reused across many problems asking about substrings or subsequences within a range.

### Common Mistakes

- Filling the table in the wrong order, accessing a range's answer before the smaller ranges it depends on have actually been computed.
- Forgetting the special case for a range of exactly length 2, where there is no inner range to add to when the outer characters match.
- Confusing this with the longest palindromic substring problem, which requires consecutive characters, a different and separate problem.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty string | The answer is 0. |
| Single character string | The answer is 1, trivially a palindrome by itself. |
| String already a palindrome | The answer equals the full length of the string. |

### Interview Tips

Draw a small table by hand for a short example string, since visualizing how ranges of increasing width depend on smaller ranges makes the fill order and recurrence much easier to explain clearly.

> **Note**
> 
> If the interviewer asks **"how would you also return the actual longest palindromic subsequence, not just its length"**, think: trace back through the table from the full range, following whichever case, matching outer characters or the better of dropping a side, actually produced each entry's value.

### Interview Follow-up Questions

- How would you find the longest palindromic substring instead, which requires consecutive characters?
- How would you reduce the space usage from O of n squared down to O(n)?
- How would this relate to the longest common subsequence of a string and its own reverse?

### Pattern Connections

- Longest Common Subsequence, since the longest palindromic subsequence of s equals the longest common subsequence of s and its reverse.
- Palindrome Partitioning and Minimum Insertions to Make a String Palindrome, which also use interval dynamic programming over string ranges.

> **Note**
> 
> Brute force: O of 2 to the power n times n time, O(n) space. Optimized: O of n squared time, O of n squared space, reducible to O(n).

---

## 12. Final Summary

- **Pattern:** interval dynamic programming, building the answer for wider ranges of the string from smaller, already solved ranges.
- **Core Idea:** matching outer characters extend the inner range's best answer by two, mismatched ones require dropping one side and taking the better result.
- **Time:** O of 2 to the power n times n for the brute force, O of n squared for the optimized version.
- **Space:** O(n) for the brute force, O of n squared for the optimized version, reducible to O(n).
- **Most Important Observation:** a subsequence's flexibility, skipping characters freely, is exactly what allows this range based recursive breakdown to work cleanly.
- **Interview Difficulty:** medium, a strong first exposure to interval dynamic programming over strings.
- **One line memory trick:** matching ends add two plus the inner answer, mismatched ends take the better of dropping either side.

---

# Practice in the code editor

## Problem

Given a string s, find the longest palindromic subsequence's length in s.

A subsequence is a sequence that can be derived from another sequence by deleting some or no elements without changing the order of the remaining elements.

A palindrome reads the same forwards and backwards. Unlike a substring, the characters of a subsequence do not have to be next to each other in s. Every single character is a palindrome, so the answer is at least 1.

Input format: One line containing the string s.

Output format: Print a single integer, the length of the longest palindromic subsequence.

## Examples

**Example 1**

```
Input:  s = "bbbab"
Output: 4
```

One possible longest palindromic subsequence is "bbbb".
**Example 2**

```
Input:  s = "cbbd"
Output: 2
```

One possible longest palindromic subsequence is "bb".
**Example 3**

```
Input:  s = "agbdba"
Output: 5
```

Deleting 'g' leaves "abdba", which is a palindrome of length 5.

## Constraints

- `1 <= s.length <= 1000`
- `s consists only of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

dp[i][j] is the answer for s[i..j].

</details>

<details><summary>Hint 2</summary>

If s[i] == s[j], dp[i][j] = dp[i + 1][j - 1] + 2.

</details>

<details><summary>Hint 3</summary>

Otherwise take the better of dropping either end.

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
bbbab
```

Expected output:

```
4
```

