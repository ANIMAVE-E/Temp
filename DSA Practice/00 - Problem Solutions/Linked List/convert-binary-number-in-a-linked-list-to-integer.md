# Convert Binary Number in a Linked List to Integer

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: building and parsing an intermediate string versus the direct shift-and-add technique.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/convert-binary-number-in-a-linked-list-to-integer  
Code editor: https://algorithmxlr8.io/solve-dsa/convert-binary-number-in-a-linked-list-to-integer

## 1. Problem Statement

Given the head of a singly linked list, where every node's value is either 0 or 1, and the nodes represent a binary number read MOST-SIGNIFICANT-BIT FIRST, return the decimal value of this number.

![](../images/convert-binary-number-in-a-linked-list-to-integer/1785018463897-905666150.png)

*Each new bit shifts everything read so far left by one position, then gets added in*

| Aspect | Detail |
|---|---|
| Input | The head of a linked list where every node's value is 0 or 1, representing a binary number MSB first |
| Output | The decimal (base-10) integer value of that binary number |
| Goal | Compute this in a single pass, without building an intermediate string to parse |
| Constraints | The number of nodes is in the range [1, 30]; Node.val is 0 or 1 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Reading a binary number one bit at a time, most-significant bit first | The classic "shift and add" technique used for building up a number digit by digit in any base |
| Each new bit read effectively needs to move everything already read one position to the left | Multiplying the running result by the base (2, for binary) before adding the new bit achieves exactly this shift |

---

## 3. Understand the Problem

Given a linked list of 0/1 values representing a binary number (read from the most significant bit to the least significant bit), compute its decimal value.

> **Analogy: Reading Digits Aloud and Building a Number As You Go**
> 
> Like reading the digits of a number aloud one at a time from left to right, and mentally keeping a running total: each time a new digit is heard, the running total so far is multiplied by 10 (shifting every digit heard so far one place to the left) before the new digit is added in. Binary numbers work exactly the same way, just multiplying by 2 (the base) instead of 10 at each step.

![](../images/convert-binary-number-in-a-linked-list-to-integer/1785018465872-68055889.png)

*This is the same digit-by-digit number-building trick used for any positional numeral system*

---

## 4. Understand with Examples

### Example: head = [1,0,1]

| Step | Result | Why |
|---|---|---|
| Reading bits in order: 1, then 0, then 1, building up the running value: 1, then 1*2+0=2, then 2*2+1=5 | Running value: 1, 2, 5 | Each step correctly shifts the previous bits left and adds the new one |
| Answer | 5 | The binary number 101 equals 5 in decimal |

### Example: head = [0]

| Step | Result | Why |
|---|---|---|
| A single bit, 0, with no shifting needed | Running value: 0 | The binary number 0 equals 0 in decimal |
| Answer | 0 | A single 0 bit represents the value zero |

---

## 5. How Should We Think?

Before collecting every bit into a string and parsing it as a binary number afterward, notice that the running decimal value can be built up directly, one bit at a time, using simple arithmetic.

> 💡 **Building the Intuition**
> 
> Observation 1: In any positional numeral system (decimal, binary, etc.), reading digits from most-significant to least-significant means each new digit represents one position further to the RIGHT than everything read before it.  
>   
> Observation 2: Multiplying the running total by the base (2 for binary) before adding the new digit correctly shifts every previously-read digit one position to the left, making room for the new digit in the rightmost (least significant, so far) position.  
>   
> Observation 3: Repeating "multiply by base, then add the new digit" for every digit in sequence, from most to least significant, correctly reconstructs the full decimal value by the time the last digit is processed.  
>   
> Observation 4: This requires no intermediate string representation at all; the running numeric value itself is updated directly at each step.  
>   
> Recognizing this as the standard "shift and add" technique for building up a number digit by digit, applicable to any base, avoids ever needing to construct and then parse a string.

This is the classic shift-and-add technique for parsing a positional number representation directly into its value, one digit (or bit) at a time.

---

## 6. Brute Force Solution

Collect every bit into a string as the list is walked, then parse the completed binary string into its decimal value at the end.

### Step by step algorithm

- Walk through the list, appending each node's bit value to a string.
- Parse the completed binary string directly into its decimal integer value.

**python**

```python
def get_decimal_value(head):
    bits = []
    node = head
    while node:
        bits.append(str(node.val))                                        # collect every bit into a string, most-significant first
        node = node.next
    return int("".join(bits), 2)                                          # parse the completed binary string directly


if __name__ == "__main__":
    head = ListNode(1, ListNode(0, ListNode(1)))
    print(get_decimal_value(head))
```

**java**

```java
import java.util.*;

public class Main {
    int getDecimalValue(ListNode head) {
        StringBuilder bits = new StringBuilder();
        for (ListNode node = head; node != null; node = node.next) bits.append(node.val);   // collect every bit into a string, most-significant first
        return Integer.parseInt(bits.toString(), 2);                                          // parse the completed binary string directly
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(0, new ListNode(1)));
        System.out.println(solution.getDecimalValue(head));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int getDecimalValue(ListNode* head) {
    string bits;
    for (ListNode* node = head; node; node = node->next) bits += to_string(node->val);      // collect every bit into a string, most-significant first
    return stoi(bits, nullptr, 2);                                                             // parse the completed binary string directly
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(0, new ListNode(1)));
    cout << getDecimalValue(head) << endl;
    return 0;
}
```

### Why the code is written this way

- Bits are collected in list order, matching the required most-significant-bit-first reading order.
- The completed string is only parsed once, after the full list has been walked.
- Built-in base-2 parsing (e.g., int(..., 2) or parseInt(..., 2)) handles the actual conversion.

---

## 7. Analyze the Brute Force

Every bit is collected in the correct order and the completed string is parsed correctly, so the result is always accurate.

> **Time and Space Complexity**
> 
> **Time:** O(n), one pass to collect bits plus the cost of parsing the resulting string.  
> **Space:** O(n), for the intermediate string representation.

**Limitation:** building an intermediate string representation, only to immediately parse it back into a number, does unnecessary extra work when the numeric value can instead be built up directly, one bit at a time, using simple arithmetic.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force builds and then parses an intermediate string. Instead, maintain a running numeric result directly. At each node, update result to (result * 2) + node.val, which correctly shifts everything read so far left by one bit position and adds the new bit in. By the time the last node is processed, result holds the exact decimal value.

Initialize result to 0. For each node from head to the end, update result = result * 2 + node.val. Return result once the list is fully traversed.

---

## 9. Optimized Solution

Build the decimal value directly, one bit at a time, using the shift-and-add technique.

### Dry run for head = [1,0,1]

| node.val | result = result * 2 + node.val | Result after |
|---|---|---|
| 1 | 0 * 2 + 1 | 1 |
| 0 | 1 * 2 + 0 | 2 |
| 1 | 2 * 2 + 1 | 5 |

> **Final answer**
> 
> The running result after processing every bit is 5, matching the expected decimal value of binary 101.

**python**

```python
def get_decimal_value(head):
    result = 0
    node = head
    while node:
        result = result * 2 + node.val                                     # shift everything read so far left by 1, then add the new bit
        node = node.next
    return result


if __name__ == "__main__":
    head = ListNode(1, ListNode(0, ListNode(1)))
    print(get_decimal_value(head))
```

**java**

```java
import java.util.*;

public class Main {
    int getDecimalValue(ListNode head) {
        int result = 0;
        for (ListNode node = head; node != null; node = node.next) {
            result = result * 2 + node.val;                                        // shift everything read so far left by 1, then add the new bit
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        ListNode head = new ListNode(1, new ListNode(0, new ListNode(1)));
        System.out.println(solution.getDecimalValue(head));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int getDecimalValue(ListNode* head) {
    int result = 0;
    for (ListNode* node = head; node; node = node->next) {
        result = result * 2 + node->val;                                         // shift everything read so far left by 1, then add the new bit
    }
    return result;
}

int main() {
    ListNode* head = new ListNode(1, new ListNode(0, new ListNode(1)));
    cout << getDecimalValue(head) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass through the list.  
> **Space:** O(1) extra, using only the single running result variable.

### Why This Works

Every time result is multiplied by 2, every bit already incorporated into it effectively shifts one binary position to the left (since multiplying by the base is exactly how position-shifting works in any positional numeral system), freeing up the lowest bit position for the newly read bit to be added into via the + node.val. Repeating this for every bit, from most to least significant, correctly reconstructs the full binary value's decimal equivalent by the end.

| Case | What happens |
|---|---|
| Every node processed | result = result * 2 + node.val, shifting previous bits left and adding the new one |

### Code walkthrough

- result starts at 0, correctly representing "nothing read yet".
- The single line result = result * 2 + node.val performs both the shift and the addition in one step.
- No string construction or parsing is needed anywhere in this version.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (build a string, then parse it) | O(n) | O(n) | Constructs an intermediate string representation before parsing it back into a number |
| Optimized (shift-and-add directly) | O(n) | O(1) extra | Builds the numeric value directly, with no intermediate representation at all |

---

## 11. Key Takeaways

The shift-and-add technique (multiply by the base, then add the new digit) is the fundamental way any positional numeral system's digits combine into a single value, applicable identically whether reading decimal digits, binary bits, or digits in any other base.

### Common mistakes

- Building and parsing an intermediate string, missing the opportunity to compute the value directly with simple arithmetic.
- Multiplying by the wrong base (e.g., 10 instead of 2), which would be correct for decimal digits but not for binary bits.
- Processing the bits in the wrong order (least significant first), which would require reversing the list or using recursion instead of this straightforward left-to-right accumulation.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| The list has only 1 node | The result is simply that single bit's value (0 or 1) |
| The list starts with one or more leading zero bits | The shift-and-add technique naturally handles this correctly, since multiplying 0 by 2 and adding subsequent bits still produces the correct final value |
| The list represents the maximum possible value (all 1s, up to 30 bits) | The technique scales correctly, as long as the result variable's type can hold values up to 2^30 - 1 |

### Interview tips

- Name the "shift and add" technique explicitly and note that it generalizes to any base, since this framing shows understanding of the underlying number-system principle rather than just memorizing a binary-specific trick.

> **If The Interviewer Says This, Think This**
> 
> "Convert a sequence of digits (in some base), read most-significant-first, into its numeric value" points toward the shift-and-add technique: multiply the running result by the base, then add each new digit.

### Interview Follow-up Questions

- How would this generalize to a different base (e.g., ternary, or hexadecimal)? Simply replace the multiplier of 2 with the appropriate base, and ensure each node's value is validated to be within that base's valid digit range.
- How would you convert the OTHER direction, from a decimal integer back into a linked list of bits? Repeatedly take the number modulo 2 (to get the least significant bit) and integer-divide by 2, prepending each bit to a growing list, since this naturally produces bits least-significant-first.
- What if the bits were given least-significant-first instead of most-significant-first? The shift-and-add technique wouldn't directly apply in the same order; instead, track a running power-of-2 multiplier and add (bit * multiplier), doubling the multiplier after each step.

### Pattern Connections

- The classic shift-and-add technique for positional number parsing, a broadly applicable arithmetic idea reused whenever digits (in any base) need to be combined into a single value.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space.  
> Optimized (shift-and-add): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Shift-and-add, the standard technique for parsing positional number representations directly into their value
- **Core Idea:** Multiplying the running result by the base before adding each new digit correctly shifts everything read so far and makes room for the new digit
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** This shift-and-add technique is the fundamental mechanism behind parsing ANY positional numeral system, not just binary
- **Interview Difficulty:** Easy
- **One-line memory trick:** result = result * 2 + node.val, for every node

---

# Practice in the code editor

## Problem

Given head which is a reference node to a singly-linked list. The value of each node in the linked list is either 0 or 1. The linked list holds the binary representation of a number.

Return the decimal value of the number in the linked list.

The most significant bit is at the head of the linked list, so the list 1 -> 0 -> 1 is the binary number 101.

Notes:
- The list is never empty and has at most 30 nodes, so the value fits in a 32 bit integer.
- Leading zeros are allowed and do not change the value.

Input format: the first line contains n, the number of nodes. The second line contains the n node values (each 0 or 1) from head to tail, separated by spaces.

Output format: print a single integer, the decimal value of the binary number.

## Examples

**Example 1**

```
Input:  head = [1,0,1]
Output: 5
```

(101) in base 2 = (5) in base 10, because 1 * 4 + 0 * 2 + 1 * 1 = 5.
**Example 2**

```
Input:  head = [0]
Output: 0
```

The single bit 0 has the decimal value 0.

## Constraints

- `The Linked List is not empty.`
- `Number of nodes will not exceed 30.`
- `Each node's value is either 0 or 1.`

## Hints

<details><summary>Hint 1</summary>

This is the classic shift-and-add technique for parsing a positional number representation.

</details>

<details><summary>Hint 2</summary>

Multiplying the running result by 2 shifts every bit already read one position to the left.

</details>

<details><summary>Hint 3</summary>

Add the new bit in after each shift: result = result * 2 + node.val, for every node from most to least significant.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> bits(n);
    for (int i = 0; i < n; i++) cin >> bits[i];

    // Write your solution here.
    // Build the linked list from bits (most significant bit first) and
    // print its decimal value.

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
        int[] bits = new int[n];
        for (int i = 0; i < n; i++) bits[i] = sc.nextInt();

        // Write your solution here.
        // Build the linked list from bits (most significant bit first) and
        // print its decimal value.
    }
}

```

**python**

```python
def main():
    n = int(input())
    bits = list(map(int, input().split()))

    # Write your solution here.
    # Build the linked list from bits (most significant bit first) and
    # print its decimal value.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const bits = data[1].split(' ').map(Number);

// Write your solution here.
// Build the linked list from bits (most significant bit first) and
// print its decimal value.

```

## Sample test cases

**Test 1**

Input:

```
3
1 0 1
```

Expected output:

```
5
```
**Test 2**

Input:

```
1
0
```

Expected output:

```
0
```

