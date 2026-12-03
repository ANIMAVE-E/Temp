# Container With Most Water

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: two-pointers · Category: Two Pointers

> Brute force to optimized: checking every pair versus two pointers always moving the shorter line.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/container-with-most-water  
Code editor: https://algorithmxlr8.io/solve-dsa/container-with-most-water

## 1. Problem Statement

Given an array **height** where each value represents the height of a vertical line at that position, choose two lines that, together with the x axis, form a container holding the most water. Return the maximum amount of water that container can hold.

![](../images/container-with-most-water/1784887504077-123579526.png)

*Two pointers from both ends, always moving the pointer at the currently shorter line inward*

| Aspect | Detail |
|---|---|
| Input | height, an array of non-negative integers representing vertical line heights |
| Output | The maximum area of water two lines, with the x-axis, can hold |
| Goal | Find this efficiently, without checking every pair of lines directly |
| Constraints | 2 <= height.length <= 100000, 0 <= height[i] <= 10000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Area depends on both width (distance apart) and height (the shorter of the two lines) | Two competing factors; moving inward always shrinks width, so height must be actively improved to compensate |
| n up to 100000, checking every pair is too slow | Two pointers from both ends, discarding pairs that could not possibly beat the current best |
| The shorter line always caps the water level | Always move the pointer at the shorter line inward; the taller one can never be the bottleneck yet |

---

## 3. Understand the Problem

Given an array **height** where each value represents the height of a vertical line at that position, choose two lines that, together with the x axis, form a container holding the most water. Return the maximum amount of water that container can hold.

> **Analogy: Choosing Two Fence Posts to Hold Back the Most Water**
> 
> Like choosing two fence posts of different heights along a line to form a temporary basin, where the amount of water held depends on both how far apart the posts are and how tall the shorter of the two is, since water can never rise above the shorter post.

![](../images/container-with-most-water/1784747133940-231896930.png)

*Pick two lines whose width and shorter height together hold the most water*

---

## 4. Understand with Examples

### Example: height = [1, 8, 6, 2, 5, 4, 8, 3, 7]

| Step | Result | Why |
|---|---|---|
| Lines at index 1 (height 8) and index 8 (height 7) | width 7, height min(8, 7) equals 7, area 49 | The water level can never rise above the shorter of the two chosen lines, so height 7, not 8, caps the area, multiplied by the width of 7 positions between them |
| No other pair produces a larger area | this is the maximum | Every other combination of two lines produces a smaller width, a smaller capping height, or both |
| Answer | 49 | 7 times 7 is the largest area achievable from any pair in this array |

### Example: height = [1, 1]

| Step | Result | Why |
|---|---|---|
| Only one possible pair, width 1, height min(1, 1) equals 1 | area 1 | With exactly two lines, there is only one possible pair to consider at all |
| Answer | 1 | The single available pair's area is trivially both the minimum and the maximum |

### Edge case: heights strictly decreasing, like [5, 4, 3, 2, 1]

Even though the tallest line sits at the very start, the best container still depends on balancing width against the shorter of the two chosen lines: pairing index 0 (height 5) with index 2 (height 3) gives width 2 and a capping height of 3, an area of 6, which turns out to be the true maximum for this array, larger than what pairing the two tallest or two most widely spaced lines alone would suggest, giving **6**.

---

## 5. How Should We Think?

Before checking every pair, notice the area formula itself, width times the shorter height, sets up a direct tension: starting from the two widest-apart lines guarantees the largest possible width, but moving either pointer inward can only ever shrink that width, so the only way a move could still help is if it also increases the capping height enough to compensate.

> 💡 **Building the Intuition**
> 
> Observation 1: For any two lines, the area is entirely determined by their distance apart, the width, and whichever of the two is shorter, the height, since water can never rise above the shorter line without spilling over it.  
>   
> Observation 2: Starting with the two outermost lines gives the maximum possible width immediately, and every subsequent move can only shrink that width further, so any move must be justified by a real chance of a taller capping height.  
>   
> Observation 3: If the shorter of the two current lines is kept in place and the taller one is moved inward instead, the width shrinks while the capping height stays exactly the same, still limited by the same shorter line, guaranteeing a strictly worse or equal area, an option that can therefore be safely discarded without ever checking it.  
>   
> Observation 4: Moving the shorter line inward, by contrast, discards exactly that one line while giving every remaining line a chance to be taller, the only move that could possibly raise the capping height enough to beat the current best despite the smaller width.  
>   
> Whenever an area or capacity depends on a limiting factor, like the shorter of two heights, and a shrinking factor, like width, always move the side responsible for the limiting factor, since keeping it while shrinking the other factor can never improve the result.

This exchange argument, proving that one specific move is always at least as good as its alternative, is what justifies discarding huge numbers of pairs without ever explicitly comparing them, turning an all-pairs search into a single directed sweep.

---

## 6. Brute Force Solution

Check every pair of lines directly, computing the area each pair would form and tracking the largest one found.

### Step by step algorithm

- For every pair of indices i and j, compute the width as j minus i and the height as the shorter of height[i] and height[j].
- Compute the area as width times height, and keep the largest area found.

**python**

```python
def max_area(height):
    best = 0
    n = len(height)
    for i in range(n):                                        # every pair is checked directly
        for j in range(i + 1, n):
            width = j - i
            area = width * min(height[i], height[j])
            best = max(best, area)
    return best


if __name__ == "__main__":
    print(max_area([1, 8, 6, 2, 5, 4, 8, 3, 7]))
```

**java**

```java
import java.util.*;

public class Main {
    int maxArea(int[] height) {
        int best = 0;
        int n = height.length;
        for (int i = 0; i < n; i++) {                               // every pair is checked directly
            for (int j = i + 1; j < n; j++) {
                int width = j - i;
                int area = width * Math.min(height[i], height[j]);
                best = Math.max(best, area);
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxArea(new int[]{1, 8, 6, 2, 5, 4, 8, 3, 7}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxArea(vector<int>& height) {
    int best = 0;
    int n = (int)height.size();
    for (int i = 0; i < n; i++) {                                // every pair is checked directly
        for (int j = i + 1; j < n; j++) {
            int width = j - i;
            int area = width * min(height[i], height[j]);
            best = max(best, area);
        }
    }
    return best;
}

int main() {
    vector<int> height = {1, 8, 6, 2, 5, 4, 8, 3, 7};
    cout << maxArea(height) << endl;
    return 0;
}
```

### Why the code is written this way

- width is computed as j minus i directly, since the x axis distance between two chosen lines is exactly the difference of their indices, regardless of what lies between them.
- The shorter of the two heights is used as the capping height, not the average or the taller value, since water poured between two lines of different heights can never rise above the shorter one without spilling over its edge.
- best is updated with the running maximum after every single pair's area is computed, since any pair, not just adjacent or extreme ones, could in principle be the true maximum.

---

## 7. Analyze the Brute Force

Every pair of lines is directly checked, so the true maximum area is guaranteed to be found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), checking every pair.  
> **Space:** O(1) extra.

**Limitation:** most pairs are irrelevant. Once the two outermost lines are considered, moving the taller one inward can never help, the width only shrinks and the height is still capped by the shorter line, so many pairs can be skipped entirely without checking them.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Checking every pair treats each one as independently unpredictable, but the two outermost lines already guarantee the widest possible container, so every other candidate pair necessarily has a smaller or equal width. That means any candidate that could still beat the current best must compensate for its smaller width with a taller capping height, a strictly narrower condition than "just try everything". Starting from the two ends and always discarding whichever line is currently the shorter one, since keeping it while narrowing the width can only ever hurt, guarantees that every discarded pair really could never have been better than one already considered, collapsing an O(n squared) all-pairs search into a single O(n) sweep that only ever considers pairs that had a genuine chance of improving the answer.

Use two pointers starting at the two ends of the array. Compute the area for the current pair, then move whichever pointer points to the shorter line inward, since that shorter line is the limiting factor and keeping it while shrinking the width could only ever produce a smaller or equal area; only moving the shorter line gives any chance of finding a taller line that might improve the result.

---

## 9. Optimized Solution

Two pointers from both ends, always moving the pointer at the currently shorter line inward.

### Dry run for height = [1, 8, 6, 2, 5, 4, 8, 3, 7]

| Left | Right | Area | Action | Why |
|---|---|---|---|---|
| index 0 (height 1) | index 8 (height 7) | width 8, height 1, area 8 | left is shorter, move left inward | Height 1 at index 0 is the bottleneck; keeping it while narrowing the width from either side could never beat this area, so it is discarded |
| index 1 (height 8) | index 8 (height 7) | width 7, height 7, area 49 | right is shorter, move right inward | Height 7 at index 8 is now the bottleneck, since height 8 at index 1 is taller; index 8 is discarded in favor of exploring a possibly taller line further left |
| index 1 (height 8) | index 7 (height 3) | width 6, height 3, area 18 | right is shorter, move right inward | Height 3 remains the bottleneck against the still-tall index 1, so the right pointer continues moving inward looking for something taller |

![](../images/container-with-most-water/1784747135823-965474215.png)

*Optimized: two pointers from both ends, always moving the shorter line inward*

**python**

```python
def max_area(height):
    left, right = 0, len(height) - 1
    best = 0
    while left < right:
        width = right - left
        current_area = width * min(height[left], height[right])
        best = max(best, current_area)
        if height[left] < height[right]:
            left += 1                                             # the left line is the limiting factor, move it
        else:
            right -= 1                                              # the right line is the limiting factor, move it
    return best


if __name__ == "__main__":
    print(max_area([1, 8, 6, 2, 5, 4, 8, 3, 7]))
```

**java**

```java
import java.util.*;

public class Main {
    int maxArea(int[] height) {
        int left = 0, right = height.length - 1;
        int best = 0;
        while (left < right) {
            int width = right - left;
            int currentArea = width * Math.min(height[left], height[right]);
            best = Math.max(best, currentArea);
            if (height[left] < height[right]) {
                left++;                                                    // the left line is the limiting factor, move it
            } else {
                right--;                                                      // the right line is the limiting factor, move it
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxArea(new int[]{1, 8, 6, 2, 5, 4, 8, 3, 7}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxArea(vector<int>& height) {
    int left = 0, right = (int)height.size() - 1;
    int best = 0;
    while (left < right) {
        int width = right - left;
        int currentArea = width * min(height[left], height[right]);
        best = max(best, currentArea);
        if (height[left] < height[right]) {
            left++;                                                       // the left line is the limiting factor, move it
        } else {
            right--;                                                         // the right line is the limiting factor, move it
        }
    }
    return best;
}

int main() {
    vector<int> height = {1, 8, 6, 2, 5, 4, 8, 3, 7};
    cout << maxArea(height) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), the pointers together traverse the array at most once.  
> **Space:** O(1) extra.

### Why This Works

Every time the shorter line is moved inward and discarded, it is provably impossible for that exact line, paired with anything on the other side of its current partner, to ever produce a better area than what pairing it with its current partner already achieved, since its own height is already the limiting factor and every other candidate on that side is at most as far away. This means no potentially-optimal pair is ever skipped, only pairs that are mathematically guaranteed to be no better than one already checked, so the true maximum is still found despite never comparing most of the n squared possible pairs directly.

| Situation | Why the shorter line can be safely discarded |
|---|---|
| The left line is shorter | Every pair pairing this same left line with a different right line inside the current range is at most as wide and still capped by this same shorter left height, so none could beat the current pair |
| The right line is shorter (or tied) | Symmetrically, discarding the right line is safe for the same reason, with left and right roles swapped |

### Code walkthrough

- width is recomputed every iteration as right minus left, since the range between the two pointers shrinks by exactly one position every time either pointer moves.
- The current area is computed and compared against best before deciding which pointer to move, since every valid pair, including the very first one, must be considered as a candidate for the maximum.
- Comparing the two heights determines which single pointer advances, moving only the one at the currently shorter line, never both at once.
- The loop condition left less than right guarantees the scan terminates exactly when every pair has either been directly checked or safely proven no better than one that was.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (check every pair) | O(n squared) | O(1) | Every one of the n choose 2 pairs is directly computed and compared |
| Optimized (two pointers, discard the shorter line) | O(n) | O(1) | Each pointer moves inward at most n times total, discarding a provably suboptimal line at every step |

---

## 11. Key Takeaways

The correctness of always moving the shorter line rests on a small but important argument: keeping the shorter line while narrowing the width can never produce a better area, since both the width and the capping height would only get worse or stay the same, so the only line worth ever moving is the current bottleneck.

### Common mistakes

- Moving the taller line instead of the shorter one, which throws away potentially better pairs since the shorter line remains the bottleneck regardless of which side is moved.
- Forgetting to compute and compare the area before moving a pointer, which would skip checking some valid pairs, including possibly the very first one, entirely.
- Assuming the optimal answer must involve the two tallest lines in the array, when in fact width and height trade off against each other, meaning a pair of moderately tall, widely spaced lines can beat a pair of very tall but close-together ones.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| All lines the same height | The widest pair, the two outermost lines, is always optimal, since height never varies and only width can differ between candidate pairs |
| Only two lines total | Trivially gives the one and only possible area, since left and right start and immediately equal the only two indices available |

### Interview tips

- State the "moving the shorter line is always safe" argument explicitly out loud, since it is exactly the kind of exchange argument interviewers want to hear reasoned through, not just applied.

> **If The Interviewer Says This, Think This**
> 
> "Maximize an area or capacity limited by the smaller of two values, with a distance factor that shrinks as you narrow the search" points toward two pointers from both ends, always moving the side responsible for the current limiting value.

### Interview Follow-up Questions

- How would you prove the exchange argument rigorously, not just intuitively? Fix the shorter line at some position; every candidate partner on the far side of its current partner has a width no larger than the current pair's width and is still capped by the same shorter height, so no such candidate could ever exceed the current area.
- What if the containers needed to hold a minimum amount of water, not maximum? The same two-pointer structure no longer directly applies, since minimizing typically wants the narrowest valid container, a fundamentally different search, often just the smallest adjacent gap.
- How does this relate to Trapping Rain Water? Trapping Rain Water asks for the total water trapped across the entire array, not the single best pair of walls, requiring a different technique, prefix and suffix maximum heights, or a two-pointer variant tracking both sides' running maximums, rather than this problem's single best-pair search.

### Pattern Connections

- Same "two pointers from both ends, discard the provably worse side" exchange-argument structure as Two Sum II, just with an area-maximizing goal instead of a sum-matching one.
- Direct conceptual ancestor of Trapping Rain Water, which extends the same "shorter side is the bottleneck" insight to accumulate water across an entire array rather than just the single best pair.
- Same "starting from the extremes guarantees one factor is maximized, so only the other factor needs improving" reasoning as Squares of a Sorted Array's valley-shape exploitation, applied here to width instead of magnitude.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized: O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Two pointers converging from both ends, always discarding the line that is currently the shorter, limiting one
- **Core Idea:** Starting from the widest possible container, only moving the pointer at the shorter line can ever improve the area, since keeping it while narrowing the width can only ever hurt or tie
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** When a result depends on a limiting factor and a shrinking factor together, always move the side responsible for the limiting factor, since the alternative is provably never better
- **Interview Difficulty:** Medium
- **One-line memory trick:** The shorter wall is the problem; move it, not the taller one

---

# Practice in the code editor

## Problem

You are given an integer array height of length n. There are n vertical lines drawn such that the two endpoints of the i-th line are (i, 0) and (i, height[i]).

Find two lines that together with the x-axis form a container, such that the container contains the most water.

Return the maximum amount of water a container can store.

Notice that you may not slant the container. The amount of water between lines i and j (i < j) is (j - i) * min(height[i], height[j]), because the water level can not rise above the shorter of the two lines. The lines in between do not block the water.

Input format: the first line contains n. The second line contains the n heights separated by spaces.

Output format: print a single integer, the maximum amount of water.

## Examples

**Example 1**

```
Input:  height = [1,8,6,2,5,4,8,3,7]
Output: 49
```

The best pair is the line at index 1 (height 8) and the line at index 8 (height 7). The width is 8 - 1 = 7 and the water level is min(8, 7) = 7, so the area is 7 * 7 = 49.
**Example 2**

```
Input:  height = [1,1]
Output: 1
```

There is only one pair of lines. The width is 1 and the height is 1, so the area is 1.

## Constraints

- `n == height.length`
- `2 <= n <= 10^5`
- `0 <= height[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

The water held between two lines is limited by the SHORTER of the two, multiplied by the distance between them; checking every pair directly is correct but too slow for large inputs.

</details>

<details><summary>Hint 2</summary>

Start with the widest possible container, using two pointers at the very first and very last line.

</details>

<details><summary>Hint 3</summary>

At each step, the shorter of the two current lines is the bottleneck limiting the area; moving that shorter line's pointer inward is the only way a larger area could possibly be found, since moving the taller line's pointer inward can only shrink the width without helping the height.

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
    // Print the maximum amount of water that can be contained between any
    // two lines of height.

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
        // Print the maximum amount of water that can be contained between any
        // two lines of height.
    }
}

```

**python**

```python
def main():
    n = int(input())
    height = list(map(int, input().split()))

    # Write your solution here.
    # Print the maximum amount of water that can be contained between any
    # two lines of height.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const height = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the maximum amount of water that can be contained between any
// two lines of height.

```

## Sample test cases

**Test 1**

Input:

```
9
1 8 6 2 5 4 8 3 7
```

Expected output:

```
49
```
**Test 2**

Input:

```
2
1 1
```

Expected output:

```
1
```

