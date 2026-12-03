# Sqrt(x)

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: binary-search, math · Category: Coding Foundations

> Brute force to optimized: linear scan versus binary search on the answer, then Newton's method for even faster convergence.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sqrtx  
Code editor: https://algorithmxlr8.io/solve-dsa/sqrtx

## 1. Problem Statement

**Problem Summary:** Given a non-negative integer x, return the square root of x rounded down to the nearest integer, without using a built-in square root function.

![](../images/sqrtx/1784753195064-658473881.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given x, return the floor of its square root, the largest integer whose square does not exceed x, without using a built-in square root function. |
| Input | x, a non-negative integer. |
| Output | An integer, the floor of the square root of x. |
| Constraints | 0 <= x <= 2^31 minus 1, the typical range for this problem. |
| Requirements | There is no array or list to mutate in place, x is a single integer. There is no sequence of outputs whose order needs to stay stable either, the answer is a single integer. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Binary search on the answer, not on a sorted array, exploiting the monotonic "is this candidate's square too big" condition; Newton's method as a faster converging numerical alternative. |
| Difficulty | Beginner |
| Tags | Binary Search, Math |
| Interview Focus | Recognizing binary search applies to a monotonic true or false condition over a range of candidate answers, not just sorted arrays, and knowing Newton's method as a faster converging numerical alternative. |

---

## 3. Understand the Problem

Given a non-negative number **x**, return the square root of x, rounded down to the nearest whole number, without using a built-in square root function.

> **Analogy: Building the Biggest Square Garden Possible**
> 
> Picture having exactly x square tiles and wanting to arrange as many of them as possible into a perfect square garden, with no gaps. If x is 8, the biggest perfect square you can build uses 4 tiles arranged 2 by 2, using 4 of the 8 tiles and leaving 4 unused, since a 3 by 3 garden would need 9 tiles, more than you have. The side length of the biggest square you can build, 2 in this case, is exactly the answer this problem is asking for.

![](../images/sqrtx/1784638301224-976306270.png)

*Find the largest whole number whose square does not exceed x*

---

## 4. Understand with Examples

### Example: x = 8

| Candidate i | i squared | Fits within 8? | Why |
|---|---|---|---|
| 2 | 4 | Yes | 4 does not exceed 8, so 2 is still a valid candidate for the floor square root. |
| 3 | 9 | No, too big | 9 exceeds 8, so 3 is too large, confirming 2 is the largest valid candidate. |

The answer is **2**, the largest i whose square does not exceed 8.

### Example: x = 4

4 is a perfect square, 2 times 2 equals exactly 4, so the answer is simply **2** with no rounding needed.

### Example: x = 0

The smallest possible input. The square root of 0 is **0**.

---

## 5. How Should We Think?

Before writing any code, it helps to reason about what kind of condition this problem is really built on.

> 💡 **How Should We Think?**
> 
> Observation 1: The question "is i squared at most x" is either true or false for any candidate i, and once it becomes false for some i, it stays false for every larger i, since squaring only grows as i grows.  
>   
> Observation 2: That kind of condition, true for a run of small candidates then false forever after, is exactly the shape binary search is built for, even though there is no sorted array anywhere in sight here.  
>   
> Observation 3: Binary searching directly over the range of possible answers, instead of scanning candidates one at a time, cuts the number of candidates checked from linear to logarithmic.  
>   
> Observation 4: Going even further, Newton's method replaces the steady halving of binary search with a guess that gets pulled toward the true answer through repeated averaging, converging in even fewer steps.

That reasoning alone already reframes the whole problem: this is binary search on a range of answers, not a search through any array at all.

---

## 6. Brute Force Solution

The most direct approach is to try every whole number starting from 0, squaring each one, until the square finally exceeds x. The last number that still fit is the answer.

### Step by step algorithm

- Start i at 0.
- While i squared is still less than or equal to x, increase i by 1.
- Once the loop stops, i has gone one step too far, so return i minus 1.

![](../images/sqrtx/1784638303276-618411744.png)

*Brute force flow: try every candidate one at a time, starting from 0*

**python**

```python
def my_sqrt(x):
    i = 0
    while i * i <= x:
        i += 1                  # keep counting up as long as squaring still fits within x
    return i - 1               # step back one, since i just overshot past the answer


if __name__ == "__main__":
    x = 8
    print(my_sqrt(x))
```

**java**

```java
import java.util.*;

public class Main {
    int mySqrt(int x) {
        long i = 0;
        while (i * i <= x) {
            i += 1;                    // keep counting up as long as squaring still fits within x
        }
        return (int) (i - 1);         // step back one, since i just overshot past the answer
    }

    public static void main(String[] args) {
        int x = 8;
        Main solution = new Main();
        System.out.println(solution.mySqrt(x));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int mySqrt(int x) {
    long long i = 0;
    while (i * i <= x) {
        i += 1;                    // keep counting up as long as squaring still fits within x
    }
    return (int)(i - 1);          // step back one, since i just overshot past the answer
}

int main() {
    int x = 8;
    cout << mySqrt(x) << endl;
    return 0;
}
```

### Why the code is written this way

- The loop condition checks i times i against x, not i against the square root of x, specifically because the whole point is to avoid using a square root function at all, comparing squares instead of roots achieves the exact same result.
- i is incremented until its square finally exceeds x, one step past the true answer, which is exactly why the final return steps back by one.
- Starting i at 0 rather than 1 ensures x = 0 is handled correctly without any special case, since the loop simply never executes its body when x is 0.

---

## 7. Analyze the Brute Force

This works because it checks every candidate in increasing order and stops the moment the square exceeds x, guaranteeing the last valid candidate is found.

> **Time and Space Complexity**
> 
> **Time:** O(square root of x), since the loop runs roughly that many times before the square exceeds x.  
> **Space:** O(1).

**Limitation:** checking every candidate one at a time wastes a lot of work for large x. The key property that makes this checkable much faster is that "i squared is at most x" is **monotonic**, once it becomes false for some i, it stays false for every larger i, which is exactly the condition binary search needs.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why checking every candidate works but is wasteful: most of the candidates checked are far from the true answer and could have been ruled out much earlier.  
>   
> What makes the candidates skippable: the "is i squared at most x" condition is monotonic, true for every candidate up to the answer, false for every candidate after it.  
>   
> Can a monotonic condition be searched faster than one at a time: yes, that is exactly the condition binary search is designed to exploit, by testing the middle candidate and discarding half the remaining range every time.  
>   
> What are we binary searching over, if there is no array: the range of possible integer answers itself, from 1 up to a safe upper bound like x divided by 2.  
>   
> The core idea: binary search directly over the candidate answers, using each midpoint's square as the comparison.

Instead of checking every candidate in order, binary search directly on the range of possible answers, from 1 up to x divided by 2 (a safe upper bound for any x of 4 or more). At each step, check the middle candidate: if its square is too big, the answer must be smaller, if too small, the answer must be bigger.

---

## 9. Optimized Solution

Binary search between 1 and x divided by 2. At each step, compare the midpoint's square to x, and narrow the search range accordingly. The search converges on the largest value whose square does not exceed x.

### Dry run for x = 8

| Step | lo | hi | mid | mid squared | Action |
|---|---|---|---|---|---|
| 1 | 1 | 4 | 2 | 4 | Too small, search upper half |
| 2 | 3 | 4 | 3 | 9 | Too big, search lower half |
| Stop | 3 | 2 | - | - | lo exceeds hi, return hi = 2 |

![](../images/sqrtx/1784638304910-337896132.png)

*Optimized flow: binary search directly on the answer, using the squared-value comparison*

**python**

```python
def my_sqrt(x):
    if x < 2:
        return x                  # 0 and 1 are already their own square roots
    lo, hi = 1, x // 2            # the answer for x >= 4 can never exceed x divided by 2
    while lo <= hi:
        mid = (lo + hi) // 2
        if mid * mid == x:
            return mid              # found the exact square root
        elif mid * mid < x:
            lo = mid + 1             # mid is too small, search the upper half
        else:
            hi = mid - 1             # mid is too big, search the lower half
    return hi                     # hi lands on the largest value whose square did not exceed x


if __name__ == "__main__":
    x = 8
    print(my_sqrt(x))
```

**java**

```java
import java.util.*;

public class Main {
    int mySqrt(int x) {
        if (x < 2) {
            return x;                        // 0 and 1 are already their own square roots
        }
        long lo = 1, hi = x / 2;              // the answer for x >= 4 can never exceed x divided by 2
        while (lo <= hi) {
            long mid = lo + (hi - lo) / 2;
            long square = mid * mid;
            if (square == x) {
                return (int) mid;               // found the exact square root
            } else if (square < x) {
                lo = mid + 1;                    // mid is too small, search the upper half
            } else {
                hi = mid - 1;                    // mid is too big, search the lower half
            }
        }
        return (int) hi;                      // hi lands on the largest value whose square did not exceed x
    }

    public static void main(String[] args) {
        int x = 8;
        Main solution = new Main();
        System.out.println(solution.mySqrt(x));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int mySqrt(int x) {
    if (x < 2) {
        return x;                        // 0 and 1 are already their own square roots
    }
    long long lo = 1, hi = x / 2;         // the answer for x >= 4 can never exceed x divided by 2
    while (lo <= hi) {
        long long mid = lo + (hi - lo) / 2;
        long long square = mid * mid;
        if (square == x) {
            return (int) mid;               // found the exact square root
        } else if (square < x) {
            lo = mid + 1;                    // mid is too small, search the upper half
        } else {
            hi = mid - 1;                    // mid is too big, search the lower half
        }
    }
    return (int) hi;                      // hi lands on the largest value whose square did not exceed x
}

int main() {
    int x = 8;
    cout << mySqrt(x) << endl;
    return 0;
}
```

### Why This Works

This works because the condition "mid squared is at most x" is monotonic across the search range, exactly the property binary search requires: everything at or below the true answer satisfies it, everything above it does not. Each comparison of mid squared to x correctly determines which half of the remaining range still needs checking, and the search converges on hi landing exactly on the largest value whose square does not exceed x, once lo has moved past it.

| Case | What Happens | Result |
|---|---|---|
| mid squared equals x exactly | x is a perfect square | Return mid immediately, the exact square root |
| mid squared is less than x | mid is a valid candidate, but a larger one might also work | Search the upper half, lo moves past mid |
| mid squared is greater than x | mid is too large to be the answer | Search the lower half, hi moves before mid |

### Code walkthrough

- The x < 2 special case is checked first specifically because the general binary search range, 1 up to x divided by 2, would incorrectly exclude 0 and 1 themselves as valid candidates.
- hi starts at x divided by 2 rather than x itself, since for any x of 4 or more the true square root can never exceed half of x, a tighter, still always-safe starting bound.
- Returning hi rather than lo at the very end is deliberate: by the time the loop exits, hi has landed on the largest candidate whose square did not exceed x, while lo has moved one step past it.

> **Time and Space Complexity**
> 
> **Time:** O(log x), a genuine complexity class improvement over the linear scan.  
> **Space:** O(1).

---

## 10. Further Optimization: Newton's Method

Binary search is already fast, but there is a numerical method that converges to the square root even faster for large x: **Newton's method**. Starting from a guess, each new guess is the average of the current guess and x divided by the current guess, which pulls the guess toward the true square root far more aggressively than binary search's steady halving.

### Dry run for x = 8

| Step | guess | guess squared | Why |
|---|---|---|---|
| Start | 8 | 64 | The initial guess is simply x itself, a simple, always-valid starting point. |
| 1 | 4 | 16 | Averaging the guess with x divided by the guess pulls it sharply toward the true root. |
| 2 | 3 | 9 | The guess keeps closing in, still overshooting slightly. |
| 3 | 2 | 4 (loop stops, 4 is at most 8) | The guess no longer overshoots x, so it has converged to the floor of the square root. |

The guess converges to **2**, matching the binary search result exactly.

![](../images/sqrtx/1784638306577-945237782.png)

*Further optimization: Newton's method converges by repeatedly averaging*

**python**

```python
def my_sqrt(x):
    if x < 2:
        return x                  # 0 and 1 are already their own square roots
    guess = x
    while guess * guess > x:
        guess = (guess + x // guess) // 2  # Newton's method: average the guess with x divided by the guess
    return guess                 # once squaring no longer overshoots, guess is the floor of the square root


if __name__ == "__main__":
    x = 8
    print(my_sqrt(x))
```

**java**

```java
import java.util.*;

public class Main {
    int mySqrt(int x) {
        if (x < 2) {
            return x;                              // 0 and 1 are already their own square roots
        }
        long guess = x;
        while (guess * guess > x) {
            guess = (guess + x / guess) / 2;          // Newton's method: average the guess with x divided by the guess
        }
        return (int) guess;                        // once squaring no longer overshoots, guess is the floor of the square root
    }

    public static void main(String[] args) {
        int x = 8;
        Main solution = new Main();
        System.out.println(solution.mySqrt(x));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int mySqrt(int x) {
    if (x < 2) {
        return x;                              // 0 and 1 are already their own square roots
    }
    long long guess = x;
    while (guess * guess > x) {
        guess = (guess + x / guess) / 2;          // Newton's method: average the guess with x divided by the guess
    }
    return (int) guess;                        // once squaring no longer overshoots, guess is the floor of the square root
}

int main() {
    int x = 8;
    cout << mySqrt(x) << endl;
    return 0;
}
```

### Code walkthrough

- The loop condition checks guess times guess against x, continuing to refine the guess only while it still overshoots, and stopping the instant it no longer does.
- Each new guess averages the current guess with x divided by the current guess, the standard Newton's method update for finding a root of the function guess squared minus x.
- Starting the initial guess at x itself is a simple, always-valid starting point, since x is guaranteed to already be at least as large as its own square root for any x of 1 or more.

> **Time and Space Complexity**
> 
> **Time:** O(log log x) in practice for how quickly the guess converges once it gets close, since Newton's method roughly doubles the number of correct digits every step, faster than binary search's steady halving of the search range.  
> **Space:** O(1). For the small integer ranges typical in this exact problem the practical difference is minor, but the technique matters far more for high precision or very large number square roots.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (linear scan from 0) | O(square root of x) | O(1) | Not applicable, single integer output | Correct, but expect a follow up asking for a faster approach once the monotonic structure is pointed out. |
| Optimized (binary search on the answer) | O(log x) | O(1) | Not applicable, single integer output | Good default answer, the standard "binary search on the answer" pattern applied directly. |
| Further optimized (Newton's method) | O(log log x) in practice | O(1) | Not applicable, single integer output | A strong follow up answer, most valuable for high precision or very large number square roots. |

---

## 12. Key Takeaways

The core pattern here is recognizing a **monotonic condition** ("is this candidate too big or too small") and using binary search to exploit it, rather than scanning every option one at a time. Newton's method is a good example of an even faster converging numerical technique worth knowing for problems that specifically care about numerical precision or very large inputs.

### Common Mistakes

- Using int multiplication for the midpoint's square without considering overflow for large x, a wider integer type avoids this.
- Returning lo instead of hi at the end of the binary search, which off-by-one mistake gives an answer one too large.
- Forgetting the x less than 2 special case, where 0 and 1 are already their own square roots.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| x = 0 and x = 1 | Both trivial base cases, each number is already its own floor square root. |
| Perfect squares, like 4, 9, or 16 | The exact match should be returned directly, not rounded down further than necessary. |
| Very large x | Newton's method's faster convergence becomes most valuable here, mattering far more than for small inputs. |

### Interview Tips

This is one of the clearest examples of "binary search on the answer" rather than binary search on a sorted array, a pattern that shows up constantly once recognized. Mentioning Newton's method as a faster alternative, and explaining why it converges faster, signals awareness of numerical methods beyond typical discrete algorithms.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every candidate"**, think: binary search directly over the range of possible answers, not over an array.  
> If the interviewer says **"can this converge even faster"**, think: Newton's method, repeatedly averaging the guess with x divided by the guess.  
> If the interviewer says **"why does binary search apply here, there is no array"**, think: binary search only needs a monotonic true or false condition over a range, not a sorted array specifically.

### Interview Follow-up Questions

- Why does binary search apply here even though there is no array to search over?
- Can you explain why Newton's method converges faster than binary search's steady halving?
- How would you compute the square root to a fixed number of decimal places instead of just the floor integer value?
- What upper bound guarantees binary search never misses the true answer, and why is it safe?
- Can you adapt this same "binary search on the answer" idea to a different monotonic condition, like finding the smallest capacity that satisfies some constraint?

### Pattern Connections

- "Binary search on the answer" problems in general, where the search happens over a range of candidate answers rather than a sorted array, whenever a monotonic true or false condition exists.
- Newton's method and other iterative numerical root-finding techniques, useful whenever high precision or very fast convergence matters more than exact integer arithmetic.
- Any problem phrased as "find the largest or smallest value such that some condition holds," which is the general shape this problem's binary search is a specific instance of.
- Overflow-aware arithmetic, since squaring a midpoint candidate can exceed a normal integer range, the same concern seen in other problems needing a wider intermediate type.

> **Complexity Summary**
> 
> The linear scan runs in O(square root of x) time and O(1) space. Binary search brings that down to O(log x) time and O(1) space, a genuine complexity class improvement by exploiting the monotonic structure of the problem. Newton's method converges even faster in practice, though all three approaches use only O(1) extra space.

---

## 13. Final Summary

- **Pattern:** binary search on the answer, exploiting a monotonic true or false condition over a range of candidates, with Newton's method as a faster converging numerical alternative.
- **Core Idea:** "is this candidate's square at most x" is monotonic across the range of possible answers, so binary searching directly over that range finds the answer in logarithmic time, and Newton's method converges even faster by repeatedly averaging a guess toward the true root.
- **Time:** O(square root of x) for the brute force, O(log x) for binary search, O(log log x) in practice for Newton's method.
- **Space:** O(1) across every version.
- **Most Important Observation:** binary search does not require a sorted array, only a monotonic condition over some ordered range of candidates, and recognizing that is what unlocks this entire "binary search on the answer" family of problems.
- **Interview Difficulty:** easy to write the linear scan, but recognizing this as binary search on the answer, and knowing Newton's method as a further alternative, is what distinguishes a strong answer.
- **One line memory trick:** binary search the answer space itself when the condition is monotonic, no array required.

---

# Practice in the code editor

## Problem

Given a non-negative integer x, return the square root of x rounded down to the nearest integer. The returned integer should be non-negative as well.

In other words, return the largest integer r such that r * r <= x. For perfect squares this is the exact square root, and for every other x the fractional part is simply dropped.

You must not use any built-in exponent function or operator. For example, do not use pow(x, 0.5) in C++ or x ** 0.5 in Python, and do not call a square root function. Note that x can be as large as 2^31 - 1, so a product such as mid * mid should be computed with 64-bit integers to avoid overflow.

Input format: A single line containing the integer x.

Output format: Print a single integer, the square root of x rounded down.

## Examples

**Example 1**

```
Input:  x = 4
Output: 2
```

The square root of 4 is exactly 2, so the answer is 2.
**Example 2**

```
Input:  x = 8
Output: 2
```

The square root of 8 is 2.82842..., and since we round it down to the nearest integer, 2 is returned. Indeed 2 * 2 = 4  8.
**Example 3**

```
Input:  x = 0
Output: 0
```

0 * 0 = 0, so the square root of 0 is 0.

## Constraints

- `0 <= x <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

The answer is some integer between 0 and x. Think about what property that integer satisfies: its square is at most x, but the next integer's square is greater than x.

</details>

<details><summary>Hint 2</summary>

Since the square of a candidate answer grows monotonically as the candidate increases, you can binary search over candidate answers instead of checking every one of them.

</details>

<details><summary>Hint 3</summary>

For a candidate mid, check whether mid * mid is at most x. If so, mid could be the answer or the true answer could be larger; otherwise the true answer must be smaller.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long x;
    cin >> x;

    // Write your solution here.
    // Print the square root of x, rounded down to the nearest integer.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long x = sc.nextLong();

        // Write your solution here.
        // Print the square root of x, rounded down to the nearest integer.
    }
}

```

**python**

```python
def main():
    x = int(input())

    # Write your solution here.
    # Print the square root of x, rounded down to the nearest integer.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const x = parseInt(data[0]);

// Write your solution here.
// Print the square root of x, rounded down to the nearest integer.

```

## Sample test cases

**Test 1**

Input:

```
4
```

Expected output:

```
2
```
**Test 2**

Input:

```
8
```

Expected output:

```
2
```
**Test 3**

Input:

```
0
```

Expected output:

```
0
```

