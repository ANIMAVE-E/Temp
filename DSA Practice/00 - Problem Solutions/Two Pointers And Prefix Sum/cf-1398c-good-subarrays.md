# Good Subarrays

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: prefix-sum, hashing, two-pointers · Category: Two Pointers And Prefix Sum

> Count contiguous subarrays whose digit sum equals their length, by shifting every digit down by 1 and counting matching prefix sums with a hashmap.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1398c-good-subarrays  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1398c-good-subarrays

## Problem Statement

Given an array of n digits, each between 0 and 9, a subarray from index l to r is called good if the sum of its elements equals its length, meaning the sum of a_l through a_r equals r minus l plus 1. Count the total number of good subarrays in the array.

![A subarray is good exactly when the sum of its digits equals the number of digits it contains.](../images/cf-1398c-good-subarrays/1786444451359-594536071.png)

*A subarray is good exactly when the sum of its digits equals the number of digits it contains.*

| Field | Detail |
|---|---|
| Problem Summary | Count the number of contiguous subarrays whose element sum equals their length. |
| Input | The array length n, followed by n digits given as a single string. |
| Output | The total count of good subarrays. |
| Constraints | 1 <= n <= 10^5, array elements are digits from 0 to 9, sum of n across all test cases stays bounded. |
| Requirements | A subarray qualifies only when its element sum exactly equals its length. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prefix sums combined with hashmap counting, recognizing that shifting every value by a constant turns a length-based condition into a classic equal-prefix-sum counting problem. |
| Difficulty | Intermediate |
| Tags | Prefix Sum, Hashing, Two Pointers |
| Interview Focus | Transforming a sum-equals-length condition into a zero-sum condition, then counting pairs of equal prefix sums efficiently with a hashmap. |

---

## Understand the Problem

A subarray's sum equaling its length can be rewritten by subtracting 1 from every element in that subarray, turning the condition into the transformed sum being exactly 0. Since a subarray's transformed sum is the difference between 2 prefix sums of the transformed array, a good subarray corresponds exactly to a pair of positions where the prefix sum of the transformed array takes the same value at both ends.

> **A Simple Way to Picture This**
> 
> Picture replacing every digit d with d minus 1, then walking through the array while keeping a running total, and noticing that any 2 points where this running total repeats the exact same value mark the boundaries of a good subarray.

---

## Understand with Examples

### Example: digits "120"

Subtracting 1 from each digit gives the transformed array 0, 1, negative 1. The prefix sums, starting from 0 before any elements, are 0, 0, 1, 0. The value 0 appears 3 times among these 4 prefix sums, at positions 0, 1, and 3, giving 3 pairs, matching the 3 good subarrays found directly: the single digit 1, the pair 2 and 0, and the full array 1, 2, 0.

![Subtracting 1 from every digit turns the sum-equals-length condition into a zero-sum condition, tracked through prefix sums.](../images/cf-1398c-good-subarrays/1786444453262-327327631.png)

*Subtracting 1 from every digit turns the sum-equals-length condition into a zero-sum condition, tracked through prefix sums.*

### Example: digits "600005"

The transformed array becomes 5, negative 1, negative 1, negative 1, negative 1, 4. The prefix sums are 0, 5, 4, 3, 2, 1, 5. The value 5 appears twice, at positions 1 and 6, giving exactly 1 pair, matching the answer of 1 good subarray, spanning positions 2 through 6.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: subtracting 1 from every digit turns the condition sum equals length into the simpler condition transformed sum equals 0.  
>   
> Observation 2: the transformed sum of any subarray equals the difference between the prefix sum just after its right end and the prefix sum just before its left end.  
>   
> Observation 3: this difference is 0 exactly when these 2 prefix sums are equal, meaning every pair of positions sharing the same prefix sum value marks a good subarray.  
>   
> Observation 4: counting how many times each prefix sum value has appeared so far, using a hashmap, lets every new position contribute its matching pair count instantly.

![Every pair of positions sharing the same prefix sum value marks the boundaries of exactly 1 good subarray.](../images/cf-1398c-good-subarrays/1786444454809-275468851.png)

*Every pair of positions sharing the same prefix sum value marks the boundaries of exactly 1 good subarray.*

This turns the problem into 1 scan through the array, maintaining a running prefix sum and a hashmap counting how many times each value has occurred.

---

## Brute Force Solution

A brute force approach might check every possible subarray directly, recomputing its sum from scratch each time, and counting how many satisfy the sum-equals-length condition.

### Step by step algorithm

- For each possible starting index of a subarray.
- Extend the subarray 1 element at a time, accumulating its running sum.
- At each extension, check whether the running sum equals the current subarray's length.
- Increment a counter whenever this condition holds.
- Return the total counter value after checking every possible subarray.

![Recomputing the sum from scratch for every possible subarray repeats work that a prefix sum approach would avoid.](../images/cf-1398c-good-subarrays/1786444456421-628506565.png)

*Recomputing the sum from scratch for every possible subarray repeats work that a prefix sum approach would avoid.*

**python**

```python
def brute_force(a):
    n = len(a)
    count = 0
    for i in range(n):
        total = 0
        for j in range(i, n):
            total += a[j]
            if total == j - i + 1:
                count += 1
    return count
```

**java**

```java
static long bruteForce(int[] a) {
    int n = a.length;
    long count = 0;
    for (int i = 0; i < n; i++) {
        int total = 0;
        for (int j = i; j < n; j++) {
            total += a[j];
            if (total == j - i + 1) count++;
        }
    }
    return count;
}
```

**cpp**

```cpp
long long bruteForce(vector<int>& a) {
    int n = a.size();
    long long count = 0;
    for (int i = 0; i < n; i++) {
        int total = 0;
        for (int j = i; j < n; j++) {
            total += a[j];
            if (total == j - i + 1) count++;
        }
    }
    return count;
}
```

### Why the code is written this way

- Every possible subarray is checked directly, matching the problem's exact counting requirement.
- The running sum is accumulated incrementally within each starting index's inner loop.
- This approach correctly counts every good subarray, but repeats overlapping summation work across many different starting indices.

---

## Analyze the Brute Force

Since every possible starting index triggers its own inner scan, this approach takes time proportional to n squared in the worst case, which becomes far too slow once n reaches up to 10^5, especially since the sum-equals-length condition can be reduced to a much simpler equal-prefix-sum counting problem.

> **Time and Space Complexity**
> 
> Time: O(n^2) in the worst case, from the nested scan over every starting index.  
> Space: O(1), beyond the input array itself.

This motivates transforming the condition using prefix sums, then counting matching pairs with a single hashmap pass.

---

## Optimize the Solution

Subtract 1 from every digit, then scan through the array once, maintaining a running prefix sum and a hashmap counting how many times each prefix sum value has occurred so far. At each step, add the current count for the running prefix sum's value to the answer, then increment that count.

![A single pass with a running prefix sum and a hashmap replaces recomputing the sum from scratch for every subarray.](../images/cf-1398c-good-subarrays/1786444458535-632674381.png)

*A single pass with a running prefix sum and a hashmap replaces recomputing the sum from scratch for every subarray.*

- Read the array of digits.
- Initialize a hashmap with the value 0 already counted once, representing the empty prefix before any elements.
- Initialize a running prefix sum to 0 and an answer counter to 0.
- For each element, subtract 1 from it and add the result to the running prefix sum.
- Add the hashmap's current count for this prefix sum value to the answer.
- Increment the hashmap's count for this prefix sum value.
- Output the final answer after the scan completes.

---

## Optimized Solution

### Dry run for digits "11011"

Subtracting 1 from each digit gives 0, 0, negative 1, 0, 0. Starting with the hashmap holding value 0 counted once, the running prefix sum progresses through 0, 0, negative 1, negative 1, 0, adding to the answer at each step based on how many times that value has already appeared. Working through all 5 positions accumulates a total of 6 good subarrays, matching the expected answer.

### Why This Works

Since a subarray's transformed sum equals the difference between the prefix sum right after its end and the prefix sum right before its start, a transformed sum of exactly 0 means these 2 prefix sums are equal. Counting, for every new position's prefix sum value, how many earlier positions already shared that exact value, directly counts every valid pair of endpoints, which corresponds exactly to every good subarray, and maintaining this count incrementally through a hashmap keeps the entire scan linear.

### Code walkthrough

**python**

```python
def solve(digits):
    freq = {0: 1}
    prefix = 0
    answer = 0
    for ch in digits:
        prefix += int(ch) - 1
        answer += freq.get(prefix, 0)
        freq[prefix] = freq.get(prefix, 0) + 1
    return answer
```

**java**

```java
static long solve(String digits) {
    Map<Integer, Integer> freq = new HashMap<>();
    freq.put(0, 1);
    int prefix = 0;
    long answer = 0;
    for (char ch : digits.toCharArray()) {
        prefix += (ch - '0') - 1;
        answer += freq.getOrDefault(prefix, 0);
        freq.put(prefix, freq.getOrDefault(prefix, 0) + 1);
    }
    return answer;
}
```

**cpp**

```cpp
long long solve(string digits) {
    unordered_map<int,int> freq;
    freq[0] = 1;
    int prefix = 0;
    long long answer = 0;
    for (char ch : digits) {
        prefix += (ch - '0') - 1;
        answer += freq[prefix];
        freq[prefix]++;
    }
    return answer;
}
```

---

## Further Optimization (If Possible)

Since every digit must be examined at least once to update the running prefix sum and query the hashmap, this single pass already runs in the fastest possible time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every digit must be processed at least once to correctly update the running prefix sum, so no approach can examine fewer than n digits.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every subarray directly) | O(n^2) | O(1) beyond input | Too slow for the given constraints, though simple to reason about. |
| Prefix sum with hashmap counting | O(n) | O(n), for the hashmap | The expected and correct approach, exploiting the equal-prefix-sum reduction directly. |

---

## Key Takeaways

The core idea is that a sum-equals-length condition can always be reduced to a zero-sum condition through a simple constant shift, after which counting matching subarrays becomes a classic equal-prefix-sum counting problem solvable with a single pass and a hashmap.

### Common Mistakes

- Forgetting to initialize the hashmap with the prefix sum value 0 counted once, missing subarrays that start from the very beginning of the array.
- Applying the shift, subtracting 1, inconsistently, or forgetting to apply it at all before computing prefix sums.
- Adding the hashmap count to the answer after incrementing it instead of before, effectively counting a position as matching itself.
- Using a fixed-size array instead of a hashmap when prefix sums can be negative, causing indexing errors.

### Edge Cases

| Case | Detail |
|---|---|
| Every digit equal to 1 | Correctly handled, since every possible subarray then automatically satisfies the sum-equals-length condition. |
| Every digit equal to 0 | Correctly handled, since no subarray can ever have a positive sum here, giving 0 good subarrays. |
| A single digit array | Correctly handled, since the scan simply checks whether that 1 digit equals 1. |
| Large runs of repeated digits | Correctly handled, since the running prefix sum and hashmap update correctly regardless of local repetition. |

### Interview Tips

This problem rewards recognizing that a sum-equals-length condition is really a disguised zero-sum condition, unlocking the standard prefix sum plus hashmap counting technique. Clearly explaining why equal prefix sums correspond exactly to zero-sum subarrays demonstrates strong prefix sum reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the target sum were some other function of length, not exactly the length itself, think about how a different constant shift could still reduce it to a zero-sum condition.  
>   
> If they say what if you needed to list the actual good subarrays, not just count them, think about storing lists of positions for each prefix sum value instead of just counts.  
>   
> If they say can you handle updates to individual digits efficiently, think about how a hashmap-based approach would need to be replaced with a different incremental data structure.

### Interview Follow up Questions

- How would this approach change if the target were sum equals length plus some fixed constant instead of exactly the length?
- How would you modify the solution to list the actual good subarrays instead of only counting them?
- What would change if digits could be updated one at a time between queries?
- How would you adapt this approach if array elements were not bounded digits but arbitrary integers?

### Pattern Connections

- Prefix sums combined with hashmap counting, a recurring technique whenever counting subarrays satisfying a sum-based condition is required.
- Constant shifts to simplify conditions, a widely useful idea whenever a length-based or count-based condition can be reduced to a zero-sum condition.
- Counting equal prefix sum pairs, a common theme whenever a subarray sum condition reduces to comparing 2 prefix values directly.

> **Complexity Summary**
> 
> The prefix sum with hashmap counting approach runs in O(n) time, using O(n) space for the hashmap.

---

## Final Summary

- Pattern: prefix sums combined with hashmap counting after a constant shift.
- Core Idea: subtracting 1 from every digit turns sum equals length into a zero-sum condition, counted through matching prefix sum pairs.
- Time: O(n), from 1 scan through the array with hashmap lookups.
- Space: O(n), for the hashmap of prefix sum counts.
- Most Important Observation: every pair of positions sharing the same prefix sum value marks exactly 1 good subarray.
- Interview Difficulty: intermediate, a clean application of the prefix sum plus hashmap counting pattern.
- One line memory trick: shift every digit down by 1, then count matching prefix sums with a hashmap.

---

# Practice in the code editor

## Problem

You are given an array a_1, a_2, ..., a_n consisting of integers from 0 to 9. A subarray a_l, a_(l+1), ..., a_r is called good if the sum of its elements is equal to its length, that is, a_l + a_(l+1) + ... + a_r = r - l + 1.

For example, if a = [1,2,0], then there are 3 good subarrays: [1] (from 1 to 1), [2,0] (from 2 to 3) and [1,2,0] (from 1 to 3).

Count the number of good subarrays of a. Subarrays at different positions are counted separately even if they contain the same values.

Notes:
- Subtracting 1 from every element turns the condition into "the subarray sum is 0", which can be counted with prefix sums.
- The answer can exceed the range of a 32 bit integer.
- The original Codeforces problem has several test cases; this version reads a single array.

Input format:
The first line contains an integer n. The second line contains a string of n digits; the i-th digit is a_i.

Output format:
Print a single integer, the number of good subarrays.

## Examples

**Example 1**

```
Input:  n = 3, a = [1,2,0]
Output: 3
```

The good subarrays are [1], [2,0] and [1,2,0]: each has a sum equal to its length.
**Example 2**

```
Input:  n = 5, a = [1,1,0,1,1]
Output: 6
```

Each of the four single 1s is good, and [1,1] at positions 1 to 2 and 4 to 5 are good. Subarrays containing the 0 have a sum smaller than their length. Total 6.
**Example 3**

```
Input:  n = 6, a = [6,0,0,0,0,5]
Output: 1
```

Only [0,0,0,0,5] (positions 2 to 6) has a sum equal to its length 5. Total 1.

## Constraints

- `1 <= n <= 10^5`
- `Each a_i is a digit from 0 to 9`

## Hints

<details><summary>Hint 1</summary>

Subtract 1 from every digit; a good subarray becomes one whose transformed sum is 0.

</details>

<details><summary>Hint 2</summary>

A zero-sum subarray corresponds to 2 equal prefix sums at its boundaries.

</details>

<details><summary>Hint 3</summary>

Use a hashmap to count how many times each prefix sum value has occurred so far.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        string s;
        cin >> s;

        // Write your solution here.
    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            String s = sc.next();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        s = input().strip()

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let i = 0; i < t; i++) {
  const n = parseInt(lines[idx++]);
  const s = lines[idx++];

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
3
120
```

Expected output:

```
3
```
**Test 2**

Input:

```
5
11011
```

Expected output:

```
6
```
**Test 3**

Input:

```
6
600005
```

Expected output:

```
1
```

