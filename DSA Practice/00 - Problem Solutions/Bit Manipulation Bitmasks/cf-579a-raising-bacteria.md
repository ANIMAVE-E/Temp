# Raising Bacteria

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: bitmasks · Category: Bit Manipulation Bitmasks

> Find the minimum bacteria needed to reach a target count, where bacteria added at different times double independently, using the count of set bits in binary.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-579a-raising-bacteria  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-579a-raising-bacteria

## Problem Statement

You want to raise bacteria in a box, which starts empty. Each morning, you may add any number of bacteria into the box, including zero. Each night, every bacterium currently in the box splits into two. You want the box to contain exactly x bacteria at some moment. Find the minimum total number of bacteria you need to add across every morning to make this happen.

![Every bacterium added on a given morning doubles every following night, contributing its own growing share to the final total.](../images/cf-579a-raising-bacteria/1786229676540-934063161.png)

*Every bacterium added on a given morning doubles every following night, contributing its own growing share to the final total.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum total bacteria added, across any number of mornings, so the box eventually holds exactly x bacteria. |
| Input | A single integer x. |
| Output | The minimum number of bacteria that must be added in total. |
| Constraints | x is between 1 and 1000000000. |
| Requirements | Any number of bacteria, including zero, may be added on any given morning. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Binary representation via set bit counting. |
| Difficulty | Beginner |
| Tags | Bitmasks |
| Interview Focus | Recognizing that bacteria added on different mornings double independently, meaning every added bacterium eventually represents some power of two, and x is simply their sum. |

---

## Understand the Problem

Every single bacterium added on some particular morning doubles every night after that, so by the time we check the box, that one bacterium has grown into some power of two, depending on how many nights have passed since it was added. This means the final count of bacteria in the box is always a sum of powers of two, one term for every batch of bacteria added at a distinct time, scaled by how many bacteria were in that batch.

> **A Simple Way to Picture This**
> 
> Picture dropping a single coin into a magical jar on some morning, and every night the jar doubles every coin inside it. A coin dropped in early has many nights to double and becomes a large pile, while a coin dropped in later stays small. The final total in the jar is just the sum of these piles, and cleverly choosing which mornings to drop coins in lets you build up to any target total using the fewest coins possible.

---

## Understand with Examples

### Example: x = 5

Adding one bacterium on the first morning, by the third morning it has doubled twice, growing to 4. Adding one more bacterium on the third morning gives a total of 5. Two bacteria were added in total, matching the expected answer, and this corresponds exactly to 5 being written in binary as 101, with two 1 bits, one for the group that doubled to 4, and one for the group that stayed at 1.

![Five bacteria split into a group of four, from doubling twice, and a group of one, added at the very end.](../images/cf-579a-raising-bacteria/1786229679847-481453018.png)

*Five bacteria split into a group of four, from doubling twice, and a group of one, added at the very end.*

### Example: x = 8

Adding a single bacterium on the first morning, and letting it double three times, reaches exactly 8 with only one bacterium ever added. This matches 8 being written in binary as 1000, with a single 1 bit.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: any bacterium added on a given morning becomes some power of two by the time it is checked, depending purely on how many nights of doubling have passed since it was added.  
>   
> Observation 2: the final total in the box is therefore always expressible as a sum of powers of two, each power appearing at most once if we choose to add exactly one bacterium per distinct timing group.  
>   
> Observation 3: writing x in binary directly reveals exactly which powers of two sum to x, since binary representation is itself defined as a unique sum of distinct powers of two.  
>   
> Observation 4: since adding one bacterium per required power of two is always sufficient, and fewer bacteria could never sum to the required powers, the minimum number of bacteria needed exactly equals the number of 1 bits in the binary representation of x.

![Each 1 bit in the binary representation of x corresponds to exactly one bacterium that needs to be added.](../images/cf-579a-raising-bacteria/1786229681892-480560470.png)

*Each 1 bit in the binary representation of x corresponds to exactly one bacterium that needs to be added.*

This turns the whole problem into simply counting how many 1 bits appear in the binary representation of x, since each one represents a single bacterium added at the right moment to grow into that specific power of two.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible way of splitting x into a sum of powers of two, tracking the smallest number of terms needed.

### Step by step algorithm

- Start with the target value x and a count of zero terms used so far.
- Repeatedly find the largest power of two not exceeding the remaining value, subtract it, and increase the count by one.
- Continue until the remaining value reaches zero.
- Report the total count of powers of two used as the answer.

![Repeatedly subtracting the largest possible power of two eventually breaks x down into its minimal set of parts.](../images/cf-579a-raising-bacteria/1786229684367-897897472.png)

*Repeatedly subtracting the largest possible power of two eventually breaks x down into its minimal set of parts.*

**python**

```python
def brute_force(x):
    count = 0
    remaining = x
    while remaining > 0:
        power = 1
        while power * 2 <= remaining:
            power *= 2
        remaining -= power
        count += 1
    return count
```

**java**

```java
static int bruteForce(int x) {
    int count = 0;
    int remaining = x;
    while (remaining > 0) {
        int power = 1;
        while (power * 2 <= remaining) power *= 2;
        remaining -= power;
        count++;
    }
    return count;
}
```

**cpp**

```cpp
int bruteForce(int x) {
    int count = 0;
    int remaining = x;
    while (remaining > 0) {
        int power = 1;
        while (power * 2 <= remaining) power *= 2;
        remaining -= power;
        count++;
    }
    return count;
}
```

### Why the code is written this way

- The largest possible power of two is always subtracted first, which is exactly the greedy choice that matches picking out binary digits from the most significant bit downward.
- The loop continues until nothing remains, guaranteeing every part of x has been accounted for.
- Each subtraction corresponds to exactly one bacterium added at the appropriate time.

---

## Analyze the Brute Force

This method is correct, since repeatedly removing the largest power of two is exactly equivalent to reading off the binary digits of x one at a time. It also happens to already be quite fast, since the number of powers of two involved is bounded by the number of bits in x, which is small even for the largest allowed values.

> **Time and Space Complexity**
> 
> Time: O(log x), since at most about 30 powers of two are ever subtracted for the given constraints.  
> Space: O(1) extra.

Although this approach is already efficient, repeatedly searching for the largest power of two each time is unnecessary work, since the same information is available directly and instantly through standard binary representation.

---

## Optimize the Solution

Convert x directly to its binary representation and count how many of its digits are 1, without any repeated searching for powers of two.

- Take the integer x as given.
- Convert it to binary, or repeatedly check its lowest bit while shifting right, to examine every bit.
- Count how many of these bits are set to 1.
- Report this count as the final answer.

---

## Optimized Solution

### Dry run for x = 5

Writing 5 in binary gives 101, which has a 1 bit in the ones place and a 1 bit in the fours place, with a 0 bit in the twos place. Counting the 1 bits gives exactly 2, matching the expected answer directly, without ever needing to search for or subtract any powers of two explicitly.

### Why This Works

Binary representation is defined precisely as expressing a number as a sum of distinct powers of two, with each bit position indicating whether that particular power is included. Since every bacterium added at a distinct time contributes exactly one power of two to the final total, and no fewer bacteria could ever produce the exact same sum of distinct powers, counting the 1 bits directly gives the true minimum number of bacteria needed.

![Counting the 1 bits in the binary representation of x directly gives the minimum number of bacteria needed.](../images/cf-579a-raising-bacteria/1786229686231-693505811.png)

*Counting the 1 bits in the binary representation of x directly gives the minimum number of bacteria needed.*

### Code walkthrough

**python**

```python
def solve(x):
    return bin(x).count("1")
```

**java**

```java
static int solve(int x) {
    return Integer.bitCount(x);
}
```

**cpp**

```cpp
int solve(int x) {
    return __builtin_popcount(x);
}
```

---

## Further Optimization (If Possible)

Counting set bits directly, whether through a built in function or a simple loop over the bits of x, already takes time proportional only to the number of bits in x, which is a small constant for the given constraints. This is already the fastest possible approach.

> **Why There Is Only One Real Rule Here**
> 
> Binary representation already encodes the answer directly. There is no further computation needed beyond counting the 1 bits.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (repeatedly subtract the largest power of two) | O(log x) | O(1) extra | Correct and already fast, but does unnecessary repeated searching. |
| Optimized (count set bits directly) | O(log x) | O(1) extra | The expected answer, using a direct bit count instead of repeated searching. |

---

## Key Takeaways

The core idea is that bacteria added at different times independently grow into distinct powers of two, so the minimum number of bacteria needed to reach a target total exactly equals the number of 1 bits in that target's binary representation.

### Common Mistakes

- Assuming a linear or additive relationship between x and the answer, instead of recognizing the doubling process maps directly to binary representation.
- Manually searching for powers of two instead of using a direct bit counting method.
- Forgetting that adding zero bacteria on a given morning is allowed, which is essential for skipping unnecessary time steps.
- Confusing the number of mornings needed with the number of bacteria needed, which are not necessarily the same thing.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| x equals 1 | Only a single bacterium needs to be added, giving an answer of 1. |
| x is already a power of two | Only a single bacterium needs to be added, timed to double the right number of times. |
| x has every bit set within its range | The answer equals the total number of bits used, the maximum possible for that size. |
| Very large x, near the upper constraint | The bit counting approach handles this instantly, regardless of magnitude. |

### Interview Tips

This problem is a clean introduction to recognizing when a real world doubling process maps directly onto binary representation. Explaining why bacteria added at different times can never combine to represent the same power of two more efficiently than one bacterium per bit shows a solid grasp of why binary representation gives the true minimum, not just a convenient shortcut.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if bacteria could triple instead of double each night, think about how the same idea would extend to representing x in base 3 instead of base 2.  
>   
> If they say can you also determine which specific mornings to add bacteria on, think about mapping each set bit's position directly to how many nights before the final check that addition should happen.  
>   
> If they say what if you needed the box to pass through several specific target counts along the way, think about how the additions for each target would need to build on each other.

### Interview Follow up Questions

- How would this change if bacteria tripled each night instead of doubling?
- Can you determine the specific mornings on which bacteria should be added to achieve the minimum count?
- What if you needed the box to reach several different target counts at different times, not just once?
- How would you solve this if bacteria could also be removed on certain mornings?

### Pattern Connections

- Binary representation problems, where a real world process maps directly onto the structure of a number's bits.
- Set bit counting problems, a fundamental bitmask operation reused throughout many other problems.
- Greedy powers of two problems, where always taking the largest available power first matches reading off binary digits.

> **Complexity Summary**
> 
> The optimized method runs in O(log x) time and O(1) extra space, dominated by counting the bits of x.

---

## Final Summary

- Pattern: binary representation via set bit counting.
- Core Idea: bacteria added at distinct times independently grow into distinct powers of two, so the minimum count needed equals the number of 1 bits in x's binary representation.
- Time: O(log x) for both the brute force and optimized methods.
- Space: O(1) extra for both methods.
- Most Important Observation: binary representation is itself defined as a sum of distinct powers of two, exactly matching the structure of this doubling process.
- Interview Difficulty: easy, a clean first example of connecting a real process to binary representation.
- One line memory trick: count the 1 bits in x, and that count is the answer.

---

# Practice in the code editor

## Problem

You are a lover of bacteria. You want to raise some bacteria in a box.

Initially, the box is empty. Each morning, you can put any number of bacteria into the box. And each night, every bacterium in the box will split into two bacteria. You hope to see exactly x bacteria in the box at some moment.

What is the minimum number of bacteria you need to put into the box across all of those days?

Notes:
- You may add bacteria on as many mornings as you like, and you may also add none on some mornings.
- The moment at which the box must hold exactly x bacteria can be any time, for example right after adding bacteria on some morning.
- Only the bacteria you put in yourself are counted, not the ones created by splitting.

Input format:
The only line contains a single integer x.

Output format:
Print a single integer, the minimum total number of bacteria you need to put into the box.

## Examples

**Example 1**

```
Input:  x = 5
Output: 2
```

Put 1 bacterium into the box on the first morning. After two nights there are 4 bacteria. On the third morning add 1 more, so the box holds exactly 5. In total 2 bacteria were added.
**Example 2**

```
Input:  x = 8
Output: 1
```

Put 1 bacterium into the box on the first morning. After three nights it has become 1 -> 2 -> 4 -> 8 bacteria, so adding just 1 is enough.

## Constraints

- `1 <= x <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Every bacterium added at a distinct time independently grows into some power of two.

</details>

<details><summary>Hint 2</summary>

The final total is always a sum of distinct powers of two, exactly matching binary representation.

</details>

<details><summary>Hint 3</summary>

The minimum number of bacteria needed equals the number of 1 bits in the binary representation of x.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int x;
    cin >> x;

    // Write your solution here.
    // Count the number of set bits in x.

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

        // Write your solution here.
        // Count the number of set bits in x.
    }
}

```

**python**

```python
def main():
    x = int(input())

    # Write your solution here.
    # Count the number of set bits in x.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const x = parseInt(require('fs').readFileSync(0, 'utf-8').trim());

// Write your solution here.
// Count the number of set bits in x.

```

## Sample test cases

**Test 1**

Input:

```
5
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
1
```

