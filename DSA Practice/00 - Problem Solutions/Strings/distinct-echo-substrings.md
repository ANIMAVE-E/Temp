# Distinct Echo Substrings

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: strings · Category: Strings

> Brute force to optimized: comparing every half directly versus a precomputed rolling hash for O(1) half comparisons.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/distinct-echo-substrings  
Code editor: https://algorithmxlr8.io/solve-dsa/distinct-echo-substrings

## 1. Problem Statement

**Problem Summary:** Given a string text, return the number of distinct substrings that are an "echo" substring, meaning the substring can be written as some string A concatenated with itself (A plus A), such as "abcabc" being "abc" plus "abc".

![](../images/distinct-echo-substrings/1784803394279-546966279.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Count the distinct substrings of text that split exactly in half into two identical pieces. |
| Input | text, a string of length n consisting of lowercase English letters. |
| Output | A single integer, the count of distinct echo substrings. |
| Constraints | 1 <= text.length <= 2000. |
| Requirements | Only distinct substring values count once, even if the same value appears as an echo at multiple starting positions. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A precomputed rolling hash over the whole string, turning every half-versus-half comparison into an O(1) lookup. |
| Difficulty | Advanced |
| Tags | Strings |
| Interview Focus | Recognizing that the same rolling hash technique used for substring search can compare two arbitrary substrings against each other, not just a window against a fixed pattern. |

---

## 3. Understand the Problem

Given a string **text**, return the number of distinct substrings that are an "echo" substring, meaning the substring can be written as some string A concatenated with itself (A plus A), such as "abcabc" being "abc" plus "abc".

> **Analogy: Spotting a Phrase Immediately Repeated Back to Back**
> 
> Like scanning a long string of letters for every distinct stretch where a shorter phrase is immediately followed by an exact repeat of itself, the way "hoho" is just "ho" said twice in a row.

![](../images/distinct-echo-substrings/1784709800045-706429618.png)

*An echo substring splits exactly in half into two identical pieces*

---

## 4. Understand with Examples

### Example: text = "abcabcabc"

| Echo substring | Split into two identical halves | Why |
|---|---|---|
| "abcabc" (indices 0 to 5) | "abc" plus "abc" | both halves are exactly "abc" |
| "bcabca" (indices 1 to 6) | "bca" plus "bca" | both halves are exactly "bca" |
| "cabcab" (indices 2 to 7) | "cab" plus "cab" | both halves are exactly "cab" |

### Example: text = "leetcodeleetcode"

| Step | Result | Why |
|---|---|---|
| Only 2 distinct even length substrings split into two matching halves | others either are not the right length or the halves differ | the whole string itself splits into "leetcode" plus "leetcode", and one other distinct echo also exists |
| Answer | 2 | exactly two distinct substrings satisfy the echo condition |

### Edge case: text with no repeated adjacent structure at all, like "abcdef"

No substring of this text can be split into two identical halves, so the answer is **0**.

---

## 5. How Should We Think?

It helps to ask whether comparing two halves of a substring really requires walking through every character each time.

> 💡 **How Should We Think?**
> 
> Observation 1: The brute force checks every possible even length substring, splits it exactly in half, and compares the two halves character by character, which costs up to O(n) per candidate on top of O(n squared) candidates.  
>   
> Observation 2: Find the Index of the First Occurrence in a String already showed that a rolling hash, precomputed once over the whole string, lets any substring's hash be retrieved in O(1), the same tool used there to compare a sliding window against a fixed pattern.  
>   
> Observation 3: That same precomputed hash can just as easily compare two arbitrary substrings against each other, here, the two halves of a candidate echo, turning each half-versus-half comparison into a single O(1) hash comparison instead of a full character scan.  
>   
> Observation 4: Exactly as with substring search, a hash match is only a candidate, so a direct character comparison is still required afterward to rule out a coincidental collision, confirmed by tracing text equal to "abcabcabc", where the candidate at indices 0 to 5 has its two halves' hashes match instantly, gets verified directly, and correctly contributes to the final count of 3 distinct echo substrings.

Recognizing that a rolling hash can compare any two substrings against each other, not just a sliding window against a fixed pattern, is what turns an O(n) per-candidate character comparison into an O(1) hash lookup.

---

## 6. Brute Force Solution

Check every possible even length substring directly, split it exactly in half, and compare the two halves character by character, keeping every distinct match in a set.

### Step by step algorithm

- For every starting position and every even length, extract the substring.
- Split it into a first half and a second half of equal length.
- Compare the two halves character by character, and if they match, add the whole substring to a set of found echoes.

**python**

```python
def distinct_echo_substrings(text):
    n = len(text)
    found = set()
    for start in range(n):
        for length in range(2, n - start + 1, 2):                   # only even lengths can possibly split evenly
            half = length // 2
            first_half = text[start:start + half]
            second_half = text[start + half:start + length]
            if first_half == second_half:                              # direct character by character comparison
                found.add(text[start:start + length])
    return len(found)


if __name__ == "__main__":
    text = "abcabcabc"
    print(distinct_echo_substrings(text))
```

**java**

```java
import java.util.*;

public class Main {
    int distinctEchoSubstrings(String text) {
        int n = text.length();
        Set<String> found = new HashSet<>();
        for (int start = 0; start < n; start++) {
            for (int length = 2; start + length <= n; length += 2) {       // only even lengths can possibly split evenly
                int half = length / 2;
                String firstHalf = text.substring(start, start + half);
                String secondHalf = text.substring(start + half, start + length);
                if (firstHalf.equals(secondHalf)) {                            // direct character by character comparison
                    found.add(text.substring(start, start + length));
                }
            }
        }
        return found.size();
    }

    public static void main(String[] args) {
        String text = "abcabcabc";
        Main solution = new Main();
        System.out.println(solution.distinctEchoSubstrings(text));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int distinctEchoSubstrings(string text) {
    int n = (int)text.size();
    unordered_set<string> found;
    for (int start = 0; start < n; start++) {
        for (int length = 2; start + length <= n; length += 2) {         // only even lengths can possibly split evenly
            int half = length / 2;
            string firstHalf = text.substr(start, half);
            string secondHalf = text.substr(start + half, half);
            if (firstHalf == secondHalf) {                                   // direct character by character comparison
                found.insert(text.substr(start, length));
            }
        }
    }
    return (int)found.size();
}

int main() {
    string text = "abcabcabc";
    cout << distinctEchoSubstrings(text) << endl;
    return 0;
}
```

### Why the code is written this way

- Only even lengths are ever tried, since an odd length substring can never split into two equal, non empty halves.
- Each candidate's two halves are compared directly for equality, which correctly identifies genuine echo substrings.
- A set is used to store found echoes, since it naturally collapses duplicate values found at different starting positions.

---

## 7. Analyze the Brute Force

Every possible even length substring is directly split and compared, so every genuine echo substring is correctly found, and the set naturally handles distinctness.

> **Time and Space Complexity**
> 
> **Time:** O(n cubed), for O(n squared) candidate substrings, each requiring up to O(n) to compare its two halves.  
> **Space:** O(n squared), for the set of found substrings in the worst case.

**Limitation:** comparing the two halves character by character every single time is expensive, when a single precomputed hash of the whole string could compare any two substrings of the same length in constant time instead.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: comparing two halves character by character for every one of the O(n squared) candidate substrings adds an extra O(n) factor that a lookup could avoid entirely.  
>   
> What a precomputed rolling hash fixes: once built, the hash of any substring can be retrieved in O(1), so comparing two substrings becomes a single number comparison instead of a full character scan.  
>   
> What still has to be checked after a hash match: a direct character comparison, since a hash match alone does not rule out a coincidental collision between two different substrings.  
>   
> The core idea: precompute the hash array once, compare each candidate's two halves in O(1), and verify directly only when the hashes actually match.

Precompute a rolling polynomial hash prefix array for the entire text once, which allows the hash of any substring to be computed in constant time from the prefix hashes. Then, for every candidate even length substring, compare the hash of its first half against the hash of its second half in O(1), only falling back to a direct character comparison on a hash match, to guard against a rare hash collision.

---

## 9. Optimized Solution

A precomputed prefix hash array turns each half comparison into a constant time hash comparison.

### Dry run for text = "abcabcabc", checking the substring at indices 0 to 5 ("abcabc")

| Step | Result |
|---|---|
| Hash of first half "abc" (indices 0 to 2) | computed in O(1) from the prefix hash array |
| Hash of second half "abc" (indices 3 to 5) | computed in O(1) from the prefix hash array |
| Hashes match | confirm with a direct character comparison to rule out a collision, then record it |

![](../images/distinct-echo-substrings/1784709801977-372501276.png)

*Optimized: a precomputed prefix hash array turns each half comparison into O(1)*

**python**

```python
def distinct_echo_substrings(text):
    n = len(text)
    base, mod = 131, (1 << 61) - 1
    prefix_hash = [0] * (n + 1)
    power = [1] * (n + 1)
    for i in range(n):
        prefix_hash[i + 1] = (prefix_hash[i] * base + ord(text[i])) % mod
        power[i + 1] = (power[i] * base) % mod

    def get_hash(l, r):                                              # hash of text[l:r], computed in O(1)
        return (prefix_hash[r] - prefix_hash[l] * power[r - l]) % mod

    found = set()
    for start in range(n):
        for length in range(2, n - start + 1, 2):
            half = length // 2
            if get_hash(start, start + half) == get_hash(start + half, start + length):
                if text[start:start + half] == text[start + half:start + length]:  # verify to rule out a collision
                    found.add(text[start:start + length])
    return len(found)


if __name__ == "__main__":
    text = "abcabcabc"
    print(distinct_echo_substrings(text))
```

**java**

```java
import java.util.*;

public class Main {
    int distinctEchoSubstrings(String text) {
        int n = text.length();
        long base = 131, mod = (1L << 61) - 1;
        long[] prefixHash = new long[n + 1];
        long[] power = new long[n + 1];
        power[0] = 1;
        for (int i = 0; i < n; i++) {
            prefixHash[i + 1] = (prefixHash[i] * base + text.charAt(i)) % mod;
            power[i + 1] = (power[i] * base) % mod;
        }
        Set<String> found = new HashSet<>();
        for (int start = 0; start < n; start++) {
            for (int length = 2; start + length <= n; length += 2) {
                int half = length / 2;
                long hash1 = ((prefixHash[start + half] - prefixHash[start] * power[half]) % mod + mod) % mod;
                long hash2 = ((prefixHash[start + length] - prefixHash[start + half] * power[half]) % mod + mod) % mod;
                if (hash1 == hash2) {
                    String firstHalf = text.substring(start, start + half);
                    String secondHalf = text.substring(start + half, start + length);
                    if (firstHalf.equals(secondHalf)) {                          // verify to rule out a hash collision
                        found.add(text.substring(start, start + length));
                    }
                }
            }
        }
        return found.size();
    }

    public static void main(String[] args) {
        String text = "abcabcabc";
        Main solution = new Main();
        System.out.println(solution.distinctEchoSubstrings(text));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int distinctEchoSubstrings(string text) {
    int n = (int)text.size();
    const long long base = 131, mod = (1LL << 61) - 1;
    vector<long long> prefixHash(n + 1, 0), power(n + 1, 1);
    for (int i = 0; i < n; i++) {
        prefixHash[i + 1] = (prefixHash[i] * base + text[i]) % mod;
        power[i + 1] = (power[i] * base) % mod;
    }
    auto getHash = [&](int l, int r) {                                    // hash of text[l:r], computed in O(1)
        return ((prefixHash[r] - prefixHash[l] * power[r - l]) % mod + mod) % mod;
    };
    unordered_set<string> found;
    for (int start = 0; start < n; start++) {
        for (int length = 2; start + length <= n; length += 2) {
            int half = length / 2;
            if (getHash(start, start + half) == getHash(start + half, start + length)) {
                string firstHalf = text.substr(start, half);
                string secondHalf = text.substr(start + half, half);
                if (firstHalf == secondHalf) {                                 // verify to rule out a hash collision
                    found.insert(text.substr(start, length));
                }
            }
        }
    }
    return (int)found.size();
}

int main() {
    string text = "abcabcabc";
    cout << distinctEchoSubstrings(text) << endl;
    return 0;
}
```

### Why This Works

This works because the precomputed prefix hash array lets the hash of any substring be derived algebraically in O(1) from just two prefix values and a power of the base, so comparing two substrings' hashes correctly identifies almost every genuine match, and the follow up direct comparison guarantees correctness even in the rare case of a coincidental hash collision.

| Case | What Happens | Result |
|---|---|---|
| The two halves' hashes differ | The candidate is immediately ruled out with no character comparison at all | Non echo substrings are skipped extremely cheaply |
| The two halves' hashes match | A direct character comparison confirms the match before it is recorded | The final count is never inflated by a coincidental hash collision |

> **Time and Space Complexity**
> 
> **Time:** O(n squared) average, since each of the O(n squared) candidate substrings is now checked in O(1) with only rare direct verifications.  
> **Space:** O(n), for the prefix hash and power arrays.

---

## 10. Complexity Comparison

| Solution | Time | Space | Half Comparison Cost | Interview Recommendation |
|---|---|---|---|---|
| Brute force (direct character comparison) | O(n cubed) | O(n squared) | Up to O(n) per candidate | Correct, but far too slow for large inputs. |
| Optimized (rolling hash) | O(n squared) average | O(n) | O(1) per candidate, with rare O(n) verification | The expected answer, the standard rolling hash pattern. |

---

## 11. Key Takeaways

Precomputed rolling hashes are the standard way to turn many repeated substring comparisons into constant time lookups, at the cost of needing an occasional direct verification to guard against the small chance of a hash collision.

### Common Mistakes

- Skipping the direct character verification after a hash match, risking a false positive from a hash collision being counted as a real echo substring.
- Forgetting that only even lengths can ever split into two equal, non empty halves, and wasting time checking odd lengths.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A text made entirely of one repeated character | Produces echo substrings at nearly every even length and position, testing whether distinctness is tracked correctly. |
| A very short text with fewer than 2 characters | Can have no echo substrings at all. |

### Interview Tips

Mention that achieving better than O(n squared) for this exact problem typically requires more advanced structures like a suffix automaton, which is well beyond what is expected in a standard interview setting for this problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid comparing every half character by character"**, think: a precomputed rolling hash, comparing halves in O(1).  
> If the interviewer says **"what if two different substrings hash the same"**, think: always verify a hash match with a direct character comparison before counting it.  
> If the interviewer says **"can you do better than O(n squared)"**, think: mention a suffix automaton or similar advanced structure exists, but it is well beyond what this problem typically expects.

### Interview Follow-up Questions

- Why must a hash match always be confirmed with a direct character comparison?
- Why can only even length substrings ever be echo substrings?
- How would you adapt this approach to count substrings that are three repeated copies of some string A, instead of exactly two?
- How would you return the actual echo substrings found, not just their count?
- How would this approach change if the string could be extremely long, making even O(n squared) too slow?

### Pattern Connections

- Find the Index of the First Occurrence in a String, whose rolling hash technique is reused here directly, just comparing two substrings to each other instead of a window to a fixed pattern.
- Repeated Substring Pattern and Longest Happy Prefix, other problems that reason about a string's self similarity, though those use the KMP prefix-suffix array rather than a rolling hash.
- Any problem requiring many pairwise substring comparisons, where precomputing a rolling hash once turns each comparison into an O(1) lookup instead of a fresh character scan.

> **Complexity Summary**
> 
> Brute force: O(n cubed) time, O(n squared) space. Optimized (rolling hash): O(n squared) average time, O(n) space.

---

## 12. Final Summary

- **Pattern:** a precomputed rolling hash over the whole string, turning every half-versus-half comparison into an O(1) lookup.
- **Core Idea:** the same rolling hash technique used for substring search can compare any two substrings against each other, turning an O(n) half comparison into an O(1) hash comparison, with a direct verification only when hashes actually match.
- **Time:** O(n cubed) for the brute force, O(n squared) average for the optimized approach.
- **Space:** O(n squared) for the brute force, O(n) for the optimized approach.
- **Most Important Observation:** a rolling hash is a general purpose tool for comparing any two substrings quickly, not limited to sliding a window against one fixed pattern.
- **Interview Difficulty:** the rolling hash mechanics themselves are the hard part to get exactly right; forgetting the verification step is the most common way this approach silently produces wrong answers.
- **One line memory trick:** hash each half in O(1), compare the numbers, and verify directly before counting a match.

---

# Practice in the code editor

## Problem

Return the number of distinct non-empty substrings of text that can be written as the concatenation of some string with itself, that is, it can be written as a + a where a is some non-empty string.

A substring is a contiguous block of characters of text. Such a substring is called an echo substring. For example, abcabc is an echo substring because it equals abc + abc, but abcabd is not.

Substrings are counted by their content, not by their position: if the same echo substring occurs at several places in text it is counted once. An echo substring always has an even length.

Input format: a single line with the string text.

Output format: print a single integer, the number of distinct echo substrings of text.

## Examples

**Example 1**

```
Input:  text = "abcabcabc"
Output: 3
```

The echo substrings are abcabc (abc + abc), bcabca (bca + bca) and cabcab (cab + cab). abcabc appears twice in text but is counted once.
**Example 2**

```
Input:  text = "leetcodeleetcode"
Output: 2
```

The echo substrings are ee (e + e) and leetcodeleetcode (leetcode + leetcode).
**Example 3**

```
Input:  text = "aaaa"
Output: 2
```

aa appears three times but counts once, and aaaa = aa + aa is the second one.

## Constraints

- `1 <= text.length <= 2000`
- `text has only lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

An echo substring always has an EVEN length, since it's exactly two equal halves placed back to back.

</details>

<details><summary>Hint 2</summary>

For every even length, and every starting position that length could occupy, check whether the substring's first half equals its second half.

</details>

<details><summary>Hint 3</summary>

Comparing two halves character by character every time can be slow for many candidates; a rolling hash lets you compare two halves in constant time after linear preprocessing, only falling back to a direct character comparison to rule out rare hash collisions. Keep the substrings themselves in a set to automatically deduplicate identical ones found at different positions.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string text;
    cin >> text;

    // Write your solution here.
    // Print the number of distinct substrings of text that can be written
    // as some non-empty string concatenated with itself (an "echo" string).

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String text = sc.next();

        // Write your solution here.
        // Print the number of distinct substrings of text that can be written
        // as some non-empty string concatenated with itself (an "echo" string).
    }
}

```

**python**

```python
def main():
    text = input().strip()

    # Write your solution here.
    # Print the number of distinct substrings of text that can be written
    # as some non-empty string concatenated with itself (an "echo" string).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const text = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print the number of distinct substrings of text that can be written
// as some non-empty string concatenated with itself (an "echo" string).

```

## Sample test cases

**Test 1**

Input:

```
abcabcabc
```

Expected output:

```
3
```
**Test 2**

Input:

```
leetcodeleetcode
```

Expected output:

```
2
```

