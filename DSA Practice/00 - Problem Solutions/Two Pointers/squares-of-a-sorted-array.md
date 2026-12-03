# Squares of a Sorted Array

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: two-pointers, sorting · Category: Two Pointers

> Brute force to optimized: square then sort versus two pointers filling the result from the back.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/squares-of-a-sorted-array  
Code editor: https://algorithmxlr8.io/solve-dsa/squares-of-a-sorted-array

## 1. Problem Statement

Given an integer array **nums** sorted in non decreasing order, possibly containing negative numbers, return an array of the squares of every number, also sorted in non decreasing order.

![](../images/squares-of-a-sorted-array/1784886941810-457649474.png)

*The largest squares always sit at one of the two ends; fill the result from the back*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array sorted in non-decreasing order, possibly containing negatives |
| Output | An array of the squares of every value, sorted in non-decreasing order |
| Goal | Produce this efficiently, without a full re-sort of the squared values |
| Constraints | 1 <= nums.length <= 10000, -10000 <= nums[i] <= 10000, nums is sorted in non-decreasing order |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Input is sorted, but squaring a range spanning negatives and positives is not monotonic | The largest-magnitude values are always at one of the two ends, never in the middle |
| Need the result built in sorted order | Fill the result from the largest value down, working from the back |
| Comparing magnitude across negative and positive values | Two pointers starting at both ends, always taking whichever end has the larger square |

---

## 3. Understand the Problem

Given an integer array **nums** sorted in non decreasing order, possibly containing negative numbers, return an array of the squares of every number, also sorted in non decreasing order.

> **Analogy: Ranking Distances From Zero on a Number Line**
> 
> Like a sorted number line where both very negative and very positive numbers can end up far from zero, and squaring collapses that distance into a single positive value, meaning the largest squares always come from whichever end of the line is currently farthest from zero.

![](../images/squares-of-a-sorted-array/1784729233626-852871109.png)

*The largest squares always come from one of the two ends of the sorted array*

---

## 4. Understand with Examples

### Example: nums = [-4, -1, 0, 3, 10]

| Step | Result | Why |
|---|---|---|
| Squaring every value: 16, 1, 0, 9, 100 | sorted ascending | Once squared, the values no longer follow nums' original order; they must be rearranged into ascending order separately |
| Answer | [0, 1, 9, 16, 100] | This is the ascending order of the squared values 16, 1, 0, 9, 100 |

### Example: nums = [-7, -3, 2, 3, 11]

| Step | Result | Why |
|---|---|---|
| Squaring every value: 49, 9, 4, 9, 121 | sorted ascending | Two different original values, -3 and 3, happen to square to the same result, 9, and both appear together in the sorted output |
| Answer | [4, 9, 9, 49, 121] | The squared values sorted ascending, including the tied pair of 9s |

### Edge case: nums = [0]

With a single value of 0, its square is trivially **[0]**.

---

## 5. How Should We Think?

Before sorting the squared values from scratch, notice nums itself is already sorted, and squaring does something very specific to a sorted range that spans both negative and non-negative values: it does not preserve order, but it does preserve a predictable shape.

> 💡 **Building the Intuition**
> 
> Observation 1: In a sorted array containing both negative and non-negative values, magnitude, distance from zero, does not increase monotonically from left to right; it decreases toward zero and then increases again, a "valley" shape.  
>   
> Observation 2: Once squared, the largest resulting values can therefore only come from the two far ends of the original array, never from anywhere in the middle, since the middle is exactly where magnitude is smallest.  
>   
> Observation 3: Comparing the square of the current leftmost remaining value against the square of the current rightmost remaining value, at every step, always correctly identifies which one is the next-largest square overall, since nothing between them could ever be larger.  
>   
> Observation 4: Filling the result array from its last position backward, placing the larger of the two current end candidates each time and moving that side's pointer inward, builds the fully sorted result in exactly one pass, using the two-pointer structure instead of any comparison-based sort.  
>   
> Whenever squaring, or any other non-monotonic transformation, turns a sorted range into a "valley" or "peak" shape, the extreme values are always found at the two ends, and two pointers converging from those ends can extract them in the correct order directly.

This is the same "exploit a known shape instead of re-sorting" insight that also justified merging from the back in Merge Sorted Array, just applied here to a valley-shaped transformation instead of a straightforward merge.

---

## 6. Brute Force Solution

Square every value directly, then sort the resulting array from scratch.

### Step by step algorithm

- Square every element of nums.
- Sort the resulting array of squares.

**python**

```python
def sorted_squares(nums):
    squares = [x * x for x in nums]
    squares.sort()                                            # sorts the squares from scratch
    return squares


if __name__ == "__main__":
    print(sorted_squares([-4, -1, 0, 3, 10]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] sortedSquares(int[] nums) {
        int[] squares = new int[nums.length];
        for (int i = 0; i < nums.length; i++) squares[i] = nums[i] * nums[i];
        Arrays.sort(squares);                                          // sorts the squares from scratch
        return squares;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.sortedSquares(new int[]{-4, -1, 0, 3, 10})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> sortedSquares(vector<int>& nums) {
    vector<int> squares(nums.size());
    for (int i = 0; i < (int)nums.size(); i++) squares[i] = nums[i] * nums[i];
    sort(squares.begin(), squares.end());                              // sorts the squares from scratch
    return squares;
}

int main() {
    vector<int> nums = {-4, -1, 0, 3, 10};
    vector<int> result = sortedSquares(nums);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The squares are computed independently and in the original array's order, since at this stage no attempt is made to exploit any structure at all.
- Sorting is applied to the full list of squares only after every one of them has been computed, since a partial sort would be meaningless before all values are known.
- No special handling exists for negative numbers here, since squaring itself already naturally converts any negative value into a positive one before sorting.

---

## 7. Analyze the Brute Force

Squaring every value and sorting the result is correct.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by the sort.  
> **Space:** O(n), for the squares array (plus whatever the sort itself needs).

**Limitation:** the original array is already sorted, and squaring only ever changes the relative order near the boundary between negative and non negative values, information a full sort completely ignores.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Sorting the squared values from scratch throws away a very specific fact: nums was already sorted before squaring, and squaring a sorted range that straddles zero does not scramble it randomly, it folds it into a valley shape, decreasing then increasing in magnitude. That means the same comparison-based work a general sort would do is largely redundant: the two candidates that could possibly be the current largest square are always sitting at the two ends of what remains, never buried somewhere in the middle where a general sort would still have to go looking. Comparing just those two candidates, once per output position, and advancing whichever side loses, replaces an O(n log n) sort with an O(n) single pass, since exactly one comparison decides each output position instead of the many comparisons a full sort performs.

Since the array is sorted, the values with the largest magnitude (farthest from 0) are always found at one of the two ends. Use two pointers starting at both ends, comparing the absolute values (or equivalently the squares) at each end, and placing the larger square into the last remaining slot of the result array, filled from the back, moving whichever pointer produced the larger value inward.

---

## 9. Optimized Solution

Two pointers from both ends, filling the result array from the back with the larger of the two candidate squares.

### Dry run for nums = [-4, -1, 0, 3, 10]

| Left candidate | Right candidate | Larger square | Placed at the back | Why |
|---|---|---|---|---|
| -4 (square 16) | 10 (square 100) | 100 | index 4 | 10 is farther from zero than -4, so its square is the largest remaining value overall, correctly taking the very last position |
| -4 (square 16) | 3 (square 9) | 16 | index 3 | With 10 already placed, -4 is now farther from zero than the remaining right candidate, 3, so its square takes the next position |
| -1 (square 1) | 3 (square 9) | 9 | index 2 | 3 is now farther from zero than -1, so its square is the next-largest remaining value |
| -1 (square 1) | 0 (square 0) | 1 | index 1 | -1 is farther from zero than 0, so its square, though small, still beats 0's square |
| 0 (square 0) | 0 (square 0) | 0 | index 0 | Only one candidate remains, since both pointers have converged on the same middle element, so it is placed in the final, smallest-value position |

![](../images/squares-of-a-sorted-array/1784729235171-312080268.png)

*Optimized: two pointers from both ends, filling the result from the back with the larger square*

**python**

```python
def sorted_squares(nums):
    n = len(nums)
    result = [0] * n
    left, right = 0, n - 1
    for pos in range(n - 1, -1, -1):
        left_square = nums[left] * nums[left]
        right_square = nums[right] * nums[right]
        if left_square > right_square:
            result[pos] = left_square                              # the left end has the larger magnitude
            left += 1
        else:
            result[pos] = right_square                               # the right end has the larger magnitude
            right -= 1
    return result


if __name__ == "__main__":
    print(sorted_squares([-4, -1, 0, 3, 10]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] sortedSquares(int[] nums) {
        int n = nums.length;
        int[] result = new int[n];
        int left = 0, right = n - 1;
        for (int pos = n - 1; pos >= 0; pos--) {
            int leftSquare = nums[left] * nums[left];
            int rightSquare = nums[right] * nums[right];
            if (leftSquare > rightSquare) {
                result[pos] = leftSquare;                                    // the left end has the larger magnitude
                left++;
            } else {
                result[pos] = rightSquare;                                     // the right end has the larger magnitude
                right--;
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.sortedSquares(new int[]{-4, -1, 0, 3, 10})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> sortedSquares(vector<int>& nums) {
    int n = (int)nums.size();
    vector<int> result(n);
    int left = 0, right = n - 1;
    for (int pos = n - 1; pos >= 0; pos--) {
        int leftSquare = nums[left] * nums[left];
        int rightSquare = nums[right] * nums[right];
        if (leftSquare > rightSquare) {
            result[pos] = leftSquare;                                      // the left end has the larger magnitude
            left++;
        } else {
            result[pos] = rightSquare;                                       // the right end has the larger magnitude
            right--;
        }
    }
    return result;
}

int main() {
    vector<int> nums = {-4, -1, 0, 3, 10};
    vector<int> result = sortedSquares(nums);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass filling the result from both ends.  
> **Space:** O(n), for the result array, no extra space beyond that.

### Why This Works

At every step, the value placed is guaranteed to be the largest square among everything not yet placed, since it is chosen as the larger of the two candidates that could possibly be the largest, the current two ends of the shrinking window; nothing strictly between those two ends could ever have a larger magnitude, since the array is sorted and both ends are moving strictly inward, away from the middle where magnitude is smallest. Filling from the largest position backward to the smallest therefore produces the array in fully correct ascending order by the time the pass completes.

| Comparison outcome | Action |
|---|---|
| Left candidate's square is larger | Place it at the current back position, then move the left pointer inward (rightward) |
| Right candidate's square is larger or equal | Place it at the current back position, then move the right pointer inward (leftward) |

### Code walkthrough

- left and right start at index 0 and n minus 1 respectively, the two true ends of the original sorted array, before any values have been placed.
- The output loop runs from n minus 1 down to 0, filling the result array from its last index backward, matching the fact that each step determines the next-largest remaining value, not the next-smallest.
- Both candidate squares are computed fresh at every step, since either pointer may have moved since the last comparison, changing which value that side currently represents.
- Exactly one of the two pointers advances per iteration, never both, since only one value is consumed, placed into the result, at each step.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (square then sort) | O(n log n) | O(n) | Ignores the valley shape squaring produces on a sorted input, redoing comparisons a two-pointer scan would never need |
| Optimized (two pointers from both ends) | O(n) | O(n) | A single pass, comparing only the two current end candidates at each step |

---

## 11. Key Takeaways

This problem is a clean example of exploiting sortedness at the two extremes: since squaring is not monotonic across a range that includes both negative and positive values, the two largest-magnitude candidates are always found by comparing the two current ends, never anywhere in the middle.

### Common mistakes

- Comparing nums[left] and nums[right] directly instead of their squares, or absolute values, which gives the wrong comparison since a very negative number is smaller in raw value but can have a much larger square.
- Filling the result array from the front instead of the back, which would require knowing each value's final position ahead of time, undermining the whole point of building it directly from the largest square down.
- Forgetting that the left and right pointers can end up pointing at the same index, an odd-length array with the smallest-magnitude value in the middle, which still needs to be handled correctly as the very last remaining candidate, not skipped.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| An array of all non-negative numbers | The two pointer approach still works correctly, always picking from the right end, the current largest value, until it degenerates to effectively a single pointer scan |
| A single element array | Trivially returns its own square, since left and right both start and immediately end at the same single index |

### Interview tips

- Point out explicitly that the brute force's O(n log n) sort is beaten here specifically because squaring a sorted array is not itself sorted, but is a simple "valley" shape, decreasing then increasing, which two pointers from the ends can exploit directly.

> **If The Interviewer Says This, Think This**
> 
> "A sorted array transformed by a non-monotonic function, like squaring" points toward thinking about the resulting shape, valley or peak, and whether the two current ends of a shrinking window always hold the next extreme value.

### Interview Follow-up Questions

- What if the array needed to be sorted by descending square instead of ascending? Fill the result array from the front instead of the back, still comparing the two end candidates and placing the larger one first each time.
- How would this generalize to any non-monotonic but "unimodal" transformation, one that only changes direction once, not just squaring? The same two-pointer approach from both ends works for any transformation that produces a single valley or peak shape over a sorted input, not specifically x squared.
- Could this be done without knowing n in advance, such as a stream? No, the two-pointer approach fundamentally needs both ends of the array accessible upfront; a true single-pass stream would need a different strategy, likely buffering or an entirely different algorithm.

### Pattern Connections

- Same "exploit a known shape instead of re-sorting from scratch" insight as Merge Sorted Array's backward merge, just applied to a valley shape instead of two separately sorted halves.
- Same "two pointers converging from both ends" structure as Container With Most Water and Valid Palindrome, though the comparison criterion differs in each case.
- Same "fill the result from the correct end based on which direction values are being determined" technique reused whenever an output must be built in an order opposite to how candidates are naturally compared.

> **Complexity Summary**
> 
> Brute force: O(n log n) time, O(n) space.  
> Optimized: O(n) time, O(n) space (for the output only).

---

## 12. Final Summary

- **Pattern:** Two pointers converging from both ends of a sorted array, exploiting the valley shape squaring creates
- **Core Idea:** The largest-magnitude value is always at one of the two current ends of the shrinking window, so filling the result from the back with the larger of the two end squares produces sorted output in one pass
- **Time:** O(n)
- **Space:** O(n), for the output array only
- **Most Important Observation:** A sorted array run through a non-monotonic but unimodal transformation like squaring produces a predictable valley shape, letting two pointers replace a full re-sort
- **Interview Difficulty:** Easy
- **One-line memory trick:** Biggest square is always at one of the two ends; fill the answer backward

---

# Practice in the code editor

## Problem

Given an integer array nums sorted in non-decreasing order, return an array of the squares of each number sorted in non-decreasing order.

Because nums can contain negative numbers, squaring can change the order: a negative number with a large absolute value becomes a large square. For example, -4 is smaller than 3 but 16 is larger than 9. The result must contain exactly one square for every element of nums, duplicates included, arranged from smallest to largest.

Follow up: squaring each element and sorting the new array is very trivial. Could you find an O(n) solution using a different approach, for example two pointers that start at both ends of nums?

Input format: The first line contains the integer n, the length of nums. The second line contains the n integers of nums in non-decreasing order, separated by spaces.

Output format: Print the n squared values in non-decreasing order on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  nums = [-4,-1,0,3,10]
Output: [0,1,9,16,100]
```

After squaring, the array becomes [16,1,0,9,100]. After sorting, it becomes [0,1,9,16,100].
**Example 2**

```
Input:  nums = [-7,-3,2,3,11]
Output: [4,9,9,49,121]
```

The squares are [49,9,4,9,121]. Sorted, they are [4,9,9,49,121]. Both -3 and 3 give 9, so 9 appears twice.

## Constraints

- `1 <= nums.length <= 10^4`
- `-10^4 <= nums[i] <= 10^4`
- `nums is sorted in non-decreasing order`

## Hints

<details><summary>Hint 1</summary>

Squaring every value and then sorting the result works but takes O(n log n); since the input is already sorted, a faster approach exists.

</details>

<details><summary>Hint 2</summary>

The largest squared value can only ever come from one of the two ENDS of the original array, since the most negative and most positive values are the ones farthest from zero.

</details>

<details><summary>Hint 3</summary>

Use two pointers starting at both ends, comparing the absolute values at each end; repeatedly place the larger square into the back of the result array and move that pointer inward, building the result from largest to smallest.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the squares of nums, sorted in non-decreasing order, space-separated.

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
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();

        // Write your solution here.
        // Print the squares of nums, sorted in non-decreasing order, space-separated.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the squares of nums, sorted in non-decreasing order, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the squares of nums, sorted in non-decreasing order, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
5
-4 -1 0 3 10
```

Expected output:

```
0 1 9 16 100
```
**Test 2**

Input:

```
5
-7 -3 2 3 11
```

Expected output:

```
4 9 9 49 121
```

