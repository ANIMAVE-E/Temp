# Find K-th Smallest Pair Distance

Difficulty: **Advanced** · Level 1 · 11 min read · Tags: binary-search, two-pointers, sorting · Category: Heaps

> Brute force to optimized: generating and sorting every pair distance versus binary searching the answer distance, verified with an O(n) two-pointer count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-k-th-smallest-pair-distance  
Code editor: https://algorithmxlr8.io/solve-dsa/find-k-th-smallest-pair-distance

## 1. Problem Statement

**Problem Summary:** Given an integer array nums and an integer k, return the kth smallest distance among all pairs, where the distance of a pair is the absolute difference between its two values.

![](../images/find-k-th-smallest-pair-distance/1785408070114-963069793.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, k |
| Output | The kth smallest pair distance |
| Goal | Find this without generating and sorting every pair's distance directly |
| Constraints | 2 <= nums.length <= 10000; 1 <= k <= n times (n minus 1) divided by 2 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "How many pairs have distance at most d" only grows as d grows | A monotonic property in d, enabling binary search on the answer |
| Counting pairs within a distance, once sorted, has a natural sliding-window structure | A two-pointer count for a fixed candidate distance, in O(n) |

---

## 3. Understand the Problem

Considering every possible pair of elements (by index) in nums, and the absolute difference of their values as that pair's "distance," find the kth smallest such distance among all pairs.

> **Analogy: Finding the kth Closest Pair of House Numbers on a Street**
> 
> Picture a street of houses with various numbers, and considering the "closeness" of every pair of houses as the difference in their numbers. Finding the kth smallest such difference, among every possible pair, is the task, without needing to compute and sort every single pair's difference directly.

![](../images/find-k-th-smallest-pair-distance/1785408072092-872688722.png)

*Sort first; the count of pairs within a distance d only grows as d grows, enabling binary search*

---

## 4. Understand with Examples

### Example: nums = [1, 3, 1], k = 1

The pairs and their distances are (1,3)=2, (1,1)=0, (3,1)=2; sorted, the distances are 0,2,2; the 1st smallest is 0.

### Example: nums = [1, 1, 1], k = 2

Every pair has distance 0 (all values equal); the 2nd smallest is still 0.

---

## 5. How Should We Think?

Before generating and sorting every pair's distance directly, notice that "how many pairs have distance at most d" is a value that only grows as d grows, exactly the monotonic structure binary search needs.

> 💡 **Building the Intuition**
> 
> Observation 1: Sorting nums first makes it possible to count, for any candidate distance d, how many pairs have distance at most d, using a sliding two-pointer sweep in O(n).  
>   
> Observation 2: As d increases, the count of qualifying pairs can only increase or stay the same, never decrease, exactly the monotonic property binary search exploits.  
>   
> Observation 3: Binary searching over candidate distances d, from 0 up to the maximum possible difference, finds the smallest d whose count of qualifying pairs is at least k.  
>   
> Observation 4: That smallest such d is exactly the kth smallest pair distance, since it is the boundary where the count of pairs "catches up" to k.

This leads to sorting nums, then binary searching for the smallest distance d such that the number of pairs with distance at most d is at least k, counted efficiently with a two-pointer sweep for each candidate d.

---

## 6. Brute Force Solution

Generate every pair's distance directly, sort them all, and pick the kth smallest.

### Step by step algorithm

- For every pair of indices i less than j, compute the absolute difference of nums[i] and nums[j].
- Collect all these distances into a list and sort it.
- Return the value at position k minus 1.

**python**

```python
def smallest_distance_pair(nums, k):
    distances = []
    n = len(nums)
    for i in range(n):
        for j in range(i + 1, n):
            distances.append(abs(nums[i] - nums[j]))    # every pair's distance directly
    distances.sort()
    return distances[k - 1]
```

**java**

```java
import java.util.*;

public class Main {
    static int smallestDistancePair(int[] nums, int k) {
        List<Integer> distances = new ArrayList<>();
        int n = nums.length;
        for (int i = 0; i < n; i++) {
            for (int j = i + 1; j < n; j++) {
                distances.add(Math.abs(nums[i] - nums[j]));    // every pair's distance directly
            }
        }
        Collections.sort(distances);
        return distances.get(k - 1);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int smallestDistancePair(vector<int>& nums, int k) {
    vector<int> distances;
    int n = nums.size();
    for (int i = 0; i < n; i++) {
        for (int j = i + 1; j < n; j++) {
            distances.push_back(abs(nums[i] - nums[j]));       // every pair's distance directly
        }
    }
    sort(distances.begin(), distances.end());
    return distances[k - 1];
}
```

### Why the code is written this way

- Every one of the roughly n squared over 2 pairs is generated and its distance stored directly.
- With n up to 10000, this produces up to 50 million distances, both slow to generate and to sort.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared log n), generating O(n squared) distances and sorting them.  
> **Space:** O(n squared) to store every distance.

**Limitation:** with n up to 10000, this is both too slow and too memory-heavy; a way to count qualifying pairs WITHOUT generating them all is needed.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why generating every pair is unnecessary: only the COUNT of pairs within a given distance is ever needed, not the pairs themselves, and that count can be computed directly with a sliding window on the sorted array.  
>   
> How to count pairs within a distance d quickly: after sorting, for each right endpoint, slide a left pointer forward while the pair's distance exceeds d; the number of valid left positions for that right endpoint counts directly toward the total.  
>   
> How binary search uses this: search over candidate distances d, using the O(n) count function to check whether at least k pairs fall within d, narrowing toward the smallest such d.  
>   
> The core idea: sort nums, then binary search the answer distance, counting qualifying pairs with an O(n) two-pointer sweep at each candidate distance.

Sort nums. Binary search over candidate distances d, from 0 to the maximum possible difference. For each candidate d, count how many pairs have distance at most d using a two-pointer sweep (for each right index, advance a left index forward while the difference exceeds d, and add right minus left to the count). Narrow the binary search to the smallest d whose count is at least k.

---

## 9. Optimized Solution

### Dry run for nums = [1, 3, 1] (sorted: [1,1,3]), k = 1

| Candidate d | Pairs with distance <= d (two-pointer count) | Enough (>= k=1)? |
|---|---|---|
| 0 | just (1,1): 1 pair | yes, this d works; try smaller |
| (binary search converges) | - | answer: 0 |

![](../images/find-k-th-smallest-pair-distance/1785408075181-689200953.png)

*Optimized flow: binary search the distance, two-pointer count for each candidate*

**python**

```python
def smallest_distance_pair(nums, k):
    nums = sorted(nums)
    n = len(nums)

    def count_at_most(d):
        count, left = 0, 0
        for right in range(n):
            while nums[right] - nums[left] > d:
                left += 1
            count += right - left                     # every left position up to 'left' is valid
        return count

    lo, hi = 0, nums[-1] - nums[0]
    while lo < hi:
        mid = (lo + hi) // 2
        if count_at_most(mid) < k:
            lo = mid + 1
        else:
            hi = mid
    return lo
```

**java**

```java
import java.util.*;

public class Main {
    static int countAtMost(int[] nums, int d) {
        int count = 0, left = 0;
        for (int right = 0; right < nums.length; right++) {
            while (nums[right] - nums[left] > d) left++;
            count += right - left;                     // every left position up to 'left' is valid
        }
        return count;
    }

    static int smallestDistancePair(int[] nums, int k) {
        Arrays.sort(nums);
        int n = nums.length;
        int lo = 0, hi = nums[n - 1] - nums[0];
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (countAtMost(nums, mid) < k) lo = mid + 1;
            else hi = mid;
        }
        return lo;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int countAtMost(vector<int>& nums, int d) {
    int count = 0, left = 0;
    for (int right = 0; right < (int)nums.size(); right++) {
        while (nums[right] - nums[left] > d) left++;
        count += right - left;                          // every left position up to 'left' is valid
    }
    return count;
}

int smallestDistancePair(vector<int>& nums, int k) {
    sort(nums.begin(), nums.end());
    int n = nums.size();
    int lo = 0, hi = nums[n - 1] - nums[0];
    while (lo < hi) {
        int mid = (lo + hi) / 2;
        if (countAtMost(nums, mid) < k) lo = mid + 1;
        else hi = mid;
    }
    return lo;
}
```

### Why This Works

After sorting, the two-pointer sweep correctly counts, for each right endpoint, exactly how many earlier elements form a pair with distance at most d, since the left pointer only ever moves forward as the window's required distance is exceeded. Since this count only grows as d grows, binary search correctly converges on the smallest d for which at least k pairs qualify, which is exactly the kth smallest pair distance.

> **Time and Space Complexity**
> 
> **Time:** O(n log n plus n log(max distance)), sorting once, then a binary search where each check costs O(n).  
> **Space:** O(1) extra beyond the sorted array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (generate and sort every pair distance) | O(n squared log n) | O(n squared) | Correct, but far too slow and memory-heavy for n up to 10000. |
| Optimized (binary search plus two-pointer count) | O(n log(max distance)) | O(1) extra | The expected answer, a dramatic complexity improvement. |

---

## 11. Key Takeaways

This problem is a classic "binary search on the answer" pattern: instead of generating every pair, binary search directly over candidate distances, using an efficient counting function (a two-pointer sweep on the sorted array) to check feasibility at each candidate.

### Common Mistakes

- Forgetting to sort nums before applying the two-pointer counting technique.
- Off-by-one errors in the two-pointer count, remember every position from left to right minus 1 (inclusive) forms a valid pair with the current right endpoint.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All elements equal | Every pair has distance 0, so the answer is always 0 for any valid k. |
| k equals the maximum possible number of pairs | The answer is the overall maximum pair distance. |

### Interview Tips

Framing this explicitly as "binary search on the answer, verified by a counting function" is the key insight, since it is a broadly reusable pattern beyond just this problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"n is too large to generate every pair"**, think: binary search the answer distance, and count qualifying pairs with a two-pointer sweep instead of generating them.

### Interview Follow-up Questions

- How would you find the actual PAIR achieving the kth smallest distance, not just the distance value?
- How does this "binary search the answer, verify with a counting function" pattern generalize to other problems?

### Pattern Connections

- Any "binary search on the answer" problem, verified by an efficient feasibility or counting check.
- Two Sum II and other sorted-array two-pointer techniques, reused here for the counting step.

> **Complexity Summary**
> 
> The brute force runs in O(n squared log n) time and O(n squared) space. The optimized binary-search-plus-two-pointer approach runs in O(n log(max distance)) time and O(1) extra space.

---

## 12. Final Summary

- **Pattern:** binary search on the answer (a candidate distance), verified by an O(n) two-pointer counting function.
- **Core Idea:** sort nums, then binary search the smallest distance d for which at least k pairs have distance at most d, counted efficiently with a two-pointer sweep.
- **Time:** O(n squared log n) for the brute force, O(n log(max distance)) for the optimized approach.
- **Space:** O(n squared) for the brute force, O(1) extra for the optimized approach.
- **Most Important Observation:** the count of pairs within a distance d is monotonic in d, enabling binary search instead of generating every pair.
- **Interview Difficulty:** a well-known "binary search the answer" problem, quick once the counting function is recognized.
- **One line memory trick:** binary search the distance, count qualifying pairs with a two-pointer sweep.

---

# Practice in the code editor

## Problem

The distance of a pair of integers a and b is defined as the absolute difference between a and b.

Given an integer array nums and an integer k, return the k-th smallest distance among all the pairs nums[i] and nums[j] where 0 <= i < j < nums.length.

Every pair of positions is counted, so an array of length n has n * (n - 1) / 2 distances, and equal distances are all counted separately when finding the k-th smallest. k is 1 based.

Input format: the first line has two integers n and k. The second line has the n values of nums separated by spaces.

Output format: print a single integer, the k-th smallest pair distance.

## Examples

**Example 1**

```
Input:  nums = [1,3,1], k = 1
Output: 0
```

The pairs are (1,3) with distance 2, (1,1) with distance 0 and (3,1) with distance 2. Sorted, the distances are 0, 2, 2, so the 1st smallest is 0.
**Example 2**

```
Input:  nums = [1,1,1], k = 2
Output: 0
```

All three pairs have distance 0, so the 2nd smallest is 0.
**Example 3**

```
Input:  nums = [1,6,1], k = 3
Output: 5
```

The distances are 5, 0 and 5. Sorted they are 0, 5, 5, so the 3rd smallest is 5.

## Constraints

- `n == nums.length`
- `2 <= n <= 10^4`
- `0 <= nums[i] <= 10^6`
- `1 <= k <= n * (n - 1) / 2`

## Hints

<details><summary>Hint 1</summary>

Sort nums first.

</details>

<details><summary>Hint 2</summary>

Binary search over candidate distances d, from 0 to the maximum possible difference.

</details>

<details><summary>Hint 3</summary>

For each candidate d, count pairs with distance at most d using a two-pointer sweep in O(n).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, k;
    cin >> n >> k;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];

    // Write your solution here.
    // Print the kth smallest pair distance.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), k = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Print the kth smallest pair distance.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the kth smallest pair distance.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the kth smallest pair distance.

```

## Sample test cases

**Test 1**

Input:

```
3 1
1 3 1
```

Expected output:

```
0
```
**Test 2**

Input:

```
3 2
1 1 1
```

Expected output:

```
0
```

