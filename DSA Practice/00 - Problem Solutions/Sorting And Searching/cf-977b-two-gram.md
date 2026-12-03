# Two-gram

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: sorting, strings, frequency-counting · Category: Sorting And Searching

> Find any pair of consecutive capital letters that occurs the maximum number of times in a string, using a single pass sliding window frequency count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-977b-two-gram  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-977b-two-gram

## Problem Statement

A two gram is an ordered pair of 2 capital letters. Given a string of capital letters, find any two gram that appears as a pair of consecutive characters within the string the maximum possible number of times.

![Scanning every pair of consecutive letters in the string reveals which 2 letter pair repeats the most.](../images/cf-977b-two-gram/1786388261671-550939409.png)

*Scanning every pair of consecutive letters in the string reveals which 2 letter pair repeats the most.*

| Field | Detail |
|---|---|
| Problem Summary | Find any pair of consecutive capital letters that occurs the maximum number of times within the given string. |
| Input | The string of capital letters. |
| Output | Any 2 letter pair achieving the maximum count. |
| Constraints | The string length stays small, but a direct and efficient approach is still the expected way to solve it. |
| Requirements | Only consecutive, overlapping pairs of characters count, and any pair achieving the maximum count is an acceptable answer. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sliding window frequency counting, recognizing that every consecutive pair of characters can be counted in a single pass, tracking the most frequent pair seen so far. |
| Difficulty | Beginner |
| Tags | Sorting, Strings, Frequency Counting |
| Interview Focus | Recognizing that consecutive, overlapping pairs can all be counted directly in 1 linear pass, without needing to consider the string in any more complicated way. |

---

## Understand the Problem

A string of length n has exactly n minus 1 consecutive pairs of characters, since every position except the last one starts a pair with the character right after it. Counting how many times each distinct pair appears, and reporting whichever pair has the highest count, directly answers the question.

> **A Simple Way to Picture This**
> 
> Picture sliding a small window covering 2 characters across the string, 1 step at a time, and keeping a tally of every distinct pair seen along the way.

---

## Understand with Examples

### Example: string B, B, A, A, B, B, B, A

The consecutive pairs are BB, BA, AA, AB, BB, BB, and BA. Counting these, BB appears 3 times, more than any other pair, so BB is the answer.

![Among every consecutive pair in this string, BB appears 3 times, more than any other pair.](../images/cf-977b-two-gram/1786388264183-703851031.png)

*Among every consecutive pair in this string, BB appears 3 times, more than any other pair.*

### Example: string C, O, D, E

The consecutive pairs are CO, OD, and DE, each appearing exactly once. Since every pair is tied for the maximum count of 1, any of them, such as CO, is an acceptable answer.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: every position in the string except the very last one starts exactly 1 consecutive pair with the character right after it.  
>   
> Observation 2: counting how many times each distinct pair appears only requires looking at each of these positions once.  
>   
> Observation 3: tracking the pair with the highest count seen so far, while scanning, avoids needing a separate pass to find the maximum afterward.  
>   
> Observation 4: since any pair achieving the maximum count is an acceptable answer, there is no need to worry about ties.

![A single pass through the string, tallying each consecutive pair as it appears, is enough to find the most frequent one.](../images/cf-977b-two-gram/1786388266156-1465914.png)

*A single pass through the string, tallying each consecutive pair as it appears, is enough to find the most frequent one.*

This turns the problem into a straightforward frequency count over every consecutive pair in the string.

---

## Brute Force Solution

A brute force approach might try every possible pair of capital letters directly, scanning the whole string for each one to count how often it appears as a consecutive pair, and keeping track of the pair with the highest count found.

### Step by step algorithm

- Try every possible pair formed from 2 capital letters.
- For each such pair, scan through the entire string counting how many times it appears as 2 consecutive characters.
- Keep track of the pair with the highest count found so far.
- Continue until every possible pair has been tried.
- Report the pair with the highest count found.

![Scanning the whole string separately for every possible pair of letters repeats far more work than counting every pair actually present in a single pass.](../images/cf-977b-two-gram/1786388269914-756033636.png)

*Scanning the whole string separately for every possible pair of letters repeats far more work than counting every pair actually present in a single pass.*

**python**

```python
import string

def brute_force(s):
    best_pair = None
    best_count = -1

    for a in string.ascii_uppercase:
        for b in string.ascii_uppercase:
            pair = a + b
            count = sum(1 for i in range(len(s) - 1) if s[i:i+2] == pair)
            if count > best_count:
                best_count = count
                best_pair = pair

    return best_pair
```

**java**

```java
static String bruteForce(String s) {
    // Try every possible pair of capital letters directly, scanning
    // the whole string for each one to count its occurrences.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return "";
}
```

**cpp**

```cpp
string bruteForce(string s) {
    // Try every possible pair of capital letters directly, scanning
    // the whole string for each one to count its occurrences.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return "";
}
```

### Why the code is written this way

- Every possible pair of capital letters is checked directly, guaranteeing correctness by exhaustive comparison.
- The string is rescanned separately for each candidate pair, matching a naive interpretation of the problem closely.
- This approach works correctly, but rescanning the entire string for every possible pair of letters repeats a great deal of unnecessary work.

---

## Analyze the Brute Force

Trying every possible pair of capital letters, and rescanning the whole string separately for each one, means the total work grows with the number of possible letter pairs multiplied by the string length, which is unnecessary when every actual pair present in the string can be counted directly in a single pass.

> **Time and Space Complexity**
> 
> Time: O(26 squared times the string length), from rescanning for every possible letter pair.  
> Space: O(1) additional space beyond the running best pair.

This motivates counting every consecutive pair actually present in the string directly, in a single pass, instead of checking every possible pair separately.

---

## Optimize the Solution

Scan through the string once, and for each consecutive pair of characters encountered, update a running count for that exact pair, tracking whichever pair has the highest count seen so far.

![A single pass, tallying only the pairs that actually appear, replaces checking every possible letter pair separately.](../images/cf-977b-two-gram/1786388272523-886695517.png)

*A single pass, tallying only the pairs that actually appear, replaces checking every possible letter pair separately.*

- Start with no best pair tracked yet.
- Scan through the string from the first character up to the second to last character.
- At each position, form the pair from the current character and the next one.
- Update a running count for that exact pair, and compare it against the best count seen so far.
- Report the pair with the highest count once the scan is complete.

---

## Optimized Solution

### Dry run for string B, B, A, A, B, B, B, A

Scanning left to right, the pairs encountered in order are BB, BA, AA, AB, BB, BB, and BA. Tallying these as they are seen, BB reaches a count of 3 by the end of the scan, higher than any other pair, so BB is reported as the answer, matching the earlier worked example.

### Why This Works

Since every consecutive pair in the string is counted exactly once during the single pass, the running tally correctly reflects the true count of every distinct pair actually present by the time the scan finishes, and tracking the highest count seen along the way correctly identifies a pair achieving the true maximum.

### Code walkthrough

**python**

```python
def solve(s):
    counts = {}
    best_pair = s[0:2]
    best_count = 0

    for i in range(len(s) - 1):
        pair = s[i:i + 2]
        counts[pair] = counts.get(pair, 0) + 1
        if counts[pair] > best_count:
            best_count = counts[pair]
            best_pair = pair

    return best_pair
```

**java**

```java
static String solve(String s) {
    Map<String, Integer> counts = new HashMap<>();
    String bestPair = s.substring(0, 2);
    int bestCount = 0;

    for (int i = 0; i < s.length() - 1; i++) {
        String pair = s.substring(i, i + 2);
        int c = counts.getOrDefault(pair, 0) + 1;
        counts.put(pair, c);
        if (c > bestCount) {
            bestCount = c;
            bestPair = pair;
        }
    }
    return bestPair;
}
```

**cpp**

```cpp
string solve(string s) {
    unordered_map<string, int> counts;
    string bestPair = s.substr(0, 2);
    int bestCount = 0;

    for (int i = 0; i + 1 < (int)s.size(); i++) {
        string pair = s.substr(i, 2);
        int c = ++counts[pair];
        if (c > bestCount) {
            bestCount = c;
            bestPair = pair;
        }
    }
    return bestPair;
}
```

---

## Further Optimization (If Possible)

Since every character of the string is examined a constant number of times during the single pass, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> Every consecutive pair must be examined at least once to know its true count, which is already achieved in a single pass, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (rescan for every possible pair) | O(26 squared times string length) | O(1) additional space | Correct but repeats work that a single pass frequency count avoids. |
| Single pass frequency counting | O(string length) | O(distinct pairs seen) | The expected and correct approach, counting every actual pair directly. |

---

## Key Takeaways

The core idea is that every consecutive pair of characters in the string can be tallied directly in a single pass, and tracking the highest count seen along the way immediately identifies a valid answer.

### Common Mistakes

- Forgetting that pairs overlap, and mistakenly skipping every other character instead of sliding 1 position at a time.
- Rescanning the string separately for every possible letter pair instead of tallying actual pairs directly.
- Forgetting to initialize the best pair correctly before the scan begins.
- Assuming there is a unique answer when ties are actually allowed.

### Edge Cases

| Case | Detail |
|---|---|
| A string of length 2, the smallest allowed | Correctly handled, with the single pair present being the only possible answer. |
| A string where every pair is distinct | Correctly handled, since every pair ties at a count of 1, and any of them is acceptable. |
| A string made entirely of the same repeated letter | Correctly identifies that single repeating pair as the answer. |
| Multiple pairs tied for the highest count | Correctly accepts any 1 of them as a valid answer. |

### Interview Tips

This problem rewards recognizing that overlapping, consecutive substrings of a fixed small size can always be tallied directly in a single linear pass, without needing any more elaborate structure. Clearly explaining why rescanning for every possible pair separately is unnecessary demonstrates a solid instinct for avoiding repeated work.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed the most frequent substring of length 3 instead of 2, think about how the same sliding window tally would extend directly to longer substrings.  
>   
> If they say what if the string could also contain lowercase letters, think about how the counting structure would need to account for a larger alphabet.  
>   
> If they say can you report every pair tied for the maximum count instead of just 1, think about tracking a list alongside the running best count instead of a single pair.

### Interview Follow up Questions

- How would this approach generalize to finding the most frequent substring of a given length k instead of exactly 2?
- How would you modify this approach to report every pair tied for the maximum count, not just 1?
- What would change if the string could contain both uppercase and lowercase letters?
- How would you adapt this approach to process a continuous stream of characters instead of a fixed string?

### Pattern Connections

- Sliding window frequency counting, a foundational technique for tallying overlapping fixed size substrings.
- Single pass maximum tracking, a widely useful pattern for avoiding a separate pass to find the best result.
- Hash map based counting, a general purpose tool for tallying any kind of repeated structure efficiently.

> **Complexity Summary**
> 
> The single pass frequency counting approach runs in O(string length) time, from 1 linear scan, using space proportional to the number of distinct pairs encountered.

---

## Final Summary

- Pattern: sliding window frequency counting over consecutive pairs.
- Core Idea: every consecutive pair in the string can be tallied directly in a single linear pass.
- Time: O(string length), from 1 pass through the string.
- Space: O(distinct pairs seen), for the running tally.
- Most Important Observation: pairs overlap, so a string of length n has exactly n minus 1 consecutive pairs to count.
- Interview Difficulty: beginner, a clean introduction to sliding window frequency counting.
- One line memory trick: slide a 2 character window across the string once, tallying as you go.

---

# Practice in the code editor

## Problem

A two-gram is an ordered pair (that is, a string of length two) of capital Latin letters. For example, AZ, AA and ZA are three distinct two-grams.

You are given a string s consisting of n capital Latin letters. Your task is to find a two-gram contained in the given string as a substring (that is, two consecutive characters of the string) the maximal number of times. For example, for the string s = BBAABBBA the answer is the two-gram BB, which is contained in s three times. In other words, find a most frequent two-gram.

Note that occurrences of the two-gram can overlap with each other.

Notes:
- If several two-grams occur the same maximal number of times, print the one whose first occurrence in s is the leftmost. On Codeforces any most frequent two-gram is accepted, but this version expects this one.

Input format:
The first line contains a single integer n, the length of the string. The second line contains the string s of n capital Latin letters.

Output format:
Print exactly two capital Latin letters: the chosen most frequent two-gram.

## Examples

**Example 1**

```
Input:  n = 8, s = "BBAABBBA"
Output: BB
```

The two-grams are BB, BA, AA, AB, BB, BB and BA. BB occurs 3 times (twice overlapping in BBB), BA occurs 2 times, and AA and AB occur once. So the answer is BB.
**Example 2**

```
Input:  n = 4, s = "CODE"
Output: CO
```

The two-grams CO, OD and DE each occur once. CO appears first in the string, so it is printed.
**Example 3**

```
Input:  n = 2, s = "AA"
Output: AA
```

The only two-gram is AA.

## Constraints

- `2 <= n <= 100`
- `s consists of n capital Latin letters`

## Hints

<details><summary>Hint 1</summary>

A string of length n has exactly n minus 1 consecutive pairs.

</details>

<details><summary>Hint 2</summary>

Tally every consecutive pair in a single pass through the string.

</details>

<details><summary>Hint 3</summary>

Track the pair with the highest count seen so far as you scan.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    string s;
    cin >> n >> s;

    // Write your solution here.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt();
        String s = sc.next();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    s = input().strip()

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = lines[1];

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
8
BBAABBBA
```

Expected output:

```
BB
```

