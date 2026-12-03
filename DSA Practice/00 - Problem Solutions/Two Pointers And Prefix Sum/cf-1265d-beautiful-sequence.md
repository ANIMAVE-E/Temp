# Beautiful Sequence

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: constructive-algorithms, two-pointers, greedy · Category: Two Pointers And Prefix Sum

> Arrange given counts of 0s, 1s, 2s, and 3s into a sequence where adjacent elements differ by exactly 1, using a case analysis that exploits the bounded value range.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1265d-beautiful-sequence  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1265d-beautiful-sequence

## Problem Statement

A sequence is called beautiful if the absolute difference between every pair of consecutive elements equals exactly 1. Given a count of zeros, b count of ones, c count of twos, and d count of threes, determine whether all a plus b plus c plus d of these values can be arranged into a single beautiful sequence, and if so, output any such valid arrangement.

![Every value used is either 0, 1, 2, or 3, and consecutive elements in the arranged sequence must always differ by exactly 1.](../images/cf-1265d-beautiful-sequence/1786445211772-592687251.png)

*Every value used is either 0, 1, 2, or 3, and consecutive elements in the arranged sequence must always differ by exactly 1.*

| Field | Detail |
|---|---|
| Problem Summary | Arrange a given count of 0s, 1s, 2s, and 3s into a sequence where every pair of adjacent elements differs by exactly 1, or report it is impossible. |
| Input | The 4 counts a, b, c, d, representing how many 0s, 1s, 2s, and 3s must be used. |
| Output | YES followed by a valid beautiful sequence, or NO if no valid arrangement exists. |
| Constraints | All counts are non-negative integers, with 0 < a + b + c + d <= 10^5. |
| Requirements | Every value must be used exactly its given number of times, and every pair of adjacent elements in the final sequence must differ by exactly 1. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Constructive case analysis over a small value range, recognizing that since values are limited to 0 through 3 forming a simple chain, the sequence naturally splits into a 0-1 half and a 2-3 half joined by a single bridge. |
| Difficulty | Advanced |
| Tags | Constructive Algorithms, Two Pointers, Greedy |
| Interview Focus | Recognizing that a tightly bounded value range turns a general construction problem into a small number of clean, provable cases. |

---

## Understand the Problem

Since every value used is only ever 0, 1, 2, or 3, and adjacent elements must differ by exactly 1, only certain pairs of values may ever sit next to each other: 0 next to 1, 1 next to 2, and 2 next to 3. This forms a simple chain shape, meaning the final sequence is essentially built from a stretch of alternating 0s and 1s, connected through a single 1 next to 2 junction, into a stretch of alternating 2s and 3s.

> **A Simple Way to Picture This**
> 
> Picture 2 separate ropes, 1 woven only from 0s and 1s, the other only from 2s and 3s, tied together at exactly 1 point where a 1 meets a 2.

---

## Understand with Examples

### Example: a = 2, b = 2, c = 2, d = 1

A valid arrangement is 0, 1, 0, 1, 2, 3, 2, using the 2 zeros and 2 ones as an alternating left stretch ending on a 1, then bridging to a 2, and finishing with the 2 twos and 1 three alternating through the right stretch, satisfying the beautiful condition throughout.

![The left stretch of alternating 0s and 1s connects through a single 1 to 2 bridge into the right stretch of alternating 2s and 3s.](../images/cf-1265d-beautiful-sequence/1786445214154-220780064.png)

*The left stretch of alternating 0s and 1s connects through a single 1 to 2 bridge into the right stretch of alternating 2s and 3s.*

### Example: a = 1, b = 2, c = 3, d = 4

Here no valid arrangement exists, since the counts on each side of the chain cannot be balanced into a single valid bridge connection, regardless of how the values are ordered, giving the answer NO.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since only 0-1, 1-2, and 2-3 pairs can ever be adjacent, the sequence must be built from a left stretch of alternating 0s and 1s and a right stretch of alternating 2s and 3s, joined by exactly 1 bridge between a 1 and a 2.  
>   
> Observation 2: if only 1 distinct value is present at all, the only valid arrangement uses exactly 1 copy of it, since any more copies of the same value would need to sit adjacent to each other, which is never allowed.  
>   
> Observation 3: if only 0s and 1s are present, with no 2s or 3s at all, the entire sequence is a pure alternating chain, requiring exactly 1 more zero than ones, forming a pattern starting and ending on 0, and symmetrically for a pure 2s and 3s chain requiring 1 more three than twos.  
>   
> Observation 4: in the general case using all 4 values, the left stretch must end on a 1 to reach the bridge, requiring at least as many ones as zeros, and the right stretch must start on a 2, requiring at least as many twos as threes, and the leftover excess of ones beyond zeros compared to the leftover excess of twos beyond threes must differ by at most 1 for a valid bridge to connect them.

![Whether a valid arrangement exists comes down to comparing how much excess each side of the chain has beyond what a pure alternation would use.](../images/cf-1265d-beautiful-sequence/1786445215786-617069831.png)

*Whether a valid arrangement exists comes down to comparing how much excess each side of the chain has beyond what a pure alternation would use.*

This turns the problem into a small number of clean cases, each checked directly from the 4 given counts, followed by an explicit construction for whichever case applies.

---

## Brute Force Solution

A brute force approach might try every possible ordering of all a plus b plus c plus d values directly, checking each ordering for whether it satisfies the beautiful sequence property.

### Step by step algorithm

- Generate every possible arrangement of the given counts of 0s, 1s, 2s, and 3s.
- For each candidate arrangement, check whether every pair of adjacent elements differs by exactly 1.
- Return the first valid arrangement found.
- If no arrangement satisfies the condition, report that none exists.

![Generating every possible arrangement of the given values grows factorially with the total count of elements.](../images/cf-1265d-beautiful-sequence/1786445217617-939758556.png)

*Generating every possible arrangement of the given values grows factorially with the total count of elements.*

**python**

```python
def brute_force(a, b, c, d):
    # Try every possible ordering of the given values,
    # checking each for the beautiful sequence property.
    # Omitted here for brevity, since the number of orderings
    # grows factorially with the total element count.
    pass
```

**java**

```java
static int[] bruteForce(int a, int b, int c, int d) {
    // Try every possible ordering of the given values,
    // checking each for the beautiful sequence property.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return null;
}
```

**cpp**

```cpp
vector<int> bruteForce(int a, int b, int c, int d) {
    // Try every possible ordering of the given values,
    // checking each for the beautiful sequence property.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return {};
}
```

### Why the code is written this way

- Every possible arrangement is generated, matching the problem's requirement of finding any valid ordering.
- Each candidate arrangement is checked directly against the beautiful sequence condition.
- This approach could work in principle on tiny inputs, but the factorial number of possible arrangements makes it completely infeasible once the total count grows.

---

## Analyze the Brute Force

Since the number of possible arrangements of up to 10^5 values grows factorially, this approach is completely infeasible almost immediately, especially since the restricted value range of only 0 through 3 reveals a small, provable set of cases that can be checked and constructed directly without any search.

> **Time and Space Complexity**
> 
> Time: factorial in the total element count, infeasible beyond very small inputs.  
> Space: proportional to the total element count, for storing each candidate arrangement.

This motivates analyzing the structure directly through the limited chain of possible adjacencies, splitting the problem into a handful of clean, checkable cases.

---

## Optimize the Solution

Handle the case of only 1 distinct value present directly. Handle the case of only 0s and 1s present, or only 2s and 3s present, as a pure alternating chain. Otherwise, check that ones are at least as numerous as zeros and twos are at least as numerous as threes, then compare the leftover excess on each side, constructing the final sequence by joining an alternating left stretch, a bridge, and an alternating right stretch.

![A small set of directly checkable cases, each with its own explicit construction, replaces searching through every possible arrangement.](../images/cf-1265d-beautiful-sequence/1786445219426-405692733.png)

*A small set of directly checkable cases, each with its own explicit construction, replaces searching through every possible arrangement.*

- Read the 4 counts a, b, c, and d.
- If only 1 distinct value is present, output it alone if its count is exactly 1, otherwise report impossible.
- If only 0s and 1s are present, check whether a equals b plus 1, and if so construct the pure alternating chain.
- If only 2s and 3s are present, check whether d equals c plus 1, and if so construct the pure alternating chain.
- Otherwise, check that b is at least a and c is at least d, reporting impossible if not.
- Compare the excess of ones over zeros against the excess of twos over threes, reporting impossible if they differ by more than 1.
- Construct the final sequence by joining the alternating left stretch, the bridge, and the alternating right stretch according to which excess is larger.

---

## Optimized Solution

### Dry run for a = 2, b = 2, c = 2, d = 1

Since values from all 4 groups are present, check that b of 2 is at least a of 2, and c of 2 is at least d of 1, both satisfied. The excess of ones over zeros is 0, and the excess of twos over threes is 1, differing by exactly 1, which is allowed. Constructing the sequence joins the alternating pair 0, 1 repeated twice, then a bridge, then the alternating pair 2, 3 adjusted for the excess, producing 0, 1, 0, 1, 2, 3, 2, a valid beautiful sequence using every given count exactly.

### Why This Works

Since only 0-1, 1-2, and 2-3 pairs can ever be adjacent, the sequence structurally must consist of an alternating left stretch, a single bridge between a 1 and a 2, and an alternating right stretch, and every one of the few possible shapes this structure can take is captured exactly by the handful of cases checked. The excess comparison between the 2 sides directly measures whether enough flexible ones and twos remain after building the pure alternating portions to support exactly 1 valid bridge connection, and whenever this comparison succeeds, the described construction assembles a genuinely valid beautiful sequence using every given count exactly once.

### Code walkthrough

**python**

```python
def solve(a, b, c, d):
    present = (a > 0) + (b > 0) + (c > 0) + (d > 0)

    if present == 1:
        if a == 1 or b == 1 or c == 1 or d == 1:
            v = 0 if a else (1 if b else (2 if c else 3))
            return [v]
        return None

    if c == 0 and d == 0 and a == b + 1:
        seq = [0]
        for _ in range(b):
            seq += [1, 0]
        return seq

    if a == 0 and b == 0 and d == c + 1:
        seq = [3]
        for _ in range(c):
            seq += [2, 3]
        return seq

    if a > b or d > c:
        return None

    p = b - a
    q = c - d
    if abs(p - q) > 1:
        return None

    def build(a, mid, d):
        seq = []
        for _ in range(a):
            seq += [0, 1]
        for _ in range(mid):
            seq += [2, 1]
        for _ in range(d):
            seq += [2, 3]
        return seq

    if p == q:
        return build(a, p, d)
    elif p < q:
        return build(a, p, d) + [2]
    else:
        return [1] + build(a, q, d)
```

**java**

```java
static List<Integer> solve(int a, int b, int c, int d) {
    int present = (a > 0 ? 1 : 0) + (b > 0 ? 1 : 0) + (c > 0 ? 1 : 0) + (d > 0 ? 1 : 0);

    if (present == 1) {
        if (a == 1) return List.of(0);
        if (b == 1) return List.of(1);
        if (c == 1) return List.of(2);
        if (d == 1) return List.of(3);
        return null;
    }

    if (c == 0 && d == 0 && a == b + 1) {
        List<Integer> seq = new ArrayList<>(List.of(0));
        for (int i = 0; i < b; i++) { seq.add(1); seq.add(0); }
        return seq;
    }

    if (a == 0 && b == 0 && d == c + 1) {
        List<Integer> seq = new ArrayList<>(List.of(3));
        for (int i = 0; i < c; i++) { seq.add(2); seq.add(3); }
        return seq;
    }

    if (a > b || d > c) return null;

    int p = b - a, q = c - d;
    if (Math.abs(p - q) > 1) return null;

    List<Integer> left = build(a, Math.min(p, q), d);
    if (p == q) return left;
    else if (p < q) { left.add(2); return left; }
    else {
        List<Integer> result = new ArrayList<>(List.of(1));
        result.addAll(build(a, q, d));
        return result;
    }
}

static List<Integer> build(int a, int mid, int d) {
    List<Integer> seq = new ArrayList<>();
    for (int i = 0; i < a; i++) { seq.add(0); seq.add(1); }
    for (int i = 0; i < mid; i++) { seq.add(2); seq.add(1); }
    for (int i = 0; i < d; i++) { seq.add(2); seq.add(3); }
    return seq;
}
```

**cpp**

```cpp
vector<int> build(int a, int mid, int d) {
    vector<int> seq;
    for (int i = 0; i < a; i++) { seq.push_back(0); seq.push_back(1); }
    for (int i = 0; i < mid; i++) { seq.push_back(2); seq.push_back(1); }
    for (int i = 0; i < d; i++) { seq.push_back(2); seq.push_back(3); }
    return seq;
}

bool solve(int a, int b, int c, int d, vector<int>& result) {
    int present = (a > 0) + (b > 0) + (c > 0) + (d > 0);

    if (present == 1) {
        if (a == 1) { result = {0}; return true; }
        if (b == 1) { result = {1}; return true; }
        if (c == 1) { result = {2}; return true; }
        if (d == 1) { result = {3}; return true; }
        return false;
    }

    if (c == 0 && d == 0 && a == b + 1) {
        result = {0};
        for (int i = 0; i < b; i++) { result.push_back(1); result.push_back(0); }
        return true;
    }

    if (a == 0 && b == 0 && d == c + 1) {
        result = {3};
        for (int i = 0; i < c; i++) { result.push_back(2); result.push_back(3); }
        return true;
    }

    if (a > b || d > c) return false;

    int p = b - a, q = c - d;
    if (abs(p - q) > 1) return false;

    if (p == q) {
        result = build(a, p, d);
    } else if (p < q) {
        result = build(a, p, d);
        result.push_back(2);
    } else {
        result = {1};
        vector<int> rest = build(a, q, d);
        result.insert(result.end(), rest.begin(), rest.end());
    }
    return true;
}
```

---

## Further Optimization (If Possible)

Since every element must appear at least once in the final constructed sequence, and each case check and construction step runs in time proportional to the total element count, this approach already runs in the fastest possible time, leaving no meaningful further optimization available.

> **Why There Is Only One Real Rule Here**
> 
> Every one of the a plus b plus c plus d values must be placed somewhere in the output sequence, so no approach can produce a valid answer in less time than the total element count.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every possible ordering) | Factorial in the total element count | Proportional to the total element count | Completely infeasible beyond tiny inputs. |
| Case analysis with explicit construction | O(n) | O(n), for the constructed sequence | The expected and correct approach, exploiting the limited value range directly. |

---

## Key Takeaways

The core idea is that a tightly bounded value range collapses a seemingly open-ended construction problem into a handful of provable cases, each with its own direct, checkable condition and explicit construction.

### Common Mistakes

- Forgetting the special cases where only 1 distinct value, or only 1 pair of adjacent values, is present in the input.
- Mixing up which side needs the excess check, confusing ones needing to be at least zeros with the symmetric condition on the other side.
- Constructing a sequence that uses the correct total count of each value but violates the adjacency condition at the bridge point.
- Forgetting to handle the difference in excess counts correctly when they are not exactly equal.

### Edge Cases

| Case | Detail |
|---|---|
| Only 1 total element across all 4 counts | Correctly handled by the single-distinct-value case, outputting that lone element. |
| Only 0s and 1s present with equal counts | Correctly handled, since equal counts without a required excess of zeros makes a pure alternating chain impossible here, correctly reported as NO. |
| Every one of the 4 counts being 0 except 1 | Correctly handled by the single-distinct-value case, requiring that count to equal exactly 1. |
| Large, heavily imbalanced counts on either side of the chain | Correctly handled, since the excess comparison directly and efficiently rules out any arrangement beyond a difference of 1. |

### Interview Tips

This problem rewards recognizing that a bounded value range fundamentally changes the shape of a construction problem, turning an apparently combinatorial search into a small, direct case analysis. Clearly explaining why the sequence must split into 2 alternating stretches joined by exactly 1 bridge demonstrates strong structural reasoning about constrained construction problems.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the value range were extended to include a 4, think about how the chain structure would extend and how the number of cases needing separate handling would grow.  
>   
> If they say what if repeated adjacent values were allowed up to some limit, think about how the pure alternating requirement within each stretch would need to be relaxed.  
>   
> If they say can you count the total number of valid arrangements instead of constructing just 1, think about how combinatorial counting techniques would need to replace the direct construction approach.

### Interview Follow up Questions

- How would this approach generalize if the value range were extended to include a 4, adjacent to 3?
- How would you count the total number of distinct valid beautiful sequences instead of constructing just 1?
- What would change if adjacent elements were allowed to differ by exactly 1 or exactly 2?
- How would you verify a constructed sequence is correct without manually rechecking the whole construction logic?

### Pattern Connections

- Constructive case analysis over a bounded value range, a recurring technique whenever a small set of possible values reveals a limited, provable structure.
- Chain-shaped adjacency constraints, a widely useful idea whenever only certain pairs of values are allowed to sit next to each other in a sequence.
- Splitting a construction into independent stretches joined by a single connector, a common theme whenever a problem naturally divides into 2 halves needing just 1 careful join.

> **Complexity Summary**
> 
> The case analysis with explicit construction approach runs in O(n) time, using O(n) space for the constructed sequence.

---

## Final Summary

- Pattern: constructive case analysis exploiting a tightly bounded value range.
- Core Idea: values 0 through 3 form a simple chain, splitting the sequence into a 0-1 stretch and a 2-3 stretch joined by exactly 1 bridge.
- Time: O(n), from checking the small set of cases and constructing the sequence directly.
- Space: O(n), for the constructed output sequence.
- Most Important Observation: the leftover excess of ones over zeros and twos over threes must differ by at most 1 for a valid bridge to exist.
- Interview Difficulty: advanced, a strong example of turning a bounded value range into a clean, provable case analysis.
- One line memory trick: split into a 0-1 half and a 2-3 half, check their leftover excess differs by at most 1, then bridge them.

---

# Practice in the code editor

## Problem

An integer sequence is called beautiful if the difference between any two consecutive numbers is equal to 1. More formally, a sequence s_1, s_2, ..., s_n is beautiful if |s_i - s_{i+1}| = 1 for all 1 <= i <= n - 1.

Trans has a numbers 0, b numbers 1, c numbers 2 and d numbers 3. He wants to build a beautiful sequence using all of these a + b + c + d numbers, each exactly once. Determine whether this is possible and, if it is, construct such a sequence.

On Codeforces any valid sequence is accepted; here one specific sequence is expected. It is built greedily: try the starting values 0, 1, 2 and 3 in this order (skip a value whose count is 0). From the current value x, the next value is x - 1 if any copies of x - 1 are left, otherwise x + 1 if any copies of x + 1 are left; if neither is available the attempt fails. The answer is the sequence produced by the first starting value whose attempt uses all a + b + c + d numbers. If no starting value works, no beautiful sequence exists.

Input format: a single line with four integers a, b, c and d, the counts of the numbers 0, 1, 2 and 3.

Output format: if it is impossible, print NO. Otherwise print YES on the first line and, on the second line, the a + b + c + d numbers of the sequence separated by spaces.

## Examples

**Example 1**

```
Input:  a = 2, b = 2, c = 2, d = 1
Output: YES
0 1 0 1 2 3 2
```

Starting from 0: from 0 the value -1 does not exist, so go to 1; from 1 a 0 is still left, so go to 0; then 1; from 1 no 0 is left, so go to 2; from 2 no 1 is left, so go to 3; from 3 go back to 2. All 7 numbers are used and every pair of neighbours differs by 1.
**Example 2**

```
Input:  a = 1, b = 2, c = 3, d = 4
Output: NO
```

In a beautiful sequence even and odd values must alternate, so their counts can differ by at most 1. Here there are b + d = 6 odd values (1 and 3) and only a + c = 4 even values (0 and 2), so no beautiful sequence exists.
**Example 3**

```
Input:  a = 2, b = 2, c = 2, d = 3
Output: NO
```

A 3 can only stand next to a 2. To keep three 3s apart, both 2s must sit between them, as in 3 2 3 2 3. Then both ends are 3s and every 2 is used, so the 0s and 1s cannot be attached anywhere. Every greedy start fails and the answer is NO.

## Constraints

- `0 <= a, b, c, d`
- `0 < a + b + c + d <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Only 0-1, 1-2, and 2-3 pairs can ever be adjacent, so the sequence splits into 2 alternating halves joined by 1 bridge.

</details>

<details><summary>Hint 2</summary>

Handle the special cases of only 1 distinct value, or only 1 pair of adjacent values, separately first.

</details>

<details><summary>Hint 3</summary>

Otherwise check that the leftover excess of ones over zeros and twos over threes differs by at most 1.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int a, b, c, d;
    cin >> a >> b >> c >> d;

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
        int a = sc.nextInt();
        int b = sc.nextInt();
        int c = sc.nextInt();
        int d = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    a, b, c, d = map(int, input().split())

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [a, b, c, d] = lines[0].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2 2 2 1
```

Expected output:

```
YES
0 1 0 1 2 3 2
```
**Test 2**

Input:

```
1 2 3 4
```

Expected output:

```
NO
```
**Test 3**

Input:

```
2 2 2 3
```

Expected output:

```
NO
```

