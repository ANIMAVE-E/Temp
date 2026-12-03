# Reverse Bits

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: bit-manipulation · Category: Bit Manipulation

> Brute force to optimized: string reversal versus direct bitwise shifting versus a byte wise lookup table.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/reverse-bits  
Code editor: https://algorithmxlr8.io/solve-dsa/reverse-bits

## 1. Problem Statement

**Problem Summary:** Given a 32 bit unsigned integer, reverse the order of its bits and return the resulting integer.

![](../images/reverse-bits/1784815090640-89046687.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the integer formed by mirroring the bit order of a given 32 bit unsigned integer end to end. |
| Input | n, a 32 bit unsigned integer. |
| Output | A single 32 bit unsigned integer, the bit reversed result. |
| Constraints | The input is always exactly 32 bits. |
| Requirements | No in-place mutation applies since a single integer is transformed into another single integer, and there is no ordering of multiple elements to preserve. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bit by bit extraction and reinsertion, further optimized with a precomputed byte wise lookup table. |
| Difficulty | Beginner |
| Tags | Bit Manipulation |
| Interview Focus | Recognizing the classic time-space trade off: precomputing a small lookup table for a bounded domain (all 256 byte values) to replace repeated per bit work. |

---

## 3. Understand the Problem

Given a 32 bit unsigned integer, reverse the order of its bits and return the resulting integer.

> **Analogy: Reading a Row of Lights Backward**
> 
> Like reading a row of 32 on-off lights from right to left instead of left to right, producing a mirror image of the original pattern.

![](../images/reverse-bits/1784710638424-502610840.png)

*The bits of the number are mirrored end to end*

---

## 4. Understand with Examples

### Example: n = 00000010100101000001111010011100 (binary)

| Step | Result | Why |
|---|---|---|
| Reading the 32 bits from right to left instead of left to right | 00111001011110000010100101000000 | mirroring the bit string end to end swaps the position of every bit with its mirror partner |
| As a decimal integer | 964176192 | the mirrored binary string interpreted as an unsigned 32 bit value |

### Example: n = 00000000000000000000000000000001 (binary, decimal 1)

| Step | Result | Why |
|---|---|---|
| A single 1 at the very last position moves to the very first position when mirrored | 10000000000000000000000000000000 | mirroring swaps position 31 (the lowest bit) with position 0 (the highest bit) |
| As a decimal integer | 2147483648 | a single 1 at the highest bit position of an unsigned 32 bit integer |

### Edge case: n = 0

A value of all zero bits mirrors to itself, since there is nothing to rearrange, giving **0**.

---

## 5. How Should We Think?

It helps to ask whether converting to a string is really necessary just to reverse an ordering, or whether the same mirroring can happen directly on the bits themselves.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force converts n to a string, reverses the string using a general purpose string reversal, and parses it back, paying string conversion overhead on both ends for something that is fundamentally just bit reordering.  
>   
> Observation 2: A bit reversal can be built directly, one bit at a time, since extracting the lowest bit of n and shifting it into the result from the other end mirrors the position exactly as a full string reversal would, without ever leaving integer arithmetic.  
>   
> Observation 3: If this same reversal needs to be repeated many times (for example across many calls), doing 32 individual bit operations every single time is itself repeated work; splitting the 32 bits into 4 independent 8 bit bytes and precomputing the reversed form of all 256 possible bytes ONCE turns every future call into just 4 table lookups and a reassembly.  
>   
> Observation 4: Tracing an 8 bit value n = 00000011 confirms the direct bitwise approach, extracting its two lowest 1 bits and shifting them into the result produces 11000000 after only 2 meaningful steps, with the remaining 6 steps contributing nothing since the rest of n is already 0.

Recognizing that bit reversal can be done with pure shifting instead of string conversion, and that a bounded domain like a single byte is small enough to fully precompute, is what carries this problem from a string trick to a genuine O(1) technique.

---

## 6. Brute Force Solution

Convert the number to its 32 character binary string representation, reverse that string directly, then parse the reversed string back into an integer.

### Step by step algorithm

- Convert n to a 32 character binary string, padding with leading zeros as needed.
- Reverse that string.
- Parse the reversed string back into an integer.

**python**

```python
def reverse_bits(n):
    binary_string = format(n, '032b')                          # convert to a 32 character binary string
    reversed_string = binary_string[::-1]
    return int(reversed_string, 2)                                # parse the reversed string back into an integer


if __name__ == "__main__":
    n = 3
    print(reverse_bits(n))
```

**java**

```java
import java.util.*;

public class Main {
    int reverseBits(int n) {
        String binaryString = String.format("%32s", Integer.toBinaryString(n)).replace(' ', '0'); // pad to 32 characters
        String reversedString = new StringBuilder(binaryString).reverse().toString();
        return (int) Long.parseLong(reversedString, 2);                // parse the reversed string back into an integer
    }

    public static void main(String[] args) {
        int n = 3;
        Main solution = new Main();
        System.out.println(solution.reverseBits(n));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

uint32_t reverseBits(uint32_t n) {
    string binaryString;
    for (int i = 31; i >= 0; i--) binaryString += ((n >> i) & 1) ? '1' : '0';  // build the 32 character binary string
    reverse(binaryString.begin(), binaryString.end());
    uint32_t result = 0;
    for (char ch : binaryString) result = (result << 1) | (ch - '0');           // parse the reversed string back
    return result;
}

int main() {
    uint32_t n = 3;
    cout << reverseBits(n) << endl;
    return 0;
}
```

### Why the code is written this way

- The binary string is explicitly padded to exactly 32 characters, since a naive conversion would drop leading zeros and silently produce a shorter, wrongly aligned string.
- A general purpose string reversal is used since, at this stage, the problem is being treated as a string manipulation task rather than a bitwise one.

---

## 7. Analyze the Brute Force

Reversing the string representation of the bits and parsing it back correctly produces the bit reversed integer.

> **Time and Space Complexity**
> 
> **Time:** O(32), for building, reversing, and reparsing the string.  
> **Space:** O(32), for the string representations.

**Limitation:** converting to and from a string representation adds overhead that pure bitwise operations can avoid entirely.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it pays for a full string conversion and a full string reversal just to reorder 32 bits, when bitwise operations can reorder them directly.  
>   
> What direct bit extraction fixes: pulling the lowest bit of n and shifting it into the result 32 times reproduces the exact same mirrored ordering, without ever building a string.  
>   
> What remains wasteful if this repeats often: even the pure bitwise version still does 32 individual operations every single call, none of which are reused across calls.  
>   
> The core idea for this stage: replace string conversion with 32 direct shift-and-mask operations, keeping the door open for an even faster approach if the operation repeats often.

Build the reversed integer directly using bitwise operations. Repeat 32 times: extract the lowest bit of n, shift the result left by one to make room, OR in the extracted bit, and shift n right by one to expose its next bit. After 32 iterations, the result holds every bit of n in mirrored order.

---

## 9. Optimized Solution

Extract each bit of n from the lowest position and shift it directly into the result, one bit at a time (shown here on an 8 bit example for clarity).

### Dry run for an 8 bit value n = 00000011 (decimal 3)

| Step | Extracted bit | Result so far |
|---|---|---|
| 1 | 1 (lowest bit of n) | 00000001 |
| 2 | 1 (next lowest bit) | 00000011 |
| 3 through 8 | 0 (every remaining bit) | 11000000, unchanged after this since all remaining bits are 0 |

![](../images/reverse-bits/1784710640327-826657849.png)

*Optimized: extract the lowest bit and shift it into the result, 32 times over*

**python**

```python
def reverse_bits(n):
    result = 0
    for _ in range(32):
        result = (result << 1) | (n & 1)                         # shift the result left, bring in the lowest bit of n
        n >>= 1
    return result


if __name__ == "__main__":
    n = 3
    print(reverse_bits(n))
```

**java**

```java
import java.util.*;

public class Main {
    public int reverseBits(int n) {
        int result = 0;
        for (int i = 0; i < 32; i++) {
            result = (result << 1) | (n & 1);                            // shift the result left, bring in the lowest bit
            n >>>= 1;
        }
        return result;
    }

    public static void main(String[] args) {
        int n = 3;
        Main solution = new Main();
        System.out.println(solution.reverseBits(n));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

uint32_t reverseBits(uint32_t n) {
    uint32_t result = 0;
    for (int i = 0; i < 32; i++) {
        result = (result << 1) | (n & 1);                              // shift the result left, bring in the lowest bit
        n >>= 1;
    }
    return result;
}

int main() {
    uint32_t n = 3;
    cout << reverseBits(n) << endl;
    return 0;
}
```

### Why This Works

Each of the 32 iterations moves the current lowest bit of n into what becomes, after all shifts complete, the mirrored position on the opposite end of the result, so after exactly 32 iterations every bit has been relocated to its correctly mirrored position.

| Case | What Happens | Result |
|---|---|---|
| The extracted bit is 0 | Result is shifted left and OR-ed with 0, effectively just making room | That mirrored position correctly stays 0 |
| The extracted bit is 1 | Result is shifted left and OR-ed with 1 | That mirrored position correctly becomes 1 |

> **Time and Space Complexity**
> 
> **Time:** O(32), a fixed number of pure bitwise operations.  
> **Space:** O(1), no string conversion needed.

### Code walkthrough

- The result is built up by shifting it left before OR-ing in each new bit, which is exactly what places earlier extracted bits into higher positions over time.
- An unsigned right shift is used on n so that bits shifted in from the left are always 0, never accidentally sign-extended 1s.

---

## 10. Further Optimization: Byte Wise Lookup Table

The 32 bit number can be split into 4 separate 8 bit bytes. If the bit reversed value of every possible byte (0 through 255) is precomputed once into a lookup table, then reversing any 32 bit number only requires looking up the reversed version of each of its 4 bytes and reassembling them in reverse byte order, replacing 32 individual bit operations with just 4 table lookups.

### Dry run conceptual outline

| Step | Result |
|---|---|
| Split n into 4 bytes: byte0 (bits 0 to 7), byte1 (bits 8 to 15), byte2 (bits 16 to 23), byte3 (bits 24 to 31) | four independent 8 bit values |
| Look up each byte's bit reversed version in the precomputed table | reversedByte0, reversedByte1, reversedByte2, reversedByte3 |
| Reassemble in reverse byte order: reversedByte0 becomes the highest byte, reversedByte3 becomes the lowest | the final 32 bit reversed result |

![](../images/reverse-bits/1784710641828-138597898.png)

*Further optimization: reverse each of the 4 bytes via a precomputed table, then reassemble in reverse order*

**python**

```python
# precomputed once, outside any single call
byte_reverse_table = [0] * 256
for b in range(256):
    reversed_byte = 0
    value = b
    for _ in range(8):
        reversed_byte = (reversed_byte << 1) | (value & 1)
        value >>= 1
    byte_reverse_table[b] = reversed_byte


def reverse_bits(n):
    byte0 = n & 0xFF
    byte1 = (n >> 8) & 0xFF
    byte2 = (n >> 16) & 0xFF
    byte3 = (n >> 24) & 0xFF
    return (byte_reverse_table[byte0] << 24) | (byte_reverse_table[byte1] << 16) | \
           (byte_reverse_table[byte2] << 8) | byte_reverse_table[byte3]           # reassembled in reverse byte order


if __name__ == "__main__":
    n = 3
    print(reverse_bits(n))
```

**java**

```java
import java.util.*;

public class Main {
    static int[] byteReverseTable = new int[256];                  // precomputed once, outside any single call
    static {
        for (int b = 0; b < 256; b++) {
            int reversedByte = 0, value = b;
            for (int i = 0; i < 8; i++) {
                reversedByte = (reversedByte << 1) | (value & 1);
                value >>= 1;
            }
            byteReverseTable[b] = reversedByte;
        }
    }

    public int reverseBits(int n) {
        int byte0 = n & 0xFF;
        int byte1 = (n >>> 8) & 0xFF;
        int byte2 = (n >>> 16) & 0xFF;
        int byte3 = (n >>> 24) & 0xFF;
        return (byteReverseTable[byte0] << 24) | (byteReverseTable[byte1] << 16) |
               (byteReverseTable[byte2] << 8) | byteReverseTable[byte3];               // reassembled in reverse byte order
    }

    public static void main(String[] args) {
        int n = 3;
        Main solution = new Main();
        System.out.println(solution.reverseBits(n));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> buildByteReverseTable() {                            // precomputed once, outside any single call
    vector<int> table(256);
    for (int b = 0; b < 256; b++) {
        int reversedByte = 0, value = b;
        for (int i = 0; i < 8; i++) {
            reversedByte = (reversedByte << 1) | (value & 1);
            value >>= 1;
        }
        table[b] = reversedByte;
    }
    return table;
}

vector<int> byteReverseTable = buildByteReverseTable();

uint32_t reverseBits(uint32_t n) {
    uint32_t byte0 = n & 0xFF;
    uint32_t byte1 = (n >> 8) & 0xFF;
    uint32_t byte2 = (n >> 16) & 0xFF;
    uint32_t byte3 = (n >> 24) & 0xFF;
    return (byteReverseTable[byte0] << 24) | (byteReverseTable[byte1] << 16) |
           (byteReverseTable[byte2] << 8) | byteReverseTable[byte3];                 // reassembled in reverse byte order
}

int main() {
    uint32_t n = 3;
    cout << reverseBits(n) << endl;
    return 0;
}
```

### Code walkthrough

- The 256 entry table is built exactly once, outside the function that handles individual calls, since rebuilding it per call would defeat its entire purpose.
- Each byte is extracted with a mask and shift, looked up independently, then placed into its mirrored byte position (byte0 becomes the highest byte of the result, and so on) during reassembly.

> **Time and Space Complexity**
> 
> **Time:** O(1), just 4 table lookups per call (the table itself is built once, not per call).  
> **Space:** O(1) additional per call, plus a fixed 256 entry table shared across all calls.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (string reversal) | O(32) | O(32) | Correct, but pays unnecessary string conversion overhead. |
| Optimized (bitwise shifting) | O(32) | O(1) | A clean, purely bitwise solution, a strong default answer. |
| Further optimized (byte wise lookup table) | O(1) per call | O(1) per call plus a shared 256 entry table | The best answer when this operation repeats many times, trading a small fixed memory cost for a large repeated speedup. |

---

## 12. Key Takeaways

This problem is a clean showcase of the classic time-space trade off in bit manipulation: precomputing a small lookup table for a limited domain (all 256 possible byte values) turns a per-call linear scan into a handful of constant time lookups whenever the same operation is repeated many times.

### Common Mistakes

- Using a signed right shift in languages that distinguish it, which can shift in 1s instead of 0s and silently corrupt the result.
- Rebuilding the byte reversal lookup table inside the function on every single call, which defeats the entire point of precomputing it once.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n equal to 0 | Reverses to itself. |
| n with all 32 bits set | Also reverses to itself, since a fully symmetric pattern is unaffected by mirroring. |

### Interview Tips

Mention the byte wise lookup table as the natural follow up once asked to optimize further, since it demonstrates the broader idea of trading a small amount of precomputed memory for a large repeated speedup.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid the string conversion"**, think: direct bit extraction and shifting instead.  
> If the interviewer says **"what if this function is called many times"**, think: precompute a byte wise lookup table once, reuse it across all calls.  
> If the interviewer says **"how would you reverse just part of the bits"**, think: the same shift-and-mask idea applied to a smaller bit range.

### Interview Follow-up Questions

- Why does building the lookup table once, outside the function, matter for its time complexity claim?
- How would you extend the byte wise lookup table approach to a 64 bit integer?
- What would happen if a signed right shift were used instead of an unsigned one in the optimized solution?
- Why is a single byte (256 possible values) a practical size to fully precompute, while all 32 bit values would not be?

### Pattern Connections

- Number of 1 Bits and Counting Bits, which also manipulate individual bits directly rather than through string conversion.
- Any "precompute a lookup table for a bounded domain" technique, the same trade off used in problems that repeatedly query a small, fixed universe of possible inputs.
- Two Sum and other hash-map-based problems, which share the general spirit of trading memory for speed, just with a hash map instead of an array-indexed table.

> **Complexity Summary**
> 
> Brute force (string reversal): O(32) time, O(32) space.  
> Optimized (bitwise shifting): O(32) time, O(1) space.  
> Further optimized (byte wise lookup table): O(1) time per call, O(1) space per call plus a shared 256 entry table.

---

## 13. Final Summary

- **Pattern:** bit by bit extraction and reinsertion, further optimized with a precomputed byte wise lookup table.
- **Core Idea:** bit reversal can be done with pure shifting instead of string conversion, and splitting the 32 bits into small, fully precomputable bytes turns repeated calls into constant time table lookups.
- **Time:** O(32) for both the brute force and the bitwise optimized version, O(1) per call for the byte wise lookup table.
- **Space:** O(32) for the brute force, O(1) for the bitwise version, O(1) per call plus a shared 256 entry table for the lookup version.
- **Most Important Observation:** a small, bounded domain like a single byte, with only 256 possible values, is cheap enough to fully precompute once and reuse forever.
- **Interview Difficulty:** the bitwise version is the expected default; proposing the byte wise lookup table unprompted signals awareness of amortized cost across repeated calls.
- **One line memory trick:** shift bits directly to reverse them, or precompute all 256 byte reversals once to make it instant.

---

# Practice in the code editor

## Problem

Reverse bits of a given 32 bits unsigned integer.

Treat n as exactly 32 bits, including leading zeros: write n in binary padded with zeros on the left to 32 digits, reverse the order of those 32 bits (bit 0 becomes bit 31, bit 1 becomes bit 30, and so on), and return the unsigned integer that the reversed bits represent.

Because the leading zeros are part of the 32 bits, a small number turns into a large one. For example n = 1 is 31 zeros followed by a 1, and reversed it becomes a 1 followed by 31 zeros, which is 2^31 = 2147483648. All values from 0 to 2^32 - 1 are possible inputs and outputs, so use an unsigned 32 bit or a 64 bit type.

On LeetCode the examples show n as a 32 character binary string; here n is given and printed in decimal.

Follow up: if this function is called many times, how would you optimize it?

Input format: a single line containing the integer n in decimal.

Output format: print the decimal value of the reversed 32 bit number.

## Examples

**Example 1**

```
Input:  n = 43261596
Output: 964176192
```

43261596 in 32 bit binary is 00000010100101000001111010011100. Reversed it is 00111001011110000010100101000000, which is 964176192.
**Example 2**

```
Input:  n = 4294967293
Output: 3221225471
```

4294967293 in binary is 11111111111111111111111111111101. Reversed it is 10111111111111111111111111111111, which is 3221225471.
**Example 3**

```
Input:  n = 1
Output: 2147483648
```

1 is 00000000000000000000000000000001. Reversed it is 10000000000000000000000000000000, which is 2^31 = 2147483648.

## Constraints

- `0 <= n <= 2^32 - 1 (n fits in 32 unsigned bits)`

## Hints

<details><summary>Hint 1</summary>

Process n one bit at a time, always looking at its current lowest bit.

</details>

<details><summary>Hint 2</summary>

Build the result by shifting it left by one position and inserting n's lowest bit at the bottom, each iteration, effectively building the answer from its most significant bit down to its least significant bit.

</details>

<details><summary>Hint 3</summary>

Shift n itself right by one bit (unsigned) after extracting each bit, so the next iteration examines the next bit in line. Repeat this exactly 32 times to cover the entire 32-bit width.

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
    // Print the value obtained by reversing the 32 bits of n.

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
        // Print the value obtained by reversing the 32 bits of n.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print the value obtained by reversing the 32 bits of n.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print the value obtained by reversing the 32 bits of n.

```

## Sample test cases

**Test 1**

Input:

```
43261596
```

Expected output:

```
964176192
```
**Test 2**

Input:

```
4294967293
```

Expected output:

```
3221225471
```

