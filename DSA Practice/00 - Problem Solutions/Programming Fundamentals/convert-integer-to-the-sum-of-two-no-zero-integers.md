# Convert Integer to the Sum of Two No-Zero Integers

Difficulty: **Beginner** · Level 1 · 5 min read · Tags: math, simulation · Category: Programming Fundamentals

> Brute force to optimized: checking every pair (a, b) versus scanning a single value of a and deriving b.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/convert-integer-to-the-sum-of-two-no-zero-integers  
Code editor: https://algorithmxlr8.io/solve-dsa/convert-integer-to-the-sum-of-two-no-zero-integers

## 1. Problem Statement

**Problem Summary:** Split n into two positive integers a and b with a + b = n such that neither a nor b contains the digit 0. Here we return the pair with the smallest a.

| Aspect | Detail |
|---|---|
| Input | An integer n with 2 <= n <= 10^4 |
| Output | Two No-Zero integers a and b with a + b = n (smallest a) |
| Key Insight | Once a is fixed, b = n - a is forced, so only a needs to be searched |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Find two numbers that add up to n" | Fix one number, the other is determined |
| A digit based property (no zero) | A helper that checks digits with % 10 and / 10 |
| Small n | A simple scan is fast enough |

---

## 3. Understand the Problem

A pair is valid when both numbers are positive, they add up to n, and neither has a 0 digit. Because a + b = n, choosing a decides b. So we can try a = 1, 2, 3 and so on, compute b, and stop at the first pair where both numbers pass the zero digit check. Starting from 1 also guarantees we return the smallest a.

> **Analogy: Splitting a Bill**
> 
> Two friends split a bill of n rupees but refuse any amount with a 0 in it. You offer your friend 1 rupee and pay the rest, check both amounts, and keep increasing the first amount until neither number shows a zero.

---

## 4. Understand with Examples

### Example: n = 11

a = 1 gives b = 10 (has a zero). a = 2 gives b = 9, valid. Answer [2, 9].

### Example: n = 1010

For a = 1..10, either a = 10 or b (1009, 1008, ..., 1000) contains a 0. a = 11 gives b = 999, valid. Answer [11, 999].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: b is fully determined by a, so pairs do not need a double loop.  
>   
> Observation 2: Checking for a zero digit takes O(log n) using repeated division by 10.  
>   
> Observation 3: Numbers without a zero are very common, so the scan stops after only a few steps in practice.

So a single loop over a with a digit check is both simple and fast.

---

## 6. Brute Force Solution

Try every pair (a, b) with 1 <= a, b < n. Keep the first pair with a + b = n where both are No-Zero integers. Looping a in increasing order gives the smallest a.

**python**

```python
def get_no_zero_integers(n):
    def no_zero(x):
        return "0" not in str(x)

    for a in range(1, n):
        for b in range(1, n):
            if a + b == n and no_zero(a) and no_zero(b):
                return [a, b]
    return []
```

**java**

```java
class Solution {
    private boolean noZero(int x) {
        return !String.valueOf(x).contains("0");
    }

    public int[] getNoZeroIntegers(int n) {
        for (int a = 1; a < n; a++) {
            for (int b = 1; b < n; b++) {
                if (a + b == n && noZero(a) && noZero(b)) return new int[]{a, b};
            }
        }
        return new int[0];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    bool noZero(int x) {
        return to_string(x).find('0') == string::npos;
    }
public:
    vector<int> getNoZeroIntegers(int n) {
        for (int a = 1; a < n; a++) {
            for (int b = 1; b < n; b++) {
                if (a + b == n && noZero(a) && noZero(b)) return {a, b};
            }
        }
        return {};
    }
};
```

### Why the code is written this way

- The double loop literally tries every pair.
- The a + b == n check filters to pairs with the right sum.
- noZero converts the number to a string and looks for '0'.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2) pairs in the worst case.  
> **Space:** O(log n) for the temporary strings.

**Limitation:** for each a there is exactly one b that works, so the inner loop wastes n - 2 iterations every time.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Replace the inner loop with b = n - a. Now each candidate costs only two digit checks. We also replace the string conversion with arithmetic: repeatedly look at x % 10 and divide by 10. The loop stops at the first valid a, which is the smallest.

Fixing a and deriving b turns the double loop into a single loop.

---

## 9. Optimized Solution

### Dry run for n = 11

| a | b = n - a | a has 0? | b has 0? | Result |
|---|---|---|---|---|
| 1 | 10 | no | yes | skip |
| 2 | 9 | no | no | return [2, 9] |

**python**

```python
def get_no_zero_integers(n):
    def no_zero(x):
        while x > 0:
            if x % 10 == 0:
                return False
            x //= 10
        return True

    for a in range(1, n):
        if no_zero(a) and no_zero(n - a):
            return [a, n - a]
    return []
```

**java**

```java
class Solution {
    private boolean noZero(int x) {
        while (x > 0) {
            if (x % 10 == 0) return false;
            x /= 10;
        }
        return true;
    }

    public int[] getNoZeroIntegers(int n) {
        for (int a = 1; a < n; a++) {
            if (noZero(a) && noZero(n - a)) return new int[]{a, n - a};
        }
        return new int[0];
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
    bool noZero(int x) {
        while (x > 0) {
            if (x % 10 == 0) return false;
            x /= 10;
        }
        return true;
    }
public:
    vector<int> getNoZeroIntegers(int n) {
        for (int a = 1; a < n; a++) {
            if (noZero(a) && noZero(n - a)) return {a, n - a};
        }
        return {};
    }
};
```

### Why This Works

Every valid pair has the form (a, n - a), so scanning a from 1 upwards visits every possible pair in order of a. The first pair where both numbers pass the digit check is valid and has the smallest a. The problem guarantees such a pair exists.

> **Time and Space Complexity**
> 
> **Time:** O(n log n) in the worst case, but the scan stops after a handful of steps for every n up to 10^4.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Double loop over (a, b) | O(n^2 log n) | O(log n) | Only to show the starting point. |
| Single loop over a with b = n - a | O(n log n) worst, tiny in practice | O(1) | Recommended. |

---

## 11. Key Takeaways

When two unknowns are tied by an equation such as a + b = n, fix one and compute the other. That removes a whole loop.

### Common Mistakes

- Allowing a = 0 or b = 0, which are not positive.
- Checking only a for zeros and forgetting b.
- Using a string check inside a tight loop when simple arithmetic is enough.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 2 | [1, 1]. |
| n = 10000 | a = 1 gives 9999, valid: [1, 9999]. |
| n where b would be 10, 20, ... for small a | The scan simply moves to the next a. |

### Interview Tips

Point out that the second loop is unnecessary because b is determined by a. Interviewers like hearing you remove a dimension of the search on purpose.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"find the pair in O(log n)"**, think: build a and b digit by digit from the least significant digit, choosing digits 1..9 and handling borrows, instead of scanning.

### Interview Follow-up Questions

- How would you construct a valid pair in O(log n) digit by digit?
- How would you count all valid pairs instead of returning one?
- What if the forbidden digit were 7 instead of 0?

### Pattern Connections

- Two Sum (fix one value, look up the other).
- Count Numbers with Unique Digits (digit based properties).
- Self Dividing Numbers (checking digits of a number).

> **Complexity Summary**
> 
> The double loop is quadratic; deriving b from a gives a single loop that finishes almost immediately.

---

## 12. Final Summary

- **Pattern:** fix one variable, derive the other.
- **Check:** no digit is 0 (x % 10 and x / 10).
- **Order:** scan a upwards to get the smallest a.
- **Space:** O(1).

---

# Practice in the code editor

## Problem

A No-Zero integer is a positive integer that does not contain any 0 in its decimal representation.

Given an integer n, return a list of two integers [a, b] where:
- a and b are No-Zero integers.
- a + b = n

The test cases are generated so that there is at least one valid solution.

On LeetCode any valid pair is accepted. On this website the answer must be unique, so print the valid pair with the smallest possible a.

Input format: one line containing n.

Output format: print a and b separated by a space, choosing the valid pair with the smallest a.

## Examples

**Example 1**

```
Input:  n = 2
Output: [1,1]
```

a = 1 and b = 1. Both are No-Zero integers and 1 + 1 = 2.
**Example 2**

```
Input:  n = 11
Output: [2,9]
```

a = 1 would give b = 10, which contains a 0. The next choice a = 2, b = 9 is valid.
**Example 3**

```
Input:  n = 1010
Output: [11,999]
```

Every a from 1 to 10 fails because either a or 1010 - a contains a 0.

## Constraints

- `2 <= n <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Try a = 1, 2, 3, ... and set b = n - a.

</details>

<details><summary>Hint 2</summary>

Write a small helper that checks whether a number contains the digit 0.

</details>

<details><summary>Hint 3</summary>

Stop at the first a where both a and b pass the check.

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
2
```

Expected output:

```
1 1
```
**Test 2**

Input:

```
11
```

Expected output:

```
2 9
```
**Test 3**

Input:

```
1010
```

Expected output:

```
11 999
```

