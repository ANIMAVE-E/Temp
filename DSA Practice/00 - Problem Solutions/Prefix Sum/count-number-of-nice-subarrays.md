# Count Number of Nice Subarrays

Difficulty: **Intermediate** · Level 3 · 10 min read · Tags: prefix-sum, hash-table · Category: Prefix Sum

> Brute force to optimized: recounting odd numbers in every subarray directly versus reducing to parities and applying the Subarray Sum Equals K prefix-sum-plus-hashmap technique.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/count-number-of-nice-subarrays  
Code editor: https://algorithmxlr8.io/solve-dsa/count-number-of-nice-subarrays

## 1. Problem Statement

**Problem Summary:** Given an integer array nums and an integer k, return the number of "nice" subarrays, where a nice subarray is one containing exactly k odd numbers.

![](../images/count-number-of-nice-subarrays/1785400864946-691599845.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums, k |
| Output | The count of subarrays containing exactly k odd numbers |
| Goal | Count without checking every subarray directly |
| Constraints | 1 <= nums.length <= 50000; 1 <= nums[i] <= 10^5; 1 <= k <= nums.length |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Only whether a number is odd or even matters, not its actual value | Replace each number with its parity (1 for odd, 0 for even) |
| "Exactly k odd numbers in a subarray" is now "subarray sums to k" on parities | The classic prefix-sum-plus-hashmap technique from Subarray Sum Equals K |

---

## 3. Understand the Problem

Given nums and k, count every contiguous subarray that contains exactly k odd numbers, regardless of how many even numbers it also contains.

> **Analogy: Counting Stretches With Exactly k Red Marbles**
> 
> Picture a row of marbles, some red (odd) and some blue (even), and needing to count every contiguous stretch of marbles containing exactly k red ones, no matter how many blue marbles are mixed in.

![](../images/count-number-of-nice-subarrays/1785400866877-303466884.png)

*Replacing each number with 0 or 1 turns this into Subarray Sum Equals K*

---

## 4. Understand with Examples

### Example: nums = [1, 1, 2, 1, 1], k = 3

The subarrays [1,1,2,1] and [1,2,1,1] each contain exactly 3 odd numbers, giving a count of 2.

### Example: nums = [2, 2, 2, 1, 2, 2, 1, 2, 2, 2], k = 2

There are 16 subarrays containing exactly 2 odd numbers.

### Edge case: no odd numbers exist and k is positive

If there are fewer than k odd numbers in the entire array, no subarray can qualify, and the count is 0.

---

## 5. How Should We Think?

Before checking every subarray for its odd count, notice that only whether each number is odd or even actually matters, its exact value does not.

> 💡 **Building the Intuition**
> 
> Observation 1: Replacing every odd number with 1 and every even number with 0 turns "exactly k odd numbers in a subarray" into "this subarray of 0s and 1s sums to exactly k."  
>   
> Observation 2: That is exactly the Subarray Sum Equals K problem, solved with a running prefix sum and a hashmap counting how many times each prefix sum has occurred.  
>   
> Observation 3: At each position, the number of valid subarrays ENDING there equals how many earlier prefix sums are exactly k less than the current one.  
>   
> Observation 4: Accumulating that count at every position, while updating the hashmap, gives the total count in one pass.

This leads directly to reusing the prefix-sum-plus-hashmap technique on the sequence of parities instead of the raw numbers.

---

## 6. Brute Force Solution

Check every subarray directly, counting its odd numbers, and tally those with exactly k.

### Step by step algorithm

- For every starting index i and ending index j (i at most j), count the odd numbers in nums[i..j] directly.
- If that count equals k, increment the running total.

![](../images/count-number-of-nice-subarrays/1785400868280-761644273.png)

*Brute force flow: count odd numbers in every subarray directly*

**python**

```python
def number_of_subarrays(nums, k):
    n = len(nums)
    count = 0
    for i in range(n):
        odd = 0
        for j in range(i, n):
            if nums[j] % 2 == 1:
                odd += 1
            if odd == k:                       # recheck the whole subarray's odd count
                count += 1
    return count
```

**java**

```java
public class Main {
    static int numberOfSubarrays(int[] nums, int k) {
        int n = nums.length, count = 0;
        for (int i = 0; i < n; i++) {
            int odd = 0;
            for (int j = i; j < n; j++) {
                if (nums[j] % 2 == 1) odd++;
                if (odd == k) count++;               // recheck the whole subarray
            }
        }
        return count;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numberOfSubarrays(vector<int>& nums, int k) {
    int n = nums.size(), count = 0;
    for (int i = 0; i < n; i++) {
        int odd = 0;
        for (int j = i; j < n; j++) {
            if (nums[j] % 2 == 1) odd++;
            if (odd == k) count++;                   // recheck the whole subarray
        }
    }
    return count;
}
```

### Why the code is written this way

- Every starting index restarts its own odd count and extends outward, checking the count at every ending position.
- No information about parities is shared or reused between different starting points.

---

## 7. Analyze the Brute Force

### Dry run for nums = [1, 1, 2, 1, 1], k = 3

| Start i | Odd count reaches k at end index | Counted |
|---|---|---|
| 0 | end 3 ([1,1,2,1]) | yes |
| 1 | end 4 ([1,2,1,1]) | yes |

> **Time and Space Complexity**
> 
> **Time:** O(n squared), every pair of start and end indices is examined.  
> **Space:** O(1).

**Limitation:** restarting the odd count for every starting index repeats work that a single running prefix count, combined with a hashmap, could share across every position.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why re-scanning per start index is wasteful: only the DIFFERENCE in odd count between two positions determines whether the subarray between them is nice, and that difference can be derived from two running counts instead of a fresh scan.  
>   
> What is the exact condition: a subarray from index i plus 1 to j is nice exactly when the running odd count up to j minus the running odd count up to i equals k.  
>   
> How to count this efficiently: as the running count grows one position at a time, look up how many earlier positions had a running count equal to (current count minus k), using a hashmap, and add that to the answer.  
>   
> The core idea: maintain a running count of odd numbers, and a hashmap of how many times each running count value has occurred so far, exactly the Subarray Sum Equals K technique applied to parities.

Maintain a running count of odd numbers seen so far, and a hashmap mapping each running count value to how many times it has occurred, starting with count 0 occurring once (before any elements). At each position, add the hashmap's entry for (current count minus k) to the answer, then record the current count in the hashmap.

---

## 9. Optimized Solution

### Dry run for nums = [1, 1, 2, 1, 1], k = 3

| Position | Running odd count | Lookup (count - k) | Answer added | Hashmap after |
|---|---|---|---|---|
| start | 0 | - | - | {0: 1} |
| nums[0]=1 | 1 | 1-3=-2 (not found) | 0 | {0:1, 1:1} |
| nums[1]=1 | 2 | 2-3=-1 (not found) | 0 | {0:1, 1:1, 2:1} |
| nums[2]=2 | 2 | 2-3=-1 (not found) | 0 | {0:1, 1:1, 2:2} |
| nums[3]=1 | 3 | 3-3=0 (found once) | 1 | {0:1, 1:1, 2:2, 3:1} |
| nums[4]=1 | 4 | 4-3=1 (found once) | 1 (total 2) | {... 4:1} |

![](../images/count-number-of-nice-subarrays/1785400869767-937842071.png)

*Optimized flow: running count plus a hashmap, the Subarray Sum Equals K technique*

**python**

```python
def number_of_subarrays(nums, k):
    count = {0: 1}                       # running-count value -> how many times seen
    odd, result = 0, 0
    for x in nums:
        odd += x % 2                       # running count of odd numbers so far
        result += count.get(odd - k, 0)    # subarrays ending here with exactly k odds
        count[odd] = count.get(odd, 0) + 1
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static int numberOfSubarrays(int[] nums, int k) {
        Map<Integer, Integer> count = new HashMap<>();
        count.put(0, 1);
        int odd = 0, result = 0;
        for (int x : nums) {
            odd += x % 2;                             // running count of odd numbers so far
            result += count.getOrDefault(odd - k, 0);   // subarrays ending here with exactly k odds
            count.merge(odd, 1, Integer::sum);
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numberOfSubarrays(vector<int>& nums, int k) {
    unordered_map<int,int> count;
    count[0] = 1;
    int odd = 0, result = 0;
    for (int x : nums) {
        odd += x % 2;                                  // running count of odd numbers so far
        auto it = count.find(odd - k);
        if (it != count.end()) result += it->second;    // subarrays ending here with exactly k odds
        count[odd]++;
    }
    return result;
}
```

### Why This Works

A subarray is nice exactly when the running odd count at its end minus the running odd count just before its start equals k. Recording every running count seen so far in a hashmap lets each new position immediately find how many earlier starting points make the difference equal exactly k, adding all of them to the answer in one lookup.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass with O(1) average hashmap operations.  
> **Space:** O(n), for the hashmap of running counts.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (recount odd numbers per subarray) | O(n squared) | O(1) | Correct, but repeats counting work across overlapping subarrays. |
| Optimized (prefix count plus hashmap) | O(n) | O(n) | The expected answer, directly reuses the Subarray Sum Equals K technique. |

---

## 11. Key Takeaways

The key insight is recognizing that "exactly k odd numbers" is the same shape as "subarray sums to k," once every number is reduced to just its parity, turning this into a direct application of the prefix-sum-plus-hashmap technique.

### Common Mistakes

- Not recognizing the reduction to parities and instead trying to track odd/even values directly in a more complicated way.
- Forgetting to seed the hashmap with count 0 occurring once, which represents the empty prefix before any elements.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k is larger than the total number of odd numbers in nums | The count is 0. |
| All numbers are even | Only k = 0 could match, since there are no odd numbers at all. |

### Interview Tips

Explicitly stating the reduction, "replace each number with its parity, then this is Subarray Sum Equals K," is the fastest way to show this problem was recognized as a variant of a well-known pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"does this remind you of another problem"**, think: reduce numbers to their parity, and this becomes Subarray Sum Equals K.

### Interview Follow-up Questions

- How would you count subarrays with AT MOST k odd numbers instead of exactly k?
- Can you adapt this same technique to count subarrays with exactly k numbers divisible by some other value m?

### Pattern Connections

- Subarray Sum Equals K, the direct parent pattern this problem reduces to.
- Any "exactly k of some property" counting problem that can be reduced to a 0/1 running sum.

> **Complexity Summary**
> 
> The brute force runs in O(n squared) time and O(1) space. The optimized prefix-count-plus-hashmap approach runs in O(n) time and O(n) space.

---

## 12. Final Summary

- **Pattern:** reduce to parities, then apply the Subarray Sum Equals K prefix-sum-plus-hashmap technique.
- **Core Idea:** a subarray has exactly k odd numbers exactly when the difference between two running odd-counts equals k, countable with a hashmap in one pass.
- **Time:** O(n squared) for the brute force, O(n) for the optimized approach.
- **Space:** O(1) for the brute force, O(n) for the optimized hashmap.
- **Most Important Observation:** only the parity of each number matters, reducing this directly to a well-known prefix-sum pattern.
- **Interview Difficulty:** straightforward once the reduction to Subarray Sum Equals K is recognized.
- **One line memory trick:** parity plus a hashmap, exactly Subarray Sum Equals K in disguise.

---

# Practice in the code editor

## Problem

Given an array of integers nums and an integer k. A continuous subarray is called nice if there are k odd numbers on it.

Return the number of nice sub-arrays.

Notes:
- A subarray is a contiguous non-empty part of the array. Subarrays are counted by their start and end positions, so equal looking subarrays at different positions count separately.
- A nice subarray must contain exactly k odd numbers. It may contain any number of even numbers.

Input format: the first line contains two integers n and k. The second line contains the n integers of nums separated by spaces.

Output format: print a single integer, the number of nice subarrays.

## Examples

**Example 1**

```
Input:  nums = [1,1,2,1,1], k = 3
Output: 2
```

The only sub-arrays with 3 odd numbers are [1,1,2,1] and [1,2,1,1].
**Example 2**

```
Input:  nums = [2,4,6], k = 1
Output: 0
```

There are no odd numbers in the array.
**Example 3**

```
Input:  nums = [2,2,2,1,2,2,1,2,2,2], k = 2
Output: 16
```

Every nice subarray must contain both 1s. It can start at any of the 4 positions up to and including the first 1, and end at any of the 4 positions from the second 1 onward, giving 4 * 4 = 16 subarrays.

## Constraints

- `1 <= nums.length <= 50000`
- `1 <= nums[i] <= 10^5`
- `1 <= k <= nums.length`

## Hints

<details><summary>Hint 1</summary>

Replace each number with 1 if odd, 0 if even; the problem becomes counting subarrays that sum to k.

</details>

<details><summary>Hint 2</summary>

Maintain a running count of odd numbers and a hashmap of how many times each running count has occurred.

</details>

<details><summary>Hint 3</summary>

At each position, add the hashmap entry for (running count minus k) to the answer.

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
    // Print the number of subarrays containing exactly k odd numbers.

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
        // Print the number of subarrays containing exactly k odd numbers.
    }
}

```

**python**

```python
def main():
    n, k = map(int, input().split())
    nums = list(map(int, input().split()))

    # Write your solution here.
    # Print the number of subarrays containing exactly k odd numbers.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, k] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the number of subarrays containing exactly k odd numbers.

```

## Sample test cases

**Test 1**

Input:

```
5 3
1 1 2 1 1
```

Expected output:

```
2
```
**Test 2**

Input:

```
10 2
2 2 2 1 2 2 1 2 2 2
```

Expected output:

```
16
```

