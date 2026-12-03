# Check If a String Contains All Binary Codes of Size K

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: slicing and hashing each substring versus a single rolling bit-hash pass over a fixed-size sliding window.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/check-if-a-string-contains-all-binary-codes-of-size-k  
Code editor: https://algorithmxlr8.io/solve-dsa/check-if-a-string-contains-all-binary-codes-of-size-k

## 1. Problem Statement

Given a binary string **s** and an integer **k**, return true if every possible binary code of length k (there are exactly 2^k of them, from all zeros to all ones) appears as a substring somewhere in s, or false otherwise.

![](../images/check-if-a-string-contains-all-binary-codes-of-size-k/1785008478648-538824507.png)

*Slide a fixed-size window of length k, hashing every substring seen*

| Aspect | Detail |
|---|---|
| Input | A binary string s (containing only '0' and '1'), and an integer k |
| Output | true if all 2^k possible binary codes of length k appear as substrings of s, false otherwise |
| Goal | Check this without materializing and comparing every substring as a separate string |
| Constraints | 1 <= s.length <= 5 * 10^5; s[i] is '0' or '1'; 1 <= k <= 20 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking at every FIXED-length substring of a string | A fixed-size sliding window of length k |
| The window's content is a binary string, and there are exactly 2^k distinct possibilities | Represent each window as an integer (its binary value) instead of a string, using a rolling hash |
| A new character enters and the oldest leaves as the window slides by one | Bit-shift the running integer hash left, add the new bit, and mask off the bit that fell out of range |

---

## 3. Understand the Problem

Given a binary string s and an integer k, determine whether every one of the 2^k possible length-k binary codes appears somewhere in s as a substring.

> **Analogy: A Combination Lock Checklist**
> 
> Like checking a very long strip of binary digits to see whether every possible k-digit combination of a lock has appeared somewhere along it, by reading a fixed-size window of k digits at a time and checking off each combination seen, without ever writing out each window as a separate string.

![](../images/check-if-a-string-contains-all-binary-codes-of-size-k/1785008480463-870062595.png)

*Roll a binary hash forward one bit at a time instead of re-reading each k-length window from scratch*

---

## 4. Understand with Examples

### Example: s = "00110110", k = 2

| Step | Result | Why |
|---|---|---|
| Windows of length 2: "00","01","11","10","01","11","10" -> distinct codes seen: {00,01,10,11} | All 4 = 2^2 codes found | Every possible 2-bit code (00, 01, 10, 11) appears somewhere in s |
| Answer | true | All 2^2 = 4 possible codes were found as substrings |

### Example: s = "0110", k = 1

| Step | Result | Why |
|---|---|---|
| Windows of length 1: "0","1","1","0" -> distinct codes seen: {0,1} | All 2 = 2^1 codes found | Both possible 1-bit codes (0 and 1) appear in s |
| Answer | true | All 2^1 = 2 possible codes were found as substrings |

### Edge case: s is too short to possibly contain every code

There are exactly (s.length - k + 1) windows of length k in s. If this count is smaller than 2^k, it is mathematically impossible for all 2^k codes to appear, so the answer can be immediately false without any scanning.

---

## 5. How Should We Think?

Before comparing substrings as strings directly, notice that a length-k binary string is really just an integer written in binary, which suggests representing the whole window as a number.

> 💡 **Building the Intuition**
> 
> Observation 1: A binary string of length k directly corresponds to an integer between 0 and 2^k - 1, so there are exactly 2^k possible distinct window values, no more.  
>   
> Observation 2: Sliding a fixed-size window of length k across s and converting each window to its integer value, then checking how many distinct values appear, answers the question directly.  
>   
> Observation 3: Converting a window to an integer doesn't require rereading all k characters at every position. A running hash can be updated by shifting it left by one bit, adding the new incoming bit, and masking off the bit that just fell out of the k-wide window.  
>   
> Observation 4: If the number of possible window positions (s.length - k + 1) is already smaller than 2^k, the answer is immediately false, since not enough distinct windows even exist.  
>   
> Recognizing that a k-length binary substring is exactly an integer in [0, 2^k) turns a substring-matching problem into an integer-hashing sliding window problem.

This is the fixed-size sliding window pattern combined with a rolling bit-hash, letting each window be represented and compared in O(1) instead of O(k).

---

## 6. Brute Force Solution

Slide a fixed-size window across s, adding each window's actual substring to a set, then compare the set's size to 2^k.

### Step by step algorithm

- For every possible starting position of a length-k window, slice out the actual substring and add it to a set.
- After scanning the whole string, compare the set's size to 2^k.

**python**

```python
def has_all_codes(s, k):
    need = 1 << k
    seen = set()
    for i in range(len(s) - k + 1):
        seen.add(s[i:i + k])                                                # slice out this window's substring directly
    return len(seen) == need


if __name__ == "__main__":
    print(has_all_codes("00110110", 2))
```

**java**

```java
import java.util.*;

public class Main {
    boolean hasAllCodes(String s, int k) {
        int need = 1 << k;
        Set<String> seen = new HashSet<>();
        for (int i = 0; i + k <= s.length(); i++) {
            seen.add(s.substring(i, i + k));                                      // slice out this window's substring directly
        }
        return seen.size() == need;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.hasAllCodes("00110110", 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool hasAllCodes(string s, int k) {
    int need = 1 << k;
    unordered_set<string> seen;
    for (int i = 0; i + k <= (int)s.size(); i++) {
        seen.insert(s.substr(i, k));                                            // slice out this window's substring directly
    }
    return (int)seen.size() == need;
}

int main() {
    cout << (hasAllCodes("00110110", 2) ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- Each window is sliced out directly as a substring, since this version does not yet exploit the binary-string-as-integer observation.
- A set naturally deduplicates repeated codes, leaving only the distinct ones actually seen.
- The final comparison against need (2^k) is the only check needed once every window has been visited.

---

## 7. Analyze the Brute Force

Every possible window is checked directly by slicing its substring, so the correct answer is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n * k), since slicing and hashing each of the roughly n windows costs O(k).  
> **Space:** O(n * k) in the worst case, for storing up to n distinct length-k substrings.

**Limitation:** re-slicing and re-hashing an entire k-length substring at every window position ignores that consecutive windows overlap in all but one character, which can be exploited with a rolling hash instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force treats each window as an independent string to slice and hash. Instead, represent each window directly as an integer (its binary value) and maintain it with a rolling hash: shift the current hash left by one bit, OR in the new incoming bit, then mask off any bits beyond the k-wide window. This turns each window update into a handful of O(1) bitwise operations instead of an O(k) substring copy.

Precompute need = 2^k and mask = need - 1. Walk through s once, updating a running integer hash at each character: shift left, add the new bit, then apply the mask to keep only the lowest k bits. Once the hash represents a full k-length window, add it to a set. At the end, compare the set's size to need.

---

## 9. Optimized Solution

Roll a bit-hash across s in one pass, collecting distinct k-length window values in a set.

### Dry run for s = "00110110", k = 2 (need = 4, mask = 0b11 = 3)

| i | char | windowHash = ((hash << 1) \| bit) & mask | Window complete? (i >= k-1) | Added to seen |
|---|---|---|---|---|
| 0 | 0 | 0 | No (window still filling) | - |
| 1 | 0 | 0 | Yes | 0 |
| 2 | 1 | 1 | Yes | 1 |
| 3 | 1 | 3 | Yes | 3 |
| 4 | 0 | 2 | Yes | 2 |
| 5 | 1 | 1 | Yes | 1 (repeat) |
| 6 | 1 | 3 | Yes | 3 (repeat) |
| 7 | 0 | 2 | Yes | 2 (repeat) |

> **Final answer**
> 
> seen = {0, 1, 2, 3}, size 4, matching need = 2^2 = 4, so the answer is true.

**python**

```python
def has_all_codes(s, k):
    need = 1 << k
    if len(s) < need + k - 1:
        return False                                                        # not enough characters to even possibly contain every code
    mask = need - 1
    seen = set()
    window_hash = 0
    for i, ch in enumerate(s):
        window_hash = ((window_hash << 1) | (1 if ch == '1' else 0)) & mask   # roll the hash: shift left, add new bit, drop the oldest bit
        if i >= k - 1:
            seen.add(window_hash)
    return len(seen) == need


if __name__ == "__main__":
    print(has_all_codes("00110110", 2))
```

**java**

```java
import java.util.*;

public class Main {
    boolean hasAllCodes(String s, int k) {
        int need = 1 << k;
        if (s.length() < need + k - 1) return false;                             // not enough characters to even possibly contain every code
        int mask = need - 1;
        Set<Integer> seen = new HashSet<>();
        int windowHash = 0;
        for (int i = 0; i < s.length(); i++) {
            windowHash = ((windowHash << 1) | (s.charAt(i) - '0')) & mask;          // roll the hash: shift left, add new bit, drop the oldest bit
            if (i >= k - 1) seen.add(windowHash);
        }
        return seen.size() == need;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.hasAllCodes("00110110", 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool hasAllCodes(string s, int k) {
    int need = 1 << k;
    if ((int)s.size() < need + k - 1) return false;                            // not enough characters to even possibly contain every code
    int mask = need - 1;
    unordered_set<int> seen;
    int windowHash = 0;
    for (int i = 0; i < (int)s.size(); i++) {
        windowHash = ((windowHash << 1) | (s[i] - '0')) & mask;                   // roll the hash: shift left, add new bit, drop the oldest bit
        if (i >= k - 1) seen.insert(windowHash);
    }
    return (int)seen.size() == need;
}

int main() {
    cout << (hasAllCodes("00110110", 2) ? "true" : "false") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass over s with O(1) work per character.  
> **Space:** O(2^k) for the set of seen hash values, which is at most n as well.

### Why This Works

Shifting the running hash left by one bit and adding the new incoming bit correctly builds up the binary value of the growing window; masking with (2^k - 1) discards any bits beyond the k most recent ones, which is exactly equivalent to the oldest character leaving the fixed-size window. Once the hash has processed at least k characters, it holds the exact integer value of the current k-length window.

| Case | What happens |
|---|---|
| i < k - 1 | The window is still being filled; the hash isn't added to seen yet |
| i >= k - 1 | The hash represents a complete k-length window, added to seen |

### Code walkthrough

- mask = need - 1 (that is, 2^k - 1) is a bit pattern of exactly k ones, used to keep only the lowest k bits of the running hash.
- The early length check (s.length < need + k - 1) short-circuits impossible cases before doing any scanning at all.
- seen naturally deduplicates repeat window values, since it's a set.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (slice + hash each substring) | O(n * k) | O(n * k) | Each window is materialized as an actual substring before hashing |
| Optimized (rolling bit-hash) | O(n) | O(2^k) | Each window transitions to the next via O(1) bit operations, no substring materialization |

---

## 11. Key Takeaways

Recognizing that a binary substring is exactly an integer, and that consecutive windows can be converted between each other via a shift-and-mask update, turns this into a linear-time rolling-hash sliding window problem.

### Common mistakes

- Re-slicing and re-hashing the full k-length substring at every position instead of rolling the hash incrementally.
- Forgetting to mask the rolled hash, which lets stale high bits from characters outside the current window leak into the value.
- Not handling the case where s is too short to possibly contain all 2^k codes, which can be checked immediately without any scanning.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| k = 1 | Only 2 codes ("0" and "1") are needed; the answer is true as long as both digits appear anywhere in s |
| s is exactly the minimum possible length for all codes to fit | Every window must be a distinct code with no repeats for the answer to be true |
| s.length - k + 1 < 2^k | Immediately false, since not enough windows exist to cover every code |

### Interview tips

- State the "binary substring = integer" equivalence explicitly, since it's the key insight that avoids string-based hashing overhead entirely.

> **If The Interviewer Says This, Think This**
> 
> "Check if every possible binary/fixed-alphabet code of a given length appears as a substring" points toward a fixed-size sliding window with a rolling integer hash, rather than string-based substring hashing.

### Interview Follow-up Questions

- How would this extend to a non-binary alphabet (say, base b)? The same rolling hash works, replacing the shift-by-1-bit with a multiply-by-b, and the mask with a modulo b^k.
- What is the largest safe value of k for this integer-hash approach? k must stay small enough that 2^k fits comfortably in the language's integer type (here, up to 20, keeping 2^20 within a plain 32-bit int).
- How would you report which code (if any) is missing? Instead of just comparing the set's size to 2^k, iterate over every integer in [0, 2^k) and check for its absence in the seen set.

### Pattern Connections

- Shares its fixed-size sliding window shape with Maximum Average Subarray I, but replaces the running sum with a running integer hash rather than a running numeric total.
- The rolling-hash update technique (shift, add, mask) is the same conceptual family as Rabin-Karp string hashing, just specialized to a binary alphabet.

> **Complexity Summary**
> 
> Brute force: O(n * k) time, O(n * k) space.  
> Optimized (rolling bit-hash): O(n) time, O(2^k) space.

---

## 12. Final Summary

- **Pattern:** Fixed-size sliding window with a rolling integer (bit) hash
- **Core Idea:** A length-k binary substring is exactly an integer in [0, 2^k); roll the hash with shift-add-mask instead of re-hashing each window from scratch
- **Time:** O(n)
- **Space:** O(2^k)
- **Most Important Observation:** Binary substrings of fixed length map one-to-one onto integers, letting the window be tracked with O(1) bit operations
- **Interview Difficulty:** Medium
- **One-line memory trick:** Roll a k-bit hash across s; count distinct values, compare to 2^k

---

# Practice in the code editor

## Problem

Given a binary string s and an integer k, return true if every binary code of length k is a substring of s. Otherwise, return false.

A binary code of length k is any string of exactly k characters where each character is '0' or '1'. There are exactly 2^k different binary codes of length k, for example for k = 2 they are "00", "01", "10" and "11".

A substring is a contiguous sequence of characters within s. Codes may overlap with each other inside s.

Notes:
- If s is shorter than k, or s has fewer than 2^k substrings of length k, the answer is false.

Input format: the first line contains the binary string s. The second line contains the integer k.

Output format: print true if all 2^k binary codes of length k appear in s, otherwise print false.

## Examples

**Example 1**

```
Input:  s = "00110110", k = 2
Output: true
```

The binary codes of length 2 are "00", "01", "10" and "11". They can all be found as substrings at indices 0, 1, 3 and 2 respectively.
**Example 2**

```
Input:  s = "0110", k = 1
Output: true
```

The binary codes of length 1 are "0" and "1". Both exist as substrings of s.
**Example 3**

```
Input:  s = "0110", k = 2
Output: false
```

The binary code "00" is of length 2 and does not exist in s. The substrings of length 2 are only "01", "11" and "10".

## Constraints

- `1 <= s.length <= 5 * 10^5`
- `s[i] is either '0' or '1'.`
- `1 <= k <= 20`

## Hints

<details><summary>Hint 1</summary>

A binary substring of length k is exactly an integer between 0 and 2^k - 1.

</details>

<details><summary>Hint 2</summary>

Slide a fixed-size window of length k across s, rolling an integer hash instead of re-reading each window from scratch: shift left, add the new bit, mask off the oldest one.

</details>

<details><summary>Hint 3</summary>

Collect every distinct rolled hash value in a set, and compare its size to 2^k at the end.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    int k;
    cin >> s >> k;

    // Write your solution here.
    // Print "true" if every possible binary code of length k appears as
    // a substring of s, otherwise print "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.next();
        int k = sc.nextInt();

        // Write your solution here.
        // Print "true" if every possible binary code of length k appears as
        // a substring of s, otherwise print "false".
    }
}

```

**python**

```python
def main():
    s = input().strip()
    k = int(input())

    # Write your solution here.
    # Print "true" if every possible binary code of length k appears as
    # a substring of s, otherwise print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];
const k = parseInt(data[1]);

// Write your solution here.
// Print "true" if every possible binary code of length k appears as
// a substring of s, otherwise print "false".

```

## Sample test cases

**Test 1**

Input:

```
00110110
2
```

Expected output:

```
true
```
**Test 2**

Input:

```
0110
1
```

Expected output:

```
true
```
**Test 3**

Input:

```
0110
2
```

Expected output:

```
false
```

