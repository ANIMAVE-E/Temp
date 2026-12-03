# Wildcard Matching

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: strings, dynamic-programming · Category: Strings

> Brute force to optimized: exponential backtracking versus a 2D dynamic programming table versus a rolling 1D array.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/wildcard-matching  
Code editor: https://algorithmxlr8.io/solve-dsa/wildcard-matching

## 1. Problem Statement

**Problem Summary:** Given a string s and a pattern p containing the wildcard characters "?" (matches any single character) and "*" (matches any sequence of characters, including an empty one), determine whether p matches the entirety of s.

![](../images/wildcard-matching/1784802517971-224229299.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return true if pattern p, with ? and * wildcards, matches the entire string s. |
| Input | s, a string of length n, and p, a pattern of length m possibly containing ? and *. |
| Output | A single boolean, true if p matches all of s. |
| Constraints | 0 <= s.length, p.length <= 2000, p consists of lowercase letters, ?, and *. |
| Requirements | The match must cover the entire string s, not just a portion of it; a "*" may match zero characters. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A 2D dynamic programming table over positions in s and p, further reduced to a single rolling row. |
| Difficulty | Advanced |
| Tags | Strings, Dynamic Programming |
| Interview Focus | Recognizing that the recursive backtracking revisits identical (position in s, position in p) states repeatedly, which a 2D memo table eliminates entirely. |

---

## 3. Understand the Problem

Given a string **s** and a pattern **p** containing the wildcard characters "?" (matches any single character) and "*" (matches any sequence of characters, including an empty one), determine whether p matches the entirety of s.

> **Analogy: A Search Pattern With Flexible Blanks**
> 
> Like searching for a file using a name pattern where a question mark stands in for exactly one unknown character, and an asterisk stands in for any stretch of characters at all, including none.

![](../images/wildcard-matching/1784709107408-720648749.png)

*A question mark matches any one character, a star matches any sequence, even an empty one*

---

## 4. Understand with Examples

### Example: s = "aa", p = "*"

| Step | Result | Why |
|---|---|---|
| A single "*" can stretch to match any sequence, including the entire string | matches "aa" completely | a star is allowed to absorb every character of s at once |
| Answer | true | the entire string is covered by the single star |

### Example: s = "cb", p = "?a"

| Step | Result | Why |
|---|---|---|
| "?" matches "c", but the pattern then requires "a" while s has "b" | no match at the second position | a literal character in the pattern must match exactly, with no flexibility |
| Answer | false | the second character fails to match after the question mark succeeds |

### Edge case: s = "adceb", p = "*a*b"

The first "*" matches an empty sequence before "a", the middle "*" stretches to cover "dce", and "b" matches directly at the end, giving **true**.

---

## 5. How Should We Think?

It helps to ask whether the recursive backtracking ever revisits the exact same situation more than once.

> 💡 **How Should We Think?**
> 
> Observation 1: Climbing Stairs already established the core dynamic programming insight, when a recursive solution revisits the exact same subproblem repeatedly, storing each subproblem's answer once and reusing it removes all of the redundant recomputation.  
>   
> Observation 2: Here, the recursive brute force can reach the exact same pair of positions, how far into s and how far into p, through many different sequences of star related choices, and redoes identical work every single time it does.  
>   
> Observation 3: Since the repeated subproblem is a pair of positions rather than a single number, the memo naturally becomes a 2D table, dp[i][j] meaning the first i characters of s match the first j characters of p, with a literal or "?" extending a match directly, and a "*" offering two ways to satisfy it, matching nothing (dp[i][j minus 1]) or absorbing one more character of s while remaining a star (dp[i minus 1][j]).  
>   
> Observation 4: Tracing s equal to "ab" and p equal to "*" through the table confirms it converges correctly, dp[0][1] true since a leading star can match nothing, dp[1][1] true by reusing dp[0][1], dp[2][1] true by reusing dp[1][1], to the correct overall answer, true, computing each state exactly once instead of re-exploring it.

Recognizing that the recursion revisits identical (position in s, position in p) pairs repeatedly is what turns exponential backtracking into a 2D table computed once, cell by cell.

---

## 6. Brute Force Solution

Recursively try every possibility a "*" could represent, from matching zero characters up to matching the rest of the string, backtracking whenever a choice leads to a dead end.

### Step by step algorithm

- If both s and p are exhausted, it is a match.
- If the current pattern character is a literal or "?", it must match the current s character directly, then recurse on the rest of both.
- If the current pattern character is "*", try letting it match zero characters (skip the star) or one more character of s (keep trying the star), recursing on each possibility.

**python**

```python
def is_match(s, p):
    def match(i, j):
        if j == len(p):
            return i == len(s)
        if p[j] == '*':
            return match(i, j + 1) or (i < len(s) and match(i + 1, j))  # skip the star, or consume one more char
        if i < len(s) and (p[j] == '?' or p[j] == s[i]):
            return match(i + 1, j + 1)
        return False

    return match(0, 0)


if __name__ == "__main__":
    s = "ab"
    p = "*"
    print(is_match(s, p))
```

**java**

```java
public class Main {
    boolean isMatch(String s, String p) {
        return matchHelper(s, p, 0, 0);
    }

    boolean matchHelper(String s, String p, int i, int j) {
        if (j == p.length()) return i == s.length();
        if (p.charAt(j) == '*') {
            return matchHelper(s, p, i, j + 1) ||                          // skip the star
                   (i < s.length() && matchHelper(s, p, i + 1, j));          // or consume one more character
        }
        if (i < s.length() && (p.charAt(j) == '?' || p.charAt(j) == s.charAt(i))) {
            return matchHelper(s, p, i + 1, j + 1);
        }
        return false;
    }

    public static void main(String[] args) {
        String s = "ab";
        String p = "*";
        Main solution = new Main();
        System.out.println(solution.isMatch(s, p));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool matchHelper(const string& s, const string& p, int i, int j) {
    if (j == (int)p.size()) return i == (int)s.size();
    if (p[j] == '*') {
        return matchHelper(s, p, i, j + 1) ||                             // skip the star
               (i < (int)s.size() && matchHelper(s, p, i + 1, j));          // or consume one more character
    }
    if (i < (int)s.size() && (p[j] == '?' || p[j] == s[i])) {
        return matchHelper(s, p, i + 1, j + 1);
    }
    return false;
}

bool isMatch(string s, string p) {
    return matchHelper(s, p, 0, 0);
}

int main() {
    string s = "ab";
    string p = "*";
    cout << (isMatch(s, p) ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- Reaching the end of the pattern only succeeds if the end of the string has also been reached, since every character of s must be accounted for.
- A star tries both of its two possible interpretations by recursing into each, since either could be the one that eventually leads to a full match.
- A literal or "?" character advances both positions together only when the current characters genuinely agree.

---

## 7. Analyze the Brute Force

Every possibility for how much each "*" consumes is explored, so a true match is always found if one exists.

> **Time and Space Complexity**
> 
> **Time:** exponential in the worst case, since each "*" branches into two choices and these choices can compound across many stars.  
> **Space:** O(n plus m), for the recursion call stack.

**Limitation:** the same (i, j) position pair can be reached through many different sequences of choices, and each time it is reached, the exact same remaining work gets redone from scratch.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: the same (i, j) position pair can be reached through many different combinations of earlier star choices, and each arrival redoes identical work.  
>   
> What a 2D table fixes directly: storing whether the first i characters of s match the first j characters of p, computed once per pair, removes every repeated recomputation entirely.  
>   
> How each cell is filled: a literal or "?" extends a match only if the shorter prefixes already matched and the current characters agree, while a star reuses either the result of matching nothing (same row, one column back) or of absorbing one more character (the row above, same column).  
>   
> The core idea: fill the table bottom up, one cell at a time, so every (i, j) pair is computed exactly once, using only a small number of already computed neighboring cells.

Build a two dimensional table where dp[i][j] represents whether the first i characters of s match the first j characters of p. A literal character or "?" extends a match only if the previous prefixes already matched and the current characters agree. A "*" can either be treated as matching nothing (falling back to dp[i][j minus 1]) or as extending an already matched shorter prefix of s by one more character (dp[i minus 1][j]). This way, every (i, j) state is computed exactly once.

---

## 9. Optimized Solution

A 2D table filled bottom up, where each state depends only on a small number of previously computed states.

### Dry run for s = "ab", p = "*"

| State | Reasoning | Result |
|---|---|---|
| dp[0][0] | empty matches empty | true |
| dp[0][1] ("*" against empty s) | a star can match zero characters | true |
| dp[1][1] ("*" against "a") | the star extends to cover "a", reusing dp[0][1] | true |
| dp[2][1] ("*" against "ab") | the star extends to cover "ab", reusing dp[1][1] | true |

![](../images/wildcard-matching/1784709109832-889105196.png)

*Optimized: a 2D table where a star reuses either the row above or the same row, one column back*

**python**

```python
def is_match(s, p):
    n, m = len(s), len(p)
    dp = [[False] * (m + 1) for _ in range(n + 1)]
    dp[0][0] = True
    for j in range(1, m + 1):
        if p[j - 1] == '*':
            dp[0][j] = dp[0][j - 1]                              # a leading star can match an empty prefix of s
    for i in range(1, n + 1):
        for j in range(1, m + 1):
            if p[j - 1] == '*':
                dp[i][j] = dp[i][j - 1] or dp[i - 1][j]             # skip the star, or let it consume one more char
            elif p[j - 1] == '?' or p[j - 1] == s[i - 1]:
                dp[i][j] = dp[i - 1][j - 1]
    return dp[n][m]


if __name__ == "__main__":
    s = "ab"
    p = "*"
    print(is_match(s, p))
```

**java**

```java
public class Main {
    boolean isMatch(String s, String p) {
        int n = s.length(), m = p.length();
        boolean[][] dp = new boolean[n + 1][m + 1];
        dp[0][0] = true;
        for (int j = 1; j <= m; j++) {
            if (p.charAt(j - 1) == '*') dp[0][j] = dp[0][j - 1];        // a leading star can match an empty prefix
        }
        for (int i = 1; i <= n; i++) {
            for (int j = 1; j <= m; j++) {
                if (p.charAt(j - 1) == '*') {
                    dp[i][j] = dp[i][j - 1] || dp[i - 1][j];                // skip the star, or consume one more char
                } else if (p.charAt(j - 1) == '?' || p.charAt(j - 1) == s.charAt(i - 1)) {
                    dp[i][j] = dp[i - 1][j - 1];
                }
            }
        }
        return dp[n][m];
    }

    public static void main(String[] args) {
        String s = "ab";
        String p = "*";
        Main solution = new Main();
        System.out.println(solution.isMatch(s, p));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isMatch(string s, string p) {
    int n = (int)s.size(), m = (int)p.size();
    vector<vector<bool>> dp(n + 1, vector<bool>(m + 1, false));
    dp[0][0] = true;
    for (int j = 1; j <= m; j++) {
        if (p[j - 1] == '*') dp[0][j] = dp[0][j - 1];                  // a leading star can match an empty prefix
    }
    for (int i = 1; i <= n; i++) {
        for (int j = 1; j <= m; j++) {
            if (p[j - 1] == '*') {
                dp[i][j] = dp[i][j - 1] || dp[i - 1][j];                   // skip the star, or consume one more char
            } else if (p[j - 1] == '?' || p[j - 1] == s[i - 1]) {
                dp[i][j] = dp[i - 1][j - 1];
            }
        }
    }
    return dp[n][m];
}

int main() {
    string s = "ab";
    string p = "*";
    cout << (isMatch(s, p) ? "true" : "false") << endl;
    return 0;
}
```

### Why This Works

This works because dp[i][j] is built entirely from strictly smaller, already computed prefixes, either the diagonal for a literal or "?" match, or the cell directly above or directly to the left for a star, so by the time the table reaches dp[n][m], every possible way the pattern could have matched the string has already been correctly accounted for exactly once.

| Case | What Happens | Result |
|---|---|---|
| The current pattern character is a literal or "?" that matches the current string character | dp[i][j] takes the value of the diagonal cell dp[i minus 1][j minus 1] | A match here depends entirely on whether the shorter prefixes already matched |
| The current pattern character is a star | dp[i][j] becomes true if either dp[i][j minus 1] (matching nothing) or dp[i minus 1][j] (absorbing one more character) is true | Both of the star's two behaviors are captured without needing to try every possible consumed length separately |

> **Time and Space Complexity**
> 
> **Time:** O(n times m), filling every cell of the table exactly once.  
> **Space:** O(n times m), for the full table.

---

## 10. Further Optimization: Rolling the Table Into One Row

Every cell in the table only ever depends on the row directly above it and the current row itself, never on any row further back. This means the entire 2D table can be collapsed into a single 1D array that gets overwritten row by row, reducing the space used from proportional to both string lengths down to proportional to just the pattern's length.

**python**

```python
def is_match(s, p):
    n, m = len(s), len(p)
    dp = [False] * (m + 1)
    dp[0] = True
    for j in range(1, m + 1):
        if p[j - 1] == '*':
            dp[j] = dp[j - 1]
    for i in range(1, n + 1):
        prev_diagonal = dp[0]                                    # dp[i-1][0], since row 0 always starts False
        dp[0] = False
        for j in range(1, m + 1):
            temp = dp[j]                                            # save dp[i-1][j] before it gets overwritten
            if p[j - 1] == '*':
                dp[j] = dp[j] or dp[j - 1]                             # reuse this same row for the star case
            elif p[j - 1] == '?' or p[j - 1] == s[i - 1]:
                dp[j] = prev_diagonal
            else:
                dp[j] = False
            prev_diagonal = temp
    return dp[m]


if __name__ == "__main__":
    s = "ab"
    p = "*"
    print(is_match(s, p))
```

**java**

```java
public class Main {
    boolean isMatch(String s, String p) {
        int n = s.length(), m = p.length();
        boolean[] dp = new boolean[m + 1];
        dp[0] = true;
        for (int j = 1; j <= m; j++) {
            if (p.charAt(j - 1) == '*') dp[j] = dp[j - 1];
        }
        for (int i = 1; i <= n; i++) {
            boolean prevDiagonal = dp[0];                                 // dp[i-1][0], always false for row 0
            dp[0] = false;
            for (int j = 1; j <= m; j++) {
                boolean temp = dp[j];                                       // save dp[i-1][j] before overwriting
                if (p.charAt(j - 1) == '*') {
                    dp[j] = dp[j] || dp[j - 1];                                 // reuse this same row for the star case
                } else if (p.charAt(j - 1) == '?' || p.charAt(j - 1) == s.charAt(i - 1)) {
                    dp[j] = prevDiagonal;
                } else {
                    dp[j] = false;
                }
                prevDiagonal = temp;
            }
        }
        return dp[m];
    }

    public static void main(String[] args) {
        String s = "ab";
        String p = "*";
        Main solution = new Main();
        System.out.println(solution.isMatch(s, p));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isMatch(string s, string p) {
    int n = (int)s.size(), m = (int)p.size();
    vector<bool> dp(m + 1, false);
    dp[0] = true;
    for (int j = 1; j <= m; j++) {
        if (p[j - 1] == '*') dp[j] = dp[j - 1];
    }
    for (int i = 1; i <= n; i++) {
        bool prevDiagonal = dp[0];                                       // dp[i-1][0], always false for row 0
        dp[0] = false;
        for (int j = 1; j <= m; j++) {
            bool temp = dp[j];                                             // save dp[i-1][j] before overwriting
            if (p[j - 1] == '*') {
                dp[j] = dp[j] || dp[j - 1];                                    // reuse this same row for the star case
            } else if (p[j - 1] == '?' || p[j - 1] == s[i - 1]) {
                dp[j] = prevDiagonal;
            } else {
                dp[j] = false;
            }
            prevDiagonal = temp;
        }
    }
    return dp[m];
}

int main() {
    string s = "ab";
    string p = "*";
    cout << (isMatch(s, p) ? "true" : "false") << endl;
    return 0;
}
```

### Code walkthrough

- Before overwriting dp[j] for the new row, its old value (representing dp[i minus 1][j], the row above) is saved in a temporary variable, since a star's reuse of the row above would otherwise read an already overwritten value.
- The diagonal value needed for literal and "?" matches is tracked separately as it shifts one position right each step, since it also would otherwise be lost the moment its cell is overwritten.
- The star case still reads dp[j minus 1] directly from the array, since that value belongs to the current row and has already been correctly updated earlier in this same pass.

> **Time and Space Complexity**
> 
> **Time:** O(n times m), unchanged.  
> **Space:** O(m), a single rolling row instead of the full table.

---

## 11. Complexity Comparison

| Solution | Time | Space | Reuses Prior Work | Interview Recommendation |
|---|---|---|---|---|
| Brute force (exponential backtracking) | Exponential | O(n plus m) recursion stack | No, identical states are re-explored repeatedly | Correct, but infeasible for anything but tiny inputs. |
| Optimized (full 2D table) | O(n times m) | O(n times m) | Yes, every state computed exactly once | A clear, standard dynamic programming solution. |
| Further optimized (rolling 1D row) | O(n times m) | O(m) | Yes, same reuse, less memory retained | The strongest answer when memory is a concern. |

---

## 12. Key Takeaways

This problem is a standard two dimensional string matching DP, and its rolling array optimization is a general technique for any DP whose transitions only ever look at the immediately previous row.

### Common Mistakes

- Forgetting to initialize row 0 correctly for leading stars, which can match an empty prefix of s and should propagate that true value forward.
- Losing the diagonal value (dp[i minus 1][j minus 1]) when rolling to a single array, since it gets overwritten before it is used unless it is saved in a temporary variable first.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A pattern made entirely of stars | Matches any string, including an empty one. |
| An empty pattern against a non empty string | Never matches. |

### Interview Tips

Draw the small table for a pattern with just one star early on, since seeing exactly how "skip the star" and "extend the star" propagate through the table makes the recurrence far more intuitive than describing it in words alone.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid the exponential blowup"**, think: a 2D table memoizing every (position in s, position in p) pair exactly once.  
> If the interviewer says **"can you reduce the space used"**, think: roll the table into a single row, since each row only depends on the one directly above it.  
> If the interviewer says **"how is this different from regex matching with + and *"**, think: this wildcard version is actually simpler, since "*" here has no preceding character to repeat, it stands alone.

### Interview Follow-up Questions

- Why does a star only ever need two transitions, matching nothing or absorbing one more character, to correctly capture every possible length it could consume?
- Why can the 2D table be rolled into a single row, and what specifically would break if the diagonal value were not saved first?
- How would this approach change for full regular expression matching, where "*" means zero or more of the preceding character instead of standing alone?
- How would you reconstruct one valid assignment of star lengths that produces a match, not just determine whether one exists?
- How would you adapt this approach if multiple consecutive stars needed to be treated as equivalent to a single star?

### Pattern Connections

- Climbing Stairs, whose core memoization insight, store each subproblem's answer once, is the same principle extended here from a single number to a pair of positions.
- Interleaving String and Word Break II, other 2D or sequence based dynamic programming problems in this sheet that build directly on the same "table of subproblem answers" structure.
- Any recursive problem with overlapping subproblems indexed by two positions, where a 2D table, and often a rolling array reduction afterward, is the standard technique.

> **Complexity Summary**
> 
> Brute force: exponential time, O(n plus m) recursion stack space. Optimized (2D table): O(n times m) time, O(n times m) space. Further optimized (rolling array): O(n times m) time, O(m) space.

---

## 13. Final Summary

- **Pattern:** a 2D dynamic programming table over positions in s and p, further reduced to a single rolling row.
- **Core Idea:** the recursive backtracking revisits identical (position in s, position in p) states repeatedly, so memoizing each pair's answer in a 2D table, filled bottom up, computes every state exactly once.
- **Time:** exponential for the brute force, O(n times m) for both dynamic programming versions.
- **Space:** O(n plus m) recursion stack for the brute force, O(n times m) for the full table, O(m) for the rolling row.
- **Most Important Observation:** a star's effect can always be captured with exactly two transitions, matching nothing or absorbing one more character, no matter how long a stretch it ultimately needs to cover.
- **Interview Difficulty:** recognizing the overlapping subproblems and defining the table's meaning correctly is the hard part; the rolling array reduction is a nice follow up once the table version is solid.
- **One line memory trick:** a star means "skip me" or "eat one more character", try both, and remember every answer once computed.

---

# Practice in the code editor

## Problem

Given an input string (s) and a pattern (p), implement wildcard pattern matching with support for '?' and '*' where:
- '?' Matches any single character.
- '*' Matches any sequence of characters (including the empty sequence).

The matching should cover the entire input string (not partial).

Every other character of p is a lowercase letter that matches only itself. A '*' may match zero, one or many characters, and several '*' characters may appear in the same pattern.

Input format: the first line contains the string s. The second line contains the pattern p.

Output format: print true if p matches the whole of s, otherwise print false.

## Examples

**Example 1**

```
Input:  s = "aa", p = "a"
Output: false
```

"a" does not match the entire string "aa".
**Example 2**

```
Input:  s = "aa", p = "*"
Output: true
```

'*' matches any sequence.
**Example 3**

```
Input:  s = "cb", p = "?a"
Output: false
```

'?' matches 'c', but the second letter is 'a', which does not match 'b'.

## Constraints

- `0 <= s.length, p.length <= 2000`
- `s contains only lowercase English letters`
- `p contains only lowercase English letters, '?' or '*'`

## Hints

<details><summary>Hint 1</summary>

Think of this as building up a match position by position: does some prefix of s match some prefix of p?

</details>

<details><summary>Hint 2</summary>

Build a 2D table where entry (i, j) means 'the first i characters of s match the first j characters of p'. A '?' or matching literal character extends a match diagonally; a '*' can either match nothing (skip it in p) or absorb one more character of s (stay on the same pattern position).

</details>

<details><summary>Hint 3</summary>

Handle the base case carefully: a pattern made purely of '*' characters can match an empty string, so the first row of the table needs special initialization based on how many leading '*' characters p starts with.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s, p;
    cin >> s >> p;

    // Write your solution here.
    // Print "true" if p matches s under wildcard rules ('?' matches any single
    // character, '*' matches any sequence including empty), otherwise "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.next();
        String p = sc.next();

        // Write your solution here.
        // Print "true" if p matches s under wildcard rules ('?' matches any single
        // character, '*' matches any sequence including empty), otherwise "false".
    }
}

```

**python**

```python
def main():
    s = input().strip()
    p = input().strip()

    # Write your solution here.
    # Print "true" if p matches s under wildcard rules ('?' matches any single
    # character, '*' matches any sequence including empty), otherwise "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];
const p = data[1];

// Write your solution here.
// Print "true" if p matches s under wildcard rules ('?' matches any single
// character, '*' matches any sequence including empty), otherwise "false".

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
**Test 2**

Input:

```
aa
*
```

Expected output:

```
true
```
**Test 3**

Input:

```
cb
?a
```

Expected output:

```
false
```

