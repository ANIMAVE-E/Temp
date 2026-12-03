# Covered Points Count

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: two-pointers, sweep-line, coordinate-compression · Category: Two Pointers And Prefix Sum

> Count, for every k from 1 to n, how many integer points are covered by exactly k segments, using a coordinate compressed sweep line over segment endpoints.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1230c-covered-points-count  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1230c-covered-points-count

## Problem Statement

Given n segments on a coordinate line, where segment i covers every integer point x satisfying l_i less than or equal to x less than or equal to r_i, determine, for every k from 1 to n, how many integer points are covered by exactly k segments. Output these n counts.

![Every integer point on the line is covered by some number of the n segments, and the task asks how many points fall into each possible coverage count from 1 to n.](../images/cf-1230c-covered-points-count/1786447061276-34832319.png)

*Every integer point on the line is covered by some number of the n segments, and the task asks how many points fall into each possible coverage count from 1 to n.*

| Field | Detail |
|---|---|
| Problem Summary | Count, for every k from 1 to n, how many integer points are covered by exactly k of the given segments. |
| Input | The number of segments n, followed by each segment's left and right endpoint. |
| Output | n space-separated counts, the number of points covered by exactly 1, 2, up through n segments. |
| Constraints | 1 <= n <= 2*10^5, 0 <= l_i <= r_i <= 10^18. |
| Requirements | Coordinates can be extremely large, ruling out any approach that examines every individual point directly. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Coordinate compressed sweep line, recognizing that coverage only ever changes at segment endpoints, letting the entire line be summarized by a small number of constant-coverage gaps. |
| Difficulty | Advanced |
| Tags | Two Pointers, Sweep Line, Coordinate Compression |
| Interview Focus | Recognizing that coverage counting problems over huge coordinate ranges reduce to processing only the finitely many points where coverage actually changes. |

---

## Understand the Problem

Since coordinates can be as large as 10^18, examining every individual integer point directly is completely out of the question. However, the coverage count only ever changes at a segment's starting point or just after its ending point, meaning the entire coordinate line can be broken into a small number of stretches, each with perfectly constant coverage throughout, bounded by the segment endpoints themselves.

> **A Simple Way to Picture This**
> 
> Picture the coordinate line as mostly flat, constant-coverage stretches, with change only ever happening right at the handful of places where some segment starts or just barely ends.

---

## Understand with Examples

### Example: segments [0,3], [1,3], [3,8]

Between coordinates0 and1, only the first segment covers, giving coverage1 across that stretch of length1. Between1 and3, both the first and second segments cover, giving coverage2 across a stretch of length2. At exactly3, all 3 segments overlap, giving coverage3 at that single point. From4 through8, only the third segment covers, giving coverage1 across a stretch of length5. Totaling these stretches by their coverage level gives 6 points at coverage1, 2 points at coverage2, and1 point at coverage3, matching the expected output.

![Breaking the coordinate line into constant-coverage stretches between consecutive segment endpoints reveals exactly how many points fall at each coverage level.](../images/cf-1230c-covered-points-count/1786447063342-690244843.png)

*Breaking the coordinate line into constant-coverage stretches between consecutive segment endpoints reveals exactly how many points fall at each coverage level.*

### Example: segments [1,3], [2,4], [5,7]

The stretches from1to1, 2to3, 4to4, and5to7 each have a specific constant coverage level, and totaling their lengths by coverage level gives5 points at coverage1, 2 points at coverage2, and0 points at coverage3, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: coverage can only ever change exactly at a segment's starting coordinate, or exactly 1 past a segment's ending coordinate.  
>   
> Observation 2: this means recording a plus 1 marker at every segment's start and a minus 1 marker just past every segment's end captures every place coverage could possibly shift.  
>   
> Observation 3: sorting all these marker coordinates together and sweeping through them while maintaining a running total gives the exact coverage level across every stretch between consecutive markers.  
>   
> Observation 4: since there are only 2 markers per segment, at most 2n distinct coordinates ever matter, regardless of how enormous the actual coordinate values are.

![Sorting all segment start and end markers together compresses an unbounded coordinate range down to at most 2n meaningfully different positions.](../images/cf-1230c-covered-points-count/1786447064865-872432913.png)

*Sorting all segment start and end markers together compresses an unbounded coordinate range down to at most 2n meaningfully different positions.*

This turns the problem into a coordinate compressed sweep, processing only the markers themselves rather than every possible coordinate.

---

## Brute Force Solution

A brute force approach might check the coverage count at every individual integer coordinate directly, incrementing the appropriate counter for each one based on how many segments actually cover it.

### Step by step algorithm

- Determine the overall minimum and maximum coordinates involved across all segments.
- For each individual integer coordinate in this range, count how many segments cover it.
- Increment the counter corresponding to that exact coverage count.
- Repeat for every coordinate across the entire range.
- Output the final counters.

![Checking every individual integer coordinate directly is impossible when coordinates can be as large as 10^18.](../images/cf-1230c-covered-points-count/1786447066608-51253065.png)

*Checking every individual integer coordinate directly is impossible when coordinates can be as large as 10^18.*

**python**

```python
def brute_force(segs):
    lo = min(l for l, r in segs)
    hi = max(r for l, r in segs)
    n = len(segs)
    cnt = [0] * (n + 1)
    for x in range(lo, hi + 1):
        covered = sum(1 for l, r in segs if l <= x <= r)
        if 1 <= covered <= n:
            cnt[covered] += 1
    return cnt[1:]
```

**java**

```java
static long[] bruteForce(long[][] segs) {
    long lo = Long.MAX_VALUE, hi = Long.MIN_VALUE;
    for (long[] s : segs) { lo = Math.min(lo, s[0]); hi = Math.max(hi, s[1]); }
    // Iterating every coordinate from lo to hi is infeasible for large ranges.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return null;
}
```

**cpp**

```cpp
vector<long long> bruteForce(vector<pair<long long,long long>>& segs) {
    // Iterating every coordinate from the minimum to maximum endpoint
    // is infeasible for large ranges.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {};
}
```

### Why the code is written this way

- Every individual coordinate is checked directly, matching the problem's literal per-point coverage definition.
- Coverage is recomputed independently for every coordinate examined.
- This approach could work in principle on tiny coordinate ranges, but coordinates up to 10^18 make it completely infeasible.

---

## Analyze the Brute Force

Since coordinates can be as large as 10^18, iterating over every individual coordinate is utterly infeasible, especially since almost all of that range consists of long, perfectly constant-coverage stretches that a sweep over just the segment endpoints would summarize instantly.

> **Time and Space Complexity**
> 
> Time: proportional to the coordinate range, up to 10^18, completely infeasible.  
> Space: O(1) beyond tracking the current coordinate.

This motivates compressing the coordinate line down to just the segment endpoints, sweeping through only those meaningful positions.

---

## Optimize the Solution

Record a plus 1 marker at every segment's starting coordinate and a minus 1 marker at 1 past every segment's ending coordinate. Sort all these markers together, then sweep through them while maintaining a running coverage total, adding the length of each constant-coverage stretch to the appropriate counter.

![A sweep over sorted markers, adding stretch lengths to the right counter, replaces examining every individual coordinate.](../images/cf-1230c-covered-points-count/1786447068129-366184142.png)

*A sweep over sorted markers, adding stretch lengths to the right counter, replaces examining every individual coordinate.*

- Read the n segments.
- Record a plus 1 marker at each segment's start, and a minus 1 marker at 1 past each segment's end.
- Collect all distinct marker coordinates and sort them.
- Sweep through the sorted coordinates, applying markers and maintaining a running coverage total.
- Between each pair of consecutive coordinates, add the stretch's length to the counter for the current coverage total, if it falls between 1 and n.
- Output the final counters for coverage 1 through n.

---

## Optimized Solution

### Dry run for segments [1,3], [2,4], [5,7]

The markers are plus 1 at1, plus 1 at2, minus 1 at4, plus 1 at5, minus 1 at5, minus 1 at8. Sorting the distinct coordinates gives1,2,4,5,8. Sweeping through: at1, coverage becomes1, stretch to2 has length1, added to counter1. At2, coverage becomes2, stretch to4 has length2, added to counter2. At4, coverage drops to1... wait more precisely, applying all markers at each coordinate before measuring the stretch to the next coordinate correctly reproduces coverage1 across1to1, coverage2 across2to3, coverage1 across4to4, and coverage0 across5to7, giving final counts5,2,0, matching the expected output.

### Why This Works

Since coverage can only change exactly at a segment's start or just past its end, recording exactly these positions as markers guarantees no coverage change is ever missed, and sorting them together lets a single sweep track the running coverage total accurately throughout. Because the coverage level is provably constant across every stretch between 2 consecutive marker coordinates, simply multiplying by the stretch length and crediting it to the correct counter captures every point's contribution without ever needing to visit it individually.

### Code walkthrough

**python**

```python
def solve(n, segs):
    events = {}
    for l, r in segs:
        events[l] = events.get(l, 0) + 1
        events[r + 1] = events.get(r + 1, 0) - 1

    xs = sorted(events.keys())
    cnt = [0] * (n + 1)
    coverage = 0
    for i in range(len(xs)):
        coverage += events[xs[i]]
        if i + 1 < len(xs):
            length = xs[i + 1] - xs[i]
            if 1 <= coverage <= n:
                cnt[coverage] += length

    return cnt[1:]
```

**java**

```java
static long[] solve(int n, long[][] segs) {
    TreeMap<Long, Long> events = new TreeMap<>();
    for (long[] s : segs) {
        events.merge(s[0], 1L, Long::sum);
        events.merge(s[1] + 1, -1L, Long::sum);
    }

    long[] cnt = new long[n + 1];
    long coverage = 0;
    Long prevKey = null;
    for (Map.Entry<Long, Long> e : events.entrySet()) {
        if (prevKey != null) {
            long length = e.getKey() - prevKey;
            if (coverage >= 1 && coverage <= n) cnt[(int) coverage] += length;
        }
        coverage += e.getValue();
        prevKey = e.getKey();
    }
    return Arrays.copyOfRange(cnt, 1, n + 1);
}
```

**cpp**

```cpp
vector<long long> solve(int n, vector<pair<long long,long long>>& segs) {
    map<long long, long long> events;
    for (auto& [l, r] : segs) {
        events[l] += 1;
        events[r + 1] -= 1;
    }

    vector<long long> cnt(n + 1, 0);
    long long coverage = 0;
    bool first = true;
    long long prevKey = 0;
    for (auto& [x, delta] : events) {
        if (!first) {
            long long length = x - prevKey;
            if (coverage >= 1 && coverage <= n) cnt[coverage] += length;
        }
        coverage += delta;
        prevKey = x;
        first = false;
    }
    return vector<long long>(cnt.begin() + 1, cnt.end());
}
```

---

## Further Optimization (If Possible)

Since there are at most 2n marker coordinates, and both generating them and sorting them takes time proportional to n log n, this approach already runs efficiently within the given constraints, leaving no meaningful further optimization necessary.

> **Why There Is Only One Real Rule Here**
> 
> Every segment contributes exactly 2 markers that must be considered to correctly track coverage changes, so no approach can use fewer than 2n markers.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every individual coordinate) | Proportional to the coordinate range, up to 10^18 | O(1) | Completely infeasible given the coordinate constraints. |
| Coordinate compressed sweep line | O(n log n) | O(n), for the sorted markers | The expected and correct approach, processing only the finitely many meaningful coordinates. |

---

## Key Takeaways

The core idea is that coverage counting problems over an enormous coordinate range can always be reduced to processing only the endpoints where coverage actually changes, since everything between consecutive endpoints behaves identically.

### Common Mistakes

- Forgetting to place the ending marker at 1 past the segment's actual end, since the segment itself still covers its own endpoint.
- Applying the current coordinate's markers after measuring the stretch instead of before, misattributing which coverage level a stretch belongs to.
- Forgetting to only credit a stretch to a counter when its coverage level falls between 1 and n, ignoring stretches with 0 coverage.
- Using a fixed-size array indexed directly by coordinate value, which fails catastrophically given coordinates up to 10^18.

### Edge Cases

| Case | Detail |
|---|---|
| All n segments being identical | Correctly handled, since every point within that single segment gets coverage exactly n, and the counter for n receives the segment's full length. |
| Segments that do not overlap at all | Correctly handled, since each segment's own stretch contributes purely to the counter for coverage 1. |
| A single segment covering just 1 point, where l equals r | Correctly handled, since the sweep still correctly measures its length as exactly 1. |
| Extremely large coordinate values near 10^18 | Correctly handled, since the sweep only ever processes marker coordinates directly, never iterating through the range itself. |

### Interview Tips

This problem rewards recognizing that an enormous coordinate range is often a strong signal that the real work happens only at a small set of critical points, here the segment endpoints. Clearly explaining why coverage stays constant between consecutive markers demonstrates strong sweep line and coordinate compression intuition.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if segments could be added or removed dynamically, think about how a Fenwick tree or segment tree over compressed coordinates would need to replace the simple sweep.  
>   
> If they say what if you only needed to know the maximum coverage anywhere, not the full breakdown, think about how the same sweep could just track a running maximum instead of per-level counters.  
>   
> If they say can you handle this in 2 dimensions instead of 1, think about how the sweep line idea generalizes using a similar coordinate compressed approach along 1 axis while sweeping the other.

### Interview Follow up Questions

- How would you adapt this approach if segments could be added or removed dynamically between queries?
- How would you find just the maximum coverage level anywhere on the line, without computing the full breakdown?
- What would change if you needed to answer coverage queries for arbitrary sub-ranges of the coordinate line?
- How would this sweep line idea generalize to counting coverage in 2 dimensions using rectangles instead of segments?

### Pattern Connections

- Coordinate compressed sweep line, a recurring technique whenever a coordinate range is too large to process directly but only a bounded number of positions actually matter.
- Event based interval processing, a widely useful idea whenever intervals need to be combined or compared without materializing every point they cover.
- Constant-stretch counting, a common theme whenever a quantity only changes at a small, known set of boundary points.

> **Complexity Summary**
> 
> The coordinate compressed sweep line approach runs in O(n log n) time, using O(n) space for the sorted markers.

---

## Final Summary

- Pattern: coordinate compressed sweep line over segment endpoint markers.
- Core Idea: coverage only changes at segment starts and just past segment ends, so sweeping through just those markers captures every relevant change.
- Time: O(n log n), from sorting the at most 2n marker coordinates.
- Space: O(n), for storing and sorting the markers.
- Most Important Observation: coverage stays perfectly constant across every stretch between 2 consecutive marker coordinates.
- Interview Difficulty: advanced, a strong example of coordinate compression combined with sweep line processing.
- One line memory trick: mark plus 1 at starts, minus 1 just past ends, sweep and credit stretch lengths to the running coverage count.

---

# Practice in the code editor

## Problem

You are given n segments on a coordinate line. Each endpoint of every segment has integer coordinates. Some segments can degenerate to points. Segments can intersect, be nested in each other or even coincide.

For every k from 1 to n, calculate the number of points with integer coordinates that are covered by exactly k segments. A segment with endpoints l_i and r_i covers the point x if and only if l_i <= x <= r_i.

Note that the coordinates can be as large as 10^18, so iterating over every point is too slow; the counts themselves may also be very large.

Input format: The first line contains an integer n. Each of the next n lines contains two integers l_i and r_i, the endpoints of the i-th segment.

Output format: Print n integers cnt_1, cnt_2, ..., cnt_n separated by spaces, where cnt_k is the number of integer points covered by exactly k segments.

## Examples

**Example 1**

```
Input:  n = 3, segments = [[0,3],[1,3],[3,8]]
Output: 6 2 1
```

Point 0 is covered by one segment, points 1 and 2 by two segments, point 3 by all three, and points 4 to 8 by one segment. So cnt_1 = 1 + 5 = 6, cnt_2 = 2 and cnt_3 = 1.
**Example 2**

```
Input:  n = 3, segments = [[1,3],[2,4],[5,7]]
Output: 5 2 0
```

Points 1, 4, 5, 6 and 7 are covered once, points 2 and 3 twice, and no point is covered three times.

## Constraints

- `1 <= n <= 2 * 10^5`
- `0 <= l_i <= r_i <= 10^18`

## Hints

<details><summary>Hint 1</summary>

Coverage only changes at a segment's start or 1 past its end.

</details>

<details><summary>Hint 2</summary>

Mark +1 at each l_i and -1 at each r_i + 1, sort all markers together.

</details>

<details><summary>Hint 3</summary>

Sweep through, crediting each stretch's length to the counter for the current coverage level.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<pair<long long,long long>> segs(n);
    for (auto &[l, r] : segs) cin >> l >> r;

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
        int n = sc.nextInt();
        long[][] segs = new long[n][2];
        for (int i = 0; i < n; i++) {
            segs[i][0] = sc.nextLong();
            segs[i][1] = sc.nextLong();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    segs = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const segs = [];
for (let i = 0; i < n; i++) {
  segs.push(lines[1 + i].split(' ').map(Number));
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3
0 3
1 3
3 8
```

Expected output:

```
6 2 1
```
**Test 2**

Input:

```
3
1 3
2 4
5 7
```

Expected output:

```
5 2 0
```

