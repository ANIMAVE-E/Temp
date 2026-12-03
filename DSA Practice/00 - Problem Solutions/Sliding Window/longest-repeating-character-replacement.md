# Longest Repeating Character Replacement

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: sliding-window · Category: Sliding Window

> Brute force to optimized: rechecking every window from scratch versus a single coordinated sliding window tracking the most frequent character's count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/longest-repeating-character-replacement  
Code editor: https://algorithmxlr8.io/solve-dsa/longest-repeating-character-replacement

## 1. Problem Statement

Given a string **s** consisting of only uppercase English letters, and an integer **k**, you may replace at most k characters of s with any other uppercase letter. Return the length of the longest substring containing a single repeated letter that can be achieved this way.

![](../images/longest-repeating-character-replacement/1785005231492-823775922.png)

*Grow the window; shrink it only when the replacements needed exceed the budget k*

| Aspect | Detail |
|---|---|
| Input | A string s of uppercase letters, and an integer k, the maximum number of allowed replacements |
| Output | The length of the longest substring that can be made into all one letter using at most k replacements |
| Goal | Find this efficiently, without trying every possible substring and replacement combination directly |
| Constraints | 1 <= s.length <= 10^5; s consists of only uppercase English letters; 0 <= k <= s.length |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Looking for the LONGEST substring meeting a condition | A variable-size sliding window, growing and shrinking as needed |
| The condition involves a limited BUDGET of allowed changes (k replacements) | Track how many characters would need to change within the window, comparing it against the budget |
| "Changing the minority characters to match the majority" is the natural strategy | Track the count of the single MOST FREQUENT character seen in the window; everything else is what would need replacing |

---

## 3. Understand the Problem

Given a string s of uppercase letters and an integer k, find the length of the longest substring that can be turned into all one repeated letter using at most k character replacements.

> **Analogy: Repainting a Group's Jerseys to Match**
> 
> Like looking at a lineup of teammates wearing a mix of jersey colors and figuring out the largest consecutive group you could repaint into a single solid color, using only a limited number of repaints.

![](../images/longest-repeating-character-replacement/1785005234004-526594464.png)

*Repaint the minority jerseys within a group, using a limited repaint budget, to find the largest solid-color group*

---

## 4. Understand with Examples

### Example: s = "ABAB", k = 2

| Step | Result | Why |
|---|---|---|
| Replace the two B's with A's (or vice versa) | "AAAA" or "BBBB" | Exactly 2 replacements are needed, which fits within the budget of k=2 |
| Answer | 4 | The entire string can be made into one repeated letter |

### Example: s = "AABABBA", k = 1

| Step | Result | Why |
|---|---|---|
| The substring "ABBA" replaced at one character, e.g. changing the first A to B | length 4 | Only 1 replacement is needed to make this substring "BBBB" |
| Answer | 4 | No longer substring can be made uniform using only 1 replacement |

### Edge case: k equals the length of s

When k is large enough to replace every character, the entire string can always be made into one repeated letter, so the answer is simply the full length of s.

---

## 5. How Should We Think?

Before trying every substring and counting replacements from scratch, notice that a window's replacement cost depends only on its single most frequent character.

> 💡 **Building the Intuition**
> 
> Observation 1: Within any window, the cheapest way to make every character the same is to keep the MOST FREQUENT character as-is and replace every other character in the window.  
>   
> Observation 2: This means the number of replacements a window needs is exactly (window length) minus (the count of its most frequent character).  
>   
> Observation 3: Grow a window from the right, tracking a running count of each letter seen and the highest single count among them. Whenever the window's required replacements exceed k, shrink from the left.  
>   
> Observation 4: A subtle but important detail: the tracked "highest count so far" never needs to decrease, even after shrinking, since a window can only ever grow to be at least as long as the best one already found; this simplifies the bookkeeping without affecting correctness.  
>   
> Whenever a problem asks for the longest window where "changing up to k elements to match the majority" is a valid strategy, tracking the count of the single most frequent element, alongside a variable-size sliding window, solves it in one pass.

This "track the most frequent element, and treat everything else as the cost to fix" idea is the core trick that makes this problem tractable in linear time.

---

## 6. Brute Force Solution

For every possible starting position, extend the window one character at a time, checking after each extension whether the required replacements still fit within the budget k.

### Step by step algorithm

- For every possible starting position, extend the window one character at a time, maintaining a count of each letter seen so far in this window.
- At each extension, compute the window length minus its most frequent character's count; if this fits within k, update the best length found.

**python**

```python
def character_replacement(s, k):
    n = len(s)
    best = 0
    for start in range(n):
        count = {}
        max_count = 0
        for end in range(start, n):
            count[s[end]] = count.get(s[end], 0) + 1                    # extend the window by one character
            max_count = max(max_count, count[s[end]])
            length = end - start + 1
            if length - max_count <= k:                                   # replacements needed fit within the budget k
                best = max(best, length)
    return best


if __name__ == "__main__":
    print(character_replacement("ABAB", 2))
```

**java**

```java
import java.util.*;

public class Main {
    int characterReplacement(String s, int k) {
        int n = s.length();
        int best = 0;
        for (int start = 0; start < n; start++) {
            Map<Character, Integer> count = new HashMap<>();
            int maxCount = 0;
            for (int end = start; end < n; end++) {
                count.merge(s.charAt(end), 1, Integer::sum);                    // extend the window by one character
                maxCount = Math.max(maxCount, count.get(s.charAt(end)));
                int length = end - start + 1;
                if (length - maxCount <= k) {                                     // replacements needed fit within the budget k
                    best = Math.max(best, length);
                }
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.characterReplacement("ABAB", 2));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int characterReplacement(string s, int k) {
    int n = (int)s.size();
    int best = 0;
    for (int start = 0; start < n; start++) {
        unordered_map<char,int> count;
        int maxCount = 0;
        for (int end = start; end < n; end++) {
            count[s[end]]++;                                                   // extend the window by one character
            maxCount = max(maxCount, count[s[end]]);
            int length = end - start + 1;
            if (length - maxCount <= k) {                                        // replacements needed fit within the budget k
                best = max(best, length);
            }
        }
    }
    return best;
}

int main() {
    cout << characterReplacement("ABAB", 2) << endl;
    return 0;
}
```

### Why the code is written this way

- A fresh count map is built for each starting position, since each independent window's letter counts need to be tracked separately.
- max_count is updated every time a character is added, always reflecting the single most frequent letter seen so far in the current window.
- The check (length minus max_count at most k) directly encodes "the number of characters that would need replacing fits within budget".

---

## 7. Analyze the Brute Force

Every window's true replacement cost is computed directly, so the correct longest valid substring is always found.

> **Time and Space Complexity**
> 
> **Time:** O(n squared) in the worst case, since each of the n starting positions can extend up to n characters.  
> **Space:** O(1) extra, since only 26 possible letters are ever tracked.

**Limitation:** restarting the character counts from scratch at every new starting position ignores that a single coordinated sliding window, growing and shrinking together, can answer the same question in one linear pass.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force treats every starting position independently, discarding useful information between them. Instead, grow a single window from the right, tracking both a running letter-frequency count and the highest single count seen (the most frequent letter in the current window). Whenever the window's implied replacement cost (window length minus that highest count) exceeds k, shrink from the left by one position. Since the window only ever grows overall (it never needs to shrink below its previous best length), the entire process runs in a single linear pass.

Maintain a window with a left and right boundary, along with a frequency count of letters in the window and the highest such count seen. Grow the window by advancing right. Whenever (window length minus the highest frequency count) exceeds k, shrink from the left by one position. Track the maximum window length seen throughout.

---

## 9. Optimized Solution

Grow the window from the right, tracking the most frequent character's count, and shrink from the left only when the replacement budget is exceeded.

### Dry run for s = "AABABBA", k = 1

| right | Character added | Window (after any shrink) | Needed replacements | Best length so far | Why |
|---|---|---|---|---|---|
| 0 | A | "A" | 0 | 1 | Window fits within budget, no shrink needed |
| 1 | A | "AA" | 0 | 2 | Window fits within budget, no shrink needed |
| 2 | B | "AAB" | 1 | 3 | Needs exactly 1 replacement, still within budget k=1 |
| 3 | A | "AABA" | 1 | 4 | Needs exactly 1 replacement, still within budget k=1 |
| 4 | B | "ABAB" | 1 | 4 | Adding B briefly needs 2 replacements, exceeding k=1; shrinking once from the left (dropping the leading A) brings it back to needing 1 |
| 5 | B | "BABB" | 1 | 4 | Adding B again briefly needs 2 replacements; shrinking once from the left (dropping the next A) brings it back to needing 1 |
| 6 | A | "ABBA" | 1 | 4 | Adding A briefly needs 2 replacements; shrinking once from the left (dropping a B) brings it back to needing 1 |

**python**

```python
def character_replacement(s, k):
    count = [0] * 26
    left = 0
    max_count = 0
    best = 0
    for right in range(len(s)):
        idx = ord(s[right]) - ord('A')
        count[idx] += 1
        max_count = max(max_count, count[idx])                             # the most frequent character seen in the window so far
        while (right - left + 1) - max_count > k:                            # too many replacements would be needed, shrink
            count[ord(s[left]) - ord('A')] -= 1
            left += 1
        best = max(best, right - left + 1)
    return best


if __name__ == "__main__":
    print(character_replacement("AABABBA", 1))
```

**java**

```java
import java.util.*;

public class Main {
    int characterReplacement(String s, int k) {
        int[] count = new int[26];
        int left = 0;
        int maxCount = 0;
        int best = 0;
        for (int right = 0; right < s.length(); right++) {
            int idx = s.charAt(right) - 'A';
            count[idx]++;
            maxCount = Math.max(maxCount, count[idx]);                             // the most frequent character seen in the window so far
            while ((right - left + 1) - maxCount > k) {                              // too many replacements would be needed, shrink
                count[s.charAt(left) - 'A']--;
                left++;
            }
            best = Math.max(best, right - left + 1);
        }
        return best;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.characterReplacement("AABABBA", 1));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int characterReplacement(string s, int k) {
    vector<int> count(26, 0);
    int left = 0;
    int maxCount = 0;
    int best = 0;
    for (int right = 0; right < (int)s.size(); right++) {
        int idx = s[right] - 'A';
        count[idx]++;
        maxCount = max(maxCount, count[idx]);                                    // the most frequent character seen in the window so far
        while ((right - left + 1) - maxCount > k) {                                // too many replacements would be needed, shrink
            count[s[left] - 'A']--;
            left++;
        }
        best = max(best, right - left + 1);
    }
    return best;
}

int main() {
    cout << characterReplacement("AABABBA", 1) << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n), since left and right each advance forward at most n times total across the whole pass.  
> **Space:** O(1) extra, since only 26 possible letters are ever tracked.

### Why This Works

A window's cheapest path to becoming uniform is always to keep its most frequent letter and replace everything else, so (window length minus most-frequent-count) is exactly the true minimum number of replacements that window needs. Once this exceeds k, shrinking from the left removes exactly one character, and repeating the check ensures the window only ever holds a state where the replacement cost is within budget, or is in the process of being corrected back into budget.

| Case | What happens |
|---|---|
| Window's replacement cost is within budget k | Keep growing the window by advancing right |
| Window's replacement cost exceeds budget k | Shrink the window from the left by exactly one position |

### Code walkthrough

- The frequency count is updated every time a character enters the window (on growth) or leaves it (on shrink), always reflecting the window's current contents.
- max_count is intentionally never decreased when the window shrinks; this looks like it might introduce a subtle bug, but since the algorithm only cares about the LONGEST valid window ever found, an outdated (too-high) max_count only ever prevents an unnecessary shrink, never an incorrect answer, since best is only updated using the current, correctly-sized window at each step.
- The while loop shrinks the window by exactly one position whenever the current implied cost exceeds k, keeping the window's cost within budget on the way back down.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (recheck from every start) | O(n squared) | O(1) extra | Each starting position independently re-extends, discarding shared work |
| Optimized (variable-size sliding window) | O(n) | O(1) extra | A single coordinated pass; left and right pointers each move forward at most n times total |

---

## 11. Key Takeaways

The key insight, tracking the count of the single most frequent character in a window as a proxy for its replacement cost, is what turns this problem into a standard variable-size sliding window, the same shape used across many string and array problems.

### Common mistakes

- Recomputing the most frequent character's count from scratch on every shrink, instead of maintaining it incrementally (and understanding why an outdated, too-high value is harmless here).
- Confusing "the window's length minus its most frequent count" with some other unrelated cost formula.
- Shrinking the window more than one position at a time inside the while loop, when a single position at a time is both correct and sufficient here.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| k is 0 | The answer becomes the longest run of a single repeated character already present in s, with no replacements allowed at all |
| s consists of only one distinct letter | The entire string already qualifies, regardless of k, since 0 replacements are ever needed |

### Interview tips

- Explicitly state the "keep the majority letter, replace the rest" insight out loud, since recognizing this reframes the entire problem into a simple count comparison.

> **If The Interviewer Says This, Think This**
> 
> "Find the longest substring where up to k characters can be changed to make it uniform" points toward tracking the count of the single most frequent character within a variable-size sliding window.

### Interview Follow-up Questions

- How would this change if replacements had different costs depending on which letter was being changed to which? The simple "length minus most-frequent-count" formula would no longer directly apply, and a more general weighted approach would be needed.
- What if you needed to return the actual substring, not just its length? Track the best window's starting index and length together, updating both whenever a new best length is found.
- How would you solve this if only two specific characters could ever be interchanged (a more limited case)? A similar sliding window, tracking counts of just those two characters, would apply directly.

### Pattern Connections

- Shares its variable-size sliding window shape with Minimum Size Subarray Sum, though the growth/shrink CONDITION differs (a replacement-budget check here, versus a sum threshold there).
- The same "track the count of the most frequent/least frequent element as a proxy for a cost" idea reappears in Max Consecutive Ones III, a very similar problem where the "replacement" is specifically 0s becoming 1s.

> **Complexity Summary**
> 
> Brute force: O(n squared) time, O(1) space.  
> Optimized (variable-size sliding window): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** Variable-size sliding window, tracking the count of the most frequent character as a proxy for replacement cost
- **Core Idea:** A window's minimum replacement cost is its length minus its most frequent character's count; shrink whenever this cost exceeds the budget k
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** Keeping the majority letter and replacing everything else is always the cheapest way to make a window uniform
- **Interview Difficulty:** Medium
- **One-line memory trick:** Track the majority letter's count; shrink only when replacing the rest would cost more than k

---

# Practice in the code editor

## Problem

You are given a string s and an integer k. You can choose any character of the string and change it to any other uppercase English character. You can perform this operation at most k times.

Return the length of the longest substring containing the same letter you can get after performing the above operations.

A substring is a contiguous part of s. A window can be turned into a single repeated letter exactly when the number of characters in it that differ from its most frequent letter is at most k.

Input format: The first line contains the string s. The second line contains the integer k.

Output format: Print a single integer, the length of the longest substring of one repeated letter that can be obtained.

## Examples

**Example 1**

```
Input:  s = "ABAB", k = 2
Output: 4
```

Replace the two 'A's with two 'B's or vice versa. The whole string becomes one repeated letter of length 4.
**Example 2**

```
Input:  s = "AABABBA", k = 1
Output: 4
```

Replace the one 'A' in the middle with 'B' and form "AABBBBA". The substring "BBBB" has the longest repeating letters, which is 4. There may exist other ways to achieve this answer too.

## Constraints

- `1 <= s.length <= 10^5`
- `s consists of only uppercase English letters`
- `0 <= k <= s.length`

## Hints

<details><summary>Hint 1</summary>

Within any window, the cheapest way to make it uniform is to keep its most frequent letter and replace everything else.

</details>

<details><summary>Hint 2</summary>

Grow a window from the right, tracking a count of each letter and the highest single count seen.

</details>

<details><summary>Hint 3</summary>

Whenever the window's length minus its most frequent count exceeds k, shrink from the left by one position.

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
    // Print the length of the longest substring that can be made into a
    // single repeated letter using at most k character replacements.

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
        // Print the length of the longest substring that can be made into a
        // single repeated letter using at most k character replacements.
    }
}

```

**python**

```python
def main():
    s = input().strip()
    k = int(input())

    # Write your solution here.
    # Print the length of the longest substring that can be made into a
    # single repeated letter using at most k character replacements.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = data[0];
const k = parseInt(data[1]);

// Write your solution here.
// Print the length of the longest substring that can be made into a
// single repeated letter using at most k character replacements.

```

## Sample test cases

**Test 1**

Input:

```
ABAB
2
```

Expected output:

```
4
```
**Test 2**

Input:

```
AABABBA
1
```

Expected output:

```
4
```

