# Maximize Sum of Array After K Negations

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: Sorting, Greedy, Array · Category: Sorting

> Maximize the sum of an array after exactly k sign flips, using a sort-then-greedy-flip strategy with a final parity check.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximize-sum-of-array-after-k-negations  
Code editor: https://algorithmxlr8.io/solve-dsa/maximize-sum-of-array-after-k-negations

## 1. Problem Statement

Given an integer array nums and an integer k, exactly k times, choose an index and replace nums[i] with -nums[i] (the same index can be chosen multiple times). Return the largest possible sum of the array after exactly k negations.

![](../images/maximize-sum-of-array-after-k-negations/1785093440553-52785719.png)

*Negating the most negative values first always helps; a leftover negation should hit the smallest value.*

| Field | Details |
|---|---|
| Input | nums[] (can contain negatives, zero), k (exact number of negations) |
| Rule | Each negation flips the sign of one element; the same element can be negated more than once |
| Output | The maximum achievable sum after exactly k negations |

---

## 2. Pattern Detection

Maximizing a sum by flipping signs is a greedy problem: always flip the MOST NEGATIVE value, since turning a large negative into a large positive gains the most. Sorting the array makes finding "the most negative remaining value" trivial, since it is always the current leftmost unflipped element.

> 💡 **Connection**
> 
> The key subtlety once every negative becomes non-negative: any REMAINING negations must be spent somewhere, and flipping the SAME element twice cancels out (no net effect), so only the parity (odd or even) of leftover negations matters, and an odd leftover should target the SMALLEST value to minimize the loss.

---

## 3. Understand the Problem

Picture a ledger of debts (negative values) and credits (positive values). Flipping a debt into a credit is always beneficial, and the bigger the debt, the more is gained by flipping it. Once every debt has been flipped, if any flips remain, they must be spent somewhere; flipping the SAME value back and forth wastes flips with no net change, so any single leftover flip should target the SMALLEST remaining value, since that loses the least.

![](../images/maximize-sum-of-array-after-k-negations/1785093442997-116891900.png)

*Flip the biggest debts first; a leftover single flip should hit the smallest remaining value.*

- Sort the array ascending, so the most negative values come first.
- Flip values from the front while they are still negative and k allows, always the greedy-optimal choice.
- If k negations remain (some possibly "wasted" flipping the same value back and forth), only the PARITY matters: an even leftover changes nothing, an odd leftover flips the smallest value once.

---

## 4. Understand with Examples

nums = [3,-1,0,2], k = 3. Sorted: [-1,0,2,3].

| Step | Array | k remaining | Action |
|---|---|---|---|
| Start | [-1,0,2,3] | 3 | - |
| Flip -1 | [1,0,2,3] | 2 | the only negative value, flipped |
| No more negatives | [1,0,2,3] | 2 | stop the negation phase |

> **Answer**
> 
> With 2 negations remaining (even), they cancel out with no net effect (flip the same value twice). Sum = 1+0+2+3 = 6, matching the expected output.

---

## 5. How Should We Think?

A direct simulation repeatedly finds the current minimum value and flips it, one negation at a time, k times total. This directly implements the greedy rule but re-scans the whole array on every single step.

Sorting once up front lets the negation phase proceed left to right in a single pass (each element is only ever the "current minimum" once it is reached in sorted order), and the leftover-negations phase reduces to a simple parity check plus one final adjustment, avoiding repeated re-scanning.

---

## 6. Brute Force Solution

Repeatedly scan for the current minimum value and flip its sign, k times total.

**python**

```python
def largest_sum_after_k_negations(nums, k):
    arr = nums[:]
    for _ in range(k):
        min_idx = 0
        for i in range(1, len(arr)):
            if arr[i] < arr[min_idx]:
                min_idx = i
        arr[min_idx] = -arr[min_idx]
    return sum(arr)


if __name__ == "__main__":
    print(largest_sum_after_k_negations([4, 2, 3], 1))
    print(largest_sum_after_k_negations([3, -1, 0, 2], 3))
```

**java**

```java
import java.util.*;

public class Main {
    static int largestSumAfterKNegations(int[] nums, int k) {
        int[] arr = nums.clone();
        for (int step = 0; step < k; step++) {
            int minIdx = 0;
            for (int i = 1; i < arr.length; i++) {
                if (arr[i] < arr[minIdx]) minIdx = i;
            }
            arr[minIdx] = -arr[minIdx];
        }
        int sum = 0;
        for (int v : arr) sum += v;
        return sum;
    }

    public static void main(String[] args) {
        System.out.println(largestSumAfterKNegations(new int[]{4, 2, 3}, 1));
        System.out.println(largestSumAfterKNegations(new int[]{3, -1, 0, 2}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int largestSumAfterKNegations(vector<int>& nums, int k) {
    vector<int> arr = nums;
    for (int step = 0; step < k; step++) {
        int minIdx = 0;
        for (int i = 1; i < (int)arr.size(); i++) {
            if (arr[i] < arr[minIdx]) minIdx = i;
        }
        arr[minIdx] = -arr[minIdx];
    }
    int sum = 0;
    for (int v : arr) sum += v;
    return sum;
}

int main() {
    vector<int> nums1 = {4, 2, 3};
    cout << largestSumAfterKNegations(nums1, 1) << endl;
    vector<int> nums2 = {3, -1, 0, 2};
    cout << largestSumAfterKNegations(nums2, 3) << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| Time | O(k * n) | Each of the k negations rescans the array to find the current minimum |
| Space | O(n) | The working copy of the array |

> **Bottleneck**
> 
> When k is large, repeatedly rescanning the whole array for the minimum is unnecessary once sorting establishes a fixed processing order.

---

## 8. Optimize the Solution

Sort the array. Walk left to right, flipping negative values while k allows. Once the negatives are exhausted (or k runs out), sum the array; if k negations remain, subtract twice the array's minimum value if k is odd (an even leftover has no net effect).

- Sort the array, O(n log n).
- Flip negative values from the front while k allows, O(n).
- Sum the array; if leftover k is odd, subtract 2 times the minimum value (undoing one flip on it).

---

## 9. Optimized Solution

**python**

```python
def largest_sum_after_k_negations(nums, k):
    arr = sorted(nums)
    i = 0

    while i < len(arr) and k > 0 and arr[i] < 0:
        arr[i] = -arr[i]
        i += 1
        k -= 1

    total = sum(arr)
    if k % 2 == 1:
        total -= 2 * min(arr)

    return total


if __name__ == "__main__":
    print(largest_sum_after_k_negations([4, 2, 3], 1))
    print(largest_sum_after_k_negations([3, -1, 0, 2], 3))
```

**java**

```java
import java.util.*;

public class Main {
    static int largestSumAfterKNegations(int[] nums, int k) {
        int[] arr = nums.clone();
        Arrays.sort(arr);

        int i = 0;
        while (i < arr.length && k > 0 && arr[i] < 0) {
            arr[i] = -arr[i];
            i++;
            k--;
        }

        int total = 0, minVal = Integer.MAX_VALUE;
        for (int v : arr) {
            total += v;
            minVal = Math.min(minVal, v);
        }
        if (k % 2 == 1) {
            total -= 2 * minVal;
        }
        return total;
    }

    public static void main(String[] args) {
        System.out.println(largestSumAfterKNegations(new int[]{4, 2, 3}, 1));
        System.out.println(largestSumAfterKNegations(new int[]{3, -1, 0, 2}, 3));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int largestSumAfterKNegations(vector<int>& nums, int k) {
    vector<int> arr = nums;
    sort(arr.begin(), arr.end());

    int i = 0;
    while (i < (int)arr.size() && k > 0 && arr[i] < 0) {
        arr[i] = -arr[i];
        i++;
        k--;
    }

    int total = 0, minVal = INT_MAX;
    for (int v : arr) {
        total += v;
        minVal = min(minVal, v);
    }
    if (k % 2 == 1) {
        total -= 2 * minVal;
    }
    return total;
}

int main() {
    vector<int> nums1 = {4, 2, 3};
    cout << largestSumAfterKNegations(nums1, 1) << endl;
    vector<int> nums2 = {3, -1, 0, 2};
    cout << largestSumAfterKNegations(nums2, 3) << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | Time | Space |
|---|---|---|
| Brute Force, repeated min-scan | O(k * n) | O(n) |
| Optimized, sort + single pass | O(n log n) | O(n) |

---

## 11. Key Takeaways

- Sorting turns "always flip the current minimum" into a simple single left-to-right pass, since the minimum is always the next unprocessed element.
- Flipping the same value an even number of times has no net effect, so only the PARITY of leftover operations matters once no more beneficial flips remain.
- When forced to "waste" a leftover odd operation, targeting the value that loses the LEAST (the current minimum) is the correct greedy choice.

---

## 12. Final Summary

Maximize Sum of Array After K Negations is solved by sorting the array and greedily flipping negative values from the front while negations remain. Once no negatives remain, only the parity of leftover negations matters: an odd leftover subtracts twice the array's current minimum from the sum, giving an O(n log n) solution.

---

# Practice in the code editor

## Problem

Given an integer array nums and an integer k, modify the array in the following way:
- choose an index i and replace nums[i] with -nums[i].

You should apply this process exactly k times. You may choose the same index i multiple times.

Return the largest possible sum of the array after modifying it in this way.

Note that negating the same value twice gives back the original value, and negating 0 changes nothing. So negations that are not useful can sometimes be cancelled out in pairs or spent on a 0, but if an odd number of negations is left over and there is no 0, one value must stay negated, and the best choice is the value with the smallest absolute value.

Input format: The first line contains two integers n and k. The second line contains the n integers of nums separated by spaces.

Output format: Print a single integer, the largest possible sum.

## Examples

**Example 1**

```
Input:  nums = [4,2,3], k = 1
Output: 5
```

Choose index 1 and nums becomes [4,-2,3]. The sum is 4 - 2 + 3 = 5.
**Example 2**

```
Input:  nums = [3,-1,0,2], k = 3
Output: 6
```

Choose indices (1, 2, 2) and nums becomes [3,1,0,2]. The sum is 6.
**Example 3**

```
Input:  nums = [2,-3,-1,5,-4], k = 2
Output: 13
```

Choose indices (1, 4) and nums becomes [2,3,-1,5,4]. The sum is 13.

## Constraints

- `1 <= nums.length <= 10^4`
- `-100 <= nums[i] <= 100`
- `1 <= k <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Sort the array so the most negative values come first.

</details>

<details><summary>Hint 2</summary>

Flip values from the front while they are still negative and negations remain.

</details>

<details><summary>Hint 3</summary>

If negations remain after all negatives are gone, only the parity matters: an odd leftover should flip the smallest remaining value once.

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
    // Sort the array. Flip negative values from the front while k
    // allows. Sum the array; if k negations remain and k is odd,
    // subtract 2 times the array's minimum value. Print the max sum.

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
        int k = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();

        // Write your solution here.
        // Sort the array. Flip negative values from the front while k
        // allows. Sum the array; if k negations remain and k is odd,
        // subtract 2 times the array's minimum value. Print the max sum.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Sort the array. Flip negative values from the front while k
    # allows. Sum the array; if k negations remain and k is odd,
    # subtract 2 times the array's minimum value. Print the max sum.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(' ').map(Number);
const nums = data[1].split(' ').map(Number);

// Write your solution here.
// Sort the array. Flip negative values from the front while k
// allows. Sum the array; if k negations remain and k is odd,
// subtract 2 times the array's minimum value. Print the max sum.

```

## Sample test cases

**Test 1**

Input:

```
3 1
4 2 3
```

Expected output:

```
5
```
**Test 2**

Input:

```
4 3
3 -1 0 2
```

Expected output:

```
6
```
**Test 3**

Input:

```
5 2
2 -3 -1 5 -4
```

Expected output:

```
13
```

