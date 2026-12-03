# Split Array With Same Average

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: meet in the middle, math, hash set, subsets · Category: Advanced Topics

> Brute force to optimized: testing every split versus shifting by the mean and meeting in the middle.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/split-array-with-same-average  
Code editor: https://algorithmxlr8.io/solve-dsa/split-array-with-same-average

## 1. Problem Statement

**Problem Summary:** Put every element of nums into one of two non-empty arrays A and B. Return true if this can be done so that A and B have exactly the same average, otherwise false.

| Aspect | Detail |
|---|---|
| Input | An integer array nums with 1 <= n <= 30 and 0 <= nums[i] <= 10^4 |
| Output | true if some split into two non-empty arrays has equal averages, otherwise false |
| Key Insight | Equal averages means A has the average of the whole array; after subtracting the mean, look for a zero sum subset that is neither empty nor everything, using meet in the middle |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| n <= 30 | 2^30 is too big, 2^15 per half is fine: meet in the middle |
| "Same average" for two parts | Both parts must have the average of the whole array |
| Averages are fractions | Multiply by n so everything stays an integer |

---

## 3. Understand the Problem

Let S be the sum of nums and n its length. If A has k elements and the same average as B, then both averages equal S / n, because the average of the whole array is a weighted mix of the two averages. So we need a subset A with 1 <= k <= n - 1 elements and sum(A) / k = S / n. Now subtract the mean from every element. To avoid fractions, use c[i] = nums[i] * n - S. The condition becomes: some non-empty subset of c that is not the whole array has sum exactly 0. The whole array always sums to 0 in c, which is why it must be excluded. This is a subset sum question with n up to 30, a classic meet in the middle setting.

> **Analogy: Balancing Around the Mean**
> 
> Think of each number as a weight placed on a seesaw at its distance from the average. A group whose weights balance exactly at the average point is a group with the same average as everyone. We split the people into two halves, list every tilt that each half can produce, and look for a tilt on one side that is cancelled exactly by a tilt on the other side.

---

## 4. Understand with Examples

### Example: nums = [1,2,3,4,5,6,7,8]

S = 36 and n = 8, so the average is 4.5. The shifted values c[i] = 8 * nums[i] - 36 are [-28,-20,-12,-4,4,12,20,28]. The subset for the values 1, 4, 5, 8 has c sum -28 - 4 + 4 + 28 = 0, so [1,4,5,8] has average 4.5 and so does the rest [2,3,6,7]. The answer is true.

### Example: nums = [3,1]

S = 4 and n = 2, so the shifted values are c = [2,-2]. The only subsets that are neither empty nor everything are [2] and [-2], and neither sums to 0, so the answer is false. Indeed [3] and [1] have averages 3 and 1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: If A and B have the same average, then that average is also the average of the whole array, S / n.  
>   
> Observation 2: Replace every value by c[i] = nums[i] * n - S. A subset has average S / n exactly when its c values sum to 0. The whole array always sums to 0, so we need a non-empty subset that is not the whole array.  
>   
> Observation 3: Split c into two halves. A zero sum subset is either inside the left half, inside the right half, or a left part with sum x plus a right part with sum -x. Hash sets of the half sums answer all three questions with O(1) lookups.

One subtle point: the left part plus the right part must not be the whole array. Leaving the full right half out of the right set is enough, because if a left part plus the full right half sums to 0, then the rest of the left half also sums to 0 and is found on its own.

---

## 6. Brute Force Solution

Try every subset A with 1 to n - 1 elements. A has the same average as B exactly when sum(A) * (n - k) == (S - sum(A)) * k, which compares the two averages without dividing. Return true as soon as one subset passes.

**python**

```python
def split_array_same_average(nums):
    n = len(nums)
    total = sum(nums)
    for mask in range(1, (1 << n) - 1):
        k = bin(mask).count("1")
        s = sum(nums[i] for i in range(n) if mask >> i & 1)
        if s * (n - k) == (total - s) * k:
            return True
    return False
```

**java**

```java
class Solution {
    public boolean splitArraySameAverage(int[] nums) {
        int n = nums.length;
        long total = 0;
        for (int x : nums) total += x;
        for (int mask = 1; mask < (1 << n) - 1; mask++) {
            int k = Integer.bitCount(mask);
            long s = 0;
            for (int i = 0; i < n; i++) {
                if ((mask >> i & 1) == 1) s += nums[i];
            }
            if (s * (n - k) == (total - s) * k) return true;
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool splitArraySameAverage(vector<int>& nums) {
        int n = nums.size();
        long long total = accumulate(nums.begin(), nums.end(), 0LL);
        for (int mask = 1; mask < (1 << n) - 1; mask++) {
            int k = __builtin_popcount(mask);
            long long s = 0;
            for (int i = 0; i < n; i++) {
                if (mask >> i & 1) s += nums[i];
            }
            if (s * (n - k) == (total - s) * k) return true;
        }
        return false;
    }
};
```

### Why the code is written this way

- Masks 0 and 2^n - 1 are skipped because A and B must both be non-empty.
- Cross multiplying sum(A) / k == sum(B) / (n - k) avoids floating point errors.
- Any passing mask is directly a valid split, so we can stop at the first one.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^n * n).  
> **Space:** O(1).

**Limitation:** with n = 30 that is about 3 * 10^10 operations. Each half on its own has only 2^15 = 32768 subsets.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> First take the averages out of the picture: with c[i] = nums[i] * n - S we need a zero sum subset that is neither empty nor the whole array. Split c into left (the first n / 2 values) and right (the rest). Build all subset sums of each half by doubling a list, so index 0 is the empty subset and the last index is the full half. Put the sums of the right half into a hash set, leaving out the empty subset and the full right half. If 0 is in that set, we are done. Otherwise walk every non-empty left sum x: if x is 0, or -x is in the right set, we have found a valid A. If nothing matches, the answer is false.

Shifting by the mean turns equal averages into a zero subset sum, and meet in the middle finds it in O(2^(n/2)) expected time.

---

## 9. Optimized Solution

### Dry run for nums = [1,2,3,4,5,6,7,8]

| Step | What we compute | Result |
|---|---|---|
| Shift | S = 36, n = 8, c[i] = 8 * nums[i] - 36 | c = [-28,-20,-12,-4,4,12,20,28] |
| Split | left = [-28,-20,-12,-4], right = [4,12,20,28] | two halves of 4 values |
| Right set | sums of right subsets except empty and full | {4,12,16,20,24,28,32,36,40,44,48,52,60} |
| Zero on the right? | is 0 in the right set? | no |
| Left sum x = -28 | x is the subset [-28]; is x = 0 or 28 in the right set? | 28 is there, return true |
| Answer | A = [1,8] (c values -28 and 28), B = [2,3,4,5,6,7] | both averages are 4.5 |

**python**

```python
def split_array_same_average(nums):
    n = len(nums)
    if n == 1:
        return False
    total = sum(nums)
    c = [x * n - total for x in nums]
    half = n // 2

    def subset_sums(arr):
        sums = [0]
        for x in arr:
            sums += [s + x for s in sums]
        return sums

    left = subset_sums(c[:half])
    right = subset_sums(c[half:])
    right_set = set(right[1:-1])
    if 0 in right_set:
        return True
    for x in left[1:]:
        if x == 0 or -x in right_set:
            return True
    return False
```

**java**

```java
import java.util.*;

class Solution {
    public boolean splitArraySameAverage(int[] nums) {
        int n = nums.length;
        if (n == 1) return false;
        int total = 0;
        for (int x : nums) total += x;
        int[] c = new int[n];
        for (int i = 0; i < n; i++) c[i] = nums[i] * n - total;
        int half = n / 2;
        int[] left = subsetSums(c, 0, half);
        int[] right = subsetSums(c, half, n);
        Set<Integer> rightSet = new HashSet<>();
        for (int i = 1; i < right.length - 1; i++) rightSet.add(right[i]);
        if (rightSet.contains(0)) return true;
        for (int i = 1; i < left.length; i++) {
            if (left[i] == 0 || rightSet.contains(-left[i])) return true;
        }
        return false;
    }

    private int[] subsetSums(int[] c, int from, int to) {
        int m = to - from;
        int[] sums = new int[1 << m];
        for (int i = 0; i < m; i++) {
            int x = c[from + i], size = 1 << i;
            for (int j = 0; j < size; j++) sums[size + j] = sums[j] + x;
        }
        return sums;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    vector<int> subsetSums(const vector<int>& c, int from, int to) {
        int m = to - from;
        vector<int> sums(1 << m, 0);
        for (int i = 0; i < m; i++) {
            int x = c[from + i], size = 1 << i;
            for (int j = 0; j < size; j++) sums[size + j] = sums[j] + x;
        }
        return sums;
    }

public:
    bool splitArraySameAverage(vector<int>& nums) {
        int n = nums.size();
        if (n == 1) return false;
        int total = accumulate(nums.begin(), nums.end(), 0);
        vector<int> c(n);
        for (int i = 0; i < n; i++) c[i] = nums[i] * n - total;
        int half = n / 2;
        vector<int> left = subsetSums(c, 0, half);
        vector<int> right = subsetSums(c, half, n);
        unordered_set<int> rightSet(right.begin() + 1, right.end() - 1);
        if (rightSet.count(0)) return true;
        for (int i = 1; i < (int)left.size(); i++) {
            if (left[i] == 0 || rightSet.count(-left[i])) return true;
        }
        return false;
    }
};
```

### Why This Works

Let k = |A|. sum(A) / k = S / n is the same as n * sum(A) - k * S = 0, which is exactly the sum of c[i] = n * nums[i] - S over A. So equal averages is the same as a zero sum subset of c that is neither empty nor the whole array (B must be non-empty too). Every such subset is a left part plus a right part. If it lies entirely inside one half, the zero checks find it. If it uses both halves and the right part is not the full right half, the x and -x lookup finds it. If the right part is the full right half, the left part is not the full left half, and the remaining left elements also sum to 0 (because all of c sums to 0), so the left zero check finds them instead.

> **Time and Space Complexity**
> 
> **Time:** O(2^(n/2)) expected. Each half produces 2^(n/2) sums by doubling, and every hash set lookup is O(1) on average.  
> **Space:** O(2^(n/2)) for the subset sums and the hash set.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every subset | O(2^n * n) | O(1) | Only for small n. |
| DP over (size, sum) with sets or bitsets | O(n^2 * S) | O(n * S) | Accepted and common when the values are small. |
| Shift by the mean + meet in the middle | O(2^(n/2)) | O(2^(n/2)) | Recommended. |

---

## 11. Key Takeaways

Equal average problems usually collapse into a zero sum problem once you subtract the mean, multiplying by n to stay in integers. After that, n <= 30 is the signal for meet in the middle, with care to exclude both the empty set and the whole array.

### Common Mistakes

- Allowing the whole array as A; after shifting it always sums to 0, so every input with n >= 2 would wrongly return true.
- Allowing the empty subset on both sides, which also always sums to 0.
- Working with fractional averages and floating point comparisons instead of the integer shift nums[i] * n - S.
- Forgetting the n = 1 case, where no split into two non-empty arrays exists.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | false, because B would be empty. |
| n = 2 | true only when the two values are equal. |
| All values equal and n >= 2 | true, any single element works as A. |
| One non-zero value, the rest zeros | false, for example [10000,0,0,...,0]. |

### Interview Tips

Before coding, derive the shift on the whiteboard: sum(A) / k = S / n becomes the sum of (n * nums[i] - S) over A equals 0. It shows the key idea in one line and turns the rest into a standard subset sum search.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the values are tiny but n can be much larger"**, think: a DP over (number of elements, sum) with bitsets, checking only the sizes k for which k * S is divisible by n.

### Interview Follow-up Questions

- How would you return the actual arrays A and B?
- In the DP approach, why is it enough to try sizes k up to n / 2?
- How would you count the number of valid splits?

### Pattern Connections

- Closest Subsequence Sum (meet in the middle on subset sums).
- Partition Array Into Two Arrays to Minimize Sum Difference (subset sums grouped by size).
- Partition Equal Subset Sum (subset sum with a DP over sums).

> **Complexity Summary**
> 
> Trying every split is O(2^n * n). Shifting by the mean and meeting in the middle is O(2^(n/2)) expected time and O(2^(n/2)) space.

---

## 12. Final Summary

- **Pattern:** shift by the mean + meet in the middle.
- **Shift:** c[i] = nums[i] * n - S; find a zero sum subset that is not empty and not everything.
- **Match:** 0 inside a half, or x on the left with -x on the right (full right half excluded).
- **Time:** O(2^(n/2)); **Space:** O(2^(n/2)).

---

# Practice in the code editor

## Problem

You are given an integer array nums.

You should move each element of nums into one of the two arrays A and B such that A and B are non-empty, and average(A) == average(B).

Return true if it is possible to achieve that and false otherwise.

Note that for an array arr, average(arr) is the sum of all the elements of arr over the length of arr.

Input format: the first line is n. The second line has the n values of nums.

Output format: print true or false.

## Examples

**Example 1**

```
Input:  nums = [1,2,3,4,5,6,7,8]
Output: true
```

We can split the array into [1,4,5,8] and [2,3,6,7], and both of them have an average of 4.5.
**Example 2**

```
Input:  nums = [3,1]
Output: false
```

The only split is [3] and [1], whose averages 3 and 1 are different.

## Constraints

- `1 <= nums.length <= 30`
- `0 <= nums[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

If A and B have the same average, that average is also the average of the whole array.

</details>

<details><summary>Hint 2</summary>

Subtract the average from every element, multiplying by n first to stay in integers: c[i] = nums[i] * n - sum. Now you need a non-empty subset that is not the whole array with sum 0.

</details>

<details><summary>Hint 3</summary>

Meet in the middle: list the subset sums of each half and look for 0 inside one half, or a sum x on the left and -x on the right. Make sure you never pick the whole array.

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
8
1 2 3 4 5 6 7 8
```

Expected output:

```
true
```
**Test 2**

Input:

```
2
3 1
```

Expected output:

```
false
```

