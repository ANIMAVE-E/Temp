# We Need the Zero

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: bitmasks · Category: Bit Manipulation Bitmasks

> Find an x that makes the exclusive or of an XOR-transformed array equal zero, using a parity check on the array length.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1805a-we-need-the-zero  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1805a-we-need-the-zero

## Problem Statement

You are given an array a of non-negative integers. You may choose an integer x and define b[i] as a[i] exclusive ored with x for every position. Determine whether some choice of x makes the exclusive or of every b[i] together equal to 0. If a valid x exists, it is guaranteed one exists with x less than 256. Print any valid x, or -1 if none exists.

![Applying the same x to every element and exclusive oring them all together either cancels out completely or it does not.](../images/cf-1805a-we-need-the-zero/1786260855158-923954356.png)

*Applying the same x to every element and exclusive oring them all together either cancels out completely or it does not.*

| Field | Detail |
|---|---|
| Problem Summary | Find an x such that exclusive oring every array element with x, then exclusive oring the whole result together, gives 0. |
| Input | Several test cases, each with the array length n and the array a. |
| Output | For each test case, a valid x, or -1 if none exists. |
| Constraints | n is up to 1000, and every array value is less than 256. |
| Requirements | If a valid x exists, one exists with x between 0 and 255. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Global XOR parity analysis. |
| Difficulty | Beginner |
| Tags | Bitmasks |
| Interview Focus | Recognizing that exclusive oring x with itself an even number of times cancels to zero, which means the parity of n completely determines whether x can influence the final result at all. |

---

## Understand the Problem

Exclusive oring every b[i] together is the same as exclusive oring every original a[i] together, then separately exclusive oring x with itself n times, since exclusive or can be freely reordered and regrouped. Exclusive oring any value with itself always produces 0, and exclusive oring 0 with a value leaves that value unchanged, so x contributes nothing at all when n is even, and contributes exactly one copy of itself when n is odd.

> **A Simple Way to Picture This**
> 
> Picture flipping the same light switch n times in a row. If n is even, every flip cancels the previous one, and the switch ends up exactly where it started, no matter how many times you flip it. If n is odd, one flip is left over at the end, changing the final state by exactly one flip's worth. The same cancellation happens here with x and the parity of n.

---

## Understand with Examples

### Example: a = 1 2 5

Here n is 3, an odd number. Exclusive oring the entire array together gives 1 exclusive or 2 exclusive or 5, which works out to 6. Since n is odd, choosing x equal to this total exactly cancels it out to 0, so x equal to 6 is a valid answer, matching the expected output.

![With an odd count, x survives the cancellation exactly once, so setting x to the total exclusive or cancels everything to zero.](../images/cf-1805a-we-need-the-zero/1786260857154-2124012.png)

*With an odd count, x survives the cancellation exactly once, so setting x to the total exclusive or cancels everything to zero.*

### Example: a = 1 2 2 3

Here n is 4, an even number. Exclusive oring the entire array together gives 1 exclusive or 2 exclusive or 2 exclusive or 3, which works out to 2, since the two 2s cancel each other first. Since n is even, x never survives the cancellation at all, meaning the final result is always exactly this total, 2, no matter what x is chosen. Since 2 is not 0, no valid x can ever work, giving the expected answer of -1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: exclusive oring every b[i] together equals the exclusive or of every original a[i], combined with x exclusive ored with itself n times.  
>   
> Observation 2: exclusive oring x with itself an even number of times always produces 0, meaning x has absolutely no effect on the final result when n is even.  
>   
> Observation 3: exclusive oring x with itself an odd number of times is the same as just x itself, meaning x directly and fully controls the final result when n is odd.  
>   
> Observation 4: this splits the problem into two clean cases, based purely on whether n is even or odd, each with a direct, immediate answer.

![Whether x can influence the outcome at all depends entirely on whether n is even or odd.](../images/cf-1805a-we-need-the-zero/1786260858796-768929200.png)

*Whether x can influence the outcome at all depends entirely on whether n is even or odd.*

This turns the whole problem into computing the exclusive or of the entire array once, then checking the parity of n to decide the answer directly, without ever needing to search for x.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible value of x from 0 up to 255, compute the resulting array, exclusive or the whole thing together, and check whether it equals 0.

### Step by step algorithm

- Try every possible value of x from 0 to 255.
- For each candidate x, compute b[i] as a[i] exclusive or x for every position.
- Exclusive or every b[i] together to get the final result.
- Report the first x found that gives a final result of 0, or -1 if none of the 256 candidates work.

![Trying every possible value of x directly eventually finds a working one, if any exists, but at unnecessary cost.](../images/cf-1805a-we-need-the-zero/1786260860392-875085633.png)

*Trying every possible value of x directly eventually finds a working one, if any exists, but at unnecessary cost.*

**python**

```python
def brute_force(a):
    for x in range(256):
        result = 0
        for v in a:
            result ^= (v ^ x)
        if result == 0:
            return x
    return -1
```

**java**

```java
static int bruteForce(int[] a) {
    for (int x = 0; x < 256; x++) {
        int result = 0;
        for (int v : a) result ^= (v ^ x);
        if (result == 0) return x;
    }
    return -1;
}
```

**cpp**

```cpp
int bruteForce(vector<int>& a) {
    for (int x = 0; x < 256; x++) {
        int result = 0;
        for (int v : a) result ^= (v ^ x);
        if (result == 0) return x;
    }
    return -1;
}
```

### Why the code is written this way

- Every possible x within the guaranteed range is tried directly, covering every candidate that could ever work.
- The exclusive or of the transformed array is recomputed fully for each candidate x.
- The first successful x found is returned immediately, since any valid answer is acceptable.

---

## Analyze the Brute Force

This method is correct, since it tries every possible value of x within the guaranteed range. It is also already quite fast, since there are only 256 candidates and each check takes time proportional to n, giving a small, bounded total amount of work.

> **Time and Space Complexity**
> 
> Time: O(256 times n), already fast given the small fixed range of x.  
> Space: O(1) extra beyond the input array.

Even though this brute force is already efficient enough for the given constraints, recomputing the entire array's exclusive or from scratch for every candidate x is unnecessary, since the outcome for every x can actually be determined directly from a single pass over the array.

---

## Optimize the Solution

Compute the exclusive or of the entire array once, then decide the answer directly based on whether n is even or odd, without ever testing individual values of x.

- Exclusive or every element of the array together to get a single total value.
- If n is odd, report this total directly as the answer for x.
- If n is even, check whether the total is already 0. If so, report any value, such as 0, as the answer.
- If n is even and the total is not 0, report -1, since no choice of x can ever change the result.

---

## Optimized Solution

### Dry run for a = 1 2 5

Exclusive oring the array gives 1 exclusive or 2 exclusive or 5, which is 6. Since n is 3, an odd number, the answer is this total directly, giving x equal to 6, matching the expected output without ever needing to test any candidate values.

### Why This Works

Since exclusive oring x with itself cancels completely whenever it happens an even number of times, the parity of n alone decides whether x can ever influence the outcome. When n is odd, setting x equal to the array's total exclusive or exactly cancels the total down to 0, since a value exclusive ored with itself always produces 0. When n is even, x cancels itself out entirely regardless of its value, meaning the outcome is fixed and unchangeable, either already 0 or permanently not 0.

![Computing the array's total exclusive or once, then checking the parity of n, decides the entire answer directly.](../images/cf-1805a-we-need-the-zero/1786260862346-553354560.png)

*Computing the array's total exclusive or once, then checking the parity of n, decides the entire answer directly.*

### Code walkthrough

**python**

```python
def solve(a):
    n = len(a)
    total = 0
    for v in a:
        total ^= v
    if n % 2 == 1:
        return total
    return 0 if total == 0 else -1
```

**java**

```java
static int solve(int[] a) {
    int n = a.length;
    int total = 0;
    for (int v : a) total ^= v;
    if (n % 2 == 1) return total;
    return total == 0 ? 0 : -1;
}
```

**cpp**

```cpp
int solve(vector<int>& a) {
    int n = a.size();
    int total = 0;
    for (int v : a) total ^= v;
    if (n % 2 == 1) return total;
    return total == 0 ? 0 : -1;
}
```

---

## Further Optimization (If Possible)

Computing the exclusive or of the entire array already takes only a single pass, and every element must be read at least once to know the answer. This is already the fastest possible approach, with no further speedup available.

> **Why There Is Only One Real Rule Here**
> 
> The entire problem reduces to one pass computing a total, followed by a single parity check. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every x from 0 to 255) | O(256 times n) | O(1) extra | Correct and already fast, but does unnecessary repeated work. |
| Optimized (total XOR plus parity check) | O(n) | O(1) extra | The expected answer, a single pass with no searching. |

---

## Key Takeaways

The core idea is that x only ever survives the exclusive or cancellation when n is odd, which turns the entire problem into computing one total and checking one parity condition.

### Common Mistakes

- Searching through candidate values of x instead of recognizing the direct parity-based formula.
- Forgetting that when n is even and the total is already 0, any value of x works, not just a specific one.
- Mixing up the even and odd cases, applying the odd-case formula when n is actually even.
- Assuming a solution always exists, when an even n with a nonzero total makes the task impossible.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equals 1 | Always solvable, x equals the single array value itself. |
| n is even and the array's total XOR is already 0 | Any value of x works, since it has no effect on the outcome. |
| n is even and the array's total XOR is not 0 | Always impossible, report -1. |
| All array values are 0 | The total XOR is 0, so the answer depends purely on the parity of n. |

### Interview Tips

This problem is a clean example of using the self-cancelling property of exclusive or across a whole array, not just a pair of values. Explaining clearly why the parity of n, not the actual array values, determines whether x has any effect at all shows a strong grasp of how exclusive or behaves when applied repeatedly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the final result to equal some target value other than 0, think about how the same parity based formula would need to change to solve for that target instead.  
>   
> If they say can you find every valid x, not just one, think about how, when n is even and the total is already 0, every one of the 256 possible values would need to be listed.  
>   
> If they say what if x could be outside the 0 to 255 range, think about why the problem's own guarantee restricts attention to that range in the first place.

### Interview Follow up Questions

- How would this change if you needed the final exclusive or to equal some other specific target value, not just 0?
- Can you list every valid value of x when n is even and the total is already 0?
- What if the operation used addition modulo some number instead of exclusive or?
- How would you solve this if array elements could be updated one at a time, needing a fresh answer after each update?

### Pattern Connections

- Bitmask cancellation problems, where a value combined with itself repeatedly either vanishes or survives based on parity.
- Parity based case analysis problems, where the structure of the answer splits cleanly based on whether a count is even or odd.
- Any problem where reordering and regrouping an associative, self-cancelling operation reveals a much simpler underlying structure.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(1) extra space, a single pass computing the total exclusive or.

---

## Final Summary

- Pattern: global XOR parity analysis.
- Core Idea: x only survives the exclusive or cancellation when n is odd, so the answer depends purely on the parity of n and the array's total exclusive or.
- Time: O(n) for the optimized method. O(256 times n) for the brute force.
- Space: O(1) extra for both methods.
- Most Important Observation: exclusive oring a value with itself an even number of times always cancels to zero.
- Interview Difficulty: easy, a clean first example of parity based reasoning with exclusive or across an entire array.
- One line memory trick: odd length means x equals the total, even length means x never matters at all.

---

# Practice in the code editor

## Problem

There is an array a consisting of n non-negative integers. You can choose an integer x and set b_i = a_i XOR x for all 1 <= i <= n, where XOR denotes the bitwise exclusive OR operation.

Is it possible to choose a number x such that b_1 XOR b_2 XOR ... XOR b_n = 0? It can be shown that if a valid number x exists, then there also exists a valid x with 0 <= x < 2^8. If there is no valid x, report -1.

The original problem accepts any valid x in the range 0 <= x < 2^8. This judge compares your output with one fixed answer, so you must print the smallest valid x. Note that b_1 XOR ... XOR b_n equals (a_1 XOR ... XOR a_n) when n is even and (a_1 XOR ... XOR a_n) XOR x when n is odd, so:
- if n is odd, exactly one x works, namely the XOR of all elements;
- if n is even, every x works when the XOR of all elements is 0 (and the smallest is 0), and no x works otherwise.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of two lines. The first line contains an integer n, the length of the array. The second line contains n integers a_1, a_2, ..., a_n.

Output format: For each test case print one line with a single integer: the smallest valid x (0 <= x < 2^8), or -1 if no valid x exists.

## Examples

**Example 1**

```
Input:  t = 5
n = 3, a = [1, 2, 5]
n = 3, a = [1, 2, 3]
n = 4, a = [0, 1, 2, 3]
n = 4, a = [1, 2, 2, 3]
n = 1, a = [1]
Output: 6
0
0
-1
1
```

Test 1: with x = 6 the array b is [7, 4, 3] and 7 XOR 4 XOR 3 = 0. Since n is odd, 6 (the XOR of 1, 2 and 5) is the only valid x.
Test 2: 1 XOR 2 XOR 3 = 0 already, so x = 0 works.
Test 3: n is even and 0 XOR 1 XOR 2 XOR 3 = 0, so every x works and the smallest is 0.
Test 4: n is even, so x cancels out, and 1 XOR 2 XOR 2 XOR 3 = 2 is never 0. The answer is -1.
Test 5: x = 1 turns the only element into 0.

## Constraints

- `1 <= t <= 1000`
- `1 <= n <= 10^3`
- `0 <= a_i < 2^8`
- `The sum of n over all test cases does not exceed 10^3.`

## Hints

<details><summary>Hint 1</summary>

XOR-ing every b[i] together equals the array's total XOR combined with x XOR-ed with itself n times.

</details>

<details><summary>Hint 2</summary>

x XOR-ed with itself an even number of times cancels to 0, having no effect at all.

</details>

<details><summary>Hint 3</summary>

If n is odd, set x to the array's total XOR. If n is even, the answer is 0 if the total is already 0, otherwise -1.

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
        // Compute the total XOR, then branch on parity of n.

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
            // Compute the total XOR, then branch on parity of n.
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
        # Compute the total XOR, then branch on parity of n.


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
  // Compute the total XOR, then branch on parity of n.
}

```

## Sample test cases

**Test 1**

Input:

```
5
3
1 2 5
3
1 2 3
4
0 1 2 3
4
1 2 2 3
1
1
```

Expected output:

```
6
0
0
-1
1
```

