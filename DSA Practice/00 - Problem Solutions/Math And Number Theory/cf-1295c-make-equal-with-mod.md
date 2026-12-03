# Make Equal With Mod

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: math, number-theory, constructive · Category: Math And Number Theory

> Determine whether repeatedly replacing every array element with its remainder modulo a chosen value of 2 or more can ever make all elements equal, using the fact that the value 1 can never change under this operation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1295c-make-equal-with-mod  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1295c-make-equal-with-mod

## Problem Statement

Given an array of non negative integers, an operation lets you pick any integer x that is 2 or larger, then replace every single element of the array with the remainder of that element divided by x, all at the same time. This operation can be applied any number of times, choosing a different x each time. Determine whether it is possible to make every element of the array equal to each other after some sequence of such operations.

![Choosing an x of 2 or larger and applying it to every element at once, repeated any number of times, either can or cannot eventually equalize the whole array.](../images/cf-1295c-make-equal-with-mod/1786376229869-955103655.png)

*Choosing an x of 2 or larger and applying it to every element at once, repeated any number of times, either can or cannot eventually equalize the whole array.*

| Field | Detail |
|---|---|
| Problem Summary | Decide whether repeatedly replacing every array element with its remainder modulo some chosen x, 2 or larger, can ever make all elements equal. |
| Input | The array length and the array values themselves. |
| Output | Yes if all elements can be made equal, No otherwise. |
| Constraints | The array length and the values stay large enough that trying every possible sequence of operations directly is infeasible. |
| Requirements | Each chosen x must be at least 2, and every element is replaced simultaneously by the same chosen x on each operation. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Fixed point identification, recognizing that the value 1 can never change under this operation, which turns the whole problem into a simple case split around whether 1 is present and whether any 2 consecutive integer values coexist in the array. |
| Difficulty | Intermediate |
| Tags | Math, Number Theory, Constructive |
| Interview Focus | Recognizing that an element already equal to 1 is a permanent fixed point under this specific operation, and reasoning forward from that single fact to a full case analysis, rather than trying to simulate arbitrary sequences of operations. |

---

## Understand the Problem

Since every chosen x must be 2 or larger, any element already equal to 1 stays exactly 1 forever, because 1 divided by anything 2 or larger leaves a remainder of 1. This single fact drives the entire problem: if the array never contains a 1, there is no fixed obstacle and every element can always be driven down to 0. If the array does contain a 1, every other element must eventually also become 1, which is only blocked when some value m and its immediate neighbor m plus 1 both already sit in the array, since collapsing 1 of them down would accidentally zero out the other rather than turning it into 1.

> **A Simple Way to Picture This**
> 
> Picture repeatedly taking whatever the largest remaining value is and folding it down to either 0 or 1 using a well chosen x, while every smaller value stays exactly where it is. The only time this folding gets stuck is when a value 1 is already permanently fixed in place, and some other value sits immediately next to it, 1 apart from a value that would need to fold down through it.

---

## Understand with Examples

### Example: array 4, 7, no value equal to 1

Since 1 is absent, the array can always be driven to all zeros. Applying x equal to the current maximum, 7, leaves 4 unchanged since it is already smaller than 7, and turns 7 itself into 0, giving the array 4, 0. Applying x equal to the new current maximum, 4, turns that 4 into 0 as well, giving 0, 0, and every element is now equal.

![Repeatedly folding the current maximum down to 0 works cleanly whenever the value 1 is never in the way.](../images/cf-1295c-make-equal-with-mod/1786376232137-561819835.png)

*Repeatedly folding the current maximum down to 0 works cleanly whenever the value 1 is never in the way.*

### Example: array 1, 4, 7, with 1 present but no 2 consecutive values

The distinct values present are 1, 4, and 7, and no value has its immediate neighbor also present. Applying x equal to 6, the current maximum minus 1, turns 7 into 1, since 7 divided by 6 leaves remainder 1, while 4 and 1 both stay unchanged since they are already smaller than 6, giving the array 1, 4, 1. Applying x equal to 3, the new current maximum minus 1, turns 4 into 1, since 4 divided by 3 leaves remainder 1, while the existing 1s stay unchanged, giving 1, 1, 1, and every element is now equal.

### Example: array 1, 2, 5, with 1 present and a consecutive pair

Here 1 and 2 sit right next to each other. The element already equal to 1 is permanently fixed. Any operation that reduces the 2 down toward 1 would need a remainder of exactly 1, but 2 divided by any x that is 2 or larger only ever leaves a remainder of 0 or 2 itself, never 1, so the 2 can only ever become 0 or stay 2, neither of which ever matches the frozen 1. No sequence of operations can equalize this array.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: any element already equal to 1 can never change, since every allowed x is 2 or larger and 1 divided by anything that large always leaves remainder 1.  
>   
> Observation 2: if 1 never appears in the array, there is no fixed obstacle, and repeatedly folding the current maximum down to 0 always eventually equalizes everything.  
>   
> Observation 3: if 1 does appear, every other element must eventually also become exactly 1 to match the frozen element.  
>   
> Observation 4: folding the current maximum down to 1 works safely as long as no other present value would accidentally get zeroed out in the process, which happens precisely when 2 values that are exactly 1 apart both already sit in the array.  
>   
> Observation 5: so the entire answer reduces to checking whether 1 is present, and if so, whether any value m and its neighbor m plus 1 are both present.

![A single fixed point fact, that 1 can never change, expands into a complete 3 way case split covering every possible array.](../images/cf-1295c-make-equal-with-mod/1786376233936-183478139.png)

*A single fixed point fact, that 1 can never change, expands into a complete 3 way case split covering every possible array.*

This turns an operation that could in principle be applied endlessly many times into a single pass over the distinct values present in the array.

---

## Brute Force Solution

A brute force approach might try simulating sequences of operations directly, picking various values of x at each step and checking whether the resulting array ever becomes fully equal, exploring further sequences whenever it does not.

### Step by step algorithm

- Starting from the given array, try every reasonable choice of x for the first operation.
- For each resulting array, try every reasonable choice of x for the next operation, and so on.
- After each operation, check whether every element in the resulting array has become equal.
- If some sequence of operations reaches a fully equal array, report that it is possible.
- If every explored sequence is exhausted without ever reaching a fully equal array, report that it is impossible.

![Exploring every possible sequence of chosen x values branches out far too quickly to ever finish in reasonable time.](../images/cf-1295c-make-equal-with-mod/1786376235843-946307237.png)

*Exploring every possible sequence of chosen x values branches out far too quickly to ever finish in reasonable time.*

**python**

```python
def brute_force(a):
    from itertools import product

    start = tuple(a)
    if len(set(start)) == 1:
        return True

    seen = {start}
    frontier = [start]
    limit = max(a) + 2

    while frontier:
        next_frontier = []
        for state in frontier:
            for x in range(2, limit + 1):
                nxt = tuple(v % x for v in state)
                if len(set(nxt)) == 1:
                    return True
                if nxt not in seen:
                    seen.add(nxt)
                    next_frontier.append(nxt)
        frontier = next_frontier

    return False
```

**java**

```java
static boolean bruteForce(int[] a) {
    // Explore every reachable array state by trying every possible x at
    // every step, checking each resulting state for full equality.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return false;
}
```

**cpp**

```cpp
bool bruteForce(vector<int>& a) {
    // Explore every reachable array state by trying every possible x at
    // every step, checking each resulting state for full equality.
    // Omitted here for brevity, mirrors the direct search shown in Python.
    return false;
}
```

### Why the code is written this way

- Every reachable array state is explored directly, guaranteeing the correct answer by exhaustive search.
- A seen set avoids revisiting the exact same array state more than once.
- This approach works correctly on small cases, but the number of reachable states and possible x choices grows far too quickly for the actual problem's scale.

---

## Analyze the Brute Force

The number of distinct reachable array states, and the number of possible x choices at every step, both grow rapidly with the values involved, making this direct exploration completely impractical once the array values reach anywhere near the actual problem's guaranteed scale.

> **Time and Space Complexity**
> 
> Time: unbounded in the worst case, since the reachable state space can grow extremely large.  
> Space: grows with the number of distinct array states ever visited during the search.

This motivates identifying the single fixed point fact about the value 1, which collapses the entire search into a direct case check over the distinct values present in the array.

---

## Optimize the Solution

Instead of simulating any operations at all, check whether the value 1 is present in the array, and if it is, check whether any value m also has its neighbor m plus 1 present, answering the question directly from those 2 checks.

![Every element equal to 1 is frozen forever, which is the single fact that makes a direct case check possible instead of any simulation.](../images/cf-1295c-make-equal-with-mod/1786376237529-623569035.png)

*Every element equal to 1 is frozen forever, which is the single fact that makes a direct case check possible instead of any simulation.*

- Build a set containing every distinct value present in the array.
- Check whether the value 1 belongs to that set.
- If 1 is not present, report that equalizing the array is always possible.
- If 1 is present, check every distinct value m in the set for whether m plus 1 also belongs to the set.
- If any such pair is found, report that equalizing the array is impossible, otherwise report that it is possible.

---

## Optimized Solution

### Dry run for array 2, 6, 9, with 1 absent

The set of distinct values is 2, 6, 9. The value 1 is not a member of that set, so the answer is immediately yes, without needing to check for any consecutive pairs at all, matching the earlier reasoning that absence of 1 alone already guarantees success.

### Why This Works

The value 1 is the only value that can never change under this operation, since every allowed x is 2 or larger. When 1 is absent, folding the current maximum down to 0 repeatedly never creates a new obstacle, since untouched values keep their exact original value and only the maximum ever changes. When 1 is present, every other value must eventually reach exactly 1, and folding the current maximum down to 1 stays safe exactly as long as no other present value would accidentally be zeroed out along the way, which is precisely ruled out by the absence of any consecutive pair.

![Building the set of distinct values once, then checking for 1 and for any consecutive pair, directly answers the question without simulating a single operation.](../images/cf-1295c-make-equal-with-mod/1786376239480-786378416.png)

*Building the set of distinct values once, then checking for 1 and for any consecutive pair, directly answers the question without simulating a single operation.*

### Code walkthrough

**python**

```python
def solve(a):
    values = set(a)
    if 1 not in values:
        return True

    for m in values:
        if (m + 1) in values:
            return False

    return True
```

**java**

```java
static boolean solve(int[] a) {
    Set<Integer> values = new HashSet<>();
    for (int v : a) values.add(v);

    if (!values.contains(1)) return true;

    for (int m : values) {
        if (values.contains(m + 1)) return false;
    }
    return true;
}
```

**cpp**

```cpp
bool solve(vector<int>& a) {
    unordered_set<int> values(a.begin(), a.end());

    if (values.find(1) == values.end()) return true;

    for (int m : values) {
        if (values.count(m + 1)) return false;
    }
    return true;
}
```

---

## Further Optimization (If Possible)

Since building the set of distinct values and checking every value for its neighbor each take time proportional to the number of distinct values present, with no repeated work anywhere, this approach is already optimal, and no further meaningful improvement is possible.

> **Why There Is Only One Real Rule Here**
> 
> Every distinct value must be examined at least once to check for a neighboring value, which is already achieved in a single pass over the set, so no further optimization is possible.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (simulate operation sequences) | Unbounded, grows with the reachable state space | Grows with visited states | Correct on tiny cases only, completely impractical at the actual problem's scale. |
| Fixed point case check | O(n) | O(n) | The expected and correct approach, built entirely around the single fact that 1 can never change. |

---

## Key Takeaways

The core idea is that the value 1 is a permanent fixed point under this operation, since every allowed x is 2 or larger, and this single fact reduces the entire question to checking whether 1 is present, and if so, whether any 2 consecutive integer values coexist in the array.

### Common Mistakes

- Trying to simulate operation sequences directly instead of recognizing the fixed point structure.
- Forgetting that the check for consecutive values only matters at all when 1 is actually present in the array.
- Checking for a consecutive pair using the array's index positions instead of its actual values.
- Assuming the presence of any repeated or nearby values always blocks equalization, rather than specifically checking for the value 1 alongside a true numeric neighbor.

### Edge Cases

| Case | Detail |
|---|---|
| Every element already equal | Correctly answered yes immediately, with no operations needed at all. |
| The array contains 0 but not 1 | Correctly answered yes, since the absence of 1 is all that matters here. |
| The array contains both 0 and 1 | Correctly answered no, since 0 and 1 are themselves a consecutive pair. |
| A single element array | Correctly answered yes, since a single element is trivially already equal to itself. |

### Interview Tips

This problem rewards searching for a fixed point or invariant under the given operation before attempting any simulation, since operations that seem to allow endless exploration often hide a single unchanging structural fact that collapses the whole problem. Clearly explaining why 1 specifically can never change demonstrates strong number theoretic reasoning.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if x could also be exactly 1, think about how that would immediately make every array equalizable to 0 in a single step, removing the entire case analysis.  
>   
> If they say what if the target value did not have to be 0 or 1, think about how the same fixed point reasoning would need to identify whichever value becomes unchangeable under the new rules.  
>   
> If they say can you find the actual sequence of operations rather than just a yes or no answer, think about how repeatedly folding the current maximum down, as shown in the worked examples, already constructs 1 explicitly.

### Interview Follow up Questions

- How would you modify this approach to also output an explicit sequence of operations that achieves equalization?
- What would change if the operation allowed choosing a different x for each individual element instead of one shared x for the whole array?
- Can you prove why an element equal to 2, sitting alongside a frozen 1, can never become anything other than 0 or 2?
- How would the fixed point reasoning change if the operation used integer division instead of remainder?

### Pattern Connections

- Fixed point identification, a powerful technique whenever a given operation leaves certain special values completely unchanged.
- Case analysis built from a single structural fact, rather than broad simulation, a valuable general interview skill.
- Reasoning about reachability through invariants instead of exhaustive search, a pattern that recurs across many constructive problems.

> **Complexity Summary**
> 
> The fixed point case check approach runs in O(n) time, from building the set of distinct values and checking each one for a neighboring value, using O(n) additional space for that set.

---

## Final Summary

- Pattern: fixed point identification around the value 1.
- Core Idea: 1 can never change under this operation, so the whole question reduces to whether 1 is present alongside a consecutive pair of values.
- Time: O(n), from building the distinct value set and checking each value once.
- Space: O(n), for the set of distinct values.
- Most Important Observation: any element already equal to 1 is permanently frozen, since every allowed x is 2 or larger.
- Interview Difficulty: intermediate, since finding the fixed point takes real insight even though the final check is simple.
- One line memory trick: 1 never changes, so check if 1 is present and, if so, whether any 2 numbers exactly 1 apart are stuck alongside it.

---

# Practice in the code editor

## Problem

You are given an array of n non-negative integers a_1, a_2, ..., a_n.

You can perform the following operation: choose an integer x >= 2 and replace every number of the array by its remainder when divided by x, that is, set a_i to a_i mod x for all 1 <= i <= n at the same time. You may choose a different x for each operation.

Determine whether it is possible to make all elements of the array equal by applying the operation zero or more times.

Note that an array with a single element, or an array whose elements are already equal, needs no operations at all. Also note that a value 0 or 1 never changes under the operation, because x is at least 2.

This version has a single test case per input.

Input format: the first line contains an integer n, the length of the array. The second line contains n integers a_1, a_2, ..., a_n separated by spaces.

Output format: print YES if it is possible to make all elements equal, otherwise print NO.

## Examples

**Example 1**

```
Input:  a = [4,7]
Output: YES
```

Choose x = 3: 4 mod 3 = 1 and 7 mod 3 = 1, so the array becomes [1, 1].
**Example 2**

```
Input:  a = [1,2,5]
Output: NO
```

The 1 can never change. To make 2 equal to 1 we would need 2 mod x = 1, but 2 mod x is 0 for x = 2 and 2 for x > 2, so it is impossible.
**Example 3**

```
Input:  a = [1,4,7]
Output: YES
```

Choose x = 3: the array becomes [1, 1, 1].

## Constraints

- `1 <= n <= 10^5`
- `0 <= a_i <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Think about what happens to an element that is already equal to 1 under this operation.

</details>

<details><summary>Hint 2</summary>

If 1 never appears in the array, is there ever an obstacle to reaching all zeros?

</details>

<details><summary>Hint 3</summary>

If 1 does appear, when would folding another value down to 1 accidentally break something else?

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> a(n);
    for (auto &v : a) cin >> v;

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
        int[] a = new int[n];
        for (int i = 0; i < n; i++) a[i] = sc.nextInt();

        // Write your solution here.
    }
}

```

**python**

```python
def main():
    n = int(input())
    a = list(map(int, input().split()))

    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(lines[0]);
const a = lines[1].split(' ').map(Number);

// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
2
4 7
```

Expected output:

```
YES
```

