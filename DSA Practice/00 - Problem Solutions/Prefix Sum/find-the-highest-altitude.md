# Find the Highest Altitude

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: prefix-sum · Category: Prefix Sum

> Brute force to optimized: resumming from the start at every point versus a running altitude paired with a running maximum.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-the-highest-altitude  
Code editor: https://algorithmxlr8.io/solve-dsa/find-the-highest-altitude

## 1. Problem Statement

There is a biker going on a road trip. The trip consists of n plus 1 points at different altitudes, starting at point 0 with altitude 0. Given an integer array **gain** of length n, where gain[i] is the net change in altitude between point i and point i plus 1, return the highest altitude reached anywhere on the trip.

![](../images/find-the-highest-altitude/1784971738276-673924063.png)

*Carry a running altitude forward and keep the highest point touched along the way*

| Aspect | Detail |
|---|---|
| Input | gain, an integer array representing the altitude change between each pair of consecutive points |
| Output | The highest altitude reached at any point during the trip, starting from altitude 0 |
| Goal | Find this efficiently, without recomputing each point's altitude from scratch |
| Constraints | n equals gain.length, 1 <= n <= 100, -100 <= gain[i] <= 100 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The altitude at each point is a running cumulative total of gains so far | This is exactly a prefix sum: each altitude is the previous altitude plus one gain value |
| Need the maximum altitude across the whole trip, not just each point's value individually | Track a running maximum alongside the running total, in the same single pass |
| Starting altitude is fixed at 0 | The running total begins at 0, exactly matching the prefix sum convention of an empty prefix |

---

## 3. Understand the Problem

There is a biker going on a road trip. The trip consists of n plus 1 points at different altitudes, starting at point 0 with altitude 0. Given an integer array **gain** of length n, where gain[i] is the net change in altitude between point i and point i plus 1, return the highest altitude reached anywhere on the trip.

> **Analogy: Tracking a Hiker's Elevation Gain Point by Point**
> 
> Like a hiking app that logs elevation change between each waypoint and reports the single highest elevation reached anywhere on the trail, without needing a full topographic survey redone at every waypoint.

![](../images/find-the-highest-altitude/1784971740130-277144928.png)

*Update the elevation one waypoint at a time, keeping track of the highest point touched so far*

---

## 4. Understand with Examples

### Example: gain = [-5, 1, 5, 0, -7]

| Step | Result | Why |
|---|---|---|
| Altitudes at each point: 0, -5, -4, 1, 1, -6 | the sequence of altitudes visited | Starting at 0, each point's altitude is the previous altitude plus that point's gain value |
| Answer | 1 | The highest value reached in that sequence of altitudes is 1, occurring at two different points |

### Example: gain = [-4, -3, -2, -1, 4, 3, 2]

| Step | Result | Why |
|---|---|---|
| Altitudes at each point: 0, -4, -7, -9, -10, -6, -3, -1 | the sequence of altitudes visited | The altitude keeps decreasing for a while before eventually recovering, but never exceeds its starting point |
| Answer | 0 | The very first point, the starting altitude itself, turns out to be the highest altitude reached anywhere on the trip |

### Edge case: gain = [100]

With a single positive gain, the altitude simply rises from 0 to 100 at the next point, making the highest altitude trivially **100**.

---

## 5. How Should We Think?

Before summing each point's altitude independently, notice that altitude is a running quantity that only ever changes by one gain value at a time, and the question only asks for the single largest value that running quantity ever reaches.

> 💡 **Building the Intuition**
> 
> Observation 1: The altitude at point i is completely determined by adding up every gain value from the very first point up through point i, since each gain describes exactly the change between two consecutive points.  
>   
> Observation 2: This is precisely a prefix sum over the gain array, with one extra detail: the sequence of altitudes has one more entry than gain itself, since it starts with the fixed value 0 before any gain has been applied.  
>   
> Observation 3: Finding the highest altitude does not require storing every altitude value at all; it only requires knowing the single largest one seen, which can be tracked incrementally alongside the running altitude itself, updated the moment a new altitude exceeds it.  
>   
> Observation 4: So the entire problem collapses to one single pass: maintain a running altitude starting at 0, update it by each gain value in order, and keep a running maximum of every altitude value seen along the way, including the very starting altitude of 0.  
>   
> Whenever a problem describes a sequence of values building up from a fixed starting point through incremental changes, and asks for some aggregate, like the maximum, over that whole built-up sequence, compute the running value and the running aggregate together in one single pass, no separate storage needed.

This is prefix sums combined with a simple running-maximum tracker, a pairing that reappears constantly whenever a cumulative quantity needs to be both built and summarized in the same pass.

---

## 6. Brute Force Solution

For every point, independently sum all the gains leading up to it from the very start, then compare all of these computed altitudes to find the largest one.

### Step by step algorithm

- For each point from 1 to n, sum every gain value leading up to it, from the very start, to get that point's altitude.
- Track the largest altitude found, including the starting altitude of 0.

**python**

```python
def largest_altitude(gain):
    n = len(gain)
    highest = 0                                                # the starting altitude is always a candidate
    for i in range(1, n + 1):
        altitude = sum(gain[:i])                                   # resums from the very start every single time
        highest = max(highest, altitude)
    return highest


if __name__ == "__main__":
    print(largest_altitude([-5, 1, 5, 0, -7]))
```

**java**

```java
import java.util.*;

public class Main {
    int largestAltitude(int[] gain) {
        int n = gain.length;
        int highest = 0;                                                // the starting altitude is always a candidate
        for (int i = 1; i <= n; i++) {
            int altitude = 0;
            for (int j = 0; j < i; j++) altitude += gain[j];                // resums from the very start every single time
            highest = Math.max(highest, altitude);
        }
        return highest;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.largestAltitude(new int[]{-5, 1, 5, 0, -7}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int largestAltitude(vector<int>& gain) {
    int n = (int)gain.size();
    int highest = 0;                                                  // the starting altitude is always a candidate
    for (int i = 1; i <= n; i++) {
        int altitude = 0;
        for (int j = 0; j < i; j++) altitude += gain[j];                  // resums from the very start every single time
        highest = max(highest, altitude);
    }
    return highest;
}

int main() {
    vector<int> gain = {-5, 1, 5, 0, -7};
    cout << largestAltitude(gain) << endl;
    return 0;
}
```

### Why the code is written this way

- highest starts at 0, not at some arbitrary sentinel, since the very first point's altitude, 0, is always itself a valid candidate for the highest altitude, even if every gain is negative.
- The loop runs over every point after the starting point, since the starting altitude is already accounted for by highest's initial value.
- Each point's altitude is recomputed completely independently of the altitude computed for the previous point, deliberately not reusing any previous work.

---

## 7. Analyze the Brute Force

Every point's true altitude is directly computed from the start, so the correct highest altitude is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), since the altitude at point i costs O(i) to compute and this repeats for every point.  
> **Space:** O(1) extra beyond the loop variables.

**Limitation:** the altitude at point i and the altitude at point i minus 1 differ by exactly one value, gain[i-1], so recomputing the full sum from scratch at every point throws away nearly all of the previous computation.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force recomputes almost identical overlapping sums at every single point, when in reality each point's altitude is just the previous point's altitude with one more gain value applied on top. Carrying a single running altitude forward, updating it by exactly one gain value per step, reconstructs every altitude the biker ever actually reaches without redoing any of the earlier addition. The only remaining piece is remembering the largest of those altitudes as they are generated, a comparison performed once per step rather than a separate scan over any stored history, including a comparison against the very starting altitude of 0 before any gain has even been applied.

Maintain a single running altitude, starting at 0. For every gain value in order, add it to the running altitude, and after each update, compare the new altitude to the highest one seen so far, keeping the larger of the two.

---

## 9. Optimized Solution

Carry the altitude forward one gain at a time, comparing against a running highest at every step.

### Dry run for gain = [-5, 1, 5, 0, -7]

| Step | Running altitude | Running highest | Why |
|---|---|---|---|
| Start | 0 | 0 | The trip always begins at altitude 0, which is itself a valid candidate for the highest point reached |
| After gain[0] = -5 | -5 | 0 | The altitude has dropped below the starting point, so the running highest stays at 0 |
| After gain[1] = 1 | -4 | 0 | Still below the starting altitude, so the highest remains unchanged |
| After gain[2] = 5 | 1 | 1 | This is the first point to exceed the previous highest of 0, so the running highest updates to 1 |
| After gain[3] = 0 | 1 | 1 | The altitude stays exactly the same, tying but not exceeding the current highest |
| After gain[4] = -7 | -6 | 1 | The altitude drops well below the current highest, which remains unchanged at 1 |

**python**

```python
def largest_altitude(gain):
    altitude = 0
    highest = 0
    for g in gain:
        altitude += g                                             # move to the next point in one step
        highest = max(highest, altitude)                             # compare every point actually reached
    return highest


if __name__ == "__main__":
    print(largest_altitude([-5, 1, 5, 0, -7]))
```

**java**

```java
import java.util.*;

public class Main {
    int largestAltitude(int[] gain) {
        int altitude = 0;
        int highest = 0;
        for (int g : gain) {
            altitude += g;                                                 // move to the next point in one step
            highest = Math.max(highest, altitude);                            // compare every point actually reached
        }
        return highest;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.largestAltitude(new int[]{-5, 1, 5, 0, -7}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int largestAltitude(vector<int>& gain) {
    int altitude = 0;
    int highest = 0;
    for (int g : gain) {
        altitude += g;                                                   // move to the next point in one step
        highest = max(highest, altitude);                                   // compare every point actually reached
    }
    return highest;
}

int main() {
    vector<int> gain = {-5, 1, 5, 0, -7};
    cout << largestAltitude(gain) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single forward pass.  
> **Space:** O(1) extra.

### Why This Works

Every altitude the biker ever reaches, including the very starting altitude of 0, is visited in order during this single pass, since the running altitude is updated by exactly one gain value at a time, in the exact sequence the trip actually occurs. Comparing the running highest against every one of these altitudes as they are generated, not after the fact, guarantees that by the time the last gain value has been processed, the running highest correctly holds the true maximum across the entire trip.

| Moment checked | Why it matters |
|---|---|
| Before any gain is applied (altitude 0) | The trip's starting point is itself a valid candidate for the highest altitude, and must be included in the comparison |
| After each gain is applied | Every subsequent point the biker actually visits must also be compared, since the highest point could occur anywhere along the trip |

### Code walkthrough

- highest is initialized to 0 before the loop begins, directly representing the starting altitude as the first candidate for the maximum.
- altitude is updated by adding exactly one gain value per iteration, mirroring the biker moving from one point to the very next one.
- The comparison against highest is evaluated immediately after each update, ensuring every altitude the biker ever reaches gets compared against the running best.
- No array of altitudes is ever built or stored, since only the single maximum value is ultimately needed, not the full history of every altitude visited.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (resum from the start at every point) | O(n squared) | O(1) extra | Every point's altitude is recomputed as an independent full sum |
| Optimized (running altitude + running max) | O(n) | O(1) | A single pass; each point's altitude is built from the one directly before it |

---

## 11. Key Takeaways

This problem is a clean, small-scale example of pairing a running prefix sum with a running maximum, both maintained together in one pass instead of built and scanned separately.

### Common mistakes

- Forgetting to include the starting altitude of 0 as a candidate for the highest point, especially when every gain value happens to be negative, which would make 0 the correct answer.
- Recomputing each altitude from scratch instead of carrying the running total forward, reintroducing the unnecessary quadratic cost.
- Comparing against the running highest before updating the running altitude, which would compare the previous point's altitude a second time instead of the newly reached one.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Every gain value is negative | The starting altitude of 0 correctly remains the highest point, since the biker never rises above where they started |
| A single gain value | The highest altitude is simply the larger of 0, the start, and that one gain value applied |

### Interview tips

- Mention explicitly that this is a prefix sum problem in disguise, tracking a running maximum alongside the running total, since recognizing that combination immediately suggests the one-pass solution.

> **If The Interviewer Says This, Think This**
> 
> "Track a cumulative value built up from a fixed starting point, and report the maximum or minimum reached along the way" points toward a prefix sum plus a running best-so-far comparison, both maintained together in one single pass.

### Interview Follow-up Questions

- How would you also report at which point the highest altitude occurred, not just its value? Track the index alongside the running highest, updating both together whenever a new maximum is found.
- What if you needed the highest altitude reached within some subrange of the trip, queried repeatedly? Precompute the full array of altitudes once, a true prefix sum array, then answer each subrange query using a range-maximum structure like a sparse table, built once ahead of time.
- How does this connect to Kadane's Algorithm? Both maintain one running value across a single pass while tracking a running best, though Kadane's Algorithm additionally resets its running value under certain conditions, which this problem's running altitude never does.

### Pattern Connections

- Same "carry a running total forward" technique as Running Sum of 1d Array, just paired here with a running maximum instead of building the full output array.
- Same "one pass builds and summarizes a cumulative quantity together" idea as Kadane's Algorithm, the foundational maximum-subarray-sum technique.
- Same "the starting or empty state is itself a valid candidate" consideration as Find Pivot Index's index-0 edge case, where a boundary condition must not be overlooked.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (running altitude plus running max): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Running cumulative total combined with a running maximum, both maintained in a single pass
- **Core Idea:** Each altitude is the previous altitude plus one gain value, and the highest altitude is simply the largest value seen while building that running total, including the starting altitude itself
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** A cumulative sequence and its maximum can be tracked together in one pass, with no need to store the sequence itself
- **Interview Difficulty:** Easy
- **One-line memory trick:** Climb one gain at a time, keep the highest point touched, and remember the starting line counts too

---

# Practice in the code editor

## Problem

There is a biker going on a road trip. The road trip consists of n + 1 points at different altitudes. The biker starts his trip on point 0 with altitude equal 0.

You are given an integer array gain of length n where gain[i] is the net gain in altitude between points i and i + 1 for all (0 <= i < n). Return the highest altitude of a point.

The altitude of point i + 1 is the altitude of point i plus gain[i], so the altitudes are the running (prefix) sums of gain starting from 0. The starting point counts as well, so the answer is never below 0 even when every gain is negative.

Input format: the first line contains n, the length of gain. The second line contains the n integers of gain separated by spaces.

Output format: print a single integer, the highest altitude of any point.

## Examples

**Example 1**

```
Input:  gain = [-5,1,5,0,-7]
Output: 1
```

The altitudes are [0,-5,-4,1,1,-6]. The highest is 1.
**Example 2**

```
Input:  gain = [-4,-3,-2,-1,4,3,2]
Output: 0
```

The altitudes are [0,-4,-7,-9,-10,-6,-3,-1]. The highest is 0, the starting point.

## Constraints

- `n == gain.length`
- `1 <= n <= 100`
- `-100 <= gain[i] <= 100`

## Hints

<details><summary>Hint 1</summary>

Track a running altitude, starting at 0, updated by adding each gain value in order.

</details>

<details><summary>Hint 2</summary>

At every point along the trip, compare the current running altitude against the highest one seen so far.

</details>

<details><summary>Hint 3</summary>

The starting altitude of 0 itself counts as a candidate for the highest point, in case every gain value is negative.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> gain(n);
    for (int i = 0; i < n; i++) cin >> gain[i];

    // Write your solution here.
    // Print the highest altitude reached, starting from altitude 0 and
    // applying each net gain in order.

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
        long[] gain = new long[n];
        for (int i = 0; i < n; i++) gain[i] = sc.nextLong();

        // Write your solution here.
        // Print the highest altitude reached, starting from altitude 0 and
        // applying each net gain in order.
    }
}

```

**python**

```python
def main():
    n = int(input())
    gain = list(map(int, input().split()))

    # Write your solution here.
    # Print the highest altitude reached, starting from altitude 0 and
    # applying each net gain in order.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const gain = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the highest altitude reached, starting from altitude 0 and
// applying each net gain in order.

```

## Sample test cases

**Test 1**

Input:

```
5
-5 1 5 0 -7
```

Expected output:

```
1
```
**Test 2**

Input:

```
7
-4 -3 -2 -1 4 3 2
```

Expected output:

```
0
```

