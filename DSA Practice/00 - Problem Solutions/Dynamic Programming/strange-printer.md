# Strange Printer

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: dynamic programming, interval dp, strings · Category: Dynamic Programming

> Brute force to optimized: plain recursion over who prints the first character versus interval dynamic programming that solves each substring once.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/strange-printer  
Code editor: https://algorithmxlr8.io/solve-dsa/strange-printer

## 1. Problem Statement

**Problem Summary:** A printer can, in one turn, print one character over any continuous stretch of positions, covering what was there. Starting from empty paper, return the minimum number of turns needed to end up with the string s.

| Aspect | Detail |
|---|---|
| Input | A string s of 1 to 100 lowercase letters |
| Output | The minimum number of printing turns |
| Key Insight | The first character of a range is either printed alone or in the same turn as a later equal character, which splits the range into two independent parts |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Minimum number of operations" on a string where operations cover ranges | Interval dynamic programming over substrings |
| Later prints cover earlier ones | Think about which turn prints the first character of a range |
| n up to 100 | O(n^3) is about 10^6 steps |

---

## 3. Understand the Problem

A turn prints a block of one letter, and later turns can be printed on top of it. So a good plan prints a long background stretch of a letter first and fills the holes later. Focus on the first position i of a range s[i..j]. The turn that gives position i its letter either covers only letters we do not need to keep, in which case i costs one turn of its own, or it also gives the final letter to some later position k with s[k] == s[i]. In the second case nothing printed later may cross position k, so the part between i and k and the part from k onwards are printed separately.

> **Analogy: Painting a Fence with Rollers**
> 
> Imagine painting a fence of planks with a roller that applies one colour along any continuous stretch. To get red, blue, red you roll red across all three planks first and then roll blue on the middle one. The question for the first plank is always the same: does its colour get a stroke of its own, or does it share one long stroke with a later plank of the same colour, with everything in between painted over afterwards?

---

## 4. Understand with Examples

### Example: s = "aaabbb"

Print "aaa" in one turn and "bbb" in another. Two turns are needed because there are two different letters, and two are enough.

### Example: s = "aba"

Print "aaa" over all three positions, then print "b" over the middle one. The two a's share one turn, so the answer is 2 instead of 3.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Every letter on the paper comes from one turn, and a turn prints one letter on one continuous stretch.  
>   
> Observation 2: If the turn that prints s[i] also prints s[k] for some later k, then every later turn lies completely before k or completely from k onwards, because crossing k would cover it.  
>   
> Observation 3: The same substring s[i..j] appears in many different plans, so its best answer should be computed once.

So the state is a substring s[i..j], the choice is which later equal character, if any, shares the turn of s[i], and the answer is built from shorter substrings.

---

## 6. Brute Force Solution

Write the choice as plain recursion. turns(i, j) is the answer for s[i..j], and an empty range costs 0. Either s[i] gets a turn of its own, costing turns(i + 1, j) + 1, or it shares its turn with some later k where s[k] == s[i], costing turns(i + 1, k - 1) + turns(k, j), because the shared turn is already paid inside turns(k, j). Take the minimum without remembering any results.

**python**

```python
def strange_printer(s):
    def turns(i, j):
        if i > j:
            return 0
        best = turns(i + 1, j) + 1
        for k in range(i + 1, j + 1):
            if s[k] == s[i]:
                best = min(best, turns(i + 1, k - 1) + turns(k, j))
        return best

    return turns(0, len(s) - 1)
```

**java**

```java
class Solution {
    private String s;

    private int turns(int i, int j) {
        if (i > j) return 0;
        int best = turns(i + 1, j) + 1;
        for (int k = i + 1; k <= j; k++) {
            if (s.charAt(k) == s.charAt(i)) {
                best = Math.min(best, turns(i + 1, k - 1) + turns(k, j));
            }
        }
        return best;
    }

    public int strangePrinter(String s) {
        this.s = s;
        return turns(0, s.length() - 1);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    string s;

    int turns(int i, int j) {
        if (i > j) return 0;
        int best = turns(i + 1, j) + 1;
        for (int k = i + 1; k <= j; k++) {
            if (s[k] == s[i]) best = min(best, turns(i + 1, k - 1) + turns(k, j));
        }
        return best;
    }
public:
    int strangePrinter(string s) {
        this->s = s;
        return turns(0, (int)s.size() - 1);
    }
};
```

### Why the code is written this way

- An empty range needs no turns, which ends the recursion.
- Printing s[i] alone is always allowed and costs exactly one extra turn.
- When s[i] shares a turn with s[k], that turn is the one that prints s[k] inside turns(k, j); stretching it left to i costs nothing extra, and the gap s[i + 1..k - 1] is printed on top of it.
- Trying every equal k and the option of printing alone covers every way the first character can be produced.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** Exponential, because the same ranges are solved again and again (for a string of one repeated letter the number of calls grows like 3^n).  
> **Space:** O(n) for the recursion stack.

**Limitation:** with 100 characters the repeated work explodes. Yet there are only about n^2 / 2 different ranges (i, j), so almost all of the calls recompute answers that are already known.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Keep the same choice and store the answer of every range. Let dp[i][j] be the minimum number of turns for s[i..j], with dp[i][i] = 1 and an empty range worth 0. For a longer range start with dp[i][j] = dp[i + 1][j] + 1, which prints s[i] by itself. Then for every k from i + 1 to j with s[k] == s[i], try dp[i + 1][k - 1] + dp[k][j]: the turn that prints s[k] is stretched left to cover i as well, and the gap between them is printed on top. Both terms are ranges that start after i, so filling i from n - 1 down to 0, and j from i upwards, guarantees they are ready. The answer is dp[0][n - 1].

Memoizing the first character choice over all O(n^2) ranges, with O(n) work for each, gives an O(n^3) interval DP.

---

## 9. Optimized Solution

### Dry run for s = "abab"

| Range [i, j] | Substring | Print s[i] alone | Share the turn of s[i] with a later s[k] | dp[i][j] |
|---|---|---|---|---|
| every [i, i] | one letter | 1 | none | 1 |
| [2, 3] | "ab" | dp[3][3] + 1 = 2 | no later 'a' | 2 |
| [1, 2] | "ba" | dp[2][2] + 1 = 2 | no later 'b' | 2 |
| [1, 3] | "bab" | dp[2][3] + 1 = 3 | k = 3: dp[2][2] + dp[3][3] = 2 | 2 |
| [0, 1] | "ab" | dp[1][1] + 1 = 2 | no later 'a' | 2 |
| [0, 2] | "aba" | dp[1][2] + 1 = 3 | k = 2: dp[1][1] + dp[2][2] = 2 | 2 |
| [0, 3] | "abab" | dp[1][3] + 1 = 3 | k = 2: dp[1][1] + dp[2][3] = 3 | 3 |

**python**

```python
def strange_printer(s):
    n = len(s)
    dp = [[0] * n for _ in range(n + 1)]
    for i in range(n - 1, -1, -1):
        dp[i][i] = 1
        for j in range(i + 1, n):
            dp[i][j] = dp[i + 1][j] + 1
            for k in range(i + 1, j + 1):
                if s[k] == s[i]:
                    dp[i][j] = min(dp[i][j], dp[i + 1][k - 1] + dp[k][j])
    return dp[0][n - 1]
```

**java**

```java
class Solution {
    public int strangePrinter(String s) {
        int n = s.length();
        int[][] dp = new int[n + 1][n];
        for (int i = n - 1; i >= 0; i--) {
            dp[i][i] = 1;
            for (int j = i + 1; j < n; j++) {
                dp[i][j] = dp[i + 1][j] + 1;
                for (int k = i + 1; k <= j; k++) {
                    if (s.charAt(k) == s.charAt(i)) {
                        dp[i][j] = Math.min(dp[i][j], dp[i + 1][k - 1] + dp[k][j]);
                    }
                }
            }
        }
        return dp[0][n - 1];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int strangePrinter(string s) {
        int n = s.size();
        vector<vector<int>> dp(n + 1, vector<int>(n, 0));
        for (int i = n - 1; i >= 0; i--) {
            dp[i][i] = 1;
            for (int j = i + 1; j < n; j++) {
                dp[i][j] = dp[i + 1][j] + 1;
                for (int k = i + 1; k <= j; k++) {
                    if (s[k] == s[i]) dp[i][j] = min(dp[i][j], dp[i + 1][k - 1] + dp[k][j]);
                }
            }
        }
        return dp[0][n - 1];
    }
};
```

### Why This Works

Take an optimal plan for s[i..j]. Position i is the leftmost one, so we may assume the turn that gives it its final letter is the first turn and starts at i. If no other position keeps the letter of that turn, every other position is printed by other turns, which is at least dp[i + 1][j], so dp[i + 1][j] + 1 is optimal. Otherwise let k be the first later position that keeps that letter, so s[k] == s[i]. No later turn may cover position k, so each later turn lies inside (i, k) or inside [k, j]. The turns inside (i, k) print s[i + 1..k - 1] completely, which needs at least dp[i + 1][k - 1] turns, and the first turn cut down to [k, j] together with the later turns there print s[k..j], which needs at least dp[k][j] turns. Both bounds can be reached, so the recurrence finds the true minimum, and the cells it reads (row i + 1, and row k > i) are filled before row i.

> **Time and Space Complexity**
> 
> **Time:** O(n^3): O(n^2) ranges and up to n choices of k for each.  
> **Space:** O(n^2) for the table.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Plain recursion over the first character | Exponential | O(n) | Only to derive the recurrence. |
| Interval DP over substrings | O(n^3) | O(n^2) | Recommended: the expected interview answer. |
| Interval DP after merging equal neighbours | O(m^3) with m <= n | O(m^2) | Same idea, faster when s has long runs. |

---

## 11. Key Takeaways

When an operation covers a range and later operations can paint over it, look at the first position of the range and ask which operation produces it. Pairing it with a later equal element splits the range into independent parts, which is the shape of interval DP.

### Common Mistakes

- Counting the number of letter changes, which fails for strings like "aba" where the background turn is shared.
- Adding 1 in the shared case as well, which pays for the turn of s[i] twice: it is already paid inside dp[k][j].
- Reading dp[i + 1][k - 1] when k = i + 1 without treating the empty range as 0.
- Filling the table by increasing i, so dp[i + 1][...] is not ready when row i needs it.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| One character | 1 turn. |
| All characters equal | 1 turn for the whole string. |
| All characters different | n turns, one per character. |
| Palindromes like "abcba" | Shared outer letters save turns: "abcba" needs 3. |

### Interview Tips

Start with the example "aba" and show that printing "aaa" first and "b" on top is better than three separate turns. Then ask what happens to the first character of a range, and the two options of the recurrence come out naturally. Mention that equal neighbours can be merged first to shrink n.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer asks about **Strange Printer II**, a 2D grid where each colour may be printed only once as a rectangle, think: it is no longer a DP; peel colours in reverse order (topological order) and check that each colour's bounding rectangle only contains itself or colours already removed.

### Interview Follow-up Questions

- How would you speed it up by first removing consecutive duplicate letters?
- How would you output the actual sequence of turns?
- How would you solve Strange Printer II, where the target is a 2D grid and every colour is printed once as a rectangle?

### Pattern Connections

- Remove Boxes (interval DP where equal items far apart are joined).
- Burst Balloons (interval DP choosing the operation that touches a boundary).
- Zuma Game (removing groups of equal characters with the fewest insertions).

> **Complexity Summary**
> 
> Plain recursion is exponential; storing the answer for every substring gives an O(n^3) time and O(n^2) space interval DP.

---

## 12. Final Summary

- **Pattern:** interval DP over substrings.
- **Choice:** s[i] printed alone, or sharing a turn with a later equal s[k].
- **Rule:** dp[i][j] = min(dp[i + 1][j] + 1, dp[i + 1][k - 1] + dp[k][j]).
- **Time:** O(n^3); **Space:** O(n^2).

---

# Practice in the code editor

## Problem

There is a strange printer with the following two special properties:

- The printer can only print a sequence of the same character each time.
- At each turn, the printer can print new characters starting from and ending at any place and will cover the original existing characters.

Given a string s, return the minimum number of turns the printer needed to print it.

The paper starts empty. In one turn the printer chooses one character and one continuous stretch of positions, and writes that character on every position of the stretch, replacing whatever was there before. After all turns the paper must show exactly s.

Input format: a single line containing the string s.

Output format: a single integer, the minimum number of turns needed to print s.

## Examples

**Example 1**

```
Input:  s = "aaabbb"
Output: 2
```

Print "aaa" first and then print "bbb".
**Example 2**

```
Input:  s = "aba"
Output: 2
```

Print "aaa" first and then print "b" from the second place of the string, which will cover the existing character 'a'.

## Constraints

- `1 <= s.length <= 100`
- `s consists of lowercase English letters.`

## Hints

<details><summary>Hint 1</summary>

Neighbouring equal characters can always be printed in the same turn, so they behave like a single character.

</details>

<details><summary>Hint 2</summary>

Look at the first character s[i] of a range. Either it is printed by a turn of its own, or the same turn also prints some later equal character s[k], and everything between them is printed on top afterwards.

</details>

<details><summary>Hint 3</summary>

Let dp[i][j] be the answer for s[i..j]. Then dp[i][j] = min(dp[i + 1][j] + 1, and dp[i + 1][k - 1] + dp[k][j] for every k in (i, j] with s[k] == s[i]).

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
aaabbb
```

Expected output:

```
2
```
**Test 2**

Input:

```
aba
```

Expected output:

```
2
```

