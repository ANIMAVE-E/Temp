# Maximum Number of Occurrences of a Substring

Difficulty: **Advanced** · Level 3 · 8 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: checking every length from minSize to maxSize versus recognizing only the shortest length ever needs checking.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-number-of-occurrences-of-a-substring  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-number-of-occurrences-of-a-substring

## 1. Problem Statement

Given a string **s**, return the maximum number of occurrences of any substring under these rules: the number of unique characters in the substring must be at most **maxLetters**, and the substring's length must be between **minSize** and **maxSize** (inclusive).

![](../images/maximum-number-of-occurrences-of-a-substring/1785009635196-289938000.png)

*Only substrings of length minSize ever need checking, since shorter never hurts frequency*

| Aspect | Detail |
|---|---|
| Input | A string s, and integers maxLetters, minSize, maxSize |
| Output | The maximum number of occurrences of any single substring satisfying both the unique-character limit and the length range |
| Goal | Find this without checking every possible length between minSize and maxSize separately |
| Constraints | 1 <= s.length <= 10^5; 1 <= maxLetters <= 26; 1 <= minSize <= maxSize <= min(26, s.length); s consists of lowercase English letters |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A length RANGE (minSize to maxSize) is allowed, but the goal is maximizing occurrence COUNT | Shorter substrings are always at least as frequent as longer ones, so only the shortest allowed length (minSize) ever needs checking |
| A fixed length (minSize) needs to be scanned across the whole string | A fixed-size sliding window of length minSize |
| Counting occurrences of each substring seen | A hash map from substring to frequency count |

---

## 3. Understand the Problem

Given a string s and constraints maxLetters, minSize, maxSize, find the highest occurrence count achievable by any substring that has at most maxLetters distinct characters and a length somewhere between minSize and maxSize.

> **Analogy: Why Check Every Length When Shorter Always Wins?**
> 
> Like searching for the most frequently repeated phrase in a speech, but noticing that trimming any qualifying long phrase down to its first few words can only make it appear at least as often (since every occurrence of the long phrase is also an occurrence of its shorter prefix), and trimming can only reduce or keep the same the number of distinct letters used. So there's never a reason to check anything longer than the shortest allowed phrase length.

![](../images/maximum-number-of-occurrences-of-a-substring/1785009637105-634890966.png)

*A longer substring's frequency is always dominated by its minSize-length prefix, so only that length matters*

---

## 4. Understand with Examples

### Example: s = "aababcaab", maxLetters = 2, minSize = 3, maxSize = 4

| Step | Result | Why |
|---|---|---|
| The length-3 substring "aab" appears at indices 0 and 6, both with only 2 distinct letters ('a', 'b') | Occurrence count: 2 | This is the highest occurrence count among all qualifying substrings, of any allowed length |
| Answer | 2 | No substring (of length 3 or 4) achieves a higher occurrence count while staying within the 2-distinct-letter limit |

### Example: s = "aaaa", maxLetters = 1, minSize = 3, maxSize = 3

| Step | Result | Why |
|---|---|---|
| The length-3 substring "aaa" appears at indices 0 and 1, both using only 1 distinct letter | Occurrence count: 2 | Both possible length-3 substrings of "aaaa" are identical and qualify |
| Answer | 2 | This is the maximum occurrence count achievable |

---

## 5. How Should We Think?

Before checking every length from minSize to maxSize separately, notice that the maxSize upper bound turns out to be a red herring for maximizing occurrence count.

> 💡 **Building the Intuition**
> 
> Observation 1: If a substring of length L (L > minSize) qualifies (has at most maxLetters distinct characters), then its length-minSize PREFIX also qualifies, since a prefix can never have MORE distinct characters than the full substring.  
>   
> Observation 2: Every occurrence of the length-L substring in s is also an occurrence of its length-minSize prefix at that same starting position, so the prefix's occurrence count is always greater than or equal to the full substring's.  
>   
> Observation 3: This means the best possible answer can always be achieved by some substring of length EXACTLY minSize; checking any longer length can never produce a strictly better answer.  
>   
> Observation 4: Slide a fixed-size window of length minSize across s, and for each window that satisfies the unique-character limit, count its occurrences in a hash map, tracking the maximum count seen.  
>   
> Recognizing that maxSize is irrelevant once this "shorter always wins or ties" argument is established turns an apparently multi-length search into a single fixed-size sliding window pass.

This is the fixed-size sliding window pattern for building a frequency map, combined with the key mathematical insight that the length RANGE constraint (minSize to maxSize) collapses to checking only the single shortest length.

---

## 6. Brute Force Solution

For every length between minSize and maxSize, and every possible starting position of that length, check the unique-character limit and update a frequency map.

### Step by step algorithm

- For every allowed length from minSize to maxSize, and every possible starting position of a substring of that length, count its distinct characters.
- If the distinct-character count is within maxLetters, increment its frequency in a hash map, tracking the maximum frequency seen.

**python**

```python
def max_freq(s, max_letters, min_size, max_size):
    n = len(s)
    freq = {}
    best = 0
    for length in range(min_size, max_size + 1):                            # try every allowed length, not just min_size
        for i in range(n - length + 1):
            sub = s[i:i + length]
            if len(set(sub)) <= max_letters:
                freq[sub] = freq.get(sub, 0) + 1
                best = max(best, freq[sub])
    return best


if __name__ == "__main__":
    print(max_freq("aababcaab", 2, 3, 4))
```

**java**

```java
import java.util.*;

public class Main {
    int maxFreq(String s, int maxLetters, int minSize, int maxSize) {
        int n = s.length();
        Map<String, Integer> freq = new HashMap<>();
        int best = 0;
        for (int length = minSize; length <= maxSize; length++) {                 // try every allowed length, not just minSize
            for (int i = 0; i + length <= n; i++) {
                String sub = s.substring(i, i + length);
                Set<Character> unique = new HashSet<>();
                for (char c : sub.toCharArray()) unique.add(c);
                if (unique.size() <= maxLetters) {
                    freq.merge(sub, 1, Integer::sum);
                    best = Math.max(best, freq.get(sub));
                }
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxFreq("aababcaab", 2, 3, 4));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxFreq(string s, int maxLetters, int minSize, int maxSize) {
    int n = (int)s.size();
    unordered_map<string,int> freq;
    int best = 0;
    for (int length = minSize; length <= maxSize; length++) {                   // try every allowed length, not just minSize
        for (int i = 0; i + length <= n; i++) {
            string sub = s.substr(i, length);
            unordered_set<char> unique(sub.begin(), sub.end());
            if ((int)unique.size() <= maxLetters) {
                best = max(best, ++freq[sub]);
            }
        }
    }
    return best;
}

int main() {
    cout << maxFreq("aababcaab", 2, 3, 4) << endl;
    return 0;
}
```

### Why the code is written this way

- Every length from minSize to maxSize is tried explicitly, since this version does not yet exploit the "shorter always wins" observation.
- A fresh distinct-character check is performed for every substring, since this brute force does not share information between overlapping substrings.
- The frequency map naturally accumulates counts across every starting position and length tried.

---

## 7. Analyze the Brute Force

Every possible substring across every allowed length is checked directly, so the correct maximum is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n * (maxSize - minSize + 1) * maxSize) in the worst case, accounting for every length tried and the cost of building each substring and its character set.  
> **Space:** O(n * maxSize) for storing the substrings in the frequency map.

**Limitation:** checking every length from minSize to maxSize ignores that longer substrings can never achieve a strictly higher occurrence count than their minSize-length prefixes, making all of that extra work unnecessary.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force checks every length from minSize to maxSize, but longer substrings are always dominated in frequency by their minSize-length prefix. So instead, only ever check substrings of length exactly minSize: slide a fixed-size window of that length across s, and whenever a window satisfies the maxLetters limit, record its occurrence in a hash map, tracking the maximum count seen. maxSize never needs to be referenced at all in the final solution.

Slide a fixed-size window of length minSize across s. For each window, count its distinct characters; if that count is within maxLetters, increment its entry in a frequency hash map and update the running maximum.

---

## 9. Optimized Solution

Slide a fixed-size window of length minSize across s, tracking a frequency map of qualifying substrings.

### Dry run for s = "aababcaab", maxLetters = 2, minSize = 3

| i | Substring | Distinct chars | Qualifies? | Frequency after | Best so far |
|---|---|---|---|---|---|
| 0 | "aab" | 2 (a, b) | Yes | 1 | 1 |
| 1 | "aba" | 2 (a, b) | Yes | 1 | 1 |
| 2 | "bab" | 2 (a, b) | Yes | 1 | 1 |
| 3 | "abc" | 3 (a, b, c) | No, skipped | - | 1 |
| 4 | "bca" | 3 (a, b, c) | No, skipped | - | 1 |
| 5 | "caa" | 2 (a, c) | Yes | 1 | 1 |
| 6 | "aab" | 2 (a, b) | Yes | 2 (seen before at i=0) | 2 |

**python**

```python
def max_freq(s, max_letters, min_size, max_size):
    freq = {}                                                                # note: max_size is never actually used below
    best = 0
    for i in range(len(s) - min_size + 1):                                   # only ever check windows of length min_size
        sub = s[i:i + min_size]
        if len(set(sub)) <= max_letters:
            freq[sub] = freq.get(sub, 0) + 1                                # shorter, more frequent substrings always dominate longer ones
            best = max(best, freq[sub])
    return best


if __name__ == "__main__":
    print(max_freq("aababcaab", 2, 3, 4))
```

**java**

```java
import java.util.*;

public class Main {
    int maxFreq(String s, int maxLetters, int minSize, int maxSize) {
        Map<String, Integer> freq = new HashMap<>();                              // note: maxSize is never actually used below
        int best = 0;
        for (int i = 0; i + minSize <= s.length(); i++) {                          // only ever check windows of length minSize
            String sub = s.substring(i, i + minSize);
            Set<Character> unique = new HashSet<>();
            for (char c : sub.toCharArray()) unique.add(c);
            if (unique.size() <= maxLetters) {
                freq.merge(sub, 1, Integer::sum);                                  // shorter, more frequent substrings always dominate longer ones
                best = Math.max(best, freq.get(sub));
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.maxFreq("aababcaab", 2, 3, 4));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maxFreq(string s, int maxLetters, int minSize, int maxSize) {
    unordered_map<string,int> freq;                                             // note: maxSize is never actually used below
    int best = 0;
    for (int i = 0; i + minSize <= (int)s.size(); i++) {                          // only ever check windows of length minSize
        string sub = s.substr(i, minSize);
        unordered_set<char> unique(sub.begin(), sub.end());
        if ((int)unique.size() <= maxLetters) {
            best = max(best, ++freq[sub]);                                        // shorter, more frequent substrings always dominate longer ones
        }
    }
    return best;
}

int main() {
    cout << maxFreq("aababcaab", 2, 3, 4) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n * minSize), since each of the roughly n windows costs O(minSize) to build its substring and count distinct characters.  
> **Space:** O(n * minSize) for the frequency map in the worst case.

### Why This Works

Any qualifying substring longer than minSize has a length-minSize prefix that also qualifies (fewer or equal distinct characters) and occurs at least as often (every occurrence of the longer substring is also an occurrence of its prefix at the same position), so the best achievable frequency is always found among length-minSize substrings alone, making maxSize irrelevant to the final answer.

| Case | What happens |
|---|---|
| Window has at most maxLetters distinct characters | Increment its frequency in the hash map and update the running maximum |
| Window exceeds maxLetters distinct characters | Skip it entirely; it never contributes to the frequency map |

### Code walkthrough

- The window is always exactly minSize characters, built freshly at each position (rebuilding is acceptable here since minSize is capped at 26, keeping the per-window cost small).
- A Set (or equivalent) is used to count distinct characters within each window before deciding whether it qualifies.
- freq accumulates counts across every qualifying window position, and best tracks the running maximum.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (check every length from minSize to maxSize) | O(n * (maxSize - minSize + 1) * maxSize) | O(n * maxSize) | Every allowed length is checked separately, even though longer lengths can never beat their minSize-length prefix |
| Optimized (fixed-size window of length minSize only) | O(n * minSize) | O(n * minSize) | Only the shortest allowed length is ever checked, since it always dominates in frequency |

---

## 11. Key Takeaways

The key insight is entirely mathematical: since occurrence count can only decrease (or stay the same) as substring length increases, the length RANGE constraint collapses to checking only the shortest allowed length, making maxSize irrelevant to the algorithm.

### Common mistakes

- Checking every length from minSize to maxSize without first recognizing that longer lengths are always dominated by minSize in occurrence count, wasting significant work.
- Forgetting to still check the maxLetters (distinct character) constraint even at the reduced length; the length reduction to minSize doesn't remove that constraint.
- Assuming maxSize must play some role in the final algorithm, when in fact it becomes entirely irrelevant once the domination argument is established.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| minSize equals maxSize | The domination argument is moot (only one length exists anyway), and the same fixed-size window approach applies directly |
| No substring of length minSize satisfies maxLetters | The answer is 0, since no qualifying substring exists at all |
| s is very short (close to minSize itself) | Very few or even zero windows may exist; the algorithm handles this naturally via its loop bounds |

### Interview tips

- Explicitly prove (or at least state clearly) why longer substrings can never beat their minSize-length prefix in occurrence count, since this insight is what allows maxSize to be discarded entirely; skipping this justification makes the solution look like an unexplained shortcut.

> **If The Interviewer Says This, Think This**
> 
> "Maximize occurrence count over a RANGE of allowed lengths" (as opposed to minimizing or matching a range) points toward checking only the shortest allowed length, since occurrence count is monotonically non-increasing as length grows.

### Interview Follow-up Questions

- How would the approach change if the goal were to MINIMIZE occurrence count instead? Then longer lengths could matter, and every length from minSize to maxSize would genuinely need checking, since occurrence count only decreases (never increases) with length.
- How would you optimize the per-window distinct-character count further? A fixed-size array of 26 counters, updated incrementally as the window slides (rather than rebuilt from scratch), can reduce the per-window cost from O(minSize) to O(1) amortized.
- What if characters came from a much larger alphabet? The same technique still applies, but the fixed-size counting array would need to become a hash map instead, changing the space complexity slightly.

### Pattern Connections

- A fixed-size sliding window combined with a frequency-counting hash map, similar in shape to Maximum Average Subarray I, but the truly decisive step here is a length-reduction argument that eliminates the need to consider a whole range of window sizes at all.

> **Complexity Summary**
> 
> Brute force: O(n * (maxSize - minSize + 1) * maxSize) time, O(n * maxSize) space.  
> Optimized (fixed-size window of length minSize): O(n * minSize) time, O(n * minSize) space.

---

## 12. Final Summary

- **Pattern:** Fixed-size sliding window (length minSize) with a frequency-counting hash map
- **Core Idea:** Occurrence count can only decrease as substring length grows, so only the shortest allowed length (minSize) ever needs checking
- **Time:** O(n * minSize)
- **Space:** O(n * minSize)
- **Most Important Observation:** A longer qualifying substring's occurrence count is always dominated by its minSize-length prefix, making maxSize irrelevant to the final answer
- **Interview Difficulty:** Medium
- **One-line memory trick:** Only check length-minSize windows; maxSize is a red herring for maximizing frequency

---

# Practice in the code editor

## Problem

Given a string s, return the maximum number of occurrences of any substring under the following rules:
- The number of unique characters in the substring must be less than or equal to maxLetters.
- The substring size must be between minSize and maxSize inclusive.

A substring is a contiguous block of characters. Occurrences are counted for each distinct substring separately, and occurrences may overlap: in "aaaa", the substring "aaa" occurs at index 0 and at index 1, so it occurs twice. If no substring satisfies both rules, the answer is 0.

Input format: The first line contains the string s. The second line contains three integers maxLetters, minSize and maxSize separated by spaces.

Output format: Print a single integer, the maximum number of occurrences.

## Examples

**Example 1**

```
Input:  s = "aababcaab", maxLetters = 2, minSize = 3, maxSize = 4
Output: 2
```

Substring "aab" has 2 occurrences in the original string. It satisfies the conditions: 2 unique letters and size 3 (between minSize and maxSize).
**Example 2**

```
Input:  s = "aaaa", maxLetters = 1, minSize = 3, maxSize = 3
Output: 2
```

Substring "aaa" occurs 2 times in the string. It can overlap.

## Constraints

- `1 <= s.length <= 10^5`
- `1 <= maxLetters <= 26`
- `1 <= minSize <= maxSize <= min(26, s.length)`
- `s consists of only lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

A qualifying substring longer than minSize always has a minSize-length prefix that also qualifies and occurs at least as often.

</details>

<details><summary>Hint 2</summary>

This means only substrings of length exactly minSize ever need to be checked; maxSize turns out to be irrelevant.

</details>

<details><summary>Hint 3</summary>

Slide a fixed-size window of length minSize across s, and for each window with at most maxLetters distinct characters, track its frequency in a hash map.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    int maxLetters, minSize, maxSize;
    cin >> s >> maxLetters >> minSize >> maxSize;

    // Write your solution here.
    // Print the maximum number of occurrences of any substring with at
    // most maxLetters distinct characters and length between minSize and
    // maxSize (inclusive).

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
        int maxLetters = sc.nextInt();
        int minSize = sc.nextInt();
        int maxSize = sc.nextInt();

        // Write your solution here.
        // Print the maximum number of occurrences of any substring with at
        // most maxLetters distinct characters and length between minSize and
        // maxSize (inclusive).
    }
}

```

**python**

```python
def main():
    s = input().strip()
    max_letters, min_size, max_size = map(int, input().split())

    # Write your solution here.
    # Print the maximum number of occurrences of any substring with at
    # most max_letters distinct characters and length between min_size and
    # max_size (inclusive).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];
const [maxLetters, minSize, maxSize] = data[1].split(' ').map(Number);

// Write your solution here.
// Print the maximum number of occurrences of any substring with at
// most maxLetters distinct characters and length between minSize and
// maxSize (inclusive).

```

## Sample test cases

**Test 1**

Input:

```
aababcaab
2 3 4
```

Expected output:

```
2
```
**Test 2**

Input:

```
aaaa
1 3 3
```

Expected output:

```
2
```

