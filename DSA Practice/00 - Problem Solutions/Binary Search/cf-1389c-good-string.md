# Good String

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: greedy, two-pointers, dp, brute-force · Category: Binary Search

> Find the minimum deletions to make a digit string good, where its left cyclic shift equals its right cyclic shift, by greedily searching for the longest alternating two-digit subsequence.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1389c-good-string  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1389c-good-string

## Problem Statement

The left cyclic shift of a string moves its first character to the end. The right cyclic shift moves its last character to the front. A string is called good if its left cyclic shift equals its right cyclic shift. Given a string s made only of digits 0 through 9, find the minimum number of characters that must be erased so that the remaining string, read in its original order, becomes good.

![A string is good when shifting it left produces the exact same result as shifting it right.](../images/cf-1389c-good-string/1786229249114-609198219.png)

*A string is good when shifting it left produces the exact same result as shifting it right.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of deletions needed so the remaining digit string becomes good, meaning its left shift equals its right shift. |
| Input | Several test cases, each a single digit string s. |
| Output | For each test case, the minimum number of characters to erase. |
| Constraints | The length of s is up to 200000, and the total length across all test cases is also bounded by 200000. |
| Requirements | The remaining characters must keep their original relative order after deletion. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Longest good subsequence via alternating two-character greedy scans. |
| Difficulty | Intermediate |
| Tags | Greedy, Two Pointers, DP, Brute Force |
| Interview Focus | Recognizing exactly what a good string looks like structurally, then reducing the problem to finding the longest subsequence with that structure. |

---

## Understand the Problem

Erasing the fewest characters to reach a good string is the same as keeping the longest possible subsequence that is already good. Working out exactly which strings are good reveals a very specific structure, so the real task becomes searching for the longest subsequence matching that structure, then subtracting its length from the total length of s.

> **A Simple Way to Picture This**
> 
> Picture the characters of the string standing in a line, alternating between two roles, first role, second role, first role, second role, and so on. A good string of even length needs everyone in the first role to match each other, and everyone in the second role to match each other. A good string of odd length is much stricter, needing every single character to be exactly the same, since the two roles end up overlapping in a way that forces full agreement.

---

## Understand with Examples

### Working out what good means for short strings

For a string of length 2, the left shift and the right shift always turn out to be exactly the same two characters in the same order, so every length-2 string is automatically good. For a string of length 3, writing out the left shift and the right shift and comparing them character by character shows that all three characters must be identical for the string to be good. For a string of length 4, comparing the shifts shows that positions 1 and 3 must match each other, and positions 2 and 4 must match each other, but position 1 does not need to match position 2, giving the familiar alternating pattern like a b a b.

![Even-length good strings alternate between two roles, while odd-length good strings must be entirely one repeated character.](../images/cf-1389c-good-string/1786229252848-554262238.png)

*Even-length good strings alternate between two roles, while odd-length good strings must be entirely one repeated character.*

### Example: s = 252525252525

This string already alternates perfectly between the digits 2 and 5, and it has even length, so it is already good exactly as given, needing zero deletions, matching the expected answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: writing out the left shift and right shift of a short string and comparing them position by position reveals that a good string of even length must alternate between two fixed characters, one for all odd positions and one for all even positions, which may or may not be the same character.  
>   
> Observation 2: a good string of odd length is far more restrictive, since the same comparison forces every single character to be identical throughout.  
>   
> Observation 3: this means the longest good subsequence is always the longest subsequence that greedily alternates between some pair of digits a and b, where a can equal b, keeping in mind that if a and b are different, the result must have even length to actually be good.  
>   
> Observation 4: since there are only 10 possible digits, there are only 100 possible ordered pairs of a and b to try, including pairs where a equals b, making a full search over all pairs completely practical.

![Trying every pair of digits and greedily building the longest alternating subsequence covers every possible good structure.](../images/cf-1389c-good-string/1786229257138-160091845.png)

*Trying every pair of digits and greedily building the longest alternating subsequence covers every possible good structure.*

This turns the whole problem into trying every pair of digits, greedily scanning the string to build the longest valid alternating subsequence for that pair, adjusting for the odd-length restriction when the two digits differ, and keeping the best result found across all pairs.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible subsequence of the string, check whether it is good using the shift definition directly, and keep track of the longest one found.

### Step by step algorithm

- Generate every possible subsequence of the string, from longest to shortest.
- For each candidate subsequence, compute its left cyclic shift and its right cyclic shift directly.
- Check whether the two shifts are exactly equal, confirming the subsequence is good.
- Report the length of the string minus the length of the longest good subsequence found.

![Testing every possible subsequence directly against the shift definition eventually finds the longest good one, but at enormous cost.](../images/cf-1389c-good-string/1786229260885-759756477.png)

*Testing every possible subsequence directly against the shift definition eventually finds the longest good one, but at enormous cost.*

**python**

```python
from itertools import combinations


def is_good(t):
    n = len(t)
    if n < 2:
        return True
    left = t[1:] + t[0]
    right = t[-1] + t[:-1]
    return left == right


def brute_force(s):
    n = len(s)
    for length in range(n, -1, -1):
        for idxs in combinations(range(n), length):
            sub = "".join(s[i] for i in idxs)
            if is_good(sub):
                return n - length
    return n
```

**java**

```java
static boolean isGood(String t) {
    int n = t.length();
    if (n < 2) return true;
    String left = t.substring(1) + t.charAt(0);
    String right = t.charAt(n - 1) + t.substring(0, n - 1);
    return left.equals(right);
}

static int bruteForce(String s) {
    // Try every subsequence from longest to shortest, checking isGood, return n - bestLength.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return 0;
}
```

**cpp**

```cpp
bool isGood(string t) {
    int n = t.size();
    if (n < 2) return true;
    string left = t.substr(1) + t[0];
    string right = t[n-1] + t.substr(0, n-1);
    return left == right;
}

int bruteForce(string s) {
    // Try every subsequence from longest to shortest, checking isGood, return n - bestLength.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return 0;
}
```

### Why the code is written this way

- Subsequences are tried starting from the longest possible length, so the first good one found is guaranteed to be the longest.
- The good check directly mirrors the problem's own definition of a left shift and a right shift.
- The search stops as soon as any good subsequence of the current length is found.

---

## Analyze the Brute Force

This method is correct, since it directly checks every possible subsequence against the exact definition of good. But the number of subsequences of a string grows exponentially with its length, and the string can be up to 200000 characters long, making this approach entirely impossible beyond tiny inputs.

> **Time and Space Complexity**
> 
> Time: O(2 raised to the n), completely infeasible for anything beyond a very small string.  
> Space: O(n) per candidate subsequence.

The brute force wastes enormous effort exploring subsequences without ever using the structural insight that good strings only ever alternate between at most two fixed characters. Searching directly for the best alternating pattern removes almost the entire search space.

---

## Optimize the Solution

Since a good string only ever alternates between two digits, sometimes the same digit repeated, try every one of the 100 possible digit pairs, greedily scan the string once for each pair to build the longest alternating subsequence, and adjust for the odd-length restriction whenever the two digits differ.

- For every ordered pair of digits a and b, including pairs where a equals b, scan the string once from left to right.
- Greedily extend the alternating subsequence, expecting a first, then switching the expected digit to b whenever a match is found, and back to a again, and so on.
- If a and b are different digits and the resulting greedy length turns out odd, reduce it by one, since an alternating string of odd length with two different digits can never be good.
- If a equals b, the greedy result is simply the count of that digit in the string, and any length of it is always good.
- Keep track of the best length found across all 100 pairs, then report the original length minus that best length.

---

## Optimized Solution

### Dry run for 100120013

Trying the pair where both digits are 0, the greedy count of the digit 0 in the string is 4, since the string contains four zeros. Trying other pairs of differing digits never produces a longer valid alternating subsequence than this. The best length found across every pair is 4, and the string has length 9, so the answer is 9 minus 4, which is 5, matching the expected answer exactly.

### Why This Works

Since every good string is either entirely one repeated digit, or strictly alternates between exactly two digits with even length, trying every possible pair of digits and greedily building the best alternating match for each pair is guaranteed to eventually try the exact pair used by the true longest good subsequence. The greedy scan for a fixed pair always produces the longest possible alternating match for that specific pair, since taking any match as early as possible never closes off any future opportunity to extend further.

![Greedily scanning for each of the 100 possible digit pairs finds the longest good subsequence achievable for that pair.](../images/cf-1389c-good-string/1786229265164-325016530.png)

*Greedily scanning for each of the 100 possible digit pairs finds the longest good subsequence achievable for that pair.*

### Code walkthrough

**python**

```python
def solve(s):
    n = len(s)
    best = 0
    for a in "0123456789":
        best = max(best, s.count(a))
    for a in "0123456789":
        for b in "0123456789":
            if a == b:
                continue
            length = 0
            expect = a
            for ch in s:
                if ch == expect:
                    length += 1
                    expect = b if expect == a else a
            if length % 2 == 1:
                length -= 1
            best = max(best, length)
    return n - best
```

**java**

```java
static int solve(String s) {
    int n = s.length();
    int best = 0;
    for (char a = '0'; a <= '9'; a++) {
        int count = 0;
        for (char ch : s.toCharArray()) if (ch == a) count++;
        best = Math.max(best, count);
    }
    for (char a = '0'; a <= '9'; a++) {
        for (char b = '0'; b <= '9'; b++) {
            if (a == b) continue;
            int length = 0;
            char expect = a;
            for (char ch : s.toCharArray()) {
                if (ch == expect) {
                    length++;
                    expect = (expect == a) ? b : a;
                }
            }
            if (length % 2 == 1) length--;
            best = Math.max(best, length);
        }
    }
    return n - best;
}
```

**cpp**

```cpp
int solve(string s) {
    int n = s.size();
    int best = 0;
    for (char a = '0'; a <= '9'; a++) {
        int count = 0;
        for (char ch : s) if (ch == a) count++;
        best = max(best, count);
    }
    for (char a = '0'; a <= '9'; a++) {
        for (char b = '0'; b <= '9'; b++) {
            if (a == b) continue;
            int length = 0;
            char expect = a;
            for (char ch : s) {
                if (ch == expect) {
                    length++;
                    expect = (expect == a) ? b : a;
                }
            }
            if (length % 2 == 1) length--;
            best = max(best, length);
        }
    }
    return n - best;
}
```

---

## Further Optimization (If Possible)

Since there are only 100 possible digit pairs, and each greedy scan takes time proportional to the length of the string, the total work is proportional to 100 times the length of the string, which is already extremely fast given the constraints. There is no need to reduce the number of pairs tried, since 100 is already a small constant regardless of how long the string is.

> **Why There Is Only One Real Rule Here**
> 
> The structure of a good string is fully captured by the alternating two-digit pattern, so trying every pair and greedily scanning is already both complete and efficient. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every subsequence) | O(2 raised to the n) | O(n) | Correct only for tiny strings, hopelessly slow otherwise. |
| Optimized (100 greedy alternating scans) | O(100 times n) | O(1) extra beyond the input | The expected answer, a small constant number of linear scans. |

---

## Key Takeaways

The core idea is that a good string is either entirely one repeated digit, or strictly alternates between exactly two digits with even length, which reduces an exponential search into trying all 100 digit pairs with a simple greedy scan each.

### Common Mistakes

- Forgetting that an alternating subsequence with two different digits must have even length to actually be good.
- Only checking pairs where the two digits differ, forgetting to also check the case of a single repeated digit.
- Assuming any alternating pattern of any length is automatically good, without deriving the actual shift-equality condition first.
- Recomputing the greedy scan incorrectly, expecting the same digit twice in a row instead of alternating.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| String of length 2 | Always already good, 0 deletions needed. |
| String with all identical digits | Already good regardless of length, 0 deletions needed. |
| String where every digit is distinct | The best achievable alternating subsequence often has length 2, requiring many deletions. |
| Odd-length string with two frequently occurring different digits | The greedy length may need to be reduced by one to stay even. |

### Interview Tips

This problem rewards carefully deriving what the good condition actually implies structurally, rather than guessing. Explaining clearly why odd-length good strings must be fully constant, while even-length good strings only need to alternate between two fixed digits, shows a rigorous approach to translating an unusual definition into a concrete, searchable structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the alphabet were much larger than 10 digits, think about how the number of pairs to try would grow, and whether that would still be efficient enough.  
>   
> If they say can you find the actual resulting string, not just the count, think about recording which characters were kept during the best greedy scan.  
>   
> If they say what if only left shifts needed to be considered, not both shifts equal, think about how the good condition itself would change entirely.

### Interview Follow up Questions

- How would you also output the actual longest good subsequence, not just its length?
- What changes if the alphabet had 26 letters instead of 10 digits?
- Can you solve this if you needed to answer many overlapping substring queries instead of the whole string at once?
- How would you adapt this approach if a good string were instead defined using shifts by more than one position?

### Pattern Connections

- Longest alternating subsequence problems, where a greedy left to right scan is provably optimal.
- Small alphabet brute force problems, where trying every pair or combination of a small fixed set is fully practical.
- Structural derivation problems, where carefully working out what a given property implies turns an unusual condition into a concrete searchable pattern.

> **Complexity Summary**
> 
> The optimized method runs in O(100 times n) time, effectively linear in the length of the string, using O(1) extra space beyond the input.

---

## Final Summary

- Pattern: longest good subsequence via alternating two-character greedy scans.
- Core Idea: a good string is either entirely one repeated digit, or strictly alternates between two digits with even length, so trying all 100 digit pairs with a greedy scan finds the longest one.
- Time: O(100 times n) for the optimized method. O(2 raised to the n) for the brute force.
- Space: O(1) extra for the optimized method, O(n) for the brute force.
- Most Important Observation: odd-length good strings must be fully constant, which is easy to miss without carefully deriving the shift-equality condition.
- Interview Difficulty: medium, a strong example of translating an unusual definition into a concrete structural pattern before optimizing.
- One line memory trick: good strings alternate between at most two digits, and odd length forces them to be exactly one digit.

---

# Practice in the code editor

## Problem

The left cyclic shift of a string t_1 t_2 t_3 ... t_(n-1) t_n is the string t_2 t_3 ... t_(n-1) t_n t_1. Similarly, the right cyclic shift of t is the string t_n t_1 t_2 t_3 ... t_(n-1).

A string t is called good if its left cyclic shift is equal to its right cyclic shift.

You are given a string s consisting of digits 0 to 9. What is the minimum number of characters you need to erase from s to make it good? The remaining characters keep their relative order.

Notes:
- A string is good exactly when all its characters are equal, or it has even length and alternates between two characters (xyxy...xy).
- Every string of length 1 or 2 is good, so the answer is always at most n - 2.

Input format:
The first line contains an integer t, the number of test cases. Each of the next t lines contains one string s.

Output format:
For each test case print a single line with the minimum number of characters to erase.

## Examples

**Example 1**

```
Input:  s = ["95831", "100120013", "252525252525"]
Output: 3
5
0
```

Case 1: erase 9, 8 and 3 to get 51, whose left and right shifts are both 15, so 3 erasures. Case 2: erase all characters except the four 0s to get 0000, which takes 5 erasures. Case 3: the string alternates between 2 and 5 and has even length, so it is already good.
**Example 2**

```
Input:  s = ["11"]
Output: 0
```

Both shifts of 11 are 11, so nothing has to be erased.
**Example 3**

```
Input:  s = ["121"]
Output: 1
```

121 is not good (left shift 211, right shift 112). Erasing the 2 leaves 11, which is good, so the answer is 1.

## Constraints

- `1 <= t <= 1000`
- `2 <= |s| <= 2 * 10^5`
- `s consists of digits 0 to 9`
- `The total length of all strings does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Work out what shifting left and shifting right actually requires: even-length good strings alternate between two digits, odd-length good strings must be entirely one repeated digit.

</details>

<details><summary>Hint 2</summary>

There are only 100 possible ordered pairs of digits, including a digit paired with itself, so trying every pair is practical.

</details>

<details><summary>Hint 3</summary>

For each pair, greedily scan the string once, and if the two digits differ, drop the last character when the result has odd length.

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
        string s;
        cin >> s;

        // Write your solution here.
        // Try every digit pair, greedily scan for the longest alternating match.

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
        int t = Integer.parseInt(sc.nextLine().trim());
        while (t-- > 0) {
            String s = sc.nextLine().trim();

            // Write your solution here.
            // Try every digit pair, greedily scan for the longest alternating match.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        s = input().strip()

        # Write your solution here.
        # Try every digit pair, greedily scan for the longest alternating match.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const s = lines[idx++].trim();

  // Write your solution here.
  // Try every digit pair, greedily scan for the longest alternating match.
}

```

## Sample test cases

**Test 1**

Input:

```
3
95831
100120013
252525252525
```

Expected output:

```
3
5
0
```

