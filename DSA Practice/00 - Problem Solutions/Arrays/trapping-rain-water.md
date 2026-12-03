# Trapping Rain Water

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: arrays, two-pointers · Category: Arrays

> Brute force to optimized: rescanning both directions versus precomputed max arrays versus two pointers.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/trapping-rain-water  
Code editor: https://algorithmxlr8.io/solve-dsa/trapping-rain-water

## 1. Problem Statement

**Problem Summary:** Given an array height representing an elevation map where each value is the height of a bar of width 1, compute how much water can be trapped between the bars after it rains.

![](../images/trapping-rain-water/1784799057105-262753.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Compute the total units of water trapped between the bars described by height. |
| Input | height, an array of n non negative integers, each representing a bar of width 1. |
| Output | A single integer, the total volume of water trapped. |
| Constraints | 1 <= height.length <= 20000, values fit comfortably in a 32 bit integer. |
| Requirements | Water at any position can never rise higher than the shorter of the tallest walls visible to its left and right. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Precomputed left and right maximum arrays, further reduced to two pointers converging inward using a running max on each side. |
| Difficulty | Advanced |
| Tags | Arrays, Two Pointers |
| Interview Focus | Recognizing and proving the invariant that the side with the smaller running max always has its water level already fully determined. |

---

## 3. Understand the Problem

Given an array **height** representing an elevation map where each value is the height of a bar of width 1, compute how much water can be trapped between the bars after it rains.

> **Analogy: Water Pooling Between City Skyscrapers**
> 
> Picture a row of buildings of different heights. After a rainstorm, water collects in the gaps between taller buildings, and how much water sits at any one spot depends on the shorter of the two tallest buildings visible to its left and to its right, since water can never rise higher than its lowest surrounding wall.

![](../images/trapping-rain-water/1784664487757-546066339.png)

*Water at each position is bounded by the shorter of the tallest walls on either side*

---

## 4. Understand with Examples

### Example: height = [0, 1, 0, 2, 1, 0, 1, 3, 2, 1, 2, 1]

| Step | Result | Why |
|---|---|---|
| Position 2 (height 0), left wall 1, right wall 3 | traps 1 unit | the shorter of the two walls, 1, minus the height there, 0, gives 1 |
| Position 5 (height 0), left wall 2, right wall 3 | traps 2 units | the shorter of the two walls, 2, minus the height there, 0, gives 2 |
| Summing water trapped at every position | total is 6 | adding the contribution from every position gives the full answer |
| Answer | 6 | no other combination of walls traps more water overall |

### Example: height = [4, 2, 0, 3, 2, 5]

| Step | Result | Why |
|---|---|---|
| Position 1 (height 2), left wall 4, right wall 5 | traps 2 units | the shorter of the two walls, 4, minus the height there, 2, gives 2 |
| Position 2 (height 0), left wall 4, right wall 5 | traps 4 units | the shorter of the two walls, 4, minus the height there, 0, gives 4 |
| Position 4 (height 2), left wall 4, right wall 5 | traps 2 units | the shorter of the two walls, 4, minus the height there, 2, gives 2 |
| Summing every position | total is 9 | adding the contribution from every position gives the full answer |
| Answer | 9 | no other combination of walls traps more water overall |

### Edge case: height = [1, 2, 3, 4]

With strictly increasing heights, there is no wall on the right side tall enough to hold any water in, so no water is trapped anywhere, giving **0**.

---

## 5. How Should We Think?

It helps to ask exactly which information each position genuinely needs, and whether it has to be recomputed every time.

> 💡 **How Should We Think?**
> 
> Observation 1: Product of Array Except Self already showed that per-position rescanning can be replaced by precomputing a left array and a right array once each, then combining them in a single pass, the same idea applies here directly to running maximums instead of products.  
>   
> Observation 2: That still costs O(n) extra space for two full arrays. Three Sum already showed two pointers converging from both ends can replace scanning an entire array, so it is worth asking whether an analogous trick applies here.  
>   
> Observation 3: It does, but the invariant is subtler than a simple sum comparison: whichever side currently has the smaller running max already has its true water level fully determined, because the wall on the taller side can never be the limiting factor for that position, no matter what lies further along that taller side.  
>   
> Observation 4: Tracing height equal to [4, 2, 0, 3, 2, 5] confirms it, processing the smaller side first at every step and moving that pointer inward converges on the same total, 9, that the two full precomputed arrays produce, without ever building them.

Proving that the smaller running max always identifies a position whose water level is already fully known is what allows two pointers to replace two full precomputed arrays with just two running integers.

---

## 6. Brute Force Solution

For every position, scan leftward to find the tallest wall on that side and scan rightward to find the tallest wall on that side, then the water trapped there is the shorter of those two walls minus the height at that position, if positive.

### Step by step algorithm

- For every position i, scan everything to its left to find the tallest bar there.
- Scan everything to its right to find the tallest bar there.
- Water at position i is the minimum of those two walls minus height[i], if that value is positive.
- Sum the water trapped across every position.

**python**

```python
def trap(height):
    n = len(height)
    total = 0
    for i in range(n):
        left_max = max(height[:i + 1])                          # tallest wall to the left, including here
        right_max = max(height[i:])                               # tallest wall to the right, including here
        total += min(left_max, right_max) - height[i]
    return total


if __name__ == "__main__":
    height = [4, 2, 0, 3, 2, 5]
    print(trap(height))
```

**java**

```java
public class Main {
    int trap(int[] height) {
        int n = height.length;
        int total = 0;
        for (int i = 0; i < n; i++) {
            int leftMax = 0, rightMax = 0;
            for (int j = 0; j <= i; j++) leftMax = Math.max(leftMax, height[j]);      // tallest wall to the left
            for (int j = i; j < n; j++) rightMax = Math.max(rightMax, height[j]);      // tallest wall to the right
            total += Math.min(leftMax, rightMax) - height[i];
        }
        return total;
    }

    public static void main(String[] args) {
        int[] height = {4, 2, 0, 3, 2, 5};
        Main solution = new Main();
        System.out.println(solution.trap(height));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int trap(vector<int>& height) {
    int n = (int)height.size();
    int total = 0;
    for (int i = 0; i < n; i++) {
        int leftMax = 0, rightMax = 0;
        for (int j = 0; j <= i; j++) leftMax = max(leftMax, height[j]);           // tallest wall to the left
        for (int j = i; j < n; j++) rightMax = max(rightMax, height[j]);           // tallest wall to the right
        total += min(leftMax, rightMax) - height[i];
    }
    return total;
}

int main() {
    vector<int> height = {4, 2, 0, 3, 2, 5};
    cout << trap(height) << endl;
    return 0;
}
```

### Why the code is written this way

- Every position independently rescans the array in both directions, so no information about walls is shared or reused between neighboring positions.
- The water at a position is exactly the shorter surrounding wall minus its own height, which is naturally non negative whenever a genuine wall exists on both sides.
- This directly matches the physical picture of trapped water, but at the cost of scanning most of the array twice for every single position.

---

## 7. Analyze the Brute Force

The trapped water at each position is correctly bounded by the shorter of the two tallest surrounding walls, so summing this across every position gives the right total.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), rescanning left and right from every single position.  
> **Space:** O(1), no extra array is used.

**Limitation:** the left and right maximums are recomputed by rescanning the array for every position, when they could instead be precomputed once and reused for every lookup.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it rescans nearly the entire array from every single position, even though the tallest wall to the left of position i and the tallest wall to the left of position i plus 1 differ by at most one comparison.  
>   
> What precomputed left and right max arrays fix directly: build leftMax in one forward pass and rightMax in one backward pass, so every position's two walls become simple array lookups instead of rescans.  
>   
> Can the two full arrays themselves be avoided: yes, since only the smaller of a position's two running maxes ever actually determines its water level, the larger side's exact value never needs to be looked up at all.  
>   
> The core idea: precompute both arrays first to establish correctness and intuition, then recognize that two pointers with two running maxes, always processing the smaller side, achieve the same result without ever materializing either array.

Precompute a left max array in one forward pass, where leftMax[i] holds the tallest wall from the start up through position i, and a right max array in one backward pass, where rightMax[i] holds the tallest wall from position i through the end. Then a single pass combines them: water at position i is the minimum of leftMax[i] and rightMax[i], minus height[i].

---

## 9. Optimized Solution

Precompute left max and right max arrays, then sum the trapped water in one pass.

### Dry run for height = [4, 2, 0, 3, 2, 5]

| Position | Height | Left max | Right max | Water trapped |
|---|---|---|---|---|
| 1 | 2 | 4 | 5 | min(4, 5) minus 2 equals 2 |
| 2 | 0 | 4 | 5 | min(4, 5) minus 0 equals 4 |
| 3 | 3 | 4 | 5 | min(4, 5) minus 3 equals 1 |
| 4 | 2 | 4 | 5 | min(4, 5) minus 2 equals 2 |

![](../images/trapping-rain-water/1784664489292-92171976.png)

*Optimized: precompute left max and right max arrays, then combine in one pass*

**python**

```python
def trap(height):
    n = len(height)
    if n == 0:
        return 0
    left_max = [0] * n
    right_max = [0] * n
    left_max[0] = height[0]
    for i in range(1, n):
        left_max[i] = max(left_max[i - 1], height[i])              # tallest wall seen so far, left to right
    right_max[n - 1] = height[n - 1]
    for i in range(n - 2, -1, -1):
        right_max[i] = max(right_max[i + 1], height[i])              # tallest wall seen so far, right to left
    total = 0
    for i in range(n):
        total += min(left_max[i], right_max[i]) - height[i]
    return total


if __name__ == "__main__":
    height = [4, 2, 0, 3, 2, 5]
    print(trap(height))
```

**java**

```java
public class Main {
    int trap(int[] height) {
        int n = height.length;
        if (n == 0) return 0;
        int[] leftMax = new int[n];
        int[] rightMax = new int[n];
        leftMax[0] = height[0];
        for (int i = 1; i < n; i++) {
            leftMax[i] = Math.max(leftMax[i - 1], height[i]);              // tallest wall seen so far, left to right
        }
        rightMax[n - 1] = height[n - 1];
        for (int i = n - 2; i >= 0; i--) {
            rightMax[i] = Math.max(rightMax[i + 1], height[i]);             // tallest wall seen so far, right to left
        }
        int total = 0;
        for (int i = 0; i < n; i++) {
            total += Math.min(leftMax[i], rightMax[i]) - height[i];
        }
        return total;
    }

    public static void main(String[] args) {
        int[] height = {4, 2, 0, 3, 2, 5};
        Main solution = new Main();
        System.out.println(solution.trap(height));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int trap(vector<int>& height) {
    int n = (int)height.size();
    if (n == 0) return 0;
    vector<int> leftMax(n), rightMax(n);
    leftMax[0] = height[0];
    for (int i = 1; i < n; i++) {
        leftMax[i] = max(leftMax[i - 1], height[i]);                    // tallest wall seen so far, left to right
    }
    rightMax[n - 1] = height[n - 1];
    for (int i = n - 2; i >= 0; i--) {
        rightMax[i] = max(rightMax[i + 1], height[i]);                   // tallest wall seen so far, right to left
    }
    int total = 0;
    for (int i = 0; i < n; i++) {
        total += min(leftMax[i], rightMax[i]) - height[i];
    }
    return total;
}

int main() {
    vector<int> height = {4, 2, 0, 3, 2, 5};
    cout << trap(height) << endl;
    return 0;
}
```

### Why This Works

This works because leftMax[i] and rightMax[i] correctly capture the tallest wall visible to each side of position i, so the shorter of the two, minus the height already occupying that position, is exactly the depth of water physically able to sit there before overflowing toward the shorter wall.

| Case | What Happens | Result |
|---|---|---|
| The position itself is the tallest bar seen so far on one side | leftMax[i] or rightMax[i] equals height[i] itself | The computed water at that position is 0, correctly reflecting that a peak holds no water |
| Both surrounding walls are taller than the current position | The shorter wall minus height[i] is positive | That difference is added to the running total as trapped water |

> **Time and Space Complexity**
> 
> **Time:** O(n), three linear passes.  
> **Space:** O(n), for the two precomputed arrays.

---

## 10. Further Optimization: Two Pointers, No Extra Arrays

Two pointers, one starting at each end of the array, can replace both precomputed arrays entirely. At each step, move the pointer on the side with the smaller running max inward: whichever side has the smaller max is the side whose water level is already fully determined, since the true bounding wall for that position can only be that smaller max or something even smaller further along, never something from the taller side. This lets the water at each position be computed immediately as the pointers cross the array, with no arrays needed at all.

### Dry run for height = [4, 2, 0, 3, 2, 5]

| Left pointer | Right pointer | Left max | Right max | Action |
|---|---|---|---|---|
| 0 (height 4) | 5 (height 5) | 4 | 5 | left max smaller, process left: water at 1 = 4 minus 2 = 2 |
| 2 (height 0) | 5 (height 5) | 4 | 5 | left max smaller, process left: water at 2 = 4 minus 0 = 4 |
| 3 (height 3) | 5 (height 5) | 4 | 5 | left max smaller, process left: water at 3 = 4 minus 3 = 1 |
| 4 (height 2) | 5 (height 5) | 4 | 5 | left max smaller, process left: water at 4 = 4 minus 2 = 2 |

![](../images/trapping-rain-water/1784664490827-220339256.png)

*Further optimization: two pointers, moving the side with the smaller max inward*

**python**

```python
def trap(height):
    left, right = 0, len(height) - 1
    left_max, right_max = 0, 0
    total = 0
    while left < right:
        if height[left] < height[right]:
            left_max = max(left_max, height[left])
            total += left_max - height[left]                        # water level here is fully determined
            left += 1
        else:
            right_max = max(right_max, height[right])
            total += right_max - height[right]                       # water level here is fully determined
            right -= 1
    return total


if __name__ == "__main__":
    height = [4, 2, 0, 3, 2, 5]
    print(trap(height))
```

**java**

```java
public class Main {
    int trap(int[] height) {
        int left = 0, right = height.length - 1;
        int leftMax = 0, rightMax = 0;
        int total = 0;
        while (left < right) {
            if (height[left] < height[right]) {
                leftMax = Math.max(leftMax, height[left]);
                total += leftMax - height[left];                          // water level here is fully determined
                left++;
            } else {
                rightMax = Math.max(rightMax, height[right]);
                total += rightMax - height[right];                         // water level here is fully determined
                right--;
            }
        }
        return total;
    }

    public static void main(String[] args) {
        int[] height = {4, 2, 0, 3, 2, 5};
        Main solution = new Main();
        System.out.println(solution.trap(height));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int trap(vector<int>& height) {
    int left = 0, right = (int)height.size() - 1;
    int leftMax = 0, rightMax = 0;
    int total = 0;
    while (left < right) {
        if (height[left] < height[right]) {
            leftMax = max(leftMax, height[left]);
            total += leftMax - height[left];                            // water level here is fully determined
            left++;
        } else {
            rightMax = max(rightMax, height[right]);
            total += rightMax - height[right];                           // water level here is fully determined
            right--;
        }
    }
    return total;
}

int main() {
    vector<int> height = {4, 2, 0, 3, 2, 5};
    cout << trap(height) << endl;
    return 0;
}
```

### Code walkthrough

- Comparing height[left] to height[right] decides which side currently has the smaller running max, since the running max on that side can never exceed the bar it is being compared against.
- Processing the smaller side first is safe because its true bounding wall can only be its own running max or something even smaller found later, the taller opposite side can never become the limiting wall for it.
- Each processed position immediately adds its water contribution to the running total, so the final total is complete the moment the two pointers meet.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with the two pointers meeting in the middle.  
> **Space:** O(1), only the two pointers and two running maxes are kept.

---

## 11. Complexity Comparison

| Solution | Time | Space | Extra Arrays | Interview Recommendation |
|---|---|---|---|---|
| Brute force (rescan both directions) | O(n squared) | O(1) | None | Correct, but far too slow for large inputs. |
| Optimized (precomputed max arrays) | O(n) | O(n) | Two full arrays | A clear, easy to explain O(n) solution. |
| Further optimized (two pointers) | O(n) | O(1) | None, only two running maxes | The strongest answer, the one most interviewers want to see. |

---

## 12. Key Takeaways

The two pointer trick relies on a subtle but important invariant: whichever side currently has the smaller running max is guaranteed to have its true water level already known, because the opposite wall, being taller, could never be the limiting factor for that position.

### Common Mistakes

- Moving the pointer on the taller side instead of the shorter side, which breaks the invariant the two pointer approach depends on.
- Forgetting that water trapped at a position can be 0 or negative before clamping, when the position itself is taller than one of its surrounding walls.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| An array shorter than 3 elements | Cannot trap any water regardless of its values. |
| A perfectly symmetric mountain shape | Traps zero water since there is never a lower point between two taller walls. |

### Interview Tips

Explain the two pointer invariant carefully in words before coding it. It is the one detail that turns this from a memorized trick into a reasoned solution.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you do this without extra arrays"**, think: two pointers, always processing whichever side currently has the smaller running max.  
> If the interviewer says **"why is it safe to process the smaller side"**, think: the opposite, taller wall can never become the limiting factor for that position, no matter what comes later on that side.  
> If the interviewer says **"what if the heights were given as a 2D elevation map"**, think: this becomes the harder Trapping Rain Water II variant, usually solved with a priority queue instead of two pointers.

### Interview Follow-up Questions

- Why is it always safe to process the side with the smaller running max first?
- How would you adapt this approach to a 2D elevation map instead of a 1D array?
- How would you return the positions where water is trapped, not just the total volume?
- What would change if the bars had different widths instead of all being width 1?
- How would you compute the total volume incrementally if the array were updated one element at a time?

### Pattern Connections

- Product of Array Except Self, whose precomputed left and right passes are the direct ancestor of the left max and right max arrays used here.
- Three Sum, whose two pointers converging from both ends toward the middle is the same overall shape, adapted here with a nontrivial invariant about which side to advance.
- Any problem asking for a value at each position that depends on the extremes to its left and right, where precomputing both directions, and later replacing them with two pointers, is the standard approach.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space. Optimized: O(n) time, O(n) space. Further optimized (two pointers): O(n) time, O(1) space.

---

## 13. Final Summary

- **Pattern:** precomputed left and right maximum arrays, further reduced to two pointers converging inward using a running max on each side.
- **Core Idea:** water at a position is bounded by the shorter of its two surrounding walls, and whichever side currently has the smaller running max always has its water level already fully determined, letting two pointers replace two full precomputed arrays.
- **Time:** O(n squared) for the brute force, O(n) for both optimized versions.
- **Space:** O(1) for the brute force, O(n) for the precomputed array version, O(1) for the two pointer version.
- **Most Important Observation:** the taller of the two surrounding walls never needs to be known exactly, only that it is at least as tall as the smaller side's running max.
- **Interview Difficulty:** the precomputed array version is straightforward; correctly proving and applying the two pointer invariant is what shows real algorithmic depth.
- **One line memory trick:** always process the side with the smaller wall, since its water level is already settled.

---

# Practice in the code editor

## Problem

Given n non-negative integers representing an elevation map where the width of each bar is 1, compute how much water it can trap after raining.

Bar i has height height[i]. Water can rest above bar i only if there is a bar at least as tall on its left side and on its right side. The water level above bar i is min(highest bar from index 0 to i, highest bar from index i to n - 1), and the water trapped above bar i is that level minus height[i]. The answer is the sum of this amount over all bars.

Water that is not enclosed on both sides flows off the edges of the map, so the first and the last bar never hold water, and an elevation map that only rises or only falls traps nothing.

Input format: the first line contains the integer n, the number of bars. The second line contains the n integers of height separated by single spaces.

Output format: print a single integer, the total units of trapped water.

## Examples

**Example 1**

```
Input:  height = [0,1,0,2,1,0,1,3,2,1,2,1]
Output: 6
```

The elevation map is represented by the array [0,1,0,2,1,0,1,3,2,1,2,1]. In this case, 6 units of rain water are being trapped: 1 unit above index 2, 1 above index 4, 2 above index 5, 1 above index 6 and 1 above index 9.
**Example 2**

```
Input:  height = [4,2,0,3,2,5]
Output: 9
```

The water level above indices 1 to 4 is 4, limited by the bar of height 4 on the left. The water above them is 2 + 4 + 1 + 2 = 9.
**Example 3**

```
Input:  height = [5,4,3,2,1]
Output: 0
```

The heights only fall from left to right, so no bar has a taller wall on its right and no water is trapped.

## Constraints

- `n == height.length`
- `1 <= n <= 2 * 10^4`
- `0 <= height[i] <= 10^5`

## Hints

<details><summary>Hint 1</summary>

The amount of water sitting above any single bar is determined by the shorter of the tallest bar to its left and the tallest bar to its right, minus that bar's own height.

</details>

<details><summary>Hint 2</summary>

Precomputing the tallest bar to the left and the tallest bar to the right of every position works, but needs extra arrays; think about whether you can track just the relevant running maximum instead.

</details>

<details><summary>Hint 3</summary>

A two-pointer approach, one from each end, can work in O(1) extra space: at each step, advance whichever side currently has the smaller running maximum, since that side's water level is already fully determined regardless of what the other side eventually reaches.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> height(n);
    for (int i = 0; i < n; i++) cin >> height[i];

    // Write your solution here.
    // Print the total amount of water trapped between the bars of height.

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
        long[] height = new long[n];
        for (int i = 0; i < n; i++) height[i] = sc.nextLong();

        // Write your solution here.
        // Print the total amount of water trapped between the bars of height.
    }
}

```

**python**

```python
def main():
    n = int(input())
    height = list(map(int, input().split()))

    # Write your solution here.
    # Print the total amount of water trapped between the bars of height.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const height = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the total amount of water trapped between the bars of height.

```

## Sample test cases

**Test 1**

Input:

```
12
0 1 0 2 1 0 1 3 2 1 2 1
```

Expected output:

```
6
```
**Test 2**

Input:

```
6
4 2 0 3 2 5
```

Expected output:

```
9
```

