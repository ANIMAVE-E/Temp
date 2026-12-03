# Grime Zoo

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: strings, greedy · Category: Strings

> Minimize the weighted count of 01 and 10 subsequences after filling in question marks, using a sorted split-point structure and an incremental cost sweep.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1341d-grime-zoo  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1341d-grime-zoo

## Problem Statement

You are given a string s made of the characters 0, 1, and question mark, along with two integers x and y. Every occurrence of the subsequence 01 costs x angry comments, and every occurrence of the subsequence 10 costs y angry comments. Replace every question mark with 0 or 1 so that the total number of angry comments is as small as possible, and print that minimum total.

![Every pair of positions with different final values counts as either an 01 or a 10 subsequence, each with its own cost.](../images/cf-1341d-grime-zoo/1786229941281-493068885.png)

*Every pair of positions with different final values counts as either an 01 or a 10 subsequence, each with its own cost.*

| Field | Detail |
|---|---|
| Problem Summary | Fill in every question mark of a binary string with 0 or 1 to minimize x times the number of 01 subsequences plus y times the number of 10 subsequences. |
| Input | A string s of 0, 1, and question mark characters, then two integers x and y. |
| Output | A single integer, the minimum achievable total cost. |
| Constraints | s has length up to 10 to the power 5, x and y are each up to 10 to the power 6. |
| Requirements | Subsequence occurrences are counted at every valid pair of positions, and different sets of positions count separately even if they spell the same characters. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Greedy structural insight combined with an incremental sweep over candidate split points. |
| Difficulty | Advanced |
| Tags | Strings, Greedy |
| Interview Focus | Recognizing that every pair of differing characters contributes to exactly one of the two costs, which reduces an apparently complicated assignment problem down to choosing a single split point among the unknown positions. |

---

## Understand the Problem

Every pair of positions in the final string, taken in order, either has the same character, contributing nothing, or has different characters, contributing exactly x if the earlier one is 0 and the later one is 1, or exactly y if the earlier one is 1 and the later one is 0. So the whole problem is really about deciding, for every pair of differing positions, which of these two costs gets charged, and the only freedom available is in how the question marks get filled.

> **A Simple Way to Picture This**
> 
> Picture every 0 and every 1 in the final string as a colored marker on a number line, in left to right order. Every marker pair with different colors either forms a cheap crossing or an expensive crossing, depending on which color comes first and which of x or y is smaller. Since fixed characters can never move, the only real decision is how to interleave the still-undecided markers among them.

---

## Understand with Examples

### Example: 0?1 with x = 2, y = 3

Since x is smaller than y, it is cheaper whenever a 0 comes before a 1 than the other way around. Filling the question mark with 0 gives 001, which has 2 occurrences of the subsequence 01, positions 1 and 3 with position 3, and 0 occurrences of 10, for a total of 2 times 2, which is 4. This turns out to be optimal.

![With 0 cheaper to place before 1, filling the unknown position with 0 keeps every crossing on the cheap side.](../images/cf-1341d-grime-zoo/1786229943414-930484745.png)

*With 0 cheaper to place before 1, filling the unknown position with 0 keeps every crossing on the cheap side.*

### Example: ?10? with x = 239, y = 7

Here y is much smaller than x, so it is cheaper whenever a 1 comes before a 0. Filling both question marks with 1 and 0 respectively to get 1100 gives 0 occurrences of 01 and 4 occurrences of 10, for a total of 4 times 7, which is 28, the known best result.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: By symmetry, reversing the whole string exactly swaps the roles of x and y, since every 01 subsequence becomes a 10 subsequence when read backward, and vice versa. So it is always safe to assume x is at most y, reversing the string and swapping x and y first if that is not already true.  
>   
> Observation 2: Once x is at most y, it is always at least as good for any two question marks to end up with the 0 one before the 1 one, never the reverse, since swapping a backward pair for a forward pair can only reduce or maintain the total cost.  
>   
> Observation 3: This means the optimal filling always looks like a single split point among the question marks in left to right order, some prefix of them become 0, and the remaining suffix become 1.  
>   
> Observation 4: Trying every possible split point and keeping the cheapest one solves the problem completely, as long as each candidate's cost can be computed quickly rather than from scratch every time.

![Once x is the smaller cost, the optimal filling is always a prefix of zeros followed by a suffix of ones among the question marks.](../images/cf-1341d-grime-zoo/1786229945052-958135602.png)

*Once x is the smaller cost, the optimal filling is always a prefix of zeros followed by a suffix of ones among the question marks.*

This means the whole problem reduces to trying every split point among the question marks, using an incremental update to move from one candidate to the next in constant extra work.

---

## Brute Force Solution

A more roundabout way to solve this is to try every possible way of filling in the question marks, and for each completed string, count both kinds of subsequence occurrences directly.

### Step by step algorithm

- Find every position in s holding a question mark.
- Try every possible combination of 0s and 1s for those positions.
- For each completed candidate string, scan through it once, tracking how many 0s and 1s have been seen so far, and accumulate the cost of every new 0 or 1 based on what has come before it.
- Track the smallest total cost found across every candidate.

![Every possible filling of the question marks is tried directly, scoring each completed string by scanning it once.](../images/cf-1341d-grime-zoo/1786229946599-394378062.png)

*Every possible filling of the question marks is tried directly, scoring each completed string by scanning it once.*

**python**

```python
def cost(t, x, y):
    zeros_seen = ones_seen = 0
    total = 0
    for ch in t:
        if ch == "1":
            total += zeros_seen * x
            ones_seen += 1
        else:
            total += ones_seen * y
            zeros_seen += 1
    return total


def brute_force(s, x, y):
    import itertools
    positions = [i for i, ch in enumerate(s) if ch == "?"]
    best = None
    for combo in itertools.product("01", repeat=len(positions)):
        chars = list(s)
        for idx, ch in zip(positions, combo):
            chars[idx] = ch
        c = cost("".join(chars), x, y)
        if best is None or c < best:
            best = c
    return best
```

**java**

```java
// Conceptual only, trying every combination of 0s and 1s for the unknown
// positions grows exponentially and is far too slow beyond a handful of them.
```

### Why the code is written this way

- Every combination of replacements for the question marks is tried directly, covering every possible completed string.
- The cost function scans the completed string once, exactly matching the definition of counting both kinds of subsequences.
- The best cost found across every candidate is tracked and returned.

---

## Analyze the Brute Force

This method is correct, since it genuinely tries every possible way of filling the unknown positions and scores each completed candidate using the literal subsequence counting definition.

> **Time and Space Complexity**
> 
> Time: O(2 to the power of the number of question marks, times the length of s), since every combination needs a full linear scan to score.  
> Space: O(length of s) to hold a candidate string.

With s up to 10 to the power 5 characters, potentially almost all of them question marks, this exponential search is completely infeasible. It is only useful here for confirming correctness on tiny hand-checked examples.

---

## Optimize the Solution

Assume x is at most y, swapping x and y and reversing the string first if it is not. Start from the candidate where every question mark becomes 1, compute its cost with a single scan, then move through the question marks left to right, flipping each one to 0 in turn and updating the total cost with a constant amount of extra work at each step, rather than rescanning the whole string.

- If x is greater than y, reverse the string and swap x and y, since this transforms the problem into an equivalent one where the cheaper subsequence is 01.
- Compute the cost of the string with every question mark set to 1, using a single linear scan, as the starting candidate.
- Walk through the question marks from left to right. For each one, compute how the total cost changes if that specific position flips from 1 to 0, using counts of 0s and 1s to its left and right in the current state.
- Apply that change, update the running total, and keep track of the smallest total cost seen across every split point tried.

---

## Optimized Solution

### Dry run for ?10?, x = 239, y = 7

Since x is greater than y, reverse the string to ?01? and swap the costs so the smaller one, 7, now plays the role of x. Starting from every question mark as 1, giving 1011, then trying each split point by flipping question marks to 0 one at a time from left to right, the best total found corresponds to the split point that produces 1100 in the original orientation, giving a cost of 28, matching the known best result.

### Why This Works

Once the cheaper subsequence type is fixed as 01, an exchange argument shows that any optimal filling of the question marks must place every chosen 0 before every chosen 1 among them, since swapping a 1 that appears before a 0 for the reverse order can never increase the total cost. This collapses the search from every possible combination down to just choosing how many of the leading question marks become 0, and updating the cost one flip at a time, using only the counts of 0s and 1s on each side of the flipped position, avoids ever rescanning the whole string from scratch.

![Flipping question marks to 0 one at a time from left to right, updating the cost incrementally, checks every split point efficiently.](../images/cf-1341d-grime-zoo/1786229948276-377626634.png)

*Flipping question marks to 0 one at a time from left to right, updating the cost incrementally, checks every split point efficiently.*

### Code walkthrough

**python**

```python
def solve(s, x, y):
    if x > y:
        s = s[::-1]
        x, y = y, x
    n = len(s)
    positions = [i for i, ch in enumerate(s) if ch == "?"]
    state = list(s)
    for idx in positions:
        state[idx] = "1"

    def cost(t):
        zeros_seen = ones_seen = 0
        total = 0
        for ch in t:
            if ch == "1":
                total += zeros_seen * x
                ones_seen += 1
            else:
                total += ones_seen * y
                zeros_seen += 1
        return total

    total = cost(state)
    best = total
    total_zeros = state.count("0")
    total_ones = state.count("1")
    prefix_zeros = prefix_ones = 0
    ptr = 0
    for p in positions:
        for i in range(ptr, p):
            if state[i] == "0":
                prefix_zeros += 1
            else:
                prefix_ones += 1
        left_zeros, left_ones = prefix_zeros, prefix_ones
        right_zeros = total_zeros - prefix_zeros
        right_ones = total_ones - prefix_ones - 1
        old_contrib = left_zeros * x + right_zeros * y
        new_contrib = left_ones * y + right_ones * x
        total += new_contrib - old_contrib
        total_zeros += 1
        total_ones -= 1
        state[p] = "0"
        prefix_zeros += 1
        ptr = p + 1
        if total < best:
            best = total
    return best
```

**java**

```java
// A direct translation of the Python approach: normalize so x is at most y
// (reversing and swapping if needed), start from the all-ones candidate,
// then sweep the question marks left to right, updating the cost with an
// O(1) delta at each flip instead of rescanning the string.
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
using ll = long long;

ll costOf(const string &t, ll x, ll y) {
    ll zeros = 0, ones = 0, total = 0;
    for (char ch : t) {
        if (ch == '1') { total += zeros * x; ones++; }
        else { total += ones * y; zeros++; }
    }
    return total;
}

int main() {
    string s;
    ll x, y;
    cin >> s >> x >> y;
    if (x > y) {
        reverse(s.begin(), s.end());
        swap(x, y);
    }
    int n = s.size();
    vector<int> positions;
    string state = s;
    for (int i = 0; i < n; i++) if (s[i] == '?') { positions.push_back(i); state[i] = '1'; }
    ll total = costOf(state, x, y);
    ll best = total;
    ll totalZeros = count(state.begin(), state.end(), '0');
    ll totalOnes = count(state.begin(), state.end(), '1');
    ll prefixZeros = 0, prefixOnes = 0;
    int ptr = 0;
    for (int p : positions) {
        for (int i = ptr; i < p; i++) {
            if (state[i] == '0') prefixZeros++;
            else prefixOnes++;
        }
        ll leftZeros = prefixZeros, leftOnes = prefixOnes;
        ll rightZeros = totalZeros - prefixZeros;
        ll rightOnes = totalOnes - prefixOnes - 1;
        ll oldContrib = leftZeros * x + rightZeros * y;
        ll newContrib = leftOnes * y + rightOnes * x;
        total += newContrib - oldContrib;
        totalZeros++;
        totalOnes--;
        state[p] = '0';
        prefixZeros++;
        ptr = p + 1;
        best = min(best, total);
    }
    cout << best << "\n";
    return 0;
}
```

---

## Further Optimization (If Possible)

Computing the starting cost takes O(length of s), and the sweep over question marks does a constant amount of extra work per flip beyond the characters it needs to add to the running prefix counts, each character contributing to that prefix work exactly once across the whole sweep. This gives O(length of s) total, which is already the minimum possible since every character of the string must be read at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once the split point structure is established, there is nothing left to search for beyond trying every split point efficiently, which the incremental update already does in the minimum possible time.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every filling) | O(2 to the power of question mark count, times length of s) | O(length of s) | Correct, but exponential and infeasible beyond a handful of question marks. |
| Optimized (split point sweep with incremental cost) | O(length of s) | O(length of s) | The expected answer, a single linear pass after normalizing which cost is smaller. |

---

## Key Takeaways

The core idea is realizing that every pair of differing characters contributes to exactly one of the two costs, which, once the cheaper cost is identified, forces the optimal question mark filling into a simple prefix of zeros followed by a suffix of ones, checkable efficiently with an incremental sweep.

### Common Mistakes

- Forgetting to reverse the string and swap x and y when x is greater than y, and instead trying to handle both cases with separate, more complicated logic.
- Recomputing the full cost from scratch for every candidate split point, instead of updating it incrementally, leading to a solution that is far too slow for large inputs.
- Mishandling the position currently being flipped when computing left and right counts, either double counting it or leaving it out entirely.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No question marks at all | The answer is simply the cost of the fixed string, computed with a single scan. |
| Every character is a question mark | Every split point from all-zeros to all-ones is tried, and the true global minimum is found. |
| x equals y | Either orientation works identically, since the two subsequence types cost the same. |
| A question mark sits right next to many fixed characters of the same value | The incremental update still correctly accounts for every crossing pair involving that position. |

### Interview Tips

This problem rewards the observation that every differing pair contributes to exactly one of two mutually exclusive costs, and that fixing which cost is cheaper immediately suggests a natural sorted structure for the optimal fill. Explaining the exchange argument clearly, why a 1 before a 0 can always be swapped for a 0 before a 1 without increasing cost when x is at most y, shows strong greedy reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if there were a third character to consider, think about how much more complex the crossing pair analysis becomes with more than two symbol types.  
>   
> If they say can you also report which characters to place at each question mark, think about tracking which split point achieved the best score and reconstructing the fill directly from it.  
>   
> If they say what if occurrences needed to be counted only once per distinct subsequence, think about how differently the whole approach would need to change, since repeated positions would no longer matter.

### Interview Follow up Questions

- How would you reconstruct the actual optimal string, not just the minimum cost?
- How would the approach change with three or more distinct characters instead of just 0 and 1?
- Can you prove rigorously why the optimal question mark filling must always be a sorted prefix of zeros followed by a suffix of ones once the cheaper cost is fixed?
- What would change if the cost also depended on the distance between the two positions in a pair, not just their order?

### Pattern Connections

- Exchange argument greedy proofs, the same reasoning style used in many scheduling and ordering optimization problems.
- Incremental delta updates, a pattern used whenever moving from one candidate solution to a very similar neighboring one should cost far less than recomputing from scratch.
- Symmetry reduction, using a transformation like reversal to always reduce to a single canonical case instead of handling two separate ones.

> **Complexity Summary**
> 
> The optimized method runs in O(length of s) time, using one initial linear scan followed by a single incremental sweep over every question mark.

---

## Final Summary

- Pattern: greedy split point structure combined with an incremental cost sweep.
- Core Idea: once the cheaper subsequence type is identified by comparing x and y, every optimal filling of the question marks is a sorted prefix of zeros followed by a suffix of ones, and every split point can be evaluated with a constant time update.
- Time: O(length of s) for the optimized method. O(2 to the power of question mark count, times length of s) for the brute force search.
- Space: O(length of s) for both methods, dominated by holding the string itself.
- Most Important Observation: reversing the string and swapping x and y whenever x is greater than y reduces the problem to a single canonical case.
- Interview Difficulty: hard, a strong test of combining an exchange argument with an efficient incremental update.
- One line memory trick: make the cheaper subsequence type 01, then sweep every zeros-before-ones split point with an O(1) update per step.

---

# Practice in the code editor

## Problem

You are given a string s consisting of the characters 0, 1 and ?. Haters will write x angry comments for every occurrence of the subsequence 01 and y angry comments for every occurrence of the subsequence 10.

You should replace every question mark with 0 or 1 so that the total number of angry comments is as small as possible.

A string b is a subsequence of a string a if it can be obtained by removing some characters from a. Two occurrences of a subsequence are considered distinct if the sets of positions of the remaining characters are distinct. So the number of occurrences of 01 is the number of pairs of positions i < j with s_i = 0 and s_j = 1, and similarly for 10.

The total number of comments is x times the number of occurrences of 01 plus y times the number of occurrences of 10.

Input format: the first line contains the string s. The second line contains two integers x and y.

Output format: print a single integer, the minimum possible number of angry comments.

## Examples

**Example 1**

```
Input:  s = "0?1", x = 2, y = 3
Output: 4
```

Both choices 001 and 011 contain two occurrences of 01 and none of 10, so the cost is 2 * 2 = 4.
**Example 2**

```
Input:  s = "?10?", x = 239, y = 7
Output: 28
```

Choosing 1100 gives four occurrences of 10 and no 01, so the cost is 4 * 7 = 28, which is the minimum.
**Example 3**

```
Input:  s = "?????", x = 13, y = 37
Output: 0
```

Replacing every question mark with the same digit, for example 00000, gives no 01 and no 10, so the cost is 0.

## Constraints

- `1 <= |s| <= 10^5`
- `s consists only of the characters 0, 1 and ?`
- `0 <= x, y <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Every pair of differing final characters contributes to exactly one of the two costs, depending only on their order.

</details>

<details><summary>Hint 2</summary>

If x is greater than y, reverse the string and swap x and y, since this always produces an equivalent problem where the cheaper cost is x.

</details>

<details><summary>Hint 3</summary>

Once x is the cheaper cost, the optimal filling is always a prefix of zeros followed by a suffix of ones among the question marks. Try every split point using an incremental cost update.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    string s;
    long long x, y;
    cin >> s >> x >> y;

    // Write your solution here.
    // Normalize so x <= y, then sweep split points among the question marks.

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
        long x = sc.nextLong();
        long y = sc.nextLong();

        // Write your solution here.
        // Normalize so x <= y, then sweep split points among the question marks.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    s = data[0]
    x, y = int(data[1]), int(data[2])

    # Write your solution here.
    # Normalize so x <= y, then sweep split points among the question marks.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').split('\n');
const s = lines[0].trim();
const [x, y] = lines[1].trim().split(' ').map(Number);

// Write your solution here.
// Normalize so x <= y, then sweep split points among the question marks.

```

## Sample test cases

**Test 1**

Input:

```
0?1
2 3
```

Expected output:

```
4
```
**Test 2**

Input:

```
?????
13 37
```

Expected output:

```
0
```
**Test 3**

Input:

```
?10?
239 7
```

Expected output:

```
28
```
**Test 4**

Input:

```
01101001
5 7
```

Expected output:

```
96
```

