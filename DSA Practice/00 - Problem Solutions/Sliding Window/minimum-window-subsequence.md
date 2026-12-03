# Minimum Window Subsequence

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: testing every candidate substring directly versus a forward match scan paired with a backward tightening scan.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-window-subsequence  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-window-subsequence

## 1. Problem Statement

Given two strings **S** and **T**, return the minimum-length contiguous substring W of S such that T is a subsequence of W (T's characters appear in W in order, though not necessarily consecutively). If no such window exists, return an empty string. If multiple minimum-length windows exist, return the one starting at the leftmost position.

![](../images/minimum-window-subsequence/1785009811223-392047867.png)

*Scan forward to find a valid window, then scan backward to shrink it to the tightest possible start*

| Aspect | Detail |
|---|---|
| Input | Two strings S and T |
| Output | The shortest contiguous substring of S containing T as a subsequence, or "" if none exists |
| Goal | Find this in a single linear pass (or two), without checking every possible substring of S directly |
| Constraints | 1 <= S.length <= 2 * 10^4; 1 <= T.length <= 100; S and T consist of uppercase and lowercase English letters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for a SUBSEQUENCE match (order matters, but not adjacency) within a window | A two-pointer forward scan through S, advancing a pointer into T only when characters match |
| Once a full subsequence match is found, the window could still be shrunk from the left | A second, backward scan from the match's end, matching T in reverse, to find the tightest possible start |
| After finding one minimal window, more (possibly better) windows could exist further along S | Resume the forward scan from just past the current window's start, rather than from its end, to avoid missing overlapping candidates |

---

## 3. Understand the Problem

Given strings S and T, find the shortest contiguous stretch of S that contains every character of T, in order (as a subsequence, not necessarily adjacent), returning the leftmost such stretch if several share the minimum length.

> **Analogy: Finding the Tightest Net That Still Catches Every Fish in Order**
> 
> Like walking along a river spotting fish of specific species in a required order, and wanting to know the shortest stretch of riverbank from which every required species could be spotted in that order. First walk forward until every required species has been seen at least once, in order; then walk backward from that point to find exactly where the stretch could have started while still catching every fish in the right order.

![](../images/minimum-window-subsequence/1785009813159-329530419.png)

*Each forward match is refined by a backward shrink, then the search resumes just past the shrunk window's start*

---

## 4. Understand with Examples

### Example: S = "abcdebdde", T = "bde"

| Step | Result | Why |
|---|---|---|
| Forward scan from index 1 matches 'b'(1), 'd'(3), 'e'(4): a full match ending at index 4. Backward shrink confirms the tightest start is index 1 | Window "bcde" (indices 1-4), length 4 | This window contains 'b', 'd', 'e' in order, with no shorter window starting at index 1 |
| Continuing from index 2: another match is found using 'b'(5), 'd'(6), 'e'(8): window "bdde" (indices 5-8), also length 4 | Window "bdde" (indices 5-8), length 4 | This window ties in length with "bcde" but starts later |
| Answer | "bcde" | Both candidate windows have length 4, so the leftmost one, "bcde", is returned |

### Example: S = "jmeqksfrsdyypylxrxztz", T = "ec"

| Step | Result | Why |
|---|---|---|
| 'e' is found at index 2, but no 'c' appears anywhere after it in S | No valid window exists | T cannot be matched as a subsequence anywhere in S |
| Answer | "" | Since no window ever completes a full match of T, the empty string is returned |

---

## 5. How Should We Think?

Before checking every possible substring of S directly, notice that finding SOME valid window and then shrinking it is far cheaper than testing every candidate from scratch.

> 💡 **Building the Intuition**
> 
> Observation 1: Scanning S forward with a second pointer into T, advancing that pointer whenever characters match, finds the EARLIEST point where a subsequence match of T completes, starting from any given position.  
>   
> Observation 2: Once a match completes, the window found (from where the forward scan started matching, to where it just finished) may not be the TIGHTEST possible window ending at that same point, since some early characters used for matching earlier T-characters might not be strictly necessary.  
>   
> Observation 3: Scanning backward from the match's end, matching T in REVERSE this time, finds exactly the tightest possible start for a window ending at that same point.  
>   
> Observation 4: After recording this minimal window, the search must resume from just past the window's (possibly shrunk) START, not its end, since another, later match could start anywhere in between and potentially be even shorter or need comparing.  
>   
> Recognizing that a forward "does a match exist" scan can be paired with a backward "how tight can it be" scan is the key two-pass technique that avoids ever testing an explicit candidate substring.

This is a two-pointer, two-pass technique: a forward pass to detect any valid match, followed by a backward pass to shrink it to the tightest window, repeated across the whole string.

---

## 6. Brute Force Solution

For every possible starting position, extend the window forward until it becomes long enough to contain T as a subsequence, checking directly.

### Step by step algorithm

- For every possible starting index, and every possible ending index at or after it, slice out the substring and directly check whether T is a subsequence of it.
- The first (shortest) qualifying window found for each starting index is kept, since any longer window from that same start could never be shorter.

**python**

```python
def min_window(S, T):
    n, m = len(S), len(T)

    def is_subsequence(window):
        j = 0
        for c in window:
            if j < m and c == T[j]:
                j += 1
        return j == m

    best = ""
    for start in range(n):
        for end in range(start + 1, n + 1):
            window = S[start:end]                                          # try every possible contiguous window directly
            if is_subsequence(window):
                if best == "" or len(window) < len(best):
                    best = window
                break                                                        # any longer window from this same start is never shorter
    return best


if __name__ == "__main__":
    print(min_window("abcdebdde", "bde"))
```

**java**

```java
import java.util.*;

public class Main {
    String minWindow(String S, String T) {
        int n = S.length(), m = T.length();
        String best = "";
        for (int start = 0; start < n; start++) {
            for (int end = start + 1; end <= n; end++) {
                String window = S.substring(start, end);                          // try every possible contiguous window directly
                if (isSubsequence(window, T)) {
                    if (best.isEmpty() || window.length() < best.length()) best = window;
                    break;                                                          // any longer window from this same start is never shorter
                }
            }
        }
        return best;
    }

    boolean isSubsequence(String window, String t) {
        int j = 0;
        for (char c : window.toCharArray()) {
            if (j < t.length() && c == t.charAt(j)) j++;
        }
        return j == t.length();
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.minWindow("abcdebdde", "bde"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isSubsequence(const string& window, const string& t) {
    int j = 0;
    for (char c : window) {
        if (j < (int)t.size() && c == t[j]) j++;
    }
    return j == (int)t.size();
}

string minWindow(string S, string T) {
    int n = (int)S.size();
    string best = "";
    for (int start = 0; start < n; start++) {
        for (int end = start + 1; end <= n; end++) {
            string window = S.substr(start, end - start);                        // try every possible contiguous window directly
            if (isSubsequence(window, T)) {
                if (best.empty() || (int)window.size() < (int)best.size()) best = window;
                break;                                                             // any longer window from this same start is never shorter
            }
        }
    }
    return best;
}

int main() {
    cout << minWindow("abcdebdde", "bde") << endl;
    return 0;
}
```

### Why the code is written this way

- isSubsequence is checked directly against each candidate window, since this brute force does not yet reuse any information between overlapping windows.
- The inner loop breaks as soon as a qualifying window is found for a given start, since any longer window from that same start is never an improvement.
- best is only updated when a strictly shorter qualifying window is found, keeping the leftmost one on ties since later, equal-length windows are simply skipped.

---

## 7. Analyze the Brute Force

Every possible window is checked directly via a subsequence test, so the correct minimal window is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared * m) in the worst case, since each of roughly n squared candidate windows costs O(m) to verify as a subsequence match (where n = S.length, m = T.length).  
> **Space:** O(n) for building candidate substrings.

**Limitation:** checking every (start, end) pair directly ignores that a single forward scan can efficiently find the earliest completing match from a given point, and a backward scan can then find the tightest possible start, without ever materializing and testing individual substrings.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force tests every candidate window directly. Instead, scan S forward with a second pointer into T: whenever a character matches the next needed T character, advance that pointer; once all of T has been matched, a valid window has been found (though not necessarily the tightest one). Then scan backward from that point, matching T in reverse, to find the tightest possible start for a window ending there. Record this window if it beats the best found so far, then resume the forward scan from just past this window's start, since a better window could still begin nearby.

Maintain a pointer i scanning S and a pointer j scanning T. Whenever S[i] matches the currently needed T[j], advance j (and always advance i). Once j reaches the end of T, a match is complete: switch to a backward scan from the current position, matching T in reverse to find the tightest window start. Compare this window against the best found so far, then resume the forward scan from just past this window's start.

---

## 9. Optimized Solution

Alternate between a forward scan (to detect a complete subsequence match) and a backward scan (to shrink it to the tightest window), resuming just past each found window's start.

### Dry run for S = "abcdebdde", T = "bde"

| Phase | Detail | Result |
|---|---|---|
| Forward scan from index 1 | Matches 'b'(index 1), 'd'(index 3), 'e'(index 4): all of T matched, ending at index 4 | Candidate window ends at index 4 |
| Backward scan from index 4 | Matches 'e'(index 4), 'd'(index 3), 'b'(index 1) in reverse against T | Tightest window: S[1..4] = "bcde", length 4 |
| Resume forward scan from index 2 | Matches 'b'(index 5), 'd'(index 6), 'e'(index 8): all of T matched, ending at index 8 | Candidate window ends at index 8 |
| Backward scan from index 8 | Matches 'e'(index 8), 'd'(index 7), 'b'(index 5) in reverse against T | Tightest window: S[5..8] = "bdde", length 4 (ties with "bcde", but starts later, so not chosen) |

> **Final answer**
> 
> Both candidate windows have length 4; since "bcde" (starting at index 1) was found first and ties are resolved by keeping the earlier one, the final answer is "bcde".

**python**

```python
def min_window(S, T):
    n, m = len(S), len(T)
    best_start, best_len = -1, float('inf')
    i = 0
    while i < n:
        j = 0
        if S[i] == T[j]:                                                     # found where a candidate match of T could start
            start = i
            while i < n and j < m:
                if S[i] == T[j]:
                    j += 1                                                   # advance through T as S is scanned forward
                i += 1
            if j == m:                                                       # all of T matched as a subsequence, ending just before i
                end = i
                j -= 1
                k = end - 1
                while j >= 0:                                                 # scan backward, matching T in reverse to find the tightest start
                    if S[k] == T[j]:
                        j -= 1
                    k -= 1
                window_start = k + 1
                window_len = end - window_start
                if window_len < best_len:
                    best_len = window_len
                    best_start = window_start
                i = window_start + 1                                        # resume the search just past this window's start
            else:
                break                                                        # not enough characters left in S to complete T
        else:
            i += 1
    return "" if best_start == -1 else S[best_start:best_start + best_len]


if __name__ == "__main__":
    print(min_window("abcdebdde", "bde"))
```

**java**

```java
import java.util.*;

public class Main {
    String minWindow(String S, String T) {
        int n = S.length(), m = T.length();
        int bestStart = -1, bestLen = Integer.MAX_VALUE;
        int i = 0;
        while (i < n) {
            int j = 0;
            if (S.charAt(i) == T.charAt(j)) {                                     // found where a candidate match of T could start
                int start = i;
                while (i < n && j < m) {
                    if (S.charAt(i) == T.charAt(j)) j++;                            // advance through T as S is scanned forward
                    i++;
                }
                if (j == m) {                                                       // all of T matched as a subsequence, ending just before i
                    int end = i;
                    j--;
                    int k = end - 1;
                    while (j >= 0) {                                                  // scan backward, matching T in reverse to find the tightest start
                        if (S.charAt(k) == T.charAt(j)) j--;
                        k--;
                    }
                    int windowStart = k + 1;
                    int windowLen = end - windowStart;
                    if (windowLen < bestLen) {
                        bestLen = windowLen;
                        bestStart = windowStart;
                    }
                    i = windowStart + 1;                                             // resume the search just past this window's start
                } else {
                    break;                                                            // not enough characters left in S to complete T
                }
            } else {
                i++;
            }
        }
        return bestStart == -1 ? "" : S.substring(bestStart, bestStart + bestLen);
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.minWindow("abcdebdde", "bde"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string minWindow(string S, string T) {
    int n = (int)S.size(), m = (int)T.size();
    int bestStart = -1, bestLen = INT_MAX;
    int i = 0;
    while (i < n) {
        int j = 0;
        if (S[i] == T[j]) {                                                       // found where a candidate match of T could start
            int start = i;
            while (i < n && j < m) {
                if (S[i] == T[j]) j++;                                              // advance through T as S is scanned forward
                i++;
            }
            if (j == m) {                                                            // all of T matched as a subsequence, ending just before i
                int end = i;
                j--;
                int k = end - 1;
                while (j >= 0) {                                                       // scan backward, matching T in reverse to find the tightest start
                    if (S[k] == T[j]) j--;
                    k--;
                }
                int windowStart = k + 1;
                int windowLen = end - windowStart;
                if (windowLen < bestLen) {
                    bestLen = windowLen;
                    bestStart = windowStart;
                }
                i = windowStart + 1;                                                  // resume the search just past this window's start
            } else {
                break;                                                                 // not enough characters left in S to complete T
            }
        } else {
            i++;
        }
    }
    return bestStart == -1 ? "" : S.substr(bestStart, bestLen);
}

int main() {
    cout << minWindow("abcdebdde", "bde") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n * m) in the worst case, since the forward and backward scans together advance through S a bounded number of times, each backward scan costing up to O(m).  
> **Space:** O(1) extra, beyond the returned substring itself.

### Why This Works

The forward scan's job is only to detect THAT a valid subsequence match exists starting from some point, advancing through T greedily; the backward scan then finds exactly how tight that match's start can be, by re-matching T in reverse from the same ending point. Resuming the forward scan from just past the (possibly shrunk) window's start, rather than from the match's end, ensures overlapping candidate windows starting slightly later are never missed.

| Case | What happens |
|---|---|
| Forward scan completes a full match of T | Switch to a backward scan to find the tightest window ending at that same point |
| Forward scan runs out of S before completing T | No further matches are possible; stop the search entirely |

### Code walkthrough

- The forward scan advances i unconditionally every step, but only advances j when a character match occurs, correctly implementing a subsequence check.
- The backward scan mirrors this logic in reverse, walking k backward and only advancing j (now decreasing) on a match, to find the tightest possible start.
- i is reset to windowStart + 1 (not end + 1) after each found window, ensuring the search doesn't skip past potentially better overlapping windows.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (test every candidate window) | O(n squared * m) | O(n) | Every possible substring is materialized and checked directly as a subsequence |
| Optimized (forward match + backward shrink, two-pointer) | O(n * m) | O(1) extra | Alternates between a forward subsequence scan and a backward tightening scan |

---

## 11. Key Takeaways

Separating "does a match exist" (a forward scan) from "how tight can it be" (a backward scan) avoids ever needing to materialize and test individual candidate substrings directly.

### Common mistakes

- Resuming the forward scan from the match's END instead of its (possibly shrunk) START, which can skip over better overlapping windows.
- Forgetting the backward shrink step entirely, and using the forward match's starting point as the window's start, which can produce a longer-than-necessary window.
- Not handling the "T cannot be fully matched" case, where the forward scan runs out of S before completing T, requiring the search to stop and return the best found so far (or empty, if nothing was ever found).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| T is not a subsequence of S anywhere | The answer is the empty string "" |
| T equals S exactly | The entire string S is the (only) minimal window |
| Multiple windows share the minimum length | The leftmost (earliest-starting) one is returned |

### Interview tips

- Explicitly separate the "forward: find A match" step from the "backward: find the TIGHTEST match" step when explaining the approach, since conflating them is a common source of confusion in this problem.

> **If The Interviewer Says This, Think This**
> 
> "Minimum window containing T as a SUBSEQUENCE (not all characters, in exact order)" points toward a forward-scan-then-backward-shrink two-pointer technique, distinct from the frequency-map sliding window used for "contains all characters of T" style problems.

### Interview Follow-up Questions

- How does this differ from the classic "Minimum Window Substring" problem? That problem only requires every CHARACTER of T to appear somewhere in the window (any order, via a frequency count); this problem requires T's characters to appear in the exact ORDER given, as a true subsequence.
- How would you extend this to find ALL minimal-length windows, not just the leftmost? Continue the search after finding the first minimal window, comparing every subsequent complete match's tightened length against the current minimum, collecting all ties instead of discarding them.
- What is the worst-case input that makes this run close to O(n * m)? A string S with a long run of the same repeated matching character for one T-position, forcing many backward-scan steps per forward match.

### Pattern Connections

- A two-pointer window technique, but distinct from the "frequency-map at-least/at-most" sliding windows used elsewhere in this category (Permutation in String, Minimum Size Subarray Sum), since matching a subsequence (ordered, not just present) requires this forward-then-backward two-pass structure instead.

> **Complexity Summary**
> 
> Brute force: O(n squared * m) time, O(n) space.  
> Optimized (forward match + backward shrink): O(n * m) time, O(1) extra space.

---

## 12. Final Summary

- **Pattern:** Two-pointer, two-pass technique: forward scan to detect a subsequence match, backward scan to shrink it to the tightest window
- **Core Idea:** A forward pass finds THAT a match exists; a backward pass from the same endpoint finds exactly how tight its start can be
- **Time:** O(n * m)
- **Space:** O(1) extra
- **Most Important Observation:** The forward scan's match start is not necessarily the tightest one; a backward re-match from the same end always finds the truly tightest start
- **Interview Difficulty:** Hard
- **One-line memory trick:** Match forward to find an end, then match backward from that end to find the tightest start

---

# Practice in the code editor

## Problem

Given strings s1 and s2, return the minimum contiguous substring part of s1, so that s2 is a subsequence of the part.

If there is no such window in s1 that covers all characters in s2, the original problem returns the empty string. On this site, print the text (none) instead in that case, so the output is never an empty line.

If there are multiple such minimum-length windows, return the one with the left-most starting index.

A subsequence of a string is a new string formed from the original string by deleting some (possibly none) of the characters without changing the relative order of the remaining characters. Unlike a substring, the characters of s2 do not need to be adjacent inside the window, but they must appear in the same order as in s2.

The window itself must be a contiguous substring of s1. Among all windows of s1 that contain s2 as a subsequence, choose the shortest one; among windows of that shortest length, choose the one that starts furthest to the left.

Input format: The first line contains the string s1. The second line contains the string s2.

Output format: Print the minimum window substring of s1 on a single line, or print (none) if no window of s1 contains s2 as a subsequence.

## Examples

**Example 1**

```
Input:  s1 = "abcdebdde", s2 = "bde"
Output: "bcde"
```

"bcde" is the answer because it occurs before "bdde", which has the same length. "deb" is not a smaller window because the characters of s2 in the window must occur in order.
**Example 2**

```
Input:  s1 = "jmeqksfrsdyypylxrxztz", s2 = "ec"
Output: (none)
```

s1 contains an 'e' but no 'c' at all, so no window of s1 has "ec" as a subsequence. The original problem would return "", and this site prints (none).

## Constraints

- `1 <= s1.length <= 2 * 10^4`
- `1 <= s2.length <= 100`
- `s1 and s2 consist of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Scan S forward with a second pointer into T, advancing that pointer whenever characters match, until all of T has been matched as a subsequence.

</details>

<details><summary>Hint 2</summary>

Once a full match completes, scan backward from that point, matching T in reverse, to find the tightest possible starting point for a window ending there.

</details>

<details><summary>Hint 3</summary>

After recording a window, resume the forward scan from just past that window's start (not its end), since a better overlapping window could still exist nearby.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string S, T;
    cin >> S >> T;

    // Write your solution here.
    // Print the minimum-length contiguous substring of S that contains T
    // as a subsequence. If none exists, print "(none)".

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
        // Print the minimum-length contiguous substring of S that contains T
        // as a subsequence. If none exists, print "(none)".
    }
}

```

**python**

```python
def main():
    s = input().strip()
    t = input().strip()

    # Write your solution here.
    # Print the minimum-length contiguous substring of S that contains T
    # as a subsequence. If none exists, print "(none)".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];
const t = data[1];

// Write your solution here.
// Print the minimum-length contiguous substring of S that contains T
// as a subsequence. If none exists, print "(none)".

```

## Sample test cases

**Test 1**

Input:

```
abcdebdde
bde
```

Expected output:

```
bcde
```
**Test 2**

Input:

```
jmeqksfrsdyypylxrxztz
ec
```

Expected output:

```
(none)
```

