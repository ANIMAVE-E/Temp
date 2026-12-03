# Two Sum II - Input Array Is Sorted

Difficulty: **Intermediate** · Level 2 · 7 min read · Tags: two-pointers · Category: Two Pointers

> Brute force to optimized: checking every pair versus two pointers guided by the sorted order.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/two-sum-ii-input-array-is-sorted  
Code editor: https://algorithmxlr8.io/solve-dsa/two-sum-ii-input-array-is-sorted

## 1. Problem Statement

Given a 1 indexed array of integers **numbers** that is already sorted in non decreasing order, find two numbers that add up to a specific **target**, and return their 1 indexed positions.

![](../images/two-sum-ii-input-array-is-sorted/1784887350355-622476926.png)

*Two pointers from both ends, moving based directly on comparing the sum to the target*

| Aspect | Detail |
|---|---|
| Input | numbers, a 1-indexed sorted (non-decreasing) integer array, and target, an integer |
| Output | The 1-indexed positions of the two numbers that sum to target |
| Goal | Find this in O(n) time and O(1) space, exploiting the sorted order |
| Constraints | 2 <= numbers.length <= 30000, -1000 <= numbers[i] <= 1000, numbers sorted in non-decreasing order, exactly one solution exists |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The array is already sorted | Sortedness lets the search direction be decided instantly, without checking every pair |
| Need exactly one pair summing to a target | Two pointers from both ends, moving based on whether the current sum is too small or too large |
| O(1) space is achievable, unlike the unsorted Two Sum | No hash map needed; sorted order alone determines the correct move |

---

## 3. Understand the Problem

Given a 1 indexed array of integers **numbers** that is already sorted in non decreasing order, find two numbers that add up to a specific **target**, and return their 1 indexed positions.

> **Analogy: Balancing a Scale With Sorted Weights**
> 
> Like having a row of weights already arranged from lightest to heaviest, and needing to pick exactly two that balance a target value, using the sorted arrangement to know instantly which direction to search next.

![](../images/two-sum-ii-input-array-is-sorted/1784747129326-244642407.png)

*Find the pair of numbers in the sorted array that adds up to the target*

---

## 4. Understand with Examples

### Example: numbers = [2, 7, 11, 15], target = 9

| Step | Result | Why |
|---|---|---|
| 2 plus 7 equals 9 | a valid pair at positions 1 and 2 | These are the two values whose sum exactly matches the target |
| Answer | [1, 2] | The 1-indexed positions of the two numbers that sum to 9 |

### Example: numbers = [2, 3, 4], target = 6

| Step | Result | Why |
|---|---|---|
| 2 plus 4 equals 6 | a valid pair at positions 1 and 3 | 2 and 4 are the two values, not necessarily adjacent, that sum to the target |
| Answer | [1, 3] | The 1-indexed positions of 2 and 4 |

### Edge case: numbers = [-1, 0], target = -1

Negative numbers work exactly the same way: -1 plus 0 equals -1, giving **[1, 2]**.

---

## 5. How Should We Think?

Before checking pairs blindly, notice the array being sorted is not incidental information, it is the single fact that determines exactly which direction to search next at every step, without ever having to guess.

> 💡 **Building the Intuition**
> 
> Observation 1: If the sum of the current smallest and largest candidates is too small, the only way to make it larger is to replace the smaller of the two with something bigger; since the array is sorted, that means moving the left pointer rightward, never the right pointer.  
>   
> Observation 2: Symmetrically, if the sum is too large, the only way to make it smaller is to replace the larger candidate with something smaller, which means moving the right pointer leftward.  
>   
> Observation 3: This means at every single comparison, exactly one direction is ever correct to move in, no guessing, no need to try both, since the sorted order rules out every other possibility with certainty.  
>   
> Observation 4: Because the two pointers only ever move toward each other, never apart, and never revisit a position, the entire array is scanned at most once in total, giving a linear pass instead of a quadratic all-pairs check.  
>   
> Whenever both a target-sum question and a sorted input appear together, the sorted order is the signal to reach for two pointers converging from both ends, since it guarantees exactly one correct direction to move at every step.

This is the canonical two-pointer template that every other "sorted array, find a pair or triple with some sum property" problem builds on, from 3Sum to Container With Most Water.

---

## 6. Brute Force Solution

Check every pair of positions directly, adding their values and comparing against the target.

### Step by step algorithm

- For every index i, check every later index j.
- If numbers[i] plus numbers[j] equals target, return their 1 indexed positions.

**python**

```python
def two_sum(numbers, target):
    n = len(numbers)
    for i in range(n):                                        # every pair is checked directly
        for j in range(i + 1, n):
            if numbers[i] + numbers[j] == target:
                return [i + 1, j + 1]
    return []


if __name__ == "__main__":
    print(two_sum([2, 7, 11, 15], 9))
```

**java**

```java
import java.util.*;

public class Main {
    int[] twoSum(int[] numbers, int target) {
        int n = numbers.length;
        for (int i = 0; i < n; i++) {                               // every pair is checked directly
            for (int j = i + 1; j < n; j++) {
                if (numbers[i] + numbers[j] == target) {
                    return new int[]{i + 1, j + 1};
                }
            }
        }
        return new int[]{};
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.twoSum(new int[]{2, 7, 11, 15}, 9)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> twoSum(vector<int>& numbers, int target) {
    int n = (int)numbers.size();
    for (int i = 0; i < n; i++) {                                // every pair is checked directly
        for (int j = i + 1; j < n; j++) {
            if (numbers[i] + numbers[j] == target) {
                return {i + 1, j + 1};
            }
        }
    }
    return {};
}

int main() {
    vector<int> numbers = {2, 7, 11, 15};
    vector<int> result = twoSum(numbers, 9);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The inner loop starts at j = i + 1, never at j = 0, so the same pair is never checked twice and an index is never paired with itself.
- The function returns 1-indexed positions directly at the point of the match, since the problem explicitly asks for 1-indexed positions, not the more common 0-indexed ones.
- The function returns as soon as a match is found, since the problem guarantees exactly one valid pair exists, so no further searching is ever needed once it is located.

---

## 7. Analyze the Brute Force

Every pair is directly checked, so the one valid pair is guaranteed to be found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), checking every pair.  
> **Space:** O(1) extra, no additional structure is used.

**Limitation:** this completely ignores the fact that the array is already sorted, which allows the search direction to be determined instantly at every step instead of checking every combination blindly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Checking every pair treats the array as if it carried no useful structure at all, re-deriving from scratch, for every single pair, information that sortedness already answers directly: whether the current pair's sum needs to grow or shrink to reach the target. Once that direction is known, there is exactly one sensible move, adjust whichever end is responsible, and trying anything else would be provably wasted effort, since sortedness guarantees no pair skipped this way could have been the answer. Starting from the two extremes and letting the comparison decide the next move, every step, collapses an all-pairs search into a single directed walk that never revisits ground already ruled out.

Use two pointers, one starting at the very first position and one at the very last. If the sum of the two values is too small, the only way to increase it is to move the left pointer inward to a larger value, since the array is sorted. If the sum is too large, move the right pointer inward to a smaller value. Repeat until the target sum is found.

---

## 9. Optimized Solution

Two pointers from both ends, guided directly by comparing the current sum to the target.

### Dry run for numbers = [2, 7, 11, 15], target = 9

| Left | Right | Sum | Action | Why |
|---|---|---|---|---|
| 2 (position 1) | 15 (position 4) | 17 | too large, move right pointer inward | 17 exceeds the target of 9, and since the array is sorted, only a smaller right-side value can reduce the sum |
| 2 (position 1) | 11 (position 3) | 13 | too large, move right pointer inward | 13 still exceeds 9, so the right pointer continues moving toward smaller values |
| 2 (position 1) | 7 (position 2) | 9 | matches target, return [1, 2] | The sum now exactly equals the target, so the current positions are the answer |

![](../images/two-sum-ii-input-array-is-sorted/1784747132239-454295953.png)

*Optimized: two pointers from both ends, moving based directly on comparing the sum to the target*

**python**

```python
def two_sum(numbers, target):
    left, right = 0, len(numbers) - 1
    while left < right:
        current_sum = numbers[left] + numbers[right]
        if current_sum == target:
            return [left + 1, right + 1]
        elif current_sum < target:
            left += 1                                             # sum too small, need a larger value
        else:
            right -= 1                                               # sum too large, need a smaller value
    return []


if __name__ == "__main__":
    print(two_sum([2, 7, 11, 15], 9))
```

**java**

```java
import java.util.*;

public class Main {
    int[] twoSum(int[] numbers, int target) {
        int left = 0, right = numbers.length - 1;
        while (left < right) {
            int currentSum = numbers[left] + numbers[right];
            if (currentSum == target) {
                return new int[]{left + 1, right + 1};
            } else if (currentSum < target) {
                left++;                                                     // sum too small, need a larger value
            } else {
                right--;                                                       // sum too large, need a smaller value
            }
        }
        return new int[]{};
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.twoSum(new int[]{2, 7, 11, 15}, 9)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> twoSum(vector<int>& numbers, int target) {
    int left = 0, right = (int)numbers.size() - 1;
    while (left < right) {
        int currentSum = numbers[left] + numbers[right];
        if (currentSum == target) {
            return {left + 1, right + 1};
        } else if (currentSum < target) {
            left++;                                                       // sum too small, need a larger value
        } else {
            right--;                                                         // sum too large, need a smaller value
        }
    }
    return {};
}

int main() {
    vector<int> numbers = {2, 7, 11, 15};
    vector<int> result = twoSum(numbers, 9);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), the pointers together traverse the array at most once.  
> **Space:** O(1) extra.

### Why This Works

At every step, the current sum being too small or too large rules out an entire set of possibilities in one comparison: if the sum is too small, every pair using the current right value paired with anything smaller than the current left value would be even smaller still, so only increasing the left pointer can ever help; symmetrically for a too-large sum. Because each move permanently eliminates a range of pairs that could never have been the answer, and the two pointers only ever converge, never diverge or repeat, every possible valid pair is guaranteed to be checked, or correctly ruled out, by the time the pointers meet.

| Comparison result | Correct move |
|---|---|
| Current sum equals target | Return the current positions immediately |
| Current sum is less than target | Move the left pointer rightward, toward larger values |
| Current sum is greater than target | Move the right pointer leftward, toward smaller values |

### Code walkthrough

- left and right start at the two true ends of the array, before any comparison has been made.
- current_sum is recomputed fresh at every iteration, since either pointer may have moved since the last comparison, changing what value it now represents.
- The three-way branch, equal, too small, too large, exhaustively covers every possible outcome of comparing current_sum to target, leaving no case unhandled.
- The returned positions add 1 to each 0-based index, directly converting to the 1-indexed positions the problem requires.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (check every pair) | O(n squared) | O(1) | Every pair is compared directly, ignoring the sorted order entirely |
| Optimized (two pointers from both ends) | O(n) | O(1) | A single pass; each comparison eliminates an entire range of impossible pairs at once |

---

## 11. Key Takeaways

This is the canonical two pointer problem: sortedness turns "which direction should I search" into a direct, guaranteed correct decision at every single step, removing the need to check every combination.

### Common mistakes

- Applying the hash map approach from the unsorted Two Sum problem here, which works but ignores the O(1) space, O(n) time two pointer solution that the sorted input specifically enables.
- Returning 0 indexed positions instead of the 1 indexed positions the problem explicitly asks for, an easy off-by-one mistake when adapting the standard unsorted Two Sum's return convention.
- Moving the wrong pointer when the sum is too large or too small, for instance moving the right pointer inward when the sum is too small, which would never bring the sum closer to the target and could loop without ever finding the answer.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Negative numbers and negative targets | Handled without any special casing, since the sum comparison logic works identically regardless of sign |
| A target achievable only using the two elements at the very ends of the array | Correctly found at the very first comparison, since the pointers start exactly there |

### Interview tips

- Explicitly contrast this with the unsorted Two Sum problem, explaining that sortedness is precisely what allows trading the O(n) space hash map for an O(1) space two pointer scan.

> **If The Interviewer Says This, Think This**
> 
> "Find a pair summing to a target, and the array is already sorted" points toward two pointers from both ends immediately, since sortedness is the signal that a hash map's extra space is no longer necessary.

### Interview Follow-up Questions

- How would you find all pairs summing to the target, not just one? Continue moving both pointers inward after recording a match, skipping past any duplicate values to avoid repeated pairs, instead of returning immediately.
- How would this extend to Three Sum, finding a triple summing to a target? Fix one value with an outer loop, then run this exact two-pointer scan on the remaining sorted sub-array for the other two values.
- What if numbers were not sorted? Either sort it first, paying O(n log n) upfront to then use this O(n) two-pointer scan, or fall back to the O(n) time, O(n) space hash map approach used for the original unsorted Two Sum.

### Pattern Connections

- The canonical template for every "sorted array, converging two pointers" problem, extended directly in Three Sum, 3Sum Closest, and 4Sum.
- Same "move whichever side is responsible for the sum being off-target" logic as Container With Most Water, just with a different quantity, sum vs. area, being compared against a target.
- Same foundational two-pointer convergence structure as Reverse String, though driven here by a sum comparison instead of an unconditional swap.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized: O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Two pointers converging from both ends of a sorted array, guided by comparing the current sum to the target
- **Core Idea:** Sortedness guarantees exactly one correct direction to move at every step: increase the left pointer when the sum is too small, decrease the right pointer when it is too large
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** A sorted input paired with a target-sum question is the classic signal to trade a hash map for a two-pointer scan, since sorted order alone determines the correct move at every step
- **Interview Difficulty:** Easy to Medium
- **One-line memory trick:** Too small, move left up; too big, move right down

---

# Practice in the code editor

## Problem

Given a 1-indexed array of integers numbers that is already sorted in non-decreasing order, find two numbers such that they add up to a specific target number. Let these two numbers be numbers[index1] and numbers[index2] where 1 <= index1 < index2 <= numbers.length.

Return the indices of the two numbers, index1 and index2, as an integer array [index1, index2] of length 2. The indices are 1-based, so the first element of the array has index 1.

The tests are generated such that there is exactly one solution. You may not use the same element twice, but two different positions may hold equal values.

Your solution must use only constant extra space.

Input format: the first line contains two integers n and target separated by a space. The second line contains the n integers of numbers, already sorted in non-decreasing order, separated by single spaces.

Output format: print index1 and index2 (1-based, index1 < index2) on one line, separated by a single space.

## Examples

**Example 1**

```
Input:  numbers = [2,7,11,15], target = 9
Output: [1,2]
```

The sum of 2 and 7 is 9. Therefore, index1 = 1, index2 = 2. We return [1, 2].
**Example 2**

```
Input:  numbers = [2,3,4], target = 6
Output: [1,3]
```

The sum of 2 and 4 is 6. Therefore index1 = 1, index2 = 3. We return [1, 3].
**Example 3**

```
Input:  numbers = [-1,0], target = -1
Output: [1,2]
```

The sum of -1 and 0 is -1. Therefore index1 = 1, index2 = 2. We return [1, 2].

## Constraints

- `2 <= numbers.length <= 3 * 10^4`
- `-1000 <= numbers[i] <= 1000`
- `numbers is sorted in non-decreasing order`
- `-1000 <= target <= 1000`
- `The tests are generated such that there is exactly one solution`

## Hints

<details><summary>Hint 1</summary>

Because the array is already sorted, you don't need a hash map the way plain Two Sum does; the sortedness itself can be exploited directly.

</details>

<details><summary>Hint 2</summary>

Use two pointers, one starting at the very beginning and one at the very end of the array.

</details>

<details><summary>Hint 3</summary>

If the sum at the two pointers is too small, the left pointer must move right (to increase the sum); if it's too large, the right pointer must move left (to decrease the sum); if it matches, you've found the answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    long long target;
    cin >> n >> target;
    vector<long long> numbers(n);
    for (int i = 0; i < n; i++) cin >> numbers[i];

    // Write your solution here.
    // Print the two 1-indexed indices (space-separated) of the numbers that
    // add up to target, index1 < index2.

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
        long target = sc.nextLong();
        long[] numbers = new long[n];
        for (int i = 0; i < n; i++) numbers[i] = sc.nextLong();

        // Write your solution here.
        // Print the two 1-indexed indices (space-separated) of the numbers that
        // add up to target, index1 < index2.
    }
}

```

**python**

```python
def main():
    n, target = map(int, input().split())
    numbers = list(map(int, input().split()))

    # Write your solution here.
    # Print the two 1-indexed indices (space-separated) of the numbers that
    # add up to target, index1 < index2.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, target] = data[0].split(/\s+/).map(Number);
const numbers = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the two 1-indexed indices (space-separated) of the numbers that
// add up to target, index1 < index2.

```

## Sample test cases

**Test 1**

Input:

```
4 9
2 7 11 15
```

Expected output:

```
1 2
```
**Test 2**

Input:

```
3 6
2 3 4
```

Expected output:

```
1 3
```
**Test 3**

Input:

```
2 -1
-1 0
```

Expected output:

```
1 2
```

