# UTF-8 Validation

Difficulty: **Advanced** · Level 3 · 8 min read · Tags: bit-manipulation · Category: Bit Manipulation

> Brute force to optimized: hardcoded pattern comparisons versus a uniform leading bit count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/utf-8-validation  
Code editor: https://algorithmxlr8.io/solve-dsa/utf-8-validation

## 1. Problem Statement

Given an array of integers representing byte values (each between 0 and 255), determine whether it represents a valid sequence of UTF-8 encoded characters. A valid character is encoded using 1 to 4 bytes: a 1 byte character starts with a 0 bit, and a multi byte character starts with as many leading 1 bits as its total byte count followed by a 0, with every following continuation byte starting with the bit pattern 10.

![](../images/utf-8-validation/1784884005058-914903522.png)

*The leading bits of the first byte announce how many bytes this character spans*

| Aspect | Detail |
|---|---|
| Input | data, an array of integers, each representing one byte (0 to 255) |
| Output | true if data is a valid sequence of UTF-8 encoded characters, false otherwise |
| Goal | Validate the byte sequence in a single linear pass, using only bitwise checks |
| Constraints | 1 <= data.length <= 20000, 0 <= data[i] <= 255 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Byte values encode structural information in their leading bits | Bit-pattern matching: use bitmasks to test specific leading-bit prefixes |
| A leading byte announces exactly how many following bytes belong to it | State-driven linear scan: consume a variable number of bytes per iteration based on what was just read |
| Four seemingly separate leading-bit cases (1, 2, 3, 4 byte characters) | Look for a single uniform rule (leading 1-bit count) that replaces hardcoded special cases |

---

## 3. Understand the Problem

Given an array of integers representing byte values (each between 0 and 255), determine whether it represents a valid sequence of UTF-8 encoded characters. A valid character is encoded using 1 to 4 bytes: a 1 byte character starts with a 0 bit, and a multi byte character starts with as many leading 1 bits as its total byte count followed by a 0, with every following continuation byte starting with the bit pattern 10.

> **Analogy: Checking Envelope Prefixes for a Valid Multi Part Package**
> 
> Like inspecting a stack of package labels where each label's prefix announces how many follow-up parts belong with it, and every announced follow-up part must actually be present and correctly marked as a continuation.

![](../images/utf-8-validation/1784727632559-168541924.png)

*The leading bits of the first byte announce how many bytes this character spans*

---

## 4. Understand with Examples

### Example: data = [197, 130, 1]

| Step | Result | Why |
|---|---|---|
| 197 is 11000101, starting with 110, announcing a 2 byte character | 130 is 10000010, a valid continuation byte | The leading 110 pattern promises exactly one continuation byte, and 130's own leading 10 pattern fulfills that promise |
| 1 is 00000001, a valid standalone 1 byte character | no more bytes expected | A leading 0 bit means this byte is a complete character on its own, requiring no continuation bytes |
| Answer | true | Every byte in the sequence is accounted for by a correctly formed character, with nothing left over or missing |

### Example: data = [235, 140, 4]

| Step | Result | Why |
|---|---|---|
| 235 is 11101011, starting with 1110, announcing a 3 byte character needing 2 continuation bytes | 140 is 10001100, a valid continuation byte | The first continuation byte correctly starts with 10, matching what a 3-byte character's second byte must look like |
| 4 is 00000100, which does NOT start with 10 | this is not a valid continuation byte | The second promised continuation byte instead looks like a brand new standalone character, breaking the announced structure |
| Answer | false | A promised continuation byte failed to match the required 10 prefix, so the sequence is invalid |

### Edge case: a single byte like [65]

65 is 01000001, starting with a single 0 bit, a completely valid standalone 1 byte character, giving **true**.

---

## 5. How Should We Think?

Before writing any comparisons, notice that this problem is really two nested questions asked repeatedly: "how many bytes does this character claim to span", and "do the following bytes actually honor that claim".

> 💡 **Building the Intuition**
> 
> Observation 1: The first byte of every character encodes its own byte count directly in its leading bits: a single 0 means 1 byte, and a run of k leading 1 bits (for k from 2 to 4) followed by a 0 means a k-byte character.  
>   
> Observation 2: Once that byte count is known, the rest of the check is completely mechanical: exactly (byte count minus 1) further bytes must each independently start with the fixed 10 prefix, nothing more is needed to confirm the character is well-formed.  
>   
> Observation 3: Explicitly listing 4 separate hardcoded bit patterns (0, 110, 1110, 11110) works, but it hides a simpler uniform rule underneath: the leading byte's 1-bit count IS the byte count, directly, with no lookup table required.  
>   
> Observation 4: Counting leading 1 bits is itself just a small bitwise loop, checking the top bit, shifting a mask, and stopping the moment a 0 bit is found, replacing 4 separate comparisons with one small counting loop that works uniformly for every case.  
>   
> Whenever a problem presents several fixed-length bit-pattern cases that all follow the same underlying structure, look for the single counting or arithmetic rule that generates all of them, instead of hardcoding each case separately.

This problem also tests careful bounds and index tracking as much as bit manipulation itself, since consuming a variable number of bytes per character means the scan must always verify enough bytes actually remain before reading them.

---

## 6. Brute Force Solution

At the start of each character, compare its leading bits against each of the known valid patterns individually (0 for 1 byte, 110 for 2 byte, 1110 for 3 byte, 11110 for 4 byte) using a chain of explicit comparisons, then verify the correct number of continuation bytes follow, each checked against the 10 pattern individually.

### Step by step algorithm

- At the current byte, compare its top bits against each known valid leading pattern in turn.
- Based on which pattern matches, determine how many continuation bytes should follow.
- Check each expected continuation byte individually against the 10 pattern.

**python**

```python
def valid_utf8(data):
    i = 0
    n = len(data)
    while i < n:
        byte = data[i]
        if (byte & 0b10000000) == 0:
            num_bytes = 1                                          # explicit comparison against the 1 byte pattern
        elif (byte & 0b11100000) == 0b11000000:
            num_bytes = 2                                            # explicit comparison against the 2 byte pattern
        elif (byte & 0b11110000) == 0b11100000:
            num_bytes = 3                                             # explicit comparison against the 3 byte pattern
        elif (byte & 0b11111000) == 0b11110000:
            num_bytes = 4                                              # explicit comparison against the 4 byte pattern
        else:
            return False
        if i + num_bytes > n:
            return False
        for k in range(1, num_bytes):
            if (data[i + k] & 0b11000000) != 0b10000000:
                return False
        i += num_bytes
    return True


if __name__ == "__main__":
    print(valid_utf8([197, 130, 1]))
```

**java**

```java
import java.util.*;

public class Main {
    boolean validUtf8(int[] data) {
        int i = 0, n = data.length;
        while (i < n) {
            int b = data[i];
            int numBytes;
            if ((b & 0b10000000) == 0) {
                numBytes = 1;                                              // explicit comparison against the 1 byte pattern
            } else if ((b & 0b11100000) == 0b11000000) {
                numBytes = 2;                                                // explicit comparison against the 2 byte pattern
            } else if ((b & 0b11110000) == 0b11100000) {
                numBytes = 3;                                                 // explicit comparison against the 3 byte pattern
            } else if ((b & 0b11111000) == 0b11110000) {
                numBytes = 4;                                                  // explicit comparison against the 4 byte pattern
            } else {
                return false;
            }
            if (i + numBytes > n) return false;
            for (int k = 1; k < numBytes; k++) {
                if ((data[i + k] & 0b11000000) != 0b10000000) return false;
            }
            i += numBytes;
        }
        return true;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.validUtf8(new int[]{197, 130, 1}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool validUtf8(vector<int>& data) {
    int i = 0, n = (int)data.size();
    while (i < n) {
        int b = data[i];
        int numBytes;
        if ((b & 0b10000000) == 0) {
            numBytes = 1;                                                // explicit comparison against the 1 byte pattern
        } else if ((b & 0b11100000) == 0b11000000) {
            numBytes = 2;                                                  // explicit comparison against the 2 byte pattern
        } else if ((b & 0b11110000) == 0b11100000) {
            numBytes = 3;                                                   // explicit comparison against the 3 byte pattern
        } else if ((b & 0b11111000) == 0b11110000) {
            numBytes = 4;                                                    // explicit comparison against the 4 byte pattern
        } else {
            return false;
        }
        if (i + numBytes > n) return false;
        for (int k = 1; k < numBytes; k++) {
            if ((data[i + k] & 0b11000000) != 0b10000000) return false;
        }
        i += numBytes;
    }
    return true;
}

int main() {
    vector<int> data = {197, 130, 1};
    cout << (validUtf8(data) ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- The four leading-pattern checks are ordered from the most specific mask to correctly distinguish a 1 byte character (top bit 0) from a 2, 3, or 4 byte leading byte, each requiring progressively more leading 1 bits before a 0.
- i + num_bytes > n is checked before reading any continuation bytes, preventing an out-of-bounds read when a character is announced but the array ends too soon.
- The inner loop over continuation bytes starts at k = 1, not k = 0, since index i itself is the already-classified leading byte, and only the bytes after it need the 10-prefix check.

---

## 7. Analyze the Brute Force

Every character's leading pattern is correctly matched against the 4 valid options, and every required continuation byte is verified, so this correctly validates the sequence.

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass through the bytes.  
> **Space:** O(1) extra, no additional structure is used.

**Limitation:** comparing against 4 separate hardcoded bit patterns is more special casing than necessary, when the number of leading 1 bits directly and uniformly determines the byte count without needing 4 separate comparisons.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Unlike many bit manipulation problems, this one's brute force is already O(n) time and O(1) space, so there is no asymptotic bottleneck to chase here. What is worth improving is the amount of hardcoded special-casing: 4 separate mask comparisons, each paired with a specific expected pattern, are really testing the same underlying fact four different ways, how many leading 1 bits appear before the first 0. Counting that run of 1 bits directly, with a small loop that shifts a single bit mask rightward and stops at the first 0, produces the exact same byte count without needing to remember or re-derive four separate bit patterns. This is a genuine simplification: fewer special cases to get wrong, and the same logic now naturally rejects any leading byte with more than 4 leading 1 bits or exactly 1, without a fifth explicit comparison.

Count the number of consecutive leading 1 bits in the first byte directly, by shifting and checking from the most significant bit downward. This count directly gives the total number of bytes the character should span: 0 leading 1 bits means a 1 byte character, 2 means a 2 byte character, 3 means 3 bytes, and 4 means 4 bytes. A leading 1 bit count of exactly 1, or more than 4, is immediately invalid. Then verify that many continuation bytes follow, each checked against the 10 prefix pattern.

---

## 9. Optimized Solution

Count the leading 1 bits directly to determine the byte count, uniformly, without separate hardcoded comparisons.

### Dry run for the first byte of data = [235, 140, 4], 235 = 11101011

| Step | Result | Why |
|---|---|---|
| Count leading 1 bits from the most significant bit of 11101011 | 3 leading 1 bits (1, 1, 1, then a 0) | The counting loop checks each bit from the top down and stops the instant it finds a 0, here after exactly 3 ones |
| 3 leading 1 bits directly means a 3 byte character | expect 2 continuation bytes to follow | The leading 1-bit count directly equals the total byte count, so 3 leading ones means 2 more bytes are still needed |
| Check byte 140 (10001100) against the 10 prefix | valid continuation | 140's own top two bits are exactly 10, matching what every continuation byte must start with |
| Check byte 4 (00000100) against the 10 prefix | invalid, does not start with 10 | 4's top two bits are 00, not 10, so this byte cannot be the promised second continuation byte |
| Answer | false | A required continuation byte failed its check, so the whole sequence is invalid |

![](../images/utf-8-validation/1784727634292-32436044.png)

*Optimized: count leading 1 bits directly to get the byte count, no hardcoded pattern list needed*

**python**

```python
def valid_utf8(data):
    i = 0
    n = len(data)
    while i < n:
        byte = data[i]
        if (byte & 0b10000000) == 0:
            num_bytes = 1
        else:
            num_bytes = 0
            mask = 0b10000000
            while byte & mask:                                        # count consecutive leading 1 bits directly
                num_bytes += 1
                mask >>= 1
            if num_bytes < 2 or num_bytes > 4:
                return False
        if i + num_bytes > n:
            return False
        for k in range(1, num_bytes):
            if (data[i + k] & 0b11000000) != 0b10000000:
                return False
        i += num_bytes
    return True


if __name__ == "__main__":
    print(valid_utf8([235, 140, 4]))
```

**java**

```java
import java.util.*;

public class Main {
    boolean validUtf8(int[] data) {
        int i = 0, n = data.length;
        while (i < n) {
            int b = data[i];
            int numBytes;
            if ((b & 0b10000000) == 0) {
                numBytes = 1;
            } else {
                numBytes = 0;
                int mask = 0b10000000;
                while ((b & mask) != 0) {                                     // count consecutive leading 1 bits directly
                    numBytes++;
                    mask >>= 1;
                }
                if (numBytes < 2 || numBytes > 4) return false;
            }
            if (i + numBytes > n) return false;
            for (int k = 1; k < numBytes; k++) {
                if ((data[i + k] & 0b11000000) != 0b10000000) return false;
            }
            i += numBytes;
        }
        return true;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.validUtf8(new int[]{235, 140, 4}));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool validUtf8(vector<int>& data) {
    int i = 0, n = (int)data.size();
    while (i < n) {
        int b = data[i];
        int numBytes;
        if ((b & 0b10000000) == 0) {
            numBytes = 1;
        } else {
            numBytes = 0;
            int mask = 0b10000000;
            while (b & mask) {                                            // count consecutive leading 1 bits directly
                numBytes++;
                mask >>= 1;
            }
            if (numBytes < 2 || numBytes > 4) return false;
        }
        if (i + numBytes > n) return false;
        for (int k = 1; k < numBytes; k++) {
            if ((data[i + k] & 0b11000000) != 0b10000000) return false;
        }
        i += numBytes;
    }
    return true;
}

int main() {
    vector<int> data = {235, 140, 4};
    cout << (validUtf8(data) ? "true" : "false") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), the same single pass, now with a uniform leading bit count instead of separate comparisons.  
> **Space:** O(1) extra.

### Why This Works

A byte's leading 1-bit run length and its role in UTF-8 encoding are literally the same piece of information stated two different ways: the standard defines a k-byte character's first byte as k leading 1 bits followed by a 0, so counting those bits directly recovers k without needing a separate named pattern for each value of k.

| Leading 1-bit count | Meaning |
|---|---|
| 0 | A 1-byte character; the byte starts directly with a 0 bit |
| 2, 3, or 4 | A multi-byte character of that many total bytes |
| 1, or more than 4 | Always invalid; UTF-8 defines no such leading byte shape |

### Code walkthrough

- mask starts at 0b10000000, the very first (most significant) bit position, and is shifted right by one after each check, sweeping across the byte from most significant to least significant.
- The while byte & mask loop increments num_bytes once per leading 1 bit found, and stops naturally the instant a 0 bit is reached, without needing an explicit bit-position counter variable.
- if num_bytes  4 rejects both a lone stray 1 bit (which is not a valid leading pattern on its own) and any run longer than the 4-byte maximum UTF-8 actually defines.
- The rest of the function, the bounds check and the continuation-byte loop, is unchanged from the brute force, since only the leading-byte classification step actually needed simplifying.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (4 hardcoded leading patterns) | O(n) | O(1) | Correct and already linear, but repeats the same underlying check four separate times with four separate literals |
| Optimized (uniform leading 1-bit count) | O(n) | O(1) | Same asymptotic complexity; the win is fewer hardcoded cases and a single rule that naturally covers every valid and invalid byte-count value |

---

## 11. Key Takeaways

This problem rewards recognizing the uniform underlying rule (leading 1 bit count directly equals byte count) behind what looks like 4 separate special cases, which reduces the amount of hardcoded pattern matching needed and makes the logic easier to verify as correct.

### Common mistakes

- Forgetting to reject a leading 1 bit count of exactly 1, which is never a valid UTF-8 leading byte pattern on its own, since a 1-byte character must start with a plain 0 bit, not a single 1 followed by a 0.
- Not checking that enough bytes actually remain in the array before reading the expected number of continuation bytes, risking an out of bounds read or array index error.
- Checking a continuation byte's full value against a fixed constant instead of masking first: only the top two bits of a continuation byte matter, so comparing without masking away the lower six bits would reject otherwise-valid continuation bytes.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A byte sequence that ends in the middle of a multi-byte character | Too few continuation bytes remain, so the bounds check must catch this before an out-of-bounds read occurs |
| A leading byte announcing more than 4 total bytes | Always invalid regardless of what follows, since UTF-8 defines no character longer than 4 bytes |

### Interview tips

- Explain the leading bit count rule explicitly (the number of leading 1 bits in the first byte is exactly the total byte count for that character) since this single sentence replaces the need to memorize 4 separate bit patterns.

> **If The Interviewer Says This, Think This**
> 
> "Several fixed bit-pattern cases that all look similar" points toward looking for the single counting or arithmetic rule that generates every case uniformly, instead of hardcoding each pattern as a separate comparison.

### Interview Follow-up Questions

- How would you validate a UTF-8 encoded byte stream, where bytes arrive one at a time rather than all at once? Track the remaining expected continuation byte count as persistent state between calls instead of using a single self-contained loop.
- What is the maximum and minimum number of bytes this algorithm could scan before returning false? It can fail as early as the very first byte, an invalid leading pattern, or as late as the last byte of a well-formed-looking sequence that runs out of continuation bytes.
- Could this be solved without any bitwise operators at all? Yes, by converting each integer to its binary string representation and using string prefix checks instead, though this trades simplicity of implementation for a slower, more allocation-heavy solution.

### Pattern Connections

- Same "leading marker byte announces how many follow" structure as variable-length integer encodings used in many binary file formats and network protocols.
- Same "replace several hardcoded bit-pattern comparisons with one uniform counting rule" insight as recognizing the bit-trie family's preference for counting bits directly instead of table lookups.
- Same careful bounds-checking discipline as any variable-stride array scan, such as run-length decoding or multi-byte character iteration in general.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(1) space.  
> Optimized: O(n) time, O(1) space, using a uniform leading bit count instead of separate hardcoded comparisons.

---

## 12. Final Summary

- **Pattern:** Leading-bit-count-driven variable-length byte sequence validation
- **Core Idea:** The number of leading 1 bits in a character's first byte directly equals its total byte count, replacing 4 separate hardcoded patterns with one counting rule
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** What looks like 4 separate special cases is really one uniform rule, counting the leading 1 bits, applied 4 different ways
- **Interview Difficulty:** Hard
- **One-line memory trick:** Count the leading 1s, that is the byte count

---

# Practice in the code editor

## Problem

Given an integer array data representing the data, return whether it is a valid UTF-8 encoding (i.e. it translates to a sequence of valid UTF-8 encoded characters).

A character in UTF8 can be from 1 to 4 bytes long, subjected to the following rules:
- For a 1-byte character, the first bit is a 0, followed by its Unicode code.
- For an n-bytes character, the first n bits are all one's, the n + 1 bit is 0, followed by n - 1 bytes with the most significant 2 bits being 10.

This is how the UTF-8 encoding would work (x denotes a bit in the binary form of a byte that may be either 0 or 1):
- 1 byte: 0xxxxxxx
- 2 bytes: 110xxxxx 10xxxxxx
- 3 bytes: 1110xxxx 10xxxxxx 10xxxxxx
- 4 bytes: 11110xxx 10xxxxxx 10xxxxxx 10xxxxxx

The whole array must split into complete characters. A byte starting with 10 that is not expected as a continuation byte, a leading byte starting with 11111 (more than 4 bytes), or a character whose continuation bytes are missing at the end of the array all make the encoding invalid.

Note: The input is an array of integers. Only the least significant 8 bits of each integer is used to store the data. This means each integer represents only 1 byte of data.

Input format: the first line contains the integer n, the length of data. The second line contains the n integers of data separated by single spaces.

Output format: print true if data is a valid UTF-8 encoding, otherwise print false.

## Examples

**Example 1**

```
Input:  data = [197,130,1]
Output: true
```

data represents the octet sequence: 11000101 10000010 00000001. It is a valid utf-8 encoding for a 2-bytes character followed by a 1-byte character.
**Example 2**

```
Input:  data = [235,140,4]
Output: false
```

data represents the octet sequence: 11101011 10001100 00000100. The first 3 bits are all one's and the 4th bit is 0, which means it is a 3-bytes character. The next byte is a continuation byte which starts with 10 and that's correct. But the second continuation byte does not start with 10, so it is invalid.
**Example 3**

```
Input:  data = [145]
Output: false
```

145 is 10010001, a continuation byte with no leading byte before it, so the encoding is invalid.

## Constraints

- `1 <= data.length <= 2 * 10^4`
- `0 <= data[i] <= 255`

## Hints

<details><summary>Hint 1</summary>

Look at the leading bits of the current byte to determine whether it starts a new character, and if so, how many continuation bytes should immediately follow it: a leading 0 means 1 byte total, 110 means 2 bytes, 1110 means 3 bytes, and 11110 means 4 bytes.

</details>

<details><summary>Hint 2</summary>

Every continuation byte must start with exactly the bits 10; anything else at that position means the encoding is invalid.

</details>

<details><summary>Hint 3</summary>

Track how many continuation bytes are still expected as you scan through data; running out of bytes mid-character, or finding a byte with a leading-bit pattern that doesn't fit any valid case, both mean the whole sequence is invalid.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> data(n);
    for (int i = 0; i < n; i++) cin >> data[i];

    // Write your solution here.
    // Print "true" if data is a valid sequence of UTF-8 encoded bytes,
    // otherwise print "false". Each integer in data represents one byte,
    // using only its lowest 8 bits.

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
        int[] data = new int[n];
        for (int i = 0; i < n; i++) data[i] = sc.nextInt();

        // Write your solution here.
        // Print "true" if data is a valid sequence of UTF-8 encoded bytes,
        // otherwise print "false". Each integer in data represents one byte,
        // using only its lowest 8 bits.
    }
}

```

**python**

```python
def main():
    n = int(input())
    data = list(map(int, input().split()))

    # Write your solution here.
    # Print "true" if data is a valid sequence of UTF-8 encoded bytes,
    # otherwise print "false". Each integer in data represents one byte,
    # using only its lowest 8 bits.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data_ = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data_[0]);
const data = data_[1].split(/\s+/).map(Number);

// Write your solution here.
// Print "true" if data is a valid sequence of UTF-8 encoded bytes,
// otherwise print "false". Each integer in data represents one byte,
// using only its lowest 8 bits.

```

## Sample test cases

**Test 1**

Input:

```
3
197 130 1
```

Expected output:

```
true
```
**Test 2**

Input:

```
3
235 140 4
```

Expected output:

```
false
```

