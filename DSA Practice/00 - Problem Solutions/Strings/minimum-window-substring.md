# Minimum Window Substring

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: strings, sliding-window, hash-table · Category: Strings

> Brute force to optimized: checking every substring versus a variable size sliding window with incremental counts.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-window-substring  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-window-substring

## 1. Problem Statement

**Problem Summary:** Given two strings s and t, return the smallest substring of s that contains every character of t, including matching how many times each character repeats in t. Return an empty string if no such window exists.

![](../images/minimum-window-substring/1784802369456-3223049.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Return the smallest substring of s containing every character of t, matching t's exact character counts. |
| Input | s, a string of length n, and t, a string of length m. |
| Output | A single string, the smallest valid window, or an empty string if none exists. |
| Constraints | 1 <= s.length, t.length <= 100000, both strings consist of English letters. |
| Requirements | A window is valid only if it contains at least as many of every character as t requires; among all valid windows, the shortest one is the answer. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | A variable size sliding window: expand the right pointer until valid, then greedily shrink the left pointer while it stays valid. |
| Difficulty | Advanced |
| Tags | Strings, Sliding Window, Hash Table |
| Interview Focus | Recognizing that once a window is valid, shrinking it as far as possible before it breaks is always worth trying, since a smaller valid window is never worse than a larger one. |

---

## 3. Understand the Problem

Given two strings **s** and **t**, return the smallest substring of s that contains every character of t, including matching how many times each character repeats in t. Return an empty string if no such window exists.

> **Analogy: The Shortest Shopping Trip That Buys Everything on a List**
> 
> Like walking down one long aisle of a store and finding the shortest continuous stretch of that aisle that contains every single item on a shopping list, including duplicates, without needing to backtrack.

![](../images/minimum-window-substring/1784709104128-792415839.png)

*Find the smallest stretch of s that contains every character t requires*

---

## 4. Understand with Examples

### Example: s = "ADOBECODEBANC", t = "ABC"

| Step | Result | Why |
|---|---|---|
| The substring "BANC" contains one A, one B, and one C | no shorter window contains all three | every other window either misses a required character or is longer than 4 |
| Answer | "BANC" | the shortest substring satisfying every requirement from t |

### Example: s = "a", t = "a"

| Step | Result | Why |
|---|---|---|
| The single character "a" already contains everything t needs | the smallest possible window | s itself is already exactly what is required |
| Answer | "a" | the entire string, being the only option, is trivially the answer |

### Edge case: s = "a", t = "aa"

t needs two occurrences of "a", but s only has one available anywhere, so no valid window can ever exist, giving **an empty string**.

---

## 5. How Should We Think?

It helps to ask what changes between one window and the next one right beside it, rather than treating every substring as an independent problem.

> 💡 **How Should We Think?**
> 
> Observation 1: Find All Anagrams in a String already showed that a sliding window's letter counts can be maintained incrementally instead of rebuilt from scratch, but that problem used a fixed window size, checked at every position.  
>   
> Observation 2: Here, the window size itself is exactly what needs to be minimized, so a fixed size window will not do; instead, both a right pointer that grows the window and a left pointer that shrinks it need to move independently.  
>   
> Observation 3: The natural strategy follows directly: expand the right pointer, incrementally updating counts, until the window happens to satisfy every requirement from t; then, while it remains valid, greedily shrink from the left as far as possible, recording the smallest valid window seen, since a smaller valid window is always at least as good as a larger one.  
>   
> Observation 4: The moment shrinking breaks a requirement, expansion resumes, confirmed by tracing s equal to "ADOBECODEBANC" against t equal to "ABC" through several expand and shrink cycles, discovering progressively smaller valid windows, "ADOBEC", then "EBANC", then finally "BANC", the true minimum.

Recognizing that a valid window should always be shrunk as far as possible before resuming expansion is what turns this into a single pass with two independently moving pointers, instead of checking every substring separately.

---

## 6. Brute Force Solution

Check every possible substring of s directly, and for each one, count its characters and verify whether it contains everything t requires, keeping track of the smallest valid one found.

### Step by step algorithm

- For every starting index i and every ending index j at or after i, extract the substring.
- Count its characters and check whether it satisfies every character requirement from t.
- Keep the smallest substring that satisfies the requirement.

**python**

```python
from collections import Counter


def min_window(s, t):
    need = Counter(t)
    best = ""
    n = len(s)
    for i in range(n):
        for j in range(i, n):
            window = s[i:j + 1]
            window_count = Counter(window)                      # recount this window's characters from scratch
            if all(window_count[ch] >= need[ch] for ch in need):
                if best == "" or len(window) < len(best):
                    best = window
    return best


if __name__ == "__main__":
    s = "ADOBECODEBANC"
    t = "ABC"
    print(min_window(s, t))
```

**java**

```java
import java.util.*;

public class Main {
    String minWindow(String s, String t) {
        Map<Character, Integer> need = new HashMap<>();
        for (char ch : t.toCharArray()) need.merge(ch, 1, Integer::sum);
        String best = "";
        int n = s.length();
        for (int i = 0; i < n; i++) {
            for (int j = i; j < n; j++) {
                Map<Character, Integer> windowCount = new HashMap<>();
                for (int k = i; k <= j; k++) {                          // recount this window's characters from scratch
                    windowCount.merge(s.charAt(k), 1, Integer::sum);
                }
                boolean satisfies = true;
                for (char ch : need.keySet()) {
                    if (windowCount.getOrDefault(ch, 0) < need.get(ch)) { satisfies = false; break; }
                }
                if (satisfies && (best.isEmpty() || j - i + 1 < best.length())) {
                    best = s.substring(i, j + 1);
                }
            }
        }
        return best;
    }

    public static void main(String[] args) {
        String s = "ADOBECODEBANC";
        String t = "ABC";
        Main solution = new Main();
        System.out.println(solution.minWindow(s, t));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string minWindow(string s, string t) {
    unordered_map<char, int> need;
    for (char ch : t) need[ch]++;
    string best = "";
    int n = (int)s.size();
    for (int i = 0; i < n; i++) {
        for (int j = i; j < n; j++) {
            unordered_map<char, int> windowCount;
            for (int k = i; k <= j; k++) windowCount[s[k]]++;         // recount this window's characters from scratch
            bool satisfies = true;
            for (auto& entry : need) {
                if (windowCount[entry.first] < entry.second) { satisfies = false; break; }
            }
            if (satisfies && (best.empty() || j - i + 1 < (int)best.size())) {
                best = s.substr(i, j - i + 1);
            }
        }
    }
    return best;
}

int main() {
    string s = "ADOBECODEBANC";
    string t = "ABC";
    cout << minWindow(s, t) << endl;
    return 0;
}
```

### Why the code is written this way

- Every possible substring is extracted and counted completely independently, so no substring's validity is ever missed.
- A candidate only replaces the current best when it is both valid and strictly shorter, guaranteeing the final answer is the true minimum.
- Checking every character in need against the window's counts directly matches the problem's exact requirement, including repeated characters in t.

---

## 7. Analyze the Brute Force

Every possible substring is directly checked against every requirement from t, so the true smallest valid window is guaranteed to be found.

> **Time and Space Complexity**
> 
> **Time:** O(n cubed) in the worst case, recounting up to n characters for each of O(n squared) substrings.  
> **Space:** O(m), for the character count maps.

**Limitation:** consecutive windows overlap heavily, yet their character counts are rebuilt completely from scratch every single time, instead of being adjusted incrementally as the window grows or shrinks.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the brute force works but is wasteful: it recomputes a window's full character counts from scratch for every single one of the O(n squared) candidate substrings, even though neighboring windows share almost all of their characters.  
>   
> What incremental counting fixes: adding one character when the window grows and removing one character when it shrinks keeps the counts correct with constant work per step, exactly as Find All Anagrams in a String already showed for a fixed size window.  
>   
> What is different here: the window size is not fixed, it needs to be minimized, so growth and shrinkage must be driven independently, expanding to find validity and shrinking to minimize it.  
>   
> The core idea: expand the right pointer until the window is valid, then greedily shrink the left pointer while it stays valid, tracking overall validity with a single "missing requirements" counter instead of comparing full count maps.

Use two pointers to maintain a sliding window, along with a running count of characters currently inside it and a counter for how many of t's distinct character requirements are currently satisfied. Expand the window by moving the right pointer forward until every requirement is satisfied, then shrink it by moving the left pointer forward as long as it remains valid, recording the smallest valid window seen along the way. Once shrinking breaks validity, expand the right pointer again and repeat.

---

## 9. Optimized Solution

A sliding window that expands to satisfy every requirement, then contracts to the smallest valid size before expanding again.

### Dry run for s = "ADOBECODEBANC", t = "ABC"

| Step | Window | Action |
|---|---|---|
| Expand right to index 5 | "ADOBEC" (indices 0 to 5) | first valid window, contains A, B, C; recorded as current best, length 6 |
| Shrink left once | removing "A" at index 0 breaks validity immediately | window becomes invalid, left moves to index 1, expansion resumes |
| Expand right to index 10, then shrink again | valid windows of length 10 down to 6 appear (for example "CODEBA") | none shorter than the current best of 6, so best stays "ADOBEC" |
| Expand right to index 12, then shrink repeatedly | "ODEBANC" (7), "DEBANC" (6, tie), "EBANC" (5, new best), "BANC" (4, new best) | best steadily shrinks down to "BANC" |
| Shrinking further breaks validity, and the string is exhausted | no more valid windows remain to check | final answer: "BANC" |

![](../images/minimum-window-substring/1784709105856-683090064.png)

*Optimized: expand the window until valid, then shrink it as far as possible while staying valid*

**python**

```python
from collections import Counter


def min_window(s, t):
    need = Counter(t)
    missing = len(need)                                     # how many distinct characters are not yet satisfied
    window_count = {}
    left = 0
    best_left, best_right = 0, -1
    for right, ch in enumerate(s):
        window_count[ch] = window_count.get(ch, 0) + 1
        if ch in need and window_count[ch] == need[ch]:
            missing -= 1                                          # this character's requirement just got satisfied
        while missing == 0:                                     # window is currently valid, try to shrink it
            if best_right == -1 or right - left < best_right - best_left:
                best_left, best_right = left, right
            left_ch = s[left]
            window_count[left_ch] -= 1
            if left_ch in need and window_count[left_ch] < need[left_ch]:
                missing += 1                                          # shrinking broke a requirement
            left += 1
    return s[best_left:best_right + 1] if best_right != -1 else ""


if __name__ == "__main__":
    s = "ADOBECODEBANC"
    t = "ABC"
    print(min_window(s, t))
```

**java**

```java
import java.util.*;

public class Main {
    String minWindow(String s, String t) {
        Map<Character, Integer> need = new HashMap<>();
        for (char ch : t.toCharArray()) need.merge(ch, 1, Integer::sum);
        int missing = need.size();                                  // how many distinct characters are not yet satisfied
        Map<Character, Integer> windowCount = new HashMap<>();
        int left = 0, bestLeft = 0, bestRight = -1;
        for (int right = 0; right < s.length(); right++) {
            char ch = s.charAt(right);
            windowCount.merge(ch, 1, Integer::sum);
            if (need.containsKey(ch) && windowCount.get(ch).intValue() == need.get(ch).intValue()) {
                missing--;                                                // this character's requirement is satisfied
            }
            while (missing == 0) {                                     // window is currently valid, try to shrink it
                if (bestRight == -1 || right - left < bestRight - bestLeft) {
                    bestLeft = left; bestRight = right;
                }
                char leftCh = s.charAt(left);
                windowCount.put(leftCh, windowCount.get(leftCh) - 1);
                if (need.containsKey(leftCh) && windowCount.get(leftCh) < need.get(leftCh)) {
                    missing++;                                                // shrinking broke a requirement
                }
                left++;
            }
        }
        return bestRight == -1 ? "" : s.substring(bestLeft, bestRight + 1);
    }

    public static void main(String[] args) {
        String s = "ADOBECODEBANC";
        String t = "ABC";
        Main solution = new Main();
        System.out.println(solution.minWindow(s, t));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string minWindow(string s, string t) {
    unordered_map<char, int> need;
    for (char ch : t) need[ch]++;
    int missing = (int)need.size();                              // how many distinct characters are not yet satisfied
    unordered_map<char, int> windowCount;
    int left = 0, bestLeft = 0, bestRight = -1;
    for (int right = 0; right < (int)s.size(); right++) {
        char ch = s[right];
        windowCount[ch]++;
        if (need.count(ch) && windowCount[ch] == need[ch]) {
            missing--;                                                  // this character's requirement is satisfied
        }
        while (missing == 0) {                                        // window is currently valid, try to shrink it
            if (bestRight == -1 || right - left < bestRight - bestLeft) {
                bestLeft = left; bestRight = right;
            }
            char leftCh = s[left];
            windowCount[leftCh]--;
            if (need.count(leftCh) && windowCount[leftCh] < need[leftCh]) {
                missing++;                                                  // shrinking broke a requirement
            }
            left++;
        }
    }
    return bestRight == -1 ? "" : s.substr(bestLeft, bestRight - bestLeft + 1);
}

int main() {
    string s = "ADOBECODEBANC";
    string t = "ABC";
    cout << minWindow(s, t) << endl;
    return 0;
}
```

### Why This Works

This works because the "missing" counter tracks, in O(1), whether every distinct character requirement is currently satisfied, so the window is provably valid exactly when it reaches 0, and greedily shrinking from the left while it stays at 0 is guaranteed to find the smallest valid window reachable from the current right pointer position before validity breaks.

| Case | What Happens | Result |
|---|---|---|
| A character's count in the window rises to exactly match its requirement in t | The missing counter decreases by one | The window moves one step closer to being valid |
| A character's count in the window drops below its requirement in t during shrinking | The missing counter increases by one, and shrinking stops | The window correctly reverts to invalid the instant a genuine requirement is broken |

> **Time and Space Complexity**
> 
> **Time:** O(n plus m), since each pointer moves forward across s at most once in total.  
> **Space:** O(m), for the character requirement and window count maps.

---

## 10. Complexity Comparison

| Solution | Time | Space | Reuses Prior Work | Interview Recommendation |
|---|---|---|---|---|
| Brute force (every substring, recount) | O(n cubed) | O(m) | No, every substring counted independently | Correct, but far too slow for anything but tiny strings. |
| Optimized (variable size sliding window) | O(n plus m) | O(m) | Yes, counts update incrementally as the window moves | The expected answer, the classic expand-then-shrink sliding window pattern. |

---

## 11. Key Takeaways

This is the classic variable size sliding window pattern: expand to satisfy a condition, then greedily shrink as far as possible while the condition still holds, which reappears across many "smallest/largest window satisfying X" problems.

### Common Mistakes

- Comparing entire count maps for equality on every step instead of tracking a single "missing" counter, which turns each validity check into O(1) instead of O(alphabet size).
- Forgetting that t can contain duplicate characters, requiring the window to match counts, not just presence.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| t longer than s | No valid window could ever exist. |
| t requiring more of some character than s contains anywhere in total | Correctly returns an empty string. |

### Interview Tips

Describe the two phases explicitly out loud: an expand phase driven by the right pointer seeking validity, and a contract phase driven by the left pointer seeking the smallest valid window, since naming both phases makes the two pointer logic much easier to reason through.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"can you avoid recounting every window"**, think: incremental counts updated as the window expands and shrinks, exactly like Find All Anagrams in a String.  
> If the interviewer says **"how do you check validity quickly"**, think: a single "missing requirements" counter instead of comparing full count maps.  
> If the interviewer says **"what if t has duplicate characters"**, think: the count based requirement check already handles this correctly, since it compares exact counts, not just presence.

### Interview Follow-up Questions

- Why is it always safe to shrink a valid window as far as possible before resuming expansion?
- Why does tracking a single "missing" counter correctly capture overall window validity in O(1)?
- How would you adapt this approach to find the smallest window containing at least one of any character from a set, rather than every character with exact counts?
- How would you return every minimal window of the smallest length, rather than just one?
- How would this approach change if t could be updated between repeated queries against the same s?

### Pattern Connections

- Find All Anagrams in a String, whose fixed size sliding window with incremental counts is the direct ancestor of the technique used here, extended to a variable size window.
- Valid Palindrome II, which similarly identifies exactly when a local adjustment could fix or break a condition, rather than re-verifying from scratch.
- Any "smallest or largest substring/subarray satisfying a condition" problem, where the expand-then-greedily-shrink two pointer pattern is the standard technique to reach for.

> **Complexity Summary**
> 
> Brute force: O(n cubed) time, O(m) space. Optimized: O(n plus m) time, O(m) space.

---

## 12. Final Summary

- **Pattern:** a variable size sliding window: expand the right pointer until valid, then greedily shrink the left pointer while it stays valid.
- **Core Idea:** a single "missing requirements" counter tracks overall validity in O(1), letting the window expand to become valid and then shrink to its smallest valid size before expanding again, all in one pass.
- **Time:** O(n cubed) for the brute force, O(n plus m) for the optimized approach.
- **Space:** O(m) for both approaches.
- **Most Important Observation:** once a window is valid, shrinking it as far as possible is always worth attempting, since a smaller valid window can never be a worse answer than a larger one.
- **Interview Difficulty:** the two pointer structure is standard once seen, but correctly maintaining the missing counter through both expansion and contraction is where most bugs occur.
- **One line memory trick:** expand right until valid, shrink left while still valid, repeat.

---

# Practice in the code editor

## Problem

Given two strings s and t of lengths m and n respectively, return the minimum window substring of s such that every character in t (including duplicates) is included in the window. If there is no such substring, return the empty string "".

The testcases will be generated such that the answer is unique.

A window is a contiguous substring of s. It covers t when, for every character c, the window contains c at least as many times as t does. For example, if t is "AAB", the window must contain at least two 'A' characters and at least one 'B'. The window may contain any number of extra characters that are not needed. Characters are case sensitive, so 'a' and 'A' are different characters.

If t contains a character more times than s does, no window can cover t and the answer is the empty string.

Follow up: Could you find an algorithm that runs in O(m + n) time?

Input format: The first line contains the string s. The second line contains the string t.

Output format: Print the minimum window substring on a single line. If no window of s covers t, print an empty line.

## Examples

**Example 1**

```
Input:  s = "ADOBECODEBANC", t = "ABC"
Output: "BANC"
```

The minimum window substring "BANC" includes 'A', 'B', and 'C' from string t. Other windows such as "ADOBEC" and "CODEBA" also contain all three letters, but they are longer.
**Example 2**

```
Input:  s = "a", t = "a"
Output: "a"
```

The entire string s is the minimum window.

## Constraints

- `m == s.length`
- `n == t.length`
- `1 <= m, n <= 10^5`
- `s and t consist of uppercase and lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Track how many of each character t needs, and how many of each character the current window actually has.

</details>

<details><summary>Hint 2</summary>

Grow the window by moving a right pointer forward, and once the window contains everything t needs, try shrinking it from the left as much as possible while it still satisfies that requirement, recording the smallest valid window seen so far.

</details>

<details><summary>Hint 3</summary>

A window 'satisfies the requirement' exactly when, for every distinct character in t, the window's count of that character is at least t's count of it; track this with a single running counter instead of re-checking every character each time.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s, t;
    cin >> s >> t;

    // Write your solution here.
    // Print the smallest substring of s that contains every character of t
    // (including duplicates), or an empty line if no such substring exists.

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
        String t = sc.next();

        // Write your solution here.
        // Print the smallest substring of s that contains every character of t
        // (including duplicates), or an empty line if no such substring exists.
    }
}

```

**python**

```python
def main():
    s = input().strip()
    t = input().strip()

    # Write your solution here.
    # Print the smallest substring of s that contains every character of t
    # (including duplicates), or an empty line if no such substring exists.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];
const t = data[1];

// Write your solution here.
// Print the smallest substring of s that contains every character of t
// (including duplicates), or an empty line if no such substring exists.

```

## Sample test cases

**Test 1**

Input:

```
ADOBECODEBANC
ABC
```

Expected output:

```
BANC
```
**Test 2**

Input:

```
a
a
```

Expected output:

```
a
```

