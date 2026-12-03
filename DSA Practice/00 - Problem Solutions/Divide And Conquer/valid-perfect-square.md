# Valid Perfect Square

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: binary-search, math, divide-and-conquer · Category: Divide And Conquer

> Brute force to optimized: linear incrementing versus binary search on the candidate square root, exploiting monotonicity.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/valid-perfect-square  
Code editor: https://algorithmxlr8.io/solve-dsa/valid-perfect-square

## 1. Problem Statement

**Problem Summary:** Given a positive integer num, return true if it is a perfect square (there exists a positive integer k such that k times k equals num), without using any built-in library function like sqrt.

![](../images/valid-perfect-square/1785416609938-130532783.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | num, a positive integer |
| Output | true if num is a perfect square, false otherwise |
| Goal | Determine perfect-square status without built-in sqrt functions, efficiently |
| Constraints | 1 <= num <= 2^31 - 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Find an integer k such that k*k equals a target", without using sqrt | Binary search on the candidate value k, exploiting that k*k grows monotonically |
| Large value range (up to about 2^31) | A linear scan of candidates would be too slow; binary search gives O(log num) |

---

## 3. Understand the Problem

As k increases from 1 upward, k*k strictly increases as well. This monotonic relationship means a binary search over candidate k values can locate a match (or confirm none exists) far faster than testing every k from 1 upward.

> **Analogy: Guessing a Box's Volume by Guessing its Side Length**
> 
> Picture trying to determine if a given volume could belong to a perfectly cubic (here, square) box, by guessing candidate side lengths. Since larger side lengths always give larger volumes, you can narrow your guess by half each time instead of trying every possible side length one by one.

![](../images/valid-perfect-square/1785416611778-522881495.png)

*Since k*k grows monotonically with k, binary search directly applies to finding a matching k*

---

## 4. Understand with Examples

### Example: num = 16

Result: true, since 4 times 4 equals 16.

---

## 5. How Should We Think?

Before testing every candidate k starting from 1, notice that k*k is a strictly increasing function of k, which is precisely the condition needed to apply binary search: narrow the range of possible k values by comparing mid*mid to num at each step.

> 💡 **Building the Intuition**
> 
> Observation 1: If k*k equals num, k is exactly the value being searched for; if k*k is less than num, any valid k (if it exists) must be larger; if k*k is greater than num, any valid k must be smaller.  
>   
> Observation 2: This three-way comparison is exactly the structure of a standard binary search, just applied to the candidate square root instead of directly to array elements.  
>   
> Observation 3: The search range for k can start at [1, num], since for num >= 1, the true square root (if num is a perfect square) always lies within this range.  
>   
> Observation 4: If the search range is exhausted (lo exceeds hi) without finding an exact match, num is not a perfect square.

This leads to binary searching over candidate k in [1, num], comparing mid*mid to num at each step, returning true immediately on an exact match, and false if the search range is exhausted.

---

## 6. Brute Force Solution

Try k = 1, 2, 3, ... incrementally, stopping as soon as k*k reaches or exceeds num.

### Step by step algorithm

- Start with k = 1.
- While k*k is less than num, increment k.
- Once the loop stops, check whether k*k exactly equals num.

**python**

```python
def is_perfect_square_brute(num):
    k = 1
    while k * k < num:                 # linear scan upward
        k += 1
    return k * k == num
```

**java**

```java
public class Main {
    static boolean isPerfectSquareBrute(int num) {
        long k = 1;
        while (k * k < num) k++;         // linear scan upward
        return k * k == num;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isPerfectSquareBrute(long long num) {
    long long k = 1;
    while (k * k < num) k++;           // linear scan upward
    return k * k == num;
}
```

### Why the code is written this way

- Incrementing k by 1 and checking k*k against num directly follows the definition of a perfect square.
- This is correct, but for large num (up to about 2^31), the loop could run up to about 46,340 iterations, noticeably slower than a logarithmic search.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(sqrt(num)), incrementing k until k*k reaches num.  
> **Space:** O(1).

**Limitation:** since k*k is monotonic in k, binary search can locate the answer in O(log num) instead of O(sqrt(num)), a significant improvement for large num.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why linear incrementing is unnecessary: k*k as a function of k is strictly increasing, so testing a candidate mid and comparing mid*mid to num immediately reveals which half of the remaining range can be discarded.  
>   
> How the search proceeds: maintain lo and hi bounds on the candidate k; at each step, compute mid, compare mid*mid to num, and narrow the range exactly as in standard binary search on a sorted sequence of squares.  
>   
> Handling large num: using a 64-bit (or Python's arbitrary precision) integer type for mid*mid avoids overflow issues when num is near its upper constraint.  
>   
> The core idea: binary search directly on the candidate k, using the monotonicity of k*k as the ordering.

Binary search with lo=1, hi=num. At each step, compute mid*mid; return true on an exact match, otherwise narrow the range based on whether mid*mid is less than or greater than num.

---

## 9. Optimized Solution

### Dry run for num = 16

| lo | hi | mid | mid*mid | Action |
|---|---|---|---|---|
| 1 | 16 | 8 | 64 | 64 > 16, hi = 7 |
| 1 | 7 | 4 | 16 | 16 == 16, return true |

![](../images/valid-perfect-square/1785416614807-500275727.png)

*Binary search directly on the candidate k, halving the range using mid*mid comparisons*

**python**

```python
def is_perfect_square(num):
    lo, hi = 1, num
    while lo <= hi:
        mid = lo + (hi - lo) // 2
        sq = mid * mid
        if sq == num:
            return True
        if sq < num:
            lo = mid + 1                # candidate too small, search larger
        else:
            hi = mid - 1                 # candidate too large, search smaller
    return False
```

**java**

```java
public class Main {
    static boolean isPerfectSquare(int num) {
        long lo = 1, hi = num;
        while (lo <= hi) {
            long mid = lo + (hi - lo) / 2;
            long sq = mid * mid;
            if (sq == num) return true;
            if (sq < num) lo = mid + 1;      // too small, search larger
            else hi = mid - 1;                // too large, search smaller
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isPerfectSquare(long long num) {
    long long lo = 1, hi = num;
    while (lo <= hi) {
        long long mid = lo + (hi - lo) / 2;
        long long sq = mid * mid;
        if (sq == num) return true;
        if (sq < num) lo = mid + 1;          // too small, search larger
        else hi = mid - 1;                    // too large, search smaller
    }
    return false;
}
```

### Why This Works

Since k*k is strictly increasing as k increases, the standard binary search invariant holds perfectly: if mid*mid is less than num, every k = mid is too large. This guarantees the search converges correctly to an exact match if one exists, or exhausts the range if num is not a perfect square.

> **Time and Space Complexity**
> 
> **Time:** O(log num), halving the search range each step.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Linear increment | O(sqrt(num)) | O(1) | Correct, but slower for large num. |
| Binary search on candidate k | O(log num) | O(1) | The expected, efficient solution. |

---

## 11. Key Takeaways

Valid Perfect Square is a clean example of applying binary search to a monotonic FUNCTION (k*k as a function of k) rather than to a literal sorted array, a technique often called "binary search on the answer."

### Common Mistakes

- Using a 32-bit integer type for mid*mid without care, risking overflow when num is near 2^31 - 1.
- Forgetting num=1 is itself a perfect square (1*1=1), an edge case worth double-checking.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| num = 1 | True, since 1*1 = 1. |
| num is one less than a perfect square (e.g., 15) | False, correctly detected once the binary search range is exhausted without an exact match. |

### Interview Tips

Explicitly naming this as "binary search on the answer" (searching over candidate k values rather than array indices) shows awareness of this reusable technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"determine a property without using a built-in math function"**, think: binary search on the candidate value itself, using monotonicity.

### Interview Follow-up Questions

- How would you adapt this to compute the integer square root (floor of sqrt), not just check perfect-square status?
- How would you use Newton's method as an alternative, and how would its convergence speed compare?

### Pattern Connections

- Sqrt(x), the closely related "compute the integer square root" problem using the same binary search technique.
- Any "binary search on the answer" problem, where a monotonic property of a candidate value replaces direct array search.

> **Complexity Summary**
> 
> The linear increment approach runs in O(sqrt(num)) time; the binary search approach runs in O(log num) time, both using O(1) space.

---

## 12. Final Summary

- **Pattern:** binary search on the answer, exploiting the monotonicity of k*k as a function of k.
- **Core Idea:** binary search candidate k values in [1, num], comparing mid*mid to num, narrowing the range until an exact match is found or the range is exhausted.
- **Time:** O(sqrt(num)) for the linear approach, O(log num) for the optimized binary search.
- **Space:** O(1) for both.
- **Most Important Observation:** binary search applies to any monotonic function of a candidate value, not just literal sorted arrays.
- **Interview Difficulty:** a clean, accessible introduction to "binary search on the answer."
- **One line memory trick:** binary search candidate k; mid*mid too small means go bigger, too big means go smaller.

---

# Practice in the code editor

## Problem

Given a positive integer num, return true if num is a perfect square or false otherwise.

A perfect square is an integer that is the square of an integer. In other words, it is the product of some integer with itself. For example, 1, 4, 9 and 16 are perfect squares, while 2, 14 and 15 are not.

You must not use any built-in library function, such as sqrt.

Input format: a single line containing the integer num.

Output format: print true if num is a perfect square, otherwise print false.

## Examples

**Example 1**

```
Input:  num = 16
Output: true
```

We return true because 4 * 4 = 16 and 4 is an integer.
**Example 2**

```
Input:  num = 14
Output: false
```

We return false because 3.742 * 3.742 = 14 and 3.742 is not an integer.

## Constraints

- `1 <= num <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

k*k grows monotonically as k increases.

</details>

<details><summary>Hint 2</summary>

Binary search candidate k in [1, num].

</details>

<details><summary>Hint 3</summary>

Compare mid*mid to num, narrowing the range accordingly; use a wide integer type to avoid overflow.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long num;
    cin >> num;

    // Write your solution here.
    // Print "true" or "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long num = sc.nextLong();

        // Write your solution here.
        // Print "true" or "false".
    }
}

```

**python**

```python
def main():
    num = int(input())

    # Write your solution here.
    # Print "true" or "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const num = parseInt(data[0]);

// Write your solution here.
// Print "true" or "false".

```

## Sample test cases

**Test 1**

Input:

```
16
```

Expected output:

```
true
```

