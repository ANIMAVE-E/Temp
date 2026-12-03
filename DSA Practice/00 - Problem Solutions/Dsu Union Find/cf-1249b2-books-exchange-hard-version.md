# Books Exchange (Hard Version)

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: dsu, union-find, cycles · Category: Dsu Union Find

> For a permutation describing how books get passed daily among kids, find for every kid the first day their own book returns to them, at scale up to 200000 kids, using union find to group kids by their cycle.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1249b2-books-exchange-hard-version  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1249b2-books-exchange-hard-version

## Problem Statement

There are n kids, each starting with a unique book. At the end of every day, the book currently held by the i-th kid is passed on to the p at position i-th kid, following a fixed permutation p that never changes from day to day. For every kid i, determine the number of the day on which their own original book first returns back to them. This version uses much larger constraints than the easy version, requiring a genuinely efficient approach.

![Every book follows the same fixed permutation each day, always eventually cycling back to its original owner, and larger inputs demand an efficient way to compute this.](../images/cf-1249b2-books-exchange-hard-version/1786303198010-360879740.png)

*Every book follows the same fixed permutation each day, always eventually cycling back to its original owner, and larger inputs demand an efficient way to compute this.*

| Field | Detail |
|---|---|
| Problem Summary | For a permutation describing how books get passed daily, find for every kid the first day their own book returns to them, under large scale constraints. |
| Input | A permutation p of length n, describing which kid receives each kid's book every day, across multiple queries. |
| Output | n integers per query, the first day each kid's own book returns to them. |
| Constraints | n up to 200000 per query, with the total n across all queries also bounded by 200000. |
| Requirements | The answer must reflect the exact day count, and the approach must scale efficiently to the full constraint size. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU or direct cycle detection, grouping every kid with the kid they pass their book to, then reporting each group's size as the answer for every member. |
| Difficulty | Beginner |
| Tags | DSU, Union-Find, Cycles |
| Interview Focus | Recognizing that a book returns to its owner exactly when a full cycle in the permutation completes, and that at this problem's much larger scale, only an efficient linear time approach can possibly finish in time. |

---

## Understand the Problem

Since p is a permutation, tracking any single book's journey day by day traces out exactly 1 cycle before returning to its starting owner, because permutations always decompose cleanly into disjoint cycles covering every kid exactly once. The number of days it takes for a book to return is therefore exactly the length of the cycle containing its original owner, since passing the book once per day for that many days completes exactly 1 full trip around the cycle. At this problem's much larger scale, up to 200000 kids per query, an approach that revisits the same cycle repeatedly for every single kid becomes far too slow, making an efficient grouping technique essential rather than merely convenient.

> **A Simple Way to Picture This**
> 
> Picture several separate rings of people, where everyone in a ring always passes an item to the same next person in that ring. An item always takes exactly as many days as there are people in its own ring before returning to whoever started it, and with potentially hundreds of thousands of people involved, recomputing this separately for everyone quickly becomes impossible.

---

## Understand with Examples

### Example: p = [5, 1, 2, 4, 3]

Following kid 1's book, it goes to kid 5 on day 1, kid 3 on day 2, kid 2 on day 3, and back to kid 1 on day 4, forming a cycle of length 4 containing kids 1, 5, 3, 2. Kid 4 passes their book only to themselves, forming a cycle of length 1 all on its own. This gives a final answer of 4, 4, 4, 1, 4 for kids 1 through 5, matching exactly how long each kid's own cycle takes to complete.

![Kids 1, 5, 3, 2 form one cycle of length 4, while kid 4 forms a separate cycle of length 1, directly giving each kid's answer.](../images/cf-1249b2-books-exchange-hard-version/1786303200441-758290540.png)

*Kids 1, 5, 3, 2 form one cycle of length 4, while kid 4 forms a separate cycle of length 1, directly giving each kid's answer.*

### Example: p = [4, 6, 1, 3, 5, 2]

Following kid 1's book traces out kid 4, then kid 3, then back to kid 1, a cycle of length 3 containing kids 1, 4, 3. Kid 2's book goes to kid 6, then back to kid 2, a cycle of length 2 containing kids 2, 6. Kid 5 passes their book only to themselves, a cycle of length 1. This gives a final answer of 3, 2, 3, 3, 1, 2 for kids 1 through 6.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since p is a permutation, following any kid's book day by day always traces out exactly 1 cycle before returning to that same kid.  
>   
> Observation 2: the number of days needed for a book to return is exactly the number of distinct kids in that cycle, since 1 day passes for every single step taken around it.  
>   
> Observation 3: every kid in the same cycle therefore shares the exact same answer, equal to that cycle's total length.  
>   
> Observation 4: at this problem's much larger scale, grouping every kid with the kid they pass their book to, using a union find structure that tracks a running size per group, is essential to compute every cycle's length efficiently enough to finish in time.

![Grouping kids by following the permutation, using union find with a tracked size per group, directly gives every kid's answer at once, efficiently enough for large inputs.](../images/cf-1249b2-books-exchange-hard-version/1786303202136-284383606.png)

*Grouping kids by following the permutation, using union find with a tracked size per group, directly gives every kid's answer at once, efficiently enough for large inputs.*

This turns the whole problem into finding cycle lengths, either through a union find structure or through a single direct traversal marking visited kids, then broadcasting each cycle's length to every kid within it, all in a single efficient linear pass.

---

## Brute Force Solution

A more roundabout way to solve this is to, for every single kid, independently simulate passing the book day by day and counting steps until it returns to that same kid.

### Step by step algorithm

- For every kid i from 1 to n, start a fresh simulation from i.
- Repeatedly follow the permutation, counting days, until the book returns back to kid i.
- Record this day count as the answer for kid i.
- Repeat this entire process independently for every kid.

![Independently simulating the entire cycle from every single kid repeats the same counting work many times over, becoming far too slow at this problem's larger scale.](../images/cf-1249b2-books-exchange-hard-version/1786303203765-254258210.png)

*Independently simulating the entire cycle from every single kid repeats the same counting work many times over, becoming far too slow at this problem's larger scale.*

**python**

```python
def brute_force(n, p):
    answers = []
    for i in range(1, n + 1):
        days = 0
        cur = i
        while True:
            cur = p[cur - 1]
            days += 1
            if cur == i:
                break
        answers.append(days)
    return answers
```

**java**

```java
static int[] bruteForce(int n, int[] p) {
    // For every kid, independently resimulate their entire cycle.
    // Omitted here for brevity, mirrors the direct simulation above.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<int>& p) {
    // For every kid, independently resimulate their entire cycle.
    // Omitted here for brevity, mirrors the direct simulation above.
    return vector<int>(n);
}
```

### Why the code is written this way

- Every kid independently triggers their own full simulation of the cycle they belong to.
- The simulation stops only once the book returns back to the original kid.
- The exact same cycle can be resimulated many times, once for every kid that happens to belong to it, which is disastrous at large scale.

---

## Analyze the Brute Force

This method is correct but far too slow at this problem's constraints, since every kid in a cycle of length k independently resimulates that same cycle, giving a total cost proportional to the sum of squared cycle lengths, which in the worst case, a single cycle covering all 200000 kids, becomes a cost of 200000 squared operations, hopelessly beyond what can finish in time.

> **Time and Space Complexity**
> 
> Time: O(n squared) in the worst case, when 1 large cycle covers most kids, completely infeasible at n up to 200000.  
> Space: O(n) for storing the answers.

The repeated resimulation is the clear bottleneck, and at this problem's scale it is not merely an inefficiency but an outright correctness barrier against finishing within the time limit, making the union find or direct traversal approach mandatory rather than optional.

---

## Optimize the Solution

Use a union find structure, or equivalently a single visited marking traversal, to identify each cycle exactly once, tracking a running size per group, then broadcasting the final size to every member.

- Initialize a union find structure with 1 node per kid, along with a size array initialized to 1 for every kid.
- For every kid i, union it with the kid at position i in the permutation.
- After processing every kid, every group corresponds to exactly 1 cycle, holding the correct total size for that cycle.
- For every kid, output the size belonging to its own group.

---

## Optimized Solution

### Dry run for p = [5, 1, 2, 4, 3]

Unioning every kid i with the kid at position i gives 1 with 5, 5 with 3, 3 with 2, 2 with 1, all merging into a single group holding kids 1, 5, 3, 2, and separately kid 4 unions with itself, remaining a group of size 1 all on its own. The first group's size is 4 and the second group's size is 1. Broadcasting these sizes gives the final answer 4, 4, 4, 1, 4 for kids 1 through 5, matching the earlier hand traced example, and this same technique scales cleanly to inputs of 200000 kids without any repeated work.

### Why This Works

Since union find correctly and efficiently merges kids into their true connected groups regardless of the order operations are performed in, and every cycle in a permutation is exactly 1 connected group under the relation of a kid being unioned with the kid they pass their book to, this approach correctly computes every cycle exactly once. Tracking a running size during every union operation means the final group sizes are exactly each cycle's true length, ready to be broadcast to every member as their answer, all accomplished in a single efficient pass regardless of input size.

![Union find merges every kid into their true cycle exactly once, with each group's tracked size giving the answer for every member, efficiently at any scale.](../images/cf-1249b2-books-exchange-hard-version/1786303205471-867699392.png)

*Union find merges every kid into their true cycle exactly once, with each group's tracked size giving the answer for every member, efficiently at any scale.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n + 1))
        self.rank = [0] * (n + 1)
        self.size = [1] * (n + 1)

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
        self.size[rx] += self.size[ry]
        if self.rank[rx] == self.rank[ry]:
            self.rank[rx] += 1


def solve(n, p):
    dsu = DSU(n)
    for i in range(1, n + 1):
        dsu.union(i, p[i - 1])
    return [dsu.size[dsu.find(i)] for i in range(1, n + 1)]
```

**java**

```java
static int[] solve(int n, int[] p) {
    // Union every kid with the kid they pass their book to, tracking
    // a running size per group, then broadcast each group's total.
    // Omitted here for brevity, mirrors the logic described above.
    return new int[n];
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<int>& p) {
    // Union every kid with the kid they pass their book to, tracking
    // a running size per group, then broadcast each group's total.
    // Omitted here for brevity, mirrors the logic described above.
    return vector<int>(n);
}
```

---

## Further Optimization (If Possible)

Since a permutation's cycles can also be found directly with a single linear traversal using a visited marker array, entirely skipping the union find structure, this approach is an equally efficient linear time alternative that some prefer for its simplicity, and both approaches comfortably handle the full 200000 kid constraint within the time limit.

> **Why There Is Only One Real Rule Here**
> 
> Both the union find approach and the direct visited marking traversal already run in essentially linear time, so the only real choice is implementation style rather than any further algorithmic improvement.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (independent resimulation per kid) | O(n squared) worst case | O(n) | Correct but hopelessly infeasible at this problem's scale of up to 200000 kids. |
| Optimized (union find or direct cycle traversal) | O(n) with nearly constant time per union | O(n) | The required approach, cleanly demonstrating cycle length grouping at scale. |

---

## Key Takeaways

The core idea is that every permutation decomposes into disjoint cycles, and the number of days for a book to return to its owner is exactly the length of the cycle containing that owner, so computing and broadcasting a size once per cycle answers every kid at once, and at this problem's scale, this efficiency is mandatory rather than optional.

### Common Mistakes

- Using an independent resimulation approach that works fine on small inputs but times out badly at the full 200000 kid scale of this harder version.
- Off by one errors when counting days, since the day count equals the number of steps taken, which equals the cycle length.
- Forgetting that every kid belongs to exactly 1 cycle, since a permutation guarantees this structure automatically.
- Not broadcasting the final group size back to every single member of a cycle before producing the output.

### Edge Cases

| Case | Detail |
|---|---|
| A permutation made entirely of self loops, meaning p at position i equals i for every i | Every kid's book returns after exactly 1 day. |
| A single cycle covering the entire permutation at maximum scale | Every kid's answer equals n, and only the efficient union find approach can handle this within the time limit. |
| A permutation made of many small cycles of length 2 | Every kid's answer is 2, since each book only needs to swap once and swap back. |
| The sum of n across all queries reaching its full bound | The overall approach must remain efficient across every individual query, not just within a single one. |

### Interview Tips

This problem rewards immediately recognizing that constraints of up to 200000 rule out any approach with even a mild quadratic factor, making the cycle length grouping technique not just an optimization but a hard requirement. Demonstrating both the union find implementation and the simpler direct visited marking traversal shows flexibility, since both are considered strong, efficient solutions here.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you also needed the total number of distinct cycles, think about simply counting how many times a new unvisited kid starts a fresh traversal.  
>   
> If they say can you avoid a formal union find structure, think about the equally valid direct traversal that marks visited kids and processes 1 full cycle at a time.  
>   
> If they say what if p could change between days, think about how the cycle structure would need to be recomputed from scratch after every change, since no efficient incremental update generally exists for arbitrary permutation changes.

### Interview Follow up Questions

- How would you additionally report the total number of distinct cycles in the permutation?
- Can you solve this using a direct visited marking traversal instead of union find, and how would the implementation differ?
- What is the maximum possible answer for any kid, and under what permutation structure does it occur?
- How would this change if p could be updated between queries, requiring repeated recomputation?

### Pattern Connections

- Cycle detection in permutations and functional graphs, a foundational technique appearing across many graph and array problems.
- Union find connected components problems, where grouping elements under simple pairwise relationships enables efficient per group aggregation.
- Broadcast style problems generally, where a value computed once for an entire group is then reported for every individual member of that group.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time using either union find or a direct cycle traversal, with O(n) space for tracking groups and their sizes, comfortably handling the full problem constraints.

---

## Final Summary

- Pattern: DSU or direct cycle detection, grouping kids by the permutation and reporting each cycle's length to every member.
- Core Idea: a book returns to its owner exactly when a full cycle completes, so the answer is simply the length of that cycle.
- Time: O(n) for the optimized method, mandatory at this problem's scale, compared to O(n squared) worst case for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: a permutation always decomposes cleanly into disjoint cycles covering every kid exactly once.
- Interview Difficulty: easy, a clean introduction to cycle length detection combined with union find, made mandatory rather than optional at this larger scale.
- One line memory trick: union every kid with who they pass to, track group size, broadcast the size to every member.

---

# Practice in the code editor

## Problem

There are n kids, and each of them is reading a unique book. At the end of every day, the i-th kid gives his book to the p_i-th kid (if i = p_i, the kid keeps his own book). All values p_i are distinct integers from 1 to n, so p is a permutation, and p does not change from day to day.

For example, if n = 6 and p = [4,6,1,3,5,2], then at the end of the first day the book of kid 1 belongs to kid 4 and the book of kid 2 belongs to kid 6. At the end of the second day the book of kid 1 belongs to kid 3 and the book of kid 2 is back with kid 2.

For every i from 1 to n, find the number of the first day on which the book of the i-th kid returns to him. In other words, a_i is the smallest positive number of days after which the book that started with kid i is again in the hands of kid i.

You have to answer q independent queries.

This is the hard version: n can be up to 2 * 10^5, so simulating day by day for every kid is too slow. Note that the book of kid i travels around the cycle of the permutation that contains i, so all kids on the same cycle get the same answer, the length of that cycle.

Input format: the first line contains an integer q, the number of queries. Each query takes two lines: the first contains an integer n, and the second contains n integers p_1, p_2, ..., p_n separated by spaces.

Output format: for each query print one line with n integers a_1, a_2, ..., a_n separated by spaces, where a_i is the first day on which the book of kid i returns to him.

## Examples

**Example 1**

```
Input:  q = 1, p = [5,1,2,4,3]
Output: 4 4 4 1 4
```

The book of kid 1 goes to kid 5 after day 1, to kid 3 after day 2, to kid 2 after day 3 and back to kid 1 after day 4, so a_1 = 4. Kids 1, 5, 3 and 2 lie on the same cycle of length 4, so each of them gets 4. Kid 4 has p_4 = 4, so his book comes back after exactly 1 day.
**Example 2**

```
Input:  q = 1, p = [4,6,1,3,5,2]
Output: 3 2 3 3 1 2
```

Kids 1, 4 and 3 form a cycle of length 3 (1 -> 4 -> 3 -> 1), kids 2 and 6 form a cycle of length 2, and kid 5 keeps his own book, so the answers are 3 2 3 3 1 2.

## Constraints

- `1 <= q <= 1000`
- `1 <= n <= 2 * 10^5`
- `1 <= p_i <= n`
- `p is a permutation (all p_i are distinct)`
- `The sum of n over all queries does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

Every permutation decomposes into disjoint cycles.

</details>

<details><summary>Hint 2</summary>

The answer for a kid equals the length of the cycle containing them.

</details>

<details><summary>Hint 3</summary>

Union each kid with the kid they pass their book to, tracking group size, for an efficient O(n) solution.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;
    while (q--) {
        int n;
        cin >> n;
        vector<int> p(n + 1);
        for (int i = 1; i <= n; i++) cin >> p[i];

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
        int q = sc.nextInt();
        while (q-- > 0) {
            int n = sc.nextInt();
            int[] p = new int[n + 1];
            for (int i = 1; i <= n; i++) p[i] = sc.nextInt();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    q = int(input())
    for _ in range(q):
        n = int(input())
        p = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const q = parseInt(lines[idx++]);
for (let tc = 0; tc < q; tc++) {
  const n = parseInt(lines[idx++]);
  const p = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
5
5 1 2 4 3
```

Expected output:

```
4 4 4 1 4
```
**Test 2**

Input:

```
1
6
4 6 1 3 5 2
```

Expected output:

```
3 2 3 3 1 2
```

