# Glider

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: binary-search, data-structures, two-pointers · Category: CF data Structures

> Choosing the best starting point for a descending glider to maximize horizontal distance, by sliding a window across ascending airflow segments to find the best reachable contiguous run.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1041d-glider  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1041d-glider

## 1. Problem Statement

A glider starts his flight at some chosen integer coordinate at height h above the ground, flying in a straight horizontal line, covering one unit of distance every second. Normally his height decreases by one unit every second as well, but there are certain ascending airflow segments along the way where, while inside such a segment, his height stays exactly the same instead of decreasing. The segments never overlap and are given in order. Once his height reaches zero he lands and stops immediately, and he can never enter an ascending segment once he has already landed. We need to choose the best possible starting coordinate to maximize the total horizontal distance covered from takeoff to landing.

![The glider loses height every second except while inside an ascending segment, and we choose the starting point to maximize total distance.](../images/cf-1041d-glider/1786229073785-560095764.png)

*The glider loses height every second except while inside an ascending segment, and we choose the starting point to maximize total distance.*

| Field | Detail |
|---|---|
| Problem Summary | Choose a starting coordinate for a glider descending from height h to maximize the total horizontal distance flown before landing, given several non overlapping ascending airflow segments. |
| Input | First line has n and h. Each of the next n lines has the two endpoints of one ascending segment, given in ascending order. |
| Output | The maximum possible horizontal distance from takeoff to landing. |
| Constraints | 1 <= n <= 200000, 1 <= h <= 10^9, and 1 <= x_i1 < x_i2 <= 10^9 for every segment, with no two segments overlapping. |
| Requirements | The glider must start at an integer coordinate, and cannot glide through a segment once his height has already reached zero. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Slide a window across the segments, since only a contiguous run of them is ever worth using. |
| Difficulty | Intermediate |
| Tags | Binary Search, Data Structures, Two Pointers |
| Interview Focus | Recognizing that the total flight distance always equals the starting height plus however much time is spent inside ascending segments, turning the problem into choosing the best contiguous run of segments to pass through. |

---

## 3. Understand the Problem

Every second of the flight either uses up one unit of the starting height, or is spent for free inside an ascending segment. Since the flight always ends the moment the height reaches exactly zero, the total number of height consuming seconds is always exactly h, no matter what. This means the total horizontal distance covered is always exactly h plus however many seconds were spent gliding through ascending segments along the way. To maximize distance, we simply want to choose a starting point that lets the glider pass through as much total segment length as possible before running out of height.

> **A Simple Way to Picture This**
> 
> Picture having a fixed number of coins to spend, one for every second you are not standing on a free zone, and the trip ends the instant you run out of coins. Standing on a free zone never costs a coin at all. The total distance traveled is always exactly your starting coin count plus however many seconds you managed to spend on free zones, so the real question is simply how to route yourself through as many free zones as possible before the coins run out.

---

## 4. Understand with Examples

### Example: catching two consecutive segments

With ascending segments from 2 to 5 and from 7 to 9, and a height of 4, starting right at position 2 lets the glider glide freely through the first segment, then spend 2 seconds of height crossing the small gap to reach position 7, arriving with height still remaining, and then glide freely through the second segment as well, before finally running out of height shortly afterward.

![Every second not spent inside a segment spends one unit of the height budget, and the total distance always equals height plus segment time.](../images/cf-1041d-glider/1786229076265-971406833.png)

*Every second not spent inside a segment spends one unit of the height budget, and the total distance always equals height plus segment time.*

### Example: a gap too large to cross

If the gap between two segments is large enough that crossing it alone would use up the entire remaining height budget, the glider would land exactly at the far edge of that gap, unable to actually enter the next segment, since landing happens the instant height reaches zero, and gliding through a segment while already on the ground is not allowed.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: the total flight distance always equals the starting height plus the total time spent inside ascending segments, regardless of where exactly the flight starts.  
>   
> Observation 2: only segments that can be reached one after another in a single unbroken run are ever worth including, since skipping around does not make sense when starting position is completely free to choose.  
>   
> Observation 3: to actually enter each next segment in a chosen run, the total gap distance between the segments included so far must remain strictly less than the height budget, since landing happens the instant height reaches exactly zero.  
>   
> Observation 4: finding the contiguous run of segments with the largest combined length, subject to this gap constraint, is a classic sliding window problem solvable in a single linear pass.

![Only a contiguous run of segments is worth flying through, and the gaps inside that run must stay strictly under the height budget.](../images/cf-1041d-glider/1786229079100-695962004.png)

*Only a contiguous run of segments is worth flying through, and the gaps inside that run must stay strictly under the height budget.*

This turns a problem that looks like it needs testing an enormous range of starting positions into sliding one window across the given segments.

---

## 6. Brute Force Solution

A more direct but hopelessly slow way to think about this is to try a huge range of possible starting positions, and for each one, simulate the entire flight second by second to measure the resulting distance.

### Step by step algorithm

- Consider every possible integer starting position across a wide enough range to cover every reasonable choice.
- For each starting position, simulate the flight one second at a time, checking whether the current position lies inside an ascending segment.
- Track the current height, decreasing it only during seconds not spent inside a segment, until it reaches zero.
- Record the resulting distance and keep the largest one found across every starting position tried.

![Simulating the flight for every possible starting position eventually finds the best answer, but both the range and the simulation length are far too large.](../images/cf-1041d-glider/1786229081125-271254355.png)

*Simulating the flight for every possible starting position eventually finds the best answer, but both the range and the simulation length are far too large.*

**python**

```python
def simulate(h, segments, start):
    def in_segment(x):
        for x1, x2 in segments:
            if x1 <= x < x2:
                return True
        return False

    height = h
    x = start
    while height > 0:
        if in_segment(x):
            x += 1
        else:
            x += 1
            height -= 1
    return x - start


def main():
    n, h = map(int, input().split())
    segments = [tuple(map(int, input().split())) for _ in range(n)]

    best = 0
    # trying every possible starting position across a huge coordinate
    # range and simulating second by second is correct but far too slow
    lo = segments[0][0] - h
    hi = segments[-1][1] + h
    for start in range(lo, hi + 1):
        best = max(best, simulate(h, segments, start))

    print(best)


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every possible starting position across a huge coordinate
// range, and simulating the flight second by second, is only shown
// conceptually here, since both the range and the simulation length
// can be far too large to ever finish.
public class Main {
    public static void main(String[] args) {
        // A real brute force would simulate the flight for every
        // candidate starting position and keep the longest distance.
        // See the optimized solution for the actual efficient approach.
    }
}
```

**cpp**

```cpp
// Trying every possible starting position across a huge coordinate
// range, and simulating the flight second by second, is only shown
// conceptually here, since both the range and the simulation length
// can be far too large to ever finish.
int main() {
    // A real brute force would simulate the flight for every
    // candidate starting position and keep the longest distance.
    // See the optimized solution for the actual efficient approach.
    return 0;
}
```

### Why the code is written this way

- Simulating the flight second by second directly matches the problem's own description, making correctness obvious.
- The range of reasonable starting positions and the length of each simulated flight can both be enormous given the constraints.
- This combination makes the total work far too large to ever finish in a reasonable amount of time.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely simulates the exact physical process described for every starting position tried.

> **Time and Space Complexity**
> 
> Time: O(range of starting positions times flight length), both of which can be extremely large given the constraints.  
> Space: O(1) extra per simulation.

With coordinates and height both allowed up to a billion, this direct simulation approach is far too slow to ever complete within a reasonable time limit.

---

## 8. Optimize the Solution

Instead of simulating every possible starting position, we compute each segment's length and the gap before the next one, then slide a window across the segments to find the contiguous run with the largest combined length whose internal gaps stay strictly under the height budget.

- Compute the length of every segment and the gap between every pair of consecutive segments.
- Maintain a sliding window over the segments, always representing a valid contiguous run that can actually be reached with height to spare.
- Grow the window by including the next segment whenever the total gap distance within the window would still remain strictly less than the height budget.
- Track the largest combined segment length seen across every window position, and add the starting height to it for the final answer.

---

## 9. Optimized Solution

### Dry run on the second sample

With segments of lengths 2, 1, 4, 1, and 3, and gaps of 4, 4, 5, and 4 between them, and a height of 10, sliding the window across the segments finds that the run consisting of the third, fourth, and fifth segments has internal gaps of 5 plus 4, which equals 9, strictly less than 10, allowing all three to be reached. Their combined length is 4 plus 1 plus 3, which is 8, giving a total distance of 10 plus 8, which is 18, matching the known correct answer.

### Why This Works

Since the total flight distance is always exactly the starting height plus the total time spent inside ascending segments, maximizing distance is exactly the same as maximizing the combined length of segments the glider manages to pass through. Because the flight always proceeds through segments in their given left to right order, only a contiguous run is ever relevant, and the sliding window correctly captures every such run whose internal gaps still leave enough height remaining to actually reach every included segment.

![Sliding a window across the segments, keeping the internal gaps strictly under the height budget, finds the best possible combined segment length.](../images/cf-1041d-glider/1786229083369-381553672.png)

*Sliding a window across the segments, keeping the internal gaps strictly under the height budget, finds the best possible combined segment length.*

### Code walkthrough

**python**

```python
def main():
    n, h = map(int, input().split())
    segments = [tuple(map(int, input().split())) for _ in range(n)]

    lengths = [x2 - x1 for x1, x2 in segments]
    gaps = [segments[i + 1][0] - segments[i][1] for i in range(n - 1)]

    best_length_sum = 0
    j = -1
    gap_sum = 0
    length_sum = 0

    for i in range(n):
        if j < i:
            j = i
            length_sum += lengths[i]

        # keep extending the window while the gaps inside it stay
        # strictly under the height budget, so every segment in the
        # window can actually still be reached with height to spare
        while j + 1 < n and gap_sum + gaps[j] < h:
            gap_sum += gaps[j]
            j += 1
            length_sum += lengths[j]

        best_length_sum = max(best_length_sum, length_sum)

        length_sum -= lengths[i]
        if j > i:
            gap_sum -= gaps[i]

    print(h + best_length_sum)


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        long h = sc.nextLong();
        long[] x1 = new long[n], x2 = new long[n];
        for (int i = 0; i < n; i++) { x1[i] = sc.nextLong(); x2[i] = sc.nextLong(); }

        long[] lengths = new long[n];
        long[] gaps = new long[Math.max(n - 1, 0)];
        for (int i = 0; i < n; i++) lengths[i] = x2[i] - x1[i];
        for (int i = 0; i < n - 1; i++) gaps[i] = x1[i + 1] - x2[i];

        long bestLengthSum = 0;
        int j = -1;
        long gapSum = 0, lengthSum = 0;

        for (int i = 0; i < n; i++) {
            if (j < i) { j = i; lengthSum += lengths[i]; }

            while (j + 1 < n && gapSum + gaps[j] < h) {
                gapSum += gaps[j];
                j++;
                lengthSum += lengths[j];
            }

            bestLengthSum = Math.max(bestLengthSum, lengthSum);

            lengthSum -= lengths[i];
            if (j > i) gapSum -= gaps[i];
        }

        System.out.println(h + bestLengthSum);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long h;
    cin >> n >> h;
    vector<long long> x1(n), x2(n);
    for (int i = 0; i < n; i++) cin >> x1[i] >> x2[i];

    vector<long long> lengths(n), gaps(max(n - 1, 0));
    for (int i = 0; i < n; i++) lengths[i] = x2[i] - x1[i];
    for (int i = 0; i < n - 1; i++) gaps[i] = x1[i + 1] - x2[i];

    long long bestLengthSum = 0;
    int j = -1;
    long long gapSum = 0, lengthSum = 0;

    for (int i = 0; i < n; i++) {
        if (j < i) { j = i; lengthSum += lengths[i]; }

        while (j + 1 < n && gapSum + gaps[j] < h) {
            gapSum += gaps[j];
            j++;
            lengthSum += lengths[j];
        }

        bestLengthSum = max(bestLengthSum, lengthSum);

        lengthSum -= lengths[i];
        if (j > i) gapSum -= gaps[i];
    }

    cout << (h + bestLengthSum) << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Since the sliding window only ever moves each boundary forward, never backward, the total work across the entire pass is proportional to the number of segments, which is already the minimum possible time relative to the size of the input.

> **Why There Is Nothing Left to Improve**
> 
> Every segment is only ever added to and removed from the window a constant number of times across the entire sliding window pass, which already matches the minimum possible work relative to the number of segments given.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate every starting position) | O(range times flight length) | O(1) extra per simulation | Correct but far too slow given the size of the coordinate range and height. |
| Optimized (sliding window over segments) | O(n) | O(n) | The expected answer, finding the best segment run in one linear pass. |

---

## 12. Key Takeaways

The core idea is that total flight distance always splits cleanly into a fixed height budget plus the total time spent inside segments, turning the search for a starting position into a search for the best contiguous run of segments.

### Common Mistakes

- Using a non strict comparison when checking whether the gaps within a window still fit the height budget, forgetting that landing happens exactly when height reaches zero.
- Forgetting that skipping a segment in the middle of an otherwise reachable run is never beneficial, since starting position is completely free to choose.
- Not resetting the window correctly when it falls behind the current segment being considered, leading to an incorrect combined length calculation.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Only a single segment given | The best answer simply adds that segment's length to the starting height. |
| A gap exactly equal to the height budget | That gap cannot actually be crossed with height remaining, so the next segment is excluded from that particular window. |
| Segments spaced very close together | Many segments can often be included in the same window, significantly increasing the total distance. |
| An extremely large height compared to all the gaps | The entire set of segments can typically be included in a single window. |

### Interview Tips

This problem is a strong test of recognizing that a physical simulation can often be replaced by a clean mathematical decomposition once the right invariant is spotted. Explaining why total distance always equals height plus segment time, and why the gap condition must be strict rather than allowing equality, shows careful, precise reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says do you need to simulate the flight second by second, think about what stays constant about the total distance no matter where the flight starts.  
> If they say why must the gap condition be strict, think about what physically happens the instant height reaches exactly zero.  
> If they say what if segments could overlap, think about how the gap and length calculations would need to change to handle that.

### Interview Follow up Questions

- How would you prove that only a contiguous run of segments is ever worth considering?
- How would the approach change if the glider could also gain height inside certain segments instead of just holding steady?
- What would happen if the glider needed to start from a fixed given position instead of being free to choose it?

### Pattern Connections

- Any problem where a fixed budget is spent across a sequence of segments, only some of which are free, and the goal is to maximize free usage.
- Sliding window problems where a window only ever needs to grow and shrink monotonically across a single linear pass.
- Problems where simulating a physical process can be replaced by a clean invariant relating total outcome to a small number of contributing factors.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time, sliding a window across the segments with each boundary moving forward only once, using O(n) space for the segment lengths and gaps.

---

## 13. Final Summary

- Pattern: slide a window across the segments, since only a contiguous run of them is ever worth using.
- Core Idea: total flight distance always equals the starting height plus the total time spent inside ascending segments, so maximizing distance means finding the contiguous run of segments with the largest combined length whose internal gaps stay strictly under the height budget.
- Time: O(n) for the optimized method, O(range times flight length) for the brute force method.
- Space: O(n) for the optimized method, O(1) extra per simulation for the brute force method.
- Most Important Observation: landing happens the instant height reaches exactly zero, so the gap condition between included segments must be strictly less than the height budget, not merely less than or equal to it.
- Interview Difficulty: intermediate, a clean example of replacing a physical simulation with a sliding window over a clean invariant.
- One line memory trick: distance is always height plus segment time, so slide a window to maximize the segment time.

---

# Practice in the code editor

## Problem

A plane is flying at a constant height of h meters above the ground, from the point (-10^9, h) to the point (10^9, h), parallel to the Ox axis.

A glider inside the plane can jump out at any moment when the plane's x coordinate is an integer. After jumping, he flies in the same direction as the plane, covering one unit of distance along Ox every second. Normally he also descends, so his height decreases by one unit every second.

There are n ascending air flows, each described by a segment [x_1, x_2] with x_1 < x_2. No two segments share any common point. While the glider is inside one of these segments he does not descend: his height stays the same, but he still moves one unit along Ox per second.

The glider stops as soon as his height becomes 0. After touching the ground he cannot glide through an ascending flow any more, even if one starts exactly at the landing point.

Find the maximum distance along the Ox axis between the point where the glider jumps out and the point where he lands, if he may choose any integer coordinate to jump from.

Input format: The first line contains two integers n and h, the number of ascending flows and the height of the plane. Each of the next n lines contains two integers x_1 and x_2, the endpoints of a flow. The segments are given in ascending order.

Output format: Print a single integer, the maximum distance the glider can cover.

## Examples

**Example 1**

```
Input:  n = 3, h = 4, flows = [[2,5],[7,9],[10,11]]
Output: 10
```

Jump at 2. The glider stays at height 4 until 5, descends to 2 by 7, stays until 9, descends to 1 by 10, stays until 11 and lands at 12. The distance is 12 - 2 = 10.
**Example 2**

```
Input:  n = 5, h = 10, flows = [[5,7],[11,12],[16,20],[25,26],[30,33]]
Output: 18
```

Jump at 16. The glider rides [16,20], descends 5 units by 25, rides [25,26], descends 4 units by 30, rides [30,33] and lands at 34. The distance is 34 - 16 = 18.
**Example 3**

```
Input:  n = 1, h = 1000000000, flows = [[1,1000000000]]
Output: 1999999999
```

Jump at 1, ride the flow for 999999999 units and then glide 1000000000 more units while descending, for a total of 1999999999.

## Constraints

- `1 <= n <= 2 * 10^5`
- `1 <= h <= 10^9`
- `1 <= x_1 < x_2 <= 10^9`
- `The segments do not intersect and are sorted in ascending order`

## Hints

<details><summary>Hint 1</summary>

Total distance always equals h plus the total time spent inside ascending segments passed through.

</details>

<details><summary>Hint 2</summary>

Only a contiguous run of segments is ever worth including, since the start position is completely free to choose.

</details>

<details><summary>Hint 3</summary>

Slide a window over the segments: the sum of gaps strictly between included segments must stay strictly less than h (landing happens exactly when height hits 0, so equality means the next segment can't be entered).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long h;
    cin >> n >> h;
    vector<long long> x1(n), x2(n);
    for (int i = 0; i < n; i++) cin >> x1[i] >> x2[i];

    // Write your solution here.
    // Slide a window over segments; sum of internal gaps must stay strictly < h.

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
        long h = sc.nextLong();
        long[] x1 = new long[n], x2 = new long[n];
        for (int i = 0; i < n; i++) { x1[i] = sc.nextLong(); x2[i] = sc.nextLong(); }

        // Write your solution here.
        // Slide a window over segments; sum of internal gaps must stay strictly < h.
    }
}

```

**python**

```python
def main():
    n, h = map(int, input().split())
    segments = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Slide a window over segments; sum of internal gaps must stay strictly < h.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, h] = lines[0].split(' ').map(Number);
const segments = lines.slice(1, 1 + n).map(l => l.split(' ').map(Number));

// Write your solution here.
// Slide a window over segments; sum of internal gaps must stay strictly < h.

```

## Sample test cases

**Test 1**

Input:

```
3 4
2 5
7 9
10 11
```

Expected output:

```
10
```
**Test 2**

Input:

```
5 10
5 7
11 12
16 20
25 26
30 33
```

Expected output:

```
18
```
**Test 3**

Input:

```
1 1000000000
1 1000000000
```

Expected output:

```
1999999999
```

