# Hamming Distance

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: bit-manipulation · Category: Bit Manipulation

> Brute force to optimized: checking all 32 positions versus XOR combined with bit clearing.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/hamming-distance  
Code editor: https://algorithmxlr8.io/solve-dsa/hamming-distance

## 1. Problem Statement

**Problem Summary:** Given two integers x and y, return the Hamming distance between them, the number of bit positions at which their binary representations differ.

![](../images/hamming-distance/1784882099364-860873647.png)

*Input flows through XOR-then-count-set-bits to produce the Hamming distance*

| Field | Detail |
|---|---|
| Problem Summary | Count the number of bit positions where x and y differ in their binary representations. |
| Input | Two non-negative integers x and y, each fitting in 32 bits. |
| Output | A single integer: the count of differing bit positions. |
| Constraints | 0 <= x, y <= 2^31 - 1 |
| Requirements | This is a pure computation with no array to mutate in place, and there is no output ordering to keep stable since the result is a single number. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bit Manipulation: XOR to find differences, Brian Kernighan's technique to count set bits |
| Difficulty | Beginner |
| Tags | Bit Manipulation, XOR, Bit Counting |
| Interview Focus | Recognizing that comparing two values bit by bit is really "count the set bits in x XOR y" |

---

## 3. Understand the Problem

Given two integers **x** and **y**, return the Hamming distance between them, the number of positions at which their binary representations differ.

> **Analogy: Counting Mismatched Switches Between Two Panels**
> 
> Like comparing two rows of on-off switches side by side and counting exactly how many positions have a switch flipped differently between the two rows.

![](../images/hamming-distance/1784710643311-562643215.png)

*XOR reveals every position where the two numbers differ, then those positions are counted*

---

## 4. Understand with Examples

### Example: x = 1 (binary 001), y = 4 (binary 100)

| Step | Result | Why |
|---|---|---|
| Comparing bit by bit: position 0 differs, position 2 differs, position 1 matches | two positions differ | Bit 0 of x is 1 but bit 0 of y is 0; bit 2 of x is 0 but bit 2 of y is 1; bit 1 is 0 in both, so it matches |
| Answer | 2 | Exactly two bit positions disagree between x and y |

### Example: x = 3 (binary 011), y = 1 (binary 001)

| Step | Result | Why |
|---|---|---|
| Comparing bit by bit: position 1 differs, positions 0 and 2 match | one position differs | Bit 1 of x is 1 but bit 1 of y is 0; bits 0 and 2 are identical in both numbers |
| Answer | 1 | Only one bit position disagrees |

### Edge case: x equals y

If both numbers are identical, every bit position matches exactly, so the Hamming distance is **0**.

---

## 5. How Should We Think?

Before jumping into a bit by bit comparison, it helps to notice what operation naturally highlights differences between two binary numbers.

> 💡 **How Should We Think?**
> 
> Observation 1: Comparing x and y bit by bit means checking, for every position, whether the two bits are the same or different.  
>   
> Observation 2: XOR is defined exactly as "1 where the two bits differ, 0 where they match", and it performs this comparison for all bit positions in a single operation, not one at a time.  
>   
> Observation 3: Once XOR has revealed every differing position as a 1 bit, the Hamming distance is simply the number of 1 bits set in that XOR result.  
>   
> Observation 4: Counting set bits is itself a well known subproblem, so this becomes two familiar operations chained together rather than one new algorithm.  
>   
> So the real question isn't 'how do I compare two numbers bit by bit', it's 'how do I count the set bits in x XOR y', a problem you may already know how to solve efficiently.

Keep this XOR then count framing in mind while working through the brute force solution below, since it's exactly the shortcut the optimized solution uses.

---

## 6. Brute Force Solution

Check every one of the 32 bit positions individually, extracting the corresponding bit from both x and y, and counting how many positions disagree.

### Step by step algorithm

- For each of the 32 bit positions, extract that bit from both x and y using shifting and masking.
- If the two extracted bits differ, increment the count.

**java**

```java
import java.util.*;

public class Main {
    int hammingDistance(int x, int y) {
        int count = 0;
        for (int i = 0; i < 32; i++) {                              // always checks all 32 positions
            int bitX = (x >> i) & 1;
            int bitY = (y >> i) & 1;
            if (bitX != bitY) count++;
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.hammingDistance(1, 4));
    }
}
```

**python**

```python
def hamming_distance(x, y):
    count = 0
    for i in range(32):                                       # always checks all 32 positions
        bit_x = (x >> i) & 1
        bit_y = (y >> i) & 1
        if bit_x != bit_y:
            count += 1
    return count


if __name__ == "__main__":
    print(hamming_distance(1, 4))
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int hammingDistance(int x, int y) {
    int count = 0;
    for (int i = 0; i < 32; i++) {                               // always checks all 32 positions
        int bitX = (x >> i) & 1;
        int bitY = (y >> i) & 1;
        if (bitX != bitY) count++;
    }
    return count;
}

int main() {
    cout << hammingDistance(1, 4) << endl;
    return 0;
}
```

### Why the code is written this way

- The loop always runs exactly 32 times regardless of x and y, because a fixed width integer always has 32 bit positions to check, even if most of them already match.
- Shifting each number right by i and masking with 1 isolates exactly one bit at a time, which is the most direct way to inspect an individual bit position.
- The count only increases when the two extracted bits differ, directly mirroring the problem's definition of Hamming distance.

---

## 7. Analyze the Brute Force

Every bit position of both numbers is directly compared, so every differing position is correctly counted.

> **Time and Space Complexity**
> 
> **Time:** O(32), a fixed number of comparisons.  
> **Space:** O(1), only a counter is kept.

**Limitation:** extracting and comparing each bit of both numbers separately does more work than necessary, when a single XOR operation could reveal every differing position at once.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why brute force is limited: it inspects all 32 positions even when most of them already match, wasting work on positions that agree.  
>   
> What it wastes: time spent extracting and comparing bits that are identical in x and y contributes nothing to the final answer.  
>   
> Can we avoid the wasted work: yes. XOR the two numbers once, and every differing position becomes a 1 automatically, with no manual per bit comparison needed.  
>   
> Can the results combine into one step: yes. After XOR, the problem becomes identical to "count the set bits in a single number", solvable with Brian Kernighan's technique in a number of steps equal to only the differing bits, not all 32.

XOR x and y together: every bit position where they differ becomes a 1 in the result, and every position where they match becomes a 0. The Hamming distance is then simply the number of set bits in this XOR result, which can be counted efficiently using Brian Kernighan's bit clearing technique instead of checking all 32 positions.

---

## 9. Optimized Solution

XOR the two numbers, then count the set bits in the result using repeated bit clearing.

### Dry run for x = 1 (001), y = 4 (100)

| Step | Result | Why |
|---|---|---|
| x XOR y | 001 XOR 100 = 101 | XOR marks every bit position where x and y disagree with a 1 |
| Clear the lowest set bit of 101 | 101 AND 100 = 100, count = 1 | x AND (x-1) always clears exactly the lowest set bit, letting us count that bit and move on |
| Clear the lowest set bit of 100 | 100 AND 011 = 000, count = 2 | The second and final set bit is cleared the same way, bringing the result to zero |
| Result reaches 0, stop | answer is 2 | Once no bits remain set, every differing position has been counted |

![](../images/hamming-distance/1784710644924-71132139.png)

*Optimized: XOR reveals differing bits at once, then count them with bit clearing*

**java**

```java
import java.util.*;

public class Main {
    int hammingDistance(int x, int y) {
        int xorResult = x ^ y;                                        // every differing bit position becomes a 1
        int count = 0;
        while (xorResult != 0) {
            xorResult &= (xorResult - 1);                                // clear the lowest set bit
            count++;
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.hammingDistance(1, 4));
    }
}
```

**python**

```python
def hamming_distance(x, y):
    xor_result = x ^ y                                        # every differing bit position becomes a 1
    count = 0
    while xor_result != 0:
        xor_result &= (xor_result - 1)                          # clear the lowest set bit
        count += 1
    return count


if __name__ == "__main__":
    print(hamming_distance(1, 4))
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int hammingDistance(int x, int y) {
    int xorResult = x ^ y;                                          // every differing bit position becomes a 1
    int count = 0;
    while (xorResult != 0) {
        xorResult &= (xorResult - 1);                                  // clear the lowest set bit
        count++;
    }
    return count;
}

int main() {
    cout << hammingDistance(1, 4) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(number of differing bits), since the loop runs only as many times as there are set bits in the XOR result.  
> **Space:** O(1), only a counter and the XOR result are kept.

### Why This Works

XOR is a bitwise operation that is 1 exactly when the two input bits differ, so applying it once to the entire numbers produces a result whose set bits are precisely the differing positions between x and y. Counting those set bits therefore counts exactly the Hamming distance, with no risk of missing or double counting a position.

| Bit of x | Bit of y | XOR Result | Counted as Differing? |
|---|---|---|---|
| 0 | 0 | 0 | No, bits match |
| 0 | 1 | 1 | Yes, bits differ |
| 1 | 0 | 1 | Yes, bits differ |
| 1 | 1 | 0 | No, bits match |

### Code walkthrough

- xorResult = x ^ y computes every differing bit position in one operation, replacing the need to inspect each of the 32 positions individually.
- The while loop only runs as many times as there are set bits remaining in xorResult, so it does no extra work for positions that already matched.
- xorResult &= (xorResult - 1) is Brian Kernighan's trick: subtracting 1 flips the lowest set bit and everything below it, and ANDing with the original clears exactly that lowest set bit.

---

## 10. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute Force | O(32) | O(1) | N/A, single integer output | Acceptable as a starting point, but should not be the final answer |
| Optimized (XOR + Bit Clearing) | O(number of differing bits) | O(1) | N/A, single integer output | Preferred solution, shows fluency with XOR and Brian Kernighan's technique |

---

## 11. Key Takeaways

This problem combines two foundational bit manipulation ideas directly: XOR to reveal differences between two values, and Brian Kernighan's bit clearing to count set bits efficiently, both of which reappear constantly across bit manipulation problems.

### Common Mistakes

- Comparing x and y bit by bit manually instead of recognizing that a single XOR operation already reveals every differing position at once, which adds unnecessary code and obscures the real insight.
- Using a fixed 32 iteration loop to count the XOR result's set bits instead of the faster bit clearing technique, which does extra work on bit positions that are already zero.
- Forgetting that XOR is symmetric, since x XOR y equals y XOR x, leading to unnecessary special casing of argument order that is not actually needed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| x equal to y | XOR result is 0, so the Hamming distance is 0 |
| x and y differ in every bit | XOR result has all bits set, which is the worst case for the bit clearing loop |
| One of the values is 0 | The Hamming distance equals the number of set bits in the other value alone |

### Interview Tips

Point out explicitly that this problem is really "Number of 1 Bits" applied to the XOR of two numbers, connecting it directly to that more foundational problem.

> **If The Interviewer Says This, Think This**
> 
> If they say "can you avoid checking every bit position", think XOR, since it identifies all differences in one operation.  
> If they say "can you count the set bits faster", think Brian Kernighan's bit clearing, which only loops as many times as there are set bits.  
> If they ask "does this remind you of another problem", think Number of 1 Bits, since this problem is that one applied to x XOR y.

### Interview Follow-up Questions

- How would you count the Hamming distance between every pair in an array of numbers?
- Can you compute the Hamming distance without using the XOR operator?
- How would this change for 64 bit integers instead of 32 bit?
- Can you solve 'Number of 1 Bits' using the same bit clearing technique shown here?

### Pattern Connections

- Number of 1 Bits, the exact set bit counting technique used here, applied directly to a single number.
- Single Number and Single Number II, other problems where XOR's ability to cancel out matching bits is the central trick.
- Counting Bits, which extends the same bit counting idea across a full range of numbers.

> **Complexity Summary**
> 
> Brute force: O(32) time, O(1) space.  
> Optimized (XOR plus bit clearing): O(number of differing bits) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** XOR to reveal bit differences, then count set bits
- **Core Idea:** x XOR y turns every differing bit position into a 1, reducing the problem to counting set bits
- **Time:** O(number of differing bits) with bit clearing, O(32) with brute force
- **Space:** O(1) in both approaches
- **Most Important Observation:** comparing two numbers bit by bit is the same as counting the set bits in their XOR
- **Interview Difficulty:** Beginner, a great warm-up for XOR based bit manipulation problems
- **One-line memory trick:** Hamming distance is just 'Number of 1 Bits' in disguise, applied to x XOR y

---

# Practice in the code editor

## Problem

The Hamming distance between two integers is the number of positions at which the corresponding bits are different.

Given two integers x and y, return the Hamming distance between them.

Compare the binary representations of x and y bit by bit, padding the shorter one with leading zeros. A position counts when one number has a 1 there and the other has a 0. This is the same as the number of 1 bits in x XOR y.

Input format: a single line with two integers x and y separated by a space.

Output format: print a single integer, the Hamming distance between x and y.

## Examples

**Example 1**

```
Input:  x = 1, y = 4
Output: 2
```

1 is 0001 and 4 is 0100 in binary. They differ at bit 0 and at bit 2, so the distance is 2.
**Example 2**

```
Input:  x = 3, y = 1
Output: 1
```

3 is 11 and 1 is 01 in binary. Only bit 1 differs.
**Example 3**

```
Input:  x = 0, y = 2147483647
Output: 31
```

2147483647 = 2^31 - 1 has 31 one bits and 0 has none, so all 31 positions differ.

## Constraints

- `0 <= x, y <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Two numbers differ at exactly the bit positions where their XOR has a 1 bit.

</details>

<details><summary>Hint 2</summary>

So the Hamming distance is simply the count of 1 bits in x XOR y.

</details>

<details><summary>Hint 3</summary>

Reuse the same bit-counting technique from Number of 1 Bits: repeatedly check the lowest bit and shift right, or use the n & (n - 1) trick to clear the lowest set bit each time.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int x, y;
    cin >> x >> y;

    // Write your solution here.
    // Print the Hamming distance between x and y (the number of bit
    // positions where they differ).

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int x = sc.nextInt();
        int y = sc.nextInt();

        // Write your solution here.
        // Print the Hamming distance between x and y (the number of bit
        // positions where they differ).
    }
}

```

**python**

```python
def main():
    x, y = map(int, input().split())

    # Write your solution here.
    # Print the Hamming distance between x and y (the number of bit
    # positions where they differ).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split(/\s+/).map(Number);
const [x, y] = data;

// Write your solution here.
// Print the Hamming distance between x and y (the number of bit
// positions where they differ).

```

## Sample test cases

**Test 1**

Input:

```
1 4
```

Expected output:

```
2
```
**Test 2**

Input:

```
3 1
```

Expected output:

```
1
```

