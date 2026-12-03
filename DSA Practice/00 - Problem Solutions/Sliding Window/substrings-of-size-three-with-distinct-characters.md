# Substrings of Size Three with Distinct Characters

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: rebuilding a set per window versus an incrementally-maintained frequency map for a fixed-size-3 sliding window.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/substrings-of-size-three-with-distinct-characters  
Code editor: https://algorithmxlr8.io/solve-dsa/substrings-of-size-three-with-distinct-characters

## 1. Problem Statement

A string is "good" if there are no repeated characters in it. Given a string **s**, return the number of good substrings of length 3 in s.

![](../images/substrings-of-size-three-with-distinct-characters/1785004673920-704838966.png)

*Slide a fixed-size window of 3, counting how many windows have all distinct characters*

| Aspect | Detail |
|---|---|
| Input | A string s |
| Output | The count of length-3 substrings with no repeated characters |
| Goal | Find this efficiently, checking each window's distinctness in O(1) instead of rebuilding a set every time |
| Constraints | 1 <= s.length <= 100; s consists of lowercase English letters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| The window length is FIXED at exactly 3 | A fixed-size sliding window, the same shape as Maximum Average Subarray I |
| A window only counts if it has NO repeated characters | Track a frequency count of characters currently in the window, alongside the running window |
| A window's validity depends on how many DISTINCT characters it holds | The window is valid exactly when the number of distinct tracked characters equals 3, the window's own size |

---

## 3. Understand the Problem

A string is "good" if it has no repeated characters. Given a string s, return the number of good substrings of length exactly 3.

> **Analogy: Checking Every Trio of Consecutive Letters**
> 
> Like sliding a 3-letter viewing window across a long word, and counting how many of those windows show three genuinely different letters, rather than a repeat.

![](../images/substrings-of-size-three-with-distinct-characters/1785004675817-620405545.png)

*Slide a window of 3 consecutive letters, counting the ones with no repeats*

---

## 4. Understand with Examples

### Example: s = "xyzzaz"

| Step | Result | Why |
|---|---|---|
| Windows: "xyz", "yzz", "zza", "zaz" | 3 distinct, 2 distinct, 2 distinct, 2 distinct | Only "xyz" has three genuinely different characters |
| Answer | 1 | Only one window ("xyz") qualifies as good |

### Example: s = "aababcabc"

Scanning every length-3 window of this string finds 4 windows with no repeated characters, giving an answer of 4.

### Edge case: s shorter than length 3

If s has fewer than 3 characters, there are no length-3 substrings at all, so the answer is 0.

---

## 5. How Should We Think?

Before rebuilding a fresh set for every window, notice this is the exact same fixed-size sliding window shape used in Maximum Sum of Distinct Subarrays With Length K, just with a fixed window size of 3.

> 💡 **Building the Intuition**
> 
> Observation 1: This is a fixed-size sliding window (size 3), the same shape used whenever a problem asks about every window of a specific length.  
>   
> Observation 2: A window is "good" exactly when all of its characters are distinct, meaning the number of DISTINCT characters inside it equals its own size, 3.  
>   
> Observation 3: Maintain a frequency map of characters currently in the window, updated the same way the window itself slides: add the entering character's count, remove the leaving character's count once it reaches 0.  
>   
> Observation 4: At every fully-formed window, check whether the frequency map's size (its distinct-character count) equals 3; if so, this window is good, and the counter increments.  
>   
> Maintaining a frequency map alongside a sliding window turns a validity check that would otherwise need rebuilding a fresh set every time into an O(1) size comparison per slide.

This is a direct, smaller-scale application of the same technique used for finding the best sum among distinct-element windows, just counting how many windows qualify instead of tracking a maximum sum.

---

## 6. Brute Force Solution

For every possible length-3 window, build a fresh set of its characters and check whether all three are distinct.

### Step by step algorithm

- Loop over every valid starting position for a length-3 window.
- For each window, build a set of its 3 characters, and count it as good if the set has all 3 distinct entries.

**python**

```python
def count_good_substrings(s):
    count = 0
    for i in range(len(s) - 2):
        window = s[i:i + 3]
        if len(set(window)) == 3:                                       # all three characters are distinct
            count += 1
    return count


if __name__ == "__main__":
    print(count_good_substrings("xyzzaz"))
```

**java**

```java
import java.util.*;

public class Main {
    int countGoodSubstrings(String s) {
        int count = 0;
        for (int i = 0; i + 3 <= s.length(); i++) {
            Set<Character> seen = new HashSet<>();
            for (int j = i; j < i + 3; j++) {
                seen.add(s.charAt(j));
            }
            if (seen.size() == 3) {                                              // all three characters are distinct
                count++;
            }
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.countGoodSubstrings("xyzzaz"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int countGoodSubstrings(string s) {
    int count = 0;
    for (int i = 0; i + 3 <= (int)s.size(); i++) {
        unordered_set<char> seen;
        for (int j = i; j < i + 3; j++) {
            seen.insert(s[j]);
        }
        if (seen.size() == 3) {                                                // all three characters are distinct
            count++;
        }
    }
    return count;
}

int main() {
    cout << countGoodSubstrings("xyzzaz") << endl;
    return 0;
}
```

### Why the code is written this way

- A fresh set is built for every window, since each window's distinctness needs to be checked independently.
- The window size (3) is small and fixed, so building a tiny set for each window is cheap per window, even though it repeats work across overlapping windows.
- The count only increments when the set's size matches exactly 3, meaning all three characters are genuinely different.

---

## 7. Analyze the Brute Force

Every window's true distinctness is checked directly, so the correct count is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n) overall, since the window size (3) is a small constant, making each window check O(1); this is already efficient given the fixed window size, but the underlying idea still rebuilds state per window.  
> **Space:** O(1) extra, since each temporary set holds at most 3 entries.

**Limitation:** even though the constant window size keeps this brute force fast in practice, rebuilding a fresh set for every window still repeats work that could instead be maintained incrementally, and does not generalize if the window size were larger or variable.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force rebuilds a fresh set for every single window, discarding all state between neighboring windows even though they share 2 of their 3 characters. Instead, maintain a frequency map of characters currently in the window, updated incrementally as the window slides: add the entering character, remove the leaving character once its count reaches 0. A window is good exactly when the frequency map's size (its distinct-character count) equals 3, turning the validity check into an O(1) size comparison rather than a fresh set rebuild.

Slide a window of size 3 across s, maintaining a frequency map of characters currently in the window. At every fully-formed window, check whether the frequency map has exactly 3 distinct keys; if so, increment the count of good substrings.

---

## 9. Optimized Solution

Maintain a frequency map incrementally as the window slides, checking its distinct-character count at each fully-formed window.

### Dry run for s = "xyzzaz"

| Window | Distinct count | Good? | Why |
|---|---|---|---|
| "xyz" | 3 | Yes | x, y, and z are all different characters |
| "yzz" | 2 | No | z appears twice, leaving only 2 distinct characters |
| "zza" | 2 | No | z appears twice, leaving only 2 distinct characters |
| "zaz" | 2 | No | z appears twice, leaving only 2 distinct characters |

**python**

```python
def count_good_substrings(s):
    freq = {}
    count = 0
    for i, c in enumerate(s):
        freq[c] = freq.get(c, 0) + 1
        if i >= 3:
            leaving = s[i - 3]
            freq[leaving] -= 1
            if freq[leaving] == 0:
                del freq[leaving]                                          # stop tracking a character once it's no longer in the window
        if i >= 2 and len(freq) == 3:                                      # window is full size AND all three characters are distinct
            count += 1
    return count


if __name__ == "__main__":
    print(count_good_substrings("xyzzaz"))
```

**java**

```java
import java.util.*;

public class Main {
    int countGoodSubstrings(String s) {
        Map<Character, Integer> freq = new HashMap<>();
        int count = 0;
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            freq.merge(c, 1, Integer::sum);
            if (i >= 3) {
                char leaving = s.charAt(i - 3);
                freq.merge(leaving, -1, Integer::sum);
                if (freq.get(leaving) == 0) freq.remove(leaving);                  // stop tracking a character once it's no longer in the window
            }
            if (i >= 2 && freq.size() == 3) {                                       // window is full size AND all three characters are distinct
                count++;
            }
        }
        return count;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.countGoodSubstrings("xyzzaz"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int countGoodSubstrings(string s) {
    unordered_map<char,int> freq;
    int count = 0;
    for (int i = 0; i < (int)s.size(); i++) {
        freq[s[i]]++;
        if (i >= 3) {
            char leaving = s[i - 3];
            freq[leaving]--;
            if (freq[leaving] == 0) freq.erase(leaving);                        // stop tracking a character once it's no longer in the window
        }
        if (i >= 2 && (int)freq.size() == 3) {                                  // window is full size AND all three characters are distinct
            count++;
        }
    }
    return count;
}

int main() {
    cout << countGoodSubstrings("xyzzaz") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), a single pass.  
> **Space:** O(1) extra, since the frequency map holds at most 3 entries (the lowercase alphabet bounds it further, but the window itself already caps it at 3).

### Why This Works

The frequency map tracks exactly how many times each character currently appears within the window. Its size (the number of distinct keys) can never exceed the window's length, 3, and it equals 3 precisely when every character in the window is different, since a repeated character would collapse two positions onto the same key, reducing the distinct count below 3.

| Case | Distinct count | Meaning |
|---|---|---|
| Distinct count equals 3 | All three characters in the window are different | The window is good, increment the count |
| Distinct count is less than 3 | At least one character repeats within the window | The window is not good, skip it |

### Code walkthrough

- The frequency map is updated every time the window slides: the entering character's count increases, and the leaving character's count decreases (and is removed entirely once it reaches 0).
- The validity check (distinct count equals 3) only happens once the window has reached its full size, guarded by the index check.
- Because the window size is a small fixed constant, the frequency map never holds more than 3 entries at any point.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (rebuild a set per window) | O(n) | O(1) extra per window | Fast in practice due to the constant window size, but rebuilds state on every window |
| Optimized (incremental frequency map) | O(n) | O(1) extra | A single pass; the same asymptotic time, but the technique generalizes cleanly to larger or variable window sizes |

---

## 11. Key Takeaways

Even though the fixed, tiny window size (3) makes the brute force already fast here, maintaining a frequency map incrementally is the technique that generalizes to larger window sizes and to problems like Maximum Sum of Distinct Subarrays With Length K.

### Common mistakes

- Leaving a character in the frequency map with a count of 0 instead of removing it entirely, which would incorrectly inflate the distinct-count check.
- Checking window validity before the window has actually reached its full size of 3 characters, producing false results on partially-formed windows.
- Confusing this fixed window-size-of-3 problem with a general k-sized version, forgetting that the constant here is baked directly into the problem, not a parameter.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| s has fewer than 3 characters | There are no length-3 windows at all, so the count is 0 |
| s consists of only one repeated character | No window can ever have 3 distinct characters, so the count is 0 |

### Interview tips

- Point out explicitly that this is a smaller-scale version of the general "distinct-elements sliding window" pattern, with the window size fixed at exactly 3 by the problem itself.

> **If The Interviewer Says This, Think This**
> 
> "Count how many FIXED-size windows have no repeated elements" points toward a frequency map maintained alongside a sliding window, checking distinct-count equals window size at each step.

### Interview Follow-up Questions

- How would this generalize to counting good substrings of an arbitrary length k, not just 3? The exact same frequency map technique applies directly, just with the window size and validity threshold both set to k instead of 3.
- What if you needed to also list the actual substrings, not just count them? Append the current window's substring to a result list every time it is found to be good, alongside incrementing the counter.
- How would you count good substrings across multiple different strings efficiently? The same single-pass technique would simply be repeated once per string, since each string is processed independently.

### Pattern Connections

- A smaller-scale, fixed-window-size-3 version of the same "frequency map for distinct-count validity" technique used in Maximum Sum of Distinct Subarrays With Length K.
- Shares its fixed-size sliding window foundation with Maximum Average Subarray I and Maximum Number of Vowels in a Substring of Given Length.

> **Complexity Summary**
> 
> Brute force: O(n) time (due to the constant window size), O(1) space.  
> Optimized (incremental frequency map): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Fixed-size (size 3) sliding window with an incrementally-maintained frequency map for distinct-character detection
- **Core Idea:** A window is good exactly when its frequency map's distinct-character count equals the window size, 3
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** This is a smaller, fixed-size-3 instance of the general "distinct elements in a sliding window" pattern
- **Interview Difficulty:** Easy
- **One-line memory trick:** Slide the frequency map along with the window; good exactly when distinct count hits 3

---

# Practice in the code editor

## Problem

A string is good if there are no repeated characters.

Given a string s, return the number of good substrings of length three in s.

Note that if there are multiple occurrences of the same substring, every occurrence should be counted. A substring is a contiguous sequence of characters in a string, so a string of length L has L - 2 substrings of length three (and none if L is less than 3). A length three substring is good when its three characters are pairwise different.

Input format: A single line containing the string s.

Output format: Print a single integer, the number of good substrings of length three.

## Examples

**Example 1**

```
Input:  s = "xyzzaz"
Output: 1
```

There are 4 substrings of size 3: "xyz", "yzz", "zza", and "zaz". The only good substring of length 3 is "xyz".
**Example 2**

```
Input:  s = "aababcabc"
Output: 4
```

There are 7 substrings of size 3: "aab", "aba", "bab", "abc", "bca", "cab", and "abc". The good substrings are "abc", "bca", "cab", and "abc", and both occurrences of "abc" count.

## Constraints

- `1 <= s.length <= 100`
- `s consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Maintain a frequency map of the characters currently in a length-3 window, sliding it one position at a time.

</details>

<details><summary>Hint 2</summary>

Add the entering character's count, and remove the leaving character's count once it reaches 0.

</details>

<details><summary>Hint 3</summary>

A window is good exactly when the frequency map's distinct-character count equals 3.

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
    // Print the number of length-3 substrings of s with no repeated
    // characters.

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
        // Print the number of length-3 substrings of s with no repeated
        // characters.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print the number of length-3 substrings of s with no repeated
    # characters.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print the number of length-3 substrings of s with no repeated
// characters.

```

## Sample test cases

**Test 1**

Input:

```
xyzzaz
```

Expected output:

```
1
```
**Test 2**

Input:

```
aababcabc
```

Expected output:

```
4
```

