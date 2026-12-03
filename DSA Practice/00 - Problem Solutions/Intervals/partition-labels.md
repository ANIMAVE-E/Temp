# Partition Labels

Difficulty: **Intermediate** · Level 4 · 8 min read · Tags: intervals, greedy, string, hash-table · Category: Intervals

> Brute force to optimized: repeatedly searching for last occurrences versus precomputing them once and greedily extending partitions in a single pass.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/partition-labels  
Code editor: https://algorithmxlr8.io/solve-dsa/partition-labels

## 1. Problem Statement

**Problem Summary:** Given a string s, partition it into as many parts as possible so that each letter appears in at most one part, and return a list of the sizes of these parts. Concatenating the parts in order should reproduce s exactly.

![](../images/partition-labels/1785420756279-977813743.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | s, a string of lowercase letters |
| Output | The sizes of the maximal-count partition where each letter stays within one part |
| Goal | Compute this in a single pass using each letter's last occurrence |
| Constraints | 1 <= s.length <= 500 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Each letter must stay within one contiguous part" | Precompute each letter's last occurrence, then greedily extend the current part to cover it |
| "As many parts as possible" | Close a part as soon as it is safe to do so (greedy), rather than delaying unnecessarily |

---

## 3. Understand the Problem

A valid partition boundary can only be placed at a position where every letter seen so far in the current part has ALREADY had its last occurrence. This means tracking, for the current part, the furthest "last occurrence" among all letters seen so far, and closing the part exactly when the current position reaches that boundary.

> **Analogy: Grouping Guests Who Must All Leave Before the Room Resets**
> 
> Picture guests entering and leaving a room, where knowing each guest's exact departure time in advance lets you determine the earliest point at which the room could be "reset" (all current guests have left) without splitting any guest's visit across two sessions. This problem asks for the same idea applied to letters in a string.

![](../images/partition-labels/1785420758094-373657765.png)

*Precomputing each letter's last occurrence lets a single pass track when the current partition can safely close*

---

## 4. Understand with Examples

### Example: s = "ababcbacadefegdehijhklij"

Result: [9, 7, 8]. "ababcbaca" (9 chars), "defegde" (7 chars), "hijhklij" (8 chars) are the 3 maximal parts.

---

## 5. How Should We Think?

Before trying every possible partition boundary and checking validity, notice that precomputing each letter's LAST occurrence index lets a single left-to-right pass track exactly how far the current partition must extend, closing it the moment the current position catches up to that extent.

> 💡 **Building the Intuition**
> 
> Observation 1: Precomputing the last index of every letter in the string (a single pass, O(n)) gives, for any letter, exactly how far right the current partition must reach if that letter appears in it.  
>   
> Observation 2: Scanning left to right, maintaining a running "end" value as the maximum last-occurrence index among all letters seen SO FAR in the current partition, correctly tracks how far this partition must extend.  
>   
> Observation 3: The partition can safely close exactly when the current index equals this running "end" value, since at that point, every letter seen in the current partition has had its last occurrence already covered.  
>   
> Observation 4: Once closed, a new partition starts fresh at the next index, with its own independent running "end" tracking.

This leads to precomputing last occurrences in one pass, then a second pass tracking the running maximum last-occurrence among letters seen so far, closing a partition exactly when the current index reaches that maximum.

---

## 6. Brute Force Solution

Try every possible partition boundary directly, greedily extending the current partition and checking, for each candidate end position, whether any letter inside the current partition also appears later.

### Step by step algorithm

- Starting a new partition at some index, check its ending letters one at a time, extending as needed.
- For each candidate end index, verify no letter within the current partition range appears again later in the string.
- Once verified safe, close the partition and start the next one.

**python**

```python
def partition_labels_brute(s):
    n = len(s)
    result = []
    start = 0
    while start < n:
        end = start
        i = start
        while i <= end:
            last_occurrence = s.rfind(s[i])                 # scan for the last occurrence, repeatedly
            end = max(end, last_occurrence)
            i += 1
        result.append(end - start + 1)
        start = end + 1
    return result
```

**java**

```java
public class Main {
    static java.util.List<Integer> partitionLabelsBrute(String s) {
        int n = s.length();
        java.util.List<Integer> result = new java.util.ArrayList<>();
        int start = 0;
        while (start < n) {
            int end = start;
            for (int i = start; i <= end; i++) {
                int lastOccurrence = s.lastIndexOf(s.charAt(i));    // scan for the last occurrence, repeatedly
                end = Math.max(end, lastOccurrence);
            }
            result.add(end - start + 1);
            start = end + 1;
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> partitionLabelsBrute(string s) {
    int n = s.size();
    vector<int> result;
    int start = 0;
    while (start < n) {
        int end = start;
        for (int i = start; i <= end; i++) {
            int lastOccurrence = s.rfind(s[i]);                      // scan for the last occurrence, repeatedly
            end = max(end, lastOccurrence);
        }
        result.push_back(end - start + 1);
        start = end + 1;
    }
    return result;
}
```

### Why the code is written this way

- Repeatedly finding the last occurrence of each letter directly enforces the "no letter spans across a boundary" rule.
- Calling rfind/lastIndexOf repeatedly (once per character examined) costs O(n) each time, giving O(n squared) overall.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared), repeated last-occurrence scans.  
> **Space:** O(1) extra (beyond output).

**Limitation:** precomputing every letter's last occurrence ONCE upfront (O(n)), rather than searching repeatedly, reduces the total time to O(n).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why repeated searching is wasteful: a letter's last occurrence index never changes, so computing it once upfront for every letter (a single O(n) pass) avoids ever re-searching for it.  
>   
> The precompute-then-scan structure: first pass builds a map from each letter to its last index in s; second pass walks through s, maintaining a running "end" as the maximum last-index among letters seen so far in the current partition.  
>   
> Closing a partition: exactly when the current index reaches this running "end," since every letter encountered in the current partition has now had its last occurrence accounted for.  
>   
> The core idea: precompute once, then a single greedy pass tracking and closing partitions based on the running maximum last-occurrence.

Precompute last occurrence indices for every letter in one pass. In a second pass, maintain a running "end" as the max last-occurrence among letters seen so far; close and record a partition whenever the current index equals this "end."

---

## 9. Optimized Solution

### Dry run for s = "ababcbaca..." (first partition)

| i | char | last[char] | running end | i == end? |
|---|---|---|---|---|
| 0 | a | 8 | 8 | no |
| 1 | b | 5 | 8 | no |
| ... | ... | ... | 8 | no |
| 8 | a | 8 | 8 | yes, close partition of size 9 |

![](../images/partition-labels/1785420761095-679589360.png)

*A running maximum of last-occurrences determines exactly when the current partition can close*

**python**

```python
def partition_labels(s):
    last = {ch: i for i, ch in enumerate(s)}           # precompute last occurrence, once
    result = []
    start = end = 0
    for i, ch in enumerate(s):
        end = max(end, last[ch])                          # extend to cover this letter's last occurrence
        if i == end:                                        # safe to close here
            result.append(end - start + 1)
            start = i + 1
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static List<Integer> partitionLabels(String s) {
        int[] last = new int[26];
        for (int i = 0; i < s.length(); i++) last[s.charAt(i) - 'a'] = i;   // precompute, once
        List<Integer> result = new ArrayList<>();
        int start = 0, end = 0;
        for (int i = 0; i < s.length(); i++) {
            end = Math.max(end, last[s.charAt(i) - 'a']);                    // extend to cover last occurrence
            if (i == end) {                                                    // safe to close here
                result.add(end - start + 1);
                start = i + 1;
            }
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> partitionLabels(string s) {
    int last[26] = {0};
    for (int i = 0; i < (int)s.size(); i++) last[s[i] - 'a'] = i;              // precompute, once
    vector<int> result;
    int start = 0, end = 0;
    for (int i = 0; i < (int)s.size(); i++) {
        end = max(end, last[s[i] - 'a']);                                        // extend to cover last occurrence
        if (i == end) {                                                            // safe to close here
            result.push_back(end - start + 1);
            start = i + 1;
        }
    }
    return result;
}
```

### Why This Works

Precomputing each letter's last occurrence once means, while scanning left to right, extending the running "end" to the max last-occurrence among letters seen so far correctly represents the furthest point the current partition must reach to safely contain every one of those letters entirely. The moment the current index reaches this "end," it is guaranteed no letter in the current partition appears again later, so closing exactly there is both safe and greedy-optimal (as delaying the close further would only merge in unrelated future letters, producing fewer, larger partitions than necessary).

> **Time and Space Complexity**
> 
> **Time:** O(n), two linear passes.  
> **Space:** O(1) extra (a fixed-size 26-letter map/array), beyond the output.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Repeated last-occurrence search | O(n squared) | O(1) extra | Correct, but slower than necessary. |
| Precompute once, single greedy pass | O(n) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Partition Labels is a clean example of "precompute last occurrences, then greedily extend and close partitions," a technique broadly applicable whenever partition boundaries depend on future positions of already-seen elements.

### Common Mistakes

- Forgetting to reset the "start" position after closing a partition, causing incorrect size calculations for subsequent partitions.
- Recomputing last occurrences repeatedly (as in the brute force) instead of precomputing them once upfront.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Every letter appears exactly once | Each character forms its own partition of size 1. |
| The entire string is one letter repeated | Returns a single partition covering the whole string. |

### Interview Tips

Explicitly stating "precompute last occurrences first, then greedily extend the partition boundary to the running maximum" clarifies the two-phase structure of the solution before coding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"partition so each element stays within one part, maximizing partition count"**, think: precompute each element's last occurrence, then greedily extend and close based on the running maximum.

### Interview Follow-up Questions

- How would you adapt this if elements could repeat with gaps, requiring merging multiple disjoint ranges per letter?
- How would this connect to Merge Intervals if you first built explicit [first, last] ranges per letter?

### Pattern Connections

- Merge Intervals, since this problem is equivalent to building [first occurrence, last occurrence] intervals per letter and merging overlapping ones.
- Any "partition maximally while keeping related elements together" problem, solvable via a running-extent greedy pass.

> **Complexity Summary**
> 
> Repeated last-occurrence searching costs O(n squared) time; precomputing once and scanning greedily costs O(n) time, both using O(1) extra space.

---

## 12. Final Summary

- **Pattern:** precompute last occurrences once, then a single greedy pass extending and closing partitions.
- **Core Idea:** track a running "end" as the max last-occurrence among letters seen so far; close a partition exactly when the current index reaches it.
- **Time:** O(n squared) for repeated searching, O(n) for the optimized precompute-and-scan approach.
- **Space:** O(1) extra for both, beyond the output.
- **Most Important Observation:** a partition can close exactly when the current position catches up to the furthest last-occurrence among its letters.
- **Interview Difficulty:** a well-known, elegant greedy problem connecting to interval merging.
- **One line memory trick:** precompute last occurrences; close a partition when the current index reaches the running max.

---

# Practice in the code editor

## Problem

You are given a string s. We want to partition the string into as many parts as possible so that each letter appears in at most one part. For example, the string "ababcc" can be partitioned into ["abab", "cc"], but partitions such as ["aba", "bcc"] or ["ab", "ab", "cc"] are invalid.

Note that the partition is done so that after concatenating all the parts in order, the resultant string should be s.

Return a list of integers representing the size of these parts.

Each part is a non-empty contiguous piece of s. All occurrences of a letter must lie inside the same part, and among all such partitions you need the one with the largest number of parts, which is unique.

Input format: A single line containing the string s.

Output format: Print the sizes of the parts from left to right, separated by single spaces.

## Examples

**Example 1**

```
Input:  s = "ababcbacadefegdehijhklij"
Output: [9,7,8]
```

The partition is "ababcbaca", "defegde", "hijhklij". This is a partition so that each letter appears in at most one part. A partition like "ababcbacadefegde", "hijhklij" is incorrect, because it splits s into less parts.
**Example 2**

```
Input:  s = "eccbbbbdec"
Output: [10]
```

The letter e appears at positions 0 and 8, so the first part must reach position 8, and the c at position 9 belongs with the c's at positions 1 and 2. So the whole string is one part of size 10.

## Constraints

- `1 <= s.length <= 500`
- `s consists of lowercase English letters`

## Hints

<details><summary>Hint 1</summary>

Precompute the last occurrence index of every letter in one pass.

</details>

<details><summary>Hint 2</summary>

Scan left to right, tracking the max last-occurrence among letters seen so far.

</details>

<details><summary>Hint 3</summary>

Close a partition exactly when the current index equals this running maximum.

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
    // Print the part sizes, space-separated.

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
        // Print the part sizes, space-separated.
    }
}

```

**python**

```python
def main():
    s = input().strip()

    # Write your solution here.
    # Print the part sizes, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split('\n');
const s = (data[0] || '').trim();

// Write your solution here.
// Print the part sizes, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
ababcbacadefegdehijhklij
```

Expected output:

```
9 7 8
```

