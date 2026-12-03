# Sum of Two Integers

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: bit-manipulation · Category: Bit Manipulation

> Brute force to optimized: repeated increment/decrement versus XOR for the sum and AND shifted left for the carry.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/sum-of-two-integers  
Code editor: https://algorithmxlr8.io/solve-dsa/sum-of-two-integers

## 1. Problem Statement

**Problem Summary:** Given two integers a and b, return their sum without using the plus or minus operators.

![](../images/sum-of-two-integers/1784882420557-924944556.png)

*Input flows through repeated XOR-for-sum and AND-shift-for-carry to produce the total*

| Field | Detail |
|---|---|
| Problem Summary | Compute a + b using only bitwise operations, no + or - allowed. |
| Input | Two integers a and b, which may be negative, each fitting in 32 bits. |
| Output | A single integer: the sum of a and b. |
| Constraints | -1000 <= a, b <= 1000, values fit within a signed 32-bit integer. |
| Requirements | This is a pure computation with no array to mutate in place, and there is no output ordering to keep stable since the result is a single integer. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bit Manipulation: XOR for the carry-free sum, AND shifted left for the carry |
| Difficulty | Intermediate |
| Tags | Bit Manipulation, XOR, AND, Carry Propagation |
| Interview Focus | Reconstructing addition from bitwise primitives without using + or - |

---

## 3. Understand the Problem

Given two integers **a** and **b**, return their sum without using the plus or minus operators.

> **Analogy: Adding on an Abacus Without Saying "Plus"**
> 
> Like adding two numbers on an abacus by physically sliding beads and carrying overflow into the next column, without ever using the words "add" or "subtract", just physical movement and overflow handling.

![](../images/sum-of-two-integers/1784710797255-230115687.png)

*Compute a sum using only bitwise operations, no arithmetic plus or minus allowed*

---

## 4. Understand with Examples

### Example: a = 1, b = 2

| Step | Result | Why |
|---|---|---|
| 1 in binary is 01, 2 in binary is 10, no overlapping bits at all | no carrying needed | Since no bit position has a 1 in both numbers simultaneously, XOR alone already gives the correct sum with nothing left to carry |
| Answer | 3 | 01 XOR 10 equals 11, which is 3 |

### Example: a = 2, b = 3

| Step | Result | Why |
|---|---|---|
| 2 is 010, 3 is 011, they overlap at the lowest bit, producing a carry | carry propagates one position left | Both numbers have a 1 at bit 0, so that position must carry into bit 1 just like carrying in decimal addition |
| Answer | 5 | After the carry is folded back in, the final XOR-based sum settles at 5 |

### Edge case: a = -1, b = 1

Negative numbers are represented in two's complement, and adding -1 and 1 correctly produces **0** once every bit, including the carry out of the highest bit, is handled consistently.

---

## 5. How Should We Think?

Before reaching for the plus operator out of habit, it helps to break addition down into the two things it actually does at the bit level: combining bits, and carrying overflow.

> 💡 **How Should We Think?**
> 
> Observation 1: Adding two bits without carrying is exactly what XOR computes, since 0+0=0, 1+0=1, 0+1=1, and 1+1=0 (because 1+1 is 10 in binary, and the low bit of that is 0).  
>   
> Observation 2: The carry that XOR misses happens only when both bits are 1, which is exactly what AND detects, and that carry always lands one position to the left, which a left shift produces.  
>   
> Observation 3: So a full add is "XOR for the carry-free sum" plus "AND then shift left for the carry", and that carry itself might need to be added into the running sum, which means the same two steps can simply be repeated.  
>   
> Observation 4: Since the carry can only ripple left through a fixed number of bit positions, this repetition is guaranteed to end once there is no carry left to propagate.  
>   
> So this isn't really about avoiding the plus operator, it's about noticing that addition is just repeated XOR-and-carry until the carry runs out.

This XOR-and-carry framing is exactly the shortcut the optimized solution below uses, once you have seen why the slower brute force approach falls short.

---

## 6. Brute Force Solution

Simulate addition the slowest possible way: repeatedly increment a by one, b separate times, using only a basic increment operation each time.

### Step by step algorithm

- Repeat b times: increment a by 1 using a simple increment.
- Return the final value of a.

**java**

```java
import java.util.*;

public class Main {
    int getSum(int a, int b) {
        if (b >= 0) {
            for (int i = 0; i < b; i++) a++;                          // increment one at a time, b times
        } else {
            for (int i = 0; i < -b; i++) a--;                          // decrement one at a time for a negative b
        }
        return a;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.getSum(1, 2));
    }
}
```

**python**

```python
def get_sum(a, b):
    if b >= 0:
        for _ in range(b):
            a += 1                                              # increment one at a time, b times
    else:
        for _ in range(-b):
            a -= 1                                              # decrement one at a time for a negative b
    return a


if __name__ == "__main__":
    print(get_sum(1, 2))
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int getSum(int a, int b) {
    if (b >= 0) {
        for (int i = 0; i < b; i++) a++;                            // increment one at a time, b times
    } else {
        for (int i = 0; i < -b; i++) a--;                            // decrement one at a time for a negative b
    }
    return a;
}

int main() {
    cout << getSum(1, 2) << endl;
    return 0;
}
```

### Why the code is written this way

- Looping b times and incrementing a once per iteration directly simulates what addition means, one unit at a time, which makes correctness obvious even though it is slow.
- The negative-b branch decrements instead of incrementing, since adding a negative number is the same as subtracting its absolute value.
- This approach still technically depends on the built-in increment and decrement operators, which is why it does not fully satisfy the spirit of solving this without addition or subtraction.

---

## 7. Analyze the Brute Force

Repeated incrementing eventually reaches the correct sum, though it technically still relies on increment and decrement operations that are themselves a disguised form of addition and subtraction.

> **Time and Space Complexity**
> 
> **Time:** O(b), proportional to the magnitude of b, extremely slow for large values.  
> **Space:** O(1), only the running value is kept.

**Limitation:** this is both slow for large values and philosophically still uses addition and subtraction under the hood through the increment and decrement operators, which does not genuinely demonstrate an addition free approach.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why brute force is limited: it loops proportionally to the magnitude of b, and for large values this is extremely slow, plus it secretly reuses increment and decrement, which are themselves addition and subtraction in disguise.  
>   
> What it wastes: it processes one unit of value per iteration instead of processing all bit positions in parallel.  
>   
> Can we avoid the wasted work: yes. XOR combines every bit position's carry-free sum in one operation, and AND then shift left produces every carry in one operation too.  
>   
> Can the results combine into one step: yes. Repeating "XOR for sum, AND-shift for carry" until the carry is zero converges in at most 32 rounds, bounded by the fixed bit width, not by the value of b.

Addition can be broken into two independent parts using pure bitwise operations: XOR of a and b gives the sum of every bit position ignoring any carrying, and AND of a and b, shifted left by one, gives exactly the carry that needs to be added into the next higher position. Treating that carry as a new value to add back in, and repeating this XOR-and-carry process, converges to the final sum once the carry becomes zero.

---

## 9. Optimized Solution

Repeatedly compute the carry free sum via XOR and the carry via AND shifted left, until the carry disappears.

### Dry run for a = 2 (010), b = 3 (011)

| Step | a (carry free sum so far) | b (carry to add) | Why |
|---|---|---|---|
| Start | 010 (2) | 011 (3) | Initial values before any XOR and carry round |
| XOR gives new a, AND shifted left gives new b | 001 (2 XOR 3 = 1) | 100 ((2 AND 3) << 1 = 4) | Bit 0 is 1 in both numbers, so XOR clears it to 0 there while AND detects the overlap and shifts it left into bit 1 as a carry |
| XOR gives new a, AND shifted left gives new b | 101 (1 XOR 4 = 5) | 000 ((1 AND 4) << 1 = 0) | 1 and 4 share no overlapping bits, so AND produces 0, meaning there is nothing left to carry |
| b is now 0, stop | final answer | 5 | Once the carry variable reaches 0, a already holds the complete sum |

![](../images/sum-of-two-integers/1784710799079-109514862.png)

*Optimized: XOR for the carry free sum, AND shifted left for the carry, repeat until no carry remains*

**java**

```java
import java.util.*;

public class Main {
    int getSum(int a, int b) {
        while (b != 0) {
            int carry = (a & b) << 1;                                    // bits that need to carry into the next position
            a = a ^ b;                                                     // sum of this round, ignoring carrying
            b = carry;
        }
        return a;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.getSum(2, 3));
    }
}
```

**python**

```python
def get_sum(a, b):
    mask = 0xFFFFFFFF                                         # keeps values within 32 bit range
    while b != 0:
        carry = (a & b) << 1                                     # bits that need to carry into the next position
        a = (a ^ b) & mask                                         # sum of this round, ignoring carrying
        b = carry & mask
    return a if a <= 0x7FFFFFFF else ~(a ^ mask)                  # convert back to a signed result if needed


if __name__ == "__main__":
    print(get_sum(2, 3))
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int getSum(int a, int b) {
    while (b != 0) {
        int carry = (unsigned)(a & b) << 1;                              // bits that need to carry into the next position
        a = a ^ b;                                                          // sum of this round, ignoring carrying
        b = carry;
    }
    return a;
}

int main() {
    cout << getSum(2, 3) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(32), bounded by the fixed bit width of the integers, since the carry can propagate at most that many positions.  
> **Space:** O(1), only a couple of running values are kept.

### Why This Works

XOR correctly computes the sum of two bits whenever at most one of them is 1, since in those cases there is no carry to produce. The only case XOR gets wrong on its own is when both bits are 1, where the true sum is 10 in binary, a carry into the next position; AND detects exactly this case, and shifting left moves that carry into the correct next bit position. Repeating this process folds every carry back in until none remain, at which point the XOR result is the true, fully carried sum.

| Bit of a | Bit of b | XOR (sum bit) | AND then shift left (carry?) |
|---|---|---|---|
| 0 | 0 | 0 | No carry, since 0 + 0 = 0 |
| 0 | 1 | 1 | No carry, since 0 + 1 = 1 |
| 1 | 0 | 1 | No carry, since 1 + 0 = 1 |
| 1 | 1 | 0 | Yes, carries into the next bit, since 1 + 1 = 10 in binary |

### Code walkthrough

- a ^ b computes the sum of every bit position as if there were no carrying, which is correct everywhere except positions where both bits were 1.
- (a & b) shifted left by 1 finds exactly those both-1 positions and moves them one place left, since that is where their carry belongs.
- Reassigning a to the XOR result and b to the shifted carry, then looping, keeps folding any remaining carry back in until b becomes 0 and no carry is left.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute Force | O(b) | O(1) | N/A, single integer output | Too slow for large b, and does not genuinely avoid addition or subtraction under the hood |
| Optimized (XOR + Carry) | O(32) | O(1) | N/A, single integer output | Preferred solution, demonstrates true bitwise addition without + or - |

---

## 11. Key Takeaways

This problem is the classic demonstration that XOR performs addition without carrying, and AND followed by a left shift computes exactly the carry, together fully reconstructing addition from purely bitwise primitives.

### Common Mistakes

- Forgetting to mask values to 32 bits in languages without fixed width integers, which can let intermediate values grow unexpectedly during the carry loop.
- Not handling negative numbers carefully, since their two's complement representation must flow through the exact same XOR and carry logic without special casing.
- Assuming the loop always runs a fixed number of times regardless of input, when really it stops as soon as the carry reaches zero, which can happen well before 32 rounds.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| One of the two values is 0 | The loop terminates immediately since there is no carry to propagate |
| Adding a positive and a negative number that sum to exactly 0 | The two's complement based carry logic handles this correctly without any special casing |
| Both values are negative | Two's complement representation means the same XOR and carry rules still apply unchanged |

### Interview Tips

- State the two rules explicitly before coding: XOR performs addition ignoring carries, AND shifted left computes exactly what needs to be carried, since naming both rules up front makes the repeat-until-no-carry loop much easier to follow.

> **If The Interviewer Says This, Think This**
> 
> If they say "you cannot use plus or minus", think XOR for the carry-free sum and AND then shift for the carry.  
> If they say "can you avoid looping proportional to the value", think about why the carry-based approach only needs at most 32 rounds.  
> If they ask "how does this handle negative numbers", think two's complement, since XOR and AND behave consistently on the underlying bit pattern regardless of sign.

### Interview Follow-up Questions

- How would you implement subtraction using the same bitwise building blocks?
- Why is the number of rounds in the optimized solution bounded by 32?
- Could this technique be extended to multiply two numbers using only bitwise operations?
- How does two's complement representation affect the carry logic for negative numbers?

### Pattern Connections

- Hamming Distance, another problem where XOR is the key operation for comparing bit patterns.
- Single Number and Single Number II, where XOR's cancellation property is the central trick.
- Multiply Strings, a different 'reconstruct an arithmetic operation from smaller primitives' problem.

> **Complexity Summary**
> 
> Brute force: O(b) time, O(1) space.  
> Optimized (XOR and carry): O(32) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** XOR for carry-free addition, AND shifted left for the carry
- **Core Idea:** Addition is XOR (bit sum without carry) plus AND-shifted-left (the carry), repeated until no carry remains
- **Time:** O(32) for the optimized solution, O(b) for brute force
- **Space:** O(1) in both approaches
- **Most Important Observation:** a full addition is just XOR-and-carry repeated until the carry disappears
- **Interview Difficulty:** Intermediate, a strong test of comfort with bitwise carry propagation
- **One-line memory trick:** XOR adds without carrying, AND-shifted-left finds the carry, repeat until there isn't one

---

# Practice in the code editor

## Problem

Given two integers a and b, return the sum of the two integers without using the operators + and -.

The intended approach works on the binary representation: the XOR of a and b gives the sum without carries, and the AND of a and b shifted left by one gives the carries. Repeating these two steps until there is no carry left produces the sum. Negative numbers are stored in two's complement, so the same idea works for them, but in languages with unbounded integers such as Python the values have to be masked to 32 bits.

Input format: A single line containing the two integers a and b separated by a space.

Output format: Print a single integer, the value of a + b.

## Examples

**Example 1**

```
Input:  a = 1, b = 2
Output: 3
```

1 is 01 and 2 is 10 in binary. They share no set bits, so XOR gives 11 = 3 with no carry.
**Example 2**

```
Input:  a = 2, b = 3
Output: 5
```

XOR gives 1 and the carry is (2 AND 3) shifted left = 4. Then 1 XOR 4 = 5 with no further carry, so the sum is 5.
**Example 3**

```
Input:  a = -2, b = 3
Output: 1
```

In two's complement the same carry process gives -2 + 3 = 1.

## Constraints

- `-1000 <= a, b <= 1000`

## Hints

<details><summary>Hint 1</summary>

Think about how addition works at the bit level: XOR-ing two bits gives their sum ignoring any carry, while AND-ing them tells you whether a carry was generated.

</details>

<details><summary>Hint 2</summary>

A carry generated at one bit position needs to be added in at the NEXT bit position over, which is exactly a left shift by one.

</details>

<details><summary>Hint 3</summary>

Repeat this process (XOR for the sum-so-far, AND-then-shift for the new carry) until there is no carry left to add.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int a, b;
    cin >> a >> b;

    // Write your solution here.
    // Print a + b, without using the + or - operators.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int a = sc.nextInt();
        int b = sc.nextInt();

        // Write your solution here.
        // Print a + b, without using the + or - operators.
    }
}

```

**python**

```python
def main():
    a, b = map(int, input().split())

    # Write your solution here.
    # Print a + b, without using the + or - operators.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split(/\s+/).map(Number);
const [a, b] = data;

// Write your solution here.
// Print a + b, without using the + or - operators.

```

## Sample test cases

**Test 1**

Input:

```
1 2
```

Expected output:

```
3
```
**Test 2**

Input:

```
2 3
```

Expected output:

```
5
```

