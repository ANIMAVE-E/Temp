# Bitwise AND of Numbers Range

Difficulty: **Intermediate** · Level 2 · 7 min read · Tags: bit-manipulation · Category: Bit Manipulation

> Looping through every number in the range versus shifting m and n right together to find their shared bit prefix.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/bitwise-and-of-numbers-range  
Code editor: https://algorithmxlr8.io/solve-dsa/bitwise-and-of-numbers-range

## 1. Problem Statement

**Problem Summary:** Given two integers m and n, where m is less than or equal to n, return the bitwise AND of every number in the range from m to n, inclusive.

![](../images/bitwise-and-of-numbers-range/1786174029305-586494316.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | m and n, two non negative integers with m less than or equal to n. |
| Output | A single integer, the bitwise AND of every number from m to n. |
| Constraint | n can be far larger than m, so the range can contain a huge number of values. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Common bit prefix, since ANDing a wide range of numbers keeps only the bits that never change across that range. |
| Difficulty | Intermediate |
| Tags | Bit Manipulation |
| Interview Focus | Realising that any bit position that flips at least once between m and n must become 0 in the final answer. |

---

## 3. Understand the Problem

The AND operation keeps a bit as 1 only if that bit is 1 in every single number being combined. Once a range is wide enough that a bit position flips even once between m and n, that bit position is guaranteed to be 0 somewhere in the range, and that alone is enough to make it 0 in the final answer.

> **Picture a row of light switches, one for each bit position, and a large group of people, one for each number in the range. A light stays on only if every single person in the group has that switch turned on. If even one person in a very large group has a switch turned off, that light goes off for the whole group.**
> 
> Analogy: A Light That Stays On Only If Everyone Agrees

![](../images/bitwise-and-of-numbers-range/1786174030618-647834045.png)

*Any bit that changes across the range becomes 0 after ANDing everything*

---

## 4. Understand with Examples

### Example: m equal to 5, n equal to 7

| Step | Result |
|---|---|
| Binary of 5, 6, 7 | 101, 110, 111 |
| AND all three together | 100 |
| Answer | 4 |

### Example: m equal to 0, n equal to 1

| Step | Result |
|---|---|
| Binary of 0, 1 | 0, 1 |
| AND together | 0 |
| Answer | 0 |

### Edge case: m equal to n

When m and n are the same number, there is only one value in the range, so the answer is simply that number itself, no bits change at all.

---

## 5. How Should We Think?

The direct approach of looping through every number and ANDing them one at a time works, but it can be extremely slow when n is much larger than m.

> 💡 **How Should We Think?**
> 
> Observation 1: As soon as m and n differ in a certain bit position, every value in between will also cover both a 0 and a 1 at that position at some point, so that bit is guaranteed to become 0 in the final answer.  
>   
> Observation 2: This means the answer only keeps the bits that are common to both m and n from the most significant side, up until the first bit where they differ.  
>   
> Observation 3: Shifting m and n one bit to the right at the same time, again and again, is a simple way to find exactly where they stop differing. Once shifting makes them equal, that equal value is the shared prefix.  
>   
> Observation 4: Shifting the shared prefix back to the left by the same number of positions restores it to its correct place, with every bit after it set to 0, exactly matching what ANDing the whole range would produce.

![](../images/bitwise-and-of-numbers-range/1786174031692-588987070.png)

*Keep shifting right until both numbers match, that match is the common prefix*

Turning the problem into finding a shared bit prefix avoids ever looping through the actual numeric range, no matter how wide it is.

---

## 6. Brute Force Solution

Start with the answer equal to m, then AND it with every number up to n, one number at a time.

### Step by step algorithm

- Set result to m.
- For every number from m plus one up to n, AND result with that number.
- Return result once the loop finishes.

![](../images/bitwise-and-of-numbers-range/1786174032624-351224949.png)

*Brute force, AND every number in the range one by one*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int rangeBitwiseAnd(int m, int n) {
    int result = m;
    for (int i = m + 1; i <= n; i++) {
        result &= i;               // combine one more number into the running result
    }
    return result;
}

int main() {
    cout << rangeBitwiseAnd(5, 7) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int rangeBitwiseAnd(int m, int n) {
        int result = m;
        for (int i = m + 1; i <= n; i++) {
            result &= i;                // combine one more number into the running result
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.rangeBitwiseAnd(5, 7));
    }
}
```

**python**

```python
def range_bitwise_and(m, n):
    result = m
    for i in range(m + 1, n + 1):
        result &= i               # combine one more number into the running result
    return result


if __name__ == "__main__":
    print(range_bitwise_and(5, 7))
```

### Why the code is written this way

- Starting the result at m and folding in each following number matches exactly how the AND operation is defined across a group of values.
- This is simple and obviously correct, which makes it a good way to first explain the problem before optimizing it.

---

## 7. Analyze the Brute Force

This gives the correct AND for the range, since it literally performs the operation the problem describes.

> **Note**
> 
> **Time:** O(n minus m), one AND operation per number in the range.  
> **Space:** O(1), only a running result is stored.

**Limitation:** when n is much larger than m, the range can contain an enormous number of values, making this approach far too slow, even though each single AND operation is cheap.

---

## 8. Optimize the Solution

> 💡 **Why We Can Skip The Loop Entirely**
> 
> Why looping is wasteful: for a wide range, most of the individual AND operations only serve to turn more and more bits to 0, and this outcome can actually be predicted directly from the bit patterns of m and n alone.  
>   
> What changes: repeatedly shift both m and n one bit to the right, together, and count how many shifts happen, until m and n become equal. That equal value is the shared prefix of bits, and shifting it back left the same number of times gives the final answer.

While m is less than n, shift both m and n one bit to the right, and increase a shift counter by one. Once m equals n, shift that common value back to the left by the shift counter amount, and that is the answer.

---

## 9. Optimized Solution

Only a handful of shifts are needed, since an integer has a fixed, small number of bits, no matter how large the range between m and n actually is.

### Dry run for m equal to 5, n equal to 7

| Step | m | n | Shift Count |
|---|---|---|---|
| Start | 5 | 7 | 0 |
| Shift once | 2 | 3 | 1 |
| Shift again | 1 | 1 | 2 |
| m equals n, stop | 1 | 1 | 2 |
| Shift 1 back left twice | result is 4 |  |  |

![](../images/bitwise-and-of-numbers-range/1786174033378-656856227.png)

*Dry run, shifting right until m and n become equal*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int rangeBitwiseAnd(int m, int n) {
    int shift = 0;
    while (m < n) {
        m >>= 1;
        n >>= 1;
        shift++;                  // count how many positions we shifted right
    }
    return m << shift;            // restore the shared prefix to its original position
}

int main() {
    cout << rangeBitwiseAnd(5, 7) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    int rangeBitwiseAnd(int m, int n) {
        int shift = 0;
        while (m < n) {
            m >>= 1;
            n >>= 1;
            shift++;                 // count how many positions we shifted right
        }
        return m << shift;           // restore the shared prefix to its original position
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.rangeBitwiseAnd(5, 7));
    }
}
```

**python**

```python
def range_bitwise_and(m, n):
    shift = 0
    while m < n:
        m >>= 1
        n >>= 1
        shift += 1                # count how many positions we shifted right
    return m << shift             # restore the shared prefix to its original position


if __name__ == "__main__":
    print(range_bitwise_and(5, 7))
```

### Why This Works

Shifting both numbers right together removes the lower bits where m and n can differ, one bit at a time. The moment the two numbers become equal, every bit that could still differ between the original m and n has been removed, so what remains is exactly the shared prefix. Shifting that prefix back left restores its position, and every bit that was removed becomes 0, matching what ANDing the entire original range would produce.

> **Note**
> 
> **Time:** O(log n), since an integer has a fixed, small number of bits to shift through.  
> **Space:** O(1), only a couple of variables are used.

---

## 10. Complexity Comparison

![](../images/bitwise-and-of-numbers-range/1786174034093-259717429.png)

*Bit shifting finishes in a small fixed number of steps regardless of range size*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Loop through every number | O(n minus m) | O(1) | Correct but far too slow for a wide range. |
| Shift until equal | O(log n) | O(1) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a good introduction to reasoning about bit positions directly instead of simulating an operation across many individual values.

### Common Mistakes

- Assuming the loop based approach is fast enough, without noticing how wide the range between m and n could be.
- Forgetting to shift the final common value back to the left before returning it.
- Mixing up which of m or n should stop the shifting loop, the condition should simply be that they are no longer equal.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| m equals n | No shifting is needed at all, the answer is simply that number. |
| m equals 0 | The answer is always 0, since 0 has no bits set to begin with. |
| A very wide range, such as m equal to 1 and n equal to a very large number | The shift based approach still finishes quickly, since it only depends on the number of bits, not the size of the range. |

### Interview Tips

Mention early that the naive loop can be extremely slow for a wide range, then introduce the idea of a shared bit prefix as the key insight. Drawing out the binary of a small example, like 5 to 7, helps make the pattern visible quickly.

> **Note**
> 
> If the interviewer asks **"can you explain why any differing bit becomes zero"**, think: if a bit position is 0 for some number in the range and 1 for another, ANDing across the whole range must include that 0 at least once, forcing the result at that position to 0.

### Interview Follow-up Questions

- How would you solve the same problem using a bitwise OR instead of AND across the range?
- Can you find the common prefix using a Brian Kernighan style bit trick instead of shifting?
- How would this change if m and n could be negative numbers?

### Pattern Connections

- Number of 1 Bits and Counting Bits, which build the same comfort with reasoning about individual bit positions.
- Any bit manipulation problem that asks about a property shared across a whole range of numbers, where finding a common prefix or pattern avoids a slow full scan.

> **Note**
> 
> Brute force: O(n minus m) time, O(1) space. Optimized: O(log n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** common bit prefix, found by shifting two numbers right together until they match.
- **Core Idea:** any bit position that differs anywhere across the range must become 0, so only the shared leading bits of m and n survive in the answer.
- **Time:** O(n minus m) for the brute force, O(log n) for the optimized version.
- **Space:** O(1) for both solutions.
- **Most Important Observation:** the answer depends only on the bit patterns of m and n, never on how many numbers actually lie between them.
- **Interview Difficulty:** medium, the shift until equal trick is the key detail that separates a slow answer from a fast one.
- **One line memory trick:** shift both right until they match, then shift the match back left the same number of times.

---

# Practice in the code editor

## Problem

Given two integers left and right that represent the range [left, right], return the bitwise AND of all numbers in this range, inclusive.

The bitwise AND keeps a bit set only if that bit is set in every number of the range. Looping over every number is too slow when the range is large, since right can be close to 2^31. Observe that any bit below the highest position where left and right differ changes somewhere inside the range, so it ends up 0. The answer is the common binary prefix of left and right, followed by zeros.

Input format: a single line with two integers left and right separated by a space.

Output format: print a single integer, the bitwise AND of every number from left to right.

## Examples

**Example 1**

```
Input:  left = 5, right = 7
Output: 4
```

5 = 101, 6 = 110 and 7 = 111 in binary. Only the highest bit is set in all three, so the answer is 100 = 4.
**Example 2**

```
Input:  left = 0, right = 0
Output: 0
```

The range contains only 0.
**Example 3**

```
Input:  left = 1, right = 2147483647
Output: 0
```

Every bit position is 0 in at least one number of the range, so the AND is 0.

## Constraints

- `0 <= left <= right <= 2^31 - 1`

## Hints

<details><summary>Hint 1</summary>

Any bit that flips somewhere in the range becomes 0.

</details>

<details><summary>Hint 2</summary>

The answer is the common binary prefix of left and right.

</details>

<details><summary>Hint 3</summary>

Shift both right until they are equal, then shift back.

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
5 7
```

Expected output:

```
4
```

