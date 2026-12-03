# Maximum Gap

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: Sorting, Bucket Sort, Array · Category: Sorting

> Find the maximum gap between adjacent values in sorted order, in linear time, using a pigeonhole-guaranteed bucket sort.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-gap  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-gap

## 1. Problem Statement

Given an integer array nums, return the maximum difference between two successive elements in its sorted form. If the array has fewer than 2 elements, return 0. The solution should run in linear time and use linear extra space.

![](../images/maximum-gap/1785093909057-977693308.png)

*Bucketing values into n-1 equal-width ranges guarantees at least one empty bucket, which is exactly where the maximum gap must occur.*

| Field | Details |
|---|---|
| Input | nums[] (non-negative integers) |
| Output | The maximum gap between adjacent values in sorted order |
| Constraint | Must run in O(n) time and O(n) space, ruling out a comparison sort |

---

## 2. Pattern Detection

The linear-time requirement rules out comparison-based sorting (which needs O(n log n)). This is the classic signal for a BUCKET SORT style approach: divide the value range into n-1 equal-width buckets, and by the pigeonhole principle, at least one bucket must be empty, guaranteeing the maximum gap spans BETWEEN buckets, never within one.

> 💡 **Connection**
> 
> This pigeonhole-guaranteed-empty-bucket trick is a specific, elegant application of bucket sort, distinct from the more general "counting sort for small integer ranges" seen in problems like Height Checker.

---

## 3. Understand the Problem

Picture dividing the full range of values into n-1 equal-sized pigeonholes. With n numbers spread across only n-1 holes, at least one hole is guaranteed to end up empty, by the pigeonhole principle. Since each hole is narrower than the width spanned by any guaranteed-empty hole, the true maximum gap can never be found strictly within a single hole. It is therefore always found by comparing the smallest value in one hole to the largest value in the previous non-empty hole.

![](../images/maximum-gap/1785093911187-724404258.png)

*A guaranteed-empty pigeonhole means the true maximum gap always spans between buckets.*

- Find min and max of the array; if they are equal, the answer is trivially 0.
- Divide the range [min, max] into n-1 buckets of equal width (rounded up), so at least one bucket is guaranteed empty.
- Track only the min and max WITHIN each non-empty bucket; the maximum gap is the largest difference between a bucket's min and the PREVIOUS non-empty bucket's max.

---

## 4. Understand with Examples

nums = [3,6,9,1]. n=4, min=1, max=9. bucketSize = max(1, (9-1)/(4-1)) = max(1,2) = 2. bucketCount = (9-1)/2+1 = 5.

| Bucket index | Range | Values falling in it | Bucket min/max |
|---|---|---|---|
| 0 | [1,3) | 1, 3 | min=1, max=3 |
| 1 | [3,5) | none | empty |
| 2 | [5,7) | 6 | min=6, max=6 |
| 3 | [7,9) | none | empty |
| 4 | [9,11) | 9 | min=9, max=9 |

> **Answer**
> 
> Scanning non-empty buckets in order (0, 2, 4): gap between bucket 0's max (3) and bucket 2's min (6) is 3; gap between bucket 2's max (6) and bucket 4's min (9) is 3. The maximum gap is 3, matching the expected output.

---

## 5. How Should We Think?

The direct approach sorts the array with a comparison sort and scans adjacent pairs. This is correct and simple, but takes O(n log n) time, violating the linear-time requirement.

Bucket sort with the pigeonhole guarantee achieves the same result in O(n): since at least one bucket must be empty (n numbers spread across n-1 buckets), the true maximum gap can never occur strictly within a single bucket (each bucket's width is smaller than what the guaranteed empty bucket forces), so only min/max PER bucket needs tracking, not a full sort.

---

## 6. Brute Force Solution

Sort the array with a comparison sort and scan adjacent pairs for the maximum gap.

**python**

```python
def maximum_gap(nums):
    if len(nums) < 2:
        return 0

    sorted_nums = sorted(nums)
    max_gap = 0
    for i in range(1, len(sorted_nums)):
        max_gap = max(max_gap, sorted_nums[i] - sorted_nums[i - 1])

    return max_gap


if __name__ == "__main__":
    print(maximum_gap([3, 6, 9, 1]))
    print(maximum_gap([10]))
```

**java**

```java
import java.util.*;

public class Main {
    static int maximumGap(int[] nums) {
        if (nums.length < 2) return 0;

        int[] sorted = nums.clone();
        Arrays.sort(sorted);
        int maxGap = 0;
        for (int i = 1; i < sorted.length; i++) {
            maxGap = Math.max(maxGap, sorted[i] - sorted[i - 1]);
        }
        return maxGap;
    }

    public static void main(String[] args) {
        System.out.println(maximumGap(new int[]{3, 6, 9, 1}));
        System.out.println(maximumGap(new int[]{10}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maximumGap(vector<int>& nums) {
    if (nums.size() < 2) return 0;

    vector<int> sorted = nums;
    sort(sorted.begin(), sorted.end());
    int maxGap = 0;
    for (int i = 1; i < (int)sorted.size(); i++) {
        maxGap = max(maxGap, sorted[i] - sorted[i - 1]);
    }
    return maxGap;
}

int main() {
    vector<int> nums1 = {3, 6, 9, 1};
    cout << maximumGap(nums1) << endl;
    vector<int> nums2 = {10};
    cout << maximumGap(nums2) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(n log n) | Comparison sort |
| Space | O(n) | The sorted copy |

> **Bottleneck**
> 
> This does not satisfy the problem's explicit linear-time requirement, even though it is otherwise a perfectly correct and simple solution.

---

## 8. Optimize the Solution

Compute min and max, then divide the range into n-1 equal-width buckets. Track only the min and max value within each bucket (never a full sorted list per bucket). Scan buckets left to right, computing the gap between each non-empty bucket's min and the previous non-empty bucket's max, tracking the overall maximum.

- Find min and max, O(n).
- Compute bucket size and count so that n-1 buckets guarantee at least one is empty.
- Assign each number to its bucket, tracking only that bucket's min/max, O(n).
- Scan buckets once, comparing consecutive non-empty buckets, O(bucketCount).

---

## 9. Optimized Solution

**python**

```python
def maximum_gap(nums):
    n = len(nums)
    if n < 2:
        return 0

    min_val, max_val = min(nums), max(nums)
    if min_val == max_val:
        return 0

    bucket_size = max(1, (max_val - min_val) // (n - 1))
    bucket_count = (max_val - min_val) // bucket_size + 1
    bucket_min = [float('inf')] * bucket_count
    bucket_max = [float('-inf')] * bucket_count

    for num in nums:
        idx = (num - min_val) // bucket_size
        bucket_min[idx] = min(bucket_min[idx], num)
        bucket_max[idx] = max(bucket_max[idx], num)

    max_gap = 0
    prev_max = min_val
    for i in range(bucket_count):
        if bucket_min[i] == float('inf'):
            continue
        max_gap = max(max_gap, bucket_min[i] - prev_max)
        prev_max = bucket_max[i]

    return max_gap


if __name__ == "__main__":
    print(maximum_gap([3, 6, 9, 1]))
    print(maximum_gap([10]))
```

**java**

```java
import java.util.*;

public class Main {
    static int maximumGap(int[] nums) {
        int n = nums.length;
        if (n < 2) return 0;

        int minVal = Arrays.stream(nums).min().getAsInt();
        int maxVal = Arrays.stream(nums).max().getAsInt();
        if (minVal == maxVal) return 0;

        int bucketSize = Math.max(1, (maxVal - minVal) / (n - 1));
        int bucketCount = (maxVal - minVal) / bucketSize + 1;
        int[] bucketMin = new int[bucketCount];
        int[] bucketMax = new int[bucketCount];
        Arrays.fill(bucketMin, Integer.MAX_VALUE);
        Arrays.fill(bucketMax, Integer.MIN_VALUE);

        for (int num : nums) {
            int idx = (num - minVal) / bucketSize;
            bucketMin[idx] = Math.min(bucketMin[idx], num);
            bucketMax[idx] = Math.max(bucketMax[idx], num);
        }

        int maxGap = 0, prevMax = minVal;
        for (int i = 0; i < bucketCount; i++) {
            if (bucketMin[i] == Integer.MAX_VALUE) continue;
            maxGap = Math.max(maxGap, bucketMin[i] - prevMax);
            prevMax = bucketMax[i];
        }
        return maxGap;
    }

    public static void main(String[] args) {
        System.out.println(maximumGap(new int[]{3, 6, 9, 1}));
        System.out.println(maximumGap(new int[]{10}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maximumGap(vector<int>& nums) {
    int n = nums.size();
    if (n < 2) return 0;

    int minVal = *min_element(nums.begin(), nums.end());
    int maxVal = *max_element(nums.begin(), nums.end());
    if (minVal == maxVal) return 0;

    int bucketSize = max(1, (maxVal - minVal) / (n - 1));
    int bucketCount = (maxVal - minVal) / bucketSize + 1;
    vector<int> bucketMin(bucketCount, INT_MAX);
    vector<int> bucketMax(bucketCount, INT_MIN);

    for (int num : nums) {
        int idx = (num - minVal) / bucketSize;
        bucketMin[idx] = min(bucketMin[idx], num);
        bucketMax[idx] = max(bucketMax[idx], num);
    }

    int maxGap = 0, prevMax = minVal;
    for (int i = 0; i < bucketCount; i++) {
        if (bucketMin[i] == INT_MAX) continue;
        maxGap = max(maxGap, bucketMin[i] - prevMax);
        prevMax = bucketMax[i];
    }
    return maxGap;
}

int main() {
    vector<int> nums1 = {3, 6, 9, 1};
    cout << maximumGap(nums1) << endl;
    vector<int> nums2 = {10};
    cout << maximumGap(nums2) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, comparison sort | O(n log n) | O(n) |
| Optimized, pigeonhole bucket sort | O(n) | O(n) |

---

## 11. Key Takeaways

- When a linear-time constraint rules out comparison sorting, look for a pigeonhole or counting-based bucketing trick specific to the problem.
- Sizing buckets so there are fewer buckets than elements guarantees at least one empty bucket, which is exactly where the answer (a maximum gap) must be found.
- Only the min and max within each bucket ever need tracking, not the full contents, since the maximum gap can never occur strictly inside a single bucket under this sizing.

---

## 12. Final Summary

Maximum Gap is solved with a pigeonhole-based bucket sort: dividing the value range into n-1 equal-width buckets guarantees at least one is empty, meaning the maximum gap always occurs between buckets. Tracking only each bucket's min and max, then scanning consecutive non-empty buckets, finds the answer in O(n) time and space, satisfying the problem's linear-time requirement.

---

# Practice in the code editor

## Problem

Given an integer array nums, return the maximum difference between two successive elements in its sorted form. If the array contains less than two elements, return 0.

You must write an algorithm that runs in linear time and uses linear extra space.

Successive elements are neighbours after the array is sorted in non-decreasing order, so the answer is the largest value of sorted[i + 1] - sorted[i]. Equal values are neighbours with a difference of 0, so an array whose values are all the same has answer 0.

Input format: The first line contains the integer n. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the maximum gap.

## Examples

**Example 1**

```
Input:  nums = [3,6,9,1]
Output: 3
```

The sorted form of the array is [1,3,6,9], and either (3,6) or (6,9) has the maximum difference 3.
**Example 2**

```
Input:  nums = [10]
Output: 0
```

The array contains less than 2 elements, therefore return 0.
**Example 3**

```
Input:  nums = [1,1,1,1]
Output: 0
```

All values are equal, so every difference between successive elements is 0.

## Constraints

- `1 <= nums.length <= 10^5`
- `0 <= nums[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A comparison sort would be O(n log n); use bucket sort with a pigeonhole guarantee instead.

</details>

<details><summary>Hint 2</summary>

Divide the value range into n-1 equal-width buckets, guaranteeing at least one is empty.

</details>

<details><summary>Hint 3</summary>

The maximum gap can never occur strictly within one bucket under this sizing; track only each bucket's min and max, then compare consecutive non-empty buckets.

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
    // Find min and max. Divide the range into n-1 equal-width buckets
    // (guaranteeing at least one empty bucket). Track only each
    // bucket's min/max. Scan buckets, comparing each non-empty
    // bucket's min to the previous non-empty bucket's max. Print the
    // maximum gap found.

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
        // Find min and max. Divide the range into n-1 equal-width buckets
        // (guaranteeing at least one empty bucket). Track only each
        // bucket's min/max. Scan buckets, comparing each non-empty
        // bucket's min to the previous non-empty bucket's max. Print the
        // maximum gap found.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Find min and max. Divide the range into n-1 equal-width buckets
    # (guaranteeing at least one empty bucket). Track only each
    # bucket's min/max. Scan buckets, comparing each non-empty
    # bucket's min to the previous non-empty bucket's max. Print the
    # maximum gap found.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Find min and max. Divide the range into n-1 equal-width buckets
// (guaranteeing at least one empty bucket). Track only each
// bucket's min/max. Scan buckets, comparing each non-empty
// bucket's min to the previous non-empty bucket's max. Print the
// maximum gap found.

```

## Sample test cases

**Test 1**

Input:

```
4
3 6 9 1
```

Expected output:

```
3
```
**Test 2**

Input:

```
1
10
```

Expected output:

```
0
```
**Test 3**

Input:

```
4
1 1 1 1
```

Expected output:

```
0
```

