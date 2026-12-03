# Unusual Competitions

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: greedy, strings, implementation · Category: Greedy

> Find the minimum cost to make a bracket sequence valid by rearranging contiguous substrings, using greedy block decomposition based on running balance zero crossings.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1322a-unusual-competitions  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1322a-unusual-competitions

## Problem Statement

Given a sequence of opening and closing brackets, an operation chooses any contiguous substring and rearranges its characters in any order, costing a number of nanoseconds equal to the length of that substring. Determine the minimum total time needed to turn the sequence into a valid bracket sequence, meaning every prefix has at least as many opening brackets as closing ones and the full sequence balances out, or report that it is impossible.

![Choosing contiguous substrings to rearrange, at a cost equal to their length, aiming to make the entire bracket sequence valid as cheaply as possible.](../images/cf-1322a-unusual-competitions/1786362098869-170109729.png)

*Choosing contiguous substrings to rearrange, at a cost equal to their length, aiming to make the entire bracket sequence valid as cheaply as possible.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum total cost to make a bracket sequence valid by rearranging contiguous substrings, where each rearrangement costs its length. |
| Input | The length of the sequence and the sequence of opening and closing brackets itself. |
| Output | The minimum total cost to make the sequence valid, or negative 1 if impossible. |
| Constraints | The sequence length stays large enough to require an efficient single pass approach. |
| Requirements | The final sequence must be a valid bracket sequence, and rearranging a substring never changes how many opening or closing brackets it contains. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy block decomposition using running balance, splitting the sequence at every point where the cumulative balance returns to 0, and paying the full length of exactly those blocks that dipped negative at some point. |
| Difficulty | Intermediate |
| Tags | Greedy, Strings, Implementation |
| Interview Focus | Recognizing that the sequence naturally splits into independent segments wherever the running balance returns to 0, and that only the segments containing a negative dip actually need to be rearranged, each costing exactly its own length. |

---

## Understand the Problem

Since rearranging a substring never changes how many opening and closing brackets it contains, the total count of opening and closing brackets across the entire sequence must already be equal, otherwise no rearrangement can ever fix it. Tracking the running balance, adding 1 for every opening bracket and subtracting 1 for every closing bracket, naturally splits the sequence into segments wherever this balance returns to exactly 0, since each such segment independently contains an equal number of opening and closing brackets. A segment that never lets the balance dip below 0 is already valid on its own, while a segment that does dip negative at some point must be entirely rearranged, at a cost equal to its own length, to fix the imbalance within it.

> **A Simple Way to Picture This**
> 
> Picture splitting the sequence into chunks every time the running balance returns to exactly 0. Chunks that never went negative are already fine as they are, while chunks that did dip negative need to be completely reordered, costing exactly their own length.

---

## Understand with Examples

### Example: the sequence closing closing opening opening opening closing closing opening

Tracking the running balance through this sequence, it dips negative early on, returns to 0 after the 4th character, briefly rises and returns to 0 again after the 6th character without ever dipping negative in that stretch, then dips negative once more before returning to 0 at the very end. This identifies 3 segments, the first spanning the first 4 characters, which dipped negative and costs 4, the second spanning the next 2 characters, which stayed non negative throughout and costs nothing, and the third spanning the final 2 characters, which dipped negative and costs 2, giving a total cost of 6.

![Splitting the sequence at every point where the running balance returns to 0 identifies independent segments, only some of which need to be paid for.](../images/cf-1322a-unusual-competitions/1786362100803-181364190.png)

*Splitting the sequence at every point where the running balance returns to 0 identifies independent segments, only some of which need to be paid for.*

### Example: the sequence opening opening closing

Counting opening and closing brackets in this sequence gives 2 opening brackets and only 1 closing bracket, an unequal count. Since rearranging substrings never changes these counts, no sequence of operations could ever balance this sequence, correctly resulting in an impossible determination.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: rearranging any substring never changes its own count of opening and closing brackets, meaning the entire sequence must already have equal total counts for any fix to be possible at all.  
>   
> Observation 2: tracking the running balance and noting every point where it returns to exactly 0 naturally splits the sequence into independent segments, each with an equal count of opening and closing brackets internally.  
>   
> Observation 3: a segment that never lets the balance dip below 0 during its span is already a valid bracket sequence on its own, requiring no fix.  
>   
> Observation 4: a segment that does dip negative at some point cannot be valid as is, but can always be fully repaired by rearranging its entire span into a proper nested pattern, at a cost equal to its own length.  
>   
> Observation 5: summing the lengths of only the segments that dipped negative gives the total minimum cost, since these segments are entirely independent of each other and each requires exactly 1 full rearrangement to fix.

![Summing the lengths of only the segments that dipped negative at some point gives the correct minimum total cost.](../images/cf-1322a-unusual-competitions/1786362102303-999668613.png)

*Summing the lengths of only the segments that dipped negative at some point gives the correct minimum total cost.*

This turns the problem into a single pass tracking running balance, splitting at zero crossings, and summing the lengths of the segments that went negative.

---

## Brute Force Solution

A brute force approach might try every possible way of selecting substrings to rearrange, in every possible order, checking after each selection whether the resulting sequence becomes valid, and searching for the combination with the smallest total cost.

### Step by step algorithm

- Try every possible substring that could be selected for rearrangement.
- For each selected substring, try every possible rearrangement of its characters.
- Check whether the resulting full sequence has become valid.
- Among every combination of substring selections and rearrangements that produces a valid sequence, keep track of the one with the smallest total cost.

![Trying every possible combination of substring selections and rearrangements becomes impractically slow well before reaching the actual problem's constraints.](../images/cf-1322a-unusual-competitions/1786362103817-749456442.png)

*Trying every possible combination of substring selections and rearrangements becomes impractically slow well before reaching the actual problem's constraints.*

**python**

```python
def brute_force(s):
    from itertools import permutations

    def is_valid(seq):
        balance = 0
        for c in seq:
            balance += 1 if c == "(" else -1
            if balance < 0:
                return False
        return balance == 0

    n = len(s)
    best = None

    for i in range(n):
        for j in range(i, n):
            length = j - i + 1
            for perm in set(permutations(s[i:j + 1])):
                candidate = s[:i] + "".join(perm) + s[j + 1:]
                if is_valid(candidate):
                    if best is None or length < best:
                        best = length

    return best if best is not None else -1
```

**java**

```java
static int bruteForce(String s) {
    // Try every possible substring selection and every possible
    // rearrangement of it, checking validity after each attempt.
    // Omitted here for brevity, grows explosively for larger inputs.
    return -1;
}
```

**cpp**

```cpp
int bruteForce(string& s) {
    // Try every possible substring selection and every possible
    // rearrangement of it, checking validity after each attempt.
    // Omitted here for brevity, grows explosively for larger inputs.
    return -1;
}
```

### Why the code is written this way

- Every possible substring and every possible rearrangement of it is tried directly, guaranteeing the correct answer is eventually checked for tiny inputs.
- Validity is checked directly using the standard running balance rule for bracket sequences.
- This approach only works correctly on very small inputs, growing far too slow well before reaching the actual problem's scale.

---

## Analyze the Brute Force

Trying every possible substring combined with every possible rearrangement of its characters grows factorially with the substring length and quadratically with the number of possible substrings, making this brute force approach completely impractical at the actual problem's guaranteed scale of up to 1000000 characters.

> **Time and Space Complexity**
> 
> Time: grows explosively, combining a quadratic number of substring choices with a factorial number of rearrangements each.  
> Space: proportional to the length of the substring currently being rearranged.

This motivates the greedy block decomposition approach, which determines the minimum cost using a single linear pass rather than exploring every possible rearrangement.

---

## Optimize the Solution

First check whether the total counts of opening and closing brackets are equal, reporting impossible if not. Otherwise, track the running balance while scanning the sequence, noting the length of the current segment since the balance was last 0, and whether it dipped negative during that span, adding the segment's length to the total cost whenever it did.

- Count the total opening and closing brackets in the sequence, reporting impossible immediately if they are unequal.
- Initialize a running balance, a running segment length counter, and a flag tracking whether the current segment has dipped negative.
- For each character, update the running balance and increment the segment length counter.
- If the running balance drops below 0, mark the current segment as having dipped negative.
- Whenever the running balance returns to exactly 0, if the segment dipped negative, add its length to the total cost, then reset the segment length counter and the negative flag.
- Report the accumulated total cost once the entire sequence has been processed.

---

## Optimized Solution

### Dry run for the sequence closing closing opening opening opening closing closing opening

The running balance moves through negative 1, negative 2, negative 1, 0 across the first 4 characters, dipping negative along the way, so this segment of length 4 contributes 4 to the total cost. The balance then moves through 1, 0 across the next 2 characters without ever dipping negative, contributing nothing. Finally, the balance moves through negative 1, 0 across the last 2 characters, dipping negative again, contributing 2 more. The total accumulated cost is 4 plus 0 plus 2, equal to 6, exactly matching the expected result.

### Why This Works

Since every segment between consecutive balance zero crossings independently contains an equal number of opening and closing brackets, each such segment can always be fully repaired on its own by rearranging its entire span into a properly nested pattern, without needing to touch anything outside it. A segment that never dips negative is already valid and needs no repair at all. Since these segments are entirely independent of each other, and each one that dips negative requires touching every character within it at least once to fix, paying exactly its length is both necessary and sufficient, making the sum over only the negative dipping segments the true minimum total cost.

![Each independent segment between balance zero crossings either needs no repair or requires paying exactly its own length, giving the true minimum total cost.](../images/cf-1322a-unusual-competitions/1786362105404-195152376.png)

*Each independent segment between balance zero crossings either needs no repair or requires paying exactly its own length, giving the true minimum total cost.*

### Code walkthrough

**python**

```python
def solve(n, s):
    if s.count("(") != s.count(")"):
        return -1

    balance = 0
    segment_length = 0
    has_negative = False
    total_cost = 0

    for ch in s:
        balance += 1 if ch == "(" else -1
        segment_length += 1
        if balance < 0:
            has_negative = True
        if balance == 0:
            if has_negative:
                total_cost += segment_length
            segment_length = 0
            has_negative = False

    return total_cost
```

**java**

```java
static long solve(int n, String s) {
    long openCount = s.chars().filter(c -> c == '(').count();
    if (openCount != n - openCount) return -1;

    int balance = 0, segmentLength = 0;
    boolean hasNegative = false;
    long totalCost = 0;

    for (char ch : s.toCharArray()) {
        balance += ch == '(' ? 1 : -1;
        segmentLength++;
        if (balance < 0) hasNegative = true;
        if (balance == 0) {
            if (hasNegative) totalCost += segmentLength;
            segmentLength = 0;
            hasNegative = false;
        }
    }

    return totalCost;
}
```

**cpp**

```cpp
long long solve(int n, string& s) {
    int openCount = count(s.begin(), s.end(), '(');
    if (openCount != n - openCount) return -1;

    int balance = 0, segmentLength = 0;
    bool hasNegative = false;
    long long totalCost = 0;

    for (char ch : s) {
        balance += ch == '(' ? 1 : -1;
        segmentLength++;
        if (balance < 0) hasNegative = true;
        if (balance == 0) {
            if (hasNegative) totalCost += segmentLength;
            segmentLength = 0;
            hasNegative = false;
        }
    }

    return totalCost;
}
```

---

## Further Optimization (If Possible)

Since this approach already processes every character exactly once using only a small constant amount of running state, this is already the most efficient possible approach, with no further meaningful optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Since every character must be examined at least once to determine the balance, and this single pass already does exactly that, no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every substring and rearrangement) | Grows explosively, combining quadratic substring choices with factorial rearrangements | Proportional to the substring being rearranged | Only useful for understanding the problem on tiny inputs, never acceptable in an interview at real problem scale. |
| Greedy block decomposition using running balance | O(sequence length) | O(1) additional space | The expected and correct approach, directly exploiting the independence of segments between balance zero crossings. |

---

## Key Takeaways

The core idea is that the sequence naturally decomposes into independent segments wherever the running balance returns to 0, and only the segments that dip negative at some point need to be fully rearranged, each costing exactly its own length.

### Common Mistakes

- Forgetting to first check whether the total counts of opening and closing brackets are equal before attempting the main algorithm.
- Forgetting to reset the segment length counter and negative flag after each balance zero crossing.
- Adding the segment length to the cost even when the segment never actually dipped negative, overcounting the true minimum cost.
- Confusing the direction of the balance update, adding for closing brackets instead of opening ones.

### Edge Cases

| Case | Detail |
|---|---|
| An already valid bracket sequence | Correctly results in a total cost of 0, since no segment ever dips negative. |
| Unequal total counts of opening and closing brackets | Correctly results in an impossible determination immediately. |
| A single segment spanning the entire sequence that dips negative | Correctly results in a cost equal to the full sequence length. |
| Multiple alternating valid and invalid segments | Correctly sums only the lengths of the invalid segments, leaving valid ones untouched. |

### Interview Tips

This problem rewards recognizing that tracking a simple running balance naturally reveals independent, self contained segments of the sequence, letting a straightforward greedy rule determine which segments actually need fixing. Clearly explaining why a segment between 2 balance zero crossings is always internally balanced, and therefore always independently repairable, demonstrates strong structural reasoning about bracket sequences.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the cost of rearranging a substring depended on more than just its length, think about how the segment based decomposition would still identify which parts need fixing, though the cost calculation itself would need to change.  
>   
> If they say what if you also needed to output the actual final valid sequence, not just the minimum cost, think about how each negative dipping segment could be explicitly rearranged into a simple nested pattern of matching brackets.  
>   
> If they say can you prove why paying a full segment's length is both necessary and sufficient, think through why every character within a negative dipping segment must be touched at least once, since the segment as given is genuinely invalid throughout its span.

### Interview Follow up Questions

- How would this approach change if the cost of rearranging a substring depended on something other than just its length?
- How would you adapt this approach to also output the actual final valid bracket sequence, not just the minimum cost?
- Can you prove why paying exactly a negative dipping segment's length is both necessary and sufficient to fix it?
- Why must the total counts of opening and closing brackets be checked first, before running the main algorithm?

### Pattern Connections

- Greedy block decomposition using running balance, a widely applicable technique whenever a sequence can be split into independent, self contained segments based on a cumulative running value.
- Bracket sequence balance tracking, a foundational technique across many problems involving regular bracket sequences and their validity conditions.
- Recognizing independence between segments to avoid unnecessary cross segment reasoning, a valuable skill for simplifying otherwise complex rearrangement problems.

> **Complexity Summary**
> 
> The greedy block decomposition approach runs in O(sequence length) time, processing each character exactly once, using O(1) additional space beyond the running counters.

---

## Final Summary

- Pattern: greedy block decomposition using running balance and zero crossing detection.
- Core Idea: the sequence splits into independent segments at every balance zero crossing, and only segments that dip negative need to be fully rearranged.
- Time: O(sequence length) for a single linear pass.
- Space: O(1) additional space beyond the running balance and segment tracking.
- Most Important Observation: every segment between consecutive balance zero crossings independently contains equal opening and closing bracket counts.
- Interview Difficulty: intermediate, rewarding recognition of natural independent segment decomposition.
- One line memory trick: split at every balance zero crossing, and pay the full length only for segments that went negative.

---

# Practice in the code editor

## Problem

A bracket sequence is called correct (regular) if inserting "+" and "1" into it can produce a well-formed mathematical expression. For example, "(())()", "()" and "(()(()))" are correct, while ")(", "(()" and "(()))(" are not.

Dima has a sequence of n brackets, each '(' or ')', and wants to make it correct. He can perform the reorder operation any number of times (possibly zero). The operation chooses any consecutive substring of the sequence and rearranges all of its characters in any order. It takes l nanoseconds, where l is the length of the chosen substring. The operation never changes the number of opening and closing brackets.

For example, for "))((" he can choose the substring ")(" in the middle and reorder it into "()", obtaining ")()(" in 2 nanoseconds.

Find the minimum total time needed to make the sequence correct, or report that it is impossible.

Input format: the first line contains an integer n, the length of the sequence. The second line contains the bracket sequence of n characters '(' and ')'.

Output format: print a single integer, the minimum number of nanoseconds needed to make the sequence correct, or -1 if it is impossible.

## Examples

**Example 1**

```
Input:  n = 8, s = "))((())("
Output: 6
```

First reorder the substring from position 1 to 4, "))((", into "()()", which gives ()()())( and costs 4. Then reorder positions 7 to 8, ")(", into "()", which costs 2. The result ()()()() is correct and the total time is 4 + 2 = 6.
**Example 2**

```
Input:  n = 3, s = "(()"
Output: -1
```

There are two '(' and only one ')', and reordering never changes these counts, so the sequence can never become correct.

## Constraints

- `1 <= n <= 10^6`
- `s consists only of the characters '(' and ')'`

## Hints

<details><summary>Hint 1</summary>

If total '(' count != total ')' count, it's impossible.

</details>

<details><summary>Hint 2</summary>

Track running balance; split the sequence at every point balance returns to 0.

</details>

<details><summary>Hint 3</summary>

Only segments that dipped negative need repair, costing their full length.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    string s;
    cin >> s;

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
const n = parseInt(lines[0]);
const s = lines[1].trim();

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
8
))((())(
```

Expected output:

```
6
```
**Test 2**

Input:

```
3
(()
```

Expected output:

```
-1
```

