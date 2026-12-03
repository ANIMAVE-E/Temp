# 4Sum

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: two-pointers, sorting · Category: Two Pointers

> Brute force to optimized: checking every quadruplet with a dedup set versus sorting and nested two pointers.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/four-sum  
Code editor: https://algorithmxlr8.io/solve-dsa/four-sum

## 1. Problem Statement

Given an array **nums** and an integer **target**, return every unique quadruplet of four numbers from the array that sum exactly to target.

![](../images/four-sum/1784887821755-594349389.png)

*Sort the array, fix two values with nested loops, then two pointers find the remaining pair*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array, and target, an integer |
| Output | Every unique quadruplet of four numbers from nums summing exactly to target |
| Goal | Find all distinct quadruplets efficiently, without a brute-force dedup set over every combination |
| Constraints | 1 <= nums.length <= 200, -1000000000 <= nums[i] <= 1000000000, -1000000000 <= target <= 1000000000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Need exactly 4 values summing to a target, all unique combinations | Sort first: uniqueness and duplicate-skipping become direct, adjacent-value checks |
| Same shape as 3Sum, one level deeper | Fix the first two values with nested loops, then two pointers for the last two |
| Must avoid returning duplicate quadruplets | Skip over duplicate values at every one of the four positions during the scan itself, not via a set |

---

## 3. Understand the Problem

Given an array **nums** and an integer **target**, return every unique quadruplet of four numbers from the array that sum exactly to target.

> **Analogy: Finding Every Way Four Coins Add Up to an Exact Total**
> 
> Like searching a pile of coins of different denominations for every distinct combination of exactly four coins that adds up to one specific total amount, without listing the same combination twice.

![](../images/four-sum/1784747343944-58001935.png)

*Find every distinct combination of four numbers that sums to the target*

---

## 4. Understand with Examples

### Example: nums = [1, 0, -1, 0, -2, 2], target = 0

| Quadruplet | Sum | Why |
|---|---|---|
| [-2, -1, 1, 2] | -2 + -1 + 1 + 2 = 0 | These four distinct values, taken from the array, sum exactly to the target |
| [-2, 0, 0, 2] | -2 + 0 + 0 + 2 = 0 | Both copies of 0 present in nums are used here, alongside -2 and 2 |
| [-1, 0, 0, 1] | -1 + 0 + 0 + 1 = 0 | The other valid combination using both copies of 0, alongside -1 and 1 |

### Example: nums = [2, 2, 2, 2, 2], target = 8

| Step | Result | Why |
|---|---|---|
| The only possible combination of four values is 2, 2, 2, 2 | summing to 8 | With every value identical, there is exactly one possible multiset of four values to choose, regardless of which specific indices are picked |
| Answer | [[2, 2, 2, 2]] | Only one distinct quadruplet exists, even though many different index combinations produce it |

### Edge case: fewer than 4 elements in nums

If nums has fewer than four elements, no quadruplet can even be formed, so the answer is an **empty list**.

---

## 5. How Should We Think?

Before searching for four values independently, notice this is structurally identical to 3Sum, just with one extra value to fix first, and 3Sum itself was already "fix one value, then two-pointer scan for the remaining pair".

> 💡 **Building the Intuition**
> 
> Observation 1: Finding 4 values summing to a target can be broken down as "fix the first value, then find 3 remaining values summing to target minus that first value", which is exactly the 3Sum sub-problem.  
>   
> Observation 2: 3Sum itself breaks down the same way: "fix one value, then find 2 remaining values summing to a reduced target", which is the two-pointer Two Sum II structure.  
>   
> Observation 3: So 4Sum is really just two nested "fix one value" layers wrapped around the same sorted two-pointer core: fix the first value, fix the second value, searching only from where the first left off, then two pointers scan the rest for the final pair.  
>   
> Observation 4: Sorting up front is what makes both the two-pointer scan and duplicate avoidance direct: once sorted, any repeated value sits immediately next to its duplicates, so skipping "the same value as last time" at any of the four positions is a simple adjacent-element check, no set or hash map needed at all.  
>   
> Whenever a k-Sum problem needs one more fixed value than a version already solved, wrap one more nested loop, with duplicate-skipping, around the existing solution's core, rather than re-deriving the whole approach from scratch.

This same nesting keeps working for 5Sum, 6Sum, or general k-Sum: each additional fixed value costs one more loop, but the innermost two-pointer scan for the final pair never changes.

---

## 6. Brute Force Solution

Check every combination of four indices directly, summing their values and collecting every distinct combination that matches the target, using a set of sorted tuples to avoid duplicates.

### Step by step algorithm

- For every combination of four indices, check whether the four values sum to target.
- If they do, sort the four values and add them to a set of found quadruplets, so duplicates collapse automatically.

**python**

```python
def four_sum(nums, target):
    n = len(nums)
    found = set()
    for i in range(n):                                        # every combination of 4 indices is checked
        for j in range(i + 1, n):
            for k in range(j + 1, n):
                for l in range(k + 1, n):
                    if nums[i] + nums[j] + nums[k] + nums[l] == target:
                        quad = tuple(sorted([nums[i], nums[j], nums[k], nums[l]]))
                        found.add(quad)
    return [list(q) for q in found]


if __name__ == "__main__":
    print(four_sum([1, 0, -1, 0, -2, 2], 0))
```

**java**

```java
import java.util.*;

public class Main {
    List<List<Integer>> fourSum(int[] nums, int target) {
        int n = nums.length;
        Set<List<Integer>> found = new HashSet<>();
        for (int i = 0; i < n; i++) {                               // every combination of 4 indices is checked
            for (int j = i + 1; j < n; j++) {
                for (int k = j + 1; k < n; k++) {
                    for (int l = k + 1; l < n; l++) {
                        long sum = (long) nums[i] + nums[j] + nums[k] + nums[l];
                        if (sum == target) {
                            List<Integer> quad = Arrays.asList(nums[i], nums[j], nums[k], nums[l]);
                            Collections.sort(quad);
                            found.add(quad);
                        }
                    }
                }
            }
        }
        return new ArrayList<>(found);
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.fourSum(new int[]{1, 0, -1, 0, -2, 2}, 0));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> fourSum(vector<int>& nums, int target) {
    int n = (int)nums.size();
    set<vector<int>> found;
    for (int i = 0; i < n; i++) {                                // every combination of 4 indices is checked
        for (int j = i + 1; j < n; j++) {
            for (int k = j + 1; k < n; k++) {
                for (int l = k + 1; l < n; l++) {
                    long long sum = (long long)nums[i] + nums[j] + nums[k] + nums[l];
                    if (sum == target) {
                        vector<int> quad = {nums[i], nums[j], nums[k], nums[l]};
                        sort(quad.begin(), quad.end());
                        found.insert(quad);
                    }
                }
            }
        }
    }
    return vector<vector<int>>(found.begin(), found.end());
}

int main() {
    vector<int> nums = {1, 0, -1, 0, -2, 2};
    vector<vector<int>> result = fourSum(nums, 0);
    for (auto& q : result) {
        for (int v : q) cout << v << " ";
        cout << "| ";
    }
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The four nested loops enforce a strict increasing order among the four indices, so the same 4 indices are never checked in more than one order, and no index is ever reused within a single quadruplet.
- Sorting the 4 values before storing them normalizes each found quadruplet into one canonical form, since the same 4 values could otherwise be discovered via different index orders and look like different results.
- A set, not a list, collects the found quadruplets specifically because duplicate values, not just duplicate index combinations, need to collapse into a single entry in the final answer.

---

## 7. Analyze the Brute Force

Every possible quadruplet of indices is checked, and the set removes duplicates, so this is correct.

> **Time and Space Complexity**
> 
> **Time:** O(n to the 4th power), for the four nested loops.  
> **Space:** O(n), for the set of found quadruplets, not counting the output.

**Limitation:** exactly like 3Sum, sorting the array first and using two pointers for the last two positions turns two of the four nested loops into a linear scan, and makes duplicate skipping direct instead of relying on a set.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Checking all n to the 4th power index combinations and deduplicating afterward does two things the sorted structure could instead prevent from ever happening: it repeats work across index orders that are guaranteed to produce the same value combination, and it relies on a set, extra memory, hashing overhead, to clean up duplicates that never needed to be generated in the first place. Sorting first means every duplicate value sits adjacent to its copies, so skipping "try this exact value again at this position" is a single comparison against the previous position, not a lookup. And exactly as in 3Sum, once two values are fixed, the remaining two-value sub-problem is answered by the same converging two-pointer scan, since it is now just a smaller Two-Sum-on-sorted-array problem, needing no further nested search.

Sort the array first. Fix the first two values using two nested loops, skipping duplicate values at each position, then use two pointers on the remaining subarray to find pairs summing to the required remaining target, exactly like the two pointer step in 3Sum, just one level deeper.

---

## 9. Optimized Solution

Sort the array, fix the first two values with nested loops, then two pointers for the last two.

### Dry run for sorted nums = [-2, -1, 0, 0, 1, 2], target = 0

| First value | Second value | Remaining target | Two-pointer outcome | Why |
|---|---|---|---|---|
| -2 | -1 | 3 | left starts at 0, right at 2; after left advances past two 0s, 1 + 2 = 3 matches, found [-2,-1,1,2] | 0 and then another 0 are each tried against 2 but fall short of 3, until left reaches 1, whose sum with 2 exactly hits the remaining target |
| -2 | 0 (first occurrence) | 2 | left at 0, right at 2: 0 + 2 = 2 matches immediately, found [-2,0,0,2] | The very first pointer positions already sum to exactly the remaining target, so no pointer movement is needed before recording this quadruplet |
| -1 | 0 | 1 | left at 0, right at 2: 0 + 2 = 2 exceeds 1, right moves inward; then 0 + 1 = 1 matches, found [-1,0,0,1] | The initial pair overshoots the remaining target, so the right pointer steps inward to a smaller value until the sum exactly matches |

![](../images/four-sum/1784747346441-688545681.png)

*Optimized: sort first, fix the first two values, two pointers for the remaining pair*

**python**

```python
def four_sum(nums, target):
    nums.sort()
    n = len(nums)
    result = []
    for i in range(n - 3):
        if i > 0 and nums[i] == nums[i - 1]:
            continue                                              # skip a duplicate first value
        for j in range(i + 1, n - 2):
            if j > i + 1 and nums[j] == nums[j - 1]:
                continue                                              # skip a duplicate second value
            left, right = j + 1, n - 1
            remaining = target - nums[i] - nums[j]
            while left < right:
                total = nums[left] + nums[right]
                if total == remaining:
                    result.append([nums[i], nums[j], nums[left], nums[right]])
                    left += 1
                    right -= 1
                    while left < right and nums[left] == nums[left - 1]:
                        left += 1                                          # skip a duplicate left value
                    while left < right and nums[right] == nums[right + 1]:
                        right -= 1                                          # skip a duplicate right value
                elif total < remaining:
                    left += 1
                else:
                    right -= 1
    return result


if __name__ == "__main__":
    print(four_sum([1, 0, -1, 0, -2, 2], 0))
```

**java**

```java
import java.util.*;

public class Main {
    List<List<Integer>> fourSum(int[] nums, int target) {
        Arrays.sort(nums);
        int n = nums.length;
        List<List<Integer>> result = new ArrayList<>();
        for (int i = 0; i < n - 3; i++) {
            if (i > 0 && nums[i] == nums[i - 1]) continue;               // skip a duplicate first value
            for (int j = i + 1; j < n - 2; j++) {
                if (j > i + 1 && nums[j] == nums[j - 1]) continue;         // skip a duplicate second value
                int left = j + 1, right = n - 1;
                long remaining = (long) target - nums[i] - nums[j];
                while (left < right) {
                    long total = (long) nums[left] + nums[right];
                    if (total == remaining) {
                        result.add(Arrays.asList(nums[i], nums[j], nums[left], nums[right]));
                        left++;
                        right--;
                        while (left < right && nums[left] == nums[left - 1]) left++;      // skip a duplicate left value
                        while (left < right && nums[right] == nums[right + 1]) right--;    // skip a duplicate right value
                    } else if (total < remaining) {
                        left++;
                    } else {
                        right--;
                    }
                }
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.fourSum(new int[]{1, 0, -1, 0, -2, 2}, 0));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<vector<int>> fourSum(vector<int>& nums, int target) {
    sort(nums.begin(), nums.end());
    int n = (int)nums.size();
    vector<vector<int>> result;
    for (int i = 0; i < n - 3; i++) {
        if (i > 0 && nums[i] == nums[i - 1]) continue;                 // skip a duplicate first value
        for (int j = i + 1; j < n - 2; j++) {
            if (j > i + 1 && nums[j] == nums[j - 1]) continue;           // skip a duplicate second value
            int left = j + 1, right = n - 1;
            long long remaining = (long long)target - nums[i] - nums[j];
            while (left < right) {
                long long total = (long long)nums[left] + nums[right];
                if (total == remaining) {
                    result.push_back({nums[i], nums[j], nums[left], nums[right]});
                    left++;
                    right--;
                    while (left < right && nums[left] == nums[left - 1]) left++;        // skip a duplicate left value
                    while (left < right && nums[right] == nums[right + 1]) right--;      // skip a duplicate right value
                } else if (total < remaining) {
                    left++;
                } else {
                    right--;
                }
            }
        }
    }
    return result;
}

int main() {
    vector<int> nums = {1, 0, -1, 0, -2, 2};
    vector<vector<int>> result = fourSum(nums, 0);
    for (auto& q : result) {
        for (int v : q) cout << v << " ";
        cout << "| ";
    }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n cubed), two nested loops for the first two values times a linear two pointer scan for the last two.  
> **Space:** O(log n) to O(n) depending on the sort, not counting the output.

### Why This Works

Fixing the first two values and sorting the remainder reduces the problem to exactly Two Sum II on the sub-array after them: find two values summing to a known remaining target, which the standard converging two-pointer scan solves directly. Skipping past any value equal to the one just tried, at all four positions, first value, second value, left pointer, right pointer, guarantees that no combination of values, not just indices, is ever recorded more than once, since two different index choices that would produce identical quadruplet values are always adjacent to each other once sorted.

| Duplicate-skip location | What it prevents |
|---|---|
| Skipping a repeated first value | Re-running the entire inner search with an identical starting value, which would rediscover the exact same quadruplets |
| Skipping a repeated second value | Re-running the two-pointer scan with an identical pair of fixed values, again finding the same quadruplets |
| Skipping repeated left/right pointer values after a match | Recording the same value combination again immediately after finding it, before the pointers have moved past all copies of it |

### Code walkthrough

- The outer two loops run i up to n minus 3 and j up to n minus 2, not all the way to the end, since at least 2 more values, for left and right, must remain available after i and j.
- The duplicate checks are guarded by requiring i (or j) to not be the very first candidate at that level, so the first occurrence of a value at each level is never mistakenly skipped, only repeats of a value already tried are.
- remaining is computed as target minus both fixed values, reducing the inner search to a plain Two-Sum-style target for the two-pointer scan.
- After recording a match, both left and right are advanced past any remaining duplicates of their own just-used value, before the next comparison, preventing the same quadruplet from being recorded a second time.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (all combinations, dedup via set) | O(n to the 4th power) | O(n) for the dedup set | Checks every combination, then relies on a set to remove duplicate value combinations after the fact |
| Optimized (sort, fix 2 values, two pointers) | O(n cubed) | O(log n) to O(n) for the sort | Two nested loops for the fixed values, times a single linear two-pointer scan for the remaining pair |

---

## 11. Key Takeaways

4Sum is exactly 3Sum with one more layer of fixed values wrapped around the same sort-plus-two-pointer core, and this same pattern extends naturally to 5Sum, 6Sum, and general k-Sum problems, each adding one more nested loop around the same two pointer base case.

### Common mistakes

- Forgetting to skip duplicates at all four levels, first value, second value, left pointer, right pointer, any one of which alone can still let duplicate quadruplets through even if the other three are handled correctly.
- Integer overflow when summing four values or computing the remaining target, which is why intermediate sums should be computed using a wider integer type than a standard 32-bit int.
- Only checking whether a position is not the very first candidate, without also confirming the current value actually equals the previous one, which would skip valid, non-duplicate positions by mistake.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Fewer than 4 elements in nums | Cannot form any quadruplet at all, and the outer loop bounds correctly prevent it from ever executing |
| An array of all identical values | Produces at most one distinct quadruplet regardless of how many times that value repeats, since the duplicate-skipping logic collapses every repeated attempt |

### Interview tips

- Present this explicitly as "3Sum with an extra fixed value", since recognizing that the same sort-plus-two-pointer core generalizes directly is more valuable than treating this as an unrelated new problem.

> **If The Interviewer Says This, Think This**
> 
> "Find all unique quadruplets or k-tuples summing to a target" points toward "k minus 2 nested loops fixing values, then a two-pointer scan for the final pair", reusing the exact same sort-plus-two-pointer core regardless of k.

### Interview Follow-up Questions

- How would you generalize this to a general k-Sum function? Write a recursive helper that fixes one value and reduces to (k minus 1)-Sum, with the base case being exactly this two-pointer pair-finding step at k equals 2.
- What if the array could contain very large values, close to the integer overflow boundary? Use a wider integer type for every intermediate sum and the remaining target calculation, exactly as done here, to avoid silent overflow errors.
- How would you count the number of quadruplets instead of listing them, when nums could be very large? Counting exactly is harder combinatorially with duplicates present; a common approach uses a hash map of pairwise sums, similar to 4Sum II, if only a count, not the actual index positions, is needed and the array is not required to stay sorted.

### Pattern Connections

- Directly extends 3Sum by one more fixed-value layer, which itself directly extends Two Sum II's two-pointer core by one fixed-value layer.
- Same sort-then-skip-adjacent-duplicates technique used in 3Sum, applied here at two levels of fixed values instead of one.
- Same underlying idea as general k-Sum, where k minus 2 values are fixed by nested loops before falling back to the same two-pointer base case.

> **Complexity Summary**
> 
> Brute force: O(n to the 4th power) time, O(n) space for deduplication.  
> Optimized: O(n cubed) time, O(log n) to O(n) space from sorting.

---

## 12. Final Summary

- **Pattern:** Sort, fix two values with nested duplicate-skipping loops, then two pointers for the remaining pair
- **Core Idea:** 4Sum reduces to 3Sum reduces to Two Sum II, each layer fixing one more value before falling back to the same converging two-pointer scan
- **Time:** O(n cubed)
- **Space:** O(log n) to O(n), from the sort itself
- **Most Important Observation:** A k-Sum problem is k minus 2 nested "fix one value, skip duplicates" loops wrapped around the same sorted two-pointer pair-finding core
- **Interview Difficulty:** Medium
- **One-line memory trick:** 4Sum is 3Sum is Two Sum II, just with more values fixed first

---

# Practice in the code editor

## Problem

Given an array nums of n integers and an integer target, return an array of all the unique quadruplets [nums[a], nums[b], nums[c], nums[d]] such that:

- 0 <= a, b, c, d < n
- a, b, c, and d are distinct.
- nums[a] + nums[b] + nums[c] + nums[d] == target

Two quadruplets are the same when they contain the same values (as a multiset), no matter which indices produced them, so each set of four values must appear only once in the answer.

LeetCode accepts the answer in any order. On this page the order is fixed so the output can be compared exactly: write the four values of each quadruplet in non-decreasing order, and list the quadruplets in ascending lexicographic order (compare the first values, then the second values, and so on).

Values can be up to 10^9 in absolute value, so the sum of four of them can overflow a 32-bit integer; use 64-bit arithmetic.

Input format: the first line contains two integers n and target separated by a space. The second line contains the n integers of nums separated by spaces.

Output format: print each quadruplet on its own line, its four values separated by single spaces, in the order described above. If no quadruplet exists, print nothing.

## Examples

**Example 1**

```
Input:  nums = [1,0,-1,0,-2,2], target = 0
Output: [[-2,-1,1,2],[-2,0,0,2],[-1,0,0,1]]
```

Sorted, nums is [-2,-1,0,0,1,2]. The distinct quadruplets with sum 0 are -2 + -1 + 1 + 2, -2 + 0 + 0 + 2 and -1 + 0 + 0 + 1. They are printed in ascending order.
**Example 2**

```
Input:  nums = [2,2,2,2,2], target = 8
Output: [[2,2,2,2]]
```

Many choices of four indices give 2 + 2 + 2 + 2 = 8, but they all form the same quadruplet, so it is printed once.

## Constraints

- `1 <= nums.length <= 200`
- `-10^9 <= nums[i] <= 10^9`
- `-10^9 <= target <= 10^9`

## Hints

<details><summary>Hint 1</summary>

This is a direct extension of the 3Sum technique: fix TWO of the four numbers with nested loops, then use two pointers to find the remaining pair, instead of fixing just one number.

</details>

<details><summary>Hint 2</summary>

Sort the array first, which both makes the two-pointer search possible and makes it easy to skip over duplicate values to avoid repeated quadruplets.

</details>

<details><summary>Hint 3</summary>

After fixing the first two numbers, the remaining search for the last two is exactly the same two-pointer sweep used in 3Sum, just applied to the subarray after the second fixed index, with its own duplicate-skipping logic once a valid quadruplet is found.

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
    vector<long long> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print every unique quadruplet summing to target, one per line, its 4
    // values space-separated in ascending order, quadruplets themselves in
    // ascending order. Print nothing if none exist.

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
        long[] nums = new long[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextLong();

        // Write your solution here.
        // Print every unique quadruplet summing to target, one per line, its 4
        // values space-separated in ascending order, quadruplets themselves in
        // ascending order. Print nothing if none exist.
    }
}

```

**python**

```python
def main():
    n, target = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print every unique quadruplet summing to target, one per line, its 4
    # values space-separated in ascending order, quadruplets themselves in
    # ascending order. Print nothing if none exist.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, target] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print every unique quadruplet summing to target, one per line, its 4
// values space-separated in ascending order, quadruplets themselves in
// ascending order. Print nothing if none exist.

```

## Sample test cases

**Test 1**

Input:

```
6 0
1 0 -1 0 -2 2
```

Expected output:

```
-2 -1 1 2
-2 0 0 2
-1 0 0 1
```
**Test 2**

Input:

```
5 8
2 2 2 2 2
```

Expected output:

```
2 2 2 2
```

