# N-th Tribonacci Number

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: dynamic programming · Category: Dynamic Programming

> Brute force to optimized: plain unmemoized recursion versus three rolling variables sliding forward.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/n-th-tribonacci-number  
Code editor: https://algorithmxlr8.io/solve-dsa/n-th-tribonacci-number

## 1. Problem Statement

**Problem Summary:** The Tribonacci sequence is defined by T0 = 0, T1 = 1, T2 = 1, and Tn = T(n-1) + T(n-2) + T(n-3) for n greater than or equal to 3. Given n, return the value of Tn.

![](../images/n-th-tribonacci-number/1785432962749-63133686.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | n |
| Output | The n-th Tribonacci number |
| Goal | Build the sequence bottom-up, or track just the last three values with rolling variables |
| Constraints | 0 <= n <= 37 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Each term is the sum of the three preceding terms" | A direct 1D DP recurrence, just like Fibonacci but summing three prior terms instead of two |

---

## 3. Understand the Problem

This is a direct generalization of the Fibonacci recurrence: instead of summing the two immediately preceding terms, sum the THREE immediately preceding terms. Once the three base cases (T0, T1, T2) are known, every later term follows mechanically.

> **Analogy: A Savings Account That Adds the Last Three Months' Deposits Together**
> 
> Picture a peculiar savings rule where this month's deposit equals the sum of the deposits made in the three previous months. Once the first three months are known, every later month's deposit follows automatically by summing the three before it.

![](../images/n-th-tribonacci-number/1785432964770-586166785.png)

*Each term is the sum of the three immediately preceding terms*

---

## 4. Understand with Examples

### Example: n = 4

T4 = 4 (T0=0, T1=1, T2=1, T3=0+1+1=2, T4=1+1+2=4).

### Example: n = 25

T25 = 1389537.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The three base cases T0=0, T1=1, T2=1 are given directly, no computation needed.  
>   
> Observation 2: For n>=3, Tn depends ONLY on the three immediately preceding values, none further back.  
>   
> Observation 3: Since only the last three values are ever needed at any point, there is no need to store the entire sequence, just three rolling variables that slide forward one step at a time.

This leads to tracking just three rolling variables, updating them one step at a time until reaching n.

---

## 6. Brute Force Solution

Compute Tn via plain recursion, directly calling T(n-1), T(n-2), and T(n-3), without memoization.

**python**

```python
def tribonacci_brute(n):
    if n == 0:
        return 0
    if n <= 2:
        return 1
    return tribonacci_brute(n - 1) + tribonacci_brute(n - 2) + tribonacci_brute(n - 3)   # recomputes repeatedly
```

**java**

```java
// Conceptually: compute T(n) via plain recursion, calling T(n-1),
// T(n-2), and T(n-3) directly without memoization. Correct, but
// recomputes the same smaller values repeatedly across branches,
// costing exponential time.
```

### Why the code is written this way

- Direct recursion following the recurrence definition is the simplest implementation.
- This recomputes the same smaller values repeatedly across different branches, costing exponential time; tracking just the last three values with rolling variables avoids all repeated work.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(3 raised to n) without memoization.  
> **Space:** O(n) recursion depth.

**Limitation:** since only the last three values are ever needed, three rolling variables computed bottom-up avoid all repeated recursive calls.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Handle the base cases (n=0 returns 0, n=1 or n=2 returns 1) directly. Otherwise, maintain three rolling variables a, b, c representing T(i-3), T(i-2), T(i-1) as i advances from 3 to n; at each step, compute the next value as a+b+c, then shift all three variables forward by one position. After reaching n, c holds the answer.

Use three rolling variables, sliding forward one step at a time until reaching n.

---

## 9. Optimized Solution

### Dry run for n = 4

| Step | a, b, c |
|---|---|
| start (i=2) | 0, 1, 1 |
| i=3 | new c = 0+1+1=2; shift to 1, 1, 2 |
| i=4 (answer) | new c = 1+1+2=4; shift to 1, 2, 4 |

**python**

```python
def tribonacci(n):
    if n == 0:
        return 0
    if n <= 2:
        return 1
    a, b, c = 0, 1, 1                                      # T0, T1, T2
    for _ in range(3, n + 1):
        a, b, c = b, c, a + b + c                             # slide the window forward
    return c
```

**java**

```java
public class Main {
    static int tribonacci(int n) {
        if (n == 0) return 0;
        if (n <= 2) return 1;
        int a = 0, b = 1, c = 1;                                  // T0, T1, T2
        for (int i = 3; i <= n; i++) {
            int d = a + b + c;
            a = b; b = c; c = d;                                       // slide the window forward
        }
        return c;
    }
}
```

**cpp**

```cpp
int tribonacci(int n) {
    if (n == 0) return 0;
    if (n <= 2) return 1;
    int a = 0, b = 1, c = 1;                                     // T0, T1, T2
    for (int i = 3; i <= n; i++) {
        int d = a + b + c;
        a = b; b = c; c = d;                                          // slide the window forward
    }
    return c;
}
```

### Why This Works

Since Tn depends only on the three immediately preceding values, maintaining exactly those three values and sliding them forward one step at a time correctly reconstructs the sequence up to n, without ever needing to store the full history or repeat any computation.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Plain recursion, no memoization | O(3^n) | O(n) recursion depth | Correct, but exponential. |
| Three rolling variables | O(n) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

N-th Tribonacci Number is a direct generalization of the Fibonacci rolling-variable technique to three preceding terms instead of two.

### Common Mistakes

- Forgetting to handle the small base cases (n=0, n=1, n=2) explicitly before entering the loop.
- Shifting the rolling variables in the wrong order, corrupting later computations.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 0 | Returns 0 directly. |
| n = 1 or n = 2 | Returns 1 directly. |

### Interview Tips

Explicitly stating "this is Fibonacci's recurrence, generalized to sum three prior terms instead of two" connects this immediately to a very familiar pattern.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"each term is the sum of a fixed number of preceding terms"**, think: rolling variables tracking exactly that many prior values.

### Interview Follow-up Questions

- How would you compute Tn in O(log n) time using matrix exponentiation, generalizing the Fibonacci fast-doubling technique?

### Pattern Connections

- Fibonacci Number and Climbing Stairs, both solved with the same rolling-variable 1D DP technique.

> **Complexity Summary**
> 
> The unmemoized recursive approach costs O(3^n); the rolling-variable approach costs O(n), the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** rolling variables tracking a fixed window of preceding terms.
- **Core Idea:** Tn = T(n-1) + T(n-2) + T(n-3), directly generalizing the Fibonacci recurrence.
- **Time:** O(3^n) for the brute force, O(n) for the rolling-variable approach.
- **Space:** O(n) recursion depth for the brute force, O(1) extra for the rolling-variable approach.
- **Most Important Observation:** only the last three values ever matter at any point.
- **Interview Difficulty:** a foundational, easy 1D DP problem.
- **One line memory trick:** sum the last three, then slide the window.

---

# Practice in the code editor

## Problem

The Tribonacci sequence Tn is defined as follows:

T0 = 0, T1 = 1, T2 = 1, and Tn+3 = Tn + Tn+1 + Tn+2 for n >= 0.

Given n, return the value of Tn.

In words, the first three terms are 0, 1 and 1, and every later term is the sum of the three terms just before it. The sequence starts 0, 1, 1, 2, 4, 7, 13, 24, 44, 81, and so on. Note that n is 0-indexed: n = 0 asks for T0 = 0.

The answer is guaranteed to fit within a 32-bit integer, i.e. answer <= 2^31 - 1.

Input format: A single line containing the integer n.

Output format: Print a single integer: the value of Tn.

## Examples

**Example 1**

```
Input:  n = 4
Output: 4
```

T_3 = 0 + 1 + 1 = 2 and T_4 = 1 + 1 + 2 = 4.
**Example 2**

```
Input:  n = 25
Output: 1389537
```

Continuing the sequence, T_22 = 223317, T_23 = 410744 and T_24 = 755476, so T_25 = 223317 + 410744 + 755476 = 1389537.

## Constraints

- `0 <= n <= 37`
- `The answer is guaranteed to fit within a 32-bit integer, ie. answer <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Handle the base cases n=0, n=1, n=2 directly.

</details>

<details><summary>Hint 2</summary>

Track only the last three values using rolling variables.

</details>

<details><summary>Hint 3</summary>

Slide the window forward one step at a time until reaching n.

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
4
```

Expected output:

```
4
```

