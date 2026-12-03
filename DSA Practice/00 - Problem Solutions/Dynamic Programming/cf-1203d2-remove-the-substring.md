# Remove the Substring (hard version)

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: two-pointers, dynamic-programming, strings · Category: Dynamic Programming

> Find the maximum length contiguous substring removable from s while keeping t a valid subsequence, using 2 pointer prefix and suffix matching to find the largest removable gap.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1203d2-remove-the-substring  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1203d2-remove-the-substring

## Problem Statement

Given a string s and a string t, where t is guaranteed to be a subsequence of s, find the maximum possible length of a single contiguous substring that can be removed from s such that t still remains a subsequence of whatever remains.

![Splitting t into a matched prefix taken from the earliest possible part of s and a matched suffix taken from the latest possible part of s reveals the largest possible gap that can be safely removed in between.](../images/cf-1203d2-remove-the-substring/1786309435668-225378762.png)

*Splitting t into a matched prefix taken from the earliest possible part of s and a matched suffix taken from the latest possible part of s reveals the largest possible gap that can be safely removed in between.*

| Field | Detail |
|---|---|
| Problem Summary | Find the maximum length contiguous substring removable from s while keeping t as a valid subsequence of the remaining string. |
| Input | String s, followed by string t, guaranteed to already be a subsequence of s. |
| Output | A single integer, the maximum removable substring length. |
| Constraints | Both strings up to 200000 characters, consisting only of lowercase letters. |
| Requirements | The removed portion must be contiguous, and t must remain a valid subsequence of s after the removal. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | 2 pointer prefix and suffix matching, precomputing the earliest position in s needed to match every possible prefix of t, and the latest position needed to match every possible suffix of t. |
| Difficulty | Advanced |
| Tags | Two Pointers, Dynamic Programming, Strings |
| Interview Focus | Recognizing that any valid removal corresponds to splitting t into a prefix matched as early as possible in s and a suffix matched as late as possible in s, and that precomputing both matching boundaries for every possible split point directly reveals the maximum removable gap. |

---

## Understand the Problem

Any valid substring removal from s can be described by choosing some split point within t, where the first portion of t is matched using the earliest possible characters at the start of s, and the remaining portion of t is matched using the latest possible characters at the end of s, leaving a contiguous unused gap in the middle that can be safely removed. Precomputing, for every possible split point, both the earliest position in s where the prefix of t up to that point can be fully matched, and the latest position in s where the suffix of t from that point onward can be fully matched, directly reveals the size of this removable gap for every possible split, and taking the maximum across all splits gives the true answer.

> **A Simple Way to Picture This**
> 
> Picture reading a required checklist while scanning through a long log, checking off items as early as possible from the very start, and separately checking off the same list as late as possible from the very end. Comparing these 2 scanning results at every possible dividing point in the checklist reveals exactly how large a stretch of the log can be skipped entirely while still completing every check.

---

## Understand with Examples

### Example: s equals bbaba, t equals bb

Matching t greedily from the start of s finds both required b characters at positions 1 and 2, meaning the first 2 characters of s already fully satisfy t, leaving positions 3 through 5 entirely free to remove, a length of 3. Matching t greedily from the end of s instead finds a b character much later, but comparing every possible split point between these 2 matching strategies reveals that fully matching t from the start and removing everything after it produces the largest possible gap, giving a final answer of exactly 3, matching the expected output.

![Matching the entire requirement as early as possible from the start leaves everything remaining in the string free to be removed.](../images/cf-1203d2-remove-the-substring/1786309437621-818467541.png)

*Matching the entire requirement as early as possible from the start leaves everything remaining in the string free to be removed.*

### Example: s equals abcde, t equals abcde

Since t is identical to s itself, every single character of s is required to satisfy t as a subsequence, leaving no room to remove any substring at all without breaking the requirement. Checking every possible split point confirms that no valid gap can ever be found, correctly giving a final answer of exactly 0, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: any valid removal corresponds exactly to splitting the requirement t into a prefix satisfied by an early part of s and a suffix satisfied by a late part of s, with everything strictly between these 2 matched portions being safely removable.  
>   
> Observation 2: greedily matching t from the very beginning of s, character by character, finds the earliest possible position needed to satisfy any given prefix of t.  
>   
> Observation 3: symmetrically, greedily matching t from the very end of s, character by character in reverse, finds the latest possible position needed to satisfy any given suffix of t.  
>   
> Observation 4: checking every possible split point between these 2 precomputed matching boundaries, and taking the largest resulting gap found, directly gives the true maximum removable substring length.

![Precomputing the earliest prefix match boundary and the latest suffix match boundary, then checking every split point, directly reveals the maximum removable gap.](../images/cf-1203d2-remove-the-substring/1786309439368-414455940.png)

*Precomputing the earliest prefix match boundary and the latest suffix match boundary, then checking every split point, directly reveals the maximum removable gap.*

This turns the whole problem into 2 separate greedy 2 pointer sweeps, 1 matching from the start and 1 matching from the end, followed by a simple comparison across every possible split point.

---

## Brute Force Solution

A more roundabout way to solve this is to directly try removing every possible contiguous substring from s, checking after each removal whether t still remains a valid subsequence of whatever is left, and tracking the largest removal length that still succeeds.

### Step by step algorithm

- For every possible starting position of a substring to remove, and every possible ending position from there, construct the resulting string with that substring removed.
- Check whether t is still a valid subsequence of this resulting string.
- If it is, record the length of the substring that was removed.
- Track the largest recorded removal length found across every possible starting and ending position combination.

![Directly trying every possible substring removal and rechecking the subsequence property works correctly but repeats an enormous amount of overlapping verification work.](../images/cf-1203d2-remove-the-substring/1786309440956-917400949.png)

*Directly trying every possible substring removal and rechecking the subsequence property works correctly but repeats an enormous amount of overlapping verification work.*

**python**

```python
def brute_force(s, t):
    n = len(s)
    best = 0

    def is_subsequence(sub, target):
        it = iter(sub)
        return all(ch in it for ch in target)

    for l in range(n):
        for r in range(l, n):
            remaining = s[:l] + s[r + 1:]
            if is_subsequence(remaining, t):
                best = max(best, r - l + 1)
    return best
```

**java**

```java
static int bruteForce(String s, String t) {
    // Try every possible substring removal, rechecking the
    // subsequence property for each resulting string.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(string s, string t) {
    // Try every possible substring removal, rechecking the
    // subsequence property for each resulting string.
    // Omitted here for brevity, mirrors the direct approach above.
    return 0;
}
```

### Why the code is written this way

- Every possible pair of starting and ending positions for the removed substring is directly tried.
- For each candidate removal, the resulting string is freshly checked for whether t is still a valid subsequence of it.
- The largest removal length found among every successful candidate becomes the final answer.

---

## Analyze the Brute Force

This method is correct but far too slow, since trying every possible substring removal and rechecking the subsequence property from scratch for each one costs time proportional to the cube of the string length in the worst case, completely infeasible for strings approaching this problem's largest allowed length.

> **Time and Space Complexity**
> 
> Time: O(n cubed) in the worst case, entirely impractical at this problem's scale.  
> Space: O(n) for constructing each candidate resulting string.

The repeated reconstruction and rechecking for every possible removal is the clear bottleneck, and recognizing that the problem reduces cleanly to matching a prefix from the start and a suffix from the end avoids this massive repeated work entirely.

---

## Optimize the Solution

Precompute the earliest position in s needed to match every possible prefix of t, and separately the latest position in s needed to match every possible suffix of t, then compare these 2 precomputed boundaries across every possible split point.

- Scan through s from the beginning, greedily matching characters of t in order, recording the earliest position in s where each prefix length of t becomes fully matched.
- Separately scan through s from the end, greedily matching characters of t in reverse order, recording the latest position in s where each suffix length of t becomes fully matched.
- For every possible split point dividing t into a prefix and a suffix, compute the gap between the corresponding prefix matching boundary and suffix matching boundary.
- Take the maximum gap found across every possible split point as the final answer.

---

## Optimized Solution

### Dry run for s equals baaba, t equals ab

Matching t from the start of s greedily finds the character a at position 1 and the character b at position 2, meaning the first 2 characters of t become fully matched using the first 3 characters of s. Matching t from the end of s greedily finds the character b at position 4 and the character a at position 3, meaning the entire t can also be matched using just the final 2 characters of s. Comparing every possible split point between these 2 matching strategies reveals that matching only the character a from the start and the character b from the end leaves the largest possible gap in between, giving a final answer of exactly 2, matching the expected output.

### Why This Works

Since any valid removal must leave t as a complete, correctly ordered subsequence of whatever remains, splitting t at every possible point and independently matching the prefix as early as possible and the suffix as late as possible correctly explores every meaningful way a removal could be structured. Taking the maximum gap found across every split point guarantees the true optimal removal is found, since any actual valid removal corresponds exactly to 1 of these considered splits.

![Independently matching the prefix as early as possible and the suffix as late as possible, then comparing every split point, correctly finds the true maximum removable gap.](../images/cf-1203d2-remove-the-substring/1786309442432-523422138.png)

*Independently matching the prefix as early as possible and the suffix as late as possible, then comparing every split point, correctly finds the true maximum removable gap.*

### Code walkthrough

**python**

```python
def solve(s, t):
    n, m = len(s), len(t)
    prefix_end = [0] * (m + 1)
    j = 0
    for i in range(n):
        if j < m and s[i] == t[j]:
            j += 1
            prefix_end[j] = i + 1

    suffix_start = [0] * (m + 1)
    suffix_start[m] = n
    j = m
    for i in range(n - 1, -1, -1):
        if j > 0 and s[i] == t[j - 1]:
            j -= 1
            suffix_start[j] = i

    best = 0
    for i in range(m + 1):
        best = max(best, suffix_start[i] - prefix_end[i])
    return best
```

**java**

```java
static int solve(String s, String t) {
    // Precompute the earliest prefix match boundary and the latest
    // suffix match boundary, then compare every split point.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
int solve(string s, string t) {
    // Precompute the earliest prefix match boundary and the latest
    // suffix match boundary, then compare every split point.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since both the prefix matching sweep and the suffix matching sweep each only require a single linear pass through s, and comparing every split point afterward only requires a single linear pass through t, this approach already runs in time directly proportional to the combined length of both strings, matching the theoretical lower bound since every character must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once both the prefix and suffix matching boundaries are correctly precomputed, comparing them across every split point is already the simplest possible way to find the true maximum removable gap.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every substring removal directly) | O(n cubed) | O(n) | Correct but entirely infeasible at this problem's scale. |
| Optimized (2 pointer prefix and suffix matching) | O(n plus m) | O(m) | The expected answer, cleanly demonstrating a 2 pointer precomputation technique. |

---

## Key Takeaways

The core idea is that any valid removal corresponds to splitting the requirement into a prefix matched as early as possible and a suffix matched as late as possible, and precomputing both matching boundaries with 2 separate linear sweeps directly reveals the true maximum removable gap across every possible split point.

### Common Mistakes

- Attempting to directly verify every possible substring removal, which becomes far too slow at this problem's scale.
- Forgetting to include the split points at the very beginning or the very end of t, where either the prefix or the suffix portion is entirely empty.
- Mixing up the direction of the greedy matching sweeps, forgetting that the prefix sweep must scan forward while the suffix sweep must scan backward.
- Not correctly handling the boundary values at the empty prefix or empty suffix case, which represent removing from the very start or very end of s respectively.

### Edge Cases

| Case | Detail |
|---|---|
| t equal to s itself | No valid removal exists at all, correctly giving an answer of exactly 0. |
| t consisting of just a single character | The maximum removable gap simply depends on how early or late that single character can be matched within s. |
| Multiple occurrences of the same character allowing flexible matching positions | The greedy earliest and latest matching strategies correctly find the true extremes among these choices. |
| The removable substring located at the very beginning or very end of s | Correctly handled by the split points representing an empty prefix or an empty suffix respectively. |

### Interview Tips

This problem rewards recognizing that a seemingly complex substring removal question reduces cleanly to comparing 2 independently computed greedy matching boundaries, one scanning forward and one scanning backward. Clearly explaining why checking every possible split point between these 2 precomputed boundaries is both necessary and sufficient demonstrates a solid grasp of this 2 pointer technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if multiple substrings could be removed instead of just 1 contiguous one, think about how the problem would then reduce to counting characters no longer needed anywhere in between, without needing contiguous matching boundaries at all.  
>   
> If they say can you also report the exact removed substring's boundaries, not just its length, think about tracking the specific split point that achieved the maximum gap during the comparison pass.  
>   
> If they say what if t were not guaranteed to already be a subsequence of s, think about how an initial validity check would be needed before attempting this removal optimization at all.

### Interview Follow up Questions

- How would you also report the exact starting and ending positions of the optimal removed substring, not just its length?
- What if multiple separate substrings could be removed instead of just 1 single contiguous one?
- Can you explain why checking every possible split point between the prefix and suffix matching boundaries is both necessary and sufficient?
- How would this problem change if t were not already guaranteed to be a subsequence of s?

### Pattern Connections

- 2 pointer prefix and suffix precomputation, a recurring technique whenever a problem naturally splits into an early matching phase and a late matching phase.
- Subsequence matching problems generally, where greedy left to right or right to left scanning efficiently determines matching feasibility.
- Maximum gap problems, where precomputing 2 complementary boundaries and comparing them across every possible split point efficiently finds the largest removable or skippable region.

> **Complexity Summary**
> 
> The optimized method runs in O(n plus m) time for both matching sweeps combined, using O(m) space for the precomputed boundary arrays.

---

## Final Summary

- Pattern: 2 pointer prefix and suffix matching, precomputing earliest and latest matching boundaries for every possible split of t.
- Core Idea: any valid removal corresponds to a split of t into a prefix matched as early as possible and a suffix matched as late as possible.
- Time: O(n plus m) for the optimized method, compared to O(n cubed) for the brute force.
- Space: O(m) for the optimized method.
- Most Important Observation: comparing every possible split point between the 2 precomputed boundaries always finds the true maximum removable gap.
- Interview Difficulty: advanced, requiring the specific insight of combining 2 complementary greedy matching sweeps.
- One line memory trick: match t as early as possible from the start, as late as possible from the end, compare every split point.

---

# Practice in the code editor

## Problem

The only difference between the easy and the hard versions is the length of the strings.

You are given a string s and a string t, both consisting only of lowercase Latin letters. It is guaranteed that t is a subsequence of s, that is, t can be obtained from s by removing some (possibly zero) characters, not necessarily contiguous, without changing the order of the remaining characters.

You want to remove some substring (a contiguous part) from s of the maximum possible length such that after removing it, t is still a subsequence of the remaining string. If you remove the substring s[l..r], the string becomes s_1 s_2 ... s_{l-1} s_{r+1} ... s_{|s|}.

Find the maximum possible length of the substring you can remove so that t is still a subsequence of s. Removing nothing (length 0) is always allowed.

Input format: The first line contains the string s. The second line contains the string t.

Output format: Print a single integer, the maximum length of a substring that can be removed.

## Examples

**Example 1**

```
Input:  s = "bbaba", t = "bb"
Output: 3
```

Remove the substring "aba" (positions 3 to 5). The remaining string is "bb", which still contains t. Removing 4 characters would leave a single letter, which cannot contain "bb".
**Example 2**

```
Input:  s = "abcde", t = "abcde"
Output: 0
```

t equals s, so every character is needed and nothing can be removed.

## Constraints

- `1 <= |s| <= 2 * 10^5`
- `1 <= |t| <= 2 * 10^5`
- `s and t consist of lowercase Latin letters`
- `t is a subsequence of s`

## Hints

<details><summary>Hint 1</summary>

Any valid removal splits t into a prefix matched early and a suffix matched late.

</details>

<details><summary>Hint 2</summary>

Precompute the earliest position matching each prefix of t (scan forward).

</details>

<details><summary>Hint 3</summary>

Precompute the latest position matching each suffix of t (scan backward), then compare every split.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s, t;
    cin >> s >> t;

    // Write your solution here.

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
        String t = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    s = input().strip()
    t = input().strip()

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = lines[0];
const t = lines[1];

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
bbaba
bb
```

Expected output:

```
3
```
**Test 2**

Input:

```
abcde
abcde
```

Expected output:

```
0
```

