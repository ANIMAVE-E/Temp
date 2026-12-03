# Contains Duplicate III

Difficulty: **Advanced** · Level 2 · 9 min read · Tags: sliding-window, hash-table, array · Category: Bst Ordered Set

> Brute force to optimized: checking every nearby pair versus a sliding window combined with value bucketing.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/contains-duplicate-iii  
Code editor: https://algorithmxlr8.io/solve-dsa/contains-duplicate-iii

## 1. Problem Statement

**Problem Summary:** Given an integer array nums and two integers indexDiff and valueDiff, return true if there exist two DIFFERENT indices i and j such that abs(i - j) <= indexDiff and abs(nums[i] - nums[j]) <= valueDiff.

![](../images/contains-duplicate-iii/1785427929935-464582150.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, indexDiff (max index gap), valueDiff (max value gap) |
| Output | true if such a pair exists, false otherwise |
| Goal | Use a sliding window of size indexDiff combined with value-bucketing for O(n) time |
| Constraints | 2 <= nums.length <= 10^5 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Nearby index" plus "nearby value" simultaneously | A sliding window (for the index constraint) combined with value-bucketing (for the value constraint) |
| "Within valueDiff" check | Bucketing values into buckets of size (valueDiff+1) makes same-bucket membership an automatic match, and only adjacent buckets need a direct check |

---

## 3. Understand the Problem

The indexDiff constraint means only a SLIDING WINDOW of the most recent indexDiff elements ever needs to be considered. Within this window, the valueDiff constraint can be checked efficiently by bucketing values into fixed-size buckets: two values in the SAME bucket are automatically within valueDiff of each other, and only the immediately adjacent buckets need an explicit check.

> **Analogy: Checking for Nearby Similar-Priced Items Within a Recent Time Window**
> 
> Picture checking whether any two items sold within a recent time window (indexDiff) also have similar prices (valueDiff). Grouping prices into fixed price BRACKETS makes it instant to know if two items in the same bracket are close enough, and only bordering brackets need a quick direct comparison.

![](../images/contains-duplicate-iii/1785427931852-903597495.png)

*Bucketing values into fixed-size ranges makes same-bucket membership an automatic match*

---

## 4. Understand with Examples

### Example: nums = [1, 2, 3, 1], indexDiff=3, valueDiff=0

Result: true. Indices 0 and 3 (both value 1) satisfy |0-3|<=3 and |1-1|<=0.

---

## 5. How Should We Think?

Before checking every pair within indexDiff directly, notice that maintaining a sliding window of size indexDiff, and bucketing the values within it, lets each new element be checked against the window in O(1) using bucket lookups instead of O(indexDiff) comparisons.

> 💡 **Building the Intuition**
> 
> Observation 1: Only pairs with abs(i-j) <= indexDiff matter, so maintaining a sliding window of the last indexDiff elements (plus the current one) is sufficient.  
>   
> Observation 2: Bucketing values into buckets of size (valueDiff+1) means any two values in the SAME bucket automatically satisfy abs(value difference) <= valueDiff.  
>   
> Observation 3: Two values in ADJACENT buckets might also satisfy the value constraint, so those need an explicit check, but no other buckets could possibly qualify.  
>   
> Observation 4: As the window slides, remove the bucket entry for the element leaving the window, keeping the bucket map always representing exactly the current window's contents.

This leads to maintaining a sliding window (of size indexDiff) via a bucket map: for each new element, check its own bucket and the two adjacent buckets for a valid match, then insert it and remove the expiring element's bucket entry.

---

## 6. Brute Force Solution

Check every pair of indices within indexDiff of each other directly for the value constraint.

**python**

```python
def contains_nearby_almost_duplicate_brute(nums, index_diff, value_diff):
    n = len(nums)
    for i in range(n):
        for j in range(i + 1, min(i + index_diff + 1, n)):        # only check nearby indices
            if abs(nums[i] - nums[j]) <= value_diff:
                return True
    return False
```

**java**

```java
// Conceptually: for each index i, check every index j within indexDiff
// of it, testing the value constraint directly. Correct, but costs
// O(n * indexDiff), which can be O(n^2) when indexDiff is large.
```

### Why the code is written this way

- Checking only nearby indices already respects the indexDiff constraint directly.
- This still costs O(n times indexDiff), which can degrade to O(n squared) when indexDiff is large.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n times indexDiff).  
> **Space:** O(1) extra.

**Limitation:** bucketing values within a sliding window achieves O(n) instead of O(n times indexDiff).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Maintain a hash map from bucket id to the value stored there, representing the current sliding window of size indexDiff. For each new element, compute its bucket id; if that bucket is occupied, an automatic match is found; otherwise, check the adjacent buckets (id-1 and id+1) directly, since those are the only OTHER buckets that could contain a valid match. Insert the new element's bucket entry, and remove the entry for the element now leaving the window (indexDiff positions back).

Maintain a bucket map representing the current window. For each element, check its own bucket (automatic match) and adjacent buckets (explicit check); insert its bucket, remove the expiring element's bucket.

---

## 9. Optimized Solution

### Dry run for nums = [1, 2, 3, 1], indexDiff=3, valueDiff=0 (bucket width 1)

| i | nums[i] | bucket id | Check | Window after |
|---|---|---|---|---|
| 0 | 1 | 1 | empty, insert | {1:1} |
| 1 | 2 | 2 | no match | {1:1,2:2} |
| 2 | 3 | 3 | no match | {1:1,2:2,3:3} |
| 3 | 1 | 1 | bucket 1 occupied (value 1), match! | - |

**python**

```python
def contains_nearby_almost_duplicate(nums, index_diff, value_diff):
    buckets = {}
    w = value_diff + 1
    def bucket_id(x):
        return x // w if x >= 0 else (x + 1) // w - 1
    for i, x in enumerate(nums):
        bid = bucket_id(x)
        if bid in buckets:
            return True                                       # same bucket, automatic match
        if bid - 1 in buckets and abs(x - buckets[bid - 1]) <= value_diff:
            return True                                       # adjacent bucket check
        if bid + 1 in buckets and abs(x - buckets[bid + 1]) <= value_diff:
            return True
        buckets[bid] = x
        if i >= index_diff:
            del buckets[bucket_id(nums[i - index_diff])]        # slide the window
    return False
```

**java**

```java
import java.util.*;

public class Main {
    static long bucketId(long x, long w) {
        return x >= 0 ? x / w : (x + 1) / w - 1;
    }
    static boolean containsNearbyAlmostDuplicate(int[] nums, int indexDiff, int valueDiff) {
        Map<Long, Long> buckets = new HashMap<>();
        long w = (long) valueDiff + 1;
        for (int i = 0; i < nums.length; i++) {
            long bid = bucketId(nums[i], w);
            if (buckets.containsKey(bid)) return true;                    // automatic match
            if (buckets.containsKey(bid - 1) && Math.abs(nums[i] - buckets.get(bid - 1)) <= valueDiff) return true;
            if (buckets.containsKey(bid + 1) && Math.abs(nums[i] - buckets.get(bid + 1)) <= valueDiff) return true;
            buckets.put(bid, (long) nums[i]);
            if (i >= indexDiff) buckets.remove(bucketId(nums[i - indexDiff], w));    // slide the window
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long bucketId(long long x, long long w) {
    return x >= 0 ? x / w : (x + 1) / w - 1;
}

bool containsNearbyAlmostDuplicate(vector<int>& nums, int indexDiff, int valueDiff) {
    unordered_map<long long, long long> buckets;
    long long w = (long long)valueDiff + 1;
    for (int i = 0; i < (int)nums.size(); i++) {
        long long bid = bucketId(nums[i], w);
        if (buckets.count(bid)) return true;                                  // automatic match
        if (buckets.count(bid - 1) && abs(nums[i] - buckets[bid - 1]) <= valueDiff) return true;
        if (buckets.count(bid + 1) && abs(nums[i] - buckets[bid + 1]) <= valueDiff) return true;
        buckets[bid] = nums[i];
        if (i >= indexDiff) buckets.erase(bucketId(nums[i - indexDiff], w));       // slide the window
    }
    return false;
}
```

### Why This Works

Bucketing values into ranges of size (valueDiff+1) guarantees that any two values landing in the SAME bucket automatically satisfy the value constraint, and any valid match with a DIFFERENT bucket can only come from an immediately adjacent bucket (since buckets further away are guaranteed to differ by more than valueDiff). Maintaining this bucket map as a sliding window of size indexDiff (removing the expiring element's bucket entry) ensures only valid index-nearby elements are ever considered.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(min(n, indexDiff)) for the bucket map.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every nearby pair | O(n times indexDiff) | O(1) | Correct, but can degrade to O(n squared). |
| Sliding window + value bucketing | O(n) | O(min(n, indexDiff)) | The expected, efficient solution. |

---

## 11. Key Takeaways

Contains Duplicate III is a strong example of combining a sliding window (for the index constraint) with value bucketing (for the value constraint) to achieve O(n) for a problem with two simultaneous proximity conditions.

### Common Mistakes

- Using a bucket width of valueDiff instead of valueDiff+1, causing off-by-one errors in matching.
- Forgetting to handle negative values correctly in the bucket id computation.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| valueDiff = 0 | Requires exact value equality within the index window. |
| indexDiff >= nums.length | The entire array is effectively one window. |

### Interview Tips

Explicitly explaining the bucket-width choice (valueDiff+1) and why only adjacent buckets need checking demonstrates precise understanding of the bucketing technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"nearby index AND nearby value simultaneously"**, think: sliding window for the index constraint, bucketing for the value constraint.

### Interview Follow-up Questions

- How would you solve this using a balanced BST (ordered set) instead of bucketing?

### Pattern Connections

- Any "two simultaneous proximity constraints" problem, solvable via sliding window plus bucketing.

> **Complexity Summary**
> 
> Checking every nearby pair costs O(n times indexDiff) time; the sliding window plus bucketing approach costs O(n) time and O(min(n,indexDiff)) space.

---

## 12. Final Summary

- **Pattern:** sliding window (index constraint) combined with value bucketing (value constraint).
- **Core Idea:** bucket values into ranges of size valueDiff+1; same bucket is an automatic match, adjacent buckets need a direct check; slide the window by removing expiring bucket entries.
- **Time:** O(n times indexDiff) for the brute force, O(n) for the optimized approach.
- **Space:** O(1) versus O(min(n, indexDiff)).
- **Most Important Observation:** bucketing turns a value-proximity check into an O(1) lookup instead of a linear scan.
- **Interview Difficulty:** a well-known, non-obvious combination of two techniques.
- **One line memory trick:** bucket by value (width valueDiff+1), slide window by indexDiff, check same/adjacent buckets.

---

# Practice in the code editor

## Problem

You are given an integer array nums and two integers indexDiff and valueDiff.

Find a pair of indices (i, j) such that:
- i != j,
- abs(i - j) <= indexDiff,
- abs(nums[i] - nums[j]) <= valueDiff.

Return true if such a pair exists or false otherwise.

Notes:
- The two values only need to be close, they do not have to be equal. With valueDiff = 0 the values must be equal.
- Values can be as large as 10^9 in absolute value, so differences can exceed the 32 bit integer range. Use 64 bit arithmetic when comparing.

Input format: the first line contains three integers n, indexDiff and valueDiff. The second line contains the n integers of nums separated by spaces.

Output format: print true if such a pair of indices exists, otherwise print false.

## Examples

**Example 1**

```
Input:  nums = [1,2,3,1], indexDiff = 3, valueDiff = 0
Output: true
```

We can choose (i, j) = (0, 3). We satisfy the three conditions: i != j means 0 != 3, abs(i - j) <= indexDiff means abs(0 - 3) <= 3, and abs(nums[i] - nums[j]) <= valueDiff means abs(1 - 1) <= 0.
**Example 2**

```
Input:  nums = [1,5,9,1,5,9], indexDiff = 2, valueDiff = 3
Output: false
```

After trying all the possible pairs (i, j), we cannot satisfy the three conditions, so we return false. Within any window of 3 consecutive positions the values differ by at least 4.

## Constraints

- `2 <= nums.length <= 10^5`
- `-10^9 <= nums[i] <= 10^9`
- `1 <= indexDiff <= nums.length`
- `0 <= valueDiff <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Maintain a sliding window of size indexDiff.

</details>

<details><summary>Hint 2</summary>

Bucket values into ranges of width (valueDiff+1).

</details>

<details><summary>Hint 3</summary>

Same bucket is an automatic match; check adjacent buckets directly.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4 3 0
1 2 3 1
```

Expected output:

```
true
```

