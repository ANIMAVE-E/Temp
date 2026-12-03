# Integral Array

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: math, number-theory, sieve · Category: Math And Number Theory

> Determine whether every pair of array values produces a floor division result also present in the array, using a harmonic sieve sweep over blocks for each distinct present value.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1132e-integral-array  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1132e-integral-array

## Problem Statement

An array of positive integers is called integral if, for every pair of values x and y taken from the array with x at least y, the value of x divided by y, rounded down, also appears somewhere in the array. Given an array, determine whether it is integral.

![Every pair of array values, taken with the larger one first, must produce a floor division result that also appears somewhere in the array.](../images/cf-1132e-integral-array/1786379671110-209493877.png)

*Every pair of array values, taken with the larger one first, must produce a floor division result that also appears somewhere in the array.*

| Field | Detail |
|---|---|
| Problem Summary | Determine whether every pair of array values produces a floor division result that also appears in the array. |
| Input | The array of positive integers. |
| Output | Yes if the array is integral, No otherwise. |
| Constraints | The array length and the largest allowed value both stay large enough that checking every pair directly is far too slow. |
| Requirements | Only the larger value divided by the smaller matters for each pair, and the result only needs to appear somewhere in the array, not at any particular position. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Harmonic sieve checking, recognizing that fixing the smaller value in each pair and sweeping through consecutive equal sized blocks of the larger value replaces checking every individual pair with a small number of range checks per distinct value. |
| Difficulty | Advanced |
| Tags | Math, Number Theory, Sieve |
| Interview Focus | Recognizing that floor division results repeat across consecutive ranges of the larger value for a fixed smaller value, turning an all pairs check into a much smaller sweep over blocks, one for each distinct present value. |

---

## Understand the Problem

Checking every pair of values directly would require comparing every value against every other value present, which becomes far too slow once the array or its value range grows large. However, for a fixed smaller value y, every larger value x within the same block of y consecutive integers produces the exact same floor division result when divided by y, since floor division only changes value at block boundaries. This means checking a fixed y against every possible larger value can be done by sweeping through these blocks directly, checking whether any array value falls inside each block, rather than checking every individual value one at a time.

> **A Simple Way to Picture This**
> 
> Picture laying out every possible value on a number line and, for each distinct value actually present, marking off consecutive equal sized blocks along that line, since every value inside 1 block gives the exact same floor division result when divided by that present value.

---

## Understand with Examples

### Example: array 1, 2, 4

Checking every pair with the larger value first, 4 divided by 2 rounded down is 2, which is present. 4 divided by 1 rounded down is 4, present. 2 divided by 2 rounded down is 1, present. Every other pair reduces to 1 through a value divided by itself, always present here. Every pair checks out, so this array is integral.

![Every pair among 1, 2, and 4 produces a floor division result that is itself present, confirming the array is integral.](../images/cf-1132e-integral-array/1786379673279-34600366.png)

*Every pair among 1, 2, and 4 produces a floor division result that is itself present, confirming the array is integral.*

### Example: array 2, 4

Checking the pair with both values equal to 2, 2 divided by 2 rounded down is 1, but 1 does not appear anywhere in this array. This single failing pair is enough to conclude the array is not integral.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: for a fixed smaller value y, every larger value x within the same consecutive block of y integers produces the exact same floor division result.  
>   
> Observation 2: this means checking a fixed y against every value in a whole block only requires knowing whether any array value falls inside that block, not checking each one individually.  
>   
> Observation 3: sweeping through these blocks for a single y takes time proportional to the largest allowed value divided by y.  
>   
> Observation 4: summing this sweep cost across every distinct value actually present in the array gives a total cost that grows much slower than checking every pair directly.  
>   
> Observation 5: a running count of how many array values fall at or below any given point answers each block's presence check instantly.

![Sweeping through blocks for each distinct present value, rather than checking every pair, is what keeps the total work manageable.](../images/cf-1132e-integral-array/1786379675038-963323720.png)

*Sweeping through blocks for each distinct present value, rather than checking every pair, is what keeps the total work manageable.*

This turns the problem into a sieve style sweep, checking a small number of blocks for each distinct value actually present in the array.

---

## Brute Force Solution

A brute force approach might check every possible pair of values from the array directly, computing the floor division result for each pair and verifying that result is also present in the array.

### Step by step algorithm

- Collect every distinct value present in the array into a lookup structure.
- For every pair of distinct values x and y, with x at least y, compute x divided by y, rounded down.
- Check whether that result appears in the lookup structure.
- If any pair fails this check, report that the array is not integral.
- If every pair passes, report that the array is integral.

![Checking every possible pair of distinct values directly repeats far more comparisons than the sieve style sweep actually needs.](../images/cf-1132e-integral-array/1786379676754-551962217.png)

*Checking every possible pair of distinct values directly repeats far more comparisons than the sieve style sweep actually needs.*

**python**

```python
def brute_force(values):
    present = set(values)

    for x in present:
        for y in present:
            if x >= y:
                if (x // y) not in present:
                    return False

    return True
```

**java**

```java
static boolean bruteForce(Set<Integer> present) {
    // Check every possible pair of distinct present values directly,
    // verifying the floor division result also appears in the set.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return true;
}
```

**cpp**

```cpp
bool bruteForce(unordered_set<int>& present) {
    // Check every possible pair of distinct present values directly,
    // verifying the floor division result also appears in the set.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return true;
}
```

### Why the code is written this way

- Every pair of distinct present values is checked directly, guaranteeing correctness by exhaustive comparison.
- A set lookup keeps each individual presence check fast on its own.
- This approach works correctly on small arrays, but the number of pairs grows with the square of the number of distinct values, far too slow at the actual problem's guaranteed scale.

---

## Analyze the Brute Force

Checking every pair of distinct present values means the total number of comparisons grows with the square of how many distinct values are present, which becomes completely impractical once the array or its value range approaches the actual problem's guaranteed scale of up to 1 million.

> **Time and Space Complexity**
> 
> Time: O(the square of the number of distinct present values), from checking every pair directly.  
> Space: O(the number of distinct present values), for the lookup structure.

This motivates replacing individual pair checks with a sweep over blocks, since floor division results repeat across entire ranges of the larger value.

---

## Optimize the Solution

Build a running count of how many array values fall at or below any given point, then for each distinct value actually present, sweep through consecutive blocks of that size across the full range of possible values, checking with the running count whether any array value falls inside each block, and if so, confirming that block's shared floor division result is also present.

![A running count answering range presence checks instantly is what makes the block sweep efficient for every distinct present value.](../images/cf-1132e-integral-array/1786379678577-295873098.png)

*A running count answering range presence checks instantly is what makes the block sweep efficient for every distinct present value.*

- Mark every distinct value present in the array, up to the largest allowed value.
- Build a running count of how many marked values fall at or below each point, allowing any range to be checked for a marked value instantly.
- For each distinct value y actually present, sweep through consecutive blocks of size y, starting from y itself up to the largest allowed value.
- For each block, use the running count to check whether any array value falls inside it.
- If so, confirm that the block's shared floor division result, its position in the sweep, is itself marked as present, reporting failure immediately if not.

---

## Optimized Solution

### Dry run for array 2, 4

The distinct present values are 2 and 4. Sweeping blocks of size 2, the first block covers values 2 and 3, sharing a floor division result of 1 when divided by 2. Since 2 itself falls inside this block, and 2 is present in the array, this block requires 1 to be present. But 1 is not marked as present, so this check fails immediately, correctly reporting that the array is not integral.

### Why This Works

Since floor division only changes value at block boundaries, every value within a single block of size y shares exactly the same floor division result when divided by y, so checking whether any array value falls inside that block, using the running count, is exactly equivalent to checking every individual value in that block one at a time. Sweeping this way for every distinct present value, rather than every individual array value, and stopping the sweep once blocks exceed the largest allowed value, checks every truly relevant pair while avoiding the enormous redundancy of comparing every value against every other value directly.

![Each block's shared quotient is checked once per distinct present value, matching every relevant pair without ever comparing individual values directly.](../images/cf-1132e-integral-array/1786379680406-785471384.png)

*Each block's shared quotient is checked once per distinct present value, matching every relevant pair without ever comparing individual values directly.*

### Code walkthrough

**python**

```python
def solve(values, max_val):
    present = [False] * (max_val + 1)
    for v in values:
        present[v] = True

    prefix = [0] * (max_val + 1)
    for i in range(1, max_val + 1):
        prefix[i] = prefix[i - 1] + (1 if present[i] else 0)

    def any_present_in_range(l, r):
        if l > max_val:
            return False
        r = min(r, max_val)
        return prefix[r] - prefix[l - 1] > 0

    for y in range(1, max_val + 1):
        if not present[y]:
            continue
        k = 1
        while k * y <= max_val:
            l = k * y
            r = min((k + 1) * y - 1, max_val)
            if any_present_in_range(l, r) and not present[k]:
                return False
            k += 1

    return True
```

**java**

```java
static boolean solve(boolean[] present, int maxVal) {
    int[] prefix = new int[maxVal + 1];
    for (int i = 1; i <= maxVal; i++) {
        prefix[i] = prefix[i - 1] + (present[i] ? 1 : 0);
    }

    for (int y = 1; y <= maxVal; y++) {
        if (!present[y]) continue;
        for (int k = 1; (long) k * y <= maxVal; k++) {
            int l = k * y;
            int r = Math.min((k + 1) * y - 1, maxVal);
            boolean anyPresent = prefix[r] - prefix[l - 1] > 0;
            if (anyPresent && !present[k]) return false;
        }
    }
    return true;
}
```

**cpp**

```cpp
bool solve(vector<bool>& present, int maxVal) {
    vector<int> prefix(maxVal + 1, 0);
    for (int i = 1; i <= maxVal; i++) {
        prefix[i] = prefix[i - 1] + (present[i] ? 1 : 0);
    }

    for (int y = 1; y <= maxVal; y++) {
        if (!present[y]) continue;
        for (long long k = 1; k * y <= maxVal; k++) {
            int l = k * y;
            int r = min((int)((k + 1) * y - 1), maxVal);
            bool anyPresent = prefix[r] - prefix[l - 1] > 0;
            if (anyPresent && !present[k]) return false;
        }
    }
    return true;
}
```

---

## Further Optimization (If Possible)

Since the sweep for each distinct present value y only ever visits about the largest allowed value divided by y blocks, and this sums across every distinct present value to a total proportional to the largest allowed value times the harmonic sum, this approach already matches the well known bound for this style of divisor sweep, so no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> The total number of blocks visited across every distinct present value already matches the classic harmonic sum bound for divisor style sweeps, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every pair directly) | O(the square of the number of distinct present values) | O(the number of distinct present values) | Correct on small arrays only, completely impractical at the actual problem's guaranteed scale. |
| Harmonic sieve block sweep | O(the largest allowed value times its harmonic sum) | O(the largest allowed value) | The expected and correct approach, directly exploiting how floor division repeats across blocks. |

---

## Key Takeaways

The core idea is that floor division results repeat across entire consecutive blocks for a fixed smaller value, so sweeping through blocks for every distinct present value, using a running count for instant range presence checks, replaces checking every individual pair directly.

### Common Mistakes

- Iterating over every array element instead of only its distinct present values, wasting time on duplicates.
- Forgetting that block boundaries shift as the sweep multiplier increases, and miscomputing the block's range.
- Checking the wrong direction of division, computing y divided by x instead of x divided by y.
- Forgetting to stop the sweep once the block's starting point exceeds the largest allowed value.

### Edge Cases

| Case | Detail |
|---|---|
| An array containing only the value 1 | Correctly identified as integral, since 1 divided by 1 rounded down is 1, already present. |
| An array missing the value 1 entirely | Correctly identified as not integral, since any value divided by itself always requires 1 to be present. |
| An array with many duplicate values | Correctly handled by sweeping only over distinct present values, ignoring duplicate counts. |
| An array containing the largest allowed value | Correctly handled by the same sweep, bounded naturally by that largest value. |

### Interview Tips

This problem rewards recognizing that a seemingly all pairs condition actually has enormous internal repetition, since floor division results stay constant across whole ranges. Clearly explaining why sweeping blocks for each distinct present value, rather than checking every value pair individually, achieves the same correctness with far less work demonstrates strong number theoretic and algorithmic reasoning together.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the condition used ceiling division instead of floor division, think about how the block boundaries computing each shared quotient would need to shift.  
>   
> If they say what if the array needed to be modified minimally to become integral, think about how the block sweep could also identify exactly which values are missing.  
>   
> If they say can you bound the total work done across every distinct present value, think about the classic harmonic sum bound that governs divisor style sweeps like this one.

### Interview Follow up Questions

- How would you modify this approach to report every missing value needed to make the array integral, rather than just a yes or no answer?
- Can you explain why summing the sweep cost across every distinct present value gives a manageable total rather than growing too quickly?
- What would change if the condition required x divided by y to be a perfect match rather than a floor division result?
- How would this approach need to change if array values could be much larger relative to the array's length?

### Pattern Connections

- Harmonic sieve sweeping, a foundational technique for divisor and floor division style conditions across a bounded range of values.
- Range presence checking using a running count, a widely useful technique whenever many range queries need instant answers.
- Exploiting repeated structure within blocks, a valuable general technique for avoiding pairwise comparisons.

> **Complexity Summary**
> 
> The harmonic sieve block sweep approach runs in O(the largest allowed value times its harmonic sum) time, using O(the largest allowed value) space for the presence and running count arrays.

---

## Final Summary

- Pattern: harmonic sieve block sweep for a floor division closure condition.
- Core Idea: floor division results repeat across whole blocks for a fixed smaller value, so sweeping blocks for each distinct present value replaces checking every pair.
- Time: O(the largest allowed value times its harmonic sum), from summing the block sweep across every distinct present value.
- Space: O(the largest allowed value), for the presence and running count arrays.
- Most Important Observation: every value within a single block of a fixed size shares exactly the same floor division result.
- Interview Difficulty: advanced, since recognizing the harmonic sieve structure takes real algorithmic insight.
- One line memory trick: sweep blocks per present value, and let a running count answer every range check instantly.

---

# Practice in the code editor

## Problem

You are given an array a of n positive integers. Call the array integral if for any two numbers x and y from this array with x >= y, the number floor(x / y), that is x divided by y rounded down, is also in the array.

The two numbers x and y do not have to be different elements; for example, choosing the same element twice requires floor(x / x) = 1 to be in the array.

You are guaranteed that all numbers in a do not exceed c. Check whether the array is integral. The original problem contains several test cases; this version contains a single array.

Input format: The first line contains two integers n and c, the length of the array and the upper bound of its values. The second line contains n integers a_1, a_2, ..., a_n.

Output format: Print YES if the array is integral, otherwise print NO.

## Examples

**Example 1**

```
Input:  n = 3, c = 4, a = [1,2,4]
Output: YES
```

Every quotient is present: 1/1 = 1, 2/1 = 2, 2/2 = 1, 4/1 = 4, 4/2 = 2 and 4/4 = 1. The array is integral.
**Example 2**

```
Input:  n = 2, c = 4, a = [2,4]
Output: NO
```

floor(2 / 2) = 1 is not in the array, so it is not integral.
**Example 3**

```
Input:  n = 1, c = 2, a = [2]
Output: NO
```

floor(2 / 2) = 1 is missing, so the answer is NO.

## Constraints

- `1 <= n <= 10^6`
- `1 <= c <= 10^6`
- `1 <= a_i <= c`

## Hints

<details><summary>Hint 1</summary>

Every value in the array must satisfy: itself divided by itself, rounded down, equals 1, so 1 must always be present.

</details>

<details><summary>Hint 2</summary>

For a fixed smaller value, floor division results repeat across whole consecutive blocks.

</details>

<details><summary>Hint 3</summary>

Sweep blocks for each distinct present value, using a running count to check block presence instantly.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, c;
    cin >> n >> c;
    vector<int> a(n);
    for (auto &v : a) cin >> v;

    // Write your solution here.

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
        int c = sc.nextInt();
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n, c = map(int, input().split())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, c] = lines[0].split(' ').map(Number);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
3 4
1 2 4
```

Expected output:

```
YES
```

