# Teemo Attacking

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: intervals, array, simulation · Category: Intervals

> Brute force to optimized: marking every individual poisoned second versus a single pass summing capped gaps between attacks.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/teemo-attacking  
Code editor: https://algorithmxlr8.io/solve-dsa/teemo-attacking

## 1. Problem Statement

**Problem Summary:** Given a non-decreasing array timeSeries of attack timestamps and an integer duration, each attack poisons the target for exactly duration seconds starting at that timestamp, UNLESS the target is already poisoned, in which case the poison effect is simply extended (not stacked) rather than restarting from scratch or adding extra time. Return the total number of seconds the target is poisoned.

![](../images/teemo-attacking/1785420662947-626637676.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | timeSeries (sorted attack timestamps), duration (poison length per attack) |
| Output | Total seconds the target is poisoned |
| Goal | Compute this in a single pass, without simulating every individual second |
| Constraints | 1 <= timeSeries.length <= 10^4, 1 <= duration <= 10^7 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Each event covers a fixed-length interval, possibly overlapping the next" | This is exactly merging consecutive intervals [t, t+duration), summing their combined coverage |
| Sorted timestamps already given | A single pass comparing consecutive gaps to duration suffices, no need to sort |

---

## 3. Understand the Problem

Each attack at time t poisons the target during [t, t+duration). If the next attack happens before this window ends, the poison effect is simply extended (not doubled), so the ACTUAL contribution of that attack to the total poisoned time is only the gap until the next attack, capped at duration.

> **Analogy: Overlapping Medicine Dosages Extending, Not Stacking, Effect Duration**
> 
> Picture a medicine whose effect lasts a fixed number of hours after each dose, but taking a new dose while still under effect just extends the current effect rather than adding a second, separate effect period on top. The total time under effect is the sum of each dose's "extension" beyond where the effect already reached.

![](../images/teemo-attacking/1785420664726-963531995.png)

*Each attack contributes min(duration, gap to next attack) to the total, capping the addition when attacks are close together*

---

## 4. Understand with Examples

### Example: timeSeries = [1, 4], duration = 2

Result: 4. Attack at 1 poisons [1,3); attack at 4 poisons [4,6); since the gap (3) exceeds duration (2), there is no overlap, giving 2+2=4 total seconds.

---

## 5. How Should We Think?

Before marking every individual poisoned second, notice that each attack's TRUE contribution to the total poisoned time is either the full duration (if the next attack is far enough away) or just the gap until the next attack (if it arrives sooner, since the poison window would have been extended rather than stacked).

> 💡 **Building the Intuition**
> 
> Observation 1: The LAST attack always contributes its full duration, since there is no subsequent attack to cut it short.  
>   
> Observation 2: For every OTHER attack, its true contribution to the total is the gap to the NEXT attack, capped at duration: if the next attack comes within duration seconds, the poison window is extended by only that gap (before merging into the next attack's window); if it comes later, the full duration counts since the window fully expires.  
>   
> Observation 3: Summing min(duration, gap to next attack) over all attacks except the last, then adding the full duration for the last attack, gives exactly the total distinct poisoned time.  
>   
> Observation 4: This requires only a single left-to-right pass over the sorted timestamps, with no need to simulate individual seconds or explicitly merge interval objects.

This leads to a single pass: for each attack except the last, add min(duration, gap to the next attack) to the total; then add the full duration for the last attack.

---

## 6. Brute Force Solution

Mark every poisoned second explicitly (using a set to avoid double-counting overlapping seconds), then count the total marked seconds.

### Step by step algorithm

- For each attack time t, mark every second from t to t+duration-1 as poisoned in a set.
- After processing all attacks, the set's size is the total distinct poisoned seconds.

**python**

```python
def find_poisoned_duration_brute(time_series, duration):
    poisoned = set()
    for t in time_series:
        for sec in range(t, t + duration):           # mark every individual second
            poisoned.add(sec)
    return len(poisoned)
```

**java**

```java
import java.util.*;

public class Main {
    static int findPoisonedDurationBrute(int[] timeSeries, int duration) {
        Set<Integer> poisoned = new HashSet<>();
        for (int t : timeSeries) {
            for (int sec = t; sec < t + duration; sec++) {       // mark every individual second
                poisoned.add(sec);
            }
        }
        return poisoned.size();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findPoisonedDurationBrute(vector<int>& timeSeries, int duration) {
    unordered_set<int> poisoned;
    for (int t : timeSeries) {
        for (int sec = t; sec < t + duration; sec++) {           // mark every individual second
            poisoned.insert(sec);
        }
    }
    return poisoned.size();
}
```

### Why the code is written this way

- Marking every individual second directly and correctly counts the total distinct poisoned time.
- This costs O(n times duration), potentially very slow given duration can be up to 10^7.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n times duration).  
> **Space:** O(n times duration) in the worst case, for the set of marked seconds.

**Limitation:** individually marking every second is unnecessary; the gap between consecutive attacks (capped at duration) directly determines each attack's true contribution, computable in O(n) total without touching individual seconds.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why marking individual seconds is wasteful: only the GAP between consecutive attacks matters for determining overlap, not which specific seconds are poisoned.  
>   
> The key insight: for each attack except the last, its true contribution to the total poisoned time is min(duration, gap to next attack), since a smaller gap means the poison window gets cut short by the next attack's window taking over.  
>   
> Handling the last attack: since there is no next attack to cut it short, it always contributes its full duration.  
>   
> The core idea: a single pass summing min(duration, gap) for each attack except the last, plus the full duration for the last one.

In a single pass over timeSeries, for each attack except the last, add min(duration, timeSeries[i+1] - timeSeries[i]) to the total. Add the full duration for the last attack.

---

## 9. Optimized Solution

### Dry run for timeSeries = [1, 4], duration = 2

| Attack | Gap to next | Contribution |
|---|---|---|
| 1 | 4-1=3 | min(2,3)=2 |
| 4 (last) | - | full duration=2 |

![](../images/teemo-attacking/1785420667971-559299666.png)

*Sum min(duration, gap to next attack) for each attack except the last, plus full duration for the last*

**python**

```python
def find_poisoned_duration(time_series, duration):
    if not time_series:
        return 0
    total = 0
    for i in range(1, len(time_series)):
        total += min(duration, time_series[i] - time_series[i - 1])   # capped contribution
    return total + duration                                             # last attack's full duration
```

**java**

```java
public class Main {
    static int findPoisonedDuration(int[] timeSeries, int duration) {
        if (timeSeries.length == 0) return 0;
        int total = 0;
        for (int i = 1; i < timeSeries.length; i++) {
            total += Math.min(duration, timeSeries[i] - timeSeries[i - 1]);   // capped contribution
        }
        return total + duration;                                              // last attack's full duration
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findPoisonedDuration(vector<int>& timeSeries, int duration) {
    if (timeSeries.empty()) return 0;
    int total = 0;
    for (int i = 1; i < (int)timeSeries.size(); i++) {
        total += min(duration, timeSeries[i] - timeSeries[i - 1]);            // capped contribution
    }
    return total + duration;                                                    // last attack's full duration
}
```

### Why This Works

Each attack's poison window either fully expires before the next attack begins (contributing its full duration) or gets subsumed by the next attack's window taking over partway through (contributing only up to that point, the gap). Summing this "capped contribution" across all attacks except the last, and adding the last attack's uninterrupted full duration, exactly reconstructs the total distinct poisoned time without ever needing to consider individual seconds.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Mark every individual second | O(n times duration) | O(n times duration) | Correct, but far too slow/memory-heavy for large duration. |
| Single pass with capped gap contribution | O(n) | O(1) | The expected, efficient solution. |

---

## 11. Key Takeaways

Teemo Attacking is a clean example of computing total interval coverage via gap analysis, avoiding the need to simulate or explicitly merge individual time units.

### Common Mistakes

- Forgetting to add the full duration for the LAST attack, which has no subsequent attack to cap its contribution.
- Using max instead of min when capping the contribution by the gap, inverting the logic.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single attack | Returns exactly duration, with no capping needed. |
| Attacks spaced exactly duration apart | Each contributes its full duration with no overlap, summing normally. |

### Interview Tips

Explicitly stating "each attack contributes min(duration, gap to next), except the last which contributes its full duration" concisely captures the entire solution logic.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"overlapping fixed-length effects extend rather than stack"**, think: sum min(duration, gap to next event), with the last event contributing its full duration.

### Interview Follow-up Questions

- How would you adapt this if overlapping poison effects DID stack (add extra time) instead of just extending?
- How would you handle unsorted attack timestamps?

### Pattern Connections

- Merge Intervals, a more general version of this same "combine overlapping ranges" idea.
- Any "total coverage of possibly-overlapping fixed-length windows" problem, solvable via gap analysis in a single pass.

> **Complexity Summary**
> 
> Marking individual seconds costs O(n times duration) time and space; the single-pass gap analysis costs O(n) time and O(1) space, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** single-pass gap analysis to compute total coverage of overlapping fixed-length windows.
- **Core Idea:** each attack contributes min(duration, gap to next attack); the last attack contributes its full duration.
- **Time:** O(n times duration) for marking individual seconds, O(n) for the optimized gap analysis.
- **Space:** O(n times duration) versus O(1).
- **Most Important Observation:** overlapping windows extend rather than stack, so only the capped gap to the next event matters.
- **Interview Difficulty:** an accessible interval-coverage problem once the gap-capping insight is recognized.
- **One line memory trick:** sum min(duration, next gap); add full duration for the last attack.

---

# Practice in the code editor

## Problem

Our hero Teemo is attacking an enemy Ashe with poison attacks! When Teemo attacks Ashe, Ashe gets poisoned for exactly duration seconds. More formally, an attack at second t will mean Ashe is poisoned during the inclusive time interval [t, t + duration - 1].

If Teemo attacks again before the poison effect ends, the timer for it is reset, and the poison effect will end duration seconds after the new attack.

You are given a non-decreasing integer array timeSeries, where timeSeries[i] denotes that Teemo attacks Ashe at second timeSeries[i], and an integer duration.

Return the total number of seconds that Ashe is poisoned. Overlapping poison periods are not added twice: every second is counted at most once. If two attacks are more than duration seconds apart, the first one contributes its full duration.

Input format: The first line contains two integers n and duration, where n is the length of timeSeries. The second line contains the n integers of timeSeries separated by spaces.

Output format: Print a single integer, the total number of seconds Ashe is poisoned.

## Examples

**Example 1**

```
Input:  timeSeries = [1,4], duration = 2
Output: 4
```

Teemo's attacks on Ashe go as follows: at second 1, Teemo attacks, and Ashe is poisoned for seconds 1 and 2. At second 4, Teemo attacks, and Ashe is poisoned for seconds 4 and 5. Ashe is poisoned for seconds 1, 2, 4, and 5, which is 4 seconds in total.
**Example 2**

```
Input:  timeSeries = [1,2], duration = 2
Output: 3
```

At second 1, Teemo attacks, and Ashe is poisoned for seconds 1 and 2. At second 2 however, Teemo attacks again and resets the poison timer. Ashe is poisoned for seconds 2 and 3. Ashe is poisoned for seconds 1, 2, and 3, which is 3 seconds in total.

## Constraints

- `1 <= timeSeries.length <= 10^4`
- `0 <= timeSeries[i], duration <= 10^7`
- `timeSeries is sorted in non-decreasing order`

## Hints

<details><summary>Hint 1</summary>

For each attack except the last, its contribution is min(duration, gap to the next attack).

</details>

<details><summary>Hint 2</summary>

The last attack always contributes its full duration.

</details>

<details><summary>Hint 3</summary>

Sum these contributions in a single pass.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, duration;
    cin >> n >> duration;
    vector<int> ts(n);
    for (int i = 0; i < n; i++) cin >> ts[i];

    // Write your solution here.
    // Print the total poisoned seconds.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), duration = sc.nextInt();
        int[] ts = new int[n];
        for (int i = 0; i < n; i++) ts[i] = sc.nextInt();

        // Write your solution here.
        // Print the total poisoned seconds.
    }
}

```

**python**

```python
def main():
    n, duration = map(int, input().split())
    ts = list(map(int, input().split()))

    # Write your solution here.
    # Print the total poisoned seconds.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, duration] = data[0].split(' ').map(Number);
const ts = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the total poisoned seconds.

```

## Sample test cases

**Test 1**

Input:

```
2 2
1 4
```

Expected output:

```
4
```

