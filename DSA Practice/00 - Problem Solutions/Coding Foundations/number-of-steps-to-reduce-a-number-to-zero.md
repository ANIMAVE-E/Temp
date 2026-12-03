# Number of Steps to Reduce a Number to Zero

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: bit-manipulation, math · Category: Coding Foundations

> Brute force to optimized: simulating each step versus reading the answer directly off the binary representation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/number-of-steps-to-reduce-a-number-to-zero  
Code editor: https://algorithmxlr8.io/solve-dsa/number-of-steps-to-reduce-a-number-to-zero

## 1. Problem Statement

**Problem Summary:** Given a non-negative number, count how many steps it takes to bring it down to zero, halving it when even and subtracting 1 when odd.

![](../images/number-of-steps-to-reduce-a-number-to-zero/1784751399608-573237023.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given num, repeatedly halve it if it is even or subtract 1 if it is odd, and count how many such operations it takes to reach zero. |
| Input | num, a non-negative integer. |
| Output | An integer, the total number of steps to reach 0. |
| Constraints | 0 <= num <= 10^6 in the typical version of this problem. |
| Requirements | There is no array or list to mutate in place, num is a single integer. There is no sequence of outputs whose order needs to stay stable, the answer is a single count. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A step by step simulation that secretly counts two properties of the number's binary representation: bit length and popcount. |
| Difficulty | Beginner |
| Tags | Bit Manipulation, Math |
| Interview Focus | Recognizing that divide steps correspond to bit length and subtract steps correspond to popcount, then knowing built-in hardware popcount functions exist as a further constant-factor follow up. |

---

## 3. Understand the Problem

Given a non-negative number **num**, count how many steps it takes to bring it down to zero. On every step, if the current number is **even**, divide it by 2. If it is **odd**, subtract 1 from it.

> **Analogy: The Staircase That Halves or Drops**
> 
> Picture a staircase where every step down works one of two ways. If you are standing on an even numbered stair, a trapdoor drops you straight down to **half that height**. If you are standing on an odd numbered stair, there is no trapdoor, you simply **step down by one** onto the stair below, which is always even, so the very next move is guaranteed to be a halving drop. The question is just counting how many of these moves it takes to reach the ground floor.

![](../images/number-of-steps-to-reduce-a-number-to-zero/1784627432554-863361150.png)

*The only two moves available at any step*

---

## 4. Understand with Examples

### Example: num = 14

| Step | num before | Even or odd | Action | num after | Why |
|---|---|---|---|---|---|
| 1 | 14 | Even | Divide by 2 | 7 | Even numbers always get halved, moving one bit position to the right. |
| 2 | 7 | Odd | Subtract 1 | 6 | Odd numbers cannot be halved cleanly, so 1 is subtracted, which always makes the next number even. |
| 3 | 6 | Even | Divide by 2 | 3 | Even again, halve it. |
| 4 | 3 | Odd | Subtract 1 | 2 | Odd again, subtract 1. |
| 5 | 2 | Even | Divide by 2 | 1 | Even again, halve it. |
| 6 | 1 | Odd | Subtract 1 | 0 | The last odd number, subtracting 1 reaches zero. |

### Example: num = 8

| Step | num before | Even or odd | Action | num after | Why |
|---|---|---|---|---|---|
| 1 | 8 | Even | Divide by 2 | 4 | Powers of two stay even all the way down until they hit 1. |
| 2 | 4 | Even | Divide by 2 | 2 | Still even, halve again. |
| 3 | 2 | Even | Divide by 2 | 1 | Still even, halve again. |
| 4 | 1 | Odd | Subtract 1 | 0 | The only odd number in this whole sequence, one subtract reaches zero. |

### Example: num = 0

The number is already at zero. No operation is needed at all, so the answer is simply **0** steps. This is the edge case worth checking directly.

---

## 5. How Should We Think?

Before writing any code, it helps to reason about what these two operations actually do to the number's binary form.

> 💡 **How Should We Think?**
> 
> Observation 1: Every even number gets halved, which is exactly the same as shifting its binary representation one position to the right.  
>   
> Observation 2: Every odd number gets exactly 1 subtracted, which only ever clears its lowest bit, turning it from 1 to 0, and that always makes the result even.  
>   
> Observation 3: So the total number of divide steps is really just how many bit positions the number has, and the total number of subtract steps is really just how many of those bit positions are 1.  
>   
> Observation 4: If both of those counts can be read directly from the binary representation, there is no need to simulate the process at all.

That reasoning alone already points at the shortcut: the answer is just bit length and popcount, combined with one formula.

---

## 6. Brute Force Solution

The most direct approach is to literally simulate the process: repeatedly check whether the current number is even or odd, apply the matching operation, and count every operation performed, until the number reaches zero.

### Step by step algorithm

- Start a counter at 0.
- While num is greater than 0, check whether it is even or odd.
- If even, divide num by 2. If odd, subtract 1 from num.
- Increase the counter by 1 for that operation, and repeat.
- Return the counter once num reaches 0.

![](../images/number-of-steps-to-reduce-a-number-to-zero/1784627434705-738171765.png)

*Brute force flow: simulate one operation at a time*

**python**

```python
def number_of_steps(num):
    steps = 0                    # counts every operation performed
    while num > 0:                # keep going until we reach zero
        if num % 2 == 0:
            num //= 2              # even: halve it
        else:
            num -= 1                # odd: knock it down by one
        steps += 1                  # every operation counts as one step
    return steps


if __name__ == "__main__":
    num = 14
    print(number_of_steps(num))
```

**java**

```java
import java.util.*;

public class Main {
    int numberOfSteps(int num) {
        int steps = 0;                    // counts every operation performed
        while (num > 0) {                  // keep going until we reach zero
            if (num % 2 == 0) {
                num /= 2;                    // even: halve it
            } else {
                num -= 1;                     // odd: knock it down by one
            }
            steps++;                          // every operation counts as one step
        }
        return steps;
    }

    public static void main(String[] args) {
        int num = 14;
        Main solution = new Main();
        System.out.println(solution.numberOfSteps(num));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numberOfSteps(int num) {
    int steps = 0;                    // counts every operation performed
    while (num > 0) {                  // keep going until we reach zero
        if (num % 2 == 0) {
            num /= 2;                    // even: halve it
        } else {
            num -= 1;                     // odd: knock it down by one
        }
        steps++;                          // every operation counts as one step
    }
    return steps;
}

int main() {
    int num = 14;
    cout << numberOfSteps(num) << endl;
    return 0;
}
```

### Why the code is written this way

- The even/odd check happens first inside the loop, before any modification, since which operation applies depends entirely on num's current parity at that exact moment.
- steps is incremented exactly once per loop iteration, regardless of whether that iteration divided or subtracted, since the problem counts both kinds of operations equally.
- The loop condition checks num > 0 rather than num != 0, a small defensive habit, though for this problem's guaranteed non-negative input the two behave identically.

---

## 7. Analyze the Brute Force

This works because it directly follows the two rules given in the problem, one operation at a time, until nothing is left.

> **Time and Space Complexity**
> 
> **Time:** O(log num). Every odd step is immediately followed by an even step, since subtracting 1 from an odd number always makes it even, so the number roughly halves every one or two steps.  
> **Space:** O(1), just a counter and the number itself.

**Limitation:** even though this is already efficient, it does real arithmetic work and a branch on every single step. The final answer actually only depends on **two simple facts about num's binary representation**: how many bits it has, and how many of those bits are 1s, neither of which requires simulating the subtract-and-divide process at all.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why simulating every step works but is not necessary: each individual operation is cheap, but the total count can be read from the number's structure instead of walking through every operation.  
>   
> What the operations actually correspond to: dividing by 2 shifts the binary representation right by one bit, and subtracting 1 from an odd number clears its lowest bit.  
>   
> Can the total divide count be found without simulating: yes, it equals the number's bit length, since every bit position gets shifted through exactly once.  
>   
> Can the total subtract count be found without simulating: yes, it equals the number's popcount, since every 1-bit requires exactly one subtract to clear it.  
>   
> The core idea: read bit length and popcount directly, combine them with one formula, no simulation needed.

Every divide-by-2 step corresponds to moving one bit position to the right in num's binary form, so the total number of divide steps equals num's bit length minus one. Every odd step, a subtract, happens exactly once for every **1-bit** in that binary form, because a 1-bit is what makes a number odd at that stage.

The optimization is to read those two counts, bit length and count of 1-bits, directly from num's binary representation, and combine them with a formula instead of simulating anything.

---

## 9. Optimized Solution

Count the total number of bits in num (its bit length) and the total number of 1-bits (its popcount) in a single pass. The answer is (bit length minus 1) plus popcount, one divide for every bit position but the last, plus one subtract for every 1-bit.

### Dry run for num = 14 (binary 1110)

| temp (binary) | bitLength after | popcount after | Why |
|---|---|---|---|
| 14 (1110) | 1 | 0 | Lowest bit is 0, so this position contributes to bit length but not popcount. |
| 7 (111) | 2 | 1 | Lowest bit is now 1, popcount increases. |
| 3 (11) | 3 | 2 | Lowest bit is 1 again, popcount increases again. |
| 1 (1) | 4 | 3 | Final bit position, also a 1, popcount reaches its final value. |

Final bitLength is 4 and popcount is 3, giving (4 minus 1) plus 3 = **6**, matching the step by step simulation exactly.

![](../images/number-of-steps-to-reduce-a-number-to-zero/1784627436504-751156286.png)

*Optimized flow: read the answer off the bits directly*

**python**

```python
def number_of_steps(num):
    if num == 0:
        return 0                  # already at zero, no steps needed
    bit_length = 0                # total number of bits in num's binary form
    popcount = 0                  # count of 1-bits, each needs one extra subtract step
    temp = num
    while temp > 0:
        bit_length += 1            # one more bit position seen
        popcount += temp & 1       # check if the lowest bit is a 1
        temp >>= 1                  # move to the next bit
    return (bit_length - 1) + popcount  # one divide per bit position minus the last, plus a subtract per 1-bit


if __name__ == "__main__":
    num = 14
    print(number_of_steps(num))
```

**java**

```java
import java.util.*;

public class Main {
    int numberOfSteps(int num) {
        if (num == 0) {
            return 0;                              // already at zero, no steps needed
        }
        int bitLength = 0;                          // total number of bits in num's binary form
        int popcount = 0;                           // count of 1-bits, each needs one extra subtract step
        int temp = num;
        while (temp > 0) {
            bitLength++;                              // one more bit position seen
            popcount += temp & 1;                      // check if the lowest bit is a 1
            temp >>= 1;                                 // move to the next bit
        }
        return (bitLength - 1) + popcount;            // one divide per bit position minus the last, plus a subtract per 1-bit
    }

    public static void main(String[] args) {
        int num = 14;
        Main solution = new Main();
        System.out.println(solution.numberOfSteps(num));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numberOfSteps(int num) {
    if (num == 0) {
        return 0;                              // already at zero, no steps needed
    }
    int bitLength = 0;                          // total number of bits in num's binary form
    int popcount = 0;                           // count of 1-bits, each needs one extra subtract step
    int temp = num;
    while (temp > 0) {
        bitLength++;                              // one more bit position seen
        popcount += temp & 1;                      // check if the lowest bit is a 1
        temp >>= 1;                                 // move to the next bit
    }
    return (bitLength - 1) + popcount;            // one divide per bit position minus the last, plus a subtract per 1-bit
}

int main() {
    int num = 14;
    cout << numberOfSteps(num) << endl;
    return 0;
}
```

### Why This Works

This works because every divide-by-2 operation is mathematically identical to a right shift of the binary representation, and that shift happens exactly once per bit position, giving bit length minus 1 total shifts. Every subtract-by-1 operation clears exactly one 1-bit, and there is exactly one such operation per 1-bit in the entire number, giving popcount total subtracts. Adding these two independently derived counts together gives the exact same total the simulation would have counted one operation at a time.

| Case | What It Counts | Why |
|---|---|---|
| bit length minus 1 | Every divide-by-2 step, one per bit position except the very last | Shifting right happens once per bit position, and after bit length minus 1 shifts, only the final subtract-or-nothing check remains. |
| popcount | Every subtract-by-1 step, one per 1-bit | Each 1-bit needs exactly one subtract to turn it into a 0, since a 1-bit is what makes that intermediate value odd. |

### Code walkthrough

- The while loop shifts temp right one bit at a time purely to discover bitLength and popcount, it never touches or returns temp itself, num stays completely untouched.
- popcount += temp & 1 adds either 0 or 1 on every iteration, checking only the single lowest bit each time, which is exactly what & 1 isolates.
- The num == 0 check happens before the loop as a dedicated early return, since the main loop would otherwise just skip everything and silently return 0 anyway, but making it explicit reads clearer.

> **Time and Space Complexity**
> 
> **Time:** O(log num), one pass over the bits, the same order as the simulation but with no branching arithmetic on num itself.  
> **Space:** O(1), just two counters.

---

## 10. Further Optimization: Hardware Popcount

Both bit length and popcount can be computed with a manual loop, as shown above, or read out using **built-in functions** that most languages expose, several of which map directly to a single CPU instruction rather than a software loop.

**Intuition:** counting bits is such a common operation that modern processors include a dedicated POPCNT instruction for it. Using the language's built-in bit length and popcount functions instead of a manual loop lets the runtime take advantage of that hardware support directly.

### Dry run for num = 14

| Call | Result | Why |
|---|---|---|
| bit length of 14 | 4 | Same value the manual loop computed, now read directly from a built-in function. |
| popcount of 14 | 3 | Same value the manual loop computed, now read directly from a hardware instruction. |
| steps = (4 minus 1) plus 3 | 6 | The exact same formula as the manual version, only its two inputs changed how they were obtained. |

![](../images/number-of-steps-to-reduce-a-number-to-zero/1784627439356-516844508.png)

*Further optimization: hand the bit counting off to built-in hardware support*

**python**

```python
def number_of_steps(num):
    if num == 0:
        return 0                          # already at zero, no steps needed
    bit_length = num.bit_length()          # built-in, reads the bit length directly
    popcount = num.bit_count()             # built-in, uses the CPU's hardware popcount instruction
    return (bit_length - 1) + popcount


if __name__ == "__main__":
    num = 14
    print(number_of_steps(num))
```

**java**

```java
import java.util.*;

public class Main {
    int numberOfSteps(int num) {
        if (num == 0) {
            return 0;                                          // already at zero, no steps needed
        }
        int bitLength = 32 - Integer.numberOfLeadingZeros(num); // built-in, reads the bit length directly
        int popcount = Integer.bitCount(num);                    // built-in, uses the CPU's hardware popcount instruction
        return (bitLength - 1) + popcount;
    }

    public static void main(String[] args) {
        int num = 14;
        Main solution = new Main();
        System.out.println(solution.numberOfSteps(num));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int numberOfSteps(int num) {
    if (num == 0) {
        return 0;                                  // already at zero, no steps needed
    }
    int bitLength = 32 - __builtin_clz(num);        // built-in, reads the bit length directly
    int popcount = __builtin_popcount(num);          // built-in, uses the CPU's hardware popcount instruction
    return (bitLength - 1) + popcount;
}

int main() {
    int num = 14;
    cout << numberOfSteps(num) << endl;
    return 0;
}
```

### Code walkthrough

- The bit length built-in computes the exact same "how many bit positions does this number occupy" value the manual loop computed, just using a language or compiler built-in instead of a hand written loop.
- The popcount built-in similarly replaces the manual popcount loop, and on most modern CPUs compiles down to a single hardware POPCNT instruction.
- The formula itself, (bitLength minus 1) plus popcount, is completely unchanged from the manual version, only how the two inputs to that formula are obtained has changed.

> **Time and Space Complexity**
> 
> **Time:** O(log num) in the worst theoretical case, but effectively a small constant number of hardware instructions in practice.  
> **Space:** O(1), identical to the manual version, this is purely a constant-factor and implementation improvement.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (simulate each step) | O(log num) | O(1) | Not applicable, single integer output | Correct and already efficient; a fine starting answer, but expect a follow up about the binary representation insight. |
| Optimized (manual bit length + popcount) | O(log num) | O(1) | Not applicable, single integer output | Good default answer, shows the key insight connecting the simulation to the binary representation. |
| Further optimized (built-in hardware popcount) | O(log num) worst case, effectively constant in practice | O(1) | Not applicable, single integer output | Nice polish if the interviewer asks about performance, but purely a constant-factor and implementation detail. |

---

## 12. Key Takeaways

The core pattern here is recognizing that a step by step simulation is secretly counting **properties of a number's binary representation**: the number of divide steps is the bit length, and the number of subtract steps is the population count of 1-bits. Once that connection is made, no simulation is needed at all.

### Common Mistakes

- Forgetting the num = 0 edge case, which needs 0 steps and no computation.
- Off by one errors between bit length and the number of divide operations, remember it is bit length minus one, not bit length itself.
- Assuming a bigger number always means proportionally more steps, when what actually matters is the number of 1-bits, not the number's size alone.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| num = 0 | The trivial case, 0 steps needed and no computation at all. |
| num = 1 | The smallest positive case, exactly one subtract step since 1 is odd. |
| A power of two (like 8 or 16) | Has only a single 1-bit, so it needs only divide steps until the very last step, which is the one subtract. |

### Interview Tips

This problem rewards noticing the connection between a simulation and the underlying binary representation, rather than stopping at the first working loop. Mentioning that the final answer is just bit length and popcount, and that many languages expose hardware accelerated built-ins for both, signals a stronger grasp of what the computer is actually doing under the hood.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid simulating every step"**, think: the answer is just bit length minus 1 plus popcount.  
> If the interviewer says **"can you use built-in functions"**, think: most languages expose a hardware accelerated popcount and bit length function directly.  
> If the interviewer says **"why does every odd step get followed by an even step"**, think: subtracting 1 from an odd number always clears its lowest bit, which always makes the result even.

### Interview Follow-up Questions

- Can you explain, without code, why the total steps equal bit length minus 1 plus popcount?
- What built-in functions does your language of choice expose for bit length and popcount?
- How would the approach change if the allowed operations were different, say multiply by 2 or add 1 instead?
- Can you compute the answer for a very large number represented as a string, where it does not fit in a normal integer type?
- What is the maximum possible number of steps for a number with a fixed number of bits, and which numbers achieve it?

### Pattern Connections

- Any problem where a step by step simulation secretly counts a property of the number's binary representation, such as counting set bits, trailing zeros, or bit length directly.
- Hamming weight and hamming distance problems, which use the exact same popcount idea directly.
- Bit manipulation tricks in general, where replacing arithmetic, divide and modulo, with shifts and masks turns a simulation into a direct formula.
- Recognizing when a manual loop can be replaced by a language or hardware built-in, popcount, leading zero count, trailing zero count, for a constant factor speedup without changing the underlying complexity.

> **Complexity Summary**
> 
> All three approaches run in O(log num) time and O(1) space. The differences are entirely about how that work gets done: a branching simulation, a manual bit counting pass, or handing the counting off to built-in hardware support, each faster in practice than the last without changing the underlying complexity class.

---

## 13. Final Summary

- **Pattern:** a step by step simulation that secretly counts two properties of the number's binary representation, bit length and popcount.
- **Core Idea:** every divide-by-2 step corresponds to one bit position (bit length minus 1 total), and every subtract-by-1 step corresponds to one 1-bit (popcount total); adding them gives the answer directly.
- **Time:** O(log num) for every version shown here.
- **Space:** O(1) for every version shown here.
- **Most Important Observation:** the operations described in the problem are literally how binary shifting and bit clearing work, so the simulation and the direct formula are two descriptions of the exact same underlying process.
- **Interview Difficulty:** easy to simulate correctly, but spotting the bit length plus popcount shortcut, and knowing built-ins exist for both, is what makes an answer stand out.
- **One line memory trick:** steps equals bit length minus 1, plus popcount.

---

# Practice in the code editor

## Problem

Given an integer num, return the number of steps to reduce it to zero.

In one step, if the current number is even, you have to divide it by 2, otherwise, you have to subtract 1 from it. Keep applying steps until the number becomes 0 and count how many steps were applied.

If num is already 0, no step is needed and the answer is 0. Dividing by 2 is only allowed when the number is even, so an odd number always loses 1 first. For example, 3 becomes 2 after one step, then 1, then 0, which takes 3 steps.

Input format: A single line containing the integer num.

Output format: Print a single integer, the number of steps needed to reduce num to zero.

## Examples

**Example 1**

```
Input:  num = 14
Output: 6
```

Step 1) 14 is even; divide by 2 and obtain 7. Step 2) 7 is odd; subtract 1 and obtain 6. Step 3) 6 is even; divide by 2 and obtain 3. Step 4) 3 is odd; subtract 1 and obtain 2. Step 5) 2 is even; divide by 2 and obtain 1. Step 6) 1 is odd; subtract 1 and obtain 0.
**Example 2**

```
Input:  num = 8
Output: 4
```

Step 1) 8 is even; divide by 2 and obtain 4. Step 2) 4 is even; divide by 2 and obtain 2. Step 3) 2 is even; divide by 2 and obtain 1. Step 4) 1 is odd; subtract 1 and obtain 0.
**Example 3**

```
Input:  num = 123
Output: 12
```

123 -> 122 -> 61 -> 60 -> 30 -> 15 -> 14 -> 7 -> 6 -> 3 -> 2 -> 1 -> 0, which is 12 steps.

## Constraints

- `0 <= num <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Simulate it directly — loop while num is greater than 0, apply the even/odd rule each time, and count the iterations.

</details>

<details><summary>Hint 2</summary>

num = 0 takes zero steps — it's already at zero, so make sure your loop condition handles that correctly.

</details>

<details><summary>Hint 3</summary>

The even/odd check is just num % 2 == 0.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int num;
    cin >> num;

    // Write your solution here.
    // Print the number of steps to reduce num to zero.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int num = sc.nextInt();

        // Write your solution here.
        // Print the number of steps to reduce num to zero.
    }
}

```

**python**

```python
def main():
    num = int(input())

    # Write your solution here.
    # Print the number of steps to reduce num to zero.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const num = parseInt(data[0]);

// Write your solution here.
// Print the number of steps to reduce num to zero.

```

## Sample test cases

**Test 1**

Input:

```
14
```

Expected output:

```
6
```
**Test 2**

Input:

```
8
```

Expected output:

```
4
```
**Test 3**

Input:

```
123
```

Expected output:

```
12
```

