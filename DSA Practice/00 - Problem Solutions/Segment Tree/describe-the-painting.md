# Describe the Painting

Difficulty: **Intermediate** · Level 2 · 10 min read · Tags: prefix-sum, sweep-line · Category: Segment Tree

> Brute force to optimized: touching every unit position along the range versus a difference map at segment boundaries, sorted and swept once.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/describe-the-painting  
Code editor: https://algorithmxlr8.io/solve-dsa/describe-the-painting

## 1. Problem Statement

**Problem Summary:** There is a 1D line painted with segments, each [start, end, color], where overlapping segments have their colors summed together. Split the entire painted range into the fewest maximal non-overlapping pieces such that within each piece, the combined color is constant, and return each piece as [start, end, mixedColor].

![](../images/describe-the-painting/1785408510381-699879462.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | segments, a list of [start, end, color] triples |
| Output | A list of [start, end, mixedColor] pieces with no gaps or overlaps, and constant color within each |
| Goal | Compute the combined color at every point without checking every unit-length position directly |
| Constraints | 1 <= segments.length <= 100000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Overlapping segments ADD their colors together | A sweep-line difference map: +color at start, -color at end |
| The color only changes at a segment's start or end boundary | Only those boundary points are candidate split points; everything between two consecutive boundaries has a constant combined color |

---

## 3. Understand the Problem

Given overlapping colored segments (where overlap means the colors add together), determine the resulting combined color across the entire painted range, split into the fewest pieces of constant color.

> **Analogy: Mixing Overlapping Colored Light Beams on a Wall**
> 
> Picture several colored light beams shone onto a wall along a single line, where their colors ADD together wherever they overlap (like mixing light, not paint). The wall's appearance only changes right where a beam begins or ends; describing the wall means listing each stretch of constant combined color.

![](../images/describe-the-painting/1785408512397-399098430.png)

*Mark +color at start, -color at end; the running sum between two points gives that stretch's combined color*

---

## 4. Understand with Examples

### Example: segments = [[1,4,5],[4,7,7],[1,7,9]]

The combined result is [[1,4,14],[4,7,16]]: from 1 to 4, colors 5 and 9 combine to 14; from 4 to 7, colors 7 and 9 combine to 16.

---

## 5. How Should We Think?

Before checking every unit-length position along the line, notice that the combined color only changes at a segment's start or end, exactly the difference-array/sweep-line technique.

> 💡 **Building the Intuition**
> 
> Observation 1: A segment [start, end, color] contributes +color starting at "start" and -color starting at "end," exactly like the difference array technique used for range updates.  
>   
> Observation 2: Recording these marks in a map keyed by position, then sorting the distinct positions, identifies every point where the combined color could possibly change.  
>   
> Observation 3: Sweeping through these sorted positions while maintaining a running sum reconstructs the exact combined color across every stretch between two consecutive positions.  
>   
> Observation 4: Any stretch with a running sum of 0 represents an unpainted gap and should be skipped in the output.

This leads to marking each segment's start and end as difference-map entries, sorting the distinct positions, and sweeping through to emit a piece for every nonzero stretch.

---

## 6. Brute Force Solution

Conceptually, check every unit position along the entire range directly, summing the colors of every segment covering it.

### Step by step algorithm

- Determine the overall range covered by all segments.
- For every unit position in that range, sum the colors of every segment covering it directly.
- Group consecutive positions with the same combined color into output pieces.

**python**

```python
def split_painting(segments):
    min_x = min(s[0] for s in segments)
    max_x = max(s[1] for s in segments)
    colors = [0] * (max_x - min_x)
    for start, end, color in segments:
        for x in range(start, end):                 # touch every unit position directly
            colors[x - min_x] += color

    result = []
    i = 0
    while i < len(colors):
        if colors[i] == 0:
            i += 1
            continue
        j = i
        while j < len(colors) and colors[j] == colors[i]:
            j += 1
        result.append([min_x + i, min_x + j, colors[i]])
        i = j
    return result
```

**java**

```java
// Touching every unit position directly is impractical for the given constraints
// (ranges can span up to 10^9); shown only to illustrate the brute-force IDEA.
public class Main {
    // See Python for the conceptual algorithm: sum colors at every unit position,
    // then group consecutive equal, nonzero values into output pieces.
}
```

**cpp**

```cpp
// Touching every unit position directly is impractical for the given constraints
// (ranges can span up to 10^9); shown only to illustrate the brute-force IDEA.
// See Python for the conceptual algorithm: sum colors at every unit position,
// then group consecutive equal, nonzero values into output pieces.
```

### Why the code is written this way

- Every unit position in the overall range is touched directly, summing every covering segment's color.
- With coordinates potentially up to a billion, this is only feasible when the range itself is small.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(range times segments.length) in the worst case.  
> **Space:** O(range) for the per-position color array.

**Limitation:** the combined color only ever changes at a segment boundary, so touching every unit position, most of which see no change at all, is unnecessary and impractical for large coordinate ranges.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why touching every position is wasteful: the combined color is constant between any two consecutive segment boundaries; only those boundaries themselves need to be considered.  
>   
> What replaces it: a difference map keyed by position, marking +color at every segment's start and -color at every end.  
>   
> How to reconstruct the pieces: sort the distinct positions in the map, sweep through them maintaining a running sum, and emit a piece [current position, next position, running sum] whenever that sum is nonzero.  
>   
> The core idea: mark segment boundaries in a difference map, sort just those positions, and sweep once to emit every constant-color piece.

For every segment [start, end, color], add color to a map entry at start, and subtract it from the entry at end. Sort the map's distinct positions. Sweep through them, maintaining a running sum; between each pair of consecutive positions, if the running sum is nonzero, emit [current position, next position, sum] as an output piece.

---

## 9. Optimized Solution

### Dry run for segments = [[1,4,5],[4,7,7],[1,7,9]]

| Position | Difference map entry | Running sum | Piece emitted |
|---|---|---|---|
| 1 | +5, +9 = +14 | 14 | [1,4,14] (up to next position 4) |
| 4 | -5, +7 = +2 | 16 | [4,7,16] (up to next position 7) |
| 7 | -7, -9 = -16 | 0 | nothing (end of range) |

![](../images/describe-the-painting/1785408515308-464413567.png)

*Optimized flow: difference map at boundaries, sort, sweep, emit nonzero pieces*

**python**

```python
def split_painting(segments):
    diff = {}
    for start, end, color in segments:
        diff[start] = diff.get(start, 0) + color        # color begins here
        diff[end] = diff.get(end, 0) - color              # color ends here

    points = sorted(diff.keys())
    result = []
    running = 0
    for i in range(len(points)):
        running += diff[points[i]]
        if i + 1 < len(points) and running > 0:
            result.append([points[i], points[i + 1], running])
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<long[]> splitPainting(int[][] segments) {
        TreeMap<Long, Long> diff = new TreeMap<>();
        for (int[] seg : segments) {
            diff.merge((long) seg[0], (long) seg[2], Long::sum);     // color begins here
            diff.merge((long) seg[1], -(long) seg[2], Long::sum);    // color ends here
        }
        List<Long> points = new ArrayList<>(diff.keySet());
        List<long[]> result = new ArrayList<>();
        long running = 0;
        for (int i = 0; i < points.size(); i++) {
            running += diff.get(points.get(i));
            if (i + 1 < points.size() && running > 0) {
                result.add(new long[]{points.get(i), points.get(i + 1), running});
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

vector<array<long long,3>> splitPainting(vector<array<int,3>>& segments) {
    map<long long, long long> diff;
    for (auto& seg : segments) {
        diff[seg[0]] += seg[2];                            // color begins here
        diff[seg[1]] -= seg[2];                             // color ends here
    }
    vector<long long> points;
    for (auto& [pos, delta] : diff) points.push_back(pos);

    vector<array<long long,3>> result;
    long long running = 0;
    for (size_t i = 0; i < points.size(); i++) {
        running += diff[points[i]];
        if (i + 1 < points.size() && running > 0) {
            result.push_back({points[i], points[i + 1], running});
        }
    }
    return result;
}
```

### Why This Works

Marking +color at a segment's start and -color at its end means a running sum swept across sorted positions correctly reflects the combined color at every point, since each segment's contribution is included exactly between its start and end. Since the combined color cannot change except at one of these marked boundaries, sweeping through only the distinct marked positions (not every unit position) correctly identifies every constant-color piece.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), sorting the O(n) distinct boundary positions.  
> **Space:** O(n) for the difference map.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (touch every unit position) | O(range times segments.length) | O(range) | Impractical for large coordinate ranges. |
| Optimized (difference map, sort, sweep) | O(n log n) | O(n) | The expected answer, independent of the coordinate range size. |

---

## 11. Key Takeaways

Describe the Painting is a direct application of the sweep-line difference technique: mark only where color changes (segment boundaries), sort those marks, and sweep once to reconstruct every constant piece, entirely independent of how large the coordinate values themselves are.

### Common Mistakes

- Forgetting to skip stretches where the running sum is 0 (unpainted gaps), which should not appear in the output.
- Using an array indexed by raw coordinate value instead of a sorted map of only the boundary positions, which fails for large coordinate ranges.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Segments with no overlap at all | Each segment becomes its own piece with its original color. |
| A gap between painted segments | That gap is simply excluded from the output (running sum of 0). |

### Interview Tips

Recognizing this as a sweep-line/difference-array problem, "mark where color changes, not every position," is the key insight to state clearly before coding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"coordinates can be huge, how do you avoid an array over the whole range"**, think: a difference map keyed only by segment boundary positions, swept in sorted order.

### Interview Follow-up Questions

- How would you support adding or removing segments dynamically, one at a time, and re-querying the painting?
- How does this compare to My Calendar III, which uses the same sweep-line difference technique for counting overlaps instead of summing colors?

### Pattern Connections

- Range Addition and Corporate Flight Bookings, the same difference-array idea applied to plain numeric sums instead of color mixing.
- My Calendar III, the same sweep-line technique applied to counting overlaps.

> **Complexity Summary**
> 
> The brute force runs in O(range times segments.length) time and O(range) space. The optimized difference-map sweep runs in O(n log n) time and O(n) space, independent of the coordinate range.

---

## 12. Final Summary

- **Pattern:** a sweep-line difference map, marking color changes only at segment boundaries.
- **Core Idea:** mark +color at each segment's start and -color at its end; sort the distinct boundary positions and sweep once, emitting a piece for every nonzero stretch.
- **Time:** O(range times segments.length) for the brute force, O(n log n) for the optimized approach.
- **Space:** O(range) for the brute force, O(n) for the optimized approach.
- **Most Important Observation:** the combined color only changes at segment boundaries, making a difference map over just those points sufficient, regardless of the coordinate range.
- **Interview Difficulty:** a clean sweep-line application once the difference-array framing is recognized.
- **One line memory trick:** difference map at boundaries, sort, sweep, emit nonzero stretches.

---

# Practice in the code editor

## Problem

There is a long and thin painting that can be represented by a number line. The painting was painted with multiple overlapping segments where each segment was painted with a unique color. You are given a 2D integer array segments, where segments[i] = [starti, endi, colori] represents the half closed segment [starti, endi) with colori as the color.

The colors in the overlapping segments of the painting were mixed when it was painted. When two or more colors mix, they form a new color that can be represented as a set of mixed colors.
- For example, if colors 2, 4, and 6 are mixed, then the resulting mixed color is {2,4,6}.

For the sake of simplicity, you should only output the sum of the elements in the set rather than the full set.

You want to describe the painting with the minimum number of non overlapping half closed segments of these mixed colors. These segments can be represented by the 2D array painting where painting[j] = [leftj, rightj, mixj] describes a half closed segment [leftj, rightj) with the mixed color sum of mixj.
- For example, the painting created with segments = [[1,4,5],[1,7,7]] can be described by painting = [[1,4,12],[4,7,7]] because [1,4) is mixed with colors {5,7} and has a sum of 12, and [4,7) is mixed with colors {7} and has a sum of 7.

Return the 2D array painting describing the finished painting (excluding any parts that are not painted). A new piece starts at every point where the set of colors changes, so two neighbouring pieces with different color sets stay separate even if their sums are equal.

A half closed segment [a, b) is the section of the number line between points a and b including point a and not including point b.

Input format: the first line contains n, the number of segments. Each of the next n lines contains three integers start end color.

Output format: print each piece of the painting on its own line as three integers left right mix separated by spaces. LeetCode accepts any order; here the pieces must be printed in increasing order of left.

## Examples

**Example 1**

```
Input:  segments = [[1,4,5],[4,7,7],[1,7,9]]
Output: 1 4 14
4 7 16
```

The painting can be described as follows: [1,4) is colored {5,9} (with a sum of 14) from the first and third segments, and [4,7) is colored {7,9} (with a sum of 16) from the second and third segments.

## Constraints

- `1 <= segments.length <= 2 * 10^4`
- `segments[i].length == 3`
- `1 <= starti < endi <= 10^5`
- `1 <= colori <= 10^9`
- `Each colori is distinct.`

## Hints

<details><summary>Hint 1</summary>

Mark +color at each segment's start and -color at its end, in a map keyed by position.

</details>

<details><summary>Hint 2</summary>

Sort the distinct positions in that map.

</details>

<details><summary>Hint 3</summary>

Sweep through, maintaining a running sum, and emit a piece for every stretch where the sum is nonzero.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<array<long long,3>> segments(n);
    for (auto& s : segments) cin >> s[0] >> s[1] >> s[2];

    // Write your solution here.
    // Print each resulting piece as "start end color", one per line.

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
        long[][] segments = new long[n][3];
        for (int i = 0; i < n; i++) { segments[i][0] = sc.nextLong(); segments[i][1] = sc.nextLong(); segments[i][2] = sc.nextLong(); }

        // Write your solution here.
        // Print each resulting piece as "start end color", one per line.
    }
}

```

**python**

```python
def main():
    n = int(input())
    segments = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print each resulting piece as "start end color", one per line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const segments = [];
for (let i = 1; i <= n; i++) segments.push(data[i].split(/\s+/).map(Number));

// Write your solution here.
// Print each resulting piece as "start end color", one per line.

```

## Sample test cases

**Test 1**

Input:

```
3
1 4 5
4 7 7
1 7 9
```

Expected output:

```
1 4 14
4 7 16
```

