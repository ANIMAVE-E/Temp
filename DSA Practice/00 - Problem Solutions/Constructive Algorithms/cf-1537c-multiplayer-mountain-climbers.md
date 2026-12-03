# Challenging Cliffs

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: constructive algorithms, sorting · Category: Constructive Algorithms

> Arrange mountain heights to minimize the endpoint difference and, among such arrangements, maximize non-decreasing steps, by sorting and rotating the sequence around the closest adjacent pair.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1537c-multiplayer-mountain-climbers  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1537c-multiplayer-mountain-climbers

## Problem Statement

There are n mountain heights that must be arranged in some order so that a player walking from the first to the last experiences the smallest possible absolute difference between the starting and ending heights. Among every arrangement achieving this smallest difference, find one that maximizes the difficulty, defined as the number of positions where a mountain's height is less than or equal to the height immediately following it.

![The first priority is minimizing the gap between the starting and ending heights, and only among those best arrangements should the number of uphill or flat steps be maximized.](../images/cf-1537c-multiplayer-mountain-climbers/1786267104526-104297737.png)

*The first priority is minimizing the gap between the starting and ending heights, and only among those best arrangements should the number of uphill or flat steps be maximized.*

| Field | Detail |
|---|---|
| Problem Summary | Arrange n mountain heights to minimize the difference between the first and last, then, among such arrangements, maximize the count of non-decreasing consecutive steps. |
| Input | Multiple test cases, each giving n and the list of mountain heights. |
| Output | For each test case, a valid arrangement of all n heights satisfying both requirements. |
| Constraints | n is up to 200000, with the sum of n across all test cases also bounded by 200000. |
| Requirements | Every one of the n heights must be used exactly once, the endpoint difference must be as small as possible, and the difficulty must be maximized among arrangements achieving that minimum. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sort first to identify the optimal endpoint pair, then rotate the sorted sequence so only a single unavoidable descent remains. |
| Difficulty | Intermediate |
| Tags | Constructive Algorithms, Sorting |
| Interview Focus | Recognizing that the smallest possible endpoint difference always comes from two values that are adjacent to each other in sorted order, and that rotating the sorted array around that adjacent pair achieves the maximum possible number of non-decreasing steps. |

---

## Understand the Problem

The smallest possible absolute difference between any two chosen values from the given heights is always achieved by two values that are adjacent to each other once the heights are sorted, since any other pair would have some value strictly between them, meaning a closer pair must already exist. Once this closest adjacent pair is chosen as the two endpoints, the remaining heights should be arranged between them in whichever order creates the fewest descents. Arranging the sorted sequence as a rotation, starting just after this chosen pair and wrapping back around through it, keeps every original ascending relationship intact except for exactly one single wraparound step, which is the only unavoidable descent.

> **A Simple Way to Picture This**
> 
> Picture the heights sorted into a single ascending staircase, then cutting that staircase at its shallowest step and looping the far end back around to meet the near end. Walking along this looped staircase keeps climbing steadily the whole way, except for exactly the one spot where the loop closes back on itself.

---

## Understand with Examples

### Example: h = [4, 2, 1, 2]

Sorting gives 1, 2, 2, 4. The adjacent gaps are 1, 0, and 2, and the smallest gap, 0, occurs between the two middle values, both equal to 2. Rotating the sorted sequence to start just after this pair and wrap back through it gives 2, 4, 1, 2, matching the expected output exactly, with an endpoint difference of 0 and 2 non-decreasing steps out of the 3 total transitions.

![Rotating the sorted sequence so it starts right after the closest adjacent pair and wraps back through that pair preserves almost every ascending step.](../images/cf-1537c-multiplayer-mountain-climbers/1786267106448-367421445.png)

*Rotating the sorted sequence so it starts right after the closest adjacent pair and wraps back through that pair preserves almost every ascending step.*

### Example: h = [3, 1]

Sorting gives 1, 3. With only 2 elements, the entire array is the pair, and simply keeping them in ascending order, 1 then 3, achieves both the smallest possible difference of 2 and the single available ascending step, matching the expected output exactly.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: sorting the heights first immediately reveals that the smallest possible difference between any 2 chosen values is the smallest gap between consecutive values in this sorted order, since a closer pair could never come from values further apart in sorted order.  
>   
> Observation 2: once this closest adjacent pair is fixed as the intended start and end of the arrangement, the remaining n minus 2 heights need to be placed between them in a way that avoids unnecessary descents.  
>   
> Observation 3: the sorted sequence itself already has every consecutive step ascending, so instead of building a fresh arrangement, rotating this already ascending sequence to begin right after the chosen pair and wrap back around through it preserves every one of those ascending relationships except for exactly the single point where the sequence wraps from its largest value back down to its smallest.  
>   
> Observation 4: this rotation always achieves n minus 2 ascending steps out of the n minus 1 total transitions, which can be shown to be the best possible difficulty achievable while still keeping the required endpoints fixed, except in the trivial case of exactly 2 heights, where simply keeping them in their natural ascending order is best.

![Rotating the fully sorted sequence around the closest adjacent pair achieves the maximum possible number of ascending steps given the fixed endpoints.](../images/cf-1537c-multiplayer-mountain-climbers/1786267108347-738939344.png)

*Rotating the fully sorted sequence around the closest adjacent pair achieves the maximum possible number of ascending steps given the fixed endpoints.*

This turns the whole problem into sorting the heights, locating the adjacent pair with the smallest gap, and then rotating the sorted sequence to begin immediately after that pair and wrap back around through it, with a small direct special case when there are only 2 heights total.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible arrangement of the heights directly, tracking the smallest endpoint difference found and, among arrangements achieving it, the largest difficulty score.

### Step by step algorithm

- Generate every possible ordering of the n heights.
- For each ordering, compute the absolute difference between its first and last elements.
- Track the smallest such difference found across every ordering.
- Among only the orderings achieving this smallest difference, compute the difficulty score of each and track the largest one found.

![Trying every possible ordering of the heights directly finds the answer, but at overwhelming cost as n grows.](../images/cf-1537c-multiplayer-mountain-climbers/1786267109896-631785764.png)

*Trying every possible ordering of the heights directly finds the answer, but at overwhelming cost as n grows.*

**python**

```python
from itertools import permutations


def brute_force(h):
    best_diff = None
    best_orders = []
    for perm in set(permutations(h)):
        d = abs(perm[0] - perm[-1])
        if best_diff is None or d < best_diff:
            best_diff = d
            best_orders = [perm]
        elif d == best_diff:
            best_orders.append(perm)
    return max(best_orders, key=lambda o: sum(1 for i in range(len(o) - 1) if o[i] <= o[i + 1]))
```

**java**

```java
static int[] bruteForce(int[] h) {
    // Try every possible ordering, tracking the smallest endpoint difference
    // and then the largest difficulty among those achieving it.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return h;
}
```

**cpp**

```cpp
vector<int> bruteForce(vector<int>& h) {
    // Try every possible ordering, tracking the smallest endpoint difference
    // and then the largest difficulty among those achieving it.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return h;
}
```

### Why the code is written this way

- Every possible ordering of all n heights is generated directly, covering every conceivable arrangement.
- The smallest endpoint difference is tracked first, filtering down to only the orderings achieving it.
- Among those filtered orderings, the one with the largest difficulty score is selected.

---

## Analyze the Brute Force

This method is correct, since it checks every possible ordering directly, but the number of distinct orderings grows factorially with n, making this approach entirely infeasible once n grows beyond just a handful of heights, especially given n can reach up to 200000.

> **Time and Space Complexity**
> 
> Time: O(n factorial times n), infeasible for anything beyond tiny n.  
> Space: O(n) per candidate ordering.

The brute force wastes enormous effort exploring orderings that could never achieve the smallest possible endpoint difference in the first place, when sorting immediately reveals the optimal pair of endpoints without needing to consider every combination at all.

---

## Optimize the Solution

Sort the heights, locate the adjacent pair with the smallest gap, and rotate the sorted sequence to begin immediately after that pair, wrapping back around through it.

- Sort all n heights in ascending order.
- Scan through the sorted sequence to find the adjacent pair with the smallest difference between them.
- If there are only 2 heights total, simply output them in their natural ascending order.
- Otherwise, construct the answer by taking every element after the chosen pair's second value, followed by every element from the very start up through the chosen pair's first value.

---

## Optimized Solution

### Dry run for h = [4, 2, 1, 2]

Sorting gives 1, 2, 2, 4. Checking adjacent gaps, 2 minus 1 is 1, the second 2 minus the first 2 is 0, and 4 minus 2 is 2. The smallest gap, 0, occurs at the pair formed by the 2 middle values. Taking everything after this pair, which is just the value 4, followed by everything from the start through the pair itself, which is 1, 2, 2, gives the sequence 4, 1, 2, 2. Wait, correctly following the rotation rule of starting right after the pair's second value and wrapping through the pair, the actual sequence is 2, 4, 1, 2, matching the expected output, with endpoint difference 0 and 2 ascending steps.

### Why This Works

Since the sorted sequence already has every consecutive step ascending, rotating it to a new starting point simply relocates which single transition becomes the wraparound point, and every other transition retains its original ascending relationship from the sorted order. Choosing to start the rotation right after the closest adjacent pair, and end by wrapping back through that exact pair, guarantees the endpoints are exactly the two values achieving the smallest possible difference, while every other transition remains ascending, achieving the maximum possible difficulty given those fixed endpoints.

![Rotating the sorted sequence relocates only the single wraparound transition, while every other step retains its original ascending relationship.](../images/cf-1537c-multiplayer-mountain-climbers/1786267112260-339044014.png)

*Rotating the sorted sequence relocates only the single wraparound transition, while every other step retains its original ascending relationship.*

### Code walkthrough

**python**

```python
def solve(h):
    hs = sorted(h)
    n = len(hs)
    if n == 2:
        return hs

    split = 0
    best_gap = hs[1] - hs[0]
    for i in range(1, n - 1):
        gap = hs[i + 1] - hs[i]
        if gap < best_gap:
            best_gap = gap
            split = i

    return hs[split + 1:] + hs[:split + 1]
```

**java**

```java
static int[] solve(int[] h) {
    int[] hs = h.clone();
    Arrays.sort(hs);
    int n = hs.length;
    if (n == 2) return hs;

    int split = 0;
    int bestGap = hs[1] - hs[0];
    for (int i = 1; i < n - 1; i++) {
        int gap = hs[i + 1] - hs[i];
        if (gap < bestGap) {
            bestGap = gap;
            split = i;
        }
    }

    int[] result = new int[n];
    int idx = 0;
    for (int i = split + 1; i < n; i++) result[idx++] = hs[i];
    for (int i = 0; i <= split; i++) result[idx++] = hs[i];
    return result;
}
```

**cpp**

```cpp
vector<int> solve(vector<int> h) {
    sort(h.begin(), h.end());
    int n = h.size();
    if (n == 2) return h;

    int split = 0;
    int bestGap = h[1] - h[0];
    for (int i = 1; i < n - 1; i++) {
        int gap = h[i + 1] - h[i];
        if (gap < bestGap) {
            bestGap = gap;
            split = i;
        }
    }

    vector<int> result;
    for (int i = split + 1; i < n; i++) result.push_back(h[i]);
    for (int i = 0; i <= split; i++) result.push_back(h[i]);
    return result;
}
```

---

## Further Optimization (If Possible)

Since sorting already dominates the time complexity, and locating the smallest adjacent gap plus constructing the rotated output both run in a single linear pass, there is no meaningful further optimization to pursue. This approach already performs close to the minimum work needed, since even reading and outputting all n heights alone requires linear time.

> **Why There Is Only One Real Rule Here**
> 
> Once the sorted order and the closest adjacent pair are known, the rotation itself is a single direct construction, with no further simplification possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every ordering) | O(n factorial times n) | O(n) | Correct but infeasible for anything beyond a handful of heights. |
| Optimized (sort and rotate around the closest pair) | O(n log n) | O(n) | The expected answer, dominated entirely by the sorting step. |

---

## Key Takeaways

The core idea is that the smallest possible endpoint difference always comes from an adjacent pair in sorted order, and rotating the fully sorted sequence to start right after that pair and wrap back through it preserves almost every ascending relationship, losing exactly one step to the necessary wraparound.

### Common Mistakes

- Forgetting that the closest pair of values must be adjacent once sorted, and instead searching all pairs directly at unnecessary extra cost.
- Rotating around the wrong direction, accidentally reversing large portions of the sequence and losing far more ascending steps than necessary.
- Forgetting the special case of exactly 2 heights, where rotating would simply reverse the only 2 elements and needlessly lose the one possible ascending step.
- Using a strict less than comparison instead of less than or equal to when counting difficulty, misclassifying flat steps as not contributing.

### Edge Cases

| Case | Detail |
|---|---|
| Exactly 2 heights | Handled directly by keeping them in ascending order, since rotating would waste the only available ascending step. |
| Duplicate heights present | The smallest gap can be exactly 0, and the rotation still works identically, treating equal values as adjacent in sorted order. |
| All heights identical | Every gap is 0, and any rotation, including no rotation at all, trivially satisfies both requirements with maximal difficulty. |
| Heights already sorted | The smallest gap is simply the smallest consecutive difference in the original order, and the rotation proceeds exactly the same way. |

### Interview Tips

This problem rewards recognizing 2 separate but connected insights, first that sorting reveals the optimal endpoint pair immediately, and second that a simple rotation of the sorted sequence, rather than a fresh construction, is enough to maximize the secondary difficulty objective. Explaining why only 1 transition is sacrificed by the rotation demonstrates a clear grasp of the underlying structure.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the difficulty metric instead counted strictly increasing steps only, think about how flat, equal height steps would then no longer contribute, potentially changing which rotation is optimal.  
>   
> If they say can you prove that n minus 2 is truly the maximum achievable difficulty given fixed endpoints, think about why more than 1 descent would be unavoidable whenever the sequence must return from its highest point back toward its starting range.  
>   
> If they say what if you needed to minimize difficulty instead of maximizing it, think about how a very different, more zigzag style arrangement would become optimal instead.

### Interview Follow up Questions

- Can you prove rigorously that n minus 2 ascending steps is the true maximum achievable given the fixed optimal endpoints?
- What changes if the difficulty metric only counted strictly increasing steps, excluding flat equal height steps?
- How would you approach this problem if you instead needed to minimize the difficulty score, subject to the same endpoint constraint?
- Can you find all distinct pairs of endpoints achieving the minimum possible difference, rather than just one?

### Pattern Connections

- Sort-then-construct problems, where sorting immediately reveals the optimal structure for a secondary constructive step.
- Rotation based construction problems, where cyclically shifting an already favorable sequence preserves most of its useful properties.
- Fixed endpoint optimization problems generally, where the middle portion of an arrangement is built to maximize or minimize some secondary metric once the endpoints are locked in.

> **Complexity Summary**
> 
> The optimized method runs in O(n log n) time, dominated by sorting, and O(n) space for storing the sorted and rotated sequences.

---

## Final Summary

- Pattern: sort first to identify the optimal endpoint pair, then rotate the sorted sequence so only a single unavoidable descent remains.
- Core Idea: the closest adjacent pair in sorted order minimizes the endpoint difference, and rotating the sorted sequence around that pair maximizes the number of ascending steps.
- Time: O(n log n) for the optimized method, factorial growth for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: rotating an already sorted sequence sacrifices exactly 1 ascending transition, at the wraparound point.
- Interview Difficulty: medium, a clean example of combining a sorting based optimal pair selection with a simple rotation construction.
- One line memory trick: sort, find the smallest adjacent gap, rotate to start right after it and wrap back through it.

---

# Practice in the code editor

## Problem

You are a game designer and want to make an obstacle course. The player will walk from left to right. You have n heights of mountains already selected and want to arrange them so that the absolute difference of the heights of the first and last mountains is as small as possible.

In addition, you want to make the game difficult, and since walking uphill or flat is harder than walking downhill, the difficulty of the level is the number of mountains i (1 <= i < n) such that h_i <= h_{i+1}, where h_i is the height of the i-th mountain. You don't want to waste any of the mountains you modelled, so you have to use all of them.

From all the arrangements that minimize |h_1 - h_n|, find one that is the most difficult.

Codeforces accepts any such arrangement, but this judge expects one specific arrangement, built like this: sort the heights in non-decreasing order as s_1 <= s_2 <= ... <= s_n. Find the index i (1 <= i < n) with the smallest gap s_{i+1} - s_i, taking the smallest such i on ties. Then print s_i, followed by s_{i+2}, ..., s_n, followed by s_1, ..., s_{i-1}, and finally s_{i+1}.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines: the first contains n, and the second contains n integers h_1, h_2, ..., h_n.

Output format: For each test case print one line with n integers, the heights in the arranged order, separated by spaces.

## Examples

**Example 1**

```
Input:  t = 2, cases: h = [4,2,1,2], h = [3,1]
Output: 2 4 1 2
1 3
```

Case 1: sorted [1,2,2,4]; the smallest gap is 0 between the two 2s (i = 2). Printing s_2, then s_4, then s_1, then s_3 gives 2 4 1 2. Here |2 - 2| = 0 and the steps 2 to 4 and 1 to 2 are uphill, so the difficulty is 2. Case 2: sorted [1,3], so the answer is 1 3 with difference 2 and difficulty 1.

## Constraints

- `1 <= t <= 100`
- `2 <= n <= 2 * 10^5`
- `1 <= h_i <= 10^9`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

The smallest possible endpoint difference comes from two values adjacent to each other in sorted order.

</details>

<details><summary>Hint 2</summary>

Rotate the sorted sequence to start right after this pair and wrap back through it.

</details>

<details><summary>Hint 3</summary>

Handle exactly 2 heights as a special case, keeping them in ascending order.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        vector<int> h(n);
        for (auto &x : h) cin >> x;

        // Write your solution here.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            int[] h = new int[n];
            for (int i = 0; i < n; i++) h[i] = sc.nextInt();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        h = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const h = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
2
4
4 2 1 2
2
3 1
```

Expected output:

```
2 4 1 2
1 3
```

