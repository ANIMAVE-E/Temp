# Create Maximum Number

Difficulty: **Advanced** · Level 2 · 11 min read · Tags: greedy, monotonic-stack, array · Category: Greedy

> Brute force to optimized: enumerating every subsequence pair and interleaving versus a monotonic-stack max subsequence, greedy suffix-comparison merge, and exhaustive split search.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/create-maximum-number  
Code editor: https://algorithmxlr8.io/solve-dsa/create-maximum-number

## 1. Problem Statement

**Problem Summary:** Given two arrays of single-digit numbers, nums1 and nums2, and an integer k, create the maximum number of length k by choosing a subsequence from each array (preserving relative order within each), then merging (interleaving) them together (preserving the relative order of digits from each original array). Return this maximum number as an array of digits.

![](../images/create-maximum-number/1785426941135-864310748.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums1, nums2 (digit arrays), k (desired result length) |
| Output | The maximum length-k number formable by choosing and merging subsequences from both arrays |
| Goal | Combine three subroutines: max subsequence of a given length, merging two sequences greedily, and trying every valid split |
| Constraints | 1 <= nums1.length, nums2.length <= 500, 0 <= k <= nums1.length + nums2.length |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Choose a subsequence of a given length, maximizing its value" | A monotonic stack, similar to Remove K Digits, greedily discards smaller earlier digits when a larger one appears |
| "Merge two sequences preserving order, maximizing the combined result" | A greedy merge comparing entire remaining suffixes, not just the next digit, to decide which sequence to take from next |

---

## 3. Understand the Problem

This problem combines three separate subroutines: (1) given an array and a target length, find its lexicographically largest subsequence of that length using a monotonic stack; (2) given two digit sequences, greedily merge them into the largest possible combined sequence; (3) try every way to split k between the two arrays (i digits from nums1, k-i from nums2), keeping the best overall result.

> **Analogy: Combining the Best Selections from Two Card Decks Into the Highest-Value Hand**
> 
> Picture picking a fixed number of cards from EACH of two decks (keeping their relative order within each deck), then interleaving the two selections together (preserving each deck's internal order) to form the highest possible combined hand. This requires deciding how many cards to take from each deck, choosing the best subsequence from each, and then merging them optimally.

![](../images/create-maximum-number/1785426943058-359550859.png)

*Try every split of k between the two arrays; for each split, find the best subsequence from each and merge them optimally*

---

## 4. Understand with Examples

### Example: nums1 = [3, 4, 6, 5], nums2 = [9, 1, 2, 5, 8, 3], k = 5

Result: [9, 8, 6, 5, 3]. Taking [6,5] from nums1 and [9,8,3] from nums2, merged as [9,8,6,5,3], gives the maximum length-5 number.

---

## 5. How Should We Think?

Before trying every possible way to choose and interleave digits, notice the problem decomposes cleanly into three independently-solvable pieces: finding the best subsequence of a given length from ONE array (a monotonic stack problem), merging two ALREADY-chosen sequences optimally (a greedy merge problem comparing full remaining suffixes), and trying every valid split of k between the two arrays.

> 💡 **Building the Intuition**
> 
> Observation 1: For a SINGLE array and a target length, the largest subsequence of that length is found by a monotonic stack: scan left to right, popping smaller digits off the stack (as long as enough digits remain to still reach the target length) whenever a larger digit arrives.  
>   
> Observation 2: Given two ALREADY-chosen digit sequences to merge (preserving each one's internal order), the greedy choice at each step is to take from whichever sequence is LEXICOGRAPHICALLY GREATER starting from its current position, comparing full remaining suffixes (not just the next single digit), since a tie on the next digit could be broken by what follows.  
>   
> Observation 3: Since the split of k between the two arrays (how many digits come from nums1 versus nums2) is not given, every valid split (from max(0, k-nums2.length) to min(k, nums1.length)) must be tried, keeping the overall best merged result.  
>   
> Observation 4: Combining these three pieces, for each split: extract the best subsequence of that length from each array, merge them greedily, and compare against the best result found so far.

This leads to trying every valid split of k between the two arrays; for each split, extracting the maximum subsequence of the required length from each array via a monotonic stack, then greedily merging the two subsequences (comparing full remaining suffixes at each step) to form the combined candidate, keeping the best across all splits.

---

## 6. Brute Force Solution

Try every possible pair of subsequences (one from each array, of any lengths summing to k), and every possible way to interleave them, tracking the maximum result found.

### Step by step algorithm

- Enumerate every possible subsequence of nums1 and every possible subsequence of nums2 whose combined length equals k.
- For each such pair, enumerate every possible way to interleave them while preserving each one's internal order.
- Track the maximum resulting number across all these combinations.

**python**

```python
# Conceptually: enumerate every subsequence pair (one from each array)
# summing to length k, and every possible interleaving of each pair,
# tracking the maximum result. Correct, but combinatorially explosive:
# choosing subsequences alone is exponential, and interleavings add
# another combinatorial factor on top.
```

**java**

```java
// Conceptually: enumerate every subsequence pair (one from each array)
// summing to length k, and every possible interleaving of each pair,
// tracking the maximum result. Correct, but combinatorially explosive.
```

### Why the code is written this way

- Enumerating every subsequence pair and every interleaving directly explores every possible result, guaranteed correct.
- This is combinatorially explosive: choosing subsequences alone is exponential in array length, and interleavings multiply this further.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential (combinatorial explosion from both subsequence choice and interleaving).  
> **Space:** exponential.

**Limitation:** completely infeasible at scale; decomposing into "max subsequence via monotonic stack" plus "greedy suffix-comparison merge" plus "try every split" reduces this to a polynomial-time solution.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why full enumeration is unnecessary: finding the best subsequence of a fixed length from a single array is a well-understood monotonic stack problem (identical in spirit to Remove K Digits), and merging two FIXED sequences greedily (by comparing full remaining suffixes) is provably optimal without needing to try every interleaving.  
>   
> The monotonic stack subroutine: for array nums and target length len, scan left to right, popping a smaller digit off the stack whenever a larger one arrives AND enough digits remain to still reach length len, then truncate to length len.  
>   
> The greedy merge subroutine: repeatedly compare the FULL remaining suffix of each sequence (not just their next digit), taking from whichever is lexicographically greater; this handles ties on the immediate next digit correctly by looking further ahead.  
>   
> The split-search: since the split between the two arrays is unknown, try every valid split (i digits from nums1, k-i from nums2), applying the two subroutines above for each, and keep the best merged result across all splits.

For each valid split i (digits from nums1) and k-i (digits from nums2): extract the max subsequence of that length from each array via a monotonic stack, merge them greedily by comparing remaining suffixes, and track the best result across all splits.

---

## 9. Optimized Solution

### Dry run for nums1 = [3, 4, 6, 5], nums2 = [9, 1, 2, 5, 8, 3], k = 5, split i=2 (from nums1)

| Step | Result |
|---|---|
| Max subsequence of length 2 from nums1 | [6,5] |
| Max subsequence of length 3 from nums2 | [9,8,3] |
| Greedy merge (compare full suffixes each step) | [9,8,6,5,3] |

![](../images/create-maximum-number/1785426945932-371838981.png)

*Monotonic stack for max subsequence per array; greedy suffix-comparison merge; try every split*

**python**

```python
def max_subsequence(nums, k):
    stack = []
    drop = len(nums) - k
    for x in nums:
        while drop > 0 and stack and stack[-1] < x:            # monotonic stack, max subsequence
            stack.pop()
            drop -= 1
        stack.append(x)
    return stack[:k]

def greater(a, i, b, j):
    while i < len(a) and j < len(b):                              # compare FULL remaining suffixes
        if a[i] != b[j]:
            return a[i] > b[j]
        i += 1; j += 1
    return (len(a) - i) > (len(b) - j)

def merge(a, b):
    res = []
    i = j = 0
    while i < len(a) or j < len(b):
        if greater(a, i, b, j):                                      # take from the greater remaining suffix
            res.append(a[i]); i += 1
        else:
            res.append(b[j]); j += 1
    return res

def max_number(nums1, nums2, k):
    best = []
    for i in range(max(0, k - len(nums2)), min(k, len(nums1)) + 1):   # try every valid split
        candidate = merge(max_subsequence(nums1, i), max_subsequence(nums2, k - i))
        if greater(candidate, 0, best, 0):
            best = candidate
    return best
```

**java**

```java
import java.util.*;

public class Main {
    static int[] maxSubsequence(int[] nums, int k) {
        int[] stack = new int[k];
        int top = -1, drop = nums.length - k;
        for (int x : nums) {
            while (top >= 0 && drop > 0 && stack[top] < x) { top--; drop--; }    // monotonic stack
            if (top + 1 < k) stack[++top] = x;
            else drop--;
        }
        return stack;
    }

    static boolean greater(int[] a, int i, int[] b, int j) {
        while (i < a.length && j < b.length) {                                    // compare full suffixes
            if (a[i] != b[j]) return a[i] > b[j];
            i++; j++;
        }
        return (a.length - i) > (b.length - j);
    }

    static int[] merge(int[] a, int[] b) {
        int[] res = new int[a.length + b.length];
        int i = 0, j = 0, idx = 0;
        while (i < a.length || j < b.length) {
            if (greater(a, i, b, j)) res[idx++] = a[i++];                            // take from greater suffix
            else res[idx++] = b[j++];
        }
        return res;
    }

    static int[] maxNumber(int[] nums1, int[] nums2, int k) {
        int[] best = new int[0];
        for (int i = Math.max(0, k - nums2.length); i <= Math.min(k, nums1.length); i++) {   // try every split
            int[] candidate = merge(maxSubsequence(nums1, i), maxSubsequence(nums2, k - i));
            if (greater(candidate, 0, best, 0)) best = candidate;
        }
        return best;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> maxSubsequence(vector<int>& nums, int k) {
    vector<int> stack;
    int drop = nums.size() - k;
    for (int x : nums) {
        while (drop > 0 && !stack.empty() && stack.back() < x) { stack.pop_back(); drop--; }  // monotonic stack
        stack.push_back(x);
    }
    stack.resize(k);
    return stack;
}

bool greaterSeq(vector<int>& a, int i, vector<int>& b, int j) {
    while (i < (int)a.size() && j < (int)b.size()) {                                             // compare full suffixes
        if (a[i] != b[j]) return a[i] > b[j];
        i++; j++;
    }
    return (int)(a.size() - i) > (int)(b.size() - j);
}

vector<int> mergeSeq(vector<int>& a, vector<int>& b) {
    vector<int> res;
    int i = 0, j = 0;
    while (i < (int)a.size() || j < (int)b.size()) {
        if (greaterSeq(a, i, b, j)) res.push_back(a[i++]);                                        // take from greater suffix
        else res.push_back(b[j++]);
    }
    return res;
}

vector<int> maxNumber(vector<int>& nums1, vector<int>& nums2, int k) {
    vector<int> best;
    for (int i = max(0, k - (int)nums2.size()); i <= min(k, (int)nums1.size()); i++) {           // try every split
        vector<int> sub1 = maxSubsequence(nums1, i), sub2 = maxSubsequence(nums2, k - i);
        vector<int> candidate = mergeSeq(sub1, sub2);
        if (greaterSeq(candidate, 0, best, 0)) best = candidate;
    }
    return best;
}
```

### Why This Works

The monotonic stack correctly finds the largest possible subsequence of a fixed length from a single array, using the same greedy "pop a smaller earlier digit if a larger one arrives and enough digits remain" logic as Remove K Digits. The greedy merge, by comparing FULL remaining suffixes (not just the next digit) at each step, correctly resolves ties on the immediate next digit by looking ahead, which is essential since taking from the wrong sequence on a tie could lead to a smaller overall result. Trying every valid split ensures the globally optimal division of k between the two arrays is found, since the best split cannot be determined without considering the resulting merge for each.

> **Time and Space Complexity**
> 
> **Time:** O(k times (nums1.length + nums2.length) squared) roughly, due to trying every split and the O(n) suffix comparisons during merging, dominated by the merge step's repeated suffix comparisons.  
> **Space:** O(nums1.length + nums2.length) for each candidate merge.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Enumerate every subsequence pair and interleaving | exponential | exponential | Correct, but utterly infeasible at scale. |
| Monotonic stack + greedy suffix merge + try every split | polynomial (roughly O(k times n squared)) | O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Create Maximum Number is a hard problem combining three distinct techniques (monotonic-stack max subsequence, greedy suffix-comparison merge, and exhaustive split search) into one cohesive solution, a great test of composing multiple sub-algorithms correctly.

### Common Mistakes

- Comparing only the next single digit during the merge instead of the full remaining suffix, incorrectly breaking ties.
- Forgetting to try ALL valid splits of k between the two arrays, potentially missing the globally optimal division.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals the combined length of both arrays | Every digit from both arrays must be used; the merge alone (with no subsequence selection) determines the answer. |
| One array is empty | The answer is simply the max subsequence of the required length from the other array. |

### Interview Tips

Explicitly decomposing this into the three named subroutines (max subsequence via monotonic stack, greedy suffix-comparison merge, exhaustive split search) before coding demonstrates strong problem decomposition skills for a genuinely hard combined problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"choose and merge subsequences from two sources to maximize a combined result"**, think: monotonic stack for the best subsequence per source, greedy suffix-comparison merge, and try every split.

### Interview Follow-up Questions

- How would you optimize the merge step further using suffix arrays for faster suffix comparisons?
- How would this generalize to combining THREE or more source arrays?

### Pattern Connections

- Remove K Digits, the source of the monotonic-stack max-subsequence subroutine reused here.
- Merge Two Sorted Lists and similar merge problems, though this greedy merge uniquely requires FULL suffix comparison, not just the next element.

> **Complexity Summary**
> 
> Full enumeration is exponential and infeasible; the combined monotonic-stack, greedy-merge, and split-search approach runs in polynomial time, the standard efficient solution for this hard problem.

---

## 12. Final Summary

- **Pattern:** a three-part combination: monotonic-stack max subsequence per array, greedy suffix-comparison merge, and exhaustive split search.
- **Core Idea:** for each valid split of k, extract the best subsequence of the required length from each array, merge them by comparing full remaining suffixes, and keep the best result across all splits.
- **Time:** exponential for full enumeration, polynomial for the optimized combined approach.
- **Space:** exponential versus O(n).
- **Most Important Observation:** merging must compare FULL remaining suffixes (not just the next digit) to correctly break ties.
- **Interview Difficulty:** a genuinely hard problem, testing the ability to compose multiple distinct greedy subroutines correctly.
- **One line memory trick:** monotonic stack per array, suffix-comparison merge, try every split.

---

# Practice in the code editor

## Problem

You are given two integer arrays nums1 and nums2 of lengths m and n respectively. nums1 and nums2 represent the digits of two numbers. You are also given an integer k.

Create the maximum number of length k <= m + n from digits of the two numbers. The relative order of the digits from the same array must be preserved.

Return an array of the k digits representing the answer.

You may take any number of digits from each array (also none from one of them), as long as the total is exactly k. The digits taken from nums1 keep their order from nums1, the digits taken from nums2 keep their order from nums2, and the two picked sequences can be interleaved in any way. Two candidates of length k are compared digit by digit from the left, and the larger number is the one with the larger digit at the first position where they differ.

Input format: the first line contains three integers m, n and k. The second line contains the m digits of nums1 separated by spaces. The third line contains the n digits of nums2 separated by spaces.

Output format: print the k digits of the maximum number on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  nums1 = [3,4,6,5], nums2 = [9,1,2,5,8,3], k = 5
Output: [9,8,6,5,3]
```

Take [6,5] from nums1 and [9,8,3] from nums2, then merge them as 9, 8 (both from nums2), 6, 5 (from nums1) and 3 (from nums2). Every other choice of 5 digits gives a smaller number.
**Example 2**

```
Input:  nums1 = [6,7], nums2 = [6,0,4], k = 5
Output: [6,7,6,0,4]
```

k = m + n, so every digit is used and only the merge order matters. Both arrays start with 6, but the next digit of nums1 is 7 while the next digit of nums2 is 0, so the 6 of nums1 is taken first. Then 7 beats 6, and the rest of nums2 follows: 6, 7, 6, 0, 4.

## Constraints

- `m == nums1.length`
- `n == nums2.length`
- `1 <= m, n <= 500`
- `0 <= nums1[i], nums2[i] <= 9`
- `1 <= k <= m + n`

## Hints

<details><summary>Hint 1</summary>

For a single array, the max subsequence of a given length uses a monotonic stack.

</details>

<details><summary>Hint 2</summary>

To merge two chosen subsequences, compare their FULL remaining suffixes at each step, not just the next digit.

</details>

<details><summary>Hint 3</summary>

Try every valid split of k between the two arrays, keeping the best merged result.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n1, n2, k;
    cin >> n1 >> n2 >> k;
    vector<int> nums1(n1), nums2(n2);
    for (int i = 0; i < n1; i++) cin >> nums1[i];
    for (int i = 0; i < n2; i++) cin >> nums2[i];

    // Write your solution here.
    // Print the resulting k digits, space-separated.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n1 = sc.nextInt(), n2 = sc.nextInt(), k = sc.nextInt();
        int[] nums1 = new int[n1], nums2 = new int[n2];
        for (int i = 0; i < n1; i++) nums1[i] = sc.nextInt();
        for (int i = 0; i < n2; i++) nums2[i] = sc.nextInt();

        // Write your solution here.
        // Print the resulting k digits, space-separated.
    }
}

```

**python**

```python
def main():
    n1, n2, k = map(int, input().split())
    nums1 = list(map(int, input().split())) if n1 > 0 else []
    nums2 = list(map(int, input().split())) if n2 > 0 else []

    # Write your solution here.
    # Print the resulting k digits, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n1, n2, k] = data[0].split(' ').map(Number);
const nums1 = data[1].split(/\s+/).map(Number);
const nums2 = data[2].split(/\s+/).map(Number);

// Write your solution here.
// Print the resulting k digits, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
4 6 5
3 4 6 5
9 1 2 5 8 3
```

Expected output:

```
9 8 6 5 3
```

