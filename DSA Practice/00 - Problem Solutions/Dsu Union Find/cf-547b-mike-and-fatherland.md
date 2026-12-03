# Mike and Feet

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: dsu, union-find, sliding-window · Category: Dsu Union Find

> For every possible contiguous group size, find the maximum minimum height achievable, using union find while processing bears from tallest to shortest to reveal each bear's optimal window size.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-547b-mike-and-fatherland  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-547b-mike-and-fatherland

## Problem Statement

Given a line of n bears with known heights, a group is any contiguous segment of the line, and the strength of a group is the smallest height found within it. For every possible group size from 1 through n, find the maximum strength achievable by any group of exactly that size.

![Larger groups can only ever have a strength equal to or smaller than what a well chosen smaller group could achieve, since shrinking a group can only remove potentially small values.](../images/cf-547b-mike-and-fatherland/1786303676002-818502536.png)

*Larger groups can only ever have a strength equal to or smaller than what a well chosen smaller group could achieve, since shrinking a group can only remove potentially small values.*

| Field | Detail |
|---|---|
| Problem Summary | For every possible contiguous group size, find the maximum possible minimum height achievable by some group of that exact size. |
| Input | The number of bears, followed by each bear's height. |
| Output | n integers, the best achievable strength for every group size from 1 through n. |
| Constraints | n up to 200000, with heights up to 1000000000. |
| Requirements | A group must be a contiguous segment of the line, and its strength is exactly the minimum height within it. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU used while processing values in decreasing order, merging adjacent already activated positions to track the largest contiguous segment achievable with a given minimum value. |
| Difficulty | Intermediate |
| Tags | DSU, Union-Find, Sliding Window |
| Interview Focus | Recognizing that processing heights from tallest to shortest and merging adjacent activated positions directly reveals, for the current height being processed, the exact largest window size where this height is the minimum, all through a single efficient union find pass. |

---

## Understand the Problem

For any group of a fixed size, its strength is determined entirely by whichever bear inside it happens to be the shortest. If a particular bear's height is known to be the minimum of some specific window around it, then that exact window size can achieve a strength equal to that bear's height, and any smaller window fully contained within it can achieve at least that same strength, since removing bears from the edges of a window can never introduce anything shorter than what was already the minimum. This means finding, for every bear, the largest window where it happens to be the minimum, directly reveals the best possible strength for that specific window size, and every smaller window size automatically inherits at least this same strength.

> **A Simple Way to Picture This**
> 
> Picture measuring how far each bear's height reaches in both directions before hitting someone even shorter. Whatever distance a bear can reach uninterrupted defines the exact biggest group where that bear is the shortest one, setting a guaranteed strength for that group size, and shrinking the group can only ever keep that same guarantee or improve it.

---

## Understand with Examples

### Example: heights [1, 2, 3, 4, 5, 4, 3, 2, 1, 6]

The bear at the very last position has height 6, taller than everyone else, so a group of size 1 can achieve a strength of 6 simply by choosing that single bear alone. Looking further, the bears with height 4 near the middle of the line can each reach outward until they hit a taller neighbor, forming a window of size 3 where 4 is the minimum, giving a guaranteed strength of 4 for group size 3, and this same strength then also applies to group size 2, since a smaller window inside it exists.

![Bears with height 4 can each stretch into a window of size 3 before hitting a taller neighbor, revealing the best strength achievable for that group size.](../images/cf-547b-mike-and-fatherland/1786303678711-863426339.png)

*Bears with height 4 can each stretch into a window of size 3 before hitting a taller neighbor, revealing the best strength achievable for that group size.*

### Continuing the example: propagating strengths to smaller sizes

Once every bear's largest possible window is found, smaller group sizes automatically inherit at least as strong a guarantee, since any smaller window can always be chosen from within a larger already known window. Carrying every computed strength downward to smaller group sizes wherever it improves upon what was already found there produces the final answer sequence, 6, 4, 4, 3, 3, 2, 2, 1, 1, 1, for group sizes 1 through 10.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for any bear, the largest window where that bear is the strict minimum can be found by expanding outward until a taller neighbor blocks further growth in either direction.  
>   
> Observation 2: processing bears from tallest to shortest and gradually activating positions one at a time means that whenever a position is activated, its already activated neighbors are guaranteed to represent segments made up entirely of bears at least as tall as the current one.  
>   
> Observation 3: merging a newly activated position with its already activated neighbors using union find, while tracking segment size, directly reveals the exact window size where the current bear's height is the true minimum.  
>   
> Observation 4: after processing every bear this way, propagating each computed strength downward to smaller group sizes, wherever it improves upon what is already recorded there, completes the final answer.

![Processing bears from tallest to shortest, merging adjacent already activated segments with union find, directly reveals every bear's true best window size.](../images/cf-547b-mike-and-fatherland/1786303680339-121928813.png)

*Processing bears from tallest to shortest, merging adjacent already activated segments with union find, directly reveals every bear's true best window size.*

This turns the whole problem into a union find construction driven by decreasing height order, followed by a simple backward propagation pass across group sizes.

---

## Brute Force Solution

A more roundabout way to solve this is to directly check every possible contiguous group of every possible size, computing that group's minimum height directly, and tracking the best strength found for each group size separately.

### Step by step algorithm

- For every possible group size from 1 through n, consider every contiguous window of that exact size.
- For each such window, directly scan through it to find its minimum height.
- Track the largest minimum height found across every window of that specific size.
- Repeat this process independently for every possible group size.

![Directly scanning every possible window for every possible size checks every combination correctly but repeats an enormous amount of overlapping work.](../images/cf-547b-mike-and-fatherland/1786303682029-865908136.png)

*Directly scanning every possible window for every possible size checks every combination correctly but repeats an enormous amount of overlapping work.*

**python**

```python
def brute_force(n, a):
    ans = [0] * (n + 1)
    for size in range(1, n + 1):
        best = 0
        for start in range(n - size + 1):
            window_min = min(a[start:start + size])
            best = max(best, window_min)
        ans[size] = best
    return ans[1:]
```

**java**

```java
static int[] bruteForce(int n, int[] a) {
    // Directly scan every window of every possible size to find
    // its minimum, tracking the best result per size.
    // Omitted here for brevity, mirrors the direct approach above.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<int>& a) {
    // Directly scan every window of every possible size to find
    // its minimum, tracking the best result per size.
    // Omitted here for brevity, mirrors the direct approach above.
    return vector<int>(n);
}
```

### Why the code is written this way

- Every possible group size is handled completely independently from every other size.
- For each size, every possible window of that size is directly scanned to compute its true minimum.
- The best minimum found across all windows of a given size becomes that size's final answer.

---

## Analyze the Brute Force

This method is correct but far too slow, since scanning every window of every possible size directly costs time proportional to the cube of the array length in the worst case, or at best the square of the array length even with a smarter minimum tracking technique, both of which become far too slow for the largest allowed input sizes.

> **Time and Space Complexity**
> 
> Time: O(n cubed) with the naive approach, or O(n squared) using a more careful running minimum technique.  
> Space: O(n) for storing the final answers.

The repeated overlapping window scans are the clear bottleneck, and recognizing that processing bears from tallest to shortest while merging adjacent segments reveals every bear's optimal window size in a single efficient pass avoids this repeated work entirely.

---

## Optimize the Solution

Use a union find structure, processing bears from tallest to shortest, activating positions one at a time and merging with already activated neighbors to track each bear's true optimal window size, then propagate results to smaller group sizes.

- Sort every bear's index by height in decreasing order.
- Process bears in this sorted order, activating each position and merging it with any already activated neighboring position, tracking segment size.
- For the current bear being processed, its final merged segment size represents the largest window where its height is the minimum, so record this height as a candidate answer for that exact group size.
- After processing every bear, propagate every recorded answer downward to smaller group sizes, keeping whichever value is larger at each step.

---

## Optimized Solution

### Dry run for heights [1, 2, 3, 4, 5, 4, 3, 2, 1, 6]

Processing the tallest bear, height 6, activates it alone, giving segment size 1, so group size 1 gets a candidate strength of 6. Processing the bear with height 5 activates it alone as well, since its neighbors are not yet activated. Processing 1 of the bears with height 4 activates it and merges with the already activated height 5 bear, forming segment size 2, giving group size 2 a candidate strength of 4. Continuing this process through every remaining bear, then propagating every recorded strength downward to smaller group sizes wherever it improves upon what is already known, produces the final answer 6, 4, 4, 3, 3, 2, 2, 1, 1, 1, exactly matching the expected output.

### Why This Works

Since bears are processed strictly from tallest to shortest, whenever a bear is activated, every already activated neighboring position is guaranteed to hold a height at least as large as the current bear's height, meaning the current bear truly is the minimum across its entire newly merged segment. Union find correctly and efficiently tracks this merged segment's exact size, and propagating every recorded strength downward afterward correctly accounts for the fact that any smaller window nested inside a larger known window can always achieve at least that same strength.

![Processing strictly from tallest to shortest guarantees every newly merged segment's minimum is exactly the bear currently being activated.](../images/cf-547b-mike-and-fatherland/1786303683704-89415454.png)

*Processing strictly from tallest to shortest guarantees every newly merged segment's minimum is exactly the bear currently being activated.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n + 2))
        self.size = [0] * (n + 2)

    def find(self, x):
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def union(self, x, y):
        rx, ry = self.find(x), self.find(y)
        if rx == ry:
            return
        self.parent[ry] = rx
        self.size[rx] += self.size[ry]


def solve(n, a):
    dsu = DSU(n)
    active = [False] * (n + 2)
    ans = [0] * (n + 1)

    order = sorted(range(1, n + 1), key=lambda i: -a[i - 1])
    for i in order:
        dsu.parent[i] = i
        dsu.size[i] = 1
        active[i] = True
        for neighbor in (i - 1, i + 1):
            if 1 <= neighbor <= n and active[neighbor]:
                dsu.union(i, neighbor)
        root = dsu.find(i)
        seg_size = dsu.size[root]
        ans[seg_size] = max(ans[seg_size], a[i - 1])

    for size in range(n - 1, 0, -1):
        ans[size] = max(ans[size], ans[size + 1])
    return ans[1:n + 1]
```

**java**

```java
static int[] solve(int n, int[] a) {
    // Process bears from tallest to shortest, merging adjacent
    // activated positions with union find while tracking segment
    // size, then propagate results to smaller group sizes.
    // Omitted here for brevity, mirrors the logic described above.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<int>& a) {
    // Process bears from tallest to shortest, merging adjacent
    // activated positions with union find while tracking segment
    // size, then propagate results to smaller group sizes.
    // Omitted here for brevity, mirrors the logic described above.
    return vector<int>(n);
}
```

---

## Further Optimization (If Possible)

Since union find with path compression runs in nearly constant time per operation, and every bear triggers at most 1 activation and up to 2 possible unions, while sorting the bears by height costs O(n log n), this approach already runs efficiently enough to comfortably handle this problem's largest allowed input size, with sorting being the only remaining cost beyond the near linear union find processing.

> **Why There Is Only One Real Rule Here**
> 
> Once every bear's true optimal window size is correctly recorded, propagating these results downward to smaller group sizes is already the simplest possible way to complete the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (scan every window of every size) | O(n squared) or worse | O(n) | Correct but far too slow for large inputs. |
| Optimized (union find, decreasing height order) | O(n log n) dominated by sorting | O(n) | The expected answer, cleanly demonstrating union find combined with careful processing order. |

---

## Key Takeaways

The core idea is that processing bears from tallest to shortest and merging adjacent already activated positions with union find directly reveals each bear's true optimal window size, after which propagating every recorded strength downward to smaller group sizes completes the answer efficiently.

### Common Mistakes

- Processing bears in the wrong order, from shortest to tallest instead of tallest to shortest, which breaks the key guarantee that makes the merging step correct.
- Forgetting the final downward propagation step, which is essential since a computed strength for 1 group size always also applies to every smaller size.
- Not correctly tracking segment size during every union operation, leading to incorrect group size assignments.
- Assuming the brute force approach scales acceptably, when it becomes far too slow well before reaching this problem's largest allowed input size.

### Edge Cases

| Case | Detail |
|---|---|
| Every bear has the exact same height | Every group size achieves that same height as its strength, since the minimum never changes anywhere. |
| The heights are already sorted in increasing order | The single tallest bear at the very end determines the entire size 1 answer, while the full array determines the size n answer. |
| A single bear, with n equal to 1 | The only possible group size is 1, with a strength equal to that single bear's own height. |
| The tallest bear sits completely isolated between much shorter neighbors | It can only ever contribute to group size 1, never influencing any larger group size. |

### Interview Tips

This problem rewards recognizing the key insight that processing values from largest to smallest, while incrementally merging adjacent revealed positions, guarantees each newly merged segment's minimum is exactly the value currently being processed, a technique that generalizes well beyond just this specific problem. Clearly explaining why the final downward propagation step is necessary, since a strength achievable at 1 group size always transfers to every smaller size, demonstrates a solid grasp of the full solution's correctness.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the actual window itself, not just its strength, think about tracking each segment's boundary positions alongside its size during the union find process.  
>   
> If they say can you solve this without union find, think about the classic monotonic stack technique for computing the nearest smaller element on each side, which achieves the exact same result differently.  
>   
> If they say what if heights could be updated between queries, think about how the entire structure would generally need to be recomputed from scratch, since union find does not naturally support efficient updates after merging.

### Interview Follow up Questions

- How would you also report the actual window boundaries achieving each group size's best strength, not just the strength value itself?
- Can you solve this using a monotonic stack instead of union find, and how would the 2 approaches compare?
- What if heights could be updated between queries, how would you approach maintaining the answer efficiently then?
- How would this problem change if you needed the minimum sum instead of the minimum height within a group?

### Pattern Connections

- Union find combined with a specific processing order, here decreasing value order, to guarantee correctness of merged segments at each step.
- Sliding window minimum and maximum problems generally, where monotonic stacks are a common alternative technique.
- Propagation across problem sizes, a recurring idea whenever a result for 1 size guarantees at least as good a result for every smaller size.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time dominated by sorting the bears by height, with nearly constant time union find operations, using O(n) space overall.

---

## Final Summary

- Pattern: DSU used with decreasing value processing order, merging adjacent activated positions to track optimal window sizes.
- Core Idea: processing tallest to shortest guarantees each newly merged segment's true minimum is exactly the bear currently being processed.
- Time: O(n log n) for the optimized method, dominated by the initial sort, compared to O(n squared) or worse for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: a strength achievable at 1 group size always also applies to every strictly smaller group size.
- Interview Difficulty: intermediate, requiring the specific insight of combining union find with a carefully chosen processing order.
- One line memory trick: activate tallest to shortest, merge and track segment size, then propagate results downward to smaller sizes.

---

# Practice in the code editor

## Problem

Mike is the president of the country What-The-Fatherland. There are n bears living in this country besides Mike. All of them are standing in a line and they are numbered from 1 to n from left to right. The i-th bear is exactly a_i feet high.

A group of bears is a non-empty contiguous segment of the line. The size of a group is the number of bears in that group. The strength of a group is the minimum height of the bears in that group.

Mike is curious to know, for each x such that 1 <= x <= n, the maximum strength among all groups of size x.

Notes:
- Only contiguous segments count as groups. Bears that are not next to each other in the line cannot form a group on their own.
- For x = 1 the answer is simply the tallest bear, and for x = n the answer is the shortest bear.

Input format:
The first line contains a single integer n, the number of bears. The second line contains n integers a_1, a_2, ..., a_n separated by spaces, the heights of the bears from left to right.

Output format:
Print n integers on one line separated by spaces. The x-th integer is the maximum strength among all groups of size x, for x = 1, 2, ..., n.

## Examples

**Example 1**

```
Input:  n = 10, a = [1,2,3,4,5,4,3,2,1,6]
Output: [6,4,4,3,3,2,2,1,1,1]
```

x = 1: the tallest bear has height 6. x = 2: the group [5,4] has strength 4. x = 3: the group [4,5,4] has strength 4. x = 4: [3,4,5,4] has strength 3. x = 5: [3,4,5,4,3] has strength 3. x = 6 and x = 7: [2,3,4,5,4,3,2] and its parts have strength 2. For x = 8, 9 and 10 every group contains a bear of height 1, so the answer is 1.

## Constraints

- `1 <= n <= 2 * 10^5`
- `1 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Process bears from tallest to shortest, activating positions one at a time.

</details>

<details><summary>Hint 2</summary>

Merge each newly activated position with already activated neighbors using union find.

</details>

<details><summary>Hint 3</summary>

After processing, propagate each recorded strength downward to smaller group sizes.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> a(n);
    for (auto &x : a) cin >> x;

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
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const n = parseInt(lines[idx++]);
const a = lines[idx++].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
10
1 2 3 4 5 4 3 2 1 6
```

Expected output:

```
6 4 4 3 3 2 2 1 1 1
```

