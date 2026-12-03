# Delete from the Left

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: greedy, strings, two-pointers · Category: Greedy

> Find the minimum number of leftmost character deletions across two strings needed to make them equal, using a greedy backward suffix comparison.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1005b-delete-from-the-left  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1005b-delete-from-the-left

## Problem Statement

Given 2 strings, a single move deletes the leftmost character from either 1 of them, as long as that string is not already empty. Determine the fewest number of moves needed to make both strings become exactly equal, where becoming equal to the empty string on both sides also counts as a valid final result.

![Repeatedly deleting the leftmost character from either string, aiming to make both strings equal using as few deletions as possible.](../images/cf-1005b-delete-from-the-left/1786358019623-50429897.png)

*Repeatedly deleting the leftmost character from either string, aiming to make both strings equal using as few deletions as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of leftmost character deletions across 2 strings needed to make them equal. |
| Input | 2 strings, each consisting only of lowercase letters. |
| Output | The minimum total number of moves required to make both strings equal. |
| Constraints | Both strings can be as long as 200000 characters, requiring a solution that runs in linear time. |
| Requirements | Each move deletes only the leftmost character of 1 chosen non-empty string, and the final result must have both strings identical. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy suffix matching, recognizing that only the trailing characters shared by both strings can ever remain untouched, since deletions always remove from the left, preserving whatever exists at the right end. |
| Difficulty | Beginner |
| Tags | Greedy, Strings, Two Pointers |
| Interview Focus | Recognizing that since every deletion removes a leftmost character, the only characters that can possibly survive in the final equal strings are a shared trailing suffix, making the answer directly determined by how long that longest common suffix is. |

---

## Understand the Problem

Since every move only ever removes a character from the very front of a string, whatever characters remain at the end of each string are always a suffix of that string's original form. For both strings to end up equal, whatever final common string remains must simultaneously be a suffix of both original strings. The longest possible such shared suffix determines the fewest characters that need to be deleted overall, since keeping as much of this matching tail as possible directly minimizes the total number of moves.

> **A Simple Way to Picture This**
> 
> Picture comparing both strings starting from their very last characters and walking backward, counting how many characters in a row match exactly. Everything beyond that matching tail must eventually be deleted from the front of its respective string.

---

## Understand with Examples

### Example: strings test and west

Comparing from the end, the last characters are t and t, matching. The 2nd to last characters are s and s, matching. The 3rd to last characters are e and e, matching. The 4th to last characters are t and w, which do not match, stopping the comparison. This gives a longest common suffix of length 3, meaning each string needs to delete exactly 1 character from its front to reach this shared suffix, for a total of 2 moves.

![Comparing both strings from their last characters backward, counting matching characters until the first mismatch, determines the longest common suffix.](../images/cf-1005b-delete-from-the-left/1786358021563-987253622.png)

*Comparing both strings from their last characters backward, counting matching characters until the first mismatch, determines the longest common suffix.*

### Example: strings b and ab

Comparing from the end, both last characters are b, matching. Since the shorter string, b, has no further characters to compare, the comparison naturally stops there, giving a longest common suffix of length 1. The shorter string needs 0 deletions, while the longer string, ab, needs exactly 1 deletion to remove its leading a, for a total of 1 move.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since every move deletes only from the front of a chosen string, any characters that remain untouched must always form a suffix of that string's original form.  
>   
> Observation 2: for both strings to end up identical, this remaining suffix must be identical across both strings simultaneously, meaning it must be a suffix of both original strings at once.  
>   
> Observation 3: the longer this shared suffix can be, the fewer total characters need to be deleted from both strings combined.  
>   
> Observation 4: comparing both strings from their last characters backward, stopping at the first mismatch or when either string runs out of characters, directly finds the longest possible shared suffix.  
>   
> Observation 5: the total number of moves needed is simply the combined length of both strings minus twice the length of this longest shared suffix, since each string independently deletes everything before its own matching tail.

![Finding the longest common suffix by comparing both strings backward from their ends directly determines the minimum number of moves needed.](../images/cf-1005b-delete-from-the-left/1786358023289-992539993.png)

*Finding the longest common suffix by comparing both strings backward from their ends directly determines the minimum number of moves needed.*

This turns the problem into a simple backward comparison between the 2 strings, counting matching trailing characters until the first mismatch is found.

---

## Brute Force Solution

A brute force approach might try every possible number of characters to delete from the front of each string independently, checking after each combination whether the 2 remaining substrings become equal, and searching for the combination requiring the fewest total deletions.

### Step by step algorithm

- Try every possible number of characters to delete from the front of the 1st string, from 0 up to its full length.
- For each such choice, try every possible number of characters to delete from the front of the 2nd string as well.
- Check whether the 2 resulting remaining substrings are exactly equal.
- Among every combination producing equal remaining substrings, keep track of the one requiring the fewest total deletions.

![Trying every possible combination of deletions from both strings independently involves far more comparisons than necessary.](../images/cf-1005b-delete-from-the-left/1786358025069-361856993.png)

*Trying every possible combination of deletions from both strings independently involves far more comparisons than necessary.*

**python**

```python
def brute_force(s, t):
    best = len(s) + len(t)

    for i in range(len(s) + 1):
        for j in range(len(t) + 1):
            if s[i:] == t[j:]:
                best = min(best, i + j)

    return best
```

**java**

```java
static int bruteForce(String s, String t) {
    // Try every combination of prefix deletions from both strings,
    // checking whether the remaining substrings become equal.
    // Omitted here for brevity, examines every combination directly.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(string& s, string& t) {
    // Try every combination of prefix deletions from both strings,
    // checking whether the remaining substrings become equal.
    // Omitted here for brevity, examines every combination directly.
    return 0;
}
```

### Why the code is written this way

- Every possible number of deletions from each string is tried directly, guaranteeing the correct answer is eventually checked.
- Comparing the resulting remaining substrings directly confirms whether a given combination produces equal strings.
- This approach works correctly but repeats substring comparisons far more often than necessary, growing too slow at larger input sizes.

---

## Analyze the Brute Force

Trying every combination of deletion counts requires examining a number of combinations proportional to the product of both string lengths, and each individual substring comparison itself takes additional time, making this approach far too slow given the actual problem's guaranteed string lengths of up to 200000 characters each.

> **Time and Space Complexity**
> 
> Time: O(combined string lengths product times comparison cost), far too slow at the actual scale.  
> Space: O(1) additional space beyond the input strings themselves.

This motivates directly computing the longest common suffix through a single backward comparison, rather than testing every possible combination of deletion counts.

---

## Optimize the Solution

Compare both strings starting from their last characters and moving backward, counting how many characters in a row match exactly, stopping at the first mismatch or when either string is exhausted, then compute the total number of moves directly from this count.

- Initialize 2 pointers, 1 at the last character of each string.
- While both pointers remain within their respective strings and the characters they point to match, count this match and move both pointers 1 position backward.
- Stop as soon as a mismatch occurs or either pointer runs out of characters.
- Compute the total number of moves as the combined length of both strings minus twice the count of matching characters found.

---

## Optimized Solution

### Dry run for strings codeforces and yes

Comparing from the end, the last characters are s and s, matching, giving a count of 1. The 2nd to last characters are e and e, matching, giving a count of 2. The 3rd to last characters are c and y, which do not match, stopping the comparison. With a matching count of 2, and combined string lengths of 10 and 3, the total number of moves is 10 plus 3 minus twice 2, giving 13 minus 4, equal to 9, exactly matching the expected result.

### Why This Works

Since every move only ever removes characters from the front of a string, the final equal result must always be a shared suffix of both original strings, and the longest possible such shared suffix minimizes the number of characters that need to be removed from each string individually. Comparing both strings backward from their ends directly and efficiently finds this longest shared suffix in a single pass, without needing to test any other possible combination of deletion counts.

![A single backward pass comparing both strings directly finds the longest common suffix, from which the minimum number of moves follows immediately.](../images/cf-1005b-delete-from-the-left/1786358026756-707078415.png)

*A single backward pass comparing both strings directly finds the longest common suffix, from which the minimum number of moves follows immediately.*

### Code walkthrough

**python**

```python
def solve(s, t):
    i, j = len(s) - 1, len(t) - 1
    common = 0

    while i >= 0 and j >= 0 and s[i] == t[j]:
        common += 1
        i -= 1
        j -= 1

    return (len(s) - common) + (len(t) - common)
```

**java**

```java
static int solve(String s, String t) {
    int i = s.length() - 1, j = t.length() - 1;
    int common = 0;

    while (i >= 0 && j >= 0 && s.charAt(i) == t.charAt(j)) {
        common++;
        i--;
        j--;
    }

    return (s.length() - common) + (t.length() - common);
}
```

**cpp**

```cpp
int solve(string& s, string& t) {
    int i = s.size() - 1, j = t.size() - 1;
    int common = 0;

    while (i >= 0 && j >= 0 && s[i] == t[j]) {
        common++;
        i--;
        j--;
    }

    return (int)(s.size() - common) + (int)(t.size() - common);
}
```

---

## Further Optimization (If Possible)

Since the backward comparison examines each character of both strings at most once, and stops immediately at the first mismatch, this approach already runs in time directly proportional to the length of the shorter matching prefix, making it already optimal given that every character must be examined at least once in the worst case to confirm the full extent of the match.

> **Why There Is Only One Real Rule Here**
> 
> Since finding the longest common suffix requires examining characters from the end until a mismatch occurs, and this single backward pass already does exactly that, no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every deletion combination) | O(combined string lengths product) | O(1) additional space | Correct but far too slow at the actual problem's guaranteed scale of up to 200000 characters per string. |
| Greedy backward suffix comparison | O(shorter matching length) | O(1) additional space | The expected and correct approach, directly exploiting that deletions only ever remove from the front. |

---

## Key Takeaways

The core idea is that since deletions always remove from the front, the final equal result must be a shared suffix of both original strings, making the longest common suffix, found through a simple backward comparison, directly determine the minimum number of moves required.

### Common Mistakes

- Attempting to compare the strings from the front instead of the back, which does not correctly capture what remains after front deletions.
- Forgetting to stop the comparison as soon as either string runs out of characters, potentially causing an out of bounds access.
- Computing the final answer incorrectly, forgetting to subtract the matching count from each string's own length separately before summing.
- Assuming the entire shorter string must always be a suffix of the longer one, rather than correctly comparing character by character from the end.

### Edge Cases

| Case | Detail |
|---|---|
| The 2 strings share no matching suffix at all | Correctly results in the sum of both string lengths, requiring every character to be deleted. |
| 1 string is entirely a suffix of the other | Correctly results in only the extra leading characters of the longer string needing deletion. |
| Both strings are already identical | Correctly results in 0 moves needed. |
| Both strings consist of a single matching character each | Correctly results in 0 moves needed, since they are already equal. |

### Interview Tips

This problem rewards recognizing that a seemingly editing based problem reduces to a simple suffix matching question once the direction of allowed deletions is carefully considered. Clearly explaining why only a shared suffix can possibly remain, given that all deletions happen from the front, demonstrates precise problem analysis.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if deletions were instead allowed from the right end of either string, think about how the same approach would directly generalize to comparing shared prefixes instead of suffixes.  
>   
> If they say what if insertions were also allowed in addition to deletions, think about how this would change the problem into a full edit distance style computation instead of a simple suffix match.  
>   
> If they say can you also reconstruct the actual sequence of moves, not just the count, think about how the deletion counts for each string follow directly once the matching suffix length is known.

### Interview Follow up Questions

- How would this approach change if deletions were instead allowed from the right end of either string?
- How would the problem change if insertions were also allowed alongside deletions?
- How would you reconstruct the actual sequence of moves, not just the minimum count?
- Why must the final equal result always be a suffix of both original strings under this problem's specific move rule?

### Pattern Connections

- Greedy suffix matching, a useful technique whenever a problem's allowed operations only remove elements from 1 fixed end.
- 2 pointer comparison from opposite ends, a broadly applicable technique for efficiently comparing structured sequences.
- Recognizing which end of a sequence remains stable under a given operation, a key insight for correctly framing many string editing problems.

> **Complexity Summary**
> 
> The greedy backward suffix comparison runs in O(shorter matching length) time, bounded by the length of the shorter of the 2 strings, using O(1) additional space.

---

## Final Summary

- Pattern: greedy suffix matching using a backward 2 pointer comparison.
- Core Idea: since deletions only remove from the front, the final equal result must be the longest shared suffix of both original strings.
- Time: O(shorter matching length), bounded by the length of the shorter string.
- Space: O(1) additional space beyond the input strings themselves.
- Most Important Observation: only a shared suffix can survive repeated front deletions, making backward comparison the natural approach.
- Interview Difficulty: beginner, a clean introduction to greedy suffix matching.
- One line memory trick: compare both strings from the end backward, and the mismatch point tells you exactly how much to delete.

---

# Practice in the code editor

## Problem

You are given two strings s and t. In a single move, you can choose either of the two strings and delete its first (leftmost) character. After a move, the length of that string decreases by 1. You can't choose a string if it is empty.

For example:
- applying a move to the string "where" gives the string "here",
- applying a move to the string "a" gives the empty string "".

You are required to make the two strings equal using the fewest number of moves. It is possible that, in the end, both strings are empty and therefore equal to each other. In that case the answer is the sum of the lengths of the initial strings.

Find the minimum number of moves needed to make s and t equal.

Input format: The first line contains the string s. The second line contains the string t.

Output format: Print a single integer, the fewest number of moves required.

## Examples

**Example 1**

```
Input:  s = "test", t = "west"
Output: 2
```

Delete the first letter of each string. Both become "est" after 2 moves.
**Example 2**

```
Input:  s = "codeforces", t = "yes"
Output: 9
```

Delete 8 letters from "codeforces" to get "es" and 1 letter from "yes" to get "es", 9 moves in total.
**Example 3**

```
Input:  s = "b", t = "ab"
Output: 1
```

Delete the first letter of t. Both strings become "b" after 1 move.

## Constraints

- `1 <= |s|, |t| <= 2 * 10^5`
- `s and t consist only of lowercase Latin letters`

## Hints

<details><summary>Hint 1</summary>

Deletions only remove from the front, so the final equal string must be a shared suffix.

</details>

<details><summary>Hint 2</summary>

Compare both strings from the end backward, counting matches until a mismatch.

</details>

<details><summary>Hint 3</summary>

The answer is the combined length minus twice the matching suffix length.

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
    }
}

```

**python**

```python
def main():
    s = input().strip()
    t = input().strip()

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const s = lines[0].trim();
const t = lines[1].trim();

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
test
west
```

Expected output:

```
2
```
**Test 2**

Input:

```
codeforces
yes
```

Expected output:

```
9
```
**Test 3**

Input:

```
test
yes
```

Expected output:

```
7
```
**Test 4**

Input:

```
b
ab
```

Expected output:

```
1
```

