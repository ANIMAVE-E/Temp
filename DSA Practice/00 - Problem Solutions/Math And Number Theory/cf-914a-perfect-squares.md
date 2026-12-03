# Perfect Squares

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: math, number-theory, filtering · Category: Math And Number Theory

> Find the largest array value that is not a perfect square, using a direct integer square root check and correctly excluding negative values automatically.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-914a-perfect-squares  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-914a-perfect-squares

## Problem Statement

Given an array of integers, which may include negative values, a perfect square is any value that equals some integer multiplied by itself. It is guaranteed that at least 1 value in the array is not a perfect square. Find the largest value in the array that is not a perfect square.

![Among the values in the array, some are perfect squares and some are not, and the largest of the non perfect squares is the answer.](../images/cf-914a-perfect-squares/1786376980574-891324374.png)

*Among the values in the array, some are perfect squares and some are not, and the largest of the non perfect squares is the answer.*

| Field | Detail |
|---|---|
| Problem Summary | Find the largest array value that is not equal to any integer multiplied by itself. |
| Input | The array length and the array values, which may include negative numbers. |
| Output | The largest value that is not a perfect square. |
| Constraints | At least 1 value is guaranteed not to be a perfect square, so an answer always exists. |
| Requirements | Negative values can never be perfect squares, since squaring any integer always produces a non negative result. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct property filtering, checking a simple mathematical property for every value and tracking the best value among those that fail the property. |
| Difficulty | Beginner |
| Tags | Math, Number Theory, Filtering |
| Interview Focus | Correctly identifying whether an integer is a perfect square using integer arithmetic, especially remembering that negative values are automatically excluded. |

---

## Understand the Problem

For each value in the array, the task is to decide whether it is a perfect square, meaning some integer multiplied by itself produces exactly that value. Negative values can never satisfy this, since squaring any integer always gives a result of 0 or greater. Among every value that fails this perfect square check, the largest one is the answer.

> **A Simple Way to Picture This**
> 
> Picture going through the array 1 value at a time, asking for each one whether it is a perfect square, and keeping a running record of the largest value seen so far among the ones that are not.

---

## Understand with Examples

### Example: array 2, 3, 4, 9

4 equals 2 multiplied by 2, so it is a perfect square. 9 equals 3 multiplied by 3, so it is also a perfect square. 2 and 3 are not perfect squares, since no integer multiplied by itself produces either of them. Among 2 and 3, the larger is 3, so the answer is 3.

![Filtering out the perfect squares 4 and 9 leaves 2 and 3 as candidates, and the larger of those, 3, is the answer.](../images/cf-914a-perfect-squares/1786376982737-876377799.png)

*Filtering out the perfect squares 4 and 9 leaves 2 and 3 as candidates, and the larger of those, 3, is the answer.*

### Example: array negative 4, 3, 9

Negative 4 is negative, so it can never be a perfect square regardless of its magnitude. 9 is a perfect square, since 3 multiplied by 3 equals 9. 3 is not a perfect square. Among negative 4 and 3, both valid candidates, the larger is 3, so the answer is 3.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: any negative value can never be a perfect square, since squaring any integer always produces a value of 0 or greater.  
>   
> Observation 2: for a non negative value, computing its exact integer square root and squaring that root back reveals whether the original value was a perfect square.  
>   
> Observation 3: the answer only needs 1 pass over the array, checking each value's perfect square status and tracking the largest value that fails the check.  
>   
> Observation 4: since the problem guarantees at least 1 non perfect square value exists, no special handling is needed for the case where every value happens to be a perfect square.

![A single pass over the array, checking each value's perfect square status directly, is enough to find the answer.](../images/cf-914a-perfect-squares/1786376984508-791533659.png)

*A single pass over the array, checking each value's perfect square status directly, is enough to find the answer.*

This turns the problem into a single linear scan with a simple perfect square check applied to each value.

---

## Brute Force Solution

A brute force approach might check whether each value is a perfect square by trying every integer starting from 0 upward, squaring it and comparing against the value, stopping once a match is found or the square exceeds the value.

### Step by step algorithm

- For each value in the array, first check whether it is negative, and if so, treat it immediately as not a perfect square.
- Otherwise, try squaring every integer starting from 0 upward, comparing each result against the value.
- Stop trying once a match is found, marking the value as a perfect square, or once the square exceeds the value, marking it as not a perfect square.
- Track the largest value seen so far among every value marked as not a perfect square.
- Report that tracked largest value once every array value has been checked.

![Trying every integer one at a time to check for a perfect square repeats work that a direct square root computation would avoid.](../images/cf-914a-perfect-squares/1786376986853-772387035.png)

*Trying every integer one at a time to check for a perfect square repeats work that a direct square root computation would avoid.*

**python**

```python
def brute_force(a):
    best = None

    for x in a:
        is_square = False
        if x >= 0:
            i = 0
            while i * i <= x:
                if i * i == x:
                    is_square = True
                    break
                i += 1
        if not is_square:
            if best is None or x > best:
                best = x

    return best
```

**java**

```java
static int bruteForce(int[] a) {
    // Try squaring every integer from 0 upward for each value, checking
    // for a match, and tracking the largest non matching value.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& a) {
    // Try squaring every integer from 0 upward for each value, checking
    // for a match, and tracking the largest non matching value.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return 0;
}
```

### Why the code is written this way

- Every value's perfect square status is checked directly by trying candidate integers, guaranteeing correctness.
- Negative values are handled immediately without attempting any square root computation on them.
- This approach works correctly, but trying every integer 1 at a time is unnecessary once a direct square root computation is available.

---

## Analyze the Brute Force

Trying every integer starting from 0 upward for each value means the work for a single value can take time proportional to the square root of that value, which, while not enormous, is entirely unnecessary once a direct integer square root computation is available.

> **Time and Space Complexity**
> 
> Time: O(array length times the square root of the largest value), from trying integers 1 at a time for each value.  
> Space: O(1) additional space beyond the running best value.

This motivates replacing the incremental search with a direct integer square root computation for each value.

---

## Optimize the Solution

For each value, immediately treat negative values as not perfect squares, and for non negative values, compute the integer square root directly and square it back to check for an exact match, tracking the largest value among every value that fails the check.

- Start with no answer tracked yet.
- For each value in the array, check whether it is negative, and if so, treat it as not a perfect square immediately.
- Otherwise, compute the integer square root of the value directly, then square that root back.
- If the squared root matches the original value, the value is a perfect square and is skipped.
- Otherwise, update the tracked answer if this value is larger than the current tracked answer.

---

## Optimized Solution

### Dry run for array negative 4, 3, 9

Negative 4 is negative, so it is immediately treated as not a perfect square, and the tracked answer becomes negative 4. 3 is non negative, and its integer square root is 1, which squared back gives 1, not matching 3, so 3 is not a perfect square, and since 3 is larger than negative 4, the tracked answer becomes 3. 9 is non negative, and its integer square root is 3, which squared back gives exactly 9, matching, so 9 is a perfect square and is skipped. The final tracked answer is 3.

### Why This Works

Since squaring any integer always produces a value of 0 or greater, negative values can be identified as non perfect squares without any computation at all. For non negative values, the integer square root, when squared back, exactly reconstructs the original value if and only if that value truly is a perfect square, making this a precise and direct check. Tracking the largest value across every value that fails this check, in a single pass, correctly finds the overall answer.

![Checking each value once with a direct integer square root computation replaces the incremental search entirely.](../images/cf-914a-perfect-squares/1786376988490-45562021.png)

*Checking each value once with a direct integer square root computation replaces the incremental search entirely.*

### Code walkthrough

**python**

```python
import math

def solve(a):
    best = None

    for x in a:
        if x >= 0:
            root = math.isqrt(x)
            if root * root == x:
                continue
        if best is None or x > best:
            best = x

    return best
```

**java**

```java
static int solve(int[] a) {
    Integer best = null;

    for (int x : a) {
        if (x >= 0) {
            int root = (int) Math.sqrt(x);
            while (root * root > x) root--;
            while ((root + 1) * (root + 1) <= x) root++;
            if (root * root == x) continue;
        }
        if (best == null || x > best) best = x;
    }
    return best;
}
```

**cpp**

```cpp
int solve(vector<int>& a) {
    bool found = false;
    int best = 0;

    for (int x : a) {
        if (x >= 0) {
            long long root = (long long) sqrt((double) x);
            while (root * root > x) root--;
            while ((root + 1) * (root + 1) <= x) root++;
            if (root * root == x) continue;
        }
        if (!found || x > best) { best = x; found = true; }
    }
    return best;
}
```

---

## Further Optimization (If Possible)

Since every value must be examined at least once to know whether it belongs in the array at all, and each value's perfect square check takes only constant time using a direct integer square root computation, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> Every value must be examined at least once, which is already achieved in a single pass with a constant time check per value, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every integer incrementally) | O(array length times square root of the largest value) | O(1) additional space | Correct but repeats work that a direct square root computation avoids. |
| Direct integer square root check | O(array length) | O(1) additional space | The expected and correct approach, checking each value with a constant time computation. |

---

## Key Takeaways

The core idea is that a value is a perfect square exactly when its integer square root, squared back, reconstructs the original value, with negative values automatically excluded since squaring can never produce them, letting a single linear pass find the largest non perfect square value.

### Common Mistakes

- Attempting to compute a square root directly on a negative value instead of handling it as an automatic non perfect square.
- Using floating point square root without correcting for rounding errors before comparing.
- Forgetting to track the largest non perfect square value correctly when the very first value happens to be a perfect square.
- Assuming 0 is not a perfect square, when it actually is, since 0 multiplied by 0 equals 0.

### Edge Cases

| Case | Detail |
|---|---|
| An array containing 0 | Correctly treated as a perfect square, since 0 times 0 equals 0. |
| An array containing only 1 non perfect square value | Correctly handled, that single value becomes the answer directly. |
| An array with large negative values alongside small perfect squares | Correctly still picks the largest non perfect square, even if it is negative, when no positive non square exists. |
| A value exactly at the boundary of the allowed range | Correctly handled by the same integer square root check, with no special casing needed. |

### Interview Tips

This problem rewards careful handling of a simple mathematical property, especially remembering that negative numbers behave differently under squaring than positive numbers do. Clearly explaining why negative values are automatically excluded, and why an integer square root check is safer than a floating point one, demonstrates careful attention to correctness.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the array also excluded perfect cubes instead of perfect squares, think about how the same integer root and reconstruction technique would generalize directly.  
>   
> If they say what if you needed the smallest non perfect square instead of the largest, think about how the same single pass would just track a minimum instead of a maximum.  
>   
> If they say can you avoid floating point entirely, think about using an integer based square root routine that never introduces rounding error.

### Interview Follow up Questions

- How would this approach generalize to checking for perfect cubes or other perfect powers instead of perfect squares?
- How would you find the smallest non perfect square value instead of the largest?
- What would change if the array could be extremely large, requiring careful attention to overflow when squaring the root back?
- Can you implement an integer square root routine that avoids floating point entirely?

### Pattern Connections

- Direct property filtering, a pattern that appears whenever a simple mathematical test needs to be applied independently to every element.
- Integer square root computation, a foundational number theory technique used across many problems involving perfect powers.
- Tracking a running best value while filtering, a widely applicable combination for single pass array problems.

> **Complexity Summary**
> 
> The direct integer square root check approach runs in O(array length) time, from a single pass with a constant time check per value, using O(1) additional space.

---

## Final Summary

- Pattern: direct property filtering using an integer square root check.
- Core Idea: a value is a perfect square exactly when its integer square root, squared back, equals the original value, and negative values are automatically excluded.
- Time: O(array length), from a single pass with a constant time check per value.
- Space: O(1) additional space beyond the running best value.
- Most Important Observation: negative values can never be perfect squares, since squaring always produces a non negative result.
- Interview Difficulty: beginner, a clean introduction to careful numeric property checking.
- One line memory trick: square the root back and compare, and remember negatives are always safe to skip.

---

# Practice in the code editor

## Problem

Given an array a_1, a_2, ..., a_n of n integers, find the largest number in the array that is not a perfect square.

A number x is said to be a perfect square if there exists an integer y such that x = y^2.

Notes:
- Negative numbers are never perfect squares.
- 0 is a perfect square, because 0 = 0^2.
- It is guaranteed that at least one element of the array is not a perfect square, so the answer always exists.
- The array may contain repeated values.

Input format:
The first line contains a single integer n, the number of elements. The second line contains n integers a_1, a_2, ..., a_n separated by spaces.

Output format:
Print a single integer, the largest number in the array which is not a perfect square.

## Examples

**Example 1**

```
Input:  n = 4, a = [2,3,4,9]
Output: 3
```

4 = 2^2 and 9 = 3^2 are perfect squares. Of the remaining numbers 2 and 3, the largest is 3.
**Example 2**

```
Input:  n = 3, a = [-4,3,9]
Output: 3
```

9 is a perfect square. -4 is negative, so it is not a perfect square, but 3 is larger. The answer is 3.
**Example 3**

```
Input:  n = 2, a = [0,5]
Output: 5
```

0 = 0^2 is a perfect square, so the answer is 5.

## Constraints

- `1 <= n <= 1000`
- `-10^6 <= a_i <= 10^6`
- `At least one element is not a perfect square`

## Hints

<details><summary>Hint 1</summary>

Negative values can never be perfect squares, since squaring always gives a non negative result.

</details>

<details><summary>Hint 2</summary>

For non negative values, compute the integer square root and square it back to check for an exact match.

</details>

<details><summary>Hint 3</summary>

Track the largest value among every value that fails the perfect square check.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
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
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
2 3 4 9
```

Expected output:

```
3
```

