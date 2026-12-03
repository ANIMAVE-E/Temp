# Woodcutters

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: greedy, sorting, simulation · Category: Greedy

> Determine the maximum number of trees that can be felled left or right without overlapping occupied regions, using a greedy left to right sweep with a single running boundary value.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-545c-woodcutters  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-545c-woodcutters

## Problem Statement

A number of trees stand along a road at given coordinates, each with its own height. Every tree can be felled to the left, felled to the right, or left standing. A tree felled to the left occupies the segment from its coordinate minus its height to its coordinate. A tree felled to the right occupies the segment from its coordinate to its coordinate plus its height. A standing tree occupies only its own single coordinate point. A tree can only be felled if the segment it would occupy does not overlap with any other tree's currently occupied space. Determine the maximum number of trees that can be felled.

![Deciding for each tree, from left to right, whether to fell it left, fell it right, or leave it standing, maximizing the total number felled without any overlaps.](../images/cf-545c-woodcutters/1786357849965-56450500.png)

*Deciding for each tree, from left to right, whether to fell it left, fell it right, or leave it standing, maximizing the total number felled without any overlaps.*

| Field | Detail |
|---|---|
| Problem Summary | Determine the maximum number of trees that can be felled, left or right, without any 2 occupied regions overlapping. |
| Input | The coordinate and height of every tree, given in ascending order of coordinate. |
| Output | The maximum number of trees that can be felled. |
| Constraints | Up to 100000 trees, with coordinates and heights bounded within a large but manageable range. |
| Requirements | No 2 occupied regions, whether points or segments, may overlap, and trees are processed in ascending coordinate order. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy left to right sweep, always preferring to fell each tree to the left first since that never affects any tree further to the right, falling back to felling right only when it provably cannot conflict with the very next tree. |
| Difficulty | Intermediate |
| Tags | Greedy, Sorting, Simulation |
| Interview Focus | Recognizing that felling a tree to the left only ever depends on the rightmost boundary already claimed by previous decisions, while felling to the right must additionally guarantee no conflict with the very next tree's original position, since that tree's own decision has not yet been made. |

---

## Understand the Problem

Since trees are given in ascending coordinate order, processing them from left to right allows each decision to depend only on a single running value, the rightmost coordinate already claimed by previous decisions. Felling a tree to the left is always the most attractive option when possible, since it extends only into already resolved space to the left and never risks conflicting with any tree that comes later. Felling to the right is riskier, since it extends into space that the next, not yet decided, tree might need, so this option is only safe when it can be verified not to reach as far as that next tree's own original coordinate.

> **A Simple Way to Picture This**
> 
> Picture walking through the trees from left to right, always trying to tip each tree backward into space you have already secured, and only tipping it forward into new space when you can be certain it will not bump into the very next tree still standing there.

---

## Understand with Examples

### Example: trees at coordinates 1, 2, 5, 10, 19 with heights 2, 1, 10, 9, 1

The 1st tree fells left into completely open space to its left, succeeding immediately. The 2nd tree cannot fell left since that would reach back into the 1st tree's newly claimed space, but it can safely fell right since doing so lands well short of the 3rd tree's coordinate. The 3rd tree can neither fell left, since that would reach into the 2nd tree's claimed space, nor fell right, since that would reach past the 4th tree's coordinate, so it must remain standing. The 4th tree similarly cannot fell in either direction without conflict, so it also remains standing. The 5th and final tree can safely fell left, since its leftward reach falls short of the space already claimed. This produces a total of 3 felled trees.

![Sweeping left to right, always preferring a leftward fell when possible and only felling right when it provably clears the very next tree, correctly determines the maximum number of trees that can be felled.](../images/cf-545c-woodcutters/1786357851921-360232603.png)

*Sweeping left to right, always preferring a leftward fell when possible and only felling right when it provably clears the very next tree, correctly determines the maximum number of trees that can be felled.*

### Example: the same trees, except the last tree is at coordinate 20 instead of 19

This small shift changes the outcome for the 4th tree, since its rightward fell now safely clears the new, farther away position of the 5th tree, allowing the 4th tree to also be successfully felled to the right. Combined with the 1st, 2nd, and 5th trees, this produces a total of 4 felled trees.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since trees are processed in ascending coordinate order, only a single running value, the rightmost boundary claimed so far, needs to be remembered between decisions.  
>   
> Observation 2: felling a tree to the left only ever depends on this single running value, since it extends backward into already resolved space.  
>   
> Observation 3: felling a tree to the right is only safe if it does not reach as far as the very next tree's own original coordinate, since that next tree's eventual decision is not yet known.  
>   
> Observation 4: always preferring a leftward fell whenever it is available is never worse than any alternative, since it secures a felled tree while claiming the least possible amount of new space.  
>   
> Observation 5: falling back to a rightward fell, and only when it can be safely verified against the next tree, correctly captures every remaining opportunity without risking a future conflict.

![Always preferring the leftward fell when available, and only cautiously felling right when it cannot conflict with the very next tree, correctly maximizes the total count.](../images/cf-545c-woodcutters/1786357853578-759807500.png)

*Always preferring the leftward fell when available, and only cautiously felling right when it cannot conflict with the very next tree, correctly maximizes the total count.*

This turns the problem into a straightforward single pass left to right, making a locally optimal, provably safe decision for each tree using only 1 running value.

---

## Brute Force Solution

A brute force approach might try every possible combination of decisions, fell left, fell right, or stand, for every tree, checking each complete combination for validity and keeping track of the best count of felled trees found, but the number of possible combinations grows explosively with the number of trees.

### Step by step algorithm

- Generate every possible combination of decisions across all trees, where each tree independently chooses to fell left, fell right, or remain standing.
- For each generated combination, check every pair of trees to determine whether their resulting occupied regions overlap.
- Discard any combination containing even a single overlapping pair.
- Among every valid combination found, keep track of the one with the highest count of felled trees.

![Trying every possible combination of decisions and checking every pair for overlap becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-545c-woodcutters/1786357855317-828461926.png)

*Trying every possible combination of decisions and checking every pair for overlap becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
def brute_force(trees):
    n = len(trees)
    best = 0

    def overlaps(r1, r2):
        a1, b1 = r1
        a2, b2 = r2
        if a1 > a2:
            a1, b1, a2, b2 = a2, b2, a1, b1
        return a2 <= b1

    def recurse(idx, regions, count):
        nonlocal best
        if idx == n:
            best = max(best, count)
            return
        x, h = trees[idx]
        candidates = [(x, x, 0), (x - h, x, 1), (x, x + h, 1)]
        for lo, hi, gain in candidates:
            if all(not overlaps((lo, hi), r) for r in regions):
                recurse(idx + 1, regions + [(lo, hi)], count + gain)

    recurse(0, [], 0)
    return best
```

**java**

```java
static int bruteForce(int[][] trees) {
    // Recursively try every combination of fell left, fell right,
    // or stand for each tree, checking every pair for overlap.
    // Omitted here for brevity, grows explosively for larger inputs.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<pair<int,int>>& trees) {
    // Recursively try every combination of fell left, fell right,
    // or stand for each tree, checking every pair for overlap.
    // Omitted here for brevity, grows explosively for larger inputs.
    return 0;
}
```

### Why the code is written this way

- Every tree independently tries all 3 possible decisions, guaranteeing the correct answer is eventually checked.
- Every newly proposed region is validated against every previously placed region before being accepted.
- This approach only works correctly on very small tree counts, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

The number of possible decision combinations grows explosively with the number of trees, and checking every pair for overlap within each combination adds further overhead, making this brute force approach completely impractical at the actual problem's guaranteed scale of up to 100000 trees.

> **Time and Space Complexity**
> 
> Time: grows explosively, far worse than exponentially, with the number of trees.  
> Space: proportional to the recursion depth and the number of regions tracked at each level.

This motivates the greedy left to right sweep, which makes exactly 1 decision per tree using only a single running value, rather than exploring every possible combination.

---

## Optimize the Solution

Sweep through the trees from left to right, maintaining a single running value for the rightmost boundary claimed so far, always preferring a leftward fell when possible, falling back to a rightward fell only when it can be verified not to reach the next tree's coordinate, and otherwise leaving the tree standing.

- Maintain a running value representing the rightmost boundary claimed by previous decisions, initialized to represent completely open space.
- For each tree in order, first check whether felling it left stays strictly beyond the current running boundary.
- If felling left succeeds, count it as felled and update the running boundary to the tree's own coordinate.
- Otherwise, check whether the tree is the last one, or whether felling it right stays strictly short of the next tree's coordinate.
- If felling right succeeds, count it as felled and update the running boundary to the tree's coordinate plus its height.
- Otherwise, leave the tree standing and update the running boundary to the tree's own coordinate.

---

## Optimized Solution

### Dry run for trees at coordinates 1, 2, 5, 10, 19 with heights 2, 1, 10, 9, 1

The 1st tree fells left, since its leftward reach clears completely open space, updating the running boundary to 1. The 2nd tree cannot fell left, since its leftward reach does not clear the running boundary of 1, but it safely fells right, since its rightward reach of 3 stays short of the 3rd tree's coordinate of 5, updating the running boundary to 3. The 3rd tree can neither fell left nor safely fell right, since its rightward reach of 15 does not stay short of the 4th tree's coordinate of 10, so it remains standing, updating the running boundary to 5. The 4th tree similarly cannot fell in either direction, remaining standing, updating the running boundary to 10. The 5th and final tree safely fells left, since its leftward reach of 18 clears the running boundary of 10, giving a final count of 3 felled trees.

### Why This Works

Since felling a tree to the left only ever depends on the running boundary already established by earlier, already finalized decisions, always taking this option when available never risks any future conflict, and it is never worse than any alternative since it secures a felled tree using the least possible amount of newly claimed space. Falling back to a rightward fell only when it can be verified not to reach the very next tree's own original coordinate guarantees this decision remains safe regardless of what that next tree ultimately decides, since that tree's own coordinate always represents the absolute minimum possible extent of whatever it eventually claims.

![Preferring the leftward fell whenever possible, and only cautiously felling right when it cannot possibly conflict with the next tree, correctly and safely maximizes the total felled count.](../images/cf-545c-woodcutters/1786357857016-788524924.png)

*Preferring the leftward fell whenever possible, and only cautiously felling right when it cannot possibly conflict with the next tree, correctly and safely maximizes the total felled count.*

### Code walkthrough

**python**

```python
def solve(trees):
    n = len(trees)
    last = float("-inf")
    count = 0

    for i in range(n):
        x, h = trees[i]
        if x - h > last:
            count += 1
            last = x
        elif i == n - 1 or x + h < trees[i + 1][0]:
            count += 1
            last = x + h
        else:
            last = x

    return count
```

**java**

```java
static int solve(int[][] trees) {
    int n = trees.length;
    long last = Long.MIN_VALUE;
    int count = 0;

    for (int i = 0; i < n; i++) {
        long x = trees[i][0], h = trees[i][1];
        if (x - h > last) {
            count++;
            last = x;
        } else if (i == n - 1 || x + h < trees[i + 1][0]) {
            count++;
            last = x + h;
        } else {
            last = x;
        }
    }

    return count;
}
```

**cpp**

```cpp
int solve(vector<pair<long long,long long>>& trees) {
    int n = trees.size();
    long long last = LLONG_MIN;
    int count = 0;

    for (int i = 0; i < n; i++) {
        long long x = trees[i].first, h = trees[i].second;
        if (x - h > last) {
            count++;
            last = x;
        } else if (i == n - 1 || x + h < trees[i + 1].first) {
            count++;
            last = x + h;
        } else {
            last = x;
        }
    }

    return count;
}
```

---

## Further Optimization (If Possible)

Since this approach already processes every tree exactly once using only a single running value, and no tree is ever revisited or reconsidered, this is already the most efficient possible approach, with no further meaningful optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Since every decision depends only on a single running value and the immediate next tree's coordinate, this single left to right sweep is already optimal given the problem's inherently sequential structure.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every combination of decisions) | Grows explosively with the number of trees | Proportional to recursion depth | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy left to right sweep | O(tree count) | O(1) additional space | The expected and correct approach, directly exploiting the sequential, left to right structure of the problem. |

---

## Key Takeaways

The core idea is that felling left only ever depends on already finalized decisions, making it always safe to prefer, while felling right requires a careful, verifiable check against the very next tree's own coordinate, together allowing a single efficient left to right sweep to correctly maximize the total felled count.

### Common Mistakes

- Forgetting to check strictly greater than or strictly less than when comparing against the running boundary or the next tree's coordinate, since touching boundaries do not count as safe.
- Forgetting to special case the last tree, which can always safely fell right without needing to check any following tree.
- Updating the running boundary incorrectly after a standing decision, forgetting that a standing tree still claims its own coordinate as the new boundary.
- Attempting to decide felling direction without first checking whether trees are already sorted by coordinate, which the problem guarantees but should still be understood as essential to the approach.

### Edge Cases

| Case | Detail |
|---|---|
| Only a single tree in the entire input | Correctly always fells, since there is no other tree to conflict with in either direction. |
| Every tree so tall that leftward and rightward fells always conflict with neighbors | Correctly results in every tree except possibly the very first and last remaining standing. |
| Trees spaced far enough apart that every fell direction always succeeds | Correctly results in every single tree being felled. |
| The very last tree in the sequence | Correctly always allowed to fell right if leftward felling fails, since no tree follows it to conflict with. |

### Interview Tips

This problem rewards recognizing that a seemingly complex geometric non-overlap problem reduces to a single running value once trees are processed in sorted coordinate order. Clearly explaining why leftward felling is always safe using only the running boundary, while rightward felling additionally requires checking the next tree specifically, demonstrates precise greedy reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if trees were not given in sorted coordinate order, think about how sorting them first, while remembering their original input order for the final output, would restore the same efficient approach.  
>   
> If they say what if you also needed to output which specific direction each felled tree used, think about how the same sweep could record each decision as it is made.  
>   
> If they say can you prove that always preferring the leftward fell is never suboptimal, think through an exchange argument showing that any solution felling a tree right when it could have felled left can always be rearranged into an equally good or better solution using the leftward fell instead.

### Interview Follow up Questions

- How would this approach change if the trees were not already given in sorted coordinate order?
- How would you adapt this approach to also output the actual felling direction chosen for each tree?
- Can you prove why always preferring the leftward fell over the rightward fell is never a worse choice?
- How would the approach need to change if trees could also be felled in more than 2 possible directions?

### Pattern Connections

- Greedy left to right sweep with a single running boundary value, a widely applicable technique whenever elements are processed in sorted order with decisions depending only on already finalized state.
- Exchange argument reasoning, a broadly important technique for proving that a straightforward greedy preference is truly optimal.
- Interval and segment non-overlap problems, a common problem family where sorting first transforms a seemingly complex geometric constraint into a simple sequential check.

> **Complexity Summary**
> 
> The greedy left to right sweep runs in O(tree count) time, processing each tree exactly once, using only O(1) additional space beyond the input itself.

---

## Final Summary

- Pattern: greedy left to right sweep using a single running boundary value.
- Core Idea: always prefer felling left when safe, since it depends only on already finalized decisions, falling back to a carefully verified rightward fell otherwise.
- Time: O(tree count) for a single pass through all trees.
- Space: O(1) additional space beyond the input itself.
- Most Important Observation: felling right is only safe when it provably does not reach the very next tree's own original coordinate.
- Interview Difficulty: intermediate, a clean introduction to greedy sweeps with a single running state value.
- One line memory trick: always fell left if you clear the last claimed spot, otherwise fell right only if you clear the next tree.

---

# Practice in the code editor

## Problem

There are n trees along a road at points with coordinates x_1, x_2, ..., x_n. The i-th tree has height h_i.

Woodcutters can cut a tree down and fell it to the left or to the right:
- Felled to the left, it occupies the segment [x_i - h_i, x_i].
- Felled to the right, it occupies the segment [x_i, x_i + h_i].
- A tree that is not cut down occupies only the single point x_i.

A tree can be felled only if the segment it would occupy does not contain any point that is already occupied, either by a standing tree or by a tree that has already been felled. Segments are closed, so touching another occupied point is not allowed.

The woodcutters want to cut down as many trees as possible. Find the maximum number of trees that can be felled.

Greedy works from left to right: fell a tree to the left if its segment stays strictly to the right of the last occupied point. Otherwise fell it to the right if x_i + h_i is strictly less than the next tree's coordinate (the last tree can always fall to the right). Otherwise leave it standing.

Input format: the first line contains an integer n. Each of the next n lines contains two integers x_i and h_i. The trees are given in increasing order of x_i, and no two trees stand at the same point.

Output format: print one integer, the maximum number of trees that can be felled.

## Examples

**Example 1**

```
Input:  trees = [[1,2],[2,1],[5,10],[10,9],[19,1]]
Output: 3
```

Fell tree 1 to the left onto [-1,1], fell tree 2 to the right onto [2,3], leave tree 3 at point 5 and tree 4 at point 10, and fell tree 5 to the right onto [19,20]. That is 3 trees.
**Example 2**

```
Input:  trees = [[1,2],[2,1],[5,10],[10,9],[20,1]]
Output: 4
```

As before, trees 1 and 2 fall left and right and tree 3 stays. Now tree 4 can fall to the right onto [10,19] because tree 5 stands at 20, and tree 5 falls to the right onto [20,21]. That is 4 trees.

## Constraints

- `1 <= n <= 10^5`
- `1 <= x_i, h_i <= 10^9`
- `the trees are given in increasing order of x_i`
- `no two trees stand at the same point`

## Hints

<details><summary>Hint 1</summary>

Process trees left to right, tracking only the rightmost claimed boundary.

</details>

<details><summary>Hint 2</summary>

Always prefer felling left when it clears the running boundary.

</details>

<details><summary>Hint 3</summary>

Fell right only if it strictly clears the next tree's coordinate, or if it's the last tree.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> x(n), h(n);
    for (int i = 0; i < n; i++) cin >> x[i] >> h[i];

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
        long[] x = new long[n];
        long[] h = new long[n];
        for (int i = 0; i < n; i++) {
            x[i] = sc.nextLong();
            h[i] = sc.nextLong();
        }

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    trees = [tuple(map(int, input().split())) for _ in range(n)]

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const trees = [];
for (let i = 1; i <= n; i++) {
  trees.push(lines[i].split(' ').map(Number));
}

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
5
1 2
2 1
5 10
10 9
19 1
```

Expected output:

```
3
```
**Test 2**

Input:

```
5
1 2
2 1
5 10
10 9
20 1
```

Expected output:

```
4
```

