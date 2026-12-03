# Spy-string

Difficulty: **Advanced** · Level 1 · 9 min read · Tags: bitmasks, brute-force, constructive-algorithms, dp, hashing, strings · Category: Bit Manipulation Bitmasks

> Find a string differing from every given string by at most one character, or report impossibility, by restricting the search to modifications of the first given string.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1360f-spy-string  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1360f-spy-string

## Problem Statement

You are given n strings of the same length m, made of lowercase English letters. Find any string s of length m such that every one of the n given strings differs from s in at most one position. If no such string exists, report that it is impossible.

![A valid answer must sit within 1 differing character of every single given string at once.](../images/cf-1360f-spy-string/1786263172724-144190055.png)

*A valid answer must sit within 1 differing character of every single given string at once.*

| Field | Detail |
|---|---|
| Problem Summary | Find a string of length m that differs from every one of n given strings in at most one character position, or report impossibility. |
| Input | Several test cases, each with n, m, and the n strings. |
| Output | For each test case, a valid string s, or -1 if none exists. |
| Constraints | n and m are each at most 10. |
| Requirements | The answer may equal one of the given strings, or differ from all of them. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Small candidate set generation from a fixed anchor string. |
| Difficulty | Advanced |
| Tags | Bitmasks, Brute Force, Constructive Algorithms, DP, Hashing, Strings |
| Interview Focus | Recognizing that any valid answer must itself differ from the first given string in at most one position, sharply limiting the number of candidates that ever need to be checked. |

---

## Understand the Problem

Since the answer must differ from every given string in at most one position, it must in particular differ from the very first given string in at most one position too. This means the answer is either the first string itself, or the first string with exactly one character changed. Since m is small, there are only a limited number of positions to consider changing, and for each position, only a limited number of useful replacement letters, namely the letters that some other given string already has at that exact position.

> **A Simple Way to Picture This**
> 
> Picture the first string as a base sketch that is already almost correct. Since the final answer can differ from this base sketch in at most one spot, checking the sketch itself, then trying one small correction at a time at each position, using replacement letters borrowed from the other given strings, covers every plausible fix worth trying.

---

## Understand with Examples

### Example: abac and zbab

Taking the first string, abac, as the starting candidate, checking it directly against zbab shows a difference of 2 positions, too many. Trying a single change at the last position, replacing c with b borrowed from the second string, gives abab. Checking abab against abac shows a difference of just 1 position, and checking it against zbab also shows a difference of just 1 position, so abab is a valid answer.

![Modifying the first string by one character, using a letter borrowed from another given string, quickly finds a valid answer.](../images/cf-1360f-spy-string/1786263175401-341471313.png)

*Modifying the first string by one character, using a letter borrowed from another given string, quickly finds a valid answer.*

### Example: aaaa and bbbb

Taking aaaa as the starting candidate, it already differs from bbbb in all 4 positions. Trying every possible single-character correction, replacing just one position with b still leaves 3 positions differing from bbbb, too many. Since no single change can ever bring the difference down to at most 1 for both strings at once, no valid answer exists, matching the expected output of -1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: any valid answer must itself differ from the first given string in at most one position, since it must satisfy the condition against every given string, including the first one.  
>   
> Observation 2: this means the only candidates worth checking are the first string exactly as given, or the first string with exactly one position changed to some other letter.  
>   
> Observation 3: for a given position being changed, the only replacement letters worth trying are those that some other given string already has at that exact position, since introducing an entirely unrelated letter could never help satisfy any additional string's condition.  
>   
> Observation 4: since n and m are both small, the total number of such candidates, and the cost of checking each one against every given string, stays small enough to check exhaustively.

![Only candidates formed by changing one position of the first string to a letter borrowed from another string are ever worth checking.](../images/cf-1360f-spy-string/1786263177250-336918467.png)

*Only candidates formed by changing one position of the first string to a letter borrowed from another string are ever worth checking.*

This turns the whole problem into checking the first string directly, then trying every combination of one changed position with every borrowed replacement letter, checking each candidate against every given string.

---

## Brute Force Solution

Since the alphabet has 26 letters and m is small, a more exhaustive way to solve this is to try every possible string of length m over the entire alphabet, checking each one directly against every given string.

### Step by step algorithm

- Generate every possible string of length m using all 26 lowercase letters at every position.
- For each candidate string, check whether it differs from every given string in at most one position.
- Report the first candidate found that satisfies this condition for every given string.
- If no candidate over the entire alphabet works, report -1.

![Trying every possible string over the full alphabet eventually finds a valid answer, if one exists, but at very large cost.](../images/cf-1360f-spy-string/1786263179002-986055163.png)

*Trying every possible string over the full alphabet eventually finds a valid answer, if one exists, but at very large cost.*

**python**

```python
from itertools import product


def diff_count(s, t):
    return sum(1 for a, b in zip(s, t) if a != b)


def brute_force(strings, m):
    for combo in product("abcdefghijklmnopqrstuvwxyz", repeat=m):
        candidate = "".join(combo)
        if all(diff_count(candidate, a) <= 1 for a in strings):
            return candidate
    return -1
```

**java**

```java
static String bruteForce(String[] strings, int m) {
    // Try every possible string of length m over the full alphabet,
    // checking each against every given string.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return "-1";
}
```

**cpp**

```cpp
string bruteForce(vector<string>& strings, int m) {
    // Try every possible string of length m over the full alphabet,
    // checking each against every given string.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return "-1";
}
```

### Why the code is written this way

- Every possible string of length m is generated directly, covering every conceivable candidate.
- Each candidate is checked against every given string using a direct difference count.
- The search stops the instant a fully valid candidate is found.

---

## Analyze the Brute Force

This method is correct, since it checks every possible string directly. But the number of possible strings grows as 26 raised to the power m, which becomes far too large even for m as small as 10, making this approach impractical despite the otherwise small constraints.

> **Time and Space Complexity**
> 
> Time: O(26 raised to m times n times m), infeasible for m close to 10.  
> Space: O(m) per candidate string.

The brute force wastes enormous effort exploring candidates that could never work, when the true search space can be narrowed dramatically just by requiring every candidate to already be close to the first given string.

---

## Optimize the Solution

Restrict the search to only the first string itself, and every version of it with exactly one position changed to a letter borrowed from another given string, checking each such candidate directly.

- Take the first given string as an initial candidate, and check whether it already satisfies the condition for every string.
- If not, try changing each position of the first string, one at a time, to the letter that each other given string has at that same position.
- Check each of these modified candidates against every given string.
- Report the first candidate found that works, or -1 if none of these limited candidates succeed.

---

## Optimized Solution

### Dry run for baa, aaa, aab

Taking baa as the initial candidate, checking it against aaa shows a difference of 1 position, fine, but checking it against aab shows a difference of 2 positions, too many. Trying aaa, which is simply the second given string itself, checking it against baa shows a difference of 1 position, and checking it against aab also shows a difference of 1 position. Since aaa satisfies every string's condition, it is reported as the answer, matching one of the accepted outputs.

### Why This Works

Since any valid answer is guaranteed to differ from the first given string in at most one position, restricting the search to the first string and its single-position modifications never misses a genuinely valid answer. Restricting the replacement letters tried at each position to those borrowed from other given strings is also safe, since introducing a letter that no other string actually uses there could never help satisfy that string's own condition any better than simply leaving the position unchanged.

![Checking only the first string and its borrowed single-position modifications never misses a valid answer while staying small.](../images/cf-1360f-spy-string/1786263180760-664235706.png)

*Checking only the first string and its borrowed single-position modifications never misses a valid answer while staying small.*

### Code walkthrough

**python**

```python
def diff_count(s, t):
    return sum(1 for a, b in zip(s, t) if a != b)


def valid(s, strings):
    return all(diff_count(s, a) <= 1 for a in strings)


def solve(strings, m):
    base = strings[0]
    if valid(base, strings):
        return base
    n = len(strings)
    for j in range(m):
        for k in range(n):
            candidate = list(base)
            candidate[j] = strings[k][j]
            candidate = "".join(candidate)
            if valid(candidate, strings):
                return candidate
    return -1
```

**java**

```java
static int diffCount(String s, String t) {
    int count = 0;
    for (int i = 0; i < s.length(); i++) if (s.charAt(i) != t.charAt(i)) count++;
    return count;
}

static boolean isValid(String s, String[] strings) {
    for (String a : strings) if (diffCount(s, a) > 1) return false;
    return true;
}

static String solve(String[] strings, int m) {
    String base = strings[0];
    if (isValid(base, strings)) return base;
    int n = strings.length;
    for (int j = 0; j < m; j++) {
        for (int k = 0; k < n; k++) {
            char[] candidate = base.toCharArray();
            candidate[j] = strings[k].charAt(j);
            String cand = new String(candidate);
            if (isValid(cand, strings)) return cand;
        }
    }
    return "-1";
}
```

**cpp**

```cpp
int diffCount(string& s, string& t) {
    int count = 0;
    for (size_t i = 0; i < s.size(); i++) if (s[i] != t[i]) count++;
    return count;
}

bool isValid(string& s, vector<string>& strings) {
    for (auto& a : strings) if (diffCount(s, a) > 1) return false;
    return true;
}

string solve(vector<string>& strings, int m) {
    string base = strings[0];
    if (isValid(base, strings)) return base;
    int n = strings.size();
    for (int j = 0; j < m; j++) {
        for (int k = 0; k < n; k++) {
            string candidate = base;
            candidate[j] = strings[k][j];
            if (isValid(candidate, strings)) return candidate;
        }
    }
    return "-1";
}
```

---

## Further Optimization (If Possible)

Since n and m are both capped at 10, the number of candidates tried is at most n times m, roughly 100, and checking each candidate against every string takes time proportional to n times m again. This gives a total cost well within a small constant, already extremely fast given the tiny constraints, with no meaningful further speedup available.

> **Why This Rarely Needs Further Work**
> 
> With both n and m so small, the restricted candidate search is already essentially instant, leaving no real room or need for further optimization.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every string over the alphabet) | O(26 raised to m times n times m) | O(m) per candidate | Correct but infeasible for m close to 10, despite otherwise small constraints. |
| Optimized (candidates anchored to the first string) | O(n squared times m squared) | O(m) per candidate | The expected answer, exploiting the guarantee that the answer stays close to the first string. |

---

## Key Takeaways

The core idea is that any valid answer must itself be within one character of the first given string, sharply narrowing the search to a small set of candidates formed by changing one position at a time using letters borrowed from the other given strings.

### Common Mistakes

- Searching over the full alphabet at every position instead of restricting replacement letters to those borrowed from other given strings.
- Forgetting to also check the first string exactly as given, before trying any modifications.
- Miscounting the difference between two strings, off by one errors in the comparison loop.
- Not stopping the search once a valid candidate is found, wasting unnecessary additional checks.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 1 | The first string itself is always a valid answer, since it differs from itself in 0 positions. |
| All given strings are already identical | The shared string itself is always a valid answer. |
| Every given string differs significantly from every other | No valid answer may exist, correctly reported as -1. |
| m equals 1 | Only single character candidates need checking, drawn directly from the given strings' single characters. |

### Interview Tips

This problem rewards recognizing that a seemingly large search space, every possible string over the alphabet, collapses down to a small, well justified candidate set once you realize the answer must stay close to any one of the given strings, particularly the first one. Explaining clearly why only borrowed replacement letters ever need to be tried, rather than every possible letter, demonstrates a precise understanding of exactly which candidates could ever be useful.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the allowed difference were 2 instead of 1, think about how the candidate generation would need to extend to trying two simultaneous position changes instead of just one.  
>   
> If they say can you also count how many valid answers exist, not just find one, think about how the search would need to continue checking every remaining candidate instead of stopping early.  
>   
> If they say what if n and m could be much larger, think about how the small-constraint candidate generation approach would need to be replaced with a more scalable technique.

### Interview Follow up Questions

- How would this approach change if the allowed difference were 2 characters instead of 1?
- Can you count how many distinct valid answers exist, not just find a single one?
- What changes if n and m could be much larger, well beyond 10?
- How would you adapt this if the strings used a much larger alphabet instead of just lowercase letters?

### Pattern Connections

- Anchor-based candidate generation problems, where fixing one element as a reference sharply narrows an otherwise huge search space.
- Small constraint recognition problems, where a tight upper bound on n and m signals that a limited, justified brute force is both acceptable and often the cleanest approach.
- Hamming distance constrained problems, where the maximum allowed difference between strings bounds how far any valid answer can stray from a reference point.

> **Complexity Summary**
> 
> The optimized method runs in O(n squared times m squared) time and O(m) space per candidate, fully practical given the small constraints on n and m.

---

## Final Summary

- Pattern: small candidate set generation from a fixed anchor string.
- Core Idea: any valid answer must differ from the first given string in at most one position, narrowing the search to that string and its single-position modifications using borrowed replacement letters.
- Time: O(n squared times m squared) for the optimized method. O(26 raised to m times n times m) for the full alphabet brute force.
- Space: O(m) per candidate for both methods.
- Most Important Observation: replacement letters only ever need to be borrowed from the other given strings, never chosen arbitrarily from the full alphabet.
- Interview Difficulty: hard, a strong example of using a problem's own constraint to sharply narrow down an otherwise huge candidate search.
- One line memory trick: anchor to the first string, try one borrowed change at a time.

---

# Practice in the code editor

## Problem

You are given n strings a_1, a_2, ..., a_n, all of the same length m. The strings consist of lowercase English letters.

Find any string s of length m such that each of the given n strings differs from s in at most one position. Formally, for each given string a_i there is no more than one position j such that a_i[j] != s[j].

The desired string s may be equal to one of the given strings, or it may differ from all of them. If no such string exists, print -1.

Codeforces accepts any valid s. Any valid s differs from a_1 in at most one position, so this judge expects the first valid string in the following order:
- a_1 itself;
- then, for each position j from 1 to m in order, and for each letter from a to z in order, the string a_1 with its j-th character replaced by that letter.
If none of these strings is valid, the answer is -1.

Input format: the first line contains an integer t, the number of test cases. Each test case starts with a line containing n and m, followed by n lines, each containing one string of length m.

Output format: for each test case print one line with the string s, or -1 if no such string exists.

## Examples

**Example 1**

```
Input:  t = 5, cases = [["abac","zbab"], ["aaaa","bbbb"], ["baa","aaa","aab"], ["ab","bb"], ["a","b","c"]]
Output: zbac
-1
aaa
ab
a
```

Test 1: abac differs from zbab in 2 positions, so it fails; changing the first character of abac, the letters a to y all fail and z gives zbac, which differs from each string in one position. Test 2: aaaa and bbbb differ in 4 positions, so no s can be within one change of both: -1. Test 3: baa fails because of aab, and changing its first character to a gives aaa. Test 4: ab differs from bb in one position, so ab itself works. Test 5: a differs from b and from c in one position, so a works.
**Example 2**

```
Input:  t = 1, cases = [["abac","zbab"]]
Output: zbac
```

As in test 1 above, the first valid candidate is zbac.

## Constraints

- `1 <= t <= 100`
- `1 <= n <= 10`
- `1 <= m <= 10`
- `Each string has length m and consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Any valid answer must itself differ from the first given string in at most one position.

</details>

<details><summary>Hint 2</summary>

Only try changing one position of the first string at a time, to a letter borrowed from another given string.

</details>

<details><summary>Hint 3</summary>

Check each candidate against every given string, and report the first one that works.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n, m;
        cin >> n >> m;
        vector<string> a(n);
        for (auto &s : a) cin >> s;

        // Write your solution here.
        // Anchor to a[0], try single-position changes using borrowed letters.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt(), m = sc.nextInt();
            String[] a = new String[n];
            for (int i = 0; i < n; i++) a[i] = sc.next();

            // Write your solution here.
            // Anchor to a[0], try single-position changes using borrowed letters.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, m = map(int, input().split())
        a = [input().strip() for _ in range(n)]

        # Write your solution here.
        # Anchor to a[0], try single-position changes using borrowed letters.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const [n, m] = lines[idx++].split(' ').map(Number);
  const a = [];
  for (let i = 0; i < n; i++) a.push(lines[idx++].trim());

  // Write your solution here.
  // Anchor to a[0], try single-position changes using borrowed letters.
}

```

## Sample test cases

**Test 1**

Input:

```
1
2 4
abac
zbab
```

Expected output:

```
zbac
```

