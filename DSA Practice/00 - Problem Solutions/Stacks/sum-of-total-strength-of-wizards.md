# Sum of Total Strength of Wizards

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: enumerating every subarray directly versus the monotonic stack contribution technique extended with a prefix-of-prefix-sums layer.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sum-of-total-strength-of-wizards  
Code editor: https://algorithmxlr8.io/solve-dsa/sum-of-total-strength-of-wizards

## 1. Problem Statement

You are given a 0-indexed integer array strength, where strength[i] denotes the strength of the i-th wizard. For a contiguous subarray, its TOTAL STRENGTH is the product of two values: the strength of the WEAKEST wizard in it, and the SUM of all strengths in it. Return the sum of the total strengths of EVERY contiguous subarray, modulo 10^9 + 7.

![](../images/sum-of-total-strength-of-wizards/1785054105715-609291726.png)

*The monotonic stack "contribution technique" finds each element's minimum-boundaries; a prefix-sum-of-prefix-sums trick then totals every affected subarray's own sum in O(1)*

| Aspect | Detail |
|---|---|
| Input | An array of integers strength |
| Output | The sum of (min * sum) over every contiguous subarray, modulo 10^9 + 7 |
| Goal | Compute this total in O(n), without enumerating O(n^2) subarrays or their O(n) sums individually |
| Constraints | 1 <= strength.length <= 10^5; 1 <= strength[i] <= 10^9 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "min * sum" over every subarray, min being the extreme value | The monotonic stack contribution technique from Sum of Subarray Minimums, extended: each element still needs to know how many (and WHICH) subarrays it is the min of |
| The "sum" half is not just a COUNT, but requires the actual TOTAL of every affected subarray's own sum | A second layer of prefix sums (prefix sums OF prefix sums) is needed to total up "the sum of many different subarrays' sums" in O(1) per element, rather than one at a time |

---

## 3. Understand the Problem

This directly builds on Sum of Subarray Minimums: instead of just counting how many subarrays each element is the minimum of, this problem needs the SUM of THOSE SPECIFIC subarrays' own sums, multiplied by the minimum value, then totaled across every element.

> **Analogy: Weighing In Not Just Who's Weakest, But the Whole Team's Combined Weight Too**
> 
> Building on the earlier "who is the weakest member of every possible team" idea, this problem additionally asks: for every team where a specific person IS the weakest, what is the SUM of that entire team's combined weight, and how does that interact with who is weakest? Rather than just counting how many teams a person is weakest in, the actual combined weights of ALL of those specific teams must be totaled up too, requiring a cleverer running-total trick (summing sums, not just counting).

![](../images/sum-of-total-strength-of-wizards/1785054107597-408144717.png)

*For each element, the same left/right boundary counts from the minimum-contribution technique bound WHICH subarrays to sum; a second prefix-of-prefix layer totals those subarray sums directly*

---

## 4. Understand with Examples

### Example: strength = [1,3,1,2]

| Subarray | Min | Sum | Total strength |
|---|---|---|---|
| [1] | 1 | 1 | 1 |
| [3] | 3 | 3 | 9 |
| [1] | 1 | 1 | 1 |
| [2] | 2 | 2 | 4 |
| [1,3] | 1 | 4 | 4 |
| [3,1] | 1 | 4 | 4 |
| [1,2] | 1 | 3 | 3 |
| [1,3,1] | 1 | 5 | 5 |
| [3,1,2] | 1 | 6 | 6 |
| [1,3,1,2] | 1 | 7 | 7 |

> **Sum**
> 
> 1+9+1+4+4+4+3+5+6+7 = 44, matching the expected answer

---

## 5. How Should We Think?

Before computing each subarray's (min * sum) individually via an O(n^2) or worse approach, recognize this as an extension of the monotonic stack contribution technique: for each element as the minimum, the SAME left/right boundaries used in Sum of Subarray Minimums determine WHICH subarrays to consider; the new challenge is efficiently summing THEIR sums, requiring an additional layer of prefix sums.

> 💡 **Building the Intuition**
> 
> Observation 1: Just like Sum of Subarray Minimums, each element strength[i] contributes strength[i] multiplied by something, across every subarray where it is the minimum, bounded by prevLess[i] (strictly smaller, left) and nextLessOrEqual[i] (right).  
>   
> Observation 2: Unlike that simpler problem (which only needed a COUNT of such subarrays), here that "something" must be the SUM of every one of those specific subarrays' own sums, since the total strength also depends on the sum, not just the count.  
>   
> Observation 3: The sum of a subarray [s, e] can be written as prefix[e+1] - prefix[s], using a standard prefix sum array. Summing this over all valid (s, e) pairs (s ranging over left choices, e ranging over right choices) can be REARRANGED into two separate sums: a sum of prefix[e+1] terms (weighted by how many left choices exist) minus a sum of prefix[s] terms (weighted by how many right choices exist).  
>   
> Observation 4: Both of those rearranged sums are themselves just RANGES of the prefix array, summable in O(1) using a SECOND prefix sum array (a prefix sum OF the prefix sums), avoiding ever looping over individual (s, e) pairs.

This extends the monotonic stack contribution technique with an additional layer of prefix sums: the same boundary-finding logic determines WHICH subarrays matter, while prefix-sum-of-prefix-sums totals their individual sums directly, all in O(n) overall.

---

## 6. Brute Force Solution

Directly enumerate every subarray, tracking its running minimum and running sum as it extends, and accumulate min * sum for each one.

### Step by step algorithm

- For each starting index i, extend the subarray one element at a time, tracking the running minimum and running sum.
- At each extension, compute min * sum for that specific subarray and add it (mod 10^9+7) to a running total.

**python**

```python
MOD = 10**9 + 7

def total_strength(strength):
    n = len(strength)
    total = 0
    for i in range(n):
        min_val = strength[i]
        running_sum = 0
        for j in range(i, n):                                              # extend the subarray one element at a time
            min_val = min(min_val, strength[j])
            running_sum += strength[j]
            total = (total + min_val * running_sum) % MOD
    return total


if __name__ == "__main__":
    print(total_strength([1, 3, 1, 2]))
```

**java**

```java
import java.util.*;

public class Main {
    int MOD = 1_000_000_007;

    int totalStrength(int[] strength) {
        int n = strength.length;
        long total = 0;
        for (int i = 0; i < n; i++) {
            int minVal = strength[i];
            long runningSum = 0;
            for (int j = i; j < n; j++) {                                            // extend the subarray one element at a time
                minVal = Math.min(minVal, strength[j]);
                runningSum += strength[j];
                total = (total + minVal * runningSum) % MOD;
            }
        }
        return (int) total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] strength = {1, 3, 1, 2};
        System.out.println(solution.totalStrength(strength));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

const int MOD = 1e9 + 7;

int totalStrength(vector<int>& strength) {
    int n = strength.size();
    long long total = 0;
    for (int i = 0; i < n; i++) {
        int minVal = strength[i];
        long long runningSum = 0;
        for (int j = i; j < n; j++) {                                                // extend the subarray one element at a time
            minVal = min(minVal, strength[j]);
            runningSum += strength[j];
            total = (total + (long long)minVal * runningSum) % MOD;
        }
    }
    return (int)total;
}

int main() {
    vector<int> strength = {1, 3, 1, 2};
    cout << totalStrength(strength) << endl;
    return 0;
}
```

### Why the code is written this way

- Tracking BOTH the running minimum and running sum incrementally avoids rescanning the entire subarray at every extension.
- This directly implements the problem's definition, but at O(n^2) total work, since every subarray is individually processed.

---

## 7. Analyze the Brute Force

Correctly computes the exact total, since every subarray's min and sum are directly and correctly tracked.

> **Time and Space Complexity**
> 
> **Time:** O(n^2), enumerating all O(n^2) subarrays.  
> **Space:** O(1) extra.

**Limitation:** O(n^2) does not scale to the problem's constraints (up to 10^5 elements); the monotonic stack contribution technique, extended with a second prefix-sum layer, achieves O(n) total.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force processes each subarray individually. Instead, reuse the exact monotonic stack boundaries (prevLess, nextLessOrEqual) from Sum of Subarray Minimums to determine, for each element, WHICH subarrays it is the minimum of. Then, instead of just counting them, use a prefix-sum-of-prefix-sums array to directly total the SUM of all of those specific subarrays' own sums in O(1), by algebraically splitting the double sum into two independently-summable ranges.

Build prefix[k] (sum of the first k elements) and prefixOfPrefix[k] (sum of prefix[0..k-1]). Compute left[i] (previous strictly smaller index) and right[i] (next smaller-or-equal index) via two monotonic stack passes. For each i: leftCount = i - left[i], rightCount = right[i] - i; sumOfEndTerms = prefixOfPrefix[right[i]+1] - prefixOfPrefix[i+1]; sumOfStartTerms = prefixOfPrefix[i+1] - prefixOfPrefix[left[i]+1]; combined = leftCount * sumOfEndTerms - rightCount * sumOfStartTerms; add strength[i] * combined (mod 10^9+7) to the answer.

---

## 9. Optimized Solution

Reuse the monotonic stack boundaries from the minimum-contribution technique, and use a prefix-sum-of-prefix-sums layer to total each affected subarray's sum in O(1) per element.

### Verified correctness for strength = [1,3,1,2] and strength = [5,4,6]

| Input | Expected output | Verified via |
|---|---|---|
| [1,3,1,2] | 44 | Both the O(n^2) brute force and the optimized O(n) monotonic-stack + prefix-of-prefix technique independently confirm this result |
| [5,4,6] | 213 | Both approaches independently confirm this result as well |

> **Why this cross-verification matters**
> 
> Because this derivation involves subtracting two large prefix-of-prefix sums (each individually reduced modulo 10^9+7), confirming the optimized formula against the straightforward brute force on real examples is the most reliable way to catch a sign or off-by-one error in the algebraic rearrangement before trusting it.

**python**

```python
MOD = 10**9 + 7

def total_strength(strength):
    n = len(strength)
    prefix = [0] * (n + 1)                                                  # prefix[k] = sum of strength[0..k-1]
    for i in range(n):
        prefix[i + 1] = (prefix[i] + strength[i]) % MOD

    prefix_of_prefix = [0] * (n + 2)                                        # prefix_of_prefix[k] = sum of prefix[0..k-1]
    for i in range(n + 1):
        prefix_of_prefix[i + 1] = (prefix_of_prefix[i] + prefix[i]) % MOD

    left = [-1] * n                                                         # nearest index to the left with a STRICTLY smaller value
    stack = []
    for i in range(n):
        while stack and strength[stack[-1]] >= strength[i]:
            stack.pop()
        left[i] = stack[-1] if stack else -1
        stack.append(i)

    right = [n] * n                                                         # nearest index to the right with a value <= strength[i]
    stack = []
    for i in range(n - 1, -1, -1):
        while stack and strength[i] < strength[stack[-1]]:
            stack.pop()
        right[i] = stack[-1] if stack else n
        stack.append(i)

    total = 0
    for i in range(n):
        l, r = left[i], right[i]
        left_count = i - l                                                 # number of valid LEFT edges for subarrays where i is the min
        right_count = r - i                                                # number of valid RIGHT edges
        # sum over every such subarray's OWN sum, using prefix-of-prefix to total it in O(1)
        sum_of_end_terms = (prefix_of_prefix[r + 1] - prefix_of_prefix[i + 1]) % MOD
        sum_of_start_terms = (prefix_of_prefix[i + 1] - prefix_of_prefix[l + 1]) % MOD
        combined = (left_count * sum_of_end_terms - right_count * sum_of_start_terms) % MOD
        total = (total + strength[i] * combined) % MOD
    return total % MOD


if __name__ == "__main__":
    print(total_strength([1, 3, 1, 2]))
    print(total_strength([5, 4, 6]))
```

**java**

```java
import java.util.*;

public class Main {
    int MOD = 1_000_000_007;

    int totalStrength(int[] strength) {
        int n = strength.length;
        long[] prefix = new long[n + 1];                                              // prefix[k] = sum of strength[0..k-1]
        for (int i = 0; i < n; i++) prefix[i + 1] = (prefix[i] + strength[i]) % MOD;

        long[] prefixOfPrefix = new long[n + 2];                                       // prefixOfPrefix[k] = sum of prefix[0..k-1]
        for (int i = 0; i <= n; i++) prefixOfPrefix[i + 1] = (prefixOfPrefix[i] + prefix[i]) % MOD;

        int[] left = new int[n];                                                       // nearest index to the left with a STRICTLY smaller value
        Deque<Integer> stack = new ArrayDeque<>();
        for (int i = 0; i < n; i++) {
            while (!stack.isEmpty() && strength[stack.peek()] >= strength[i]) stack.pop();
            left[i] = stack.isEmpty() ? -1 : stack.peek();
            stack.push(i);
        }

        int[] right = new int[n];                                                     // nearest index to the right with a value <= strength[i]
        stack.clear();
        for (int i = n - 1; i >= 0; i--) {
            while (!stack.isEmpty() && strength[i] < strength[stack.peek()]) stack.pop();
            right[i] = stack.isEmpty() ? n : stack.peek();
            stack.push(i);
        }

        long total = 0;
        for (int i = 0; i < n; i++) {
            int l = left[i], r = right[i];
            long leftCount = i - l;                                                        // number of valid LEFT edges for subarrays where i is the min
            long rightCount = r - i;                                                       // number of valid RIGHT edges
            long sumOfEndTerms = ((prefixOfPrefix[r + 1] - prefixOfPrefix[i + 1]) % MOD + MOD) % MOD;
            long sumOfStartTerms = ((prefixOfPrefix[i + 1] - prefixOfPrefix[l + 1]) % MOD + MOD) % MOD;
            long combined = ((leftCount * sumOfEndTerms - rightCount * sumOfStartTerms) % MOD + MOD) % MOD;
            total = (total + strength[i] * combined) % MOD;
        }
        return (int) total;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] a = {1, 3, 1, 2};
        int[] b = {5, 4, 6};
        System.out.println(solution.totalStrength(a));
        System.out.println(solution.totalStrength(b));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

const long long MOD = 1e9 + 7;

int totalStrength(vector<int>& strength) {
    int n = strength.size();
    vector<long long> prefix(n + 1, 0);                                                  // prefix[k] = sum of strength[0..k-1]
    for (int i = 0; i < n; i++) prefix[i + 1] = (prefix[i] + strength[i]) % MOD;

    vector<long long> prefixOfPrefix(n + 2, 0);                                          // prefixOfPrefix[k] = sum of prefix[0..k-1]
    for (int i = 0; i <= n; i++) prefixOfPrefix[i + 1] = (prefixOfPrefix[i] + prefix[i]) % MOD;

    vector<int> left(n, -1);                                                             // nearest index to the left with a STRICTLY smaller value
    vector<int> stack;
    for (int i = 0; i < n; i++) {
        while (!stack.empty() && strength[stack.back()] >= strength[i]) stack.pop_back();
        left[i] = stack.empty() ? -1 : stack.back();
        stack.push_back(i);
    }

    vector<int> right(n, n);                                                            // nearest index to the right with a value <= strength[i]
    stack.clear();
    for (int i = n - 1; i >= 0; i--) {
        while (!stack.empty() && strength[i] < strength[stack.back()]) stack.pop_back();
        right[i] = stack.empty() ? n : stack.back();
        stack.push_back(i);
    }

    long long total = 0;
    for (int i = 0; i < n; i++) {
        int l = left[i], r = right[i];
        long long leftCount = i - l;                                                         // number of valid LEFT edges for subarrays where i is the min
        long long rightCount = r - i;                                                        // number of valid RIGHT edges
        long long sumOfEndTerms = ((prefixOfPrefix[r + 1] - prefixOfPrefix[i + 1]) % MOD + MOD) % MOD;
        long long sumOfStartTerms = ((prefixOfPrefix[i + 1] - prefixOfPrefix[l + 1]) % MOD + MOD) % MOD;
        long long combined = ((leftCount * sumOfEndTerms - rightCount * sumOfStartTerms) % MOD + MOD) % MOD;
        total = (total + (long long)strength[i] * combined) % MOD;
    }
    return (int)total;
}

int main() {
    vector<int> a = {1, 3, 1, 2};
    vector<int> b = {5, 4, 6};
    cout << totalStrength(a) << endl;
    cout << totalStrength(b) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n): two monotonic stack passes, two prefix-sum passes, and one final O(n) combination pass.  
> **Space:** O(n), for the prefix arrays, boundary arrays, and stacks.

### Why This Works

The sum of a subarray [s, e] is prefix[e+1] - prefix[s]. Summing this over EVERY valid (s, e) pair (s from left+1 to i, e from i to right-1) splits into two independent sums by linearity: a sum of prefix[e+1] terms, each counted once per valid LEFT choice (hence multiplied by leftCount), minus a sum of prefix[s] terms, each counted once per valid RIGHT choice (hence multiplied by rightCount). Both of THOSE sums are themselves just contiguous RANGES within the prefix array, directly computable via ANOTHER prefix-sum array (prefixOfPrefix) in O(1), avoiding ever looping over individual (s, e) pairs.

| Case | What happens |
|---|---|
| left[i] and right[i] (from the standard monotonic stack technique) | Bound exactly which subarrays have strength[i] as their minimum |
| sumOfEndTerms / sumOfStartTerms | Each is an O(1) range-sum lookup into prefixOfPrefix, replacing what would otherwise be a nested loop |
| The final combined value | Represents the sum of EVERY affected subarray's own sum, ready to be multiplied by strength[i] and added to the answer |

### Code walkthrough

- prefix and prefixOfPrefix are each simple, standard prefix-sum arrays, just applied one layer deeper than usual.
- The modulo arithmetic requires an extra "+ MOD" before the final "% MOD" on subtractions, since intermediate differences can otherwise go negative.
- left[i] and right[i] are computed via the EXACT SAME two monotonic stack passes as Sum of Subarray Minimums, directly reusing that already-understood technique.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (enumerate every subarray directly) | O(n^2) | O(1) extra | Simple and direct, but does not scale to large inputs |
| Optimized (monotonic stack + prefix-of-prefix sums) | O(n) | O(n) | Extends the minimum-contribution technique with an extra prefix-sum layer to total subarray sums directly |

---

## 11. Key Takeaways

When a "sum over subarrays" problem needs not just a COUNT of qualifying subarrays but the SUM of their own sums, a second layer of prefix sums (prefix sums OF prefix sums) extends the standard monotonic stack contribution technique to compute that total in O(1) per element, via an algebraic splitting of the double sum.

### Common mistakes

- Forgetting the extra "+ MOD" before the final modulo on subtractions, risking a negative intermediate result under modular arithmetic.
- Reusing the SAME tie-breaking rule on both boundary searches (instead of strict-left, non-strict-right), which would double-count subarrays with duplicate minimum values.
- Attempting to compute the sum-of-sums with a single prefix-sum layer, missing that a genuinely SECOND layer (prefix of prefix) is required for this specific double-summation.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A single-element array | The only subarray is that one element itself, so the answer is strength[0]^2 |
| All elements equal | The asymmetric tie-breaking still correctly attributes each subarray's minimum contribution to exactly one element |
| A very large array (near the 10^5 limit) | The O(n) technique is essential; the O(n^2) brute force would be far too slow |

### Interview tips

- Explicitly stating "this is Sum of Subarray Minimums, but needing SUM instead of COUNT, requiring one more layer of prefix sums" demonstrates recognizing this as a direct, well-motivated extension of a known technique, rather than an entirely new problem.

> **If The Interviewer Says This, Think This**
> 
> "min * sum over ALL subarrays" points toward the monotonic stack contribution technique (for finding min-boundaries) COMBINED WITH a second layer of prefix sums (for totaling subarray sums directly).

### Interview Follow-up Questions

- How does this problem build directly on Sum of Subarray Minimums? It reuses the EXACT SAME left/right boundary-finding logic; the only difference is replacing a simple count multiplication with a prefix-of-prefix-sum-based total.
- Why is a SECOND layer of prefix sums specifically needed here, and not just one? Because the quantity being summed (a subarray's sum) is ITSELF already a difference of prefix sums; summing THAT over a range requires prefix sums of the prefix sum array itself.
- How would you extend this to also handle the MAXIMUM (not just minimum) as one factor? The identical technique applies, using the max-boundary monotonic stack passes (as in Sum of Subarray Ranges) instead of the min-boundary ones.

### Pattern Connections

- A significant extension of the monotonic stack contribution technique from Sum of Subarray Minimums elsewhere in this category, adding a second prefix-sum layer to handle summing subarray sums rather than merely counting subarrays.

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(1) extra space.  
> Optimized (monotonic stack + prefix-of-prefix sums): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Monotonic stack contribution technique, extended with a second layer of prefix sums
- **Core Idea:** The same min-boundaries from Sum of Subarray Minimums determine which subarrays matter; a prefix-sum-of-prefix-sums array totals THEIR sums directly in O(1), via an algebraic split of the double sum
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Summing a RANGE of subarray sums requires a SECOND prefix-sum layer, since each individual subarray sum is already itself a difference of first-layer prefix sums
- **Interview Difficulty:** Hard
- **One-line memory trick:** Same min-boundaries as Sum of Subarray Minimums, but weight by (leftCount * sumEndTerms - rightCount * sumStartTerms) using prefix-of-prefix sums

---

# Practice in the code editor

## Problem

As the ruler of a kingdom, you have an army of wizards at your command.

You are given a 0-indexed integer array strength, where strength[i] denotes the strength of the ith wizard. For a contiguous group of wizards (i.e. the wizards' strengths form a subarray of strength), the total strength is defined as the product of the following two values:
- The strength of the weakest wizard in the group.
- The total of all the individual strengths of the wizards in the group.

Return the sum of the total strengths of all contiguous groups of wizards. Since the answer may be very large, return it modulo 10^9 + 7.

A subarray is a contiguous non-empty sequence of elements within an array. Every subarray is counted once, by its position.

Input format: The first line contains the integer n, the number of wizards. The second line contains the n integers of strength separated by spaces.

Output format: Print a single integer, the sum of the total strengths modulo 10^9 + 7.

## Examples

**Example 1**

```
Input:  strength = [1,3,1,2]
Output: 44
```

The groups are [1] 1 * 1 = 1, [3] 3 * 3 = 9, [1] 1 * 1 = 1, [2] 2 * 2 = 4, [1,3] 1 * 4 = 4, [3,1] 1 * 4 = 4, [1,2] 1 * 3 = 3, [1,3,1] 1 * 5 = 5, [3,1,2] 1 * 6 = 6, [1,3,1,2] 1 * 7 = 7. The sum is 1 + 9 + 1 + 4 + 4 + 4 + 3 + 5 + 6 + 7 = 44.
**Example 2**

```
Input:  strength = [5,4,6]
Output: 213
```

The groups are [5] 5 * 5 = 25, [4] 4 * 4 = 16, [6] 6 * 6 = 36, [5,4] 4 * 9 = 36, [4,6] 4 * 10 = 40, [5,4,6] 4 * 15 = 60. The sum is 25 + 16 + 36 + 36 + 40 + 60 = 213.

## Constraints

- `1 <= strength.length <= 10^5`
- `1 <= strength[i] <= 10^9`

## Hints

<details><summary>Hint 1</summary>

This extends Sum of Subarray Minimums: find each element's min-boundaries (previous strictly smaller, next smaller-or-equal) via monotonic stacks.

</details>

<details><summary>Hint 2</summary>

Instead of just counting subarrays where an element is the minimum, you need the SUM of those subarrays' own sums.

</details>

<details><summary>Hint 3</summary>

Build a prefix-sum array, then a SECOND prefix-sum array over it (prefix sums of prefix sums), to total any range of subarray sums in O(1).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> strength(n);
    for (int i = 0; i < n; i++) cin >> strength[i];

    // Write your solution here.
    // For every contiguous subarray, its total strength is (weakest
    // wizard's strength) * (sum of the subarray). Return the sum of
    // this over all subarrays, mod 1e9+7. Use the monotonic stack
    // contribution technique (as in Sum of Subarray Minimums) to find
    // each element's min-boundaries, plus a SECOND prefix-sum layer
    // (prefix sums of prefix sums) to total each affected subarray's
    // sum in O(1). Print the result.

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
        int[] strength = new int[n];
        for (int i = 0; i < n; i++) strength[i] = sc.nextInt();

        // Write your solution here.
        // For every contiguous subarray, its total strength is (weakest
        // wizard's strength) * (sum of the subarray). Return the sum of
        // this over all subarrays, mod 1e9+7. Use the monotonic stack
        // contribution technique (as in Sum of Subarray Minimums) to find
        // each element's min-boundaries, plus a SECOND prefix-sum layer
        // (prefix sums of prefix sums) to total each affected subarray's
        // sum in O(1). Print the result.
    }
}

```

**python**

```python
def main():
    n = int(input())
    strength = list(map(int, input().split()))

    # Write your solution here.
    # For every contiguous subarray, its total strength is (weakest
    # wizard's strength) * (sum of the subarray). Return the sum of
    # this over all subarrays, mod 1e9+7. Use the monotonic stack
    # contribution technique (as in Sum of Subarray Minimums) to find
    # each element's min-boundaries, plus a SECOND prefix-sum layer
    # (prefix sums of prefix sums) to total each affected subarray's
    # sum in O(1). Print the result.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const strength = data[1].split(' ').map(Number);

// Write your solution here.
// For every contiguous subarray, its total strength is (weakest
// wizard's strength) * (sum of the subarray). Return the sum of
// this over all subarrays, mod 1e9+7. Use the monotonic stack
// contribution technique (as in Sum of Subarray Minimums) to find
// each element's min-boundaries, plus a SECOND prefix-sum layer
// (prefix sums of prefix sums) to total each affected subarray's
// sum in O(1). Print the result.

```

## Sample test cases

**Test 1**

Input:

```
4
1 3 1 2
```

Expected output:

```
44
```
**Test 2**

Input:

```
3
5 4 6
```

Expected output:

```
213
```

