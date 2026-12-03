# Furthest Building You Can Reach

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: heap, greedy · Category: Heaps

> Brute force to optimized: exploring every brick/ladder combination versus a size-capped min-heap that keeps ladders on the biggest climbs.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/furthest-building-you-can-reach  
Code editor: https://algorithmxlr8.io/solve-dsa/furthest-building-you-can-reach

## 1. Problem Statement

**Problem Summary:** Given an array of building heights, and a number of bricks and ladders, start at building 0 and move to adjacent buildings. Moving from a shorter or equal building costs nothing; moving to a TALLER building requires either using (height difference) bricks, or using one whole ladder (regardless of the height difference). Return the furthest building index reachable.

![](../images/furthest-building-you-can-reach/1785407782170-463443072.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | heights, bricks, ladders |
| Output | The furthest building index reachable |
| Goal | Decide where to use the limited ladders versus the limited bricks, to go as far as possible |
| Constraints | 1 <= heights.length <= 100000; 0 <= bricks <= 10^9; 0 <= ladders <= heights.length |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Ladders cost 1 regardless of climb size; bricks cost exactly the climb size | Use ladders on the BIGGEST climbs, since that saves the most bricks |
| Only a limited number of ladders can be "in use" at once, for the biggest climbs seen so far | A min-heap of size "ladders", tracking the smallest of the currently ladder-assigned climbs |

---

## 3. Understand the Problem

Walk from building 0 as far right as possible, where climbing to a taller building costs either bricks equal to the height difference, or one ladder regardless of the difference, and both resources are limited.

> **Analogy: Rationing Climbing Gear for a Long Hike With Steep Sections**
> 
> Picture a hike with a limited supply of energy bars (bricks, costing an amount proportional to how steep a climb is) and a limited number of climbing harnesses (ladders, each usable once regardless of how steep the climb is). Saving harnesses for the STEEPEST climbs, and paying with energy bars for the gentler ones, gets you the furthest overall.

![](../images/furthest-building-you-can-reach/1785407783912-434750759.png)

*Save ladders for the biggest climbs; pay bricks for the smaller ones*

---

## 4. Understand with Examples

### Example: heights = [4, 2, 7, 6, 9, 14, 12], bricks = 5, ladders = 1

Using the ladder on the biggest climb and bricks for the rest, the furthest reachable index is 4.

---

## 5. How Should We Think?

Before trying every combination of using a brick or a ladder at each climb, notice that ladders are most valuable on the BIGGEST climbs, since they save the most bricks there.

> 💡 **Building the Intuition**
> 
> Observation 1: A ladder always costs exactly 1 "use," regardless of how big the climb is, while bricks cost exactly the climb size.  
>   
> Observation 2: Using a ladder is most beneficial on the LARGEST climbs, since that avoids spending the most bricks.  
>   
> Observation 3: Walking forward and tentatively assigning a ladder to every climb encountered, but capping the number of "active" ladder assignments at the available ladder count, and paying bricks for whichever assigned climb turns out to be the SMALLEST once that cap is exceeded, always keeps the ladders on the biggest climbs seen so far.  
>   
> Observation 4: A min-heap of size "ladders" tracks exactly this: the smallest of the currently ladder-assigned climbs sits at the top, ready to be evicted (paid for with bricks) the moment a bigger climb needs a ladder instead.

This leads to walking forward, tentatively using a ladder for every climb, but maintaining only the "ladders" biggest climbs in that ladder-assigned set (via a min-heap), and paying bricks for whichever climb gets evicted.

---

## 6. Brute Force Solution

At each climb, try both possible choices (use a brick, or use a ladder), exploring every combination recursively.

### Step by step algorithm

- At each climb, if resources remain, try using a ladder and recursing, then try using bricks and recursing.
- Track the furthest index reached across every combination of choices.
- Return the best result found.

**python**

```python
def furthest_building(heights, bricks, ladders):
    n = len(heights)
    best = [0]

    def helper(i, bricks, ladders):
        best[0] = max(best[0], i)
        if i == n - 1:
            return
        diff = heights[i + 1] - heights[i]
        if diff <= 0:
            helper(i + 1, bricks, ladders)
            return
        if ladders > 0:
            helper(i + 1, bricks, ladders - 1)         # try using a ladder
        if bricks >= diff:
            helper(i + 1, bricks - diff, ladders)        # try using bricks

    helper(0, bricks, ladders)
    return best[0]
```

**java**

```java
public class Main {
    static int best = 0;

    static void helper(int[] heights, int i, int bricks, int ladders) {
        best = Math.max(best, i);
        if (i == heights.length - 1) return;
        int diff = heights[i + 1] - heights[i];
        if (diff <= 0) { helper(heights, i + 1, bricks, ladders); return; }
        if (ladders > 0) helper(heights, i + 1, bricks, ladders - 1);   // try using a ladder
        if (bricks >= diff) helper(heights, i + 1, bricks - diff, ladders);  // try using bricks
    }

    static int furthestBuilding(int[] heights, int bricks, int ladders) {
        best = 0;
        helper(heights, 0, bricks, ladders);
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int best = 0;

void helper(vector<int>& heights, int i, int bricks, int ladders) {
    best = max(best, i);
    if (i == (int)heights.size() - 1) return;
    int diff = heights[i + 1] - heights[i];
    if (diff <= 0) { helper(heights, i + 1, bricks, ladders); return; }
    if (ladders > 0) helper(heights, i + 1, bricks, ladders - 1);    // try using a ladder
    if (bricks >= diff) helper(heights, i + 1, bricks - diff, ladders);   // try using bricks
}

int furthestBuilding(vector<int>& heights, int bricks, int ladders) {
    best = 0;
    helper(heights, 0, bricks, ladders);
    return best;
}
```

### Why the code is written this way

- Every climb triggers two recursive branches (ladder or bricks), whenever both are viable.
- This explores exponentially many combinations, most of which are dominated by better choices.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential, exploring every combination of resource choices.  
> **Space:** O(n) for the recursion depth.

**Limitation:** most combinations are clearly suboptimal, using a ladder on a tiny climb while paying bricks for a huge one is never better than the reverse; a greedy rule removes the need to explore combinations at all.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why exploring every combination is wasteful: it is never beneficial to use a ladder on a SMALLER climb while paying bricks for a LARGER one; swapping the two assignments is always at least as good.  
>   
> What the optimal assignment looks like: ladders should go to the "ladders" LARGEST climbs encountered so far, and bricks should cover everything else.  
>   
> How to maintain this while walking forward: tentatively use a ladder for every climb, keeping a min-heap of the climbs currently "holding" a ladder; whenever the heap exceeds size "ladders," evict (pay bricks for) the smallest one, since it is the least valuable ladder use so far.  
>   
> The core idea: walk forward, maintain a size-"ladders" min-heap of ladder-assigned climb sizes, and pay bricks immediately whenever a climb gets evicted; stop the moment bricks run out.

Walk through each climb. For every climb where the next building is taller, push the height difference onto a min-heap. If the heap now holds more than "ladders" climbs, pop the smallest one and pay for it with bricks; if bricks go negative, the previous building is the furthest reachable. Otherwise, continue to the end.

---

## 9. Optimized Solution

![](../images/furthest-building-you-can-reach/1785407786805-385298929.png)

*Optimized flow: min-heap capped at "ladders" size, pay bricks for the smallest evicted climb*

**python**

```python
import heapq

def furthest_building(heights, bricks, ladders):
    min_heap = []                                # climbs currently "holding" a ladder
    for i in range(len(heights) - 1):
        diff = heights[i + 1] - heights[i]
        if diff > 0:
            heapq.heappush(min_heap, diff)
            if len(min_heap) > ladders:
                bricks -= heapq.heappop(min_heap)   # pay bricks for the smallest ladder-assigned climb
                if bricks < 0:
                    return i                            # can't afford this climb
    return len(heights) - 1
```

**java**

```java
import java.util.*;

public class Main {
    static int furthestBuilding(int[] heights, int bricks, int ladders) {
        PriorityQueue<Integer> minHeap = new PriorityQueue<>();  // climbs currently holding a ladder
        for (int i = 0; i < heights.length - 1; i++) {
            int diff = heights[i + 1] - heights[i];
            if (diff > 0) {
                minHeap.offer(diff);
                if (minHeap.size() > ladders) {
                    bricks -= minHeap.poll();        // pay bricks for the smallest ladder-assigned climb
                    if (bricks < 0) return i;           // can't afford this climb
                }
            }
        }
        return heights.length - 1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int furthestBuilding(vector<int>& heights, int bricks, int ladders) {
    priority_queue<int, vector<int>, greater<int>> minHeap;   // climbs currently holding a ladder
    for (int i = 0; i < (int)heights.size() - 1; i++) {
        int diff = heights[i + 1] - heights[i];
        if (diff > 0) {
            minHeap.push(diff);
            if ((int)minHeap.size() > ladders) {
                bricks -= minHeap.top(); minHeap.pop();    // pay bricks for the smallest ladder-assigned climb
                if (bricks < 0) return i;                     // can't afford this climb
            }
        }
    }
    return heights.size() - 1;
}
```

### Why This Works

Tentatively assigning a ladder to every climb, but immediately evicting (and paying bricks for) the smallest one whenever more than "ladders" are currently assigned, guarantees that at every point, the ladders are held by the largest climbs seen so far, exactly the optimal assignment. The walk stops the instant bricks cannot cover an evicted climb, since no better assignment of the given resources could have gone further.

> **Time and Space Complexity**
> 
> **Time:** O(n log ladders), one heap operation per climb.  
> **Space:** O(ladders) for the heap.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (explore every combination) | Exponential | O(n) | Correct, but completely impractical beyond tiny inputs. |
| Optimized (size-capped min-heap, greedy) | O(n log ladders) | O(ladders) | The expected answer, a dramatic complexity improvement. |

---

## 11. Key Takeaways

Furthest Building You Can Reach is a greedy-plus-heap problem: ladders should always be reserved for the biggest climbs, and a size-capped min-heap maintains exactly that assignment while walking forward, without ever exploring alternate combinations.

### Common Mistakes

- Using a max-heap instead of a min-heap (the SMALLEST ladder-assigned climb is what should be evicted and paid for with bricks).
- Forgetting that a climb where the next building is shorter or equal costs nothing at all.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| ladders = 0 | Every climb must be paid for with bricks. |
| bricks = 0 but ladders are enough for every climb | The end can be reached entirely on ladders. |

### Interview Tips

Explaining why ladders should always go to the biggest climbs, and how a size-capped min-heap enforces that while walking forward in one pass, demonstrates the greedy reasoning clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how do you decide where to use a ladder versus bricks"**, think: ladders on the biggest climbs, tracked with a size-capped min-heap.

### Interview Follow-up Questions

- How would you determine which SPECIFIC climbs ended up using a ladder, not just the furthest index?
- How would this change if ladders had varying costs, rather than all costing the same "1 use"?

### Pattern Connections

- Any "limited premium resource for the biggest values, cheaper resource for the rest" greedy-plus-heap problem.

> **Complexity Summary**
> 
> The brute force runs in exponential time. The optimized size-capped min-heap approach runs in O(n log ladders) time and O(ladders) space.

---

## 12. Final Summary

- **Pattern:** a greedy assignment (ladders to the biggest climbs) maintained with a size-capped min-heap.
- **Core Idea:** tentatively use a ladder for every climb; whenever more than "ladders" are in use, pay bricks for the smallest one, since it is the least valuable ladder assignment.
- **Time:** exponential for the brute force, O(n log ladders) for the optimized approach.
- **Space:** O(n) for the brute force, O(ladders) for the optimized approach.
- **Most Important Observation:** ladders are always most valuable on the biggest climbs; a size-capped min-heap enforces this assignment automatically.
- **Interview Difficulty:** a well-known greedy-plus-heap problem, quick once the eviction rule is recognized.
- **One line memory trick:** min-heap capped at "ladders," evict (pay bricks for) the smallest climb on overflow.

---

# Practice in the code editor

## Problem

You are given an integer array heights representing the heights of buildings, some bricks, and some ladders.

You start your journey from building 0 and move to the next building by possibly using bricks or ladders.

While moving from building i to building i+1 (0-indexed),
- If the current building's height is greater than or equal to the next building's height, you do not need a ladder or bricks.
- If the current building's height is less than the next building's height, you can either use one ladder or (h[i+1] - h[i]) bricks.

Return the furthest building index (0-indexed) you can reach if you use the given ladders and bricks optimally.

Buildings cannot be skipped, and a ladder covers a climb of any height. If even the first climb is impossible, the answer is 0. A common approach keeps the largest climbs for ladders using a min-heap and pays the smaller climbs with bricks.

Input format: the first line contains three integers n (the number of buildings), bricks and ladders separated by spaces. The second line contains the n heights separated by spaces.

Output format: print a single integer, the furthest building index you can reach.

## Examples

**Example 1**

```
Input:  heights = [4,2,7,6,9,14,12], bricks = 5, ladders = 1
Output: 4
```

Starting at building 0: go to building 1 without ladders or bricks since 4 >= 2. Go to building 2 using 5 bricks, because 2 = 6. Go to building 4 using your only ladder, because 6 < 9. It is impossible to go beyond building 4 because you do not have any more bricks or ladders.
**Example 2**

```
Input:  heights = [4,12,2,7,3,18,20,3,19], bricks = 10, ladders = 2
Output: 7
```

The climbs up to building 7 are 8 (0 to 1), 5 (2 to 3), 15 (4 to 5) and 2 (5 to 6). Use the two ladders for 15 and 8 and pay 5 + 2 = 7 bricks for the others. Reaching building 8 would also need the climb of 16, and no assignment of 2 ladders and 10 bricks covers all five climbs.

## Constraints

- `1 <= heights.length <= 10^5`
- `1 <= heights[i] <= 10^6`
- `0 <= bricks <= 10^9`
- `0 <= ladders <= heights.length`

## Hints

<details><summary>Hint 1</summary>

Ladders are most valuable on the biggest climbs.

</details>

<details><summary>Hint 2</summary>

Maintain a min-heap of climb sizes currently "using" a ladder, capped at size "ladders."

</details>

<details><summary>Hint 3</summary>

Whenever the heap overflows, pay bricks for the smallest evicted climb; stop if bricks go negative.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, bricks, ladders;
    cin >> n >> bricks >> ladders;
    vector<int> heights(n);
    for (int i = 0; i < n; i++) cin >> heights[i];

    // Write your solution here.
    // Print the furthest building index reachable.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), bricks = sc.nextInt(), ladders = sc.nextInt();
        int[] heights = new int[n];
        for (int i = 0; i < n; i++) heights[i] = sc.nextInt();

        // Write your solution here.
        // Print the furthest building index reachable.
    }
}

```

**python**

```python
def main():
    n, bricks, ladders = map(int, input().split())
    heights = list(map(int, input().split()))

    # Write your solution here.
    # Print the furthest building index reachable.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, bricks, ladders] = data[0].split(/\s+/).map(Number);
const heights = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the furthest building index reachable.

```

## Sample test cases

**Test 1**

Input:

```
7 5 1
4 2 7 6 9 14 12
```

Expected output:

```
4
```

