# Number of Longest Increasing Subsequence

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: dynamic programming, arrays, longest increasing subsequence · Category: Dynamic Programming

> Brute force to optimized: listing every subsequence versus an O(n^2) dynamic programming pass that tracks both the best length and its count at each index.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-longest-increasing-subsequence  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-longest-increasing-subsequence

## 1. Problem Statement

**Problem Summary:** Given an integer array nums, count how many strictly increasing subsequences have the maximum possible length. Subsequences that use different positions are counted separately, even if their values are the same.

| Aspect | Detail |
|---|---|
| Input | An integer array nums with 1 to 2000 elements |
| Output | The number of longest strictly increasing subsequences |
| Key Insight | Next to the best length ending at each index, also store how many subsequences reach that length |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Longest increasing subsequence" | The classic LIS dynamic programming over end positions |
| "Number of" optimal answers | Carry a count array next to the length array |
| n up to 2000 | An O(n^2) double loop is fast enough |

---

## 3. Understand the Problem

For each position i, ask two questions: what is the longest strictly increasing subsequence that ends exactly at nums[i], and in how many ways can we build one of that length? Any such subsequence is either nums[i] alone, or a longest subsequence ending at some earlier index j with nums[j] < nums[i], followed by nums[i]. Once we know the best length and the count at every index, the answer is the total count over the indices whose length equals the overall maximum.

> **Analogy: Counting the Tallest Staircases**
> 
> Imagine building staircases from numbered blocks laid out in a row, where each step must be higher than the one before and you may only move to the right. On every block you stick a note with two numbers: the tallest staircase that can end on this block, and how many different staircases reach that height. A new block only has to read the notes of the lower blocks to its left.

---

## 4. Understand with Examples

### Example: nums = [1,3,5,4,7]

The longest increasing subsequences have length 4: [1,3,5,7] and [1,3,4,7]. Both end at 7, which receives one way through 5 and one way through 4, so the answer is 2.

### Example: nums = [2,2,2,2,2]

Equal values cannot follow each other because the subsequence must be strictly increasing. The longest length is 1 and each of the 5 positions forms its own subsequence, so the answer is 5.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Every increasing subsequence ending at i is either nums[i] alone or an increasing subsequence ending at some j < i with nums[j] < nums[i], extended by nums[i].  
>   
> Observation 2: If the best length ending at j is L, extending it gives length L + 1 at i, and each of the count[j] ways stays a different subsequence.  
>   
> Observation 3: Several different j can give the same best length at i, so their counts must be added together, not replaced.

So one array of lengths and one array of counts, both filled from left to right, are enough to answer the question.

---

## 6. Brute Force Solution

Generate every subsequence with a recursive choice at each index: skip it, or take it if it is larger than the last value taken. At the end of each path, compare the length with the best length seen so far. A longer one resets the count to 1 and an equal one adds 1.

**python**

```python
def find_number_of_lis(nums):
    n = len(nums)
    best = [0, 0]

    def dfs(i, last, length):
        if i == n:
            if length > best[0]:
                best[0], best[1] = length, 1
            elif length == best[0]:
                best[1] += 1
            return
        dfs(i + 1, last, length)
        if nums[i] > last:
            dfs(i + 1, nums[i], length + 1)

    dfs(0, float("-inf"), 0)
    return best[1]
```

**java**

```java
class Solution {
    private int bestLen = 0;
    private int bestCount = 0;

    private void dfs(int[] nums, int i, long last, int length) {
        if (i == nums.length) {
            if (length > bestLen) {
                bestLen = length;
                bestCount = 1;
            } else if (length == bestLen) {
                bestCount++;
            }
            return;
        }
        dfs(nums, i + 1, last, length);
        if (nums[i] > last) dfs(nums, i + 1, nums[i], length + 1);
    }

    public int findNumberOfLIS(int[] nums) {
        dfs(nums, 0, Long.MIN_VALUE, 0);
        return bestCount;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    int bestLen = 0;
    int bestCount = 0;

    void dfs(vector<int>& nums, int i, long long last, int length) {
        if (i == (int)nums.size()) {
            if (length > bestLen) {
                bestLen = length;
                bestCount = 1;
            } else if (length == bestLen) {
                bestCount++;
            }
            return;
        }
        dfs(nums, i + 1, last, length);
        if (nums[i] > last) dfs(nums, i + 1, nums[i], length + 1);
    }
public:
    int findNumberOfLIS(vector<int>& nums) {
        dfs(nums, 0, LLONG_MIN, 0);
        return bestCount;
    }
};
```

### Why the code is written this way

- Each index has two branches, take or skip, so every subsequence is visited exactly once.
- Taking is only allowed when the value is strictly larger than the last one taken, so only strictly increasing subsequences are built.
- Keeping the best length and its count together means one walk over all the leaves gives the answer.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(2^n), because every subset of positions is explored.  
> **Space:** O(n) for the recursion stack.

**Limitation:** with n up to 2000 there are 2^2000 subsequences. The search also repeats the same work again and again, because the best way to continue after index i does not depend on how we reached it.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Turn the search around and look at where each subsequence ends. Let length[i] be the length of the longest increasing subsequence ending at index i and count[i] the number of them. Start every index with length 1 and count 1 (the element alone). For every j  length[i], we found a longer way, so set length[i] = length[j] + 1 and count[i] = count[j]; if length[j] + 1 == length[i], we found more ways of the same best length, so add count[j] to count[i]. Finally let L be the largest length and add up count[i] for every i with length[i] == L.

Pairing the classic LIS length array with a count array turns an exponential search into an O(n^2) double loop.

---

## 9. Optimized Solution

### Dry run for nums = [1,3,5,4,7]

| i | nums[i] | Best predecessors | length[i] | count[i] |
|---|---|---|---|---|
| 0 | 1 | none | 1 | 1 |
| 1 | 3 | j = 0 (value 1) | 2 | 1 |
| 2 | 5 | j = 1 (value 3) | 3 | 1 |
| 3 | 4 | j = 1 (value 3) | 3 | 1 |
| 4 | 7 | j = 2 (value 5) and j = 3 (value 4), both with length 3 | 4 | 1 + 1 = 2 |
| Answer |  | maximum length 4 appears only at i = 4 | 4 | 2 |

**python**

```python
def find_number_of_lis(nums):
    n = len(nums)
    length = [1] * n
    count = [1] * n
    for i in range(n):
        for j in range(i):
            if nums[j] < nums[i]:
                if length[j] + 1 > length[i]:
                    length[i] = length[j] + 1
                    count[i] = count[j]
                elif length[j] + 1 == length[i]:
                    count[i] += count[j]
    longest = max(length)
    return sum(c for l, c in zip(length, count) if l == longest)
```

**java**

```java
class Solution {
    public int findNumberOfLIS(int[] nums) {
        int n = nums.length;
        int[] length = new int[n];
        int[] count = new int[n];
        int longest = 0;
        for (int i = 0; i < n; i++) {
            length[i] = 1;
            count[i] = 1;
            for (int j = 0; j < i; j++) {
                if (nums[j] < nums[i]) {
                    if (length[j] + 1 > length[i]) {
                        length[i] = length[j] + 1;
                        count[i] = count[j];
                    } else if (length[j] + 1 == length[i]) {
                        count[i] += count[j];
                    }
                }
            }
            longest = Math.max(longest, length[i]);
        }
        int answer = 0;
        for (int i = 0; i < n; i++) {
            if (length[i] == longest) answer += count[i];
        }
        return answer;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int findNumberOfLIS(vector<int>& nums) {
        int n = nums.size();
        vector<int> length(n, 1), count(n, 1);
        int longest = 0;
        for (int i = 0; i < n; i++) {
            for (int j = 0; j < i; j++) {
                if (nums[j] < nums[i]) {
                    if (length[j] + 1 > length[i]) {
                        length[i] = length[j] + 1;
                        count[i] = count[j];
                    } else if (length[j] + 1 == length[i]) {
                        count[i] += count[j];
                    }
                }
            }
            longest = max(longest, length[i]);
        }
        int answer = 0;
        for (int i = 0; i < n; i++) {
            if (length[i] == longest) answer += count[i];
        }
        return answer;
    }
};
```

### Why This Works

Every longest increasing subsequence ending at i of length at least 2 has exactly one second to last index j, with nums[j] < nums[i] and length[j] = length[i] - 1. Grouping those subsequences by j shows that count[i] is the sum of count[j] over exactly those j, which is what the update rule builds: a strictly longer option throws away the counts of shorter options, and an equal option adds to them. Since j < i, length[j] and count[j] are final before i is processed. Each longest subsequence of the whole array ends at exactly one index whose length equals the maximum, so summing those counts counts each one exactly once.

> **Time and Space Complexity**
> 
> **Time:** O(n^2), from the double loop over i and j.  
> **Space:** O(n) for the two arrays.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Enumerate all subsequences | O(2^n) | O(n) | Only to explain what is being counted. |
| Length and count DP | O(n^2) | O(n) | Recommended: the expected interview answer. |
| Fenwick or segment tree over values | O(n log n) | O(n) | Strong follow up for much larger n. |

---

## 11. Key Takeaways

When a problem asks for the number of optimal solutions, keep the usual DP for the optimal value and add a count next to it. A strictly better value replaces the count, and an equal value adds to it.

### Common Mistakes

- Adding count[j] even when length[j] + 1 is smaller than the current length[i].
- Returning the count of the last index, or of a single index, instead of summing over every index that reaches the maximum length.
- Using nums[j] <= nums[i], which lets equal values into a strictly increasing subsequence.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single element | 1. |
| All values equal | n, since every element alone is a longest subsequence. |
| Strictly increasing array | 1, the whole array. |

### Interview Tips

Write the plain LIS length DP first and say out loud that you will now carry a count next to it. Then explain the two cases, strictly longer replaces and equal adds, using [1,3,5,4,7] where 7 receives one way through 5 and one way through 4.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"n is now 10^5"**, think: compress the values and use a Fenwick tree or segment tree whose nodes store the pair (best length, count) for a range of values, so each index queries all smaller values in O(log n).

### Interview Follow-up Questions

- How would you reach O(n log n) with a Fenwick tree that stores (length, count) pairs?
- How would you print one of the longest increasing subsequences, not just count them?
- What changes if the subsequence only has to be non decreasing?

### Pattern Connections

- Longest Increasing Subsequence (the length only version).
- Russian Doll Envelopes (LIS after sorting by two keys).
- Largest Divisible Subset (the same end position DP with a different link rule).

> **Complexity Summary**
> 
> Enumerating subsequences is O(2^n); the length and count DP is O(n^2) time and O(n) space, and a Fenwick tree brings it down to O(n log n).

---

## 12. Final Summary

- **Pattern:** LIS dynamic programming with counting.
- **State:** length[i] and count[i] for subsequences ending at i.
- **Rule:** longer replaces the count, equal adds to it.
- **Time:** O(n^2); **Space:** O(n).

---

# Practice in the code editor

## Problem

Given an integer array nums, return the number of longest increasing subsequences.

Notice that the sequence has to be strictly increasing.

A subsequence is obtained by deleting some (possibly zero) elements of nums without changing the order of the remaining elements. It is strictly increasing when every element is larger than the element before it, so equal values can never be next to each other in it.

First find the largest length that any strictly increasing subsequence can have, then count how many subsequences reach that length. Two subsequences are different when they use a different set of positions, even if the values they contain are the same.

Input format: the first line is n. The second line has the n values of nums.

Output format: a single integer, the number of longest strictly increasing subsequences.

## Examples

**Example 1**

```
Input:  nums = [1,3,5,4,7]
Output: 2
```

The two longest increasing subsequences are [1, 3, 4, 7] and [1, 3, 5, 7].
**Example 2**

```
Input:  nums = [2,2,2,2,2]
Output: 5
```

The length of the longest increasing subsequence is 1, and there are 5 increasing subsequences of length 1, so output 5.

## Constraints

- `1 <= nums.length <= 2000`
- `-10^6 <= nums[i] <= 10^6`
- `The answer is guaranteed to fit inside a 32-bit integer.`

## Hints

<details><summary>Hint 1</summary>

First solve the easier problem: for every index i, find the length of the longest increasing subsequence that ends exactly at i.

</details>

<details><summary>Hint 2</summary>

Next to that length, keep count[i], the number of increasing subsequences of that best length that end at i.

</details>

<details><summary>Hint 3</summary>

For j < i with nums[j] < nums[i]: if length[j] + 1 beats length[i], copy count[j]; if it ties, add count[j]. The answer sums count[i] over every i whose length is the maximum.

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
5
1 3 5 4 7
```

Expected output:

```
2
```
**Test 2**

Input:

```
5
2 2 2 2 2
```

Expected output:

```
5
```

