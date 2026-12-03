# Sakurako's Hobby

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: dsu, union-find, cycles · Category: Dsu Union Find

> For a permutation split into disjoint cycles, compute for every index the count of black colored numbers within its own cycle, using union find to group indices by their cycle.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-2008d-reachable-black-numbers  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-2008d-reachable-black-numbers

## Problem Statement

Given a permutation p of length n, an integer j is reachable from an integer i if repeatedly assigning i equal to p at position i, some number of times, eventually reaches j. Each number in the permutation is colored either black or white. For every i from 1 to n, compute the count of black numbers reachable from i.

![Repeatedly following a permutation from any starting index always eventually cycles back to that same starting index, since a permutation is made up entirely of disjoint cycles.](../images/cf-2008d-reachable-black-numbers/1786301413348-591989668.png)

*Repeatedly following a permutation from any starting index always eventually cycles back to that same starting index, since a permutation is made up entirely of disjoint cycles.*

| Field | Detail |
|---|---|
| Problem Summary | For a permutation split into disjoint cycles, compute for every index the count of black colored numbers within its own cycle. |
| Input | A permutation of length n, along with a string marking each number as black or white. |
| Output | n integers, the count of black numbers reachable from each starting index. |
| Constraints | n up to 200000, with the total n across all test cases also bounded by 200000. |
| Requirements | Reachability must be computed by repeatedly following the permutation from a starting index. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU or direct cycle detection, grouping every index with the index it maps to under the permutation, then counting black members per group. |
| Difficulty | Beginner |
| Tags | DSU, Union-Find, Cycles |
| Interview Focus | Recognizing that every permutation decomposes into disjoint cycles, and that reachability from any index is exactly the set of indices sharing its cycle, turning the entire problem into a per group counting task. |

---

## Understand the Problem

Since p is a permutation, every index eventually returns to itself after repeatedly following p, because a permutation always decomposes into a collection of disjoint cycles that together cover every index exactly once. The set of indices reachable from any starting index i is therefore exactly the entire cycle containing i, nothing more and nothing less. This means the count of black numbers reachable from i is simply the count of black numbers within that one cycle, which can be computed once per cycle instead of separately for every single index.

> **A Simple Way to Picture This**
> 
> Picture a group of people standing in several separate circles, where each person always points to exactly 1 other person in their own circle. Starting from any person and following the pointing chain always stays within that same circle forever, so counting how many black shirted people are in a circle answers the question for every single person standing in it at once.

---

## Understand with Examples

### Example: p = [3, 5, 6, 1, 2, 4], numbers 1, 2, 4, 6 colored black

Following the permutation from index 1 gives 1 leads to 3, which leads to 6, which leads to 4, which leads back to 1, forming the cycle containing the numbers 1, 3, 6, 4. Following from index 2 gives 2 leads to 5, which leads back to 2, forming the separate cycle containing the numbers 2, 5. Within the first cycle, the black numbers are 1, 6, 4, a count of 3, so every index in that cycle gets an answer of 3. Within the second cycle, only 2 is black, a count of 1, so both indices in that cycle get an answer of 1, giving a final answer sequence of 3, 1, 3, 3, 1, 3 for indices 1 through 6.

![The permutation splits into 2 disjoint cycles, and the black count within each cycle directly gives the answer for every index inside it.](../images/cf-2008d-reachable-black-numbers/1786301415275-492973120.png)

*The permutation splits into 2 disjoint cycles, and the black count within each cycle directly gives the answer for every index inside it.*

### Example: p = [3, 5, 6, 1, 2, 4], all 6 numbers colored black

The same 2 cycles form as before, the cycle containing 1, 3, 6, 4 and the cycle containing 2, 5. Since every number is black this time, the first cycle has a black count of 4 and the second cycle has a black count of 2, giving a final answer sequence of 4, 2, 4, 4, 2, 4 for indices 1 through 6.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since p is a permutation, following it repeatedly from any starting index always traces out exactly 1 cycle, and every index belongs to exactly 1 such cycle.  
>   
> Observation 2: the set of numbers reachable from any index i is precisely every number in the same cycle as i, since continuing to follow the permutation can never leave that cycle.  
>   
> Observation 3: this means the black count for every index in a cycle is identical, equal to the total count of black numbers within that entire cycle.  
>   
> Observation 4: grouping every index with the index it maps to, using a union find structure, while tracking a running black count per group, directly computes every cycle's black count in 1 pass.

![Grouping indices by following the permutation, using union find with a tracked black count per group, directly answers every index at once.](../images/cf-2008d-reachable-black-numbers/1786301417026-5464286.png)

*Grouping indices by following the permutation, using union find with a tracked black count per group, directly answers every index at once.*

This turns the whole problem into finding cycles, either through a union find structure or through a single direct traversal marking visited indices, then broadcasting each cycle's black count to every index within it.

---

## Brute Force Solution

A more roundabout way to solve this is to, for every single index, repeatedly follow the permutation and count black numbers seen until returning to the starting index, without remembering any previously computed cycle.

### Step by step algorithm

- For every index i from 1 to n, start a fresh traversal from i.
- Repeatedly follow the permutation, counting black numbers encountered, until returning back to i.
- Record this count as the answer for i.
- Repeat this entire process independently for every index.

![Independently traversing the entire cycle from every single starting index repeats the same counting work many times over.](../images/cf-2008d-reachable-black-numbers/1786301418580-280874601.png)

*Independently traversing the entire cycle from every single starting index repeats the same counting work many times over.*

**python**

```python
def brute_force(n, p, black):
    answers = []
    for i in range(1, n + 1):
        count = 0
        cur = i
        while True:
            if black[cur]:
                count += 1
            cur = p[cur - 1]
            if cur == i:
                break
        answers.append(count)
    return answers
```

**java**

```java
static int[] bruteForce(int n, int[] p, boolean[] black) {
    // For every index, independently retraverse its entire cycle.
    // Omitted here for brevity, mirrors the direct traversal above.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<int>& p, vector<bool>& black) {
    // For every index, independently retraverse its entire cycle.
    // Omitted here for brevity, mirrors the direct traversal above.
    return vector<int>(n);
}
```

### Why the code is written this way

- Every index independently triggers its own full traversal of the cycle it belongs to.
- The traversal stops only once it returns back to the original starting index.
- The exact same cycle can be retraversed many times, once for every index that happens to belong to it.

---

## Analyze the Brute Force

This method is correct but wasteful, since every index in a cycle of length k independently retraverses that same cycle, giving a total cost proportional to the sum of squared cycle lengths, which in the worst case, a single cycle covering all n indices, becomes quadratic in n.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, when 1 large cycle covers most indices.  
> Space: O(n) for storing the answers.

The repeated retraversal is the clear bottleneck, since every cycle's black count only ever needs to be computed once, then broadcast to every index that belongs to it.

---

## Optimize the Solution

Use a union find structure, or equivalently a single visited marking traversal, to identify each cycle exactly once, tracking a running black count per group, then broadcasting the final count to every member.

- Initialize a union find structure with 1 node per index, along with a running black count array initialized from each index's own color.
- For every index i, union it with the index p at position i.
- After processing every index, every group corresponds to exactly 1 cycle, holding the correct total black count for that cycle.
- For every index, output the black count belonging to its own group.

---

## Optimized Solution

### Dry run for p = [3, 5, 6, 1, 2, 4], black numbers 1, 2, 4, 6

Unioning every index i with the index at position i gives 1 with 3, 3 with 6, 6 with 4, 4 with 1, all merging into a single group holding indices 1, 3, 6, 4, and separately 2 with 5, merging into a second group holding indices 2, 5. The first group's black count sums to 3, from numbers 1, 6, 4, and the second group's black count sums to 1, since only 2 is black and 5 is white. Broadcasting these counts gives the final answer 3, 1, 3, 3, 1, 3 for indices 1 through 6, matching the earlier hand traced example.

### Why This Works

Since union find correctly and efficiently merges indices into their true connected groups regardless of the order operations are performed in, and every cycle in a permutation is exactly 1 connected group under the relation of an index being unioned with the index it maps to, this approach correctly computes every cycle exactly once. Tracking a running black count during every union operation means the final group sums are exactly each cycle's true black count, ready to be broadcast to every member.

![Union find merges every index into its true cycle exactly once, with each group's tracked black count giving the answer for every member.](../images/cf-2008d-reachable-black-numbers/1786301420197-571582879.png)

*Union find merges every index into its true cycle exactly once, with each group's tracked black count giving the answer for every member.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n, black):
        self.parent = list(range(n + 1))
        self.rank = [0] * (n + 1)
        self.count = [1 if black[i] else 0 for i in range(n + 1)]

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
        self.count[rx] += self.count[ry]
        if self.rank[rx] == self.rank[ry]:
            self.rank[rx] += 1


def solve(n, p, black):
    dsu = DSU(n, black)
    for i in range(1, n + 1):
        dsu.union(i, p[i - 1])
    return [dsu.count[dsu.find(i)] for i in range(1, n + 1)]
```

**java**

```java
static int[] solve(int n, int[] p, boolean[] black) {
    // Union every index with the index it maps to, tracking a running
    // black count per group, then broadcast each group's total.
    // Omitted here for brevity, mirrors the logic described above.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<int>& p, vector<bool>& black) {
    // Union every index with the index it maps to, tracking a running
    // black count per group, then broadcast each group's total.
    // Omitted here for brevity, mirrors the logic described above.
    return vector<int>(n);
}
```

---

## Further Optimization (If Possible)

Since a permutation's cycles can also be found directly with a single linear traversal using a visited marker array, entirely skipping the union find structure, this approach is an equally efficient linear time alternative that some prefer for its simplicity, though it relies on the special guarantee that following a permutation always traces out clean, non-branching cycles.

> **Why There Is Only One Real Rule Here**
> 
> Both the union find approach and the direct visited marking traversal already run in essentially linear time, so the only real choice is implementation style rather than any further algorithmic improvement.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (independent retraversal per index) | O(n squared) worst case | O(n) | Correct but too slow for large permutations dominated by one big cycle. |
| Optimized (union find or direct cycle traversal) | O(n) with nearly constant time per union | O(n) | The expected answer, cleanly demonstrating cycle grouping. |

---

## Key Takeaways

The core idea is that every permutation decomposes into disjoint cycles, and the set of numbers reachable from any index is exactly its own cycle, so computing and broadcasting a black count once per cycle answers every index at once.

### Common Mistakes

- Retraversing the same cycle separately for every index it contains, wasting significant time on large cycles.
- Confusing the color of a position with the color of the number stored there, since the coloring string describes the numbers, not the positions.
- Forgetting that every index belongs to exactly 1 cycle, since a permutation guarantees this structure automatically.
- Not broadcasting the final group count back to every single member of a cycle before producing the output.

### Edge Cases

| Case | Detail |
|---|---|
| Every number is black | Every cycle's black count simply equals its own length. |
| Every number is white | Every index correctly receives an answer of 0. |
| A permutation made entirely of self loops, meaning p at position i equals i for every i | Every cycle has length 1, and each index's answer depends only on its own color. |
| A single cycle covering the entire permutation | The union find approach still correctly handles this in linear time, unlike the brute force approach. |

### Interview Tips

This problem rewards immediately recognizing the cycle structure of permutations, and clearly explaining why reachability collapses to exactly 1 cycle rather than a broader set of reachable indices. Demonstrating both the union find implementation and the simpler direct visited marking traversal shows flexibility, since both are considered strong, efficient solutions here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the values could repeat, meaning the array is not a true permutation, think about how the input would then instead form a functional graph with potential trees hanging off cycles, requiring a different traversal strategy entirely.  
>   
> If they say can you avoid a formal union find structure, think about the equally valid direct traversal that marks visited indices and processes 1 full cycle at a time.  
>   
> If they say what if colors could update after queries, think about how a running per cycle count would need to support fast updates, motivating a different data structure such as a Fenwick tree per cycle.

### Interview Follow up Questions

- How would this change if the input were a general function instead of a strict permutation, allowing repeated values?
- Can you solve this using a direct visited marking traversal instead of union find, and how would the implementation differ?
- What if queries could update a number's color afterward, and you needed to answer reachability counts again efficiently?
- How would you find the length of the longest cycle in the permutation using the same underlying technique?

### Pattern Connections

- Cycle detection in permutations and functional graphs, a foundational technique appearing across many graph and array problems.
- Union find connected components problems, where grouping elements under simple pairwise relationships enables efficient per group aggregation.
- Broadcast style problems generally, where a value computed once for an entire group is then reported for every individual member of that group.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time using either union find or a direct cycle traversal, with O(n) space for tracking groups and their counts.

---

## Final Summary

- Pattern: DSU or direct cycle detection, grouping indices by the permutation and counting black members per cycle.
- Core Idea: every index reaches exactly its own cycle, so a black count computed once per cycle answers every index within it.
- Time: O(n) for the optimized method, compared to O(n squared) worst case for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: a permutation always decomposes cleanly into disjoint cycles covering every index exactly once.
- Interview Difficulty: easy, a clean introduction to cycle detection combined with union find.
- One line memory trick: union every index with where it points, count black per group, broadcast the count to every member.

---

# Practice in the code editor

## Problem

For a permutation p of length n, Sakurako calls an integer j reachable from an integer i if it is possible to make i equal to j by applying the assignment i = p_i some number of times (possibly zero, so i is reachable from itself).

For example, if p = [3, 5, 6, 1, 2, 4], then 4 is reachable from 1, because i = 1, then i = p_1 = 3, then i = p_3 = 6, then i = p_6 = 4.

Each number of the permutation is colored either black or white. The coloring is given by a string s of length n: if s_i = 0 then the number p_i is colored black, and if s_i = 1 then the number p_i is colored white. Note that the color in position i belongs to the value p_i, not to the index i.

Sakurako defines F(i) as the number of black integers that are reachable from i. Compute F(i) for every i from 1 to n.

Input format: The first line contains an integer t, the number of test cases. Each test case consists of three lines: the first contains n, the second contains the permutation p_1, p_2, ..., p_n, and the third contains the string s of n characters 0 and 1.

Output format: For each test case print one line with n integers separated by spaces: F(1), F(2), ..., F(n).

## Examples

**Example 1**

```
Input:  t = 1
n = 6, p = [3, 5, 6, 1, 2, 4], s = "110000"
Output: 3 1 3 3 1 3
```

The colors are: p_1 = 3 white, p_2 = 5 white, and 6, 1, 2, 4 black. The cycle 1, 3, 6, 4 contains the black numbers 1, 6 and 4, so F(1) = F(3) = F(6) = F(4) = 3. The cycle 2, 5 contains only the black number 2, so F(2) = F(5) = 1.
**Example 2**

```
Input:  t = 1
n = 6, p = [3, 5, 6, 1, 2, 4], s = "000000"
Output: 4 2 4 4 2 4
```

All numbers are black. The cycle 1, 3, 6, 4 has 4 numbers and the cycle 2, 5 has 2 numbers, so the answers are 4 2 4 4 2 4.

## Constraints

- `1 <= t <= 10^4`
- `1 <= n <= 2 * 10^5`
- `p is a permutation of 1 to n`
- `s consists only of the characters 0 and 1`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Every permutation decomposes into disjoint cycles.

</details>

<details><summary>Hint 2</summary>

Reachability from i is exactly the cycle containing i.

</details>

<details><summary>Hint 3</summary>

Union each index with the index it maps to, tracking a black count per group.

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
        vector<int> p(n + 1);
        for (int i = 1; i <= n; i++) cin >> p[i];
        string s;
        cin >> s;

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
            int[] p = new int[n + 1];
            for (int i = 1; i <= n; i++) p[i] = sc.nextInt();
            String s = sc.next();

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
        p = list(map(int, input().split()))
        s = input().strip()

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
  const p = lines[idx++].split(' ').map(Number);
  const s = lines[idx++];

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
6
3 5 6 1 2 4
110000
```

Expected output:

```
3 1 3 3 1 3
```
**Test 2**

Input:

```
1
6
3 5 6 1 2 4
000000
```

Expected output:

```
4 2 4 4 2 4
```

