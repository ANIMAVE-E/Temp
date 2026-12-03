# Repeated DNA Sequences

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: bit-manipulation, hash-table · Category: Bit Manipulation

> Brute force to optimized: hashing full 10 character strings versus a rolling 20 bit integer encoding.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/repeated-dna-sequences  
Code editor: https://algorithmxlr8.io/solve-dsa/repeated-dna-sequences

## 1. Problem Statement

Given a string **s** made only of the letters A, C, G, and T, return every 10 letter long substring that occurs more than once in s.

![](../images/repeated-dna-sequences/1784883340069-747980151.png)

*A rolling 20-bit encoding lets each 10-letter window be compared as one small integer*

| Aspect | Detail |
|---|---|
| Input | s, a string over the fixed alphabet {A, C, G, T} |
| Output | Every distinct 10-character substring that appears more than once in s |
| Goal | Scan every length-10 window and detect the ones that repeat, without redundant work |
| Constraints | 0 <= s.length <= 100000, s consists only of the characters A, C, G, T |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Only 4 possible characters (A, C, G, T) | A small, fixed alphabet: each character fits in just 2 bits |
| A fixed-length window (10 characters) slides across the string | Rolling encoding over a sliding window, updating in O(1) per step |
| Need to detect repeated windows efficiently | Hash map keyed by a compact integer encoding instead of the raw substring |

---

## 3. Understand the Problem

Given a string **s** made only of the letters A, C, G, and T, return every 10 letter long substring that occurs more than once in s.

> **Analogy: Spotting Repeated Genetic Fragments**
> 
> Like scanning a long strand of DNA, written using only 4 possible letters, for any exact 10 letter fragment that shows up more than once somewhere along the strand.

![](../images/repeated-dna-sequences/1784710949411-110519476.png)

*Find every 10 letter window built from A, C, G, T that repeats somewhere else in the string*

---

## 4. Understand with Examples

### Example: s = "AAAAACCCCCAAAAACCCCCCAAAAAGGGTTT"

| Step | Result | Why |
|---|---|---|
| "AAAAACCCCC" appears starting at more than one position | a repeated sequence | The same 10-letter window shows up again later in the string, at a different starting index |
| "CCCCCAAAAA" also appears starting at more than one position | another repeated sequence | This window also recurs elsewhere, independently of the first one |
| Answer | ["AAAAACCCCC", "CCCCCAAAAA"] | Only windows seen more than once are reported; windows seen exactly once are ignored |

### Example: s = "AAAAAAAAAAAAA"

| Step | Result | Why |
|---|---|---|
| "AAAAAAAAAA" (10 A characters) appears at multiple overlapping starting positions | a single distinct repeated sequence | Even though many overlapping windows are identical, the same 10-character string is only reported once |
| Answer | ["AAAAAAAAAA"] | Deduplication happens naturally, since the result only lists distinct sequences, not every occurrence |

### Edge case: s shorter than 10 characters

If the string has fewer than 10 characters, no 10 letter window can even be formed, so the answer is an **empty list**.

---

## 5. How Should We Think?

Before jumping straight to a hash map of raw substrings, notice what makes this particular string special: it is built from only 4 distinct letters, not the full alphabet.

> 💡 **Building the Intuition**
> 
> Observation 1: A hash map keyed by the actual 10-character substring works correctly, but hashing and comparing full strings at every one of the roughly n positions is real, avoidable work.  
>   
> Observation 2: Since there are only 4 possible letters, each letter can be represented with exactly 2 bits (00, 01, 10, 11), because 2 bits can distinguish exactly 4 values.  
>   
> Observation 3: A 10-character window therefore fits entirely inside 20 bits, a single small integer, instead of a 10-character string object.  
>   
> Observation 4: Moving the window forward by one character does not require rebuilding the encoding from scratch: shifting the old encoding left by 2 bits, masking off anything beyond 20 bits, and OR-ing in the new character's 2-bit code produces the new window's encoding directly from the old one.  
>   
> Whenever a string problem restricts the alphabet to a small, fixed set of characters, think about packing each character into a few bits and rolling that encoding across the window instead of hashing substrings directly.

This turns an O(n) algorithm with a heavy per-position constant factor, string hashing, into an O(n) algorithm with a light one, integer arithmetic, without changing the overall number of positions visited.

---

## 6. Brute Force Solution

For every window of exactly 10 characters, extract it as a string and count how many times each distinct 10 character string appears using a hash map keyed by the string itself.

### Step by step algorithm

- For every starting position where a 10 character window fits, extract that substring.
- Count how many times each distinct substring is seen using a hash map.
- Return every substring whose count is more than 1.

**python**

```python
def find_repeated_dna_sequences(s):
    counts = {}
    n = len(s)
    for i in range(n - 9):
        window = s[i:i + 10]                                     # extract and hash the full 10 character string
        counts[window] = counts.get(window, 0) + 1
    return [seq for seq, count in counts.items() if count > 1]


if __name__ == "__main__":
    print(find_repeated_dna_sequences("AAAAACCCCCAAAAACCCCCCAAAAAGGGTTT"))
```

**java**

```java
import java.util.*;

public class Main {
    List<String> findRepeatedDnaSequences(String s) {
        Map<String, Integer> counts = new HashMap<>();
        int n = s.length();
        for (int i = 0; i <= n - 10; i++) {
            String window = s.substring(i, i + 10);                    // extract and hash the full 10 character string
            counts.put(window, counts.getOrDefault(window, 0) + 1);
        }
        List<String> result = new ArrayList<>();
        for (Map.Entry<String, Integer> entry : counts.entrySet()) {
            if (entry.getValue() > 1) result.add(entry.getKey());
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.findRepeatedDnaSequences("AAAAACCCCCAAAAACCCCCCAAAAAGGGTTT"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> findRepeatedDnaSequences(string s) {
    unordered_map<string, int> counts;
    int n = (int)s.size();
    for (int i = 0; i <= n - 10; i++) {
        string window = s.substr(i, 10);                             // extract and hash the full 10 character string
        counts[window]++;
    }
    vector<string> result;
    for (auto& entry : counts) {
        if (entry.second > 1) result.push_back(entry.first);
    }
    return result;
}

int main() {
    vector<string> result = findRepeatedDnaSequences("AAAAACCCCCAAAAACCCCCCAAAAAGGGTTT");
    for (auto& seq : result) cout << seq << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- The loop runs from i = 0 up to n - 10 inclusive (range(n - 9) in Python), exactly the number of positions where a full 10-character window still fits inside the string.
- counts.get(window, 0) + 1 / getOrDefault(window, 0) + 1 safely increments a count that may not exist yet, without a separate existence check.
- The final filter for count greater than 1 is applied only after every window in the string has been counted, since a window's true total count is only known once the entire string has been scanned.

---

## 7. Analyze the Brute Force

Every 10 character window is directly counted, so every genuinely repeated sequence is correctly found.

> **Time and Space Complexity**
> 
> **Time:** O(n), but with a real constant factor cost for hashing and comparing full 10 character strings at every position.  
> **Space:** O(n), for the map of full string keys.

**Limitation:** since each character can only ever be one of 4 possible letters, hashing and storing full 10 character strings is wasteful when each 10 character window could instead be packed into a single small integer.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force already makes exactly one pass over the string, so the number of windows examined cannot be reduced, every window must be looked at once. What can change is the cost paid per window. Extracting and hashing a fresh 10-character string at every position repeats work: 9 of the 10 characters in each window were already part of the previous window. If each character is represented as 2 bits instead of a full character, the previous window's 20-bit encoding can be reused directly: shift it left to make room, mask to keep only the lowest 20 bits, and OR in the 2 bits for the one new character entering the window. The one character that falls off the back of the window is automatically discarded, since it no longer fits inside the 20-bit mask. This turns a full rehash at every position into 3 cheap integer operations.

Encode each of the 4 possible letters as a 2 bit code, so any 10 character window fits entirely into a 20 bit integer. Instead of extracting a new substring at every position, maintain this integer encoding as a rolling value: shift it left by 2 bits, mask it down to the lowest 20 bits, and OR in the new character's 2 bit code, dropping the previous encoding's oldest character automatically. Use a hash map keyed by this integer instead of by string, which is faster to hash and compare.

---

## 9. Optimized Solution

Roll a 20 bit integer encoding forward one character at a time, using it as the hash map key instead of a full string.

### Dry run for the first few characters of s = "AAAAACCCCCAAAAACCCCCCAAAAAGGGTTT"

| Step | Result | Why |
|---|---|---|
| Encode A as 00, C as 01 | each character maps to 2 bits | 4 letters need only 2 bits, since 2 bits can distinguish exactly 4 values |
| Build the first 10 character window's encoding directly | a single 20 bit integer represents "AAAAACCCCC" | 10 characters times 2 bits each packs exactly into 20 bits |
| Roll forward one character: shift left 2, mask to 20 bits, OR in the next character's code | the encoding for the next window, without rebuilding from scratch | The mask discards the oldest character's bits once they fall outside the 20-bit window, so the encoding always reflects exactly the current window |

![](../images/repeated-dna-sequences/1784710952972-482947257.png)

*Optimized: roll a 20 bit integer encoding forward instead of rehashing full 10 character strings*

**python**

```python
def find_repeated_dna_sequences(s):
    n = len(s)
    if n < 10:
        return []
    code = {'A': 0, 'C': 1, 'G': 2, 'T': 3}
    mask = (1 << 20) - 1
    encoding = 0
    for i in range(9):
        encoding = (encoding << 2) | code[s[i]]                  # build the first 9 characters' encoding
    counts = {}
    result = []
    for i in range(9, n):
        encoding = ((encoding << 2) | code[s[i]]) & mask            # roll the window forward by one character
        counts[encoding] = counts.get(encoding, 0) + 1
        if counts[encoding] == 2:
            result.append(s[i - 9:i + 1])
    return result


if __name__ == "__main__":
    print(find_repeated_dna_sequences("AAAAACCCCCAAAAACCCCCCAAAAAGGGTTT"))
```

**java**

```java
import java.util.*;

public class Main {
    List<String> findRepeatedDnaSequences(String s) {
        int n = s.length();
        List<String> result = new ArrayList<>();
        if (n < 10) return result;
        Map<Character, Integer> code = Map.of('A', 0, 'C', 1, 'G', 2, 'T', 3);
        int mask = (1 << 20) - 1;
        int encoding = 0;
        for (int i = 0; i < 9; i++) {
            encoding = (encoding << 2) | code.get(s.charAt(i));           // build the first 9 characters' encoding
        }
        Map<Integer, Integer> counts = new HashMap<>();
        for (int i = 9; i < n; i++) {
            encoding = ((encoding << 2) | code.get(s.charAt(i))) & mask;   // roll the window forward by one character
            int count = counts.getOrDefault(encoding, 0) + 1;
            counts.put(encoding, count);
            if (count == 2) result.add(s.substring(i - 9, i + 1));
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.findRepeatedDnaSequences("AAAAACCCCCAAAAACCCCCCAAAAAGGGTTT"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> findRepeatedDnaSequences(string s) {
    int n = (int)s.size();
    vector<string> result;
    if (n < 10) return result;
    unordered_map<char, int> code = {{'A',0},{'C',1},{'G',2},{'T',3}};
    int mask = (1 << 20) - 1;
    int encoding = 0;
    for (int i = 0; i < 9; i++) {
        encoding = (encoding << 2) | code[s[i]];                        // build the first 9 characters' encoding
    }
    unordered_map<int, int> counts;
    for (int i = 9; i < n; i++) {
        encoding = ((encoding << 2) | code[s[i]]) & mask;                 // roll the window forward by one character
        int count = ++counts[encoding];
        if (count == 2) result.push_back(s.substr(i - 9, 10));
    }
    return result;
}

int main() {
    vector<string> result = findRepeatedDnaSequences("AAAAACCCCCAAAAACCCCCCAAAAAGGGTTT");
    for (auto& seq : result) cout << seq << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass with constant work per character.  
> **Space:** O(n), for the map of integer encodings, though each key is now a small integer instead of a 10 character string.

### Why This Works

Because the mask keeps only the lowest 20 bits, shifting left by 2 and OR-ing in a new 2-bit code both adds the newest character and automatically drops the character that is no longer part of the current 10-character window, so the encoding at any moment corresponds to exactly one specific window, with no ambiguity between different windows.

| Bit range | Represents |
|---|---|
| Bits 18-19 (most significant) | The oldest character still inside the current window |
| Bits 0-1 (least significant) | The newest character just added to the window |
| Every value from 0 to 2^20 minus 1 | One unique combination of 10 characters from the 4-letter alphabet |

### Code walkthrough

- The first 9 characters are encoded once before the main loop, building a partial 20-bit value covering everything except the last character of the very first window.
- Inside the main loop, each new character s[i] contributes its own 2-bit code through encoding << 2 | code[s[i]], immediately followed by masking with & mask to discard any bits beyond position 19.
- counts[encoding] is incremented every time a window's encoding is seen, and a substring is only added to the result the moment its count first reaches exactly 2, so it is reported once even if it recurs many more times afterward.
- s[i - 9:i + 1] / s.substring(i - 9, i + 1) / s.substr(i - 9, 10) reconstructs the actual 10-character substring for the result, since the integer encoding itself is only used internally for fast comparison.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (hash map of substrings) | O(n) | O(n) | Linear passes, but with a real per-position cost for hashing and comparing full 10-character strings |
| Optimized (rolling 20-bit encoding) | O(n) | O(n) | Same linear pass count, but each step does small integer arithmetic instead of string hashing |

---

## 11. Key Takeaways

Encoding a fixed size window over a small alphabet as a rolling integer, instead of repeatedly hashing full substrings, is a recurring bit manipulation trick whenever the underlying alphabet is small enough to fit a few bits per character.

### Common mistakes

- Forgetting to mask the rolling encoding down to exactly 20 bits after each shift: without the mask, stale higher bits from characters long past the current window silently corrupt the encoding, making two genuinely identical windows compare as different.
- Adding a substring to the result more than once: checking for count greater than 1 on every occurrence after the second would append the same string repeatedly, which is why the check must be for the count equaling exactly 2, the one moment it first becomes a repeat.
- Assuming this rolling-encoding trick is safe for any alphabet size or window length without rechecking the bit width: a wider alphabet or a longer window can silently overflow the integer type used for the encoding.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| s shorter than 10 characters | No 10-character window can be formed, so the answer is an empty list |
| A string made of a single repeated letter | Many overlapping windows are identical; they all collapse into one reported sequence instead of being listed multiple times |

### Interview tips

- Mention explicitly why 2 bits per character is enough here (there are only 4 possible letters, and 2 bits can represent exactly 4 distinct values), since recognizing the fit between alphabet size and bits used is the core insight.

> **If The Interviewer Says This, Think This**
> 
> "String problem, but the alphabet is tiny, just a handful of distinct characters" points toward packing each character into a fixed number of bits and rolling that encoding across a sliding window, instead of hashing raw substrings.

### Interview Follow-up Questions

- What if the window length were variable instead of fixed at 10? A rolling encoding still works, but the mask width must change with the window length, and techniques like polynomial rolling hashes generalize better to arbitrary lengths.
- What if the alphabet had more than 4 letters, say 26 for the full alphabet? More bits per character are needed, 5 bits comfortably covers 26 letters, so the encoding no longer fits as tightly, and true string hashing may become more practical again.
- How would you return the actual starting positions of each repeat, not just the sequences themselves? Store a list of indices per encoding in the map instead of just a running count.

### Pattern Connections

- Same rolling-window bit-packing idea as Rabin-Karp style rolling hashes, just using exact bit-packing instead of a modular hash function, since the alphabet size here is small enough to pack exactly.
- Same "small alphabet means few bits per symbol" insight used in problems like counting distinct characters with a bitmask, or comparing text windows for equality in O(1) after preprocessing.

> **Complexity Summary**
> 
> Brute force: O(n) time with a real constant factor for string hashing, O(n) space for string keys.  
> Optimized (rolling 20 bit encoding): O(n) time, O(n) space, with smaller and faster integer keys.

---

## 12. Final Summary

- **Pattern:** Rolling bitmask encoding of a fixed-size window over a small alphabet
- **Core Idea:** Pack each of the 4 possible characters into 2 bits so a 10-character window fits in a 20-bit integer, then roll it forward in O(1) per step
- **Time:** O(n)
- **Space:** O(n) for the map of encodings, the same asymptotic space as the brute force
- **Most Important Observation:** A small, fixed alphabet lets a fixed-length window be represented as one small integer instead of a string, making comparisons and hashing far cheaper
- **Interview Difficulty:** Medium
- **One-line memory trick:** 4 letters, 2 bits each, roll the window like a bitmask odometer

---

# Practice in the code editor

## Problem

The DNA sequence is composed of a series of nucleotides abbreviated as 'A', 'C', 'G', and 'T'.

For example, "ACGAATTCCG" is a DNA sequence.

When studying DNA, it is useful to identify repeated sequences within the DNA. Given a string s that represents a DNA sequence, return all the 10-letter-long sequences (substrings) that occur more than once in a DNA molecule.

Every substring of length exactly 10 counts, and occurrences may overlap (for example in "AAAAAAAAAAA" the substring "AAAAAAAAAA" starts at index 0 and at index 1). A sequence that occurs three or more times is still reported only once. If s is shorter than 11 characters, or no 10-letter sequence repeats, the answer is empty.

LeetCode accepts the answer in any order. Here the order is fixed: scan the start positions from left to right, and report a sequence at the moment its second occurrence is found.

Input format: a single line containing s.

Output format: print each repeated sequence on its own line, in the order described above. If there is none, print nothing.

## Examples

**Example 1**

```
Input:  s = "AAAAACCCCCAAAAACCCCCCAAAAAGGGTTT"
Output: ["AAAAACCCCC","CCCCCAAAAA"]
```

"AAAAACCCCC" starts at indices 0 and 10, and "CCCCCAAAAA" starts at indices 5 and 15. The second occurrence of "AAAAACCCCC" (index 10) is found before that of "CCCCCAAAAA" (index 15), so it is printed first.

## Constraints

- `1 <= s.length <= 10^5`
- `s[i] is either 'A', 'C', 'G', or 'T'`

## Hints

<details><summary>Hint 1</summary>

Slide a window of exactly 10 characters across s, one position at a time, and keep track of how many times each distinct window has been seen so far.

</details>

<details><summary>Hint 2</summary>

Use a hash map from substring to occurrence count; whenever a substring's count reaches exactly 2, that's the moment to report it (not on the third, fourth, or later occurrence, to avoid duplicate reporting).

</details>

<details><summary>Hint 3</summary>

Since there are only 4 possible letters, each 10-letter window can also be encoded as a compact bit pattern (2 bits per letter) instead of storing the raw substring, which can speed up the hash map operations for very long inputs.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    cin >> s;

    // Write your solution here.
    // Print every distinct 10-letter substring of s that occurs more than
    // once, one per line, in the order each one's SECOND occurrence is found.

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

        // Write your solution here.
        // Print every distinct 10-letter substring of s that occurs more than
        // once, one per line, in the order each one's SECOND occurrence is found.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print every distinct 10-letter substring of s that occurs more than
    # once, one per line, in the order each one's SECOND occurrence is found.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print every distinct 10-letter substring of s that occurs more than
// once, one per line, in the order each one's SECOND occurrence is found.

```

## Sample test cases

**Test 1**

Input:

```
AAAAACCCCCAAAAACCCCCCAAAAAGGGTTT
```

Expected output:

```
AAAAACCCCC
CCCCCAAAAA
```

