# Third Maximum Number

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: array · Category: Heaps

> Brute force to optimized: collecting and sorting distinct values versus a single pass maintaining 3 running trackers for the top distinct values.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/third-maximum-number  
Code editor: https://algorithmxlr8.io/solve-dsa/third-maximum-number

## 1. Problem Statement

**Problem Summary:** Given an integer array nums, return the third distinct maximum value in the array. If the third distinct maximum does not exist (fewer than 3 distinct values), return the maximum value instead.

![](../images/third-maximum-number/1785407675413-166485000.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array |
| Output | The 3rd distinct maximum value, or the maximum if fewer than 3 distinct values exist |
| Goal | Find this in a single pass, without sorting the whole array |
| Constraints | 1 <= nums.length <= 10000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Only the top 3 DISTINCT values are ever needed | Track just 3 running variables instead of sorting the entire array |
| Duplicate values must not count separately | Skip updating the trackers for a value already equal to one of them |

---

## 3. Understand the Problem

Find the third largest distinct value in nums; if there are fewer than 3 distinct values, return the largest one instead.

> **Analogy: Announcing the Bronze Medalist, Skipping Ties**
> 
> Picture ranking competitors by score, but ties count as the SAME placement (so two people tied for first still only take up one "slot"), and needing to identify whoever holds third place among distinct scores, or first place if there simply aren't 3 distinct scores.

![](../images/third-maximum-number/1785407677172-67094286.png)

*Track only the top 3 distinct values seen so far, updated in one pass*

---

## 4. Understand with Examples

### Example: nums = [3,2,1]

The three distinct values are 3, 2, 1; the third largest is 1.

### Example: nums = [1,2]

Only 2 distinct values exist, so the maximum, 2, is returned instead.

### Example: nums = [2,2,3,1]

The distinct values are 3, 2, 1 (the repeated 2 counts once); the third largest is 1.

---

## 5. How Should We Think?

Before sorting the entire array to find the third distinct value, notice that only 3 running trackers are ever needed: the first, second, and third largest distinct values seen so far.

> 💡 **Building the Intuition**
> 
> Observation 1: Only the top 3 distinct values ever matter, everything else in the array can be ignored once it is clear it does not belong in that top 3.  
>   
> Observation 2: Scanning the array once, maintaining first, second, and third running maximums (each initialized to a sentinel representing "not yet seen"), correctly tracks the top 3 distinct values.  
>   
> Observation 3: A value equal to one of the current trackers must be skipped entirely, since it is a duplicate, not a new distinct value.  
>   
> Observation 4: If the third tracker was never updated by the end of the scan, fewer than 3 distinct values exist, and the first tracker (the true maximum) is returned instead.

This leads to a single-pass scan maintaining exactly 3 running "top distinct value" trackers, updating them carefully to skip duplicates.

---

## 6. Brute Force Solution

Collect every distinct value, sort them in descending order, and pick the third one (or the first, if fewer than 3 exist).

### Step by step algorithm

- Build a set of distinct values from nums.
- Sort that set in descending order.
- Return the third element if it exists, otherwise the first.

![](../images/third-maximum-number/1785407678542-112474698.png)

*Brute force flow: collect distinct values, sort them, pick the third*

**python**

```python
def third_max(nums):
    distinct = sorted(set(nums), reverse=True)   # collect distinct values, sort them
    return distinct[2] if len(distinct) >= 3 else distinct[0]
```

**java**

```java
import java.util.*;

public class Main {
    static int thirdMax(int[] nums) {
        TreeSet<Integer> distinct = new TreeSet<>();
        for (int x : nums) distinct.add(x);
        List<Integer> sorted = new ArrayList<>(distinct);
        Collections.reverse(sorted);                       // collect distinct values, sort them
        return sorted.size() >= 3 ? sorted.get(2) : sorted.get(0);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int thirdMax(vector<int>& nums) {
    set<int, greater<int>> distinct(nums.begin(), nums.end());   // collect distinct values, sorted descending
    auto it = distinct.begin();
    if (distinct.size() >= 3) { advance(it, 2); return *it; }
    return *it;
}
```

### Why the code is written this way

- Every distinct value is collected first, then sorted, before the third one can be selected.
- This does more work than necessary, since only the top 3 distinct values are ever actually needed.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by sorting the distinct values.  
> **Space:** O(n), storing every distinct value.

**Limitation:** collecting and sorting every distinct value is unnecessary when only the top 3 are ever needed; a single pass with 3 running trackers suffices.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why sorting everything is unnecessary: only 3 values, the current top 3 distinct maximums, ever need to be tracked.  
>   
> How to update the trackers: for each new value, if it already equals one of the 3 trackers, skip it (duplicate); otherwise, insert it into the correct position among the 3, shifting the others down as needed.  
>   
> What if fewer than 3 distinct values exist: the third tracker remains at its initial "unseen" sentinel, signaling that the maximum (first tracker) should be returned instead.  
>   
> The core idea: scan once, maintaining exactly 3 running trackers for the top distinct values, skipping duplicates.

Initialize three trackers, first, second, third, to a sentinel representing "not yet seen." Scan nums once: skip any value equal to one of the trackers; otherwise, insert it into the correct tracker, shifting smaller trackers down. Return the third tracker if it was set, otherwise the first.

---

## 9. Optimized Solution

### Dry run for nums = [2,2,3,1]

| Value | Action | Trackers (first, second, third) |
|---|---|---|
| 2 | new, becomes first | (2, -, -) |
| 2 | duplicate of first, skip | (2, -, -) |
| 3 | new, larger than first, shifts in | (3, 2, -) |
| 1 | new, smaller than both, becomes third | (3, 2, 1) |

![](../images/third-maximum-number/1785407680060-831810456.png)

*Optimized flow: single pass, 3 running trackers, skip duplicates*

**python**

```python
def third_max(nums):
    first = second = third = None
    for num in nums:
        if num in (first, second, third):
            continue                                  # skip duplicates
        if first is None or num > first:
            first, second, third = num, first, second
        elif second is None or num > second:
            second, third = num, second
        elif third is None or num > third:
            third = num
    return third if third is not None else first
```

**java**

```java
public class Main {
    static int thirdMax(int[] nums) {
        Long first = null, second = null, third = null;
        for (int n : nums) {
            long num = n;
            if ((first != null && num == first) || (second != null && num == second) || (third != null && num == third)) {
                continue;                              // skip duplicates
            }
            if (first == null || num > first) {
                third = second; second = first; first = num;
            } else if (second == null || num > second) {
                third = second; second = num;
            } else if (third == null || num > third) {
                third = num;
            }
        }
        return (int) (long) (third != null ? third : first);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int thirdMax(vector<int>& nums) {
    optional<long long> first, second, third;
    for (int n : nums) {
        long long num = n;
        if ((first && num == *first) || (second && num == *second) || (third && num == *third)) {
            continue;                                    // skip duplicates
        }
        if (!first || num > *first) {
            third = second; second = first; first = num;
        } else if (!second || num > *second) {
            third = second; second = num;
        } else if (!third || num > *third) {
            third = num;
        }
    }
    return (int)(third ? *third : *first);
}
```

### Why This Works

Maintaining exactly 3 running trackers, and carefully shifting them whenever a genuinely new (non-duplicate) value beats one of them, correctly reproduces the top 3 distinct values without ever sorting or storing the full list. If fewer than 3 distinct values are ever seen, the third tracker simply remains unset, correctly signaling that the maximum should be returned instead.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass.  
> **Space:** O(1), just 3 tracker variables.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (collect distinct, sort) | O(n log n) | O(n) | Correct, but more work than necessary. |
| Optimized (3 running trackers, one pass) | O(n) | O(1) | The expected answer, a genuine complexity class improvement. |

---

## 11. Key Takeaways

Third Maximum Number shows that when only a small, FIXED number of top values are needed, tracking that many running variables in a single pass beats sorting or collecting the entire array.

### Common Mistakes

- Forgetting to skip duplicate values, which would incorrectly treat a repeated value as a new distinct entry.
- Using 0 (or another in-range value) as the "not yet seen" sentinel instead of a value guaranteed to never appear (like None, or a value outside the valid input range).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Fewer than 3 distinct values | The maximum value is returned instead. |
| Negative numbers present | The sentinel for "not yet seen" must not collide with any valid input value. |

### Interview Tips

Explicitly stating "track only 3 running values, skip duplicates" as the whole strategy demonstrates the key insight clearly before writing any code.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid sorting the whole array"**, think: only 3 running trackers are ever needed for the top 3 distinct values.

### Interview Follow-up Questions

- How would you generalize this to find the kth distinct maximum, for an arbitrary k?
- How would you handle the sentinel value safely if the input could contain any possible integer value?

### Pattern Connections

- Any "track the top k values with fixed, small k" problem, solvable with k running trackers instead of a full sort.

> **Complexity Summary**
> 
> The brute force runs in O(n log n) time and O(n) space. The optimized 3-tracker approach runs in O(n) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** tracking a small, fixed number of top distinct values with running variables, in one pass.
- **Core Idea:** maintain first, second, and third running maximums, skipping duplicates, and shifting trackers down when a new distinct value beats one of them.
- **Time:** O(n log n) for the brute force, O(n) for the optimized approach.
- **Space:** O(n) for the brute force, O(1) for the optimized approach.
- **Most Important Observation:** only 3 running trackers are ever needed, no full sort or distinct-value collection required.
- **Interview Difficulty:** a clean, quick problem once duplicate-skipping is handled correctly.
- **One line memory trick:** 3 running trackers, skip duplicates, fall back to the max if fewer than 3 distinct values exist.

---

# Practice in the code editor

## Problem

Given an integer array nums, return the third distinct maximum number in this array. If the third maximum does not exist, return the maximum number.

Distinct means that equal values are counted only once when ranking. For example, in [2, 2, 3, 1] the distinct values from largest to smallest are 3, 2 and 1, so the third distinct maximum is 1, even though the value 2 appears twice.

If the array contains fewer than three distinct values, there is no third maximum, and the answer is the largest value in the array instead.

Input format: the first line contains the integer n, the length of nums. The second line contains the n integers of nums separated by single spaces.

Output format: print a single integer, the third distinct maximum of nums, or the maximum of nums if fewer than three distinct values exist.

Follow up: Can you find an O(n) solution?

## Examples

**Example 1**

```
Input:  nums = [3,2,1]
Output: 1
```

The first distinct maximum is 3. The second distinct maximum is 2. The third distinct maximum is 1.
**Example 2**

```
Input:  nums = [1,2]
Output: 2
```

The first distinct maximum is 2. The second distinct maximum is 1. The third distinct maximum does not exist, so the maximum (2) is returned instead.
**Example 3**

```
Input:  nums = [2,2,3,1]
Output: 1
```

The first distinct maximum is 3. The second distinct maximum is 2 (both 2's are counted together since they have the same value). The third distinct maximum is 1.

## Constraints

- `1 <= nums.length <= 10^4`
- `-2^31 <= nums[i] <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Track only 3 running values: the first, second, and third largest DISTINCT values seen so far.

</details>

<details><summary>Hint 2</summary>

Skip a value if it already equals one of the trackers (a duplicate).

</details>

<details><summary>Hint 3</summary>

If the third tracker is never set, return the first (the true maximum) instead.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the third distinct maximum, or the maximum if fewer than 3 distinct values.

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
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the third distinct maximum, or the maximum if fewer than 3 distinct values.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the third distinct maximum, or the maximum if fewer than 3 distinct values.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the third distinct maximum, or the maximum if fewer than 3 distinct values.

```

## Sample test cases

**Test 1**

Input:

```
3
3 2 1
```

Expected output:

```
1
```
**Test 2**

Input:

```
2
1 2
```

Expected output:

```
2
```

