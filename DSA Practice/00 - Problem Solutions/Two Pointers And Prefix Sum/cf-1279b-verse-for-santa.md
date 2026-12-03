# Verse For Santa

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: prefix-sum, greedy, two-pointers · Category: Two Pointers And Prefix Sum

> Choose at most 1 part to skip while reciting a verse in strict order, to maximize how many parts finish within a fixed time budget, using prefix sums and a single greedy exchange.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1279b-verse-for-santa  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1279b-verse-for-santa

## Problem Statement

Vasya wants to recite a verse made of n parts, in order, to Santa. Reciting part i takes a_i seconds. Santa will listen for at most s seconds in total, and a part only earns a present if Vasya finishes reciting it completely within the remaining time, otherwise Vasya stops there and any partially recited part earns nothing. Vasya may choose to skip at most 1 part entirely, never reciting it, in order to maximize the total number of presents earned. Determine which single part to skip, or output 0 if skipping does not help.

![Vasya recites parts strictly in order within a fixed time budget s, and may skip at most 1 part entirely to maximize how many parts he finishes reciting.](../images/cf-1279b-verse-for-santa/1786443383602-745788011.png)

*Vasya recites parts strictly in order within a fixed time budget s, and may skip at most 1 part entirely to maximize how many parts he finishes reciting.*

| Field | Detail |
|---|---|
| Problem Summary | Choose at most 1 part to skip while reciting a verse in order, to maximize how many parts finish within a fixed time budget. |
| Input | The number of parts n, the time budget s, and the n part durations. |
| Output | The 1-indexed part to skip, or 0 if no skip is needed or helpful. |
| Constraints | 1 <= n <= 10^5, 1 <= s <= 10^9, 1 <= a_i <= 10^9, sum of n across all test cases stays bounded. |
| Requirements | Parts must be recited strictly in their given order, and at most 1 part may ever be skipped. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prefix sums combined with a single greedy exchange, recognizing that only the part immediately following the current best prefix can ever unlock an extra present, and that removing the largest value there is always the best possible exchange. |
| Difficulty | Beginner |
| Tags | Prefix Sum, Greedy, Two Pointers |
| Interview Focus | Recognizing that only a single, narrow extension beyond the baseline prefix ever matters, avoiding the need to test every possible skip choice individually. |

---

## Understand the Problem

Because parts must be recited strictly in order, the number of presents earned without skipping is simply the length of the longest prefix whose total duration stays within s seconds. Skipping a single part removes its duration entirely from consideration, but Vasya still recites every other part in the exact same relative order, so the question becomes exactly which single part, if removed, lets the remaining prefix reach 1 part further than before.

> **A Simple Way to Picture This**
> 
> Picture reciting parts left to right, watching the running total climb toward the time limit, and asking whether removing just 1 upcoming heavy part would let 1 more part squeeze in before running out of time.

---

## Understand with Examples

### Example: parts [3, 1, 4, 1, 5], budget 6 seconds

Without skipping, reciting 3 then 1 then 4 would already total 8 seconds, exceeding 6, so only the first 2 parts, totaling 4 seconds, fit within budget. Skipping the third part, the 4 second part, instead lets Vasya recite 3, 1, 1, totaling 5 seconds, then attempt the fifth part of 5 seconds, which would total 10 seconds and gets cut off, leaving exactly 3 presents earned, 1 more than without skipping.

![Skipping the heaviest part within reach of the time budget can let 1 additional part squeeze in afterward.](../images/cf-1279b-verse-for-santa/1786443385737-422492799.png)

*Skipping the heaviest part within reach of the time budget can let 1 additional part squeeze in afterward.*

### Example: parts [2, 4, 7, 13, 19], budget 25 seconds

Reciting 2, 4, 7, 13 totals 26 seconds, which already exceeds 25, so only the first 3 parts, totaling 13 seconds, fit. Checking whether skipping any of the first 4 parts could help reach 4 presents instead, even removing the single largest among them still leaves a total that exceeds the budget, so skipping does not help here, and the answer is 0.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: without skipping, the number of presents earned equals the length of the longest prefix whose total duration stays within s seconds, found using prefix sums.  
>   
> Observation 2: skipping any part beyond that prefix's immediate next part can never help, since the parts before it would already need to be recited in full regardless.  
>   
> Observation 3: to possibly earn 1 more present than the baseline, exactly 1 part among the baseline prefix plus its next 2 parts must be removed, so that the remaining parts of that slightly extended window fit within s seconds.  
>   
> Observation 4: removing the single largest part within that extended window always gives the best possible chance of fitting, since it reduces the total by the greatest amount.

![Only the largest part within the window just beyond the baseline prefix can ever unlock exactly 1 additional present through skipping.](../images/cf-1279b-verse-for-santa/1786443387432-286838715.png)

*Only the largest part within the window just beyond the baseline prefix can ever unlock exactly 1 additional present through skipping.*

This turns the problem into 1 prefix sum computation, followed by a single check of whether removing the largest nearby part unlocks 1 extra present.

---

## Brute Force Solution

A brute force approach might try skipping every single part 1 at a time, recomputing from scratch how many parts fit within the time budget for each choice, then picking whichever skip choice yields the highest present count.

### Step by step algorithm

- For each candidate part to skip, including the option of skipping nothing.
- Simulate reciting the parts in order, omitting the candidate skipped part.
- Count how many parts finish completely within the time budget before running out.
- Track the candidate skip choice that produces the highest present count.
- Output the best skip choice found across all candidates.

![Recomputing the entire recitation from scratch for every possible skip choice repeats work that a single prefix sum pass would avoid.](../images/cf-1279b-verse-for-santa/1786443389033-665552318.png)

*Recomputing the entire recitation from scratch for every possible skip choice repeats work that a single prefix sum pass would avoid.*

**python**

```python
def brute_force(a, s):
    n = len(a)
    best_skip, best_count = 0, -1
    for skip in range(0, n + 1):
        total, count = 0, 0
        for i, x in enumerate(a):
            if i + 1 == skip:
                continue
            if total + x <= s:
                total += x
                count += 1
            else:
                break
        if count > best_count:
            best_skip, best_count = skip, count
    return best_skip
```

**java**

```java
static int bruteForce(int[] a, long s) {
    int n = a.length;
    int bestSkip = 0, bestCount = -1;
    for (int skip = 0; skip <= n; skip++) {
        long total = 0;
        int count = 0;
        for (int i = 0; i < n; i++) {
            if (i + 1 == skip) continue;
            if (total + a[i] <= s) {
                total += a[i];
                count++;
            } else break;
        }
        if (count > bestCount) { bestCount = count; bestSkip = skip; }
    }
    return bestSkip;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& a, long long s) {
    int n = a.size();
    int bestSkip = 0, bestCount = -1;
    for (int skip = 0; skip <= n; skip++) {
        long long total = 0;
        int count = 0;
        for (int i = 0; i < n; i++) {
            if (i + 1 == skip) continue;
            if (total + a[i] <= s) {
                total += a[i];
                count++;
            } else break;
        }
        if (count > bestCount) { bestCount = count; bestSkip = skip; }
    }
    return bestSkip;
}
```

### Why the code is written this way

- Every possible skip choice is tried directly, matching the problem's exact allowed action.
- Each candidate is simulated independently, guaranteeing a correct present count for that choice.
- This approach works correctly, but redoes essentially the same simulation from scratch for every single candidate.

---

## Analyze the Brute Force

Since there are up to n candidate parts to skip, and each candidate requires simulating up to n parts of recitation, this approach takes time proportional to n squared, which becomes far too slow once n reaches up to 10^5, especially since almost all of that repeated simulation work is actually identical across candidates.

> **Time and Space Complexity**
> 
> Time: O(n^2), from simulating the recitation separately for every candidate skip choice.  
> Space: O(1) beyond the input array, aside from the simulation itself.

This motivates precomputing prefix sums once, and recognizing that only a narrow window near the baseline prefix can ever actually matter.

---

## Optimize the Solution

Compute prefix sums once, and find the longest prefix whose total duration stays within s seconds, giving the baseline present count without skipping. Then check whether removing the single largest part among the baseline prefix and its next part lets that slightly extended window fit within s seconds, which would unlock exactly 1 additional present.

![A single prefix sum pass followed by 1 targeted check replaces simulating every possible skip choice from scratch.](../images/cf-1279b-verse-for-santa/1786443390717-520644696.png)

*A single prefix sum pass followed by 1 targeted check replaces simulating every possible skip choice from scratch.*

- Read the part durations and compute their prefix sums.
- Find the longest prefix, of length full, whose total duration stays within s seconds.
- If full already equals n, output 0, since every part already fits.
- Otherwise, consider the window of the first full plus 2 parts, if that many parts exist.
- Find the single largest part within that window, and check whether removing it brings the window's total within s seconds.
- If it does, output that part's 1-indexed position, earning full plus 1 presents; otherwise output 0.

---

## Optimized Solution

### Dry run for parts [3, 1, 4, 1, 5], budget 6 seconds

The prefix sums are 3, 4, 8, 9, 14. The longest prefix staying within 6 seconds is the first 2 parts, totaling 4 seconds, so the baseline present count is 2. Considering the window of the first 4 parts, 3, 1, 4, 1, the largest value is 4, at the third position. Removing it leaves 3, 1, 1, totaling 5 seconds, which fits within 6 seconds, unlocking 1 additional present, for a total of 3, with the answer being to skip the third part.

### Why This Works

Since parts must be recited strictly in order, the baseline present count without skipping is fixed by the longest prefix fitting within the time budget, and no part beyond that prefix's immediate next part can ever influence whether 1 extra present is reachable, because reaching further than that would already require fitting more parts than the window allows. Within that narrow window just beyond the baseline prefix, removing the single largest part always gives the best possible chance of shrinking the total enough to fit, since no other single removal could shrink it by more.

### Code walkthrough

**python**

```python
def solve(a, s):
    n = len(a)
    pre = [0] * (n + 1)
    for i in range(n):
        pre[i + 1] = pre[i] + a[i]

    full = 0
    for k in range(n, -1, -1):
        if pre[k] <= s:
            full = k
            break

    if full == n:
        return 0

    if full + 2 <= n:
        window = a[0:full + 2]
        max_val = max(window)
        max_idx = window.index(max_val)
        if pre[full + 2] - max_val <= s:
            return max_idx + 1

    return 0
```

**java**

```java
static int solve(int[] a, long s) {
    int n = a.length;
    long[] pre = new long[n + 1];
    for (int i = 0; i < n; i++) pre[i + 1] = pre[i] + a[i];

    int full = 0;
    for (int k = n; k >= 0; k--) {
        if (pre[k] <= s) { full = k; break; }
    }

    if (full == n) return 0;

    if (full + 2 <= n) {
        int maxVal = -1, maxIdx = -1;
        for (int i = 0; i < full + 2; i++) {
            if (a[i] > maxVal) { maxVal = a[i]; maxIdx = i; }
        }
        if (pre[full + 2] - maxVal <= s) return maxIdx + 1;
    }

    return 0;
}
```

**cpp**

```cpp
int solve(vector<int>& a, long long s) {
    int n = a.size();
    vector<long long> pre(n + 1, 0);
    for (int i = 0; i < n; i++) pre[i + 1] = pre[i] + a[i];

    int full = 0;
    for (int k = n; k >= 0; k--) {
        if (pre[k] <= s) { full = k; break; }
    }

    if (full == n) return 0;

    if (full + 2 <= n) {
        int maxVal = -1, maxIdx = -1;
        for (int i = 0; i < full + 2; i++) {
            if (a[i] > maxVal) { maxVal = a[i]; maxIdx = i; }
        }
        if (pre[full + 2] - maxVal <= s) return maxIdx + 1;
    }

    return 0;
}
```

---

## Further Optimization (If Possible)

Since every part must be examined at least once to compute the prefix sums, and the extra window check only ever looks at a small fixed extension beyond the baseline prefix, this approach already runs in linear time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every part must be included in the prefix sum computation at least once, so no approach can process fewer than n parts in the worst case.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate every skip choice) | O(n^2) | O(1) beyond input | Too slow for the given constraints, though conceptually simple. |
| Prefix sum with a single windowed exchange | O(n) | O(n), for the prefix sum array | The expected and correct approach, exploiting the narrow window that actually matters. |

---

## Key Takeaways

The core idea is that when items must be processed strictly in order under a fixed budget, only a small window just beyond the current best prefix can ever be worth reconsidering, letting a single greedy exchange replace testing every possible choice individually.

### Common Mistakes

- Testing every possible part to skip individually, instead of recognizing that only a narrow window near the baseline prefix ever matters.
- Forgetting to check whether the entire verse already fits within the time budget, which requires no skipping at all.
- Removing the wrong part within the extended window, instead of specifically the single largest value there.
- Mixing up 0-indexed and 1-indexed positions when reporting which part to skip.

### Edge Cases

| Case | Detail |
|---|---|
| The entire verse already fits within the time budget | Correctly handled, since the answer is simply 0 with no skip needed. |
| A single part that alone exceeds the time budget | Correctly handled, since the baseline prefix has length 0, and skipping the lone part still yields 0 presents. |
| Skipping never helps regardless of which part is removed | Correctly handled, since the windowed check simply fails and 0 is output. |
| The extended window reaching beyond the end of the array | Correctly handled by only considering the window when at least full plus 2 parts actually exist. |

### Interview Tips

This problem rewards recognizing that a strict ordering constraint sharply limits which choices can ever matter, letting a much smaller, targeted check replace brute force enumeration. Clearly explaining why only the window just beyond the baseline prefix needs checking demonstrates strong prefix sum and greedy reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if Vasya could skip up to k parts instead of just 1, think about how the narrow single-window argument would need to generalize to considering multiple removals at once.  
>   
> If they say what if the order of parts could be rearranged freely, think about how that would turn this into a very different knapsack-style selection problem entirely.  
>   
> If they say can you prove why only 1 extra part ever needs checking, think about explaining why reaching 2 extra presents would require an entirely different, much larger prefix to already fit.

### Interview Follow up Questions

- How would the approach change if Vasya could skip up to k parts instead of just 1?
- How would you prove that only the window immediately beyond the baseline prefix ever needs to be checked?
- What would change if parts could be reordered freely before reciting them?
- How would you handle this problem if the time budget itself could change between queries?

### Pattern Connections

- Prefix sums for fixed-order budget problems, a recurring technique whenever items must be processed strictly in sequence under a running total limit.
- Single greedy exchange arguments, a widely useful technique whenever only 1 narrow window of choices can ever improve on a known baseline.
- Recognizing bounded improvement windows, a common theme whenever a strict ordering constraint limits how far any single change can possibly help.

> **Complexity Summary**
> 
> The prefix sum with windowed exchange approach runs in O(n) time, using O(n) space for the prefix sum array.

---

## Final Summary

- Pattern: prefix sums combined with a single greedy exchange within a narrow window.
- Core Idea: only the part immediately beyond the baseline fitting prefix can ever unlock 1 additional present through skipping.
- Time: O(n), from 1 prefix sum pass plus a single windowed check.
- Space: O(n), for the prefix sum array.
- Most Important Observation: removing the largest part within that narrow extended window always gives the best possible chance of fitting.
- Interview Difficulty: beginner, a clean introduction to combining prefix sums with a bounded greedy exchange.
- One line memory trick: find the longest fitting prefix, then try removing the biggest part just beyond it.

---

# Practice in the code editor

## Problem

Vasya has prepared a New Year verse and wants to recite it in front of Santa Claus. The verse consists of n parts, and reciting the i-th part takes a_i seconds. Vasya cannot change the order of the parts: first he recites part 1, then part 2, and so on.

Santa listens for at most s seconds. Vasya gets one present for every part he fully recites within this time, so the number of presents is the length of the longest prefix of the parts whose total time does not exceed s.

Vasya may skip at most one part of the verse (if he skips more, Santa will definitely notice). For example, if s = 10 and a = [100, 9, 1, 1], skipping the first part lets him recite the rest and get 3 presents.

Determine which part Vasya should skip to get the maximum number of presents, or that he should not skip anything.

On Codeforces any optimal answer is accepted; here one specific answer is expected. Let c be the number of presents without skipping. If c = n, print 0. Otherwise take the longest part among the first c + 1 parts (the earliest one if several are equally long); skipping any other part cannot give more presents. If skipping this part gives strictly more than c presents, print its index; otherwise skipping does not help and you print 0.

Input format: the first line contains two integers n and s, the number of parts and the number of seconds Santa listens. The second line contains n integers a_1, a_2, ..., a_n.

Output format: print a single integer, the 1-based index of the part to skip, or 0 if Vasya should not skip anything.

## Examples

**Example 1**

```
Input:  n = 5, s = 6, a = [3,1,4,1,5]
Output: 3
```

Without skipping: 3 + 1 = 4, and adding part 3 gives 8 > 6, so c = 2. Among the first 3 parts the longest is part 3 (4 seconds). Skipping it gives 3 + 1 + 1 = 5 <= 6, and adding part 5 would give 10, so Vasya gets 3 presents, which is more than 2. The answer is 3.
**Example 2**

```
Input:  n = 5, s = 25, a = [2,4,7,13,19]
Output: 0
```

Without skipping: 2 + 4 + 7 = 13, and adding 13 gives 26 > 25, so c = 3. The longest of the first 4 parts is part 4. Skipping it gives 2 + 4 + 7 = 13 and then 13 + 19 = 32 > 25, so still 3 presents. Skipping does not help, so the answer is 0.
**Example 3**

```
Input:  n = 3, s = 10, a = [1,2,3]
Output: 0
```

The whole verse takes 6 seconds, so Vasya recites everything and there is nothing to skip.

## Constraints

- `1 <= n <= 10^5`
- `1 <= s <= 10^9`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Compute prefix sums and find the longest prefix that fits within s seconds; that is the baseline present count.

</details>

<details><summary>Hint 2</summary>

Only the window formed by that baseline prefix plus its next part can ever unlock 1 extra present.

</details>

<details><summary>Hint 3</summary>

Within that window, removing the single largest part gives the best chance of fitting.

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
        int n;
        long long s;
        cin >> n >> s;
        vector<long long> a(n);
        for (auto &x : a) cin >> x;

        // Write your solution here.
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
            int n = sc.nextInt();
            long s = sc.nextLong();
            long[] a = new long[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextLong();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n, s = map(int, input().split())
        a = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let i = 0; i < t; i++) {
  const [n, s] = lines[idx++].split(' ').map(Number);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
5 6
3 1 4 1 5
```

Expected output:

```
3
```
**Test 2**

Input:

```
5 25
2 4 7 13 19
```

Expected output:

```
0
```

