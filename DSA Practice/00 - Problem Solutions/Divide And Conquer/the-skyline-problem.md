# The Skyline Problem

Difficulty: **Advanced** · Level 2 · 13 min read · Tags: sweep-line, heap, divide-and-conquer · Category: Divide And Conquer

> Brute force to optimized: scanning every building at every critical x-coordinate versus a sweep line over start/end events with a max-heap of active heights.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/the-skyline-problem  
Code editor: https://algorithmxlr8.io/solve-dsa/the-skyline-problem

## 1. Problem Statement

**Problem Summary:** Given a list of buildings, each represented as [left, right, height], return the skyline formed by these buildings when viewed from a distance, as a list of "key points" [x, height] marking every location where the skyline's height changes, in left-to-right order.

![](../images/the-skyline-problem/1785405699400-775262152.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | buildings, a list of [left, right, height] triples |
| Output | The skyline as a list of [x, height] key points |
| Goal | Compute the skyline efficiently, without checking every building at every possible x-coordinate |
| Constraints | 1 <= buildings.length <= 10000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The skyline's height only changes where a building starts or ends | A sweep line over just those critical x-coordinates, not every possible x |
| At any point, the skyline's height is the tallest currently overlapping building | A max-heap of active building heights, updated as the sweep passes each building's start and end |

---

## 3. Understand the Problem

Given a set of overlapping rectangular buildings, trace the outline of their combined silhouette, reporting only the x-coordinates where the outline's height actually changes.

> **Analogy: Tracing a City Skyline From a Distance**
> 
> Picture standing far from a city and tracing the outline formed by all its buildings together. The outline only changes shape where a building begins to block (or stops blocking) whatever was behind it, exactly the moments a building starts or ends.

![](../images/the-skyline-problem/1785405701123-489984151.png)

*Sweeping left to right, the skyline height is always the tallest currently active building*

---

## 4. Understand with Examples

### Example: buildings = [[2,9,10],[3,7,15],[5,12,12],[15,20,10],[19,24,8]]

The resulting skyline key points are [[2,10],[3,15],[7,12],[12,0],[15,10],[20,8],[24,0]].

---

## 5. How Should We Think?

Before checking every possible x-coordinate against every building, notice that the skyline's height only ever changes at a building's left or right edge, nowhere else.

> 💡 **Building the Intuition**
> 
> Observation 1: Between any two consecutive building edges, no building starts or ends, so the tallest active building, and therefore the skyline height, cannot change.  
>   
> Observation 2: This means only the x-coordinates where some building starts or ends need to be considered as candidate key points, not every integer x.  
>   
> Observation 3: Sweeping through these edges left to right, while maintaining the set of "active" buildings (those whose range currently contains the sweep position), lets the current skyline height be read off as simply the maximum height among active buildings.  
>   
> Observation 4: A max-heap of active building heights (with a mechanism to remove buildings once their right edge is passed) supports this efficiently, recording a new key point whenever the maximum height actually changes.

This leads to a sweep line over building start/end events, maintaining a max-heap of active heights, and emitting a key point whenever the maximum active height changes.

---

## 6. Brute Force Solution

Collect every critical x-coordinate (every building's left and right edge). For each one, scan every building directly to find the tallest one covering that x, and record it if the height changed from the previous critical point.

### Step by step algorithm

- Collect every building's left and right edge x-coordinates, sorted and de-duplicated.
- For each critical x, scan every building, and note the maximum height of any building whose range includes x.
- If that maximum differs from the previous critical point's height, record a new key point.

![](../images/the-skyline-problem/1785405702667-315200558.png)

*Brute force flow: at every critical x, scan all buildings directly for the tallest one covering it*

**python**

```python
def get_skyline(buildings):
    xs = sorted({b[0] for b in buildings} | {b[1] for b in buildings})
    result = []
    prev_height = 0
    for x in xs:
        max_height = 0
        for left, right, height in buildings:                # scan every building directly
            if left <= x < right:
                max_height = max(max_height, height)
        if max_height != prev_height:
            result.append([x, max_height])
            prev_height = max_height
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<int[]> getSkyline(int[][] buildings) {
        TreeSet<Integer> xsSet = new TreeSet<>();
        for (int[] b : buildings) { xsSet.add(b[0]); xsSet.add(b[1]); }
        List<int[]> result = new ArrayList<>();
        int prevHeight = 0;
        for (int x : xsSet) {
            int maxHeight = 0;
            for (int[] b : buildings) {                            // scan every building directly
                if (b[0] <= x && x < b[1]) maxHeight = Math.max(maxHeight, b[2]);
            }
            if (maxHeight != prevHeight) {
                result.add(new int[]{x, maxHeight});
                prevHeight = maxHeight;
            }
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> getSkyline(vector<vector<int>>& buildings) {
    set<int> xs;
    for (auto& b : buildings) { xs.insert(b[0]); xs.insert(b[1]); }
    vector<vector<int>> result;
    int prevHeight = 0;
    for (int x : xs) {
        int maxHeight = 0;
        for (auto& b : buildings) {                                // scan every building directly
            if (b[0] <= x && x < b[1]) maxHeight = max(maxHeight, b[2]);
        }
        if (maxHeight != prevHeight) {
            result.push_back({x, maxHeight});
            prevHeight = maxHeight;
        }
    }
    return result;
}
```

### Why the code is written this way

- Every candidate critical x is checked against every building directly, with no memory of which buildings were active at the previous critical point.
- This correctly finds the tallest covering building each time, at the cost of a full re-scan for every candidate x.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared), scanning every building for every one of up to 2n critical x-coordinates.  
> **Space:** O(n) for the critical x-coordinates and result.

**Limitation:** most buildings active at one critical point are still active at the next, but the brute force re-scans all of them every single time instead of tracking active buildings incrementally.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why re-scanning every building at every critical point is wasteful: a building only becomes active or inactive at its own start or end, it does not need to be re-checked at every OTHER building's edge too.  
>   
> What structure tracks "currently active, tallest" efficiently: a max-heap of active building heights, where entering a building's range pushes its height, and passing its end removes it (lazily, by checking if a popped height's building has already ended).  
>   
> How events are processed: sort all building start and end x-coordinates together; at a start event, push that building's height (with its end position, so it can be lazily removed later); at any event, discard heap entries whose building has already ended, and the new maximum height is the current skyline height.  
>   
> The core idea: process events left to right in a single sweep, maintaining a max-heap of active heights, and record a new key point exactly when the maximum active height changes.

Create a start event and an end event for every building. Sort all events by x-coordinate (processing all events at the same x together, buildings starting before others end at that same x). Sweep through events, maintaining a max-heap of (height, end) pairs; before reading the current maximum, lazily discard any heap entries whose end has already passed. Whenever the maximum height changes, record a new key point.

---

## 9. Optimized Solution

![](../images/the-skyline-problem/1785405704079-897976730.png)

*Optimized flow: one sweep over start/end events, max-heap tracks the tallest active building*

**python**

```python
import heapq

def get_skyline(buildings):
    events = []
    for left, right, height in buildings:
        events.append((left, -height, right))       # start: negative height sorts tall buildings first
        events.append((right, 0, 0))                  # end marker
    events.sort()

    result = []
    active = [(0, float('inf'))]               # (height, end) - a sentinel ground-level building
    for x, neg_h, r in events:
        while active[0][1] <= x:
            heapq.heappop(active)                       # lazily discard buildings that have ended
        if neg_h < 0:
            heapq.heappush(active, (neg_h, r))
        cur_max = -active[0][0]
        if not result or result[-1][1] != cur_max:
            result.append([x, cur_max])
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<int[]> getSkyline(int[][] buildings) {
        List<int[]> events = new ArrayList<>();
        for (int[] b : buildings) {
            events.add(new int[]{b[0], -b[2], b[1]});    // start: negative height sorts tall buildings first
            events.add(new int[]{b[1], 0, 0});             // end marker
        }
        events.sort((a, c) -> a[0] != c[0] ? a[0] - c[0] : a[1] - c[1]);

        List<int[]> result = new ArrayList<>();
        PriorityQueue<int[]> active = new PriorityQueue<>((a, c) -> a[0] - c[0]);  // min by negative height = max height
        active.offer(new int[]{0, Integer.MAX_VALUE});
        for (int[] e : events) {
            while (active.peek()[1] <= e[0]) active.poll();     // lazily discard ended buildings
            if (e[1] < 0) active.offer(new int[]{e[1], e[2]});
            int curMax = -active.peek()[0];
            if (result.isEmpty() || result.get(result.size() - 1)[1] != curMax) {
                result.add(new int[]{e[0], curMax});
            }
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> getSkyline(vector<vector<int>>& buildings) {
    // Encode start as (x, -height) and end as (x, height): sorting ascending
    // then puts starts (negative) before ends (positive) at the same x, and
    // among starts, the tallest building first.
    vector<pair<int,int>> events;
    for (auto& b : buildings) {
        events.push_back({b[0], -b[2]});   // start
        events.push_back({b[1], b[2]});     // end
    }
    sort(events.begin(), events.end());

    vector<vector<int>> result;
    multiset<int, greater<int>> active = {0};   // sentinel ground level, sorted descending
    for (auto& [x, h] : events) {
        if (h < 0) {
            active.insert(-h);                          // start: add this building's height
        } else {
            active.erase(active.find(h));                // end: remove exactly this building's height
        }
        int curMax = *active.begin();
        if (result.empty() || result.back()[1] != curMax) {
            result.push_back({x, curMax});
        }
    }
    return result;
}
```

### Why This Works

Since the skyline can only change height at a building's start or end, processing exactly those events in order, while maintaining the tallest currently active building via a max-heap, captures every real change without re-examining buildings that are neither starting nor ending at the current event. Lazily discarding heap entries whose building has already ended keeps the heap's top always reflecting a truly active building.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), sorting 2n events, each heap operation O(log n).  
> **Space:** O(n) for the events and heap.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (scan every building per critical point) | O(n squared) | O(n) | Correct, but re-examines every building at every critical point. |
| Optimized (sweep line, max-heap of active heights) | O(n log n) | O(n) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

The Skyline Problem is a classic sweep-line application: process only the events where something actually changes (building starts or ends), and maintain the currently relevant maximum with a heap, rather than re-deriving it from scratch at every candidate point.

### Common Mistakes

- Not handling ties at the same x-coordinate correctly (a building starting exactly where another ends should be processed as starting first, so the skyline never dips to zero incorrectly).
- Forgetting the sentinel ground-level (height 0) entry in the active set, which represents "no buildings currently active."
- Not lazily removing ended buildings from the heap, letting stale, no-longer-active heights leak into the current maximum.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single building with no others | The skyline rises at its left edge and drops back to 0 at its right edge. |
| Buildings that are fully nested inside another, taller building | They never affect the skyline, since the taller building always dominates the maximum. |

### Interview Tips

Explaining the event-sweep framing clearly, "the skyline only changes where a building starts or ends," and how a max-heap tracks the current tallest active building, demonstrates the key sweep-line insight before diving into heap mechanics.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every x-coordinate"**, think: only building start/end points are ever candidates for a skyline change.  
> If the interviewer says **"how do you track the current tallest building efficiently"**, think: a max-heap of active heights, with lazy removal of buildings that have ended.

### Interview Follow-up Questions

- How would this problem change if buildings could be added or removed dynamically, one at a time?
- How does a divide-and-conquer approach (splitting buildings into two halves, computing their skylines, and merging them) compare to the sweep-line approach?

### Pattern Connections

- My Calendar III, a similar sweep-line problem tracking the maximum overlap instead of the maximum height.
- Any sweep-line problem processing start/end events with a heap to track the currently relevant extremum.

> **Complexity Summary**
> 
> The brute force runs in O(n squared) time; the optimized sweep-line approach runs in O(n log n) time. Both use O(n) space.

---

## 12. Final Summary

- **Pattern:** sweep line over building start/end events, tracking the maximum active height with a heap.
- **Core Idea:** the skyline only changes at a building's start or end; process those events in order, and record a new key point whenever the tallest currently active building changes.
- **Time:** O(n squared) for the brute force, O(n log n) for the optimized sweep-line approach.
- **Space:** O(n) for both.
- **Most Important Observation:** only building edges are candidate skyline-change points; everything between two consecutive edges has a constant height.
- **Interview Difficulty:** a classic hard problem; correctly handling event ordering ties and lazy heap removal are the trickiest details.
- **One line memory trick:** sweep the edges, track the tallest active building with a heap, record every height change.

---

# Practice in the code editor

## Problem

A city's skyline is the outer contour of the silhouette formed by all the buildings in that city when viewed from a distance. Given the locations and heights of all the buildings, return the skyline formed by these buildings collectively.

The geometric information of each building is given in the array buildings where buildings[i] = [lefti, righti, heighti]:
- lefti is the x coordinate of the left edge of the ith building.
- righti is the x coordinate of the right edge of the ith building.
- heighti is the height of the ith building.

You may assume all buildings are perfect rectangles grounded on an absolutely flat surface at height 0.

The skyline should be represented as a list of key points sorted by their x-coordinate in the form [[x1,y1],[x2,y2],...]. Each key point is the left endpoint of some horizontal segment in the skyline except the last point in the list, which always has a y-coordinate 0 and is used to mark the skyline's termination where the rightmost building ends. Any ground between the leftmost and rightmost buildings should be part of the skyline's contour.

Note: There must be no consecutive horizontal lines of equal height in the output skyline. For instance, [...,[2 3],[4 5],[7 5],[11 5],[12 7],...] is not acceptable; the three lines of height 5 should be merged into one in the final output as such: [...,[2 3],[4 5],[12 7],...]

Input format: The first line contains the integer n, the number of buildings. Each of the next n lines contains three integers left, right and height for one building.

Output format: Print each key point on its own line as two integers x and y separated by a space, in increasing order of x.

## Examples

**Example 1**

```
Input:  buildings = [[2,9,10],[3,7,15],[5,12,12],[15,20,10],[19,24,8]]
Output: [[2,10],[3,15],[7,12],[12,0],[15,10],[20,8],[24,0]]
```

The height rises to 10 at x = 2 and to 15 at x = 3. When the 15 building ends at x = 7 the 12 building is the tallest, so the height drops to 12 until it ends at x = 12, where the height becomes 0. A new building starts at 15 with height 10, and at x = 20 the remaining 8 building is visible until x = 24.
**Example 2**

```
Input:  buildings = [[0,2,3],[2,5,3]]
Output: [[0,3],[5,0]]
```

The two buildings touch at x = 2 and have the same height, so they form one horizontal line of height 3 from 0 to 5. Adding a key point at x = 2 would create two consecutive lines of equal height, which is not allowed.

## Constraints

- `1 <= buildings.length <= 10^4`
- `0 <= lefti < righti <= 2^31 - 1`
- `1 <= heighti <= 2^31 - 1`
- `buildings is sorted by lefti in non-decreasing order`

## Hints

<details><summary>Hint 1</summary>

Only building start and end x-coordinates can be skyline-change points.

</details>

<details><summary>Hint 2</summary>

Sweep through start/end events in order, maintaining a max-heap of currently active building heights.

</details>

<details><summary>Hint 3</summary>

Record a new key point whenever the maximum active height changes; lazily remove heap entries whose building has already ended.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<array<int,3>> buildings(n);
    for (auto& b : buildings) cin >> b[0] >> b[1] >> b[2];

    // Write your solution here.
    // Print each skyline key point as "x height", one per line.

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
        int[][] buildings = new int[n][3];
        for (int i = 0; i < n; i++) {
            buildings[i][0] = sc.nextInt();
            buildings[i][1] = sc.nextInt();
            buildings[i][2] = sc.nextInt();
        }

        // Write your solution here.
        // Print each skyline key point as "x height", one per line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    buildings = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print each skyline key point as "x height", one per line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const buildings = [];
for (let i = 1; i <= n; i++) buildings.push(data[i].split(/\s+/).map(Number));

// Write your solution here.
// Print each skyline key point as "x height", one per line.

```

## Sample test cases

**Test 1**

Input:

```
5
2 9 10
3 7 15
5 12 12
15 20 10
19 24 8
```

Expected output:

```
2 10
3 15
7 12
12 0
15 10
20 8
24 0
```

