# Minimum Number of Taps to Open to Water a Garden

Difficulty: **Advanced** · Level 2 · 10 min read · Tags: intervals, greedy, array · Category: Intervals

> Brute force to optimized: trying every subset of taps versus precomputing max reach per position and a Jump-Game-II-style greedy sweep.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-number-of-taps-to-open-to-water-a-garden  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-number-of-taps-to-open-to-water-a-garden

## 1. Problem Statement

**Problem Summary:** There is a garden along the x-axis from 0 to n. There are n+1 taps, tap i (at position i) able to water the range [i - ranges[i], i + ranges[i]] if opened. Return the MINIMUM number of taps that need to be opened to water the entire garden [0, n], or -1 if it is impossible.

![](../images/minimum-number-of-taps-to-open-to-water-a-garden/1785421277957-416934284.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n (garden length), ranges (ranges[i] for tap at position i) |
| Output | The minimum number of taps needed to cover [0,n], or -1 |
| Goal | Convert this to a "minimum intervals to cover a range" problem, solved greedily |
| Constraints | 1 <= n <= 10^4, ranges.length == n+1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Each tap covers an interval; cover the whole garden with the fewest taps" | This is exactly "minimum number of intervals to cover a range," solved via a greedy jump-game-style sweep |
| Each position has a maximum reach if a tap were opened there | Track the farthest reachable point achievable from any position within the current reach |

---

## 3. Understand the Problem

Each tap, if opened, covers a specific interval. The task is equivalent to selecting the minimum number of these intervals so their union covers [0, n] entirely, a classic "minimum interval cover" problem, solvable with the same greedy technique used in the Jump Game family of problems.

> **Analogy: Covering a Long Wall with the Fewest Overlapping Tarps**
> 
> Picture a long wall needing full coverage by tarps, where each possible tarp placement covers a known range. Wanting the fewest tarps to fully cover the wall is the same challenge as this problem: convert each tap into its covering interval, then greedily pick the fewest intervals to cover everything.

![](../images/minimum-number-of-taps-to-open-to-water-a-garden/1785421279915-773261337.png)

*Each tap becomes a covering interval; the problem becomes "cover [0,n] with the fewest intervals"*

---

## 4. Understand with Examples

### Example: n = 5, ranges = [3, 4, 1, 1, 0, 0]

Result: 1. Tap at position 1 covers [1-4, 1+4] = [-3,5], which alone covers the entire garden [0,5].

---

## 5. How Should We Think?

Before trying every subset of taps, notice that for each starting position, only the FARTHEST reach achievable by ANY tap whose interval STARTS at or before that position matters, exactly the same greedy insight used in the Jump Game II problem for finding the minimum number of jumps.

> 💡 **Building the Intuition**
> 
> Observation 1: Each tap i covers [max(0, i-ranges[i]), i+ranges[i]]; precomputing, for every possible LEFT endpoint l, the maximum RIGHT endpoint achievable by any tap starting at or before l gives a "max reach from l" array.  
>   
> Observation 2: This transforms the problem into a Jump-Game-like structure: from any current position, the "next reachable frontier" is the maximum of maxReach[l] for all l within the current covered range.  
>   
> Observation 3: A greedy sweep, tracking the current covered boundary and the farthest next boundary achievable, incrementing a tap counter every time the sweep must extend beyond the current boundary, finds the minimum number of taps needed.  
>   
> Observation 4: If at any point the sweep reaches a position beyond the farthest achievable boundary (a gap that cannot be covered), the answer is -1, since no combination of taps can bridge that gap.

This leads to precomputing the max reach achievable starting from each position, then a greedy jump-game-style sweep counting the minimum taps needed to cover [0,n], returning -1 if a gap is ever found.

---

## 6. Brute Force Solution

Try every subset of taps (or recursively try opening each tap and checking coverage), tracking the minimum subset size whose union covers [0,n].

### Step by step algorithm

- Recursively decide, for each tap, whether to open it or not.
- For each complete decision, check whether the union of opened taps' intervals covers the entire [0,n] range.
- Track the minimum count of opened taps among all valid (fully covering) combinations.

**python**

```python
def min_taps_brute(n, ranges):
    taps = [(max(0, i - ranges[i]), i + ranges[i]) for i in range(n + 1)]
    best = [float('inf')]

    def covers_all(chosen):
        covered = [False] * (n + 1)
        for l, r in chosen:
            for x in range(max(0, l), min(n, r) + 1):
                covered[x] = True
        return all(covered)

    def backtrack(i, chosen):
        if i == len(taps):
            if covers_all(chosen):                     # check full coverage directly
                best[0] = min(best[0], len(chosen))
            return
        backtrack(i + 1, chosen)                          # skip this tap
        backtrack(i + 1, chosen + [taps[i]])               # open this tap

    backtrack(0, [])
    return best[0] if best[0] != float('inf') else -1
```

**java**

```java
// Conceptually: recursively try every subset of taps (2^(n+1) subsets),
// checking full coverage for each, tracking the minimum subset size that
// covers [0,n]. Correct, but exponential and infeasible for n up to 10^4.
```

### Why the code is written this way

- Trying every subset directly finds the true minimum, guaranteed correct.
- This costs exponential time (2^(n+1) subsets), utterly infeasible for n up to 10^4.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential, O(2^n times n).  
> **Space:** O(n) recursion depth.

**Limitation:** completely infeasible at scale; recognizing this as a "minimum intervals to cover a range" problem allows a greedy O(n) solution instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why trying every subset is unnecessary: this is structurally identical to the Jump Game II "minimum jumps to reach the end" problem, just phrased with intervals instead of jump ranges.  
>   
> Precomputing max reach per position: for each tap, compute its covering interval [l, r]; build an array maxReach where maxReach[l] is the LARGEST r achievable by any tap whose interval starts at l (taking the max if multiple taps share the same l).  
>   
> The greedy sweep: track curEnd (the farthest position covered so far) and nextEnd (the farthest position reachable using one more tap); as the sweep index passes curEnd, increment the tap count and update curEnd to nextEnd; if the sweep index ever exceeds nextEnd, no tap combination can bridge the gap, return -1.  
>   
> The core idea: precompute max reach per starting position, then the exact same greedy technique as Jump Game II finds the minimum number of taps.

Precompute maxReach[l] for every possible left endpoint l. Sweep positions 0 to n, tracking curEnd and nextEnd; increment the tap count whenever the sweep passes curEnd, updating curEnd to nextEnd. Return -1 if the sweep ever exceeds nextEnd.

---

## 9. Optimized Solution

### Dry run for n = 5, ranges = [3, 4, 1, 1, 0, 0]

| Tap i | Interval [l, r] |
|---|---|
| 0 | [0, 3] |
| 1 | [0, 5] (i-range clamped to 0) |
| 2 | [1, 3] |
| 3 | [2, 4] |
| 4 | [4, 4] |
| 5 | [5, 5] |

maxReach[0] = 5 (from tap 1). Sweep: at i=0, curEnd=0, so open a tap (taps=1), curEnd becomes nextEnd=5; since 5>=n=5, done. Total taps = 1.

![](../images/minimum-number-of-taps-to-open-to-water-a-garden/1785421282818-568843802.png)

*Precompute max reach per position, then a greedy jump-game-style sweep counts the minimum taps*

**python**

```python
def min_taps(n, ranges):
    max_reach = [0] * (n + 1)
    for i in range(n + 1):
        l = max(0, i - ranges[i])
        max_reach[l] = max(max_reach[l], i + ranges[i])       # farthest reach starting at l

    taps = 0
    cur_end = next_end = 0
    for i in range(n + 1):
        if i > next_end:
            return -1                                            # a gap that cannot be bridged
        if i > cur_end:
            taps += 1                                             # need one more tap
            cur_end = next_end
        next_end = max(next_end, max_reach[i])
    return taps
```

**java**

```java
public class Main {
    static int minTaps(int n, int[] ranges) {
        int[] maxReach = new int[n + 1];
        for (int i = 0; i <= n; i++) {
            int l = Math.max(0, i - ranges[i]);
            maxReach[l] = Math.max(maxReach[l], i + ranges[i]);      // farthest reach starting at l
        }
        int taps = 0, curEnd = 0, nextEnd = 0;
        for (int i = 0; i <= n; i++) {
            if (i > nextEnd) return -1;                                  // a gap that cannot be bridged
            if (i > curEnd) {
                taps++;                                                   // need one more tap
                curEnd = nextEnd;
            }
            nextEnd = Math.max(nextEnd, maxReach[i]);
        }
        return taps;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int minTaps(int n, vector<int>& ranges) {
    vector<int> maxReach(n + 1, 0);
    for (int i = 0; i <= n; i++) {
        int l = max(0, i - ranges[i]);
        maxReach[l] = max(maxReach[l], i + ranges[i]);                   // farthest reach starting at l
    }
    int taps = 0, curEnd = 0, nextEnd = 0;
    for (int i = 0; i <= n; i++) {
        if (i > nextEnd) return -1;                                         // a gap that cannot be bridged
        if (i > curEnd) {
            taps++;                                                          // need one more tap
            curEnd = nextEnd;
        }
        nextEnd = max(nextEnd, maxReach[i]);
    }
    return taps;
}
```

### Why This Works

Precomputing the max reach achievable from every starting position condenses all taps' coverage information into a single array, exactly mirroring the Jump Game II setup. The greedy sweep correctly counts the minimum number of taps: it only "spends" a new tap when forced to (the current position exceeds everything covered so far), and always extends coverage as far as possible with each tap used, which is provably optimal for interval-covering problems of this form. A gap that cannot be bridged (current position exceeds the farthest reachable frontier) correctly signals impossibility.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(n) for the maxReach array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every subset of taps | O(2^n times n) | O(n) | Correct, but utterly infeasible for n up to 10^4. |
| Precompute max reach, greedy sweep | O(n) | O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Minimum Number of Taps to Open to Water a Garden is a strong example of recognizing that a seemingly novel problem is structurally identical to the well-known Jump Game II, once each tap is reframed as a covering interval.

### Common Mistakes

- Forgetting to clamp the left endpoint of a tap's interval at 0 (i - ranges[i] can be negative).
- Not handling the -1 impossible case, incorrectly assuming the garden can always be fully watered.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Some position has no tap covering it at all (a true gap) | Correctly returns -1. |
| A single tap covers the entire garden | Returns 1. |

### Interview Tips

Explicitly stating "this is Jump Game II in disguise, with each tap converted into a covering interval" demonstrates strong pattern recognition across superficially different problem phrasings.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"cover a range with the fewest intervals from a given set"**, think: precompute max reach per position, then the same greedy sweep as Jump Game II.

### Interview Follow-up Questions

- How would you also report WHICH taps to open, not just the minimum count?
- How would this change if taps had an associated cost, requiring a weighted minimum instead?

### Pattern Connections

- Jump Game II, the near-identical underlying problem this one reduces to.
- Video Stitching and other "minimum intervals to cover a range" problems, all solvable with this same greedy technique.

> **Complexity Summary**
> 
> Trying every subset of taps costs exponential time; the precompute-and-greedy-sweep approach costs O(n) time and O(n) space, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** precompute max reach per position, then a Jump-Game-II-style greedy sweep for minimum interval coverage.
- **Core Idea:** convert each tap to its covering interval; track curEnd and nextEnd, incrementing a tap counter whenever the sweep passes curEnd.
- **Time:** exponential for trying every subset, O(n) for the optimized greedy sweep.
- **Space:** O(n) for the recursion versus the maxReach array.
- **Most Important Observation:** this problem is structurally identical to Jump Game II, once taps are reframed as covering intervals.
- **Interview Difficulty:** a clever reduction problem rewarding recognition of the underlying Jump Game structure.
- **One line memory trick:** precompute max reach per position; greedily extend coverage, counting taps used.

---

# Practice in the code editor

## Problem

There is a one-dimensional garden on the x-axis. The garden starts at the point 0 and ends at the point n. (i.e., the length of the garden is n).

There are n + 1 taps located at points [0, 1, ..., n] in the garden.

Given an integer n and an integer array ranges of length n + 1 where ranges[i] (0-indexed) means the i-th tap can water the area [i - ranges[i], i + ranges[i]] if it was open.

Return the minimum number of taps that should be open to water the whole garden. If the garden cannot be watered return -1.

The whole segment from 0 to n must be covered with no gaps. Watering outside the garden is allowed but does not help, and a tap with range 0 covers only its own point, which cannot close a gap of positive length.

Input format: the first line contains the integer n. The second line contains the n + 1 integers of ranges separated by spaces.

Output format: print a single integer, the minimum number of taps to open, or -1 if the garden cannot be fully watered.

## Examples

**Example 1**

```
Input:  n = 5, ranges = [3,4,1,1,0,0]
Output: 1
```

The tap at point 0 can cover the interval [-3,3]
The tap at point 1 can cover the interval [-3,5]
The tap at point 2 can cover the interval [1,3]
The tap at point 3 can cover the interval [2,4]
The tap at point 4 can cover the interval [4,4]
The tap at point 5 can cover the interval [5,5]
Opening only the second tap will water the whole garden [0,5].
**Example 2**

```
Input:  n = 3, ranges = [0,0,0,0]
Output: -1
```

Even if you activate all the four taps you cannot water the whole garden, because each tap covers only its own point.

## Constraints

- `1 <= n <= 10^4`
- `ranges.length == n + 1`
- `0 <= ranges[i] <= 100`

## Hints

<details><summary>Hint 1</summary>

Convert each tap to its covering interval [max(0,i-ranges[i]), i+ranges[i]].

</details>

<details><summary>Hint 2</summary>

Precompute maxReach[l] = farthest right endpoint achievable starting at l.

</details>

<details><summary>Hint 3</summary>

Use the Jump Game II greedy sweep: track curEnd, nextEnd, incrementing taps when the sweep passes curEnd.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> ranges(n + 1);
    for (int i = 0; i <= n; i++) cin >> ranges[i];

    // Write your solution here.
    // Print the minimum number of taps, or -1.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        int[] ranges = new int[n + 1];
        for (int i = 0; i <= n; i++) ranges[i] = sc.nextInt();

        // Write your solution here.
        // Print the minimum number of taps, or -1.
    }
}

```

**python**

```python
def main():
    n = int(input())
    ranges = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimum number of taps, or -1.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const ranges = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the minimum number of taps, or -1.

```

## Sample test cases

**Test 1**

Input:

```
5
3 4 1 1 0 0
```

Expected output:

```
1
```

