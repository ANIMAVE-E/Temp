# Subarray Sums Divisible by K

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: arrays, prefix-sum, hash-table · Category: Prefix Sum

> Checking every subarray directly versus counting repeated prefix sum remainders in a single pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/subarray-sums-divisible-by-k  
Code editor: https://algorithmxlr8.io/solve-dsa/subarray-sums-divisible-by-k

## 1. Problem Statement

**Problem Summary:** Given an array of integers nums and an integer k, return the number of non empty contiguous subarrays whose sum is divisible by k.

![](../images/subarray-sums-divisible-by-k/1786174035833-914485216.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | nums, an array of integers, which may include negative numbers, and k, a positive integer. |
| Output | An integer, the count of subarrays whose sum is divisible by k. |
| Constraint | A sum of 0 counts as divisible by k, and negative sums must also be handled correctly. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prefix sum combined with counting remainders, an extension of the classic subarray sum equals k idea. |
| Difficulty | Intermediate |
| Tags | Arrays, Prefix Sum, Hash Table |
| Interview Focus | Realising that two prefix sums with the same remainder when divided by k mark the two ends of a subarray whose sum is a multiple of k. |

---

## 3. Understand the Problem

A subarray sum is divisible by k exactly when the prefix sum right before it and the prefix sum right after it leave the same remainder when divided by k. This is because their difference, which is the subarray sum itself, would then be a multiple of k.

> **Imagine tracking a running total and only looking at its remainder after dividing by k, like reading only the last digit of an odometer if k were 10. Any time that remainder repeats at a later point, the distance travelled between those two readings must be an exact multiple of k.**
> 
> Analogy: Two Odometer Readings Ending On The Same Digit

![](../images/subarray-sums-divisible-by-k/1786174038240-72719780.png)

*A subarray sum divisible by k can span many positions at once*

---

## 4. Understand with Examples

### Example: nums equal to 4, 5, 0, minus 2, minus 3, 1, k equal to 5

| Step | Result |
|---|---|
| Subarray from index 1 to 4, sum is 0 | divisible by 5 |
| Subarray from index 0 to 2, sum is 9, not divisible | not counted |
| Total count after checking all subarrays | 7 |

### Example: nums equal to 5, k equal to 9

| Step | Result |
|---|---|
| Only subarray is 5, not divisible by 9 | not counted |
| Answer | 0 |

### Edge case: k equal to 1

Every integer is divisible by 1, so every possible non empty subarray counts, and the answer becomes the total number of subarrays in the array.

---

## 5. How Should We Think?

Checking every subarray directly works but repeats a lot of addition. The key is to connect this to prefix sums, and specifically to their remainders.

> 💡 **How Should We Think?**
> 
> Observation 1: The sum of a subarray from index i plus one to index j equals the prefix sum up to j minus the prefix sum up to i.  
>   
> Observation 2: That subarray sum is divisible by k exactly when those two prefix sums leave the same remainder when divided by k, since their difference must then be a multiple of k.  
>   
> Observation 3: This means we do not need to know the exact prefix sums at all, only how many times each remainder has appeared so far.  
>   
> Observation 4: Walking through the array once, tracking a running prefix sum and its remainder, and counting how many times each remainder has been seen before, is enough to count every valid subarray.

![](../images/subarray-sums-divisible-by-k/1786174039009-295126402.png)

*Equal remainders mark the two ends of a subarray divisible by k*

Shifting attention from raw sums to remainders is what turns a subarray sum question into a simple counting question.

---

## 6. Brute Force Solution

Check every possible subarray directly, adding up its values and testing whether that sum is divisible by k.

### Step by step algorithm

- For every start index, and every end index at or after it, take that subarray.
- Add up the values in that subarray.
- If the sum is divisible by k, increase the count by one.

![](../images/subarray-sums-divisible-by-k/1786174040223-393312364.png)

*Brute force, sum every possible subarray directly*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int subarraysDivByK(vector<int>& nums, int k) {
    int n = (int)nums.size();
    int count = 0;
    for (int start = 0; start < n; start++) {
        int sum = 0;
        for (int end = start; end < n; end++) {
            sum += nums[end];
            if (sum % k == 0) {          // careful, this can be negative in C++, but here sums are checked as is
                count++;
            }
        }
    }
    return count;
}

int main() {
    vector<int> nums = {4, 5, 0, -2, -3, 1};
    cout << subarraysDivByK(nums, 5) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int subarraysDivByK(int[] nums, int k) {
        int n = nums.length;
        int count = 0;
        for (int start = 0; start < n; start++) {
            int sum = 0;
            for (int end = start; end < n; end++) {
                sum += nums[end];
                if (sum % k == 0) {
                    count++;
                }
            }
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.subarraysDivByK(new int[]{4, 5, 0, -2, -3, 1}, 5));
    }
}
```

**python**

```python
def subarrays_div_by_k(nums, k):
    n = len(nums)
    count = 0
    for start in range(n):
        total = 0
        for end in range(start, n):
            total += nums[end]
            if total % k == 0:
                count += 1
    return count


if __name__ == "__main__":
    print(subarrays_div_by_k([4, 5, 0, -2, -3, 1], 5))
```

### Why the code is written this way

- Every subarray is built up incrementally within the inner loop, so no work is repeated within a single starting position.
- The divisibility check is done immediately after each addition, so every valid subarray ending at that position is caught.

---

## 7. Analyze the Brute Force

This checks every subarray directly, so the count it produces is always correct.

> **Note**
> 
> **Time:** O(n squared), for the two nested loops over every possible subarray.  
> **Space:** O(1) extra space, not counting the input.

**Limitation:** for large arrays, checking every one of the roughly n squared subarrays becomes slow, even though each individual check is cheap.

---

## 8. Optimize the Solution

> 💡 **Why Counting Remainders Is Enough**
> 
> Why checking every subarray is wasteful: the divisibility of a subarray sum depends only on the remainders of two prefix sums, not on recomputing the sum of every possible subarray from scratch.  
>   
> What changes: track a running prefix sum as the array is scanned once, and for each position, count how many earlier positions had a prefix sum with the exact same remainder when divided by k. Each such earlier position marks one valid subarray ending at the current position.

Keep a hash map from remainder value to how many times that remainder has appeared among prefix sums seen so far, starting with remainder 0 appearing once, to correctly count subarrays that start from the very beginning of the array. Walk through the array once, updating the running sum, computing its remainder, adding the current count for that remainder to the answer, then increasing that remainder's count by one.

---

## 9. Optimized Solution

Each time the same remainder appears again, every earlier occurrence of that remainder marks one new subarray whose sum is divisible by k.

### Dry run for nums equal to 4, 5, 0, minus 2, minus 3, 1, k equal to 5

| Index | Running Sum | Remainder | Matches Found So Far | Answer After This Step |
|---|---|---|---|---|
| start | 0 | 0 | seen once already | 0 |
| 0 | 4 | 4 | first time seeing 4 | 0 |
| 1 | 9 | 4 | matches the earlier 4 | 1 |
| 2 | 9 | 4 | matches both earlier 4s | 3 |
| 3 | 7 | 2 | first time seeing 2 | 3 |

![](../images/subarray-sums-divisible-by-k/1786174041546-558993414.png)

*Every repeated remainder adds one new subarray for each earlier match*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int subarraysDivByK(vector<int>& nums, int k) {
    unordered_map<int, int> remainderCount;
    remainderCount[0] = 1;             // an empty prefix has remainder 0
    int sum = 0, count = 0;
    for (int val : nums) {
        sum += val;
        int rem = ((sum % k) + k) % k;    // keep the remainder positive even for negative sums
        count += remainderCount[rem];      // every earlier match is one new subarray
        remainderCount[rem]++;
    }
    return count;
}

int main() {
    vector<int> nums = {4, 5, 0, -2, -3, 1};
    cout << subarraysDivByK(nums, 5) << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    int subarraysDivByK(int[] nums, int k) {
        Map<Integer, Integer> remainderCount = new HashMap<>();
        remainderCount.put(0, 1);            // an empty prefix has remainder 0
        int sum = 0, count = 0;
        for (int val : nums) {
            sum += val;
            int rem = ((sum % k) + k) % k;    // keep the remainder positive even for negative sums
            count += remainderCount.getOrDefault(rem, 0);
            remainderCount.put(rem, remainderCount.getOrDefault(rem, 0) + 1);
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.subarraysDivByK(new int[]{4, 5, 0, -2, -3, 1}, 5));
    }
}
```

**python**

```python
def subarrays_div_by_k(nums, k):
    remainder_count = {0: 1}          # an empty prefix has remainder 0
    total = 0
    count = 0
    for val in nums:
        total += val
        rem = total % k                # Python's modulo already stays non negative
        count += remainder_count.get(rem, 0)
        remainder_count[rem] = remainder_count.get(rem, 0) + 1
    return count


if __name__ == "__main__":
    print(subarrays_div_by_k([4, 5, 0, -2, -3, 1], 5))
```

### Why This Works

Two prefix sums that leave the same remainder when divided by k always differ by a multiple of k, and that difference is exactly the sum of the subarray between them. So counting how many earlier prefix sums share the current remainder directly counts how many subarrays ending here are divisible by k, without ever summing a subarray more than once.

> **Note**
> 
> **Time:** O(n), a single pass through the array with constant time average hash map operations.  
> **Space:** O(min of n and k), for the remainder counts stored in the hash map.

---

## 10. Complexity Comparison

![](../images/subarray-sums-divisible-by-k/1786174042428-693605823.png)

*One pass with a remainder count matches the brute force result far faster*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every subarray | O(n squared) | O(1) | Correct but too slow for large arrays. |
| Prefix sum with remainder counting | O(n) | O(min of n and k) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem extends the classic subarray sum equals k pattern by replacing exact sum matching with remainder matching, a very common twist in prefix sum interview questions.

### Common Mistakes

- Forgetting to seed the remainder map with remainder 0 appearing once, which would miss subarrays that start from the very beginning of the array.
- Using a plain modulo operator on a negative sum without adjusting it, which can give a negative remainder in some languages like C++ and Java.
- Confusing this with checking whether each individual number is divisible by k, instead of checking the subarray sum.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Array containing negative numbers | Remainders must be adjusted to stay non negative for the counting to work correctly. |
| k equal to 1 | Every subarray is divisible by 1, so the answer equals the total number of subarrays. |
| A single element array equal to the multiple of k | Counted as exactly one valid subarray. |

### Interview Tips

Mention early the connection to the simpler subarray sum equals k problem, since interviewers often want to see that this is recognised as the same family of idea, just applied to remainders instead of raw values.

> **Note**
> 
> If the interviewer asks **"why do you need to handle negative remainders"**, think: some languages return a negative result for modulo on a negative number, so adding k and taking modulo again keeps the remainder in a consistent, non negative range.

### Interview Follow-up Questions

- How would you adapt this to count subarrays whose sum exactly equals k instead of being divisible by k?
- How would you find the length of the longest subarray divisible by k instead of counting all of them?
- What changes if the array could be extremely large and could not fit fully in memory?

### Pattern Connections

- Subarray Sum Equals K, the direct ancestor of this problem, using exact prefix sum matches instead of remainder matches.
- Continuous Subarray Sum, which uses the exact same remainder counting idea with an added constraint on subarray length.

> **Note**
> 
> Brute force: O(n squared) time, O(1) space. Optimized: O(n) time, O(min of n and k) space.

---

## 12. Final Summary

- **Pattern:** prefix sum combined with remainder counting, extending the subarray sum equals k idea.
- **Core Idea:** two prefix sums with the same remainder when divided by k mark the two ends of a subarray whose sum is divisible by k.
- **Time:** O(n squared) for the brute force, O(n) for the optimized version.
- **Space:** O(1) for the brute force, O(min of n and k) for the optimized version.
- **Most Important Observation:** counting repeated remainders is equivalent to counting matching prefix sums, without ever comparing raw sums directly.
- **Interview Difficulty:** medium, handling negative remainders correctly is the detail most likely to cause a subtle bug.
- **One line memory trick:** same remainder twice means the subarray between them is divisible by k.

---

# Practice in the code editor

## Problem

Given an integer array nums and an integer k, return the number of non-empty subarrays that have a sum divisible by k.

A subarray is a contiguous part of an array. Subarrays at different positions are counted separately even when they hold the same values. A sum is divisible by k when the remainder of sum / k is 0; a sum of 0 is divisible by every k.

Values can be negative, so a running sum can be negative too. In many languages the remainder of a negative number is negative, so it has to be normalised (for example ((x % k) + k) % k) before two prefix sums are compared. Two prefix sums with the same remainder mark a subarray whose sum is divisible by k.

Input format: The first line contains the integer n, the length of nums. The second line contains the n integers of nums separated by spaces. The third line contains the integer k.

Output format: Print a single integer, the number of non-empty subarrays whose sum is divisible by k.

## Examples

**Example 1**

```
Input:  nums = [4,5,0,-2,-3,1], k = 5
Output: 7
```

There are 7 subarrays with a sum divisible by 5: [4,5,0,-2,-3,1], [5], [5,0], [5,0,-2,-3], [0], [0,-2,-3] and [-2,-3].
**Example 2**

```
Input:  nums = [5], k = 9
Output: 0
```

The only subarray is [5], and 5 is not divisible by 9.
**Example 3**

```
Input:  nums = [3,3,3,3], k = 3
Output: 10
```

Every subarray has a sum that is a multiple of 3, and an array of length 4 has 4 * 5 / 2 = 10 subarrays.

## Constraints

- `1 <= nums.length <= 3 * 10^4`
- `-10^4 <= nums[i] <= 10^4`
- `2 <= k <= 10^4`

## Hints

<details><summary>Hint 1</summary>

A subarray sum is a difference of two prefix sums.

</details>

<details><summary>Hint 2</summary>

Two prefixes with the same remainder mod k give a divisible subarray.

</details>

<details><summary>Hint 3</summary>

Count remainders seen so far (normalise negatives into 0..k-1).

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
6
4 5 0 -2 -3 1
5
```

Expected output:

```
7
```

