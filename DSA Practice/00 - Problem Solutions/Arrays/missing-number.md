# Missing Number

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: arrays, hash-table, math, bit-manipulation · Category: Arrays

> Brute force to optimized: linear search per candidate versus a hash set versus a sum formula versus XOR.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/missing-number  
Code editor: https://algorithmxlr8.io/solve-dsa/missing-number

## 1. Problem Statement

**Problem Summary:** Given an array nums containing n distinct numbers taken from the range 0 to n (inclusive), exactly one number in that range is missing from the array. Return that missing number.

![](../images/missing-number/1784797152581-387767130.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given nums, containing n distinct values from the range 0 to n, find the single value in that range that never appears. |
| Input | nums, an array of n distinct integers, each between 0 and n inclusive. |
| Output | A single integer, the one value from 0 to n that is missing from nums. |
| Constraints | 1 <= n <= 10000, all values in nums are distinct and fall within 0 to n. |
| Requirements | This is a pure computation with a single numeric answer, there is no array to mutate. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Comparing an array against a fully known expected set, using hashing, a closed form sum, or bitwise XOR to find the single value that never showed up. |
| Difficulty | Beginner |
| Tags | Arrays, Hash Table, Math, Bit Manipulation |
| Interview Focus | Recognizing that when the entire expected range is known in advance, tracking two running totals, or a single running XOR, can replace tracking every individual value. |

---

## 3. Understand the Problem

Given an array **nums** containing n distinct numbers taken from the range 0 to n (inclusive), exactly one number in that range is missing from the array. Return that missing number.

> **Analogy: A Roll Call With One Absent Number**
> 
> Picture a roll call where every number from 0 to n should answer, but one number never gets called out. Comparing who actually answered against who should have answered reveals exactly which number is missing.

![](../images/missing-number/1784663852273-48955749.png)

*One number from the range 0 to n never appears in the array*

---

## 4. Understand with Examples

### Example: nums = [3, 0, 1]

| Step | Result |
|---|---|
| n equals 3 (array has 3 elements) | range to check is 0 to 3 |
| Numbers present: 0, 1, 3 | 2 never appears |
| Answer | 2 |

### Example: nums = [9, 6, 4, 2, 3, 5, 7, 0, 1]

| Step | Result |
|---|---|
| n equals 9, range to check is 0 to 9 | every number except one should appear |
| Numbers present: 0, 1, 2, 3, 4, 5, 6, 7, 9 | 8 never appears |
| Answer | 8 |

### Edge case: nums = [0]

With a single element array, n equals 1, so the range to check is 0 to 1. Since only 0 is present, the missing number is **1**.

---

## 5. How Should We Think?

This looks like another "have I seen this before" problem, but it is worth noticing one thing that makes it different from Contains Duplicate: the complete set of values that should be present is fully known in advance.

> 💡 **How Should We Think?**
> 
> Observation 1: Unlike Contains Duplicate, which only needed to detect a repeat, this problem is looking for an absence, one specific value from an entirely known range, 0 to n, that never shows up.  
>   
> Observation 2: A hash set can track exactly which values are present, the same technique already used for Contains Duplicate, and then checking the full range against it finds the gap directly.  
>   
> Observation 3: Since the full expected range and its total are both known ahead of time, individual values do not actually need to be tracked at all, only two running numbers, the expected sum and the actual sum, and their difference reveals the missing value directly.  
>   
> Observation 4: The sum trick can silently overflow for large inputs, but XOR provides the exact same cancellation idea, every present value cancels with its matching index, without ever being able to produce a value larger than the inputs involved.

Recognizing that the full expected range is known in advance is what unlocks two genuinely different constant-space tricks beyond the hash set that Contains Duplicate already established.

---

## 6. Brute Force Solution

For every candidate number from 0 to n, scan the entire array checking whether that candidate is present. The first candidate not found is the missing number.

### Step by step algorithm

- For every candidate from 0 to n, search the whole array for it.
- If a candidate is never found, it is the missing number.

**python**

```python
def missing_number(nums):
    n = len(nums)
    for candidate in range(n + 1):                          # try every number in the expected range
        if candidate not in nums:                             # linear search through the whole array
            return candidate
    return -1


if __name__ == "__main__":
    nums = [3, 0, 1]
    print(missing_number(nums))
```

**java**

```java
import java.util.*;

public class Main {
    int missingNumber(int[] nums) {
        int n = nums.length;
        for (int candidate = 0; candidate <= n; candidate++) {      // try every number in the expected range
            boolean found = false;
            for (int num : nums) {                                    // linear search through the whole array
                if (num == candidate) { found = true; break; }
            }
            if (!found) return candidate;
        }
        return -1;
    }

    public static void main(String[] args) {
        int[] nums = {3, 0, 1};
        Main solution = new Main();
        System.out.println(solution.missingNumber(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int missingNumber(vector<int>& nums) {
    int n = (int)nums.size();
    for (int candidate = 0; candidate <= n; candidate++) {       // try every number in the expected range
        bool found = false;
        for (int num : nums) {                                      // linear search through the whole array
            if (num == candidate) { found = true; break; }
        }
        if (!found) return candidate;
    }
    return -1;
}

int main() {
    vector<int> nums = {3, 0, 1};
    cout << missingNumber(nums) << endl;
    return 0;
}
```

### Why the code is written this way

- The outer loop covers every candidate in the full expected range, 0 through n inclusive, exactly n plus 1 values.
- Each candidate triggers a fresh linear scan through the entire array, with no memory carried over from checking the previous candidate.
- The function returns the instant a candidate is not found, since the problem guarantees exactly one such value exists.

---

## 7. Analyze the Brute Force

Every candidate is checked against the full array, so the one candidate that never appears is guaranteed to be found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared), a full linear search for each of the n plus 1 candidates.  
> **Space:** O(1), no extra data structure is used.

**Limitation:** the array is rescanned from scratch for every single candidate, when a single pass could record everything that is actually present.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the repeated scan works but is wasteful: every one of the n plus 1 candidates re-scans the entire array from scratch, even though the array never changes between checks.  
>   
> What stays the same as Contains Duplicate: recording every present value once, in a hash set, then checking membership in constant time instead of rescanning.  
>   
> What is different here: instead of looking for a repeat, the goal is to find the one value from a fully known range that is absent, which the same hash set answers just as directly.  
>   
> Can this be checked in one pass over the array plus one pass over the range: yes, first record every present value, then walk the full expected range once, checking each candidate against the set.  
>   
> The core idea: build a hash set of every present value in one pass, then walk the expected range 0 to n and return the first candidate missing from the set.

Record every value that is actually present in a hash set with one pass over the array. Then walk through the expected range 0 to n and return the first value not found in the set. Constant time average set lookups replace the repeated linear scans.

---

## 9. Optimized Solution

Build a set of every present value, then check the full expected range against it.

### Dry run for nums = [3, 0, 1]

| Step | Result |
|---|---|
| Build set from nums | {3, 0, 1} |
| Check 0 | present |
| Check 1 | present |
| Check 2 | not present, return 2 |

![](../images/missing-number/1784663854366-550830795.png)

*Optimized: record every present value, then find the one missing from the full range*

**python**

```python
def missing_number(nums):
    present = set(nums)                                     # every value that actually appears
    n = len(nums)
    for candidate in range(n + 1):
        if candidate not in present:
            return candidate                                     # first value missing from the range
    return -1


if __name__ == "__main__":
    nums = [3, 0, 1]
    print(missing_number(nums))
```

**java**

```java
import java.util.*;

public class Main {
    int missingNumber(int[] nums) {
        Set<Integer> present = new HashSet<>();                    // every value that actually appears
        for (int num : nums) present.add(num);
        int n = nums.length;
        for (int candidate = 0; candidate <= n; candidate++) {
            if (!present.contains(candidate)) return candidate;       // first value missing from the range
        }
        return -1;
    }

    public static void main(String[] args) {
        int[] nums = {3, 0, 1};
        Main solution = new Main();
        System.out.println(solution.missingNumber(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int missingNumber(vector<int>& nums) {
    unordered_set<int> present(nums.begin(), nums.end());       // every value that actually appears
    int n = (int)nums.size();
    for (int candidate = 0; candidate <= n; candidate++) {
        if (!present.count(candidate)) return candidate;           // first value missing from the range
    }
    return -1;
}

int main() {
    vector<int> nums = {3, 0, 1};
    cout << missingNumber(nums) << endl;
    return 0;
}
```

### Why This Works

This works because the hash set exactly captures which values from the range are present after a single pass over nums, and since the problem guarantees exactly one value from 0 to n is absent, walking that range once and checking the set is guaranteed to find it, with each check running in constant time on average.

| Case | What Happens | Result |
|---|---|---|
| A candidate in the range is found in the set | The scan continues to the next candidate | That candidate is confirmed present, not the answer |
| A candidate in the range is not found in the set | That candidate is returned immediately | The guaranteed single missing value has been located |

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to build the set and one pass to check the range.  
> **Space:** O(n), for the set holding every present value.

---

## 10. Further Optimization: Sum Formula

The sum of every number from 0 to n has a closed form, n times (n plus 1), divided by 2. Subtracting the actual sum of the array from this expected sum leaves exactly the one number that never got added in, with no extra data structure at all.

### Dry run for nums = [3, 0, 1]

| Step | Result |
|---|---|
| n equals 3, expected sum of 0 to 3 | 0 + 1 + 2 + 3 = 6 |
| Actual sum of nums | 3 + 0 + 1 = 4 |
| Missing number | 6 minus 4 equals 2 |

![](../images/missing-number/1784663856049-485257863.png)

*Further optimization: subtract the actual sum from the expected sum of the full range*

**python**

```python
def missing_number(nums):
    n = len(nums)
    expected_sum = n * (n + 1) // 2                          # sum of every number from 0 to n
    actual_sum = sum(nums)
    return expected_sum - actual_sum                           # whatever is left over is the missing number


if __name__ == "__main__":
    nums = [3, 0, 1]
    print(missing_number(nums))
```

**java**

```java
public class Main {
    int missingNumber(int[] nums) {
        int n = nums.length;
        long expectedSum = (long) n * (n + 1) / 2;                  // sum of every number from 0 to n
        long actualSum = 0;
        for (int num : nums) actualSum += num;
        return (int) (expectedSum - actualSum);                      // whatever is left over is the missing number
    }

    public static void main(String[] args) {
        int[] nums = {3, 0, 1};
        Main solution = new Main();
        System.out.println(solution.missingNumber(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int missingNumber(vector<int>& nums) {
    long long n = (long long)nums.size();
    long long expectedSum = n * (n + 1) / 2;                     // sum of every number from 0 to n
    long long actualSum = 0;
    for (int num : nums) actualSum += num;
    return (int)(expectedSum - actualSum);                        // whatever is left over is the missing number
}

int main() {
    vector<int> nums = {3, 0, 1};
    cout << missingNumber(nums) << endl;
    return 0;
}
```

### Code walkthrough

- The expected sum is computed directly from the closed form formula, with no loop needed to add up the range 0 to n.
- The actual sum is computed with a single pass over nums, adding up exactly the values that are genuinely present.
- Subtracting the actual sum from the expected sum leaves precisely the one value that never contributed to the actual total, the missing number.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass to compute the actual sum.  
> **Space:** O(1), only the two running sums are kept, no set needed.

---

## 11. Further Optimization: XOR Instead of Sum

The sum formula works, but adding up n numbers can overflow a fixed size integer type when n is very large. XOR sidesteps that entirely: XOR every index from 0 to n minus 1 together with every value in the array, plus n itself. Every present value cancels out with its matching index (since a value XORed with itself is 0), leaving only the missing number, with no risk of overflow since XOR never produces a value larger than the inputs.

### Dry run for nums = [3, 0, 1]

| Step | Running XOR |
|---|---|
| Start with n = 3 | 3 |
| XOR with index 0 and value nums[0] = 3 | 3 xor 0 xor 3 = 0 |
| XOR with index 1 and value nums[1] = 0 | 0 xor 1 xor 0 = 1 |
| XOR with index 2 and value nums[2] = 1 | 1 xor 2 xor 1 = 2 |
| Final result | 2 |

![](../images/missing-number/1784663857681-63750610.png)

*Further optimization: XOR every index and value together, matching pairs cancel out*

**python**

```python
def missing_number(nums):
    result = len(nums)                                      # start with n, the one extra value beyond index range
    for i, num in enumerate(nums):
        result ^= i ^ num                                       # every present value cancels with its matching index
    return result


if __name__ == "__main__":
    nums = [3, 0, 1]
    print(missing_number(nums))
```

**java**

```java
public class Main {
    int missingNumber(int[] nums) {
        int result = nums.length;                                  // start with n, the one extra value beyond index range
        for (int i = 0; i < nums.length; i++) {
            result ^= i ^ nums[i];                                     // every present value cancels with its matching index
        }
        return result;
    }

    public static void main(String[] args) {
        int[] nums = {3, 0, 1};
        Main solution = new Main();
        System.out.println(solution.missingNumber(nums));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int missingNumber(vector<int>& nums) {
    int result = (int)nums.size();                              // start with n, the one extra value beyond index range
    for (int i = 0; i < (int)nums.size(); i++) {
        result ^= i ^ nums[i];                                      // every present value cancels with its matching index
    }
    return result;
}

int main() {
    vector<int> nums = {3, 0, 1};
    cout << missingNumber(nums) << endl;
    return 0;
}
```

### Code walkthrough

- The running result starts at n itself, the one value in the full range 0 to n that has no matching array index to pair with.
- Each iteration XORs in both the current index and the current value, so every genuinely present value ends up paired with, and cancelled by, its own index somewhere across the whole pass.
- Since XOR is its own inverse, every value that is truly present cancels away completely, leaving only the missing number's contribution behind in the final result.

> **Time and Space Complexity**
> 
> **Time:** O(n), the same single pass.  
> **Space:** O(1), and unlike the sum formula, immune to integer overflow regardless of how large n gets.

---

## 12. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (rescan for every candidate) | O(n squared) | O(1) | Not applicable, a single numeric answer with no ordering requirement | Correct, but re-scans the array once per candidate. |
| Optimized (hash set membership) | O(n) | O(n), for the set | Not applicable, a single numeric answer with no ordering requirement | Clear and simple, a solid default answer. |
| Further optimized (sum formula) | O(n) | O(1) | Not applicable, a single numeric answer with no ordering requirement | The most intuitive constant space answer, watch for overflow on very large inputs. |
| Further optimized (XOR) | O(n) | O(1) | Not applicable, a single numeric answer with no ordering requirement | The most robust answer, immune to the overflow risk the sum formula carries. |

---

## 13. Key Takeaways

This problem is a good showcase of three genuinely different constant or linear space tricks for the same result: hashing for clarity, a sum formula for simplicity, and XOR for robustness against overflow.

### Common Mistakes

- Forgetting that the range to check is 0 to n inclusive, not 0 to n minus 1.
- Using the sum formula with a data type too small to hold the sum for large inputs, reintroducing the overflow risk the XOR trick was meant to avoid.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single element array | The missing number is either 0 or 1. |
| The missing number being 0 itself, or being n itself | Both are handled by the sum and XOR approaches without special casing. |

### Interview Tips

Lead with the sum formula since it is the most intuitive O(1) space approach, then mention XOR as a follow up when asked about overflow safety for very large inputs.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid extra space"**, think: the sum formula needs only two running totals, no hash set.  
> If the interviewer says **"what about integer overflow"**, think: XOR achieves the same cancellation as the sum formula without ever risking overflow.  
> If the interviewer says **"why does XOR work here"**, think: every present value pairs with and cancels its own index, leaving only the unmatched missing number behind.

### Interview Follow-up Questions

- Why does XOR never risk overflow the way the sum formula can?
- How would you find the missing number if two numbers, not one, were missing from the range?
- How would this approach change if the array could contain values outside the 0 to n range?
- Can you solve this by sorting the array first, and how does that approach compare in time and space?
- How would you adapt the XOR trick to also work correctly if duplicate values were allowed in the input?

### Pattern Connections

- Contains Duplicate, whose hash set technique this problem's optimized solution reuses directly, just checking for absence instead of a repeat.
- Single Number, which reuses this exact XOR cancellation idea in its purest form, every value that appears twice cancels out, leaving only the one that appears once.
- Any problem comparing an array against a fully known expected set or range, where a closed form sum or an XOR accumulator can replace an explicit hash structure.
- Find All Numbers Disappeared in an Array, a closely related variant asking for every missing number instead of just one.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space. Optimized: O(n) time, O(n) space. Further optimized (sum): O(n) time, O(1) space. Further optimized (XOR): O(n) time, O(1) space, immune to overflow.

---

## 14. Final Summary

- **Pattern:** comparing an array against a fully known expected set, using hashing, a closed form sum, or bitwise XOR to find the single value that never showed up.
- **Core Idea:** since the full expected range 0 to n is known in advance, the missing value can be found by hashing every present value, by subtracting the actual sum from the closed form expected sum, or by XORing every index and value together so present values cancel out.
- **Time:** O(n squared) for the brute force, O(n) for every optimized version.
- **Space:** O(1) for the brute force, O(n) for the hash set version, O(1) for both the sum and XOR versions.
- **Most Important Observation:** when the full expected set is known in advance, two running numbers, or one running XOR, can replace tracking every individual value.
- **Interview Difficulty:** easy to write a correct hash set version; knowing both the sum formula and the overflow-safe XOR alternative is what shows real depth.
- **One line memory trick:** expected sum minus actual sum, or XOR every index and value together, either way present values cancel out.

---

# Practice in the code editor

## Problem

Given an array nums containing n distinct numbers in the range [0, n], return the only number in the range that is missing from the array.

The range [0, n] contains n + 1 integers, and nums holds exactly n of them with no repeats, so exactly one value from 0 to n is absent. Note that the missing number can be 0 itself or n itself. The elements of nums are not given in any particular order.

Follow up: Could you implement a solution using only O(1) extra space complexity and O(n) runtime complexity?

Input format: The first line contains an integer n, the length of nums. The second line contains n space-separated distinct integers, the elements of nums.

Output format: Print a single integer: the number in the range [0, n] that does not appear in nums.

## Examples

**Example 1**

```
Input:  nums = [3,0,1]
Output: 2
```

n = 3 since there are 3 numbers, so all numbers are in the range [0,3]. 2 is the missing number in the range since it does not appear in nums.
**Example 2**

```
Input:  nums = [0,1]
Output: 2
```

n = 2 since there are 2 numbers, so all numbers are in the range [0,2]. 2 is the missing number in the range since it does not appear in nums.
**Example 3**

```
Input:  nums = [9,6,4,2,3,5,7,0,1]
Output: 8
```

n = 9 since there are 9 numbers, so all numbers are in the range [0,9]. 8 is the missing number in the range since it does not appear in nums.

## Constraints

- `n == nums.length`
- `1 <= n <= 10^4`
- `0 <= nums[i] <= n`
- `All the numbers of nums are unique`

## Hints

<details><summary>Hint 1</summary>

The numbers 0 through n should sum to a known, fixed total, computable directly from n with a simple formula.

</details>

<details><summary>Hint 2</summary>

Compare that expected total against the actual sum of the given array; the difference between them is exactly the missing number.

</details>

<details><summary>Hint 3</summary>

This avoids needing any sorting or extra space to track which numbers have been seen.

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
    // Print the one number in [0, n] that is missing from nums.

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
        // Print the one number in [0, n] that is missing from nums.
    }
}

```

**python**

```python
def main():
    n = int(input())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the one number in [0, n] that is missing from nums.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the one number in [0, n] that is missing from nums.

```

## Sample test cases

**Test 1**

Input:

```
3
3 0 1
```

Expected output:

```
2
```
**Test 2**

Input:

```
2
0 1
```

Expected output:

```
2
```
**Test 3**

Input:

```
9
9 6 4 2 3 5 7 0 1
```

Expected output:

```
8
```

