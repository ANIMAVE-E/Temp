# Reorganize String

Difficulty: **Advanced** · Level 3 · 11 min read · Tags: heap, greedy, string · Category: Heaps

> Brute force to optimized: searching permutations versus a feasibility check plus a greedy max-heap construction that avoids adjacent repeats.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/reorganize-string  
Code editor: https://algorithmxlr8.io/solve-dsa/reorganize-string

## 1. Problem Statement

**Problem Summary:** Given a string s, rearrange its characters so that no two adjacent characters are the same. Return any valid rearrangement, or an empty string if no valid rearrangement exists.

![](../images/reorganize-string/1785407880916-131585584.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | s, a string of lowercase letters |
| Output | A rearrangement with no two adjacent equal characters, or an empty string |
| Goal | Build a valid arrangement directly, using character frequency, rather than searching permutations |
| Constraints | 1 <= s.length <= 500 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| If one character is too frequent, no valid arrangement is possible | A feasibility check: the most frequent character's count cannot exceed ceil(n/2) |
| At every position, the best choice is whichever remaining character is most frequent (and not just placed) | A max-heap by remaining count, always picking greedily |

---

## 3. Understand the Problem

Rearrange the characters of s so that no two identical characters end up next to each other, if such an arrangement is possible at all.

> **Analogy: Seating Guests So No Two From the Same Group Sit Together**
> 
> Picture seating people from different groups in a row, needing to avoid ever placing two people from the same group next to each other. Always seating the LARGEST remaining group next (as long as it wasn't just seated) spreads that group out as evenly as possible.

![](../images/reorganize-string/1785407882740-271580988.png)

*If the most frequent character exceeds ceil(n/2), no valid arrangement exists*

---

## 4. Understand with Examples

### Example: s = "aab"

One valid rearrangement is "aba", with no two adjacent characters equal.

### Example: s = "aaab"

The character 'a' appears 3 times in a string of length 4, exceeding ceil(4/2) = 2, so no valid arrangement exists, and the answer is an empty string.

---

## 5. How Should We Think?

Before searching through permutations, notice that a simple frequency check determines feasibility immediately, and a greedy "always place the most frequent remaining character" strategy builds a valid arrangement directly when one exists.

> 💡 **Building the Intuition**
> 
> Observation 1: If any character appears more than ceil(n/2) times, it cannot be spread out enough to avoid at least one adjacent repeat, making the task impossible.  
>   
> Observation 2: When that condition is not violated, greedily placing the currently most frequent remaining character at each position (as long as it was not the character just placed) always succeeds in building a valid arrangement.  
>   
> Observation 3: A max-heap, ordered by remaining count, gives direct access to the currently most frequent character at every step.  
>   
> Observation 4: If the top of the heap is the character just placed, temporarily set it aside and use the SECOND most frequent character instead, then return the first back to the heap.

This leads to a feasibility check followed by a greedy max-heap construction, always placing the most frequent remaining character that was not just used.

---

## 6. Brute Force Solution

Conceptually, try every permutation of the string's characters, checking each for the no-adjacent-repeats property, and return the first valid one found.

### Step by step algorithm

- Generate every distinct permutation of the characters in s.
- Check each permutation for any two adjacent equal characters.
- Return the first valid permutation found, or an empty string if none exists.

**python**

```python
from itertools import permutations

def reorganize_string(s):
    for perm in set(permutations(s)):           # every distinct permutation
        valid = all(perm[i] != perm[i + 1] for i in range(len(perm) - 1))
        if valid:
            return ''.join(perm)
    return ''
```

**java**

```java
import java.util.*;

public class Main {
    // Generating every permutation of up to 500 characters is astronomically infeasible;
    // shown here only to illustrate the brute-force IDEA, not a runnable approach.
    static String reorganizeString(String s) {
        // try every permutation, check adjacency, return the first valid one (conceptual)
        return null;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

// Generating every permutation of up to 500 characters is astronomically infeasible;
// shown here only to illustrate the brute-force IDEA, not a runnable approach.
string reorganizeString(string s) {
    sort(s.begin(), s.end());
    do {
        bool valid = true;
        for (size_t i = 0; i + 1 < s.size(); i++) if (s[i] == s[i + 1]) { valid = false; break; }
        if (valid) return s;
    } while (next_permutation(s.begin(), s.end()));
    return "";
}
```

### Why the code is written this way

- Every distinct arrangement of the characters is generated and checked directly for the no-adjacent-repeats property.
- This is only feasible for extremely short strings, with up to 500 characters it is entirely impractical.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** factorial in the string length, generating every permutation.  
> **Space:** O(n!) in the worst case to store distinct permutations.

**Limitation:** generating permutations is entirely impractical beyond a handful of characters; a direct feasibility check plus greedy construction avoids searching altogether.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why permutation search is unnecessary: a simple frequency check upfront determines whether ANY valid arrangement exists at all, and a greedy strategy builds one directly when it does.  
>   
> What the greedy strategy is: always place the currently most frequent remaining character, unless it was the character just placed, in which case place the next most frequent one instead.  
>   
> How to access the most frequent character quickly: a max-heap ordered by remaining count.  
>   
> The core idea: check feasibility with the ceil(n/2) rule, then greedily build the result using a max-heap, always avoiding immediate repeats.

Count character frequencies. If the maximum frequency exceeds ceil(n divided by 2), return an empty string immediately. Otherwise, use a max-heap by frequency: repeatedly pop the most frequent character; if it matches the last character placed, temporarily pop the next one to place instead, then push the first one back. Decrement counts and push back into the heap as long as they remain positive.

---

## 9. Optimized Solution

### Dry run for s = "aab"

| Step | Heap state (char: count) | Placed |
|---|---|---|
| Start | {'a':2, 'b':1} | - |
| 1 | pop a (most frequent) | 'a' |
| 2 | top is 'a' again, but last placed was 'a'; use 'b' instead | 'b' |
| 3 | only 'a' left (count 1) | 'a' |
| Result | - | "aba" |

![](../images/reorganize-string/1785407885597-525863023.png)

*Optimized flow: max-heap by count, skip the character just placed*

**python**

```python
import heapq
from collections import Counter

def reorganize_string(s):
    n = len(s)
    counts = Counter(s)
    if max(counts.values()) > (n + 1) // 2:
        return ''                                    # infeasible: too many of one character

    heap = [(-cnt, ch) for ch, cnt in counts.items()]
    heapq.heapify(heap)
    result = []
    while heap:
        cnt, ch = heapq.heappop(heap)
        if result and result[-1] == ch:               # avoid repeating the last placed character
            if not heap:
                return ''
            cnt2, ch2 = heapq.heappop(heap)
            result.append(ch2)
            if cnt2 + 1 < 0:
                heapq.heappush(heap, (cnt2 + 1, ch2))
            heapq.heappush(heap, (cnt, ch))
        else:
            result.append(ch)
            if cnt + 1 < 0:
                heapq.heappush(heap, (cnt + 1, ch))
    return ''.join(result)
```

**java**

```java
import java.util.*;

public class Main {
    static String reorganizeString(String s) {
        int n = s.length();
        Map<Character, Integer> counts = new HashMap<>();
        for (char c : s.toCharArray()) counts.merge(c, 1, Integer::sum);
        for (int cnt : counts.values()) {
            if (cnt > (n + 1) / 2) return "";              // infeasible: too many of one character
        }

        PriorityQueue<int[]> heap = new PriorityQueue<>((a, b) -> b[0] - a[0]);
        for (Map.Entry<Character, Integer> e : counts.entrySet()) heap.offer(new int[]{e.getValue(), e.getKey()});

        StringBuilder result = new StringBuilder();
        while (!heap.isEmpty()) {
            int[] first = heap.poll();
            char ch = (char) first[1];
            if (result.length() > 0 && result.charAt(result.length() - 1) == ch) {   // avoid a repeat
                if (heap.isEmpty()) return "";
                int[] second = heap.poll();
                result.append((char) second[1]);
                if (second[0] - 1 > 0) heap.offer(new int[]{second[0] - 1, second[1]});
                heap.offer(first);
            } else {
                result.append(ch);
                if (first[0] - 1 > 0) heap.offer(new int[]{first[0] - 1, first[1]});
            }
        }
        return result.toString();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

string reorganizeString(string s) {
    int n = s.size();
    unordered_map<char,int> counts;
    for (char c : s) counts[c]++;
    for (auto& [ch, cnt] : counts) if (cnt > (n + 1) / 2) return "";   // infeasible

    priority_queue<pair<int,char>> heap;
    for (auto& [ch, cnt] : counts) heap.push({cnt, ch});

    string result;
    while (!heap.empty()) {
        auto [cnt, ch] = heap.top(); heap.pop();
        if (!result.empty() && result.back() == ch) {         // avoid a repeat
            if (heap.empty()) return "";
            auto [cnt2, ch2] = heap.top(); heap.pop();
            result += ch2;
            if (cnt2 - 1 > 0) heap.push({cnt2 - 1, ch2});
            heap.push({cnt, ch});
        } else {
            result += ch;
            if (cnt - 1 > 0) heap.push({cnt - 1, ch});
        }
    }
    return result;
}
```

### Why This Works

The ceil(n/2) feasibility rule exactly captures whether a character is too frequent to ever be spread out enough. Given that feasibility holds, always placing the most frequent remaining character (deferring to the second most frequent only when the top would repeat the last placed character) provably succeeds in building a valid arrangement, since it keeps every character's count draining as evenly as possible relative to its frequency.

> **Time and Space Complexity**
> 
> **Time:** O(n log k), where k is the number of distinct characters, each of n placements triggering an O(log k) heap operation.  
> **Space:** O(k) for the heap.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search permutations) | Factorial | O(n!) | Completely impractical beyond tiny strings. |
| Optimized (feasibility check plus greedy max-heap) | O(n log k) | O(k) | The expected answer, a dramatic complexity improvement. |

---

## 11. Key Takeaways

Reorganize String combines a simple feasibility check (the ceil(n/2) rule) with a greedy max-heap construction, always placing the most frequent remaining character while avoiding an immediate repeat.

### Common Mistakes

- Using n divided by 2 (floor) instead of ceil(n/2) for the feasibility check, which is incorrect for odd-length strings.
- Forgetting to temporarily set aside and later restore the top character when it would repeat the last placed one.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A single character string | Trivially valid, returned as is. |
| A string where one character makes up more than half (rounded up) | No valid arrangement exists; return an empty string. |

### Interview Tips

Stating the feasibility rule explicitly before describing the greedy construction shows the full reasoning: first determine if an answer can exist, then show how to build one.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"how do you know if it's even possible"**, think: the most frequent character's count must not exceed ceil(n/2).  
> If the interviewer says **"how do you build a valid arrangement"**, think: greedily place the most frequent remaining character, using a max-heap, and avoid repeating the previous one.

### Interview Follow-up Questions

- How would you adapt this to guarantee no two characters within distance k are equal, a generalization of this problem?
- How would you count the total number of valid rearrangements, not just produce one?

### Pattern Connections

- Task Scheduler, a closely related problem using the same frequency-based greedy and cooldown idea.
- Any "spread out the most frequent items as evenly as possible" problem, solved with a max-heap.

> **Complexity Summary**
> 
> The brute force runs in factorial time. The optimized feasibility-check-plus-greedy-heap approach runs in O(n log k) time and O(k) space.

---

## 12. Final Summary

- **Pattern:** a feasibility check (ceil(n/2) rule) combined with a greedy max-heap construction.
- **Core Idea:** reject immediately if any character is too frequent; otherwise, always place the most frequent remaining character, deferring to the second most frequent only to avoid repeating the last placed one.
- **Time:** factorial for the brute force, O(n log k) for the optimized approach.
- **Space:** O(n!) for the brute force, O(k) for the optimized approach.
- **Most Important Observation:** a simple frequency threshold determines feasibility, and a greedy max-heap construction succeeds whenever that threshold is met.
- **Interview Difficulty:** a well-known greedy-plus-heap problem, quick once the feasibility rule and heap-skip logic are recognized.
- **One line memory trick:** ceil(n/2) feasibility check, then max-heap greedy placement, skipping immediate repeats.

---

# Practice in the code editor

## Problem

Given a string s, rearrange the characters of s so that any two adjacent characters are not the same.

Return any possible rearrangement of s or return "" if not possible.

A rearrangement must use every character of s exactly as many times as it appears in s; only the order changes. Such a rearrangement exists exactly when no character appears more than (s.length + 1) / 2 times (rounded down). For example "aab" can become "aba", but in "aaab" the letter a appears 3 times out of 4, so two a's would always end up next to each other.

When several valid rearrangements exist, any one of them is accepted.

Input format: a single line containing s.

Output format: print one valid rearrangement of s. If no valid rearrangement exists, print an empty line (nothing).

## Examples

**Example 1**

```
Input:  s = "aaab"
Output: 
```

The letter a appears 3 times but a string of length 4 can hold at most (4 + 1) / 2 = 2 non-adjacent a's. No valid rearrangement exists, so the output is empty.

## Constraints

- `1 <= s.length <= 500`
- `s consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

If the most frequent character's count exceeds ceil(n/2), no valid arrangement exists.

</details>

<details><summary>Hint 2</summary>

Use a max-heap ordered by remaining character count.

</details>

<details><summary>Hint 3</summary>

Always place the most frequent remaining character, unless it repeats the last one placed; in that case, use the next most frequent instead.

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
    // Print a valid rearrangement with no two adjacent equal characters, or nothing.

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
        // Print a valid rearrangement with no two adjacent equal characters, or nothing.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print a valid rearrangement with no two adjacent equal characters, or nothing.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const s = require('fs').readFileSync(0, 'utf-8').trim();

// Write your solution here.
// Print a valid rearrangement with no two adjacent equal characters, or nothing.

```

## Sample test cases

**Test 1**

Input:

```
aaab
```

Expected output:

```

```

