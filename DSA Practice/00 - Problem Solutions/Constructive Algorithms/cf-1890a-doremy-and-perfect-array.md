# Doremy's Paint 3

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: constructive algorithms, math · Category: Constructive Algorithms

> Determine if an array can be permuted so every adjacent pair sums to the same value, by recognizing this forces a strict two value alternating pattern and checking frequency counts.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1890a-doremy-and-perfect-array  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1890a-doremy-and-perfect-array

## Problem Statement

An array is called good if every pair of adjacent elements sums to the same fixed value. Given an array of n positive integers, determine whether its elements can be rearranged into some order so that the resulting array is good.

![A good array alternates between two fixed values, so every adjacent pair sums to the same total.](../images/cf-1890a-doremy-and-perfect-array/1786265121361-512387591.png)

*A good array alternates between two fixed values, so every adjacent pair sums to the same total.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether the elements of an array can be permuted so that every pair of adjacent elements sums to the same value. |
| Input | Multiple test cases, each giving n and an array of n positive integers. |
| Output | For each test case, Yes if some permutation is good, No otherwise. |
| Constraints | n is between 2 and 100, and each element is between 1 and 100000. |
| Requirements | Every consecutive pair in the rearranged array must sum to the exact same value. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Frequency counting combined with a structural observation about alternating positions. |
| Difficulty | Intermediate |
| Tags | Constructive Algorithms, Math |
| Interview Focus | Recognizing that requiring every adjacent sum to be equal forces the array into a strict alternating pattern between exactly two values, one occupying every odd position and the other every even position. |

---

## Understand the Problem

If every adjacent pair sums to the same value k, then b1 plus b2 equals k, and b2 plus b3 also equals k, which forces b1 to equal b3. Continuing this reasoning, every element at an odd position must equal b1, and every element at an even position must equal b2, with b1 plus b2 equal to k. This means a good array is entirely determined by just two values, one filling every odd position and the other filling every even position. Rearranging the original array into this shape is possible exactly when the original multiset of values can be split into two groups, each containing only a single repeated value, with group sizes matching the number of odd and even positions.

> **A Simple Way to Picture This**
> 
> Picture laying out n chairs in a row and needing to seat people so that every pair of neighbors has the same combined height. The only way to guarantee this is to alternate between exactly two heights the whole way down the row, one height for every other seat starting from the first, and the other height for every other seat starting from the second.

---

## Understand with Examples

### Example: a = [1, 1, 2]

Rearranging into [1, 2, 1] gives adjacent sums of 1 plus 2 equals 3, and 2 plus 1 equals 3, both equal, so this arrangement is good. Here the value 1 fills both odd positions and the value 2 fills the single even position, matching the count of 2 for value 1 and 1 for value 2, exactly the required split of 2 odd positions and 1 even position for a length 3 array.

![Splitting the multiset into a value repeated at every odd position and a value repeated at every even position determines whether a good arrangement exists.](../images/cf-1890a-doremy-and-perfect-array/1786265123372-364982021.png)

*Splitting the multiset into a value repeated at every odd position and a value repeated at every even position determines whether a good arrangement exists.*

### Example: a = [1, 1, 4, 5]

This array has three distinct values, 1, 4, and 5. Since a good array can only ever contain two distinct values total, one for odd positions and one for even positions, having three distinct values here makes it impossible to form a good arrangement, matching the expected output of No.

### Example: a = [2, 3, 3, 3, 3]

This array has two distinct values, 2 appearing once and 3 appearing four times. A length 5 array needs 3 odd positions and 2 even positions. Since neither value's count, 1 or 4, matches the required split of 3 and 2, no good arrangement is possible, matching the expected output of No.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: forcing every adjacent sum to equal the same value k algebraically forces every odd position to share one single value and every other even position to share one single value, since consecutive equal sums directly propagate equality two steps apart.  
>   
> Observation 2: a length n array has exactly ceil of n over 2 odd positions and floor of n over 2 even positions.  
>   
> Observation 3: the original array can be rearranged into this shape exactly when its multiset of values contains at most two distinct values, and when it contains exactly two, the larger frequency exactly matches the count of odd positions.  
>   
> Observation 4: if the array contains only a single distinct value, it trivially works, since every position, odd or even, can simply hold that one repeated value.

![Counting how many distinct values exist and comparing their frequencies against the required split of odd and even positions directly answers the question.](../images/cf-1890a-doremy-and-perfect-array/1786265124964-993735829.png)

*Counting how many distinct values exist and comparing their frequencies against the required split of odd and even positions directly answers the question.*

This turns the whole problem into counting the frequency of each distinct value in the array, then checking whether there are at most two distinct values with frequencies matching the exact split between odd and even positions.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible permutation of the array directly and check whether any of them happens to be good.

### Step by step algorithm

- Generate every possible permutation of the given array.
- For each permutation, check whether every pair of adjacent elements sums to the same value as the very first pair.
- If any permutation satisfies this condition, report Yes, otherwise report No after exhausting every permutation.

![Trying every possible permutation directly finds the answer, but at overwhelming cost as the array grows.](../images/cf-1890a-doremy-and-perfect-array/1786265126709-401032815.png)

*Trying every possible permutation directly finds the answer, but at overwhelming cost as the array grows.*

**python**

```python
from itertools import permutations


def brute_force(a):
    for perm in set(permutations(a)):
        k = perm[0] + perm[1]
        if all(perm[i] + perm[i + 1] == k for i in range(len(perm) - 1)):
            return True
    return False
```

**java**

```java
static boolean bruteForce(int[] a) {
    // Try every possible permutation of a and check if any is good.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(vector<int>& a) {
    // Try every possible permutation of a and check if any is good.
    // Omitted here for brevity, mirrors the direct enumeration described above.
    return false;
}
```

### Why the code is written this way

- Every distinct permutation of the array is generated directly, covering every conceivable rearrangement.
- Each permutation is checked by comparing every adjacent sum against the very first pair's sum.
- The search stops as soon as a good permutation is found, or reports failure after trying all of them.

---

## Analyze the Brute Force

This method is correct, since it checks every possible rearrangement directly. But the number of distinct permutations grows factorially with n, making this approach entirely infeasible once n grows beyond just a handful of elements, especially given n can be as large as 100.

> **Time and Space Complexity**
> 
> Time: O(n factorial times n), infeasible for anything beyond tiny n.  
> Space: O(n) per candidate permutation.

The brute force wastes enormous effort exploring permutations that are structurally doomed from the start, when a direct frequency count can immediately determine feasibility without ever constructing a single permutation.

---

## Optimize the Solution

Count the frequency of every distinct value in the array, then check whether at most two distinct values exist with frequencies matching the required split between odd and even positions.

- Count how many times each distinct value appears in the array.
- If more than two distinct values exist, immediately report No, since a good array can contain at most two distinct values.
- If exactly one distinct value exists, report Yes, since that single value can fill every position.
- If exactly two distinct values exist, check whether the larger of the two frequencies exactly equals the number of odd positions, which is n plus 1, divided by 2, using integer division.

---

## Optimized Solution

### Dry run for a = [2, 3, 3, 3, 3]

Counting frequencies gives value 2 appearing once and value 3 appearing four times, exactly two distinct values. The array has length 5, so the number of odd positions is 5 plus 1, divided by 2, which is 3. The larger frequency here is 4, which does not equal 3, so the answer is No, matching the expected output.

### Why This Works

Since a good array is entirely determined by exactly one value repeated at every odd position and exactly one value repeated at every even position, the original array's multiset of values must decompose into precisely these two groups. Having more than two distinct values makes this decomposition structurally impossible. Having exactly two distinct values requires their frequencies to exactly match the fixed sizes of the odd and even position groups, and having a single distinct value trivially satisfies both groups at once.

![Counting distinct value frequencies and comparing the larger one against the number of odd positions determines feasibility directly.](../images/cf-1890a-doremy-and-perfect-array/1786265128435-429256180.png)

*Counting distinct value frequencies and comparing the larger one against the number of odd positions determines feasibility directly.*

### Code walkthrough

**python**

```python
def solve(a):
    n = len(a)
    freq = {}
    for x in a:
        freq[x] = freq.get(x, 0) + 1
    if len(freq) > 2:
        return False
    if len(freq) == 1:
        return True
    odd_positions = (n + 1) // 2
    counts = sorted(freq.values())
    return counts[1] == odd_positions
```

**java**

```java
static boolean solve(int[] a) {
    int n = a.length;
    Map<Integer, Integer> freq = new HashMap<>();
    for (int x : a) freq.merge(x, 1, Integer::sum);
    if (freq.size() > 2) return false;
    if (freq.size() == 1) return true;
    int oddPositions = (n + 1) / 2;
    int maxCount = Collections.max(freq.values());
    return maxCount == oddPositions;
}
```

**cpp**

```cpp
bool solve(vector<int>& a) {
    int n = a.size();
    unordered_map<int, int> freq;
    for (int x : a) freq[x]++;
    if (freq.size() > 2) return false;
    if (freq.size() == 1) return true;
    int oddPositions = (n + 1) / 2;
    int maxCount = 0;
    for (auto& [val, cnt] : freq) maxCount = max(maxCount, cnt);
    return maxCount == oddPositions;
}
```

---

## Further Optimization (If Possible)

Since counting frequencies and checking at most two distinct values already runs in linear time relative to the array size, and n is capped at just 100, there is no meaningful further optimization to pursue. The current approach already performs the absolute minimum work needed to determine feasibility.

> **Why There Is Only One Real Rule Here**
> 
> Once the frequency counts are known, checking the distinct value count and comparing the larger frequency against the odd position count is already the simplest possible correctness check.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every permutation) | O(n factorial times n) | O(n) | Correct but infeasible for anything beyond a handful of elements. |
| Optimized (frequency counting) | O(n) | O(n) | The expected answer, exploiting the alternating structure directly. |

---

## Key Takeaways

The core idea is that a good array is forced into a strict two value alternating pattern, so checking whether the original array's value frequencies match the required split between odd and even positions directly determines feasibility without ever constructing a permutation.

### Common Mistakes

- Forgetting that a good array can contain at most two distinct values, and not checking for a third distinct value at all.
- Mixing up which of the two frequencies must match the odd position count versus the even position count.
- Not handling the single distinct value case separately, since it trivially always works regardless of the position split.

### Edge Cases

| Case | Detail |
|---|---|
| n equals 2 | Any pair of two elements is automatically good, since there is only one adjacent sum to satisfy. |
| All elements identical | Always good, since the single value fills both odd and even positions trivially. |
| Exactly two distinct values with a perfect split | Good exactly when the larger frequency matches the number of odd positions. |
| Three or more distinct values | Never good, regardless of their specific frequencies. |

### Interview Tips

This problem rewards recognizing the algebraic consequence of requiring every adjacent sum to be equal, namely that it forces a strict alternating two value pattern. Explaining this derivation clearly, from the adjacent sum equality down to the odd and even position split, demonstrates strong structural reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if adjacent sums needed to differ by a fixed amount instead of being equal, think about how the odd and even position values would then form an arithmetic progression instead of a simple repetition.  
>   
> If they say can you also construct the actual good arrangement, not just determine feasibility, think about placing the majority value at every odd position and the other value at every even position directly.  
>   
> If they say what if the array were circular instead of linear, think about how the first and last elements would also become adjacent, adding an extra constraint.

### Interview Follow up Questions

- How would you construct the actual good arrangement once you know one exists?
- What changes if the array were circular, with the last element also adjacent to the first?
- How would this generalize if adjacent sums needed to form an arithmetic progression instead of staying constant?
- Can you determine the number of distinct good arrangements that exist, rather than just whether one exists?

### Pattern Connections

- Frequency counting problems, where feasibility depends entirely on how many times each distinct value appears.
- Alternating pattern construction problems, where a strict structural constraint forces values into just two repeating groups.
- Rearrangement feasibility problems generally, where checking value counts directly avoids ever generating permutations explicitly.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(n) space, both linear in the size of the input array.

---

## Final Summary

- Pattern: frequency counting combined with a structural observation about alternating positions.
- Core Idea: a good array is forced into a strict alternation between exactly two values, one for every odd position and one for every even position.
- Time: O(n) for the optimized method. Factorial growth for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: the original array's value frequencies must decompose into at most two groups matching the exact split between odd and even positions.
- Interview Difficulty: medium, a clean example of deriving structure from a simple algebraic constraint.
- One line memory trick: at most two distinct values, and the bigger count must match the number of odd positions.

---

# Practice in the code editor

## Problem

An array b_1, b_2, ..., b_n of positive integers is good if all the sums of two adjacent elements are equal to the same value. More formally, the array is good if there exists a k such that b_1 + b_2 = b_2 + b_3 = ... = b_{n-1} + b_n = k.

Doremy has an array a of length n. Now Doremy can permute its elements (change their order) however she wants. Determine if she can make the array good.

Note that in a good array b_1 = b_3 = b_5 = ... and b_2 = b_4 = b_6 = ..., because b_i + b_{i+1} = b_{i+1} + b_{i+2} gives b_i = b_{i+2}. Every array with n = 2 is good.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the length of the array. The second line contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one line: Yes if the elements can be permuted into a good array, or No otherwise. This judge expects exactly Yes or No with this capitalization.

## Examples

**Example 1**

```
Input:  t = 5
n = 2, a = [8, 9]
n = 3, a = [1, 1, 2]
n = 4, a = [1, 1, 4, 5]
n = 5, a = [2, 3, 3, 3, 3]
n = 4, a = [100000, 100000, 100000, 100000]
Output: Yes
Yes
No
No
Yes
```

Test 1: an array of length 2 has only one adjacent sum, so it is good: Yes.
Test 2: the order [1, 2, 1] has sums 3 and 3: Yes.
Test 3: a good array uses at most two different values, but [1, 1, 4, 5] has three: No.
Test 4: in a good array of length 5 one value fills 3 positions and the other 2, but here the counts are 4 and 1: No.
Test 5: all elements are equal, so every adjacent sum is 200000: Yes.

## Constraints

- `1 <= t <= 100`
- `2 <= n <= 100`
- `1 <= a_i <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Requiring every adjacent sum to be equal forces a strict alternation between exactly two values.

</details>

<details><summary>Hint 2</summary>

A good array can contain at most two distinct values.

</details>

<details><summary>Hint 3</summary>

The larger frequency among the two distinct values must exactly equal the number of odd positions, which is (n+1)/2 using integer division.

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
        vector<int> a(n);
        for (auto &x : a) cin >> x;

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
            int[] a = new int[n];
            for (int i = 0; i < n; i++) a[i] = sc.nextInt();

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
        a = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const a = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
5
2
8 9
3
1 1 2
4
1 1 4 5
5
2 3 3 3 3
4
100000 100000 100000 100000
```

Expected output:

```
Yes
Yes
No
No
Yes
```

