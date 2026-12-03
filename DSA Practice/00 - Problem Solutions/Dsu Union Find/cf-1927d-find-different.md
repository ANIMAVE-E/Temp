# Find the Different Ones!

Difficulty: **Beginner** · Level 1 · 8 min read · Tags: dsu, union-find, range-queries · Category: Dsu Union Find

> For every query range, find any 2 indices holding different values using union find as a jump pointer to precompute where each run of equal values ends, or report that the range holds only 1 repeated value.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1927d-find-different  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1927d-find-different

## Problem Statement

Given an array of n integers and q queries, each giving a range from l to r, find any 2 indices i and j within that range such that the values stored at those indices are different, or report that no such pair exists. Any valid pair of differing indices is an acceptable answer.

![For each query range, either a pair of differing values exists somewhere inside it, or the entire range is made up of 1 single repeated value.](../images/cf-1927d-find-different/1786302020559-65028130.png)

*For each query range, either a pair of differing values exists somewhere inside it, or the entire range is made up of 1 single repeated value.*

| Field | Detail |
|---|---|
| Problem Summary | For every query range, find any 2 indices holding different values, or report that the entire range holds only 1 repeated value. |
| Input | An array of n integers, followed by q range queries. |
| Output | For each query, a valid pair of differing indices within the range, or negative 1 negative 1 if none exists. |
| Constraints | n and q each up to 200000, with array values up to 1000000. |
| Requirements | Any correct pair of differing indices is accepted, not just 1 specific pair. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | DSU used as a jump pointer, grouping consecutive equal valued positions together so each position can instantly skip to the end of its own run of equal values. |
| Difficulty | Beginner |
| Tags | DSU, Union-Find, Range Queries |
| Interview Focus | Recognizing that a differing pair exists in a range exactly when the range is not made up of 1 single run of equal values, and that union find can precompute where each run ends in a single efficient pass. |

---

## Understand the Problem

A query range contains 2 differing values exactly when it is not entirely made up of 1 single repeated value. If the maximal run of equal values starting at position l extends all the way to or past position r, then the whole range from l to r is constant, and no differing pair exists. Otherwise, the run starting at l ends at some position before r, and the very next position after that run always holds a different value, giving an immediate, valid answer pair using just the start of the range and that first differing position.

> **A Simple Way to Picture This**
> 
> Picture a row of colored tiles where some consecutive tiles share the exact same color. Starting from any tile and asking whether a different colored tile exists before some marker is the same as asking whether that starting tile's own solid colored block ends before the marker.

---

## Understand with Examples

### Example: a = [1, 1, 2, 1, 1], query range 1 to 5

The run of equal values starting at position 1 covers positions 1 and 2, both holding value 1, ending at position 2 since position 3 holds a different value, 2. Since the query range extends to position 5, well past this run's end at position 2, the immediate next position after the run, position 3, holds a different value and gives a valid answer pair of positions 1 and 3.

![The run starting at the query's left boundary ends before the query's right boundary, so the very next differing position gives a valid answer.](../images/cf-1927d-find-different/1786302023188-505054614.png)

*The run starting at the query's left boundary ends before the query's right boundary, so the very next differing position gives a valid answer.*

### Example: a = [1, 1, 2, 1, 1], query range 1 to 2

The run of equal values starting at position 1 covers positions 1 and 2 exactly, both holding value 1, ending precisely at position 2. Since the query range also ends at position 2, entirely within this same run, every value in the range is identical, so no differing pair exists, giving an answer of negative 1 and negative 1.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: a query range fails to contain any differing pair exactly when every value inside it is identical, meaning the range sits entirely within 1 maximal run of equal consecutive values.  
>   
> Observation 2: if the run starting at the query's left boundary ends before the query's right boundary, then the position immediately after that run always holds a different value and always lies within the query range.  
>   
> Observation 3: precomputing, for every position, the exact end of its own run of equal values, allows every single query to be answered in constant time afterward.  
>   
> Observation 4: this run end can be computed efficiently in 1 backward pass using a union find structure, where equal adjacent positions are merged together, letting each position instantly jump to the end of its run.

![Precomputing each position's run end using union find turns every single query into an instant constant time lookup.](../images/cf-1927d-find-different/1786302025701-539868493.png)

*Precomputing each position's run end using union find turns every single query into an instant constant time lookup.*

This turns the whole problem into a 1 pass union find precomputation of run ends, followed by a constant time check for every query.

---

## Brute Force Solution

A more roundabout way to solve this is to, for every single query, directly scan through the entire range comparing every pair of positions until a differing pair is found or the range is confirmed constant.

### Step by step algorithm

- For every query with boundaries l and r, scan through every position from l to r.
- Compare each scanned value against the very first value in the range, at position l.
- As soon as a differing value is found, report the pair consisting of position l and that differing position.
- If the entire range is scanned without finding any differing value, report that no such pair exists.

![Rescanning the entire range from scratch for every single query repeats a large amount of comparison work.](../images/cf-1927d-find-different/1786302028710-335519726.png)

*Rescanning the entire range from scratch for every single query repeats a large amount of comparison work.*

**python**

```python
def brute_force(n, a, queries):
    results = []
    for l, r in queries:
        found = None
        for k in range(l, r + 1):
            if a[k] != a[l]:
                found = (l, k)
                break
        results.append(found if found else (-1, -1))
    return results
```

**java**

```java
static int[][] bruteForce(int n, int[] a, int[][] queries) {
    // Rescan the entire range from scratch for every single query.
    // Omitted here for brevity, mirrors the direct scan above.
    return new int[queries.length][2];
}
```

**cpp**

```cpp
vector<pair<int,int>> bruteForce(int n, vector<int>& a, vector<pair<int,int>>& queries) {
    // Rescan the entire range from scratch for every single query.
    // Omitted here for brevity, mirrors the direct scan above.
    return {};
}
```

### Why the code is written this way

- Every query independently scans its own range starting from the left boundary.
- Only the first value in the range needs to be compared against, since any difference from it is sufficient.
- Reporting stops as soon as the first differing position is found, or after the full range is confirmed constant.

---

## Analyze the Brute Force

This method is correct but slow, since every query can require scanning up to the full length of its range, giving a worst case cost proportional to n for each individual query, and with up to 200000 queries each potentially spanning up to 200000 positions, the total work can become far too large to finish in time.

> **Time and Space Complexity**
> 
> Time: O(n) per query in the worst case, giving O(n times q) overall.  
> Space: O(1) additional space beyond the input and output.

The repeated rescanning is the clear bottleneck, since the exact same run boundaries are effectively recomputed over and over across different queries, when they could instead be computed once for the entire array up front.

---

## Optimize the Solution

Use a union find structure to precompute, for every position, the exact end of its own maximal run of equal consecutive values, then answer every query in constant time using this precomputed information.

- Initialize a union find structure with 1 node per array position.
- Scan the array from right to left, and whenever 2 adjacent positions hold equal values, union the earlier position into the later one's group.
- After this single pass, following the union find structure from any position instantly gives the last position of its own maximal equal run.
- For every query, compare the query's right boundary against the run end of the left boundary to instantly determine the answer.

---

## Optimized Solution

### Dry run for a = [1, 1, 2, 1, 1]

Scanning from right to left, position 4 and position 5 both hold value 1, so position 4 unions into position 5's group, and following this group from position 4 gives a run end of 5. Position 3 holds value 2, different from position 4, so no union happens there, and position 3 remains its own run end. Position 1 and position 2 both hold value 1, so position 1 unions into position 2's group, giving position 1 a run end of 2. For the query 1 to 5, since the run end of position 1 is 2, which is less than 5, the answer is the pair 1 and 3. For the query 1 to 2, since the run end of position 1 is exactly 2, matching the query's right boundary, the range is entirely constant, giving an answer of negative 1 and negative 1.

### Why This Works

Since union find correctly and efficiently merges every position into the same group as every other position sharing its maximal run of equal values, following the structure from any position always correctly lands on the true last position of that run. Comparing this run end against a query's right boundary exactly captures whether the entire range is constant, and whenever it is not, the position immediately following the run always provides a guaranteed valid, differing pair together with the range's left boundary.

![Union find correctly computes every run end in a single backward pass, turning every subsequent query into an instant constant time check.](../images/cf-1927d-find-different/1786302031033-365061367.png)

*Union find correctly computes every run end in a single backward pass, turning every subsequent query into an instant constant time check.*

### Code walkthrough

**python**

```python
class DSU:
    def __init__(self, n):
        self.parent = list(range(n + 2))

    def find(self, x):
        while self.parent[x] != x:
            self.parent[x] = self.parent[self.parent[x]]
            x = self.parent[x]
        return x

    def union_forward(self, x, y):
        self.parent[x] = self.find(y)


def solve(n, a, queries):
    dsu = DSU(n)
    for i in range(n - 1, 0, -1):
        if a[i] == a[i + 1]:
            dsu.union_forward(i, i + 1)

    results = []
    for l, r in queries:
        run_end = dsu.find(l)
        if r > run_end:
            results.append((l, run_end + 1))
        else:
            results.append((-1, -1))
    return results
```

**java**

```java
static int[][] solve(int n, int[] a, int[][] queries) {
    // Union equal adjacent positions from right to left, giving each
    // position an instant jump pointer to its run's end, then answer
    // every query in constant time.
    // Omitted here for brevity, mirrors the logic described above.
    return new int[queries.length][2];
}
```

**cpp**

```cpp
vector<pair<int,int>> solve(int n, vector<int>& a, vector<pair<int,int>>& queries) {
    // Union equal adjacent positions from right to left, giving each
    // position an instant jump pointer to its run's end, then answer
    // every query in constant time.
    // Omitted here for brevity, mirrors the logic described above.
    return {};
}
```

---

## Further Optimization (If Possible)

Since union find with path compression runs in nearly constant time per operation, and every query only ever performs 1 lookup afterward, this approach already runs in essentially linear time relative to the combined size of the array and the queries, matching the theoretical lower bound since every array position and every query must be examined at least once.

> **Why There Is Only One Real Rule Here**
> 
> Once every position's run end is correctly known, comparing it against a query's right boundary is already the simplest possible way to answer that query.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (rescan the range for every query) | O(n times q) worst case | O(1) extra | Correct but far too slow for large inputs with many wide queries. |
| Optimized (union find precomputed run ends) | O(n plus q) with nearly constant time per operation | O(n) | The expected answer, cleanly demonstrating union find as a jump pointer technique. |

---

## Key Takeaways

The core idea is that a range contains a differing pair exactly when it is not entirely 1 single run of equal values, and precomputing each position's run end using union find turns every query into an instant constant time lookup.

### Common Mistakes

- Comparing the query's right boundary using the wrong inequality, mixing up whether the range is constant or not.
- Forgetting that union find here is being used purely as a jump pointer technique, not for counting or grouping in the usual sense.
- Rescanning ranges directly instead of precomputing run ends once for the whole array up front.
- Not handling the case where a position's own run end already extends past every possible query right boundary correctly.

### Edge Cases

| Case | Detail |
|---|---|
| An array where every value is identical | Every query always returns negative 1 and negative 1, since no differing pair can ever exist. |
| An array where every value is distinct | Every query immediately finds a differing pair right at its left boundary and the position next to it. |
| A query range of length 2 | The answer depends entirely on whether those exact 2 adjacent values happen to differ. |
| A very long run of equal values in the middle of an otherwise varied array | Queries entirely inside that run correctly return negative 1 and negative 1, while queries extending past it correctly find a pair. |

### Interview Tips

This problem rewards recognizing that union find is not limited to typical grouping or connectivity problems, and can also serve as an efficient jump pointer structure for skipping over runs of identical values. Clearly explaining why comparing a query's right boundary against a precomputed run end is sufficient, without needing to actually locate the differing values through additional scanning, shows a strong grasp of the underlying technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you needed to find the count of distinct values in a range instead of just any 2 differing ones, think about how a very different structure, such as a persistent segment tree or offline processing, would be needed instead.  
>   
> If they say can you solve this without union find, think about directly precomputing run ends using a simple linear scan with a plain array instead.  
>   
> If they say what if the array could be updated between queries, think about how the precomputed run ends would need to be recalculated, since union find structures are not naturally designed to support undoing merges efficiently.

### Interview Follow up Questions

- Can you precompute the run ends using a simple linear scan instead of a formal union find structure?
- How would this approach change if you needed the count of distinct values in a range instead of just any 2 differing indices?
- What if the array could be updated between queries, how would you efficiently maintain the run end information?
- How would you find the total number of maximal equal value runs in the entire array using this same technique?

### Pattern Connections

- Union find used as a jump pointer or skip pointer, a technique that also appears in problems about finding the next available slot efficiently.
- Run length style array processing, where consecutive equal elements are grouped together for faster range queries.
- Offline range query problems generally, where precomputing useful information once allows every query afterward to be answered quickly.

> **Complexity Summary**
> 
> The optimized method runs in O(n plus q) time with nearly constant time per operation, using O(n) space for the union find structure.

---

## Final Summary

- Pattern: DSU used as a jump pointer, grouping equal consecutive positions to instantly find each run's end.
- Core Idea: a range fails to contain a differing pair exactly when it lies entirely within 1 maximal run of equal values.
- Time: O(n plus q) for the optimized method, compared to O(n times q) worst case for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: comparing a query's right boundary against its left boundary's precomputed run end answers the entire query instantly.
- Interview Difficulty: easy, a clean introduction to using union find as a jump pointer rather than for grouping alone.
- One line memory trick: union equal neighbors into a forward pointing run end, then compare it against every query's right boundary.

---

# Practice in the code editor

## Problem

You are given an array a of n integers and q queries.

Each query is described by two integers l and r. For each query, find two indices i and j such that:
- l <= i <= r;
- l <= j <= r;
- a_i != a_j.
If no such pair exists, that is, if all elements a_l, a_(l+1), ..., a_r are equal, report -1 -1.

On Codeforces any valid pair is accepted. The tests on this site expect one fixed pair: take i = l, and let j be the smallest index greater than l with a_j != a_l. If this j exists and j <= r, print l and j. Otherwise all elements in the range are equal to a_l, so print -1 -1.

Input format: The first line contains an integer t, the number of test cases. Each test case starts with a line containing n, the length of the array, followed by a line with n integers a_1, a_2, ..., a_n. The next line contains q, the number of queries, and each of the next q lines contains two integers l and r (1 based indices).

Output format: For each query print one line with two integers: the pair l j described above, or -1 -1 if no such pair exists.

## Examples

**Example 1**

```
Input:  t = 1
n = 5, a = [1, 1, 2, 1, 1]
queries = [[1, 5], [1, 2], [1, 3]]
Output: 1 3
-1 -1
1 3
```

Query (1, 5): a_1 = 1, a_2 = 1 is equal, a_3 = 2 differs, so the answer is 1 3.
Query (1, 2): both elements are 1, so the answer is -1 -1.
Query (1, 3): again the first index after 1 with a different value is 3, and 3 <= 3, so the answer is 1 3.
**Example 2**

```
Input:  t = 1
n = 6, a = [30, 20, 20, 10, 10, 20]
queries = [[1, 2], [2, 3], [2, 4], [2, 6], [3, 5]]
Output: 1 2
-1 -1
2 4
2 4
3 4
```

Query (1, 2): a_2 = 20 differs from a_1 = 30, answer 1 2. Query (2, 3): both are 20, answer -1 -1. Queries (2, 4) and (2, 6): the first index after 2 with a value different from 20 is 4, answer 2 4. Query (3, 5): a_4 = 10 differs from a_3 = 20, answer 3 4.

## Constraints

- `1 <= t <= 10^4`
- `2 <= n <= 2 * 10^5`
- `1 <= a_i <= 10^6`
- `1 <= q <= 2 * 10^5`
- `1 <= l < r <= n`
- `The sum of n over all test cases does not exceed 2 * 10^5`
- `The sum of q over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

A range has no differing pair exactly when it is one single run of equal values.

</details>

<details><summary>Hint 2</summary>

Precompute each position's run end using union find, scanning right to left.

</details>

<details><summary>Hint 3</summary>

Compare the query's right boundary against the run end of its left boundary.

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
        vector<int> a(n + 1);
        for (int i = 1; i <= n; i++) cin >> a[i];
        int q;
        cin >> q;
        vector<pair<int,int>> queries(q);
        for (auto &qq : queries) cin >> qq.first >> qq.second;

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
            int[] a = new int[n + 1];
            for (int i = 1; i <= n; i++) a[i] = sc.nextInt();
            int q = sc.nextInt();
            int[][] queries = new int[q][2];
            for (int i = 0; i < q; i++) { queries[i][0] = sc.nextInt(); queries[i][1] = sc.nextInt(); }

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
        a = [0] + list(map(int, input().split()))
        q = int(input())
        queries = [tuple(map(int, input().split())) for _ in range(q)]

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
  const a = [0, ...lines[idx++].split(' ').map(Number)];
  const q = parseInt(lines[idx++]);
  const queries = [];
  for (let i = 0; i < q; i++) queries.push(lines[idx++].split(' ').map(Number));

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
1
5
1 1 2 1 1
3
1 5
1 2
1 3
```

Expected output:

```
1 3
-1 -1
1 3
```
**Test 2**

Input:

```
1
6
30 20 20 10 10 20
5
1 2
2 3
2 4
2 6
3 5
```

Expected output:

```
1 2
-1 -1
2 4
2 4
3 4
```

