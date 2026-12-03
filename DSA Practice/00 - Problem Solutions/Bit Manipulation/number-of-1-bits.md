# Number of 1 Bits

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: bit-manipulation · Category: Bit Manipulation

> Brute force to optimized: checking all 32 positions versus Brian Kernighan's bit clearing trick.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-1-bits  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-1-bits

## 1. Problem Statement

**Problem Summary:** Given a positive integer n, return the number of set bits (bits equal to 1) in its binary representation, sometimes called its Hamming weight.

![](../images/number-of-1-bits/1784814824241-90243775.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return how many bits are set to 1 in the binary representation of a given integer. |
| Input | n, a positive integer (treated as a 32 bit unsigned value). |
| Output | A single integer, the count of set bits. |
| Constraints | The input is interpreted as a 32 bit unsigned integer. |
| Requirements | No in-place mutation applies since the input is a single integer, and there is no ordering to preserve in the output, which is just a count. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Brian Kernighan's bit clearing trick, n AND (n minus 1), which removes exactly the lowest set bit each time. |
| Difficulty | Beginner |
| Tags | Bit Manipulation |
| Interview Focus | Recognizing that work should scale with the number of set bits, not with a fixed 32 checks. |

---

## 3. Understand the Problem

Given a positive integer **n**, return the number of set bits (bits equal to 1) in its binary representation, sometimes called its Hamming weight.

> **Analogy: Counting Lit Switches on a Control Panel**
> 
> Like counting how many switches on a row of 32 on-off switches are currently flipped to the "on" position, without needing to know their exact arrangement, just the total count.

![](../images/number-of-1-bits/1784710524003-500461074.png)

*Count how many bits in the binary representation are set to 1*

---

## 4. Understand with Examples

### Example: n = 11 (binary 1011)

| Step | Result | Why |
|---|---|---|
| Binary representation is 1011 | three bits are set to 1 | positions 0, 1, and 3 (counting from the right, zero indexed) each hold a 1 |
| Answer | 3 | the total count of set bits |

### Example: n = 128 (binary 10000000)

| Step | Result | Why |
|---|---|---|
| Binary representation is 10000000 | only one bit is set | a single 1 sits at position 7, every other position is 0 |
| Answer | 1 | the total count of set bits |

### Edge case: n = 0

A value of 0 has no set bits anywhere in its binary representation, so the answer is **0**.

---

## 5. How Should We Think?

It helps to ask whether every one of the 32 bit positions genuinely needs to be inspected, or whether work can be limited to just the bits that are actually set.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force checks all 32 fixed positions individually with a shift and a mask, doing the same amount of work whether n has zero set bits or all 32 set.  
>   
> Observation 2: A number ending with several trailing zero bits gains nothing from being checked bit by bit; there is a direct arithmetic way to jump straight past those zeros.  
>   
> Observation 3: Subtracting 1 from n flips every trailing zero bit to a 1 and flips the lowest set bit itself to 0, so ANDing n with n minus 1 always clears exactly that lowest set bit while leaving every bit above it untouched.  
>   
> Observation 4: Tracing n = 11 (1011) confirms it, applying n AND (n minus 1) three times in a row clears the three set bits one at a time and reaches 0, so counting the iterations directly gives 3, without ever inspecting the 29 positions that were already 0.

Recognizing that n AND (n minus 1) always removes exactly one set bit is what turns a fixed 32 step scan into a loop that runs only as many times as there are set bits.

---

## 6. Brute Force Solution

Check every one of the 32 bit positions individually, testing whether each one is set by shifting and masking, and count how many are.

### Step by step algorithm

- For each of the 32 bit positions, isolate that bit using a mask.
- If it is set, increment the count.

**python**

```python
def hamming_weight(n):
    count = 0
    for i in range(32):                                       # always checks all 32 positions
        if (n >> i) & 1:
            count += 1
    return count


if __name__ == "__main__":
    n = 11
    print(hamming_weight(n))
```

**java**

```java
import java.util.*;

public class Main {
    int hammingWeight(int n) {
        int count = 0;
        for (int i = 0; i < 32; i++) {                              // always checks all 32 positions
            if (((n >>> i) & 1) == 1) count++;
        }
        return count;
    }

    public static void main(String[] args) {
        int n = 11;
        Main solution = new Main();
        System.out.println(solution.hammingWeight(n));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int hammingWeight(uint32_t n) {
    int count = 0;
    for (int i = 0; i < 32; i++) {                               // always checks all 32 positions
        if ((n >> i) & 1) count++;
    }
    return count;
}

int main() {
    uint32_t n = 11;
    cout << hammingWeight(n) << endl;
    return 0;
}
```

### Why the code is written this way

- The loop always runs exactly 32 times regardless of n, since every bit position needs to be checked individually with no way yet to skip the zero ones.
- An unsigned right shift is used so that a 1 bit shifted in from the left on some platforms cannot masquerade as a set bit at the wrong position.

---

## 7. Analyze the Brute Force

Every one of the 32 possible bit positions is directly checked, so every set bit is correctly counted.

> **Time and Space Complexity**
> 
> **Time:** O(32), a fixed number of checks regardless of how many bits are actually set.  
> **Space:** O(1), only a counter is kept.

**Limitation:** this always performs all 32 checks even when n has very few set bits, when a technique exists that only performs as many steps as there are actual set bits.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it inspects all 32 fixed bit positions no matter how few of them are actually set.  
>   
> What it wastes: every position holding a 0 still costs one shift and one mask, work that produces no useful information.  
>   
> The key arithmetic fact: subtracting 1 from n turns its lowest set bit into 0 and every trailing zero bit below it into 1, so ANDing n with n minus 1 clears exactly that lowest set bit and nothing else.  
>   
> The core idea: repeatedly clear the lowest set bit with n AND (n minus 1) and count how many times it takes to reach 0, since that count is exactly the number of set bits.

Use the identity that n AND (n minus 1) always clears exactly the lowest set bit of n, leaving every other bit unchanged. Repeating this operation and counting how many times it takes to reach 0 gives exactly the number of set bits, without ever needing to check positions that are already 0.

---

## 9. Optimized Solution

Repeatedly clear the lowest set bit using n AND (n minus 1), counting the iterations.

### Dry run for n = 11 (binary 1011)

| Step | n before | n and (n minus 1) | Count so far |
|---|---|---|---|
| 1 | 1011 | 1011 and 1010 = 1010 | 1 |
| 2 | 1010 | 1010 and 1001 = 1000 | 2 |
| 3 | 1000 | 1000 and 0111 = 0000 | 3 |

![](../images/number-of-1-bits/1784710526105-260372134.png)

*Optimized: n and (n minus 1) clears the lowest set bit, count until n reaches 0*

**python**

```python
def hamming_weight(n):
    count = 0
    while n != 0:
        n &= (n - 1)                                            # clears the lowest set bit
        count += 1
    return count


if __name__ == "__main__":
    n = 11
    print(hamming_weight(n))
```

**java**

```java
import java.util.*;

public class Main {
    int hammingWeight(int n) {
        int count = 0;
        while (n != 0) {
            n &= (n - 1);                                              // clears the lowest set bit
            count++;
        }
        return count;
    }

    public static void main(String[] args) {
        int n = 11;
        Main solution = new Main();
        System.out.println(solution.hammingWeight(n));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int hammingWeight(uint32_t n) {
    int count = 0;
    while (n != 0) {
        n &= (n - 1);                                                // clears the lowest set bit
        count++;
    }
    return count;
}

int main() {
    uint32_t n = 11;
    cout << hammingWeight(n) << endl;
    return 0;
}
```

### Why This Works

Each application of n AND (n minus 1) removes exactly one set bit and never removes or creates any other bit, so the number of iterations needed to reach 0 is exactly equal to the number of bits that were originally set.

| Case | What Happens | Result |
|---|---|---|
| n has zero set bits (n = 0) | The loop condition is false immediately | Correctly returns 0 without ever entering the loop |
| n has k set bits | The loop runs exactly k times, clearing one bit per iteration | Correctly returns k |

> **Time and Space Complexity**
> 
> **Time:** O(number of set bits), since the loop runs exactly once per set bit.  
> **Space:** O(1), only a counter is kept.

### Code walkthrough

- The loop condition checks n against 0 directly, so it naturally stops the moment every set bit has been cleared.
- Each iteration performs one AND operation and one increment, with no wasted work on bit positions that are already 0.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check all 32 positions) | O(32) | O(1) | Correct and already constant time, but does unnecessary work on unset bits. |
| Optimized (Brian Kernighan's algorithm) | O(number of set bits) | O(1) | The expected answer, scaling with the actual number of set bits instead of a fixed 32. |

---

## 11. Key Takeaways

The identity n AND (n minus 1) clearing the lowest set bit, known as Brian Kernighan's algorithm, is a foundational bit manipulation trick that reappears in many other problems involving counting or isolating set bits.

### Common Mistakes

- Using a signed right shift on a negative number in languages where that matters, which can shift in 1s instead of 0s and produce an infinite loop, when an unsigned shift should be used instead.
- Forgetting that this technique's runtime depends on the number of set bits, not on 32, which matters when reasoning about its worst versus best case behavior.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equal to 0 | Zero set bits, the loop never executes at all. |
| n with every bit set (all 1s in a 32 bit representation) | Takes the full 32 iterations, the worst case for this technique. |

### Interview Tips

Mention that many processors also provide a dedicated popcount hardware instruction that computes this in a single cycle, useful context to bring up when asked about further optimizing beyond the bit trick itself.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid checking every bit position"**, think: n AND (n minus 1) to skip straight past unset bits.  
> If the interviewer says **"is there hardware support for this"**, think: mention the popcount instruction available on modern processors.  
> If the interviewer says **"what if n is negative"**, think: treat it as its 32 bit unsigned bit pattern, and use an unsigned shift if checking bit by bit.

### Interview Follow-up Questions

- Why does n AND (n minus 1) always clear exactly the lowest set bit and nothing else?
- How would you count set bits across a large range of numbers from 0 to n efficiently, without repeating this per number?
- What hardware instruction exists for this operation, and when would you mention it in an interview?
- How would a signed right shift on a negative number cause this to behave incorrectly?

### Pattern Connections

- Counting Bits, which computes this same Hamming weight for every number from 0 to n using a dynamic programming relationship instead of recomputing from scratch each time.
- Single Number and Single Number II/III, which rely on bit level properties (XOR cancellation, counting bits across all numbers) in the same spirit as isolating and clearing individual bits.
- Any problem asking to isolate, clear, or count specific bits, where n AND (n minus 1) and its counterpart n AND (negation of n) are standard building blocks.

> **Complexity Summary**
> 
> Brute force: O(32) time, O(1) space.  
> Optimized (Brian Kernighan's algorithm): O(number of set bits) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Brian Kernighan's bit clearing trick, n AND (n minus 1), removing exactly the lowest set bit each iteration.
- **Core Idea:** repeatedly clear the lowest set bit and count the iterations until n reaches 0.
- **Time:** O(32) for the brute force, O(number of set bits) for the optimized approach.
- **Space:** O(1) for both approaches.
- **Most Important Observation:** subtracting 1 from n always flips its lowest set bit and every trailing zero below it, making n AND (n minus 1) a precise way to remove exactly one set bit.
- **Interview Difficulty:** the brute force is trivial; producing the Kernighan bit trick unprompted, with a correct explanation of why it works, is what stands out.
- **One line memory trick:** n AND (n minus 1) clears the lowest set bit, count until n hits 0.

---

# Practice in the code editor

## Problem

Given a positive integer n, write a function that returns the number of set bits in its binary representation (also known as the Hamming weight).

A set bit is a bit equal to 1. For example, 11 is 1011 in binary and has three set bits.

Follow up: If this function is called many times, how would you optimize it?

Input format: A single line containing the integer n in decimal.

Output format: Print a single integer: the number of 1 bits in the binary representation of n.

## Examples

**Example 1**

```
Input:  n = 11
Output: 3
```

The input binary string 1011 has a total of three set bits.
**Example 2**

```
Input:  n = 128
Output: 1
```

The input binary string 10000000 has a total of one set bit.
**Example 3**

```
Input:  n = 2147483645
Output: 30
```

The input binary string 1111111111111111111111111111101 has a total of thirty set bits.

## Constraints

- `1 <= n <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

You can check the lowest bit of n directly using a bitwise AND with 1, then shift n right by one bit to examine the next bit, repeating until n becomes 0.

</details>

<details><summary>Hint 2</summary>

A slightly faster trick: n & (n - 1) always clears the lowest set bit of n. Repeating this and counting how many times it takes to reach 0 gives the number of set bits directly, skipping over runs of 0 bits entirely.

</details>

<details><summary>Hint 3</summary>

Be careful with right-shifting: use an unsigned (logical) right shift, not a sign-extending one, so a large value with its highest bit set doesn't get treated as negative.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    unsigned int n;
    cin >> n;

    // Write your solution here.
    // Print the number of '1' bits in the binary representation of n.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong();

        // Write your solution here.
        // Print the number of '1' bits in the binary representation of n.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print the number of '1' bits in the binary representation of n.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print the number of '1' bits in the binary representation of n.

```

## Sample test cases

**Test 1**

Input:

```
11
```

Expected output:

```
3
```
**Test 2**

Input:

```
128
```

Expected output:

```
1
```
**Test 3**

Input:

```
2147483645
```

Expected output:

```
30
```

