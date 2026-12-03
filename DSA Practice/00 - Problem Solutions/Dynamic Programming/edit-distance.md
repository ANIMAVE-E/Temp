# Edit Distance

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: dynamic programming, string · Category: Dynamic Programming

> Brute force to optimized: unmemoized recursive exploration of all three operations versus a 2D bottom-up DP grid.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/edit-distance  
Code editor: https://algorithmxlr8.io/solve-dsa/edit-distance

## 1. Problem Statement

**Problem Summary:** Given two words word1 and word2, return the minimum number of operations (insert a character, delete a character, or replace a character) required to convert word1 into word2.

![](../images/edit-distance/1785433689335-145758140.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | word1, word2 |
| Output | Minimum insert/delete/replace operations to convert word1 into word2 |
| Goal | dp[i][j] = min edits between the first i characters of word1 and first j characters of word2 |
| Constraints | Up to 500 characters each |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Minimum operations (insert, delete, replace) to transform one string into another" | The classic edit distance 2D DP: matching characters skip diagonally for free, mismatches cost 1 plus the best of the three neighboring sub-problems |

---

## 3. Understand the Problem

Define dp[i][j] as the minimum edit operations to convert the first i characters of word1 into the first j characters of word2. If the LAST characters match, no operation is needed for them, so dp[i][j] = dp[i-1][j-1] (skip diagonally for free). If they do NOT match, one operation must be spent, corresponding to either replacing (dp[i-1][j-1]), deleting from word1 (dp[i-1][j]), or inserting into word1 to match word2 (dp[i][j-1]), taking the CHEAPEST of these three options.

> **Analogy: Correcting a Rough Draft Into a Final Document With the Fewest Edits**
> 
> Picture editing a rough draft into a final document, allowed to insert, delete, or replace individual characters, wanting the fewest total edits. Wherever the current ending characters of both versions already match, no edit is needed there; otherwise, the cheapest of three possible single edits (replace, delete from the draft, or insert to match the final) is chosen.

![](../images/edit-distance/1785433691196-528835332.png)

*Matching characters skip diagonally for free; mismatches cost 1 plus the best of insert, delete, replace*

---

## 4. Understand with Examples

### Example: word1 = "horse", word2 = "ros"

Result: 3 (replace 'h' with 'r', delete 'r', delete 'e': "horse" to "rorse" to "rose" to "ros").

### Example: word1 = "intention", word2 = "execution"

Result: 5.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: dp[i][0] = i (deleting all i characters of word1 to reach an empty word2 prefix), and dp[0][j] = j (inserting all j characters to build up word2 from an empty word1 prefix).  
>   
> Observation 2: If word1[i-1] equals word2[j-1] (the last characters of the current prefixes match), no new operation is needed for this position, so dp[i][j] = dp[i-1][j-1].  
>   
> Observation 3: If they do NOT match, exactly one operation must be spent here: REPLACE (dp[i-1][j-1] plus 1), DELETE from word1 (dp[i-1][j] plus 1), or INSERT into word1 (dp[i][j-1] plus 1); dp[i][j] takes the smallest of these three options.  
>   
> Observation 4: Filling this grid row by row builds the final answer at dp[m][n].

This leads to a 2D bottom-up DP grid, with the first row/column as base cases, and each other cell taking the diagonal (on a match) or the minimum of three neighbors plus 1 (on a mismatch).

---

## 6. Brute Force Solution

Recursively try all three operations (insert, delete, replace) at every position where characters mismatch, without memoization.

**python**

```python
def min_distance_brute(word1, word2, i, j):
    if i == len(word1):
        return len(word2) - j                                # insert remaining word2 characters
    if j == len(word2):
        return len(word1) - i                                # delete remaining word1 characters
    if word1[i] == word2[j]:
        return min_distance_brute(word1, word2, i + 1, j + 1)   # free skip
    replace = 1 + min_distance_brute(word1, word2, i + 1, j + 1)
    delete = 1 + min_distance_brute(word1, word2, i + 1, j)
    insert = 1 + min_distance_brute(word1, word2, i, j + 1)
    return min(replace, delete, insert)                     # try ALL THREE operations
```

**java**

```java
// Conceptually: recursively try all three operations (replace, delete,
// insert) at every mismatched position, without memoization. Correct,
// but recomputes the same (i, j) sub-positions repeatedly, costing
// exponential time.
```

### Why the code is written this way

- Trying all three operations recursively directly implements the definition.
- This recomputes the same (i, j) sub-positions repeatedly across different operation sequences, costing exponential time; a 2D DP grid computes each sub-position exactly once.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(3 raised to max(m,n)) without memoization.  
> **Space:** O(m+n) recursion depth.

**Limitation:** a 2D DP grid computes each (i, j) sub-position exactly once, reusing smaller sub-positions directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Build a (m+1) by (n+1) DP grid. Set dp[i][0] = i and dp[0][j] = j (base cases). For i from 1 to m and j from 1 to n: if word1[i-1] equals word2[j-1], set dp[i][j] = dp[i-1][j-1] (free skip); otherwise, set dp[i][j] = 1 + min(dp[i-1][j-1], dp[i-1][j], dp[i][j-1]) (the cheapest of replace, delete, insert). Return dp[m][n].

Use a 2D bottom-up DP grid, skipping diagonally on a match, or taking 1 plus the minimum of three neighbors on a mismatch.

---

## 9. Optimized Solution

### Dry run for word1 = "horse", word2 = "ros"

| Comparison | Match? | Action |
|---|---|---|
| h vs r | no | dp = 1 + min(diag, top, left) |
| o vs o | yes | dp = diagonal, free |
| r vs s (approx) | no | dp = 1 + min(diag, top, left) |
| final cell |  | dp[5][3] = 3 |

**python**

```python
def min_distance(word1, word2):
    m, n = len(word1), len(word2)
    dp = [[0] * (n + 1) for _ in range(m + 1)]
    for i in range(m + 1):
        dp[i][0] = i                                          # delete all of word1's prefix
    for j in range(n + 1):
        dp[0][j] = j                                          # insert all of word2's prefix
    for i in range(1, m + 1):
        for j in range(1, n + 1):
            if word1[i - 1] == word2[j - 1]:
                dp[i][j] = dp[i - 1][j - 1]                     # free skip
            else:
                dp[i][j] = 1 + min(dp[i - 1][j - 1], dp[i - 1][j], dp[i][j - 1])   # replace, delete, insert
    return dp[m][n]
```

**java**

```java
public class Main {
    static int minDistance(String word1, String word2) {
        int m = word1.length(), n = word2.length();
        int[][] dp = new int[m + 1][n + 1];
        for (int i = 0; i <= m; i++) dp[i][0] = i;                    // delete all of word1's prefix
        for (int j = 0; j <= n; j++) dp[0][j] = j;                    // insert all of word2's prefix
        for (int i = 1; i <= m; i++) {
            for (int j = 1; j <= n; j++) {
                if (word1.charAt(i - 1) == word2.charAt(j - 1)) {
                    dp[i][j] = dp[i - 1][j - 1];                          // free skip
                } else {
                    dp[i][j] = 1 + Math.min(dp[i - 1][j - 1], Math.min(dp[i - 1][j], dp[i][j - 1]));  // replace, delete, insert
                }
            }
        }
        return dp[m][n];
    }
}
```

**cpp**

```cpp
int minDistance(string word1, string word2) {
    int m = word1.size(), n = word2.size();
    vector<vector<int>> dp(m + 1, vector<int>(n + 1, 0));
    for (int i = 0; i <= m; i++) dp[i][0] = i;                         // delete all of word1's prefix
    for (int j = 0; j <= n; j++) dp[0][j] = j;                         // insert all of word2's prefix
    for (int i = 1; i <= m; i++) {
        for (int j = 1; j <= n; j++) {
            if (word1[i - 1] == word2[j - 1]) {
                dp[i][j] = dp[i - 1][j - 1];                                // free skip
            } else {
                dp[i][j] = 1 + min({dp[i - 1][j - 1], dp[i - 1][j], dp[i][j - 1]});   // replace, delete, insert
            }
        }
    }
    return dp[m][n];
}
```

### Why This Works

The base cases correctly capture the trivial "convert to/from an empty string" scenarios (needing exactly as many inserts or deletes as remaining characters); for every other cell, matching last characters need no operation (free diagonal skip), while a mismatch is correctly resolved by trying all three possible single operations and taking whichever leads to the smallest already-computed sub-problem, guaranteeing the global minimum by the time dp[m][n] is reached.

> **Time and Space Complexity**
> 
> **Time:** O(m times n).  
> **Space:** O(m times n), reducible to O(min(m,n)) using a rolling row.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Recursive, try all three operations, no memoization | O(3^max(m,n)) | O(m+n) recursion depth | Correct, but exponential. |
| 2D bottom-up DP grid | O(m times n) | O(m times n), reducible to O(min(m,n)) | The expected, efficient solution. |

---

## 11. Key Takeaways

Edit Distance is one of the most iconic 2D string DP problems, forming the basis of real-world tools like spell checkers and diff algorithms.

### Common Mistakes

- Forgetting to initialize the base cases (dp[i][0] = i, dp[0][j] = j) correctly, representing pure insert/delete scenarios.
- Adding 1 to the diagonal even when characters MATCH, which would incorrectly charge an operation for a free skip.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| One string is empty | The answer is the length of the other string (all inserts or all deletes). |
| The two strings are identical | The answer is 0, no operations needed. |

### Interview Tips

Explicitly stating "a match skips diagonally for free; a mismatch costs 1 plus the best of three neighboring sub-problems" is the precise recurrence to communicate.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"minimum operations (insert, delete, replace) to transform one string into another"**, think: a 2D DP grid combining diagonal, top, and left neighbors.

### Interview Follow-up Questions

- How would you reduce this to O(min(m,n)) space using a rolling array, given that each row only depends on the previous row?

### Pattern Connections

- Longest Common Subsequence, a very closely related 2D string DP problem sharing a nearly identical grid structure.

> **Complexity Summary**
> 
> The unmemoized recursive approach costs O(3^max(m,n)); the 2D DP grid costs O(m times n), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** 2D bottom-up dynamic programming comparing two strings character by character.
- **Core Idea:** matching characters skip diagonally for free; mismatches cost 1 plus the best of replace, delete, insert.
- **Time:** O(3^max(m,n)) for the brute force, O(m times n) for the DP approach.
- **Space:** O(m+n) recursion depth for the brute force, O(m times n) (reducible to O(min(m,n))) for the DP approach.
- **Most Important Observation:** a character match is a free diagonal skip, never an operation.
- **Interview Difficulty:** a very frequently asked, classic hard-tier DP problem.
- **One line memory trick:** match skips free; mismatch costs 1 plus the best neighbor.

---

# Practice in the code editor

## Problem

Given two strings word1 and word2, return the minimum number of operations required to convert word1 to word2.

You have the following three operations permitted on a word:
- Insert a character
- Delete a character
- Replace a character

Each operation costs 1, and operations can be applied anywhere in the word. If one of the words is empty, the answer is the length of the other word.

Input format: the first line is word1 and the second line is word2. An empty word is given as an empty line.

Output format: print a single integer, the minimum number of operations.

## Examples

**Example 1**

```
Input:  word1 = "horse", word2 = "ros"
Output: 3
```

horse -> rorse (replace 'h' with 'r'), rorse -> rose (remove 'r'), rose -> ros (remove 'e').
**Example 2**

```
Input:  word1 = "intention", word2 = "execution"
Output: 5
```

intention -> inention (remove 't'), inention -> enention (replace 'i' with 'e'), enention -> exention (replace 'n' with 'x'), exention -> exection (replace 'n' with 'c'), exection -> execution (insert 'u').

## Constraints

- `0 <= word1.length, word2.length <= 500`
- `word1 and word2 consist of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

dp[i][0] = i and dp[0][j] = j are the base cases.

</details>

<details><summary>Hint 2</summary>

Matching last characters: dp[i][j] = dp[i-1][j-1] (free skip).

</details>

<details><summary>Hint 3</summary>

Mismatch: dp[i][j] = 1 + min(dp[i-1][j-1], dp[i-1][j], dp[i][j-1]).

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
horse
ros
```

Expected output:

```
3
```

