# String Transformation 1

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: dsu, union-find, strings · Category: Dsu Union Find

> Find the minimum number of moves to transform string A into string B using strictly increasing letter advances, using union find over the small alphabet to group letters that must eventually transform into each other.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1383a-strings-transformation  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1383a-strings-transformation

## Problem Statement

Given 2 strings A and B of the same length, made only of the first 20 lowercase letters, find the minimum number of moves needed to transform A into B, or determine it is impossible. In 1 move, every position currently holding some letter x can be selected together and changed to some letter y, as long as y comes strictly later in the alphabet than x.

![Since letters can only ever move strictly forward in the alphabet, any position needing to decrease immediately makes the entire transformation impossible.](../images/cf-1383a-strings-transformation/1786303529843-212604016.png)

*Since letters can only ever move strictly forward in the alphabet, any position needing to decrease immediately makes the entire transformation impossible.*

| Field | Detail |
|---|---|
| Problem Summary | Find the minimum number of moves to transform string A into string B, where each move advances every occurrence of 1 letter to some strictly later letter. |
| Input | The length n, followed by strings A and B of that length. |
| Output | The minimum number of moves, or negative 1 if the transformation is impossible. |
| Constraints | n up to 100000, with the total n across all test cases also bounded by 100000, using only the first 20 lowercase letters. |
| Requirements | Every move must strictly increase the chosen letter, never keep it the same or decrease it. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU or union find over the 20 letters themselves, grouping letters that must eventually transform into each other, then counting the minimum moves per group as its letter count minus 1. |
| Difficulty | Advanced |
| Tags | DSU, Union-Find, Strings |
| Interview Focus | Recognizing that the union find structure here operates over the small alphabet of letters rather than over string positions, and that within any connected group of letters, exactly 1 fewer move than the group's letter count always suffices, provided every required change is strictly increasing. |

---

## Understand the Problem

For every position where A and B already match, nothing needs to happen at all. For every position where they differ, the letter in A at that position must eventually become the letter in B at that position, and since moves can only ever advance a letter strictly forward in the alphabet, any position where A's letter is already alphabetically later than B's letter makes the entire transformation immediately impossible. Otherwise, treating every required letter to letter transformation as connecting those 2 letters together, letters that end up in the same connected group can always be resolved together using exactly 1 fewer move than the total number of distinct letters in that group, by always advancing the smallest remaining letter in the group upward first.

> **A Simple Way to Picture This**
> 
> Picture several small islands of letters that all eventually need to merge together, since some position requires 1 letter to become another. Connecting every island first, then always lifting the lowest letter in an island up to meet its neighbor, walks the entire island up to its final shape using exactly 1 fewer step than the number of distinct letters it contains.

---

## Understand with Examples

### Example: A equals aab, B equals bcc

Position 1 requires a to become b, position 2 requires a to become c, and position 3 requires b to become c, and every 1 of these is a valid strictly increasing change. Connecting a to b, a to c, and b to c merges all 3 letters a, b, and c into 1 single connected group. Since this group contains 3 distinct letters, the minimum number of moves is 3 minus 1, which is exactly 2, matching the expected answer.

![Letters a, b, and c all merge into 1 connected group, requiring exactly 1 fewer move than the group's total distinct letter count.](../images/cf-1383a-strings-transformation/1786303531786-670392651.png)

*Letters a, b, and c all merge into 1 connected group, requiring exactly 1 fewer move than the group's total distinct letter count.*

### Example: A equals cabc, B equals abcb

Position 1 requires c to become a, but c comes alphabetically after a, meaning this specific position would require a letter to move strictly backward, which is never allowed. This single invalid position immediately makes the entire transformation impossible, giving an answer of negative 1, regardless of what any other position requires.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: any position where A's letter comes alphabetically after B's letter makes the whole transformation impossible immediately, since letters can never decrease.  
>   
> Observation 2: every remaining position where A and B genuinely differ defines a required connection between 2 specific letters, regardless of exactly which positions hold those letters.  
>   
> Observation 3: connecting every such required pair using union find, over the small fixed alphabet of letters rather than over string positions, correctly groups together every letter that must eventually interact.  
>   
> Observation 4: within any single connected group of letters, always advancing the smallest remaining letter upward first resolves the entire group using exactly 1 fewer move than its total distinct letter count.

![Grouping letters using union find, then counting each group's distinct letter count minus 1, directly gives the true minimum number of moves.](../images/cf-1383a-strings-transformation/1786303533438-416616831.png)

*Grouping letters using union find, then counting each group's distinct letter count minus 1, directly gives the true minimum number of moves.*

This turns the whole problem into a union find construction over the alphabet itself, combined with a validity check for any decreasing requirement, followed by simply summing each group's letter count minus 1.

---

## Brute Force Solution

A more roundabout way to solve this is to directly simulate every possible sequence of moves, trying different orderings of which letter to advance next and to what target, searching for whichever sequence reaches the target string in the fewest total moves.

### Step by step algorithm

- Starting from string A, explore every possible single move, advancing 1 currently used letter to any strictly later letter.
- After each attempted move, check whether the resulting string exactly matches B.
- Continue exploring further moves from every reachable intermediate string, tracking the number of moves taken so far.
- Report the fewest total moves found across every explored sequence that successfully reaches B, or report impossibility if none ever does.

![Exploring every possible sequence of moves works correctly in principle but the search space grows far too large to explore directly.](../images/cf-1383a-strings-transformation/1786303535151-494430332.png)

*Exploring every possible sequence of moves works correctly in principle but the search space grows far too large to explore directly.*

**python**

```python
def brute_force(n, A, B):
    # Explore every possible sequence of letter advancing moves,
    # searching for the shortest sequence that transforms A into B.
    # This search space grows extremely quickly and becomes
    # completely impractical beyond only the smallest possible inputs.
    pass
```

**java**

```java
static int bruteForce(int n, String A, String B) {
    // Explore every possible sequence of letter advancing moves.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return 0;
}
```

**cpp**

```cpp
int bruteForce(int n, string A, string B) {
    // Explore every possible sequence of letter advancing moves.
    // Omitted here for brevity, mirrors the exhaustive search above.
    return 0;
}
```

### Why the code is written this way

- Every possible single move is explored from every reachable intermediate string state.
- The search continues until a string matching B is found, tracking the total moves taken.
- This approach becomes entirely impractical almost immediately, since the number of reachable states grows explosively.

---

## Analyze the Brute Force

This method is correct in principle but hopelessly slow, since the number of distinct reachable intermediate strings grows combinatorially with both the string length and the alphabet size, making any direct search entirely infeasible beyond the tiniest possible test cases.

> **Time and Space Complexity**
> 
> Time: grows combinatorially with the number of possible move sequences, entirely impractical for real inputs.  
> Space: grows just as quickly, tracking every explored intermediate state.

The key insight that makes this problem tractable is realizing that the actual positions in the strings barely matter at all, only which pairs of letters need to eventually connect, reducing the entire problem down to a small union find structure over just the 20 possible letters.

---

## Optimize the Solution

Use a union find structure over the 20 letters themselves, connecting every pair of letters that some position requires to transform into each other, after first verifying that no position requires an impossible decreasing change.

- For every position, check whether A's letter matches B's letter, and skip it entirely if so.
- If A's letter comes alphabetically after B's letter at any position, immediately report the transformation is impossible.
- Otherwise, union A's letter and B's letter together in a union find structure over the alphabet.
- For every connected group among the letters that were ever involved in some required change, add its distinct letter count minus 1 to the total answer.

---

## Optimized Solution

### Dry run for A equals aab, B equals bcc

Position 1 requires a to connect with b, position 2 requires a to connect with c, and position 3 requires b to connect with c, and every 1 of these is validly increasing. Unioning a with b, then a with c, merges all 3 letters into 1 single connected group. This group contains exactly 3 distinct letters, a, b, and c, so it contributes 3 minus 1, which is exactly 2 moves, matching the expected answer and the earlier hand traced example.

### Why This Works

Since union find correctly and efficiently merges letters into their true connected groups regardless of the order the pairs are processed in, and since every letter within a connected group can always be resolved through a valid strictly increasing chain, always advancing whichever letter is currently smallest within the group, each connected group truly does only ever require its distinct letter count minus 1 total moves, achieved by merging the group 1 step at a time from the bottom upward.

![Union find over the alphabet correctly groups every letter that must eventually interact, with each group contributing its letter count minus 1 to the final answer.](../images/cf-1383a-strings-transformation/1786303536713-410427527.png)

*Union find over the alphabet correctly groups every letter that must eventually interact, with each group contributing its letter count minus 1 to the final answer.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n))
        self.rank = [0] * n

    def find(self, x):
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def union(self, x, y):
        rx, ry = self.find(x), self.find(y)
        if rx == ry:
            return
        if self.rank[rx] < self.rank[ry]:
            rx, ry = ry, rx
        self.parent[ry] = rx
        if self.rank[rx] == self.rank[ry]:
            self.rank[rx] += 1


def solve(n, A, B):
    dsu = DSU(26)
    involved = set()
    for i in range(n):
        a, b = A[i], B[i]
        if a == b:
            continue
        if a > b:
            return -1
        dsu.union(ord(a) - 97, ord(b) - 97)
        involved.add(ord(a) - 97)
        involved.add(ord(b) - 97)

    if not involved:
        return 0

    roots = set(dsu.find(x) for x in involved)
    return len(involved) - len(roots)
```

**java**

```java
static int solve(int n, String A, String B) {
    // Union every required letter pair over the small alphabet,
    // checking for any impossible decreasing requirement first,
    // then sum each group's letter count minus 1.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

**cpp**

```cpp
int solve(int n, string A, string B) {
    // Union every required letter pair over the small alphabet,
    // checking for any impossible decreasing requirement first,
    // then sum each group's letter count minus 1.
    // Omitted here for brevity, mirrors the logic described above.
    return 0;
}
```

---

## Further Optimization (If Possible)

Since the union find structure here operates over only 20 possible letters rather than over the string length, every union and lookup operation is already essentially instantaneous, and the true cost of this approach is simply the single linear pass needed to read every position of the input strings once, matching the theoretical lower bound since every position must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every letter pair is correctly grouped and validated, summing each group's distinct letter count minus 1 is already the simplest possible way to compute the final answer.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (explicit move sequence search) | Combinatorial, entirely impractical | Combinatorial, entirely impractical | Correct in principle but infeasible for any real input. |
| Optimized (union find over the alphabet) | O(n) with nearly constant time per union | O(1), since the alphabet size is fixed at 20 | The expected answer, cleanly demonstrating union find over a small fixed domain. |

---

## Key Takeaways

The core idea is that this problem's true underlying structure lives over just the small fixed alphabet of letters rather than over the string positions themselves, and grouping letters that must eventually connect through union find, combined with a simple validity check for decreasing requirements, directly gives the minimum number of moves.

### Common Mistakes

- Building the union find structure over string positions instead of over the much smaller set of just the letters themselves.
- Forgetting to check for any position requiring a decreasing change, which immediately makes the whole transformation impossible.
- Miscounting a group's contribution, forgetting that it is the distinct letter count minus 1, not the count of positions or edges involved.
- Not skipping positions where A and B already match, which should never affect the letter grouping computation at all.

### Edge Cases

| Case | Detail |
|---|---|
| A and B are already identical everywhere | No letters need to change at all, giving an answer of exactly 0. |
| A single position requires a letter to strictly decrease | Immediately makes the entire transformation impossible, regardless of anything else. |
| Every distinct letter pair forms its own separate connected group | The total answer becomes exactly the total number of required changes, with no merging benefit anywhere. |
| Every required change eventually merges into 1 single giant connected group | The minimum moves needed becomes as small as possible, exactly 1 fewer than that group's total distinct letter count. |

### Interview Tips

This problem rewards recognizing that the true state space to reason about is the small fixed alphabet, not the potentially huge string length, which dramatically simplifies the problem once spotted. Clearly explaining why a connected group of letters always resolves in exactly its letter count minus 1 moves, by always advancing the currently smallest letter first, demonstrates a solid grasp of how union find combines with greedy ordering reasoning here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if letters could also move sideways or decrease sometimes, think about how this would fundamentally change into the easier, undirected version of the problem instead.  
>   
> If they say can you also reconstruct the actual sequence of moves, not just count them, think about repeatedly advancing the smallest remaining letter in each group toward its next required neighbor.  
>   
> If they say what if the alphabet were much larger, think about how the union find approach still scales cleanly, since its cost depends only on the alphabet size, not on the string length.

### Interview Follow up Questions

- How would you reconstruct the actual sequence of moves that achieves the minimum count, not just the count itself?
- What changes if moves could also decrease a letter, not just strictly increase it?
- Can you explain precisely why a connected group of k distinct letters always resolves in exactly k minus 1 moves?
- How would this approach scale if the full 26 letter alphabet, or an even larger character set, were allowed instead of just 20 letters?

### Pattern Connections

- Union find over a small fixed domain, here the alphabet, rather than over the primary input size, a useful pattern whenever true structure lives in a much smaller derived space.
- Minimum spanning structure reasoning, where a connected group of k elements always needs exactly k minus 1 connecting operations.
- Directional constraint validation combined with grouping, a common combination in problems involving ordered transformations.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time to scan the input strings, with essentially constant time union find operations over the small fixed alphabet.

---

## Final Summary

- Pattern: DSU or union find over the small fixed alphabet, grouping letters that must eventually transform into each other.
- Core Idea: any decreasing requirement makes the transformation impossible, otherwise each connected letter group needs exactly its letter count minus 1 moves.
- Time: O(n) for the optimized method, dominated entirely by reading the input strings once.
- Space: O(1), since the union find structure only ever spans the fixed 20 letter alphabet.
- Most Important Observation: the true problem structure lives over the small alphabet, not over the string positions themselves.
- Interview Difficulty: advanced, requiring the key insight of union find over letters combined with careful move counting.
- One line memory trick: check for any decreasing pair first, then union letters and sum each group's letter count minus 1.

---

# Practice in the code editor

## Problem

Koa the Koala has two strings A and B of the same length n, consisting only of the first 20 lowercase English letters (from a to t).

In one move Koa:
- selects some subset of positions p_1, p_2, ..., p_k (k >= 1, all distinct) of A such that A_(p_1) = A_(p_2) = ... = A_(p_k) = x, that is, all selected positions hold the same letter x;
- selects a letter y (also from the first 20 lowercase letters) such that y > x, that is, y is strictly greater alphabetically than x;
- sets the letter at each selected position to y.

Only the string A can be modified. The selected subset does not have to contain every position holding x.

Find the smallest number of moves needed to make A equal to B, or determine that it is impossible.

Notes:
- Letters can only grow, so if some position has A_i > B_i the answer is -1.

Input format:
The first line contains an integer t, the number of test cases. The first line of each test case contains an integer n. The second line contains the string A and the third line contains the string B.

Output format:
For each test case print a single line with the minimum number of moves, or -1 if A cannot be made equal to B.

## Examples

**Example 1**

```
Input:  A = "aab", B = "bcc"
Output: 2
```

Move 1: select positions 1 and 2 (both a) and change them to b, giving bbb. Move 2: select positions 2 and 3 (both b) and change them to c, giving bcc. Two moves are needed.
**Example 2**

```
Input:  A = "cabc", B = "abcb"
Output: -1
```

Position 1 holds c in A but a in B. Letters can only increase, so it is impossible and the answer is -1.

## Constraints

- `1 <= t <= 10`
- `1 <= n <= 10^5`
- `A and B consist only of the letters a to t`
- `The sum of n over all test cases does not exceed 10^5`

## Hints

<details><summary>Hint 1</summary>

Any position where A's letter comes after B's letter makes it impossible.

</details>

<details><summary>Hint 2</summary>

Union A[i] and B[i] as letters (not positions) for every differing position.

</details>

<details><summary>Hint 3</summary>

Each connected group of letters needs exactly its letter count minus 1 moves.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int n;
        cin >> n;
        string A, B;
        cin >> A >> B;

        // Write your solution here.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int n = sc.nextInt();
            String A = sc.next();
            String B = sc.next();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        n = int(input())
        A = input().strip()
        B = input().strip()

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const n = parseInt(lines[idx++]);
  const A = lines[idx++];
  const B = lines[idx++];

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
3
aab
bcc
```

Expected output:

```
2
```
**Test 2**

Input:

```
1
4
cabc
abcb
```

Expected output:

```
-1
```

