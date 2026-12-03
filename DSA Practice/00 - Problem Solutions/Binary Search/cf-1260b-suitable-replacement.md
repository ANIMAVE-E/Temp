# Suitable Replacement

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: binary-search, greedy, implementation · Category: Binary Search

> Replace every question mark in a string to maximize the number of non-overlapping copies of a target string achievable through free rearrangement, using binary search over the achievable count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1260b-suitable-replacement  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1260b-suitable-replacement

## Problem Statement

You are given a string s of lowercase letters that may also contain question mark characters, and a string t of lowercase letters. The suitability of s is defined as follows, any two letters of s may be swapped any number of times, and among every string reachable this way, we look at the one with the largest number of non-overlapping occurrences of t, and that count is the suitability. Replace every question mark in s with a lowercase letter so that the suitability of the resulting string is as large as possible, and print one such string.

![Since letters of s can be freely rearranged, only the count of each letter in s actually matters for suitability.](../images/cf-1260b-suitable-replacement/1786229299043-642057490.png)

*Since letters of s can be freely rearranged, only the count of each letter in s actually matters for suitability.*

| Field | Detail |
|---|---|
| Problem Summary | Replace every question mark in s with a letter to maximize the number of non-overlapping copies of t achievable by freely rearranging s. |
| Input | Two strings, s, which may contain question marks, and t, made only of lowercase letters. |
| Output | String s with every question mark replaced, achieving the maximum possible suitability. |
| Constraints | Both s and t have length up to 1000000. |
| Requirements | Only the question mark characters may be changed, every other character of s stays exactly where it is. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Binary search on the answer combined with greedy letter-count allocation. |
| Difficulty | Intermediate |
| Tags | Binary Search, Greedy, Implementation |
| Interview Focus | Recognizing that since letters can be freely rearranged, suitability depends only on letter counts, turning a string problem into a counting problem. |

---

## Understand the Problem

Because any two letters of s can be swapped as many times as needed, the actual order of the letters in s never affects how many copies of t can be formed, only how many of each letter exist in total. Forming one copy of t consumes exactly as many of each letter as t itself contains, so the number of copies obtainable from a fixed letter count is limited by whichever letter runs out first, relative to how much of it t needs per copy.

> **A Simple Way to Picture This**
> 
> Picture a recipe, string t, that calls for a specific number of each ingredient. String s is your pantry of ingredients, some of which are still unlabeled jars, the question marks. You get to decide what to put in those unlabeled jars, and you want to stock the pantry so you can cook as many full copies of the recipe as possible, limited by whichever ingredient runs out first.

---

## Understand with Examples

### Example: s = ?aa?, t = ab

String t needs one a and one b per copy. String s currently has two a letters fixed and two question marks free to choose. Filling the question marks with one b and one a gives four letters total, two a and two b, which is exactly enough for two full copies of ab, since each copy needs one of each. This matches the maximum suitability of 2, achieved for example by the string baab.

![Filling the question marks to balance the letter counts needed by t maximizes the number of full copies achievable.](../images/cf-1260b-suitable-replacement/1786229301234-264570626.png)

*Filling the question marks to balance the letter counts needed by t maximizes the number of full copies achievable.*

### Example: s = abcd, t = abacaba

String t needs four a letters, two b letters, and one c letter to form a single copy, but string s has no question marks to add more letters, and already falls far short of even one full copy's worth of a letters. Since nothing can be changed, the suitability stays at 0, matching the expected answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since s can be freely rearranged, the maximum number of copies of t achievable from a fixed letter count is the smallest value, across every letter that t actually uses, of the count of that letter in s divided by how many of it t needs per copy, rounded down.  
>   
> Observation 2: increasing the number of copies we want to guarantee only ever increases how many of each needed letter must be present, so checking whether a target number of copies is achievable becomes easier to reason about as that target grows, in the sense that the required extra letters only ever grow too.  
>   
> Observation 3: this suggests searching over the target number of copies directly, checking for each candidate whether the question marks can supply enough of the missing letters to reach it.  
>   
> Observation 4: for a candidate target K, the number of extra letters needed for each letter c is the amount by which K times how much t needs of c exceeds how much s already has of c, and if the sum of these shortfalls across all needed letters fits within the available question marks, K is achievable.

![For a candidate target number of copies, summing the shortfall in every needed letter tells us whether enough question marks are available.](../images/cf-1260b-suitable-replacement/1786229302984-431822044.png)

*For a candidate target number of copies, summing the shortfall in every needed letter tells us whether enough question marks are available.*

This turns the whole problem into searching for the largest achievable target number of copies, checking feasibility with a direct sum of letter shortfalls, then filling in the question marks to actually satisfy that many copies, with any leftover question marks filled arbitrarily.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible way of filling in the question marks with letters, compute the resulting suitability for each complete assignment, and keep the one achieving the highest suitability.

### Step by step algorithm

- Find every position in s holding a question mark.
- Try every possible combination of letters to fill those positions.
- For each complete assignment, count the letters in the resulting string and compute the suitability as the minimum, over letters used by t, of the letter count in s divided by the letter count in t.
- Keep track of the assignment achieving the highest suitability found.

![Trying every possible way to fill in the question marks eventually finds the best assignment, but at overwhelming cost.](../images/cf-1260b-suitable-replacement/1786229304609-159247285.png)

*Trying every possible way to fill in the question marks eventually finds the best assignment, but at overwhelming cost.*

**python**

```python
from itertools import product
from collections import Counter


def suitability(s, t):
    cnt = Counter(s)
    req = Counter(t)
    best = None
    for c, r in req.items():
        v = cnt.get(c, 0) // r
        if best is None or v < best:
            best = v
    return best if best is not None else 0


def brute_force(s, t, alphabet="abcdefghijklmnopqrstuvwxyz"):
    positions = [i for i, c in enumerate(s) if c == "?"]
    best_val = -1
    best_str = s
    for combo in product(alphabet, repeat=len(positions)):
        candidate = list(s)
        for pos, ch in zip(positions, combo):
            candidate[pos] = ch
        candidate = "".join(candidate)
        val = suitability(candidate, t)
        if val > best_val:
            best_val = val
            best_str = candidate
    return best_str
```

**java**

```java
static String bruteForce(String s, String t) {
    // Try every possible letter for every question mark position, compute suitability for each,
    // and keep the assignment achieving the highest suitability.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return s;
}
```

**cpp**

```cpp
string bruteForce(string s, string t) {
    // Try every possible letter for every question mark position, compute suitability for each,
    // and keep the assignment achieving the highest suitability.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return s;
}
```

### Why the code is written this way

- Every question mark position is tried against every possible letter, covering every conceivable final string.
- Suitability is computed fresh for each candidate using the letter-count based formula.
- The best assignment found across every combination is kept as the final answer.

---

## Analyze the Brute Force

This method is correct, since it tries every possible way of filling in the question marks. But the number of combinations grows as 26 raised to the number of question marks, and both strings can be up to a million characters long, making this approach entirely impossible beyond a tiny number of question marks.

> **Time and Space Complexity**
> 
> Time: O(26 raised to the number of question marks), completely infeasible for large inputs.  
> Space: O(length of s) per candidate string.

The brute force wastes enormous effort trying letter assignments that have nothing to do with what t actually needs. Recognizing that only letters used by t ever matter, and that the answer only depends on counts, removes almost the entire search space.

---

## Optimize the Solution

Binary search on the target number of copies K. For each candidate K, check whether the question marks can cover the shortfall in every letter that t needs, then use the largest feasible K to decide exactly how many question marks to assign to each needed letter.

- Count how many of each letter t requires per copy, and how many of each letter s already has, ignoring question marks.
- Binary search over the target number of copies K, from 0 up to a safe upper bound based on the length of s.
- For a candidate K, sum the shortfall for every letter that t needs, meaning how much more of that letter is required beyond what s already has, and check if this total fits within the number of available question marks.
- Once the largest feasible K is found, assign question marks to cover each needed letter's shortfall for that K, and fill any remaining question marks with any letter at all.

---

## Optimized Solution

### Dry run for s = ?aa?, t = ab

String t needs one a and one b per copy, and s already has two a letters and zero b letters, with two question marks available. Trying a target of K equal to 2, the shortfall for a is 2 times 1 minus 2, which is 0, and the shortfall for b is 2 times 1 minus 0, which is 2. The total shortfall is 2, exactly matching the 2 available question marks, so K equal to 2 is feasible. Trying K equal to 3 would need a shortfall total of 1 for a plus 3 for b, which is 4, exceeding the 2 available question marks, so 2 is the largest feasible target. Filling the question marks with two b letters gives a string with two a and two b letters, achieving suitability 2, matching the expected answer.

### Why This Works

Since suitability only depends on letter counts, and the shortfall needed to reach a target K only ever grows as K grows, checking feasibility for a candidate K with a direct sum comparison is both correct and efficient, and this monotonic growth is exactly what makes binary search valid here. Once the best K is found, assigning question marks exactly to cover the needed shortfalls guarantees that many full copies are achievable, and any question marks left over cannot reduce the suitability already secured, since suitability only counts letters actually needed by t.

![Binary searching for the largest feasible target number of copies, then assigning question marks to cover the shortfall, builds the optimal string directly.](../images/cf-1260b-suitable-replacement/1786229306728-695185330.png)

*Binary searching for the largest feasible target number of copies, then assigning question marks to cover the shortfall, builds the optimal string directly.*

### Code walkthrough

**python**

```python
def solve(s, t):
    from collections import Counter

    req_t = Counter(t)
    cnt_s = Counter(c for c in s if c != "?")
    q = s.count("?")
    letters = [c for c in req_t if req_t[c] > 0]

    def feasible(K):
        need = 0
        for c in letters:
            need += max(0, req_t[c] * K - cnt_s.get(c, 0))
            if need > q:
                return False
        return True

    lo, hi, best = 0, len(s) + 1, 0
    while lo <= hi:
        mid = (lo + hi) // 2
        if feasible(mid):
            best = mid
            lo = mid + 1
        else:
            hi = mid - 1

    assign = []
    remaining_q = q
    for c in letters:
        deficit = max(0, req_t[c] * best - cnt_s.get(c, 0))
        assign.extend([c] * deficit)
        remaining_q -= deficit
    assign.extend(["a"] * remaining_q)

    result = []
    idx = 0
    for ch in s:
        if ch == "?":
            result.append(assign[idx])
            idx += 1
        else:
            result.append(ch)
    return "".join(result)
```

**java**

```java
static String solve(String s, String t) {
    int[] reqT = new int[26];
    List<Integer> letterOrder = new ArrayList<>();
    boolean[] seen = new boolean[26];
    for (char c : t.toCharArray()) {
        reqT[c - 'a']++;
        if (!seen[c - 'a']) { seen[c - 'a'] = true; letterOrder.add(c - 'a'); }
    }
    int[] cntS = new int[26];
    int q = 0;
    for (char c : s.toCharArray()) {
        if (c == '?') q++;
        else cntS[c - 'a']++;
    }

    int lo = 0, hi = s.length() + 1, best = 0;
    while (lo <= hi) {
        int mid = lo + (hi - lo) / 2;
        long need = 0;
        boolean ok = true;
        for (int c : letterOrder) {
            need += Math.max(0, (long) reqT[c] * mid - cntS[c]);
            if (need > q) { ok = false; break; }
        }
        if (ok) { best = mid; lo = mid + 1; } else hi = mid - 1;
    }

    List<Character> assign = new ArrayList<>();
    int remainingQ = q;
    for (int c : letterOrder) {
        int deficit = Math.max(0, reqT[c] * best - cntS[c]);
        for (int i = 0; i < deficit; i++) assign.add((char) ('a' + c));
        remainingQ -= deficit;
    }
    for (int i = 0; i < remainingQ; i++) assign.add('a');

    StringBuilder sb = new StringBuilder();
    int idx = 0;
    for (char c : s.toCharArray()) {
        sb.append(c == '?' ? assign.get(idx++) : c);
    }
    return sb.toString();
}
```

**cpp**

```cpp
string solve(string s, string t) {
    int reqT[26] = {0}, cntS[26] = {0};
    vector<int> letterOrder;
    bool seen[26] = {false};
    for (char c : t) {
        reqT[c - 'a']++;
        if (!seen[c - 'a']) { seen[c - 'a'] = true; letterOrder.push_back(c - 'a'); }
    }
    int q = 0;
    for (char c : s) {
        if (c == '?') q++;
        else cntS[c - 'a']++;
    }

    int lo = 0, hi = s.size() + 1, best = 0;
    while (lo <= hi) {
        int mid = lo + (hi - lo) / 2;
        long long need = 0;
        bool ok = true;
        for (int c : letterOrder) {
            need += max(0LL, (long long)reqT[c] * mid - cntS[c]);
            if (need > q) { ok = false; break; }
        }
        if (ok) { best = mid; lo = mid + 1; } else hi = mid - 1;
    }

    string assign;
    int remainingQ = q;
    for (int c : letterOrder) {
        int deficit = max(0, reqT[c] * best - cntS[c]);
        assign.append(deficit, (char)('a' + c));
        remainingQ -= deficit;
    }
    assign.append(remainingQ, 'a');

    string result = s;
    int idx = 0;
    for (char &c : result) {
        if (c == '?') c = assign[idx++];
    }
    return result;
}
```

---

## Further Optimization (If Possible)

Each feasibility check inside the binary search only scans the 26 letters, so the entire search runs in time proportional to the length of s plus a small constant factor for the logarithm of the search range. Since every letter of both strings must be read at least once, this is already about as fast as the problem allows.

> **Why There Is Only One Real Rule Here**
> 
> Once the best K and its exact letter shortfalls are known, filling in the question marks is a single direct pass. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every assignment) | O(26 raised to the number of question marks) | O(length of s) | Correct only for a handful of question marks, hopelessly slow otherwise. |
| Optimized (binary search plus greedy allocation) | O(length of s plus t, times log of length of s) | O(1) extra beyond letter counts | The expected answer, a direct search with constant-size feasibility checks. |

---

## Key Takeaways

The core idea is that free rearrangement reduces suitability to a pure letter-counting question, and binary searching on the target number of copies, backed by a simple shortfall sum, finds the best achievable count efficiently.

### Common Mistakes

- Trying to preserve or reason about the actual order of letters in s, when only their counts ever matter for suitability.
- Forgetting that letters t does not use at all are irrelevant to the shortfall calculation.
- Not assigning leftover question marks at all, leaving some positions unfilled in the final output.
- Using a search range for K that is too small, cutting off a genuinely achievable higher target.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No question marks in s | The answer is simply s itself, unchanged. |
| s made entirely of question marks | Fill greedily to maximize copies of t, using every available mark. |
| t longer than s could ever support | The best achievable target is 0, and any letters can fill the question marks. |
| t using every letter of the alphabet | The shortfall sum must account for all 26 letters during each feasibility check. |

### Interview Tips

This problem rewards recognizing that a seemingly order-sensitive string problem is actually a disguised counting problem once free rearrangement is allowed. Explaining why the shortfall needed to reach a target grows monotonically with that target, and why that justifies binary search, demonstrates a clear understanding of the underlying structure rather than just applying a memorized pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if swaps were not allowed, think about how the problem would become a genuine substring matching question instead of a counting one.  
>   
> If they say can you also minimize the number of distinct letters used to fill the question marks, think about how the greedy shortfall assignment could be adjusted to prefer fewer distinct letters.  
>   
> If they say what if multiple target strings needed to be supported at once, think about how the shortfall calculation would need to account for the combined requirements of all of them.

### Interview Follow up Questions

- How would you adapt this if some specific positions could not be assigned certain letters?
- What changes if occurrences of t were allowed to overlap instead of being non-overlapping?
- Can you extend this approach to maximize suitability against two different target strings simultaneously?
- How would you solve this if swaps were restricted to only adjacent positions instead of any two positions?

### Pattern Connections

- Binary search on the answer problems, where feasibility only gets harder as the target grows.
- Letter frequency counting problems, where free rearrangement reduces a string question to a counting question.
- Greedy resource allocation problems, where a fixed pool of flexible resources is distributed to cover the largest possible target.

> **Complexity Summary**
> 
> The optimized method runs in O(length of s plus t, times log of length of s) time, using O(1) extra space beyond fixed-size letter counts.

---

## Final Summary

- Pattern: binary search on the answer combined with greedy letter-count allocation.
- Core Idea: free rearrangement means suitability only depends on letter counts, so binary searching on the target number of copies and checking feasibility with a shortfall sum finds the best achievable count.
- Time: O(length of s plus t, times log of length of s) for the optimized method. O(26 raised to the number of question marks) for the brute force.
- Space: O(1) extra beyond fixed-size letter counts for the optimized method.
- Most Important Observation: the shortfall in needed letters only ever grows as the target number of copies grows, making binary search valid.
- Interview Difficulty: medium, a clean example of reducing an order-sensitive problem to a pure counting problem before optimizing.
- One line memory trick: only letter counts matter, so binary search the target and cover the shortfall.

---

# Practice in the code editor

## Problem

You are given two strings s and t consisting of lowercase Latin letters. The string s may also contain question marks '?'.

The suitability of a string s is defined as follows. You may swap any two letters of s, as many times as you like, so s can be rearranged into any permutation of its letters. Among all strings obtainable this way, take the one with the largest number of non-overlapping occurrences of t. The suitability of s is this number of occurrences.

Replace every '?' in s with a lowercase Latin letter so that the suitability of the resulting string is as large as possible, and print the resulting string.

Since the letters can be rearranged freely, only the letter counts matter: s can hold k copies of t when, for every letter c, the number of c in the final s is at least k times the number of c in t.

On Codeforces any optimal string is accepted; here one specific string is expected. Let k be the maximum suitability. For each distinct letter c of t, taken in the order of its first appearance in t, the question marks must supply max(0, k * cnt_t(c) - cnt_s(c)) extra copies of c, where cnt_t(c) is the number of c in t and cnt_s(c) is the number of c already in s. Write these extra letters into the question marks from left to right: first all copies needed for the first letter of t, then all copies for the next new letter, and so on. Every question mark that is still unfilled after that becomes 'a'. Letters of s that are not '?' stay where they are.

Input format: the first line contains the string s and the second line contains the string t.

Output format: print the string s with every '?' replaced as described above.

## Examples

**Example 1**

```
Input:  s = "?aa?", t = "ab"
Output: baab
```

s already has two 'a' letters and two question marks. Filling both with 'b' gives letters a, a, b, b, which can be rearranged into "abab" with two occurrences of "ab". Three occurrences would need six letters, so k = 2 and the needed extra letters are b, b. They go into positions 1 and 4, giving "baab".
**Example 2**

```
Input:  s = "??b?", t = "za"
Output: zaba
```

There are three question marks and no 'z' or 'a' in s, so at most one copy of "za" fits (two copies would need four letters). k = 1, so one extra 'z' and one extra 'a' are needed, in the order of t: the first two question marks become 'z' and 'a'. The last question mark is left over and becomes 'a', giving "zaba".
**Example 3**

```
Input:  s = "abcd", t = "abacaba"
Output: abcd
```

There are no question marks, so s is printed unchanged.

## Constraints

- `1 <= |s| <= 10^6`
- `1 <= |t| <= 10^6`
- `s consists of lowercase Latin letters and question marks`
- `t consists of lowercase Latin letters`

## Hints

<details><summary>Hint 1</summary>

Since letters of s can be freely rearranged, suitability depends only on how many of each letter s contains, not their order.

</details>

<details><summary>Hint 2</summary>

Binary search on the target number of copies K, checking feasibility by summing how many more of each needed letter must be added.

</details>

<details><summary>Hint 3</summary>

Once the best K is found, assign question marks to cover each letter's shortfall, and fill any leftover marks with any letter.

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
    // Binary search the target copy count K, then fill '?' to cover the shortfall.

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
        // Binary search the target copy count K, then fill '?' to cover the shortfall.
    }
}

```

**python**

```python
def main():
    s = input().strip()
    t = input().strip()

    # Write your solution here.
    # Binary search the target copy count K, then fill '?' to cover the shortfall.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = lines[0].trim();
const t = lines[1].trim();

// Write your solution here.
// Binary search the target copy count K, then fill '?' to cover the shortfall.

```

## Sample test cases

**Test 1**

Input:

```
?aa?
ab
```

Expected output:

```
baab
```
**Test 2**

Input:

```
abcd
abacaba
```

Expected output:

```
abcd
```

