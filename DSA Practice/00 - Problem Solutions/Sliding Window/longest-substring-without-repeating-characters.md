# Longest Substring Without Repeating Characters

Difficulty: **Advanced** · Level 3 · 8 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: restarting the scan from every start versus a single coordinated variable-size sliding window that jumps left using last-seen positions.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-substring-without-repeating-characters  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-substring-without-repeating-characters

## 1. Problem Statement

Given a string **s**, return the length of the longest substring without any repeating characters.

![](../images/longest-substring-without-repeating-characters/1785008789355-993242.png)

*Grow the window; on hitting a repeat, jump left straight past its last occurrence*

| Aspect | Detail |
|---|---|
| Input | A string s |
| Output | The length of the longest contiguous substring of s with no repeated characters |
| Goal | Find this in a single pass, without re-scanning from every possible starting point |
| Constraints | 0 <= s.length <= 5 * 10^4; s consists of English letters, digits, symbols, and spaces |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the LONGEST contiguous stretch meeting a condition | A variable-size sliding window, growing and shrinking as needed |
| The condition is "no repeated characters" inside the window | Track where each character was last seen, to detect repeats instantly |
| A repeat could be far behind the current left boundary | Jump left directly to just past the repeat's last position, rather than shrinking one step at a time |

---

## 3. Understand the Problem

Given a string s, find the length of the longest contiguous substring that contains no character more than once.

> **Analogy: A Growing Guest List With No Repeats Allowed**
> 
> Like admitting guests one at a time into a room that can never have two guests with the same name. The moment a repeat name shows up, everyone admitted before (and including) that name's previous entry must effectively leave first, and admission continues from just after that point.

![](../images/longest-substring-without-repeating-characters/1785008791212-300964216.png)

*Remembering last positions lets the window jump left in one step instead of crawling*

---

## 4. Understand with Examples

### Example: s = "abcabcbb"

| Step | Result | Why |
|---|---|---|
| The substring "abc" (indices 0-2) | Length 3, no repeats | Extending to index 3 ('a') would repeat the 'a' at index 0 |
| Answer | 3 | No longer repeat-free substring exists anywhere in s |

### Example: s = "bbbbb"

| Step | Result | Why |
|---|---|---|
| Any single character, e.g. "b" at any index | Length 1 | Every character is the same, so no 2-character stretch is ever repeat-free |
| Answer | 1 | The longest repeat-free substring is always a single character here |

### Example: s = "pwwkew"

| Step | Result | Why |
|---|---|---|
| The substring "wke" (indices 2-4) | Length 3, no repeats | This is longer than "pw" (length 2) and separate from the repeat at indices 1-2 |
| Answer | 3 | Note: "pwke" is not a substring since "wke" is preceded by a repeat of 'w' |

---

## 5. How Should We Think?

Before restarting the scan from every possible starting position, notice that once a repeated character is found, exactly how far left to jump can be computed instantly.

> 💡 **Building the Intuition**
> 
> Observation 1: The condition "no repeated characters" is a property of the whole window, and a repeat anywhere inside it invalidates the entire window from that point backward.  
>   
> Observation 2: Tracking the LAST index each character was seen at lets a repeat be detected in O(1), without scanning the window's contents.  
>   
> Observation 3: When a repeat is found, the window doesn't need to shrink one step at a time. It can jump left directly to just past the repeated character's previous occurrence, as long as that occurrence is still within the current window (not from an already-invalidated stretch).  
>   
> Observation 4: Track the maximum window length (right - left + 1) seen throughout this single coordinated pass.  
>   
> Recognizing that a hash map of last-seen positions turns "find where to shrink to" into an O(1) lookup, instead of a step-by-step crawl, is the key optimization here.

This is the variable-size sliding window pattern, specialized with a "jump left directly" shrink instead of a one-step-at-a-time shrink, made possible by tracking last-seen positions.

---

## 6. Brute Force Solution

For every possible starting position, extend forward using a set until a repeat is found.

### Step by step algorithm

- For every possible starting position, walk forward, adding characters to a set, stopping the moment a character already in the set would be added again.
- Track the length of the longest such stretch found across every starting position.

**python**

```python
def length_of_longest_substring(s):
    n = len(s)
    best = 0
    for start in range(n):
        seen = set()
        end = start
        while end < n and s[end] not in seen:
            seen.add(s[end])                                                # extend while this character hasn't been seen in this stretch yet
            end += 1
        best = max(best, end - start)
    return best


if __name__ == "__main__":
    print(length_of_longest_substring("abcabcbb"))
```

**java**

```java
import java.util.*;

public class Main {
    int lengthOfLongestSubstring(String s) {
        int n = s.length();
        int best = 0;
        for (int start = 0; start < n; start++) {
            Set<Character> seen = new HashSet<>();
            int end = start;
            while (end < n && !seen.contains(s.charAt(end))) {
                seen.add(s.charAt(end));                                          // extend while this character hasn't been seen in this stretch yet
                end++;
            }
            best = Math.max(best, end - start);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.lengthOfLongestSubstring("abcabcbb"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int lengthOfLongestSubstring(string s) {
    int n = (int)s.size();
    int best = 0;
    for (int start = 0; start < n; start++) {
        unordered_set<char> seen;
        int end = start;
        while (end < n && seen.find(s[end]) == seen.end()) {
            seen.insert(s[end]);                                                // extend while this character hasn't been seen in this stretch yet
            end++;
        }
        best = max(best, end - start);
    }
    return best;
}

int main() {
    cout << lengthOfLongestSubstring("abcabcbb") << endl;
    return 0;
}
```

### Why the code is written this way

- A fresh set is built for every starting position, since each independent walk needs to track its own repeat-free stretch.
- The inner walk stops the moment a repeat is detected, since continuing further from this same start could never help.
- best only ever increases, tracking the single longest repeat-free stretch found across every starting position.

---

## 7. Analyze the Brute Force

Every possible starting position is checked directly, walking forward until a repeat is found, so the correct maximum is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) in the worst case, since each of the n starting positions can walk forward up to n characters.  
> **Space:** O(min(n, alphabet size)) for the set at any given walk.

**Limitation:** restarting the set from scratch at every new starting position ignores that a single coordinated window, combined with last-seen-position tracking, can jump directly to the correct new starting point instead of re-walking character by character.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force restarts its scan from scratch at every starting position. Instead, maintain a single window and a hash map of each character's last-seen index. Grow the window from the right. When a character is seen again, check whether its last occurrence still falls within the current window; if so, jump left directly to just past that occurrence, in a single O(1) step rather than shrinking one position at a time. Update the last-seen index for every character processed, and track the maximum window length throughout.

Maintain a window with a left and right boundary, along with a hash map from character to its most recent index. Grow the window by advancing right. When the current character was last seen at or after left, jump left directly to one past that last-seen index. Track the maximum window length seen throughout.

---

## 9. Optimized Solution

Grow the window from the right, jumping left directly whenever a repeat within the current window is found.

### Dry run for s = "abcabcbb"

| right | char | left (before) | Action | left (after) | Window length | Best so far |
|---|---|---|---|---|---|---|
| 0 | a | 0 | New character, no jump | 0 | 1 | 1 |
| 1 | b | 0 | New character, no jump | 0 | 2 | 2 |
| 2 | c | 0 | New character, no jump | 0 | 3 | 3 |
| 3 | a | 0 | 'a' last seen at index 0 (>= left=0), jump left to 1 | 1 | 3 | 3 |
| 4 | b | 1 | 'b' last seen at index 1 (>= left=1), jump left to 2 | 2 | 3 | 3 |
| 5 | c | 2 | 'c' last seen at index 2 (>= left=2), jump left to 3 | 3 | 3 | 3 |
| 6 | b | 3 | 'b' last seen at index 4 (>= left=3), jump left to 5 | 5 | 2 | 3 |
| 7 | b | 5 | 'b' last seen at index 6 (>= left=5), jump left to 7 | 7 | 1 | 3 |

**python**

```python
def length_of_longest_substring(s):
    last_seen = {}                                                          # maps character -> its most recent index
    left = 0
    best = 0
    for right, c in enumerate(s):
        if c in last_seen and last_seen[c] >= left:
            left = last_seen[c] + 1                                       # jump left straight past the previous occurrence, no crawling needed
        last_seen[c] = right
        best = max(best, right - left + 1)
    return best


if __name__ == "__main__":
    print(length_of_longest_substring("abcabcbb"))
```

**java**

```java
import java.util.*;

public class Main {
    int lengthOfLongestSubstring(String s) {
        Map<Character, Integer> lastSeen = new HashMap<>();                       // maps character -> its most recent index
        int left = 0;
        int best = 0;
        for (int right = 0; right < s.length(); right++) {
            char c = s.charAt(right);
            if (lastSeen.containsKey(c) && lastSeen.get(c) >= left) {
                left = lastSeen.get(c) + 1;                                        // jump left straight past the previous occurrence, no crawling needed
            }
            lastSeen.put(c, right);
            best = Math.max(best, right - left + 1);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.lengthOfLongestSubstring("abcabcbb"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int lengthOfLongestSubstring(string s) {
    unordered_map<char, int> lastSeen;                                          // maps character -> its most recent index
    int left = 0;
    int best = 0;
    for (int right = 0; right < (int)s.size(); right++) {
        char c = s[right];
        if (lastSeen.count(c) && lastSeen[c] >= left) {
            left = lastSeen[c] + 1;                                              // jump left straight past the previous occurrence, no crawling needed
        }
        lastSeen[c] = right;
        best = max(best, right - left + 1);
    }
    return best;
}

int main() {
    cout << lengthOfLongestSubstring("abcabcbb") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), since right advances exactly n times and left only ever moves forward, never resetting.  
> **Space:** O(min(n, alphabet size)) for the last-seen hash map.

### Why This Works

The last-seen map always holds each character's most recent index seen so far, anywhere in s (not just within the current window). Checking that this last-seen index is at or after left confirms the repeat is genuinely inside the current window (a stale last-seen index from before left simply gets ignored), letting the window jump left directly to the correct new position in one step, rather than needing to crawl forward one element at a time.

| Case | What happens |
|---|---|
| Character not seen before, or last seen before left | No repeat within the window; keep growing |
| Character last seen at or after left | A genuine repeat within the window; jump left to one past that last-seen index |

### Code walkthrough

- The `>= left` check is essential, since a character's last-seen index might be stale (from before the current window began) and should not trigger an unnecessary jump.
- last_seen is updated for every character processed, whether or not it triggered a jump, always reflecting the most recent index seen.
- best is updated after any needed jump, always reflecting the currently valid window's true length.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (walk from every start) | O(n squared) | O(min(n, alphabet size)) | Each starting position independently re-walks, discarding shared work |
| Optimized (variable-size sliding window with last-seen jump) | O(n) | O(min(n, alphabet size)) | A single coordinated pass; left only ever jumps forward, never resets |

---

## 11. Key Takeaways

Tracking each character's last-seen index turns "find the correct new left boundary" from a step-by-step crawl into an O(1) direct jump, a technique reusable whenever a window's invalidating condition depends on a specific past position rather than an aggregate count.

### Common mistakes

- Shrinking the window one position at a time on a repeat instead of jumping directly to one past the repeat's last-seen index.
- Forgetting the `>= left` staleness check, which can cause an incorrect jump backward using an outdated last-seen index from before the current window.
- Not updating the last-seen index for every character, including ones that didn't trigger a jump.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| s is empty | The answer is 0, since there are no characters at all |
| s has all distinct characters | The answer is s.length, since the entire string is already repeat-free |
| s has all identical characters | The answer is 1, since any 2-character stretch would repeat |

### Interview tips

- Explicitly justify the `>= left` staleness check when explaining the solution, since it's the subtle detail that most easily gets missed or hand-waved.

> **If The Interviewer Says This, Think This**
> 
> "Longest substring/subarray without a repeated element" points toward a variable-size sliding window using a last-seen-position map, allowing the left boundary to jump directly rather than crawl.

### Interview Follow-up Questions

- How would you also report the actual substring, not just its length? Track the left and right boundaries at the moment best is updated, then slice s using those indices.
- What if the alphabet were small and fixed (say, only lowercase letters)? A fixed-size array of 26 last-seen indices could replace the hash map, trading flexibility for a smaller constant factor.
- How would this change if you needed the longest substring with AT MOST k repeated characters allowed? This becomes a frequency-count-based variable-size window, similar in spirit to Longest Repeating Character Replacement.

### Pattern Connections

- A variable-size sliding window, in the same family as Longest Repeating Character Replacement and Fruit Into Baskets, but using a last-seen-position jump instead of a frequency-map-based incremental shrink.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(min(n, alphabet size)) space.  
> Optimized (variable-size sliding window with last-seen jump): O(n) time, O(min(n, alphabet size)) space.

---

## 12. Final Summary

- **Pattern:** Variable-size sliding window with a last-seen-position hash map, jumping left directly on a repeat
- **Core Idea:** Track each character's last-seen index; on a genuine repeat inside the window, jump left to one past that position instead of crawling
- **Time:** O(n)
- **Space:** O(min(n, alphabet size))
- **Most Important Observation:** A hash map of last-seen positions turns "where to shrink to" into an O(1) direct jump instead of a step-by-step crawl
- **Interview Difficulty:** Medium
- **One-line memory trick:** On a repeat, jump left to just past its last-seen index

---

# Practice in the code editor

## Problem

Given a string s, find the length of the longest substring without duplicate characters.

A substring is a contiguous sequence of characters within the string. Every character in the chosen substring must be different from every other character in it. Note that the answer must be a substring, not a subsequence, so characters cannot be skipped.

If s is empty, the answer is 0. Spaces and symbols are characters too.

Input format: One line containing the string s. The line may be empty and may contain spaces, so read the whole line.

Output format: Print a single integer, the length of the longest substring without repeating characters.

## Examples

**Example 1**

```
Input:  s = "abcabcbb"
Output: 3
```

The answer is "abc", with the length of 3.
**Example 2**

```
Input:  s = "bbbbb"
Output: 1
```

The answer is "b", with the length of 1.
**Example 3**

```
Input:  s = "pwwkew"
Output: 3
```

The answer is "wke", with the length of 3. Notice that the answer must be a substring, "pwke" is a subsequence and not a substring.

## Constraints

- `0 <= s.length <= 5 * 10^4`
- `s consists of English letters, digits, symbols and spaces`

## Hints

<details><summary>Hint 1</summary>

Track the most recent index at which each character was seen.

</details>

<details><summary>Hint 2</summary>

Grow a window from the right; when a repeat is found, check whether its last-seen index still falls inside the current window.

</details>

<details><summary>Hint 3</summary>

If so, jump the left boundary directly to one past that last-seen index, rather than shrinking one step at a time.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    getline(cin, s);

    // Write your solution here.
    // Print the length of the longest substring of s with no
    // repeating characters.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String s = sc.nextLine();

        // Write your solution here.
        // Print the length of the longest substring of s with no
        // repeating characters.
    }
}

```

**python**

```python
def main():
    s = input()

    # Write your solution here.
    # Print the length of the longest substring of s with no
    # repeating characters.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split('\n');
const s = data[0].replace(/\r$/, '');

// Write your solution here.
// Print the length of the longest substring of s with no
// repeating characters.

```

## Sample test cases

**Test 1**

Input:

```
abcabcbb
```

Expected output:

```
3
```
**Test 2**

Input:

```
bbbbb
```

Expected output:

```
1
```
**Test 3**

Input:

```
pwwkew
```

Expected output:

```
3
```

