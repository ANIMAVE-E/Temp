# Counting Bits

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: bit-manipulation, dynamic-programming · Category: Bit Manipulation

> Brute force to optimized: recomputing each value independently versus a recurrence reusing smaller answers.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/counting-bits  
Code editor: https://algorithmxlr8.io/solve-dsa/counting-bits

## 1. Problem Statement

**Problem Summary:** Given an integer n, return an array ans of length n plus 1, where ans[i] is the number of set bits in the binary representation of i, for every i from 0 to n.

![](../images/counting-bits/1784814926028-819865685.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the set bit count of every integer from 0 to n, as an array. |
| Input | n, a non negative integer. |
| Output | An array of length n plus 1, where index i holds the set bit count of i. |
| Constraints | 0 <= n <= 100000. |
| Requirements | The output array must stay in index order (ans[i] corresponds to integer i), and no in-place mutation applies since a fresh output array is being built. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A dynamic programming recurrence over bit counts, ans[i] = ans[i >> 1] + (i & 1), reusing an already computed smaller answer. |
| Difficulty | Beginner |
| Tags | Bit Manipulation, Dynamic Programming |
| Interview Focus | Recognizing that a per-element computation that looks independent can actually be expressed as a recurrence on a smaller, already known index. |

---

## 3. Understand the Problem

Given an integer **n**, return an array ans of length n plus 1, where ans[i] is the number of set bits in the binary representation of i, for every i from 0 to n.

> **Analogy: A Running Tally Sheet of Lit Switches**
> 
> Like keeping a tally sheet listing, for every number from 0 up to n, how many switches would be lit if that number were dialed in on a row of binary switches, building the whole sheet as efficiently as possible.

![](../images/counting-bits/1784710528060-190011376.png)

*Compute the set bit count for every integer from 0 up to n*

---

## 4. Understand with Examples

### Example: n = 2

| i | Binary | Set bit count | Why |
|---|---|---|---|
| 0 | 0 | 0 | no bits are set anywhere |
| 1 | 1 | 1 | a single bit is set |
| 2 | 10 | 1 | a single bit is set, just shifted one position left |

### Example: n = 5

| i | Binary | Set bit count | Why |
|---|---|---|---|
| 3 | 11 | 2 | both of its two bits are set |
| 4 | 100 | 1 | a single bit is set, at a higher position |
| 5 | 101 | 2 | two bits are set, at positions 0 and 2 |

### Edge case: n = 0

With n equal to 0, the answer is simply the single element array **[0]**, since 0 itself has no set bits.

---

## 5. How Should We Think?

It helps to ask whether each value from 0 to n truly needs its bit count computed completely independently, or whether smaller, already computed values can be reused.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force treats every value i as an unrelated problem, running Number of 1 Bits' Brian Kernighan clearing trick from scratch on each one, even though consecutive integers are closely related in their binary form.  
>   
> Observation 2: Shifting i right by one bit (i >> 1) is the same as dropping its lowest bit and dividing by 2, producing a smaller index whose set bit count has ALREADY been computed earlier in the very same array being built.  
>   
> Observation 3: The set bit count of i is exactly the set bit count of i shifted right by one, plus 1 more if the dropped lowest bit itself was a 1, giving the recurrence ans[i] = ans[i >> 1] + (i AND 1), a one line dynamic programming relationship.  
>   
> Observation 4: Tracing n = 5 confirms it, ans[5] is built from ans[2] (already known to be 1) plus the lowest bit of 5, which is 1, giving 1 + 1 = 2, matching the direct count from binary 101, all without a single inner loop.

Recognizing that dropping the lowest bit of i produces a smaller index whose answer is already sitting in the same output array is what turns independent per-value work into a single linear pass.

---

## 6. Brute Force Solution

For every integer from 0 to n, compute its own set bit count independently, using a technique like Brian Kernighan's algorithm.

### Step by step algorithm

- For every value i from 0 to n, repeatedly clear its lowest set bit and count how many clears it takes.
- Store that count at ans[i].

**python**

```python
def count_bits(n):
    ans = []
    for i in range(n + 1):
        count = 0
        x = i
        while x != 0:                                           # recomputes the bit count from scratch for every i
            x &= (x - 1)
            count += 1
        ans.append(count)
    return ans


if __name__ == "__main__":
    n = 5
    print(count_bits(n))
```

**java**

```java
import java.util.*;

public class Main {
    int[] countBits(int n) {
        int[] ans = new int[n + 1];
        for (int i = 0; i <= n; i++) {
            int count = 0;
            int x = i;
            while (x != 0) {                                          // recomputes the bit count from scratch for every i
                x &= (x - 1);
                count++;
            }
            ans[i] = count;
        }
        return ans;
    }

    public static void main(String[] args) {
        int n = 5;
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.countBits(n)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> countBits(int n) {
    vector<int> ans(n + 1);
    for (int i = 0; i <= n; i++) {
        int count = 0;
        int x = i;
        while (x != 0) {                                            // recomputes the bit count from scratch for every i
            x &= (x - 1);
            count++;
        }
        ans[i] = count;
    }
    return ans;
}

int main() {
    int n = 5;
    vector<int> result = countBits(n);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Each value i is processed with its own independent inner loop, since nothing about earlier results is being reused yet.
- A separate copy x of i is modified inside the inner loop so that i itself stays intact for indexing into ans.

---

## 7. Analyze the Brute Force

Every value's bit count is computed directly and correctly using Brian Kernighan's technique.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), since each of the n plus 1 values takes up to O(log of that value) to process.  
> **Space:** O(n), for the output array (not counting this as extra since it is required).

**Limitation:** each value's bit count is computed entirely independently, ignoring that ans[i] can actually be derived directly from an already computed smaller value.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it reruns a full bit clearing loop for every single value, ignoring how closely related consecutive integers' binary forms are.  
>   
> What shifting right by one reveals: i >> 1 is a smaller index whose set bit count is already sitting in the very array being filled in, since it is always computed earlier in the same left to right pass.  
>   
> What the dropped bit contributes: the one bit lost by that shift is exactly i AND 1, either 0 or 1, and it needs to be added back on top of the smaller answer.  
>   
> The core idea: ans[i] = ans[i >> 1] + (i AND 1), a constant time recurrence per value instead of a full independent bit clearing loop.

Every integer i, when shifted right by one bit, drops its lowest bit and becomes i divided by 2 (integer division), a value already computed earlier in the array. The set bit count of i is exactly the set bit count of i shifted right by one, plus 1 if the bit that was dropped (the lowest bit of i) was itself a 1. This gives a simple recurrence: ans[i] equals ans[i shifted right by 1] plus (i AND 1).

---

## 9. Optimized Solution

Build the answer array using the recurrence ans[i] = ans[i >> 1] + (i & 1), reusing already computed smaller values.

### Dry run for n = 5

| i | i >> 1 | ans[i >> 1] (already known) | i & 1 (lowest bit) | ans[i] |
|---|---|---|---|---|
| 2 | 1 | 1 | 0 | 1 |
| 3 | 1 | 1 | 1 | 2 |
| 4 | 2 | 1 | 0 | 1 |
| 5 | 2 | 1 | 1 | 2 |

![](../images/counting-bits/1784710530198-449341536.png)

*Optimized: each value reuses the already computed answer for half its value*

**python**

```python
def count_bits(n):
    ans = [0] * (n + 1)
    for i in range(1, n + 1):
        ans[i] = ans[i >> 1] + (i & 1)                          # reuse the answer already computed for i shifted right
    return ans


if __name__ == "__main__":
    n = 5
    print(count_bits(n))
```

**java**

```java
import java.util.*;

public class Main {
    int[] countBits(int n) {
        int[] ans = new int[n + 1];
        for (int i = 1; i <= n; i++) {
            ans[i] = ans[i >> 1] + (i & 1);                             // reuse the answer already computed for i shifted right
        }
        return ans;
    }

    public static void main(String[] args) {
        int n = 5;
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.countBits(n)));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> countBits(int n) {
    vector<int> ans(n + 1, 0);
    for (int i = 1; i <= n; i++) {
        ans[i] = ans[i >> 1] + (i & 1);                               // reuse the answer already computed for i shifted right
    }
    return ans;
}

int main() {
    int n = 5;
    vector<int> result = countBits(n);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why This Works

Because the loop processes i in increasing order starting from 1, the value ans[i >> 1] is always already filled in by the time it is needed, since i >> 1 is strictly smaller than i for every i greater than 0, so the recurrence always reads a value that has already been correctly computed.

| Case | What Happens | Result |
|---|---|---|
| i is even (lowest bit is 0) | ans[i] = ans[i >> 1] + 0 | i has exactly the same set bit count as half of it |
| i is odd (lowest bit is 1) | ans[i] = ans[i >> 1] + 1 | i has one more set bit than half of it, from the dropped 1 |

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with constant work per value.  
> **Space:** O(n), for the output array, no extra space beyond that.

### Code walkthrough

- ans[0] is left at its initialized value of 0 and the loop starts from index 1, since 0 has no lowest bit to drop.
- Every iteration does exactly one array lookup, one shift, one AND, and one addition, regardless of how many bits i actually has set.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (Kernighan per value) | O(n log n) | O(n) output | Correct, but recomputes related work for every value from scratch. |
| Optimized (DP recurrence) | O(n) | O(n) output | The expected answer, reusing already computed smaller answers in one linear pass. |

---

## 11. Key Takeaways

This problem is a good example of recognizing that a seemingly independent per-element computation can actually be expressed as a recurrence on already computed smaller values, turning an O(n log n) brute force into a linear one pass solution.

### Common Mistakes

- Recomputing each value's bit count from scratch instead of noticing the direct recurrence relationship with a smaller, already computed index.
- Getting the recurrence direction backwards, referencing ans[i] to compute ans[i >> 1] instead of the other way around.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equal to 0 | Produces the single element answer [0]. |
| Powers of two | Always have exactly one set bit, correctly derived from ans[i >> 1] eventually reducing to ans[1] = 1 plus a lowest bit of 0 at every step above that. |

### Interview Tips

State the recurrence in words first (drop the lowest bit, reuse its answer, add back whether that dropped bit was a 1) before writing the one line of code, since the insight is the valuable part here, not the syntax.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid recomputing bit counts from scratch"**, think: reuse ans[i >> 1], a smaller already computed value.  
> If the interviewer says **"what is the relationship between i and i >> 1"**, think: i >> 1 drops exactly the lowest bit of i.  
> If the interviewer says **"can this be O(n)"**, think: yes, via the DP recurrence, one constant time step per value.

### Interview Follow-up Questions

- Why is ans[i >> 1] guaranteed to already be computed by the time ans[i] is needed?
- What other recurrence could you use instead, for example based on the lowest set bit rather than the lowest bit overall?
- How would you extend this to answer bit count queries over an arbitrary range instead of always starting from 0?
- How does this problem's technique connect back to Number of 1 Bits?

### Pattern Connections

- Number of 1 Bits, whose Brian Kernighan bit clearing trick is the brute force building block this problem's optimized recurrence replaces.
- Climbing Stairs and Fibonacci Number, other problems where a value is expressed as a simple function of a smaller, already computed value in a single forward pass.
- Any "build an array where each entry depends on an earlier entry" problem, where recognizing the recurrence turns repeated independent work into a single linear pass.

> **Complexity Summary**
> 
> Brute force: O(n log n) time, O(n) space for the output.  
> Optimized: O(n) time, O(n) space for the output, no extra space beyond it.

---

## 12. Final Summary

- **Pattern:** a dynamic programming recurrence over bit counts, ans[i] = ans[i >> 1] + (i & 1).
- **Core Idea:** dropping the lowest bit of i produces a smaller index whose set bit count is already known, so only the dropped bit's own contribution needs to be added back.
- **Time:** O(n log n) for the brute force, O(n) for the optimized recurrence.
- **Space:** O(n) for the output array in both approaches, no extra space in the optimized version.
- **Most Important Observation:** a per-element computation that looks independent can often be rewritten as a recurrence referencing a smaller, already computed answer.
- **Interview Difficulty:** the brute force is easy; spotting the shift-and-reuse recurrence unprompted is the mark of a strong answer.
- **One line memory trick:** ans[i] = ans[i >> 1] + (i & 1), reuse the smaller half, add back the dropped bit.

---

# Practice in the code editor

## Problem

Given an integer n, return an array ans of length n + 1 such that for each i (0 <= i <= n), ans[i] is the number of 1's in the binary representation of i.

The binary representation of i is i written in base 2 without leading zeros (0 is written as 0, 5 is written as 101, 8 is written as 1000). The number of 1's is also called the population count or Hamming weight of i. The array must start with ans[0] (which is always 0) and end with ans[n], so it always contains exactly n + 1 values, even when n = 0.

Follow up: it is very easy to come up with a solution with a runtime of O(n log n). Can you do it in linear time O(n) and possibly in a single pass? Can you do it without using any built in function (for example __builtin_popcount in C++)?

Input format: a single line containing the integer n.

Output format: print the n + 1 values ans[0], ans[1], ..., ans[n] on a single line, separated by single spaces.

## Examples

**Example 1**

```
Input:  n = 2
Output: [0,1,1]
```

0 --> 0 has zero 1's. 1 --> 1 has one 1. 2 --> 10 has one 1.
**Example 2**

```
Input:  n = 5
Output: [0,1,1,2,1,2]
```

0 --> 0, 1 --> 1, 2 --> 10, 3 --> 11, 4 --> 100, 5 --> 101. Counting the 1's gives 0, 1, 1, 2, 1, 2.
**Example 3**

```
Input:  n = 0
Output: [0]
```

The array has length n + 1 = 1 and only contains ans[0]. The binary form of 0 has no 1's.

## Constraints

- `0 <= n <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Computing each number's bit count independently from scratch (looping over its bits) works, but every number's answer can actually be derived from a smaller number's answer already computed.

</details>

<details><summary>Hint 2</summary>

Any integer i, when right-shifted by 1 bit, drops its lowest bit; the number of 1-bits in i therefore equals the number of 1-bits in i >> 1, plus 1 more if i's lowest bit was itself a 1.

</details>

<details><summary>Hint 3</summary>

Build the answer array from smallest to largest, using this relationship (ans[i] = ans[i >> 1] + (i & 1)) so each new value is computed in constant time from an already-known smaller value.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;

    // Write your solution here.
    // Print n + 1 space-separated values: for each i from 0 to n, the number
    // of 1 bits in the binary representation of i.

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

        // Write your solution here.
        // Print n + 1 space-separated values: for each i from 0 to n, the number
        // of 1 bits in the binary representation of i.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print n + 1 space-separated values: for each i from 0 to n, the number
    # of 1 bits in the binary representation of i.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print n + 1 space-separated values: for each i from 0 to n, the number
// of 1 bits in the binary representation of i.

```

## Sample test cases

**Test 1**

Input:

```
2
```

Expected output:

```
0 1 1
```
**Test 2**

Input:

```
5
```

Expected output:

```
0 1 1 2 1 2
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

