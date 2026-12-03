# Permutation in String

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: rebuilding letter counts per window versus an incrementally-maintained sliding window count array.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/permutation-in-string  
Code editor: https://algorithmxlr8.io/solve-dsa/permutation-in-string

## 1. Problem Statement

Given two strings **s1** and **s2**, return true if s2 contains a permutation of s1 as a substring (that is, some contiguous substring of s2 uses exactly the same letters, in any order, as s1).

![](../images/permutation-in-string/1785005377458-822577330.png)

*Slide a window the size of s1 through s2, comparing letter counts at each position*

| Aspect | Detail |
|---|---|
| Input | Two strings s1 and s2 |
| Output | True if some substring of s2 is a permutation (letter-for-letter rearrangement) of s1, false otherwise |
| Goal | Find this efficiently, without generating every permutation of s1 or rebuilding letter counts for every window |
| Constraints | 1 <= s1.length, s2.length <= 10^4; s1 and s2 consist of lowercase English letters only |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A "permutation" of s1 is any substring with the SAME LETTER COUNTS, in any order | Compare letter frequency counts directly, rather than generating actual permutations |
| Any qualifying substring has a FIXED length (the length of s1) | A fixed-size sliding window, the same shape as Maximum Average Subarray I |
| Every window shares most of its characters with its neighbor | Update the running letter-count array incrementally instead of rebuilding it for every window |

---

## 3. Understand the Problem

Given two strings s1 and s2, determine whether s2 contains any substring that is a permutation of s1, meaning it uses the exact same letters, the same number of times each, just possibly in a different order.

> **Analogy: Searching for an Anagram Hidden in a Longer Text**
> 
> Like sliding a same-size viewing window through a long passage of text, checking at each position whether the letters visible through the window are exactly a rearrangement of a target word, regardless of their order.

![](../images/permutation-in-string/1785005379284-283188902.png)

*Slide a same-size window through the text, checking for matching letter counts at each position*

---

## 4. Understand with Examples

### Example: s1 = "ab", s2 = "eidbaooo"

| Step | Result | Why |
|---|---|---|
| The substring "ba" (indices 3-4 of s2) | a permutation of "ab" | It uses exactly one a and one b, just in reverse order |
| Answer | true | A qualifying substring was found |

### Example: s1 = "ab", s2 = "eidboaoo"

No two-character substring of s2 uses exactly one a and one b together; the a and b in s2 are never adjacent, so no permutation of s1 appears, giving an answer of false.

### Edge case: s1 is longer than s2

If s1 is longer than s2, no substring of s2 could ever be long enough to be a permutation of s1, so the answer is immediately false.

---

## 5. How Should We Think?

Before generating every permutation of s1 (which grows factorially with its length) or rebuilding letter counts for every window from scratch, notice that "is a permutation" is really just "has identical letter counts".

> 💡 **Building the Intuition**
> 
> Observation 1: Two strings of the same length are permutations of each other exactly when they have identical counts of every letter, regardless of order.  
>   
> Observation 2: This means checking for a permutation of s1 inside s2 reduces to checking every substring of s2 with length equal to s1 for matching letter counts, a fixed-size sliding window problem.  
>   
> Observation 3: Maintain a running count of letters in the current window, updated the same way any fixed-size window updates: add the entering character, remove the leaving character once the window exceeds size len(s1).  
>   
> Observation 4: At every fully-formed window, compare its letter-count array directly against s1's own letter-count array; if they match exactly, a permutation has been found.  
>   
> Reframing "is this a permutation" as "do these two count arrays match" turns an otherwise combinatorial-looking problem into a straightforward fixed-size sliding window comparison.

This "compare letter-count arrays instead of generating actual permutations" reframing is the single most important idea here.

---

## 6. Brute Force Solution

For every possible window of s2 with length equal to s1, build its letter counts from scratch and compare them directly against s1's own letter counts.

### Step by step algorithm

- Precompute the letter counts of s1 once.
- For every possible starting position in s2, build the letter counts of that window directly, and compare it against s1's counts.

**python**

```python
def check_inclusion(s1, s2):
    from collections import Counter
    need = Counter(s1)
    k = len(s1)
    for start in range(len(s2) - k + 1):
        window = Counter(s2[start:start + k])                            # rebuild the letter counts for this window from scratch
        if window == need:
            return True
    return False


if __name__ == "__main__":
    print(check_inclusion("ab", "eidbaooo"))
```

**java**

```java
import java.util.*;

public class Main {
    boolean checkInclusion(String s1, String s2) {
        int k = s1.length();
        int[] need = new int[26];
        for (char c : s1.toCharArray()) need[c - 'a']++;
        for (int start = 0; start <= s2.length() - k; start++) {
            int[] window = new int[26];
            for (int i = start; i < start + k; i++) {
                window[s2.charAt(i) - 'a']++;                                    // rebuild the letter counts for this window from scratch
            }
            if (Arrays.equals(need, window)) return true;
        }
        return false;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.checkInclusion("ab", "eidbaooo"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool checkInclusion(string s1, string s2) {
    int k = (int)s1.size();
    vector<int> need(26, 0);
    for (char c : s1) need[c - 'a']++;
    for (int start = 0; start <= (int)s2.size() - k; start++) {
        vector<int> window(26, 0);
        for (int i = start; i < start + k; i++) {
            window[s2[i] - 'a']++;                                            // rebuild the letter counts for this window from scratch
        }
        if (window == need) return true;
    }
    return false;
}

int main() {
    cout << (checkInclusion("ab", "eidbaooo") ? "true" : "false") << endl;
    return 0;
}
```

### Why the code is written this way

- need is computed exactly once, outside the main loop, since s1 itself never changes.
- A fresh window count is built for every starting position, since each window's letters need to be counted independently.
- The function returns true the moment a match is found, without needing to check any remaining windows.

---

## 7. Analyze the Brute Force

Every window's true letter counts are computed directly, so a matching permutation, if one exists, is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n * m), where n is the length of s2 and m is the length of s1, since each of the roughly n windows rebuilds its counts from m characters.  
> **Space:** O(1) extra, since only 26 possible letters are ever tracked.

**Limitation:** rebuilding letter counts from scratch for every one of the roughly n windows repeats almost all of the same counting across neighboring windows, since they share m-1 characters.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rebuilds the entire window's letter counts from scratch for every position, discarding almost all of that work between neighboring windows that share m-1 characters. Instead, maintain a running letter-count array for the window, updated incrementally as it slides: add the entering character's count, remove the leaving character's count. Compare this running count array against s1's own count array at every fully-formed window, turning each comparison into a fixed 26-length array check instead of an O(m) rebuild.

Precompute s1's letter counts once. Slide a window of length equal to s1 across s2, maintaining its letter counts incrementally. At every fully-formed window, compare its counts directly against s1's counts; a match means a permutation has been found.

---

## 9. Optimized Solution

Maintain the window's letter counts incrementally, comparing them against s1's counts at every fully-formed window.

### Dry run for s1 = "ab", s2 = "eidbaooo"

| Window (in s2) | Letter counts | Matches "ab"'s counts (a:1, b:1)? | Why |
|---|---|---|---|
| "ei" | e:1, i:1 | No | Neither a nor b appears at all |
| "id" | i:1, d:1 | No | Neither a nor b appears at all |
| "db" | d:1, b:1 | No | b appears once, but a is missing entirely |
| "ba" | b:1, a:1 | Yes | Exactly one a and one b, matching "ab"'s own counts |

**python**

```python
def check_inclusion(s1, s2):
    k = len(s1)
    if k > len(s2):
        return False
    need = [0] * 26
    window = [0] * 26
    for c in s1:
        need[ord(c) - ord('a')] += 1
    for i in range(len(s2)):
        window[ord(s2[i]) - ord('a')] += 1                                # add the entering character
        if i >= k:
            window[ord(s2[i - k]) - ord('a')] -= 1                          # remove the character leaving the window
        if i >= k - 1 and window == need:                                   # window is full size AND letter counts match exactly
            return True
    return False


if __name__ == "__main__":
    print(check_inclusion("ab", "eidbaooo"))
```

**java**

```java
import java.util.*;

public class Main {
    boolean checkInclusion(String s1, String s2) {
        int k = s1.length();
        if (k > s2.length()) return false;
        int[] need = new int[26];
        int[] window = new int[26];
        for (char c : s1.toCharArray()) need[c - 'a']++;
        for (int i = 0; i < s2.length(); i++) {
            window[s2.charAt(i) - 'a']++;                                        // add the entering character
            if (i >= k) window[s2.charAt(i - k) - 'a']--;                          // remove the character leaving the window
            if (i >= k - 1 && Arrays.equals(need, window)) {                        // window is full size AND letter counts match exactly
                return true;
            }
        }
        return false;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.checkInclusion("ab", "eidbaooo"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool checkInclusion(string s1, string s2) {
    int k = (int)s1.size();
    if (k > (int)s2.size()) return false;
    vector<int> need(26, 0), window(26, 0);
    for (char c : s1) need[c - 'a']++;
    for (int i = 0; i < (int)s2.size(); i++) {
        window[s2[i] - 'a']++;                                                 // add the entering character
        if (i >= k) window[s2[i - k] - 'a']--;                                   // remove the character leaving the window
        if (i >= k - 1 && window == need) {                                       // window is full size AND letter counts match exactly
            return true;
        }
    }
    return false;
}

int main() {
    cout << (checkInclusion("ab", "eidbaooo") ? "true" : "false") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass, since each character of s2 is added and removed from the window at most once.  
> **Space:** O(1) extra, since only 26 possible letters are ever tracked.

### Why This Works

Two strings of the same length are permutations of each other precisely when their letter-count arrays are identical, regardless of the order the letters appear in. Maintaining the window's letter counts incrementally, the same way any fixed-size sliding window updates, means every fully-formed window's count array is always accurate, and comparing it directly to s1's own fixed count array correctly detects a permutation the instant one appears.

| Case | What happens |
|---|---|
| Window's counts exactly match s1's counts | A permutation of s1 has been found; return true immediately |
| Window's counts differ from s1's counts | Not a permutation; continue sliding |

### Code walkthrough

- need is built once from s1, before the main loop, and never changes.
- window is updated every time the sliding window moves: incrementing the entering character's count, decrementing the leaving character's count once the window exceeds its target size.
- The comparison between window and need only happens once the window has reached its full size, guarded by the index check.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (rebuild counts per window) | O(n * m) | O(1) extra | Repeats almost all counting across overlapping neighboring windows |
| Optimized (incremental sliding window counts) | O(n) | O(1) extra | A single pass; each new window's counts derived from the previous one in O(1) |

---

## 11. Key Takeaways

The key reframing, "checking for a permutation is the same as comparing letter-count arrays", turns what looks like a combinatorial problem into a standard fixed-size sliding window comparison.

### Common mistakes

- Trying to actually generate or check every permutation of s1 directly, which grows factorially and is far too slow.
- Rebuilding the window's letter counts from scratch on every slide instead of updating them incrementally.
- Forgetting the early-exit check for when s1 is longer than s2, which can never have a match.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| s1 is longer than s2 | Immediately false, since no substring of s2 could be long enough |
| s1 and s2 are identical | True, since the whole string is trivially a permutation of itself |

### Interview tips

- State the "permutation equals matching letter counts" reframing explicitly and early, since it is the entire insight needed to solve this efficiently.

> **If The Interviewer Says This, Think This**
> 
> "Does one string contain a rearrangement (anagram/permutation) of another as a substring" points toward comparing fixed-size sliding window letter counts, not generating actual permutations.

### Interview Follow-up Questions

- How would you find ALL starting indices where a permutation of s1 occurs in s2, not just whether one exists? Continue the sliding window past the first match, collecting every qualifying starting index instead of returning immediately.
- What if the alphabet were much larger than 26 letters, such as full Unicode? A hash map instead of a fixed-size array would be needed to track counts, though the sliding window logic itself stays the same.
- How would you adapt this to check for a permutation match allowing up to some number of mismatched letters? This becomes more like Longest Repeating Character Replacement, tracking a tolerance for mismatched counts instead of requiring an exact match.

### Pattern Connections

- Directly reuses the fixed-size sliding window technique from Maximum Average Subarray I, comparing letter-count arrays instead of tracking a sum.
- The same "compare frequency arrays for an exact anagram match" idea reappears in Find All Anagrams in a String, which finds every matching window instead of just the first one.

> **Complexity Summary**
> 
> Brute force: O(n * m) time, O(1) space.  
> Optimized (incremental sliding window counts): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Fixed-size sliding window, comparing letter-count arrays instead of generating permutations
- **Core Idea:** Two same-length strings are permutations of each other exactly when their letter counts match exactly
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** "Is a permutation" reframes directly into "has an identical letter-count array", avoiding any combinatorial generation
- **Interview Difficulty:** Medium
- **One-line memory trick:** Slide the window, compare letter counts, not the letters themselves

---

# Practice in the code editor

## Problem

Given two strings s1 and s2, return true if s2 contains a permutation of s1, or false otherwise.

In other words, return true if one of s1's permutations is the substring of s2.

A permutation of s1 is any rearrangement of all of its characters, using each character exactly as many times as it appears in s1. A substring is a contiguous block of characters of s2. So the answer is true exactly when some window of s2 of length s1.length has the same count of every letter as s1. If s1 is longer than s2, the answer is false.

Input format: The first line contains s1. The second line contains s2.

Output format: Print true if s2 contains a permutation of s1, otherwise print false.

## Examples

**Example 1**

```
Input:  s1 = "ab", s2 = "eidbaooo"
Output: true
```

s2 contains one permutation of s1 ("ba").
**Example 2**

```
Input:  s1 = "ab", s2 = "eidboaoo"
Output: false
```

The windows of length 2 in s2 are ei, id, db, bo, oa, ao and oo; none of them has exactly one a and one b.

## Constraints

- `1 <= s1.length, s2.length <= 10^4`
- `s1 and s2 consist of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Two strings of the same length are permutations of each other exactly when they have identical letter counts.

</details>

<details><summary>Hint 2</summary>

Precompute s1's letter counts once, then maintain a running letter-count array for a window of the same length sliding through s2.

</details>

<details><summary>Hint 3</summary>

At every fully-formed window, compare its letter counts directly against s1's; a match means a permutation was found.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s1, s2;
    cin >> s1 >> s2;

    // Write your solution here.
    // Print "true" if s2 contains a permutation of s1 as a substring,
    // otherwise print "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s1 = sc.next();
        String s2 = sc.next();

        // Write your solution here.
        // Print "true" if s2 contains a permutation of s1 as a substring,
        // otherwise print "false".
    }
}

```

**python**

```python
def main():
    s1 = input().strip()
    s2 = input().strip()

    # Write your solution here.
    # Print "true" if s2 contains a permutation of s1 as a substring,
    # otherwise print "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s1 = data[0];
const s2 = data[1];

// Write your solution here.
// Print "true" if s2 contains a permutation of s1 as a substring,
// otherwise print "false".

```

## Sample test cases

**Test 1**

Input:

```
ab
eidbaooo
```

Expected output:

```
true
```
**Test 2**

Input:

```
ab
eidboaoo
```

Expected output:

```
false
```

