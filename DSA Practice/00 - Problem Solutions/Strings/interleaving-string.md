# Interleaving String

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: strings, dynamic-programming · Category: Strings

> Brute force to optimized: exponential backtracking versus a 2D dynamic programming table versus a rolling 1D array.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/interleaving-string  
Code editor: https://algorithmxlr8.io/solve-dsa/interleaving-string

## 1. Problem Statement

**Problem Summary:** Given three strings s1, s2, and s3, determine whether s3 can be formed by interleaving the characters of s1 and s2, while preserving the relative order of characters within each of s1 and s2.

![](../images/interleaving-string/1784802662955-925859340.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return true if s3 can be formed by interleaving s1 and s2 while preserving each one's own internal character order. |
| Input | s1, s2, and s3, three strings of lowercase English letters. |
| Output | A single boolean, true if a valid interleaving exists. |
| Constraints | 0 <= s1.length, s2.length <= 100, s3.length equals s1.length plus s2.length for any true answer to be possible. |
| Requirements | Characters from s1 must appear in s3 in the same relative order as in s1, and likewise for s2, though the two can be woven together in any pattern. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A 2D dynamic programming table over positions in s1 and s2, further reduced to a single rolling row. |
| Difficulty | Advanced |
| Tags | Strings, Dynamic Programming |
| Interview Focus | Recognizing that the recursive backtracking revisits identical (characters consumed from s1, characters consumed from s2) states repeatedly, exactly the shape Wildcard Matching already showed a 2D table eliminates. |

---

## 3. Understand the Problem

Given three strings **s1**, **s2**, and **s3**, determine whether s3 can be formed by interleaving the characters of s1 and s2, while preserving the relative order of characters within each of s1 and s2.

> **Analogy: Riffle Shuffling Two Card Decks Into One**
> 
> Like riffle shuffling two separate decks of cards together into a single pile: cards from each original deck keep their own internal order, but they can be interleaved with each other in any pattern.

![](../images/interleaving-string/1784709266942-194753782.png)

*Merge two strings, preserving each one's own internal order, to form a third*

---

## 4. Understand with Examples

### Example: s1 = "aabcc", s2 = "dbbca", s3 = "aadbbcbcac"

| Step | Result | Why |
|---|---|---|
| s3 can be built by weaving characters from s1 and s2 while keeping each one's internal order | a valid interleaving exists | every character of s3 can be traced back to either s1 or s2, in the exact order it appears there |
| Answer | true | a valid weaving exists that reproduces s3 exactly |

### Example: s1 = "aabcc", s2 = "dbbca", s3 = "aadbbbaccc"

| Step | Result | Why |
|---|---|---|
| No way to weave s1 and s2 together reproduces this exact s3 | the character counts or order break down | no assignment of each character in s3 back to s1 or s2 preserves both original orders |
| Answer | false | no valid interleaving exists |

### Edge case: s1 and s2 both empty

If s1 and s2 are both empty, the only valid interleaving is also an empty string, so this is true only if s3 is empty too, otherwise **false**.

---

## 5. How Should We Think?

It helps to ask whether the recursive choice at each step ever leads back to a situation already explored.

> 💡 **How Should We Think?**
> 
> Observation 1: Wildcard Matching already showed that when a recursion revisits the exact same pair of positions repeatedly, through different sequences of earlier choices, a 2D table computes each pair's answer exactly once instead of re-exploring it.  
>   
> Observation 2: Here, the pair worth tracking is how many characters have been consumed from s1 and how many from s2, since together they always determine exactly which character of s3 comes next, at position i plus j.  
>   
> Observation 3: A cell dp[i][j] is true exactly when either the character just before it came validly from s1 (dp[i minus 1][j] was true, and s1's next character matches) or from s2 (dp[i][j minus 1] was true, and s2's next character matches), the same two branches the brute force recursion tried, just computed once each.  
>   
> Observation 4: Tracing s1 equal to "ab", s2 equal to "cd", s3 equal to "acbd" through the table confirms it, converging cell by cell to dp[2][2] true, correctly identifying the valid interleaving a (from s1), c (from s2), b (from s1), d (from s2).

Recognizing that the recursion revisits identical (characters consumed from s1, characters consumed from s2) pairs is what turns exponential backtracking into a 2D table computed once, cell by cell, exactly as with Wildcard Matching.

---

## 6. Brute Force Solution

Recursively try both choices at every step: take the next character from s1, or take the next character from s2, provided it matches the next required character of s3, backtracking whenever a choice leads to a dead end.

### Step by step algorithm

- If both s1 and s2 are fully consumed, check whether s3 is also fully consumed.
- If the next character of s1 matches the next required character of s3, recursively try consuming it.
- If the next character of s2 also matches, recursively try consuming it as well.
- Succeed if either recursive path succeeds.

**python**

```python
def is_interleave(s1, s2, s3):
    def helper(i, j):
        if i == len(s1) and j == len(s2):
            return i + j == len(s3)
        k = i + j
        if k >= len(s3):
            return False
        take_s1 = i < len(s1) and s1[i] == s3[k] and helper(i + 1, j)
        take_s2 = j < len(s2) and s2[j] == s3[k] and helper(i, j + 1)
        return take_s1 or take_s2                                 # either path succeeding is enough

    if len(s1) + len(s2) != len(s3):
        return False
    return helper(0, 0)


if __name__ == "__main__":
    s1 = "ab"
    s2 = "cd"
    s3 = "acbd"
    print(is_interleave(s1, s2, s3))
```

**java**

```java
public class Main {
    boolean isInterleave(String s1, String s2, String s3) {
        if (s1.length() + s2.length() != s3.length()) return false;
        return helper(s1, s2, s3, 0, 0);
    }

    boolean helper(String s1, String s2, String s3, int i, int j) {
        if (i == s1.length() && j == s2.length()) return true;
        int k = i + j;
        boolean takeS1 = i < s1.length() && s1.charAt(i) == s3.charAt(k) && helper(s1, s2, s3, i + 1, j);
        boolean takeS2 = j < s2.length() && s2.charAt(j) == s3.charAt(k) && helper(s1, s2, s3, i, j + 1);
        return takeS1 || takeS2;                                          // either path succeeding is enough
    }

    public static void main(String[] args) {
        String s1 = "ab";
        String s2 = "cd";
        String s3 = "acbd";
        Main solution = new Main();
        System.out.println(solution.isInterleave(s1, s2, s3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool helper(const string& s1, const string& s2, const string& s3, int i, int j) {
    if (i == (int)s1.size() && j == (int)s2.size()) return true;
    int k = i + j;
    bool takeS1 = i < (int)s1.size() && s1[i] == s3[k] && helper(s1, s2, s3, i + 1, j);
    bool takeS2 = j < (int)s2.size() && s2[j] == s3[k] && helper(s1, s2, s3, i, j + 1);
    return takeS1 || takeS2;                                            // either path succeeding is enough
}

bool isInterleave(string s1, string s2, string s3) {
    if (s1.size() + s2.size() != s3.size()) return false;
    return helper(s1, s2, s3, 0, 0);
}

int main() {
    string s1 = "ab";
    string s2 = "cd";
    string s3 = "acbd";
    cout << (isInterleave(s1, s2, s3) ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- The upfront length check rejects any case where s3's length does not equal the combined length of s1 and s2, since no interleaving could ever produce a mismatched total length.
- At every position, the position within s3 to match against is always i plus j, since exactly that many characters have been consumed in total from s1 and s2 combined.
- Either branch succeeding is sufficient, since the two are independent ways of accounting for the same next character of s3.

---

## 7. Analyze the Brute Force

Every possible way of weaving s1 and s2 together is explored, so a valid interleaving is always found if one exists.

> **Time and Space Complexity**
> 
> **Time:** exponential in the worst case, since each position branches into up to two recursive calls.  
> **Space:** O(n plus m), for the recursion call stack.

**Limitation:** the same (i, j) position pair, representing how much of s1 and s2 have been consumed so far, can be reached through many different orderings of choices, and each time it is reached the same remaining work gets redone from scratch.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: the same (i, j) pair of consumed lengths can be reached through many different orderings of s1 and s2 choices, and each arrival redoes identical remaining work.  
>   
> What a 2D table fixes directly: storing whether the first i characters of s1 and first j characters of s2 can interleave to form the first i plus j characters of s3, computed once per pair, eliminates every repeated recomputation.  
>   
> How each cell is filled: it is true if either the cell above (one more character consumed from s1, matching) or the cell to the left (one more character consumed from s2, matching) is true, mirroring the brute force's two branches exactly.  
>   
> The core idea: fill the table row by row, so every (i, j) pair is computed exactly once, using only the cell above and the cell to the left.

Build a two dimensional table where dp[i][j] represents whether the first i characters of s1 and the first j characters of s2 can interleave to form the first i plus j characters of s3. Each cell depends only on the cell directly above it (consuming one more character from s1) and the cell directly to its left (consuming one more character from s2), so every distinct state is computed exactly once.

---

## 9. Optimized Solution

A 2D table filled row by row, where each cell checks whether the next character could have come from s1 or from s2.

### Dry run for s1 = "ab", s2 = "cd", s3 = "acbd"

| State | Reasoning | Result |
|---|---|---|
| dp[0][0] | empty matches empty | true |
| dp[1][0] (consumed "a" from s1) | s3[0] = "a" matches s1[0] | true |
| dp[1][1] (consumed "a", "c") | s3[1] = "c" matches s2[0], building on dp[1][0] | true |
| dp[2][1] (consumed "a", "c", "b") | s3[2] = "b" matches s1[1], building on dp[1][1] | true |
| dp[2][2] (all consumed) | s3[3] = "d" matches s2[1], building on dp[2][1] | true, full match |

![](../images/interleaving-string/1784709268899-852290593.png)

*Optimized: a 2D table where each cell checks whether s1 or s2 could supply the next character*

**python**

```python
def is_interleave(s1, s2, s3):
    n, m = len(s1), len(s2)
    if n + m != len(s3):
        return False
    dp = [[False] * (m + 1) for _ in range(n + 1)]
    dp[0][0] = True
    for i in range(1, n + 1):
        dp[i][0] = dp[i - 1][0] and s1[i - 1] == s3[i - 1]
    for j in range(1, m + 1):
        dp[0][j] = dp[0][j - 1] and s2[j - 1] == s3[j - 1]
    for i in range(1, n + 1):
        for j in range(1, m + 1):
            k = i + j - 1
            from_s1 = dp[i - 1][j] and s1[i - 1] == s3[k]              # the next character came from s1
            from_s2 = dp[i][j - 1] and s2[j - 1] == s3[k]                # the next character came from s2
            dp[i][j] = from_s1 or from_s2
    return dp[n][m]


if __name__ == "__main__":
    s1 = "ab"
    s2 = "cd"
    s3 = "acbd"
    print(is_interleave(s1, s2, s3))
```

**java**

```java
public class Main {
    boolean isInterleave(String s1, String s2, String s3) {
        int n = s1.length(), m = s2.length();
        if (n + m != s3.length()) return false;
        boolean[][] dp = new boolean[n + 1][m + 1];
        dp[0][0] = true;
        for (int i = 1; i <= n; i++) dp[i][0] = dp[i - 1][0] && s1.charAt(i - 1) == s3.charAt(i - 1);
        for (int j = 1; j <= m; j++) dp[0][j] = dp[0][j - 1] && s2.charAt(j - 1) == s3.charAt(j - 1);
        for (int i = 1; i <= n; i++) {
            for (int j = 1; j <= m; j++) {
                int k = i + j - 1;
                boolean fromS1 = dp[i - 1][j] && s1.charAt(i - 1) == s3.charAt(k);   // next character came from s1
                boolean fromS2 = dp[i][j - 1] && s2.charAt(j - 1) == s3.charAt(k);    // next character came from s2
                dp[i][j] = fromS1 || fromS2;
            }
        }
        return dp[n][m];
    }

    public static void main(String[] args) {
        String s1 = "ab";
        String s2 = "cd";
        String s3 = "acbd";
        Main solution = new Main();
        System.out.println(solution.isInterleave(s1, s2, s3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isInterleave(string s1, string s2, string s3) {
    int n = (int)s1.size(), m = (int)s2.size();
    if (n + m != (int)s3.size()) return false;
    vector<vector<bool>> dp(n + 1, vector<bool>(m + 1, false));
    dp[0][0] = true;
    for (int i = 1; i <= n; i++) dp[i][0] = dp[i - 1][0] && s1[i - 1] == s3[i - 1];
    for (int j = 1; j <= m; j++) dp[0][j] = dp[0][j - 1] && s2[j - 1] == s3[j - 1];
    for (int i = 1; i <= n; i++) {
        for (int j = 1; j <= m; j++) {
            int k = i + j - 1;
            bool fromS1 = dp[i - 1][j] && s1[i - 1] == s3[k];                       // next character came from s1
            bool fromS2 = dp[i][j - 1] && s2[j - 1] == s3[k];                        // next character came from s2
            dp[i][j] = fromS1 || fromS2;
        }
    }
    return dp[n][m];
}

int main() {
    string s1 = "ab";
    string s2 = "cd";
    string s3 = "acbd";
    cout << (isInterleave(s1, s2, s3) ? "true" : "false") << endl;
    return 0;
}
```

### Why This Works

This works because dp[i][j] is built entirely from strictly smaller, already computed states, either the cell above (one more character from s1) or the cell to the left (one more character from s2), so by the time the table reaches dp[n][m], every possible way s1 and s2 could interleave to reach that exact combined length has already been correctly accounted for.

| Case | What Happens | Result |
|---|---|---|
| The next character of s3 matches s1's next character, and the shorter prefix already interleaved successfully | dp[i][j] becomes true via the cell directly above it | This path correctly credits s1 with supplying the current character |
| The next character of s3 matches s2's next character, and the shorter prefix already interleaved successfully | dp[i][j] becomes true via the cell directly to its left | This path correctly credits s2 with supplying the current character |

> **Time and Space Complexity**
> 
> **Time:** O(n times m), filling every cell of the table exactly once.  
> **Space:** O(n times m), for the full table.

---

## 10. Further Optimization: Rolling the Table Into One Row

Every cell only depends on the cell directly above it and the cell directly to its left, both of which belong to either the current row or the immediately preceding row. This means the full 2D table can be collapsed into a single 1D array updated left to right, one row at a time, reducing the space to be proportional to only the shorter of the two source strings.

**python**

```python
def is_interleave(s1, s2, s3):
    n, m = len(s1), len(s2)
    if n + m != len(s3):
        return False
    dp = [False] * (m + 1)
    dp[0] = True
    for j in range(1, m + 1):
        dp[j] = dp[j - 1] and s2[j - 1] == s3[j - 1]
    for i in range(1, n + 1):
        dp[0] = dp[0] and s1[i - 1] == s3[i - 1]
        for j in range(1, m + 1):
            k = i + j - 1
            from_s1 = dp[j] and s1[i - 1] == s3[k]                      # reuses last row's value, still in dp[j]
            from_s2 = dp[j - 1] and s2[j - 1] == s3[k]                    # this row's already updated value
            dp[j] = from_s1 or from_s2
    return dp[m]


if __name__ == "__main__":
    s1 = "ab"
    s2 = "cd"
    s3 = "acbd"
    print(is_interleave(s1, s2, s3))
```

**java**

```java
public class Main {
    boolean isInterleave(String s1, String s2, String s3) {
        int n = s1.length(), m = s2.length();
        if (n + m != s3.length()) return false;
        boolean[] dp = new boolean[m + 1];
        dp[0] = true;
        for (int j = 1; j <= m; j++) dp[j] = dp[j - 1] && s2.charAt(j - 1) == s3.charAt(j - 1);
        for (int i = 1; i <= n; i++) {
            dp[0] = dp[0] && s1.charAt(i - 1) == s3.charAt(i - 1);
            for (int j = 1; j <= m; j++) {
                int k = i + j - 1;
                boolean fromS1 = dp[j] && s1.charAt(i - 1) == s3.charAt(k);        // reuses last row's value
                boolean fromS2 = dp[j - 1] && s2.charAt(j - 1) == s3.charAt(k);      // this row's already updated value
                dp[j] = fromS1 || fromS2;
            }
        }
        return dp[m];
    }

    public static void main(String[] args) {
        String s1 = "ab";
        String s2 = "cd";
        String s3 = "acbd";
        Main solution = new Main();
        System.out.println(solution.isInterleave(s1, s2, s3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isInterleave(string s1, string s2, string s3) {
    int n = (int)s1.size(), m = (int)s2.size();
    if (n + m != (int)s3.size()) return false;
    vector<bool> dp(m + 1, false);
    dp[0] = true;
    for (int j = 1; j <= m; j++) dp[j] = dp[j - 1] && s2[j - 1] == s3[j - 1];
    for (int i = 1; i <= n; i++) {
        dp[0] = dp[0] && s1[i - 1] == s3[i - 1];
        for (int j = 1; j <= m; j++) {
            int k = i + j - 1;
            bool fromS1 = dp[j] && s1[i - 1] == s3[k];                            // reuses last row's value
            bool fromS2 = dp[j - 1] && s2[j - 1] == s3[k];                          // this row's already updated value
            dp[j] = fromS1 || fromS2;
        }
    }
    return dp[m];
}

int main() {
    string s1 = "ab";
    string s2 = "cd";
    string s3 = "acbd";
    cout << (isInterleave(s1, s2, s3) ? "true" : "false") << endl;
    return 0;
}
```

### Code walkthrough

- Before processing a new row, the value at dp[0] is updated in place to reflect whether the growing prefix of s1 alone still matches the corresponding prefix of s3.
- While scanning across a row, dp[j] still holds the previous row's value (the cell above) until it is overwritten, so it can be read for the "came from s1" case before being replaced.
- The "came from s2" case reads dp[j minus 1], which belongs to the current row and has already been updated earlier in this same pass, exactly mirroring the cell to the left.

> **Time and Space Complexity**
> 
> **Time:** O(n times m), unchanged.  
> **Space:** O(m), a single rolling row instead of the full table.

---

## 11. Complexity Comparison

| Solution | Time | Space | Reuses Prior Work | Interview Recommendation |
|---|---|---|---|---|
| Brute force (exponential backtracking) | Exponential | O(n plus m) recursion stack | No, identical states re-explored repeatedly | Correct, but infeasible beyond tiny inputs. |
| Optimized (full 2D table) | O(n times m) | O(n times m) | Yes, every state computed exactly once | A clear, standard dynamic programming solution. |
| Further optimized (rolling 1D row) | O(n times m) | O(m) | Yes, same reuse, less memory retained | The strongest answer when memory is a concern. |

---

## 12. Key Takeaways

This is another two dimensional string DP where every cell's dependency stays within the current and immediately previous row, making it a natural candidate for the same rolling array space reduction used elsewhere.

### Common Mistakes

- Forgetting the quick length check up front (length of s1 plus length of s2 must equal length of s3), which immediately rules out impossible cases.
- Mixing up whether dp[i][j] represents characters consumed or an index, leading to off by one errors when indexing into s3.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| One of s1 or s2 being empty | The answer reduces to simply checking whether the other string equals s3 exactly. |
| Overlapping characters between s1 and s2 at the same position | The brute force and DP both handle this correctly since they check actual index alignment, not just character presence. |

### Interview Tips

State the base cases (dp[0][0], the first row, and the first column) explicitly before filling the rest of the table, since getting these initial conditions wrong is the most common source of bugs in this exact problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid the exponential blowup"**, think: a 2D table memoizing every (characters consumed from s1, characters consumed from s2) pair exactly once.  
> If the interviewer says **"can you reduce the space used"**, think: roll the table into a single row, since each row only depends on the one directly above it.  
> If the interviewer says **"what if s1 and s2 could overlap in content"**, think: the DP already handles this correctly, since it tracks index positions, not just which characters exist.

### Interview Follow-up Questions

- Why does dp[i][j] only ever need to check the cell above and the cell to the left, never any other cell?
- How would you reconstruct one actual valid interleaving, not just determine whether one exists?
- How would this approach extend to interleaving three or more source strings instead of just two?
- Why can the table be rolled into a single row, and what has to be updated carefully to make that safe?
- How would you count the total number of distinct valid interleavings, rather than just checking whether one exists?

### Pattern Connections

- Wildcard Matching, whose 2D table and rolling array reduction follow the exact same structure, just with a different rule for what each cell checks.
- Climbing Stairs, whose foundational memoization insight, store each subproblem's answer once, underlies both of these two dimensional string DP problems.
- Any problem asking whether two sequences can be merged or reconciled while each preserves its own internal order, where a 2D table over "how much of each sequence has been consumed" is the standard structure.

> **Complexity Summary**
> 
> Brute force: exponential time, O(n plus m) recursion stack space. Optimized (2D table): O(n times m) time, O(n times m) space. Further optimized (rolling array): O(n times m) time, O(m) space.

---

## 13. Final Summary

- **Pattern:** a 2D dynamic programming table over positions in s1 and s2, further reduced to a single rolling row.
- **Core Idea:** the recursive backtracking revisits identical (characters consumed from s1, from s2) states repeatedly, so memoizing each pair's answer in a 2D table, filled row by row, computes every state exactly once.
- **Time:** exponential for the brute force, O(n times m) for both dynamic programming versions.
- **Space:** O(n plus m) recursion stack for the brute force, O(n times m) for the full table, O(m) for the rolling row.
- **Most Important Observation:** the position in s3 needing to be matched is always fully determined by how much of s1 and s2 combined have already been consumed, which is exactly what makes the 2D table well defined.
- **Interview Difficulty:** defining the table's meaning correctly and stating the base cases explicitly is the hard part; the rolling array reduction follows naturally once the table version is solid.
- **One line memory trick:** a cell is true if it could have come from s1 above or s2 to the left, matching the right character either way.

---

# Practice in the code editor

## Problem

Given strings s1, s2, and s3, find whether s3 is formed by an interleaving of s1 and s2.

An interleaving of two strings s and t is a configuration where s and t are divided into n and m substrings respectively, such that:
- s = s_1 + s_2 + ... + s_n
- t = t_1 + t_2 + ... + t_m
- |n - m| <= 1
- The interleaving is s_1 + t_1 + s_2 + t_2 + s_3 + t_3 + ... or t_1 + s_1 + t_2 + s_2 + t_3 + s_3 + ...

Note: a + b is the concatenation of strings a and b. In other words, s3 must use every character of s1 and every character of s2 exactly once, the characters of s1 must appear in s3 in their original order, and so must the characters of s2. In particular the answer is false whenever s3.length != s1.length + s2.length.

Follow-up: could you solve it using only O(s2.length) additional memory space?

Input format: three lines containing s1, s2 and s3 in that order. A line is empty when the corresponding string is empty.

Output format: print true if s3 is an interleaving of s1 and s2, otherwise print false.

## Examples

**Example 1**

```
Input:  s1 = "aabcc", s2 = "dbbca", s3 = "aadbbcbcac"
Output: true
```

One way to obtain s3 is:
Split s1 into s1 = "aa" + "bc" + "c", and s2 into s2 = "dbbc" + "a".
Interleaving the two splits, we get "aa" + "dbbc" + "bc" + "a" + "c" = "aadbbcbcac".
Since s3 can be obtained by interleaving s1 and s2, we return true.
**Example 2**

```
Input:  s1 = "aabcc", s2 = "dbbca", s3 = "aadbbbaccc"
Output: false
```

Notice how it is impossible to interleave s2 with any other string to obtain s3.
**Example 3**

```
Input:  s1 = "a", s2 = "b", s3 = "ab"
Output: true
```

Take "a" from s1 and then "b" from s2.

## Constraints

- `0 <= s1.length, s2.length <= 100`
- `0 <= s3.length <= 200`
- `s1, s2, and s3 consist of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

If s1 and s2's combined length doesn't match s3's length, it's immediately impossible.

</details>

<details><summary>Hint 2</summary>

Think in terms of 'how much of s1 and how much of s2 has been used so far to build a matching prefix of s3'. Build a 2D table where entry (i, j) means the first i characters of s1 and the first j characters of s2 can interleave to form the first i+j characters of s3.

</details>

<details><summary>Hint 3</summary>

Entry (i, j) is true if either the previous character came from s1 (matching s3 at that position, with (i-1, j) already true) or it came from s2 (matching s3 at that position, with (i, j-1) already true).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s1, s2, s3;
    cin >> s1 >> s2 >> s3;

    // Write your solution here.
    // Print "true" if s3 can be formed by interleaving s1 and s2 while
    // preserving each one's own character order, otherwise "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s1 = sc.next();
        String s2 = sc.next();
        String s3 = sc.next();

        // Write your solution here.
        // Print "true" if s3 can be formed by interleaving s1 and s2 while
        // preserving each one's own character order, otherwise "false".
    }
}

```

**python**

```python
def main():
    s1 = input().strip()
    s2 = input().strip()
    s3 = input().strip()

    # Write your solution here.
    # Print "true" if s3 can be formed by interleaving s1 and s2 while
    # preserving each one's own character order, otherwise "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s1 = data[0];
const s2 = data[1];
const s3 = data[2];

// Write your solution here.
// Print "true" if s3 can be formed by interleaving s1 and s2 while
// preserving each one's own character order, otherwise "false".

```

## Sample test cases

**Test 1**

Input:

```
aabcc
dbbca
aadbbcbcac
```

Expected output:

```
true
```
**Test 2**

Input:

```
aabcc
dbbca
aadbbbaccc
```

Expected output:

```
false
```

