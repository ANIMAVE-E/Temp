# Queries on a Permutation With Key

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: fenwick-tree, array, simulation · Category: Fenwick Tree Binary Indexed Tree

> Brute force to optimized: directly simulating a permutation with find-and-move-to-front operations, and how a Fenwick tree would generalize this for larger constraints.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/queries-on-a-permutation-with-key  
Code editor: https://algorithmxlr8.io/solve-dsa/queries-on-a-permutation-with-key

## 1. Problem Statement

**Problem Summary:** Given a permutation P of the m integers from 1 to m, and an array queries, process each query by finding the current index (0-based) of the value queries[i] inside P, recording that index, and then moving that value to the front of P. Return the array of recorded indices.

![](../images/queries-on-a-permutation-with-key/1785415028461-719898039.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | queries (array of values to look up), m (permutation size) |
| Output | An array where result[i] is the index of queries[i] in P just before it is moved to the front |
| Goal | Process every query, tracking positions as the permutation is repeatedly reordered |
| Constraints | 1 <= m <= 10^3, 1 <= queries.length <= m |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Repeated "find index, then move to front" operations | Simulate directly with an array, tracking position changes each time |
| Small constraints (m up to 1000) | A direct O(m) per query simulation is well within limits |

---

## 3. Understand the Problem

Maintain a permutation as an ordered list. For each query value, find where it currently sits, note that position, then move it to the very front, shifting everything before it one step to the right.

> **Analogy: A Most-Recently-Used Deck of Cards**
> 
> Picture a deck of cards numbered 1 to m in some order. Each query names a card. You find its current position in the deck, remember that, then pull it out and place it face-up on top of the deck.

![](../images/queries-on-a-permutation-with-key/1785415030249-140580818.png)

*For each query, find the index, record it, then move the value to the front*

---

## 4. Understand with Examples

### Example: queries = [3, 1, 2, 1], m = 5

Starting permutation is [1,2,3,4,5]. Result: [2, 1, 2, 1].

| Step | Query | Index found | Permutation after move |
|---|---|---|---|
| 1 | 3 | 2 | [3,1,2,4,5] |
| 2 | 1 | 1 | [1,3,2,4,5] |
| 3 | 2 | 2 | [2,1,3,4,5] |
| 4 | 1 | 1 | [1,2,3,4,5] |

---

## 5. How Should We Think?

Before reaching for any advanced structure, notice the constraints are small (m up to 1000), so directly simulating the permutation with an array supports both operations comfortably within time limits.

> 💡 **Building the Intuition**
> 
> Observation 1: The value in P needs to be found by its VALUE, not its index, so a linear scan (or a position-tracking map) is required for each query.  
>   
> Observation 2: After finding it, removing it from its current spot and inserting it at index 0 shifts every element before it one position to the right.  
>   
> Observation 3: With m and queries.length both bounded by 1000, doing this shift directly with an array (or a JavaScript splice/unshift pair) costs at most O(m) per query, O(m times queries.length) total, which is fast enough.  
>   
> Observation 4: A more advanced Fenwick-tree-based approach exists for much larger m, using a doubling index space to represent "insert at a position more to the left than anything seen so far" in O(log m) per operation, but it is not required here given the constraints.

This leads to directly maintaining the permutation as an array, searching for each query value's index, recording it, and moving it to the front.

---

## 6. Brute Force Solution

Maintain P as an array. For each query, scan for the value's index, record it, then remove and reinsert it at the front.

### Step by step algorithm

- Initialize P as [1, 2, ..., m].
- For each query value q, linearly scan P to find its index.
- Append that index to the answer list.
- Remove q from its position and insert it at index 0.

**python**

```python
def process_queries(queries, m):
    P = list(range(1, m + 1))
    result = []
    for q in queries:
        idx = P.index(q)              # linear search for the value
        result.append(idx)
        P.pop(idx)
        P.insert(0, q)                 # move to front
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static int[] processQueries(int[] queries, int m) {
        List<Integer> P = new ArrayList<>();
        for (int i = 1; i <= m; i++) P.add(i);
        int[] result = new int[queries.length];
        for (int i = 0; i < queries.length; i++) {
            int idx = P.indexOf(queries[i]);   // linear search for the value
            result[i] = idx;
            P.remove(idx);
            P.add(0, queries[i]);              // move to front
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> processQueries(vector<int>& queries, int m) {
    vector<int> P(m);
    for (int i = 0; i < m; i++) P[i] = i + 1;
    vector<int> result;
    for (int q : queries) {
        int idx = find(P.begin(), P.end(), q) - P.begin();   // linear search
        result.push_back(idx);
        P.erase(P.begin() + idx);
        P.insert(P.begin(), q);                                // move to front
    }
    return result;
}
```

### Why the code is written this way

- A plain array directly models the permutation, with each query handled by search + remove + insert-at-front.
- No auxiliary index structure is required since the constraints permit an O(m) scan per query.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(m times queries.length), each query costs O(m) for the scan plus O(m) for the shift.  
> **Space:** O(m) for the permutation array.

**Limitation:** this is already efficient enough given m, queries.length both at most 1000 (at most one million operations), so this direct simulation is the accepted, expected solution for this problem's constraints.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Given the constraints, direct array simulation is already the intended solution, so "optimizing" here means writing the simulation as tightly and clearly as possible rather than switching data structures.  
>   
> For much larger m (say, up to 10^5 with many queries), a Fenwick tree over a virtual index space that starts at m and doubles leftward whenever a "move to front" needs a position further left than anything used so far, combined with a hashmap tracking each value's current virtual position, achieves O(log m) per operation.  
>   
> Since this problem's constraints are small, the array-based simulation is presented as the primary, expected solution, with the Fenwick-tree idea noted as the technique that generalizes if constraints were larger (which is exactly why this problem is filed under the Fenwick Tree pattern group, even though direct simulation suffices here).

For these constraints, the array-based simulation IS the optimized, expected solution; the note above explains how the same idea would scale using a Fenwick tree if m and queries.length were much larger.

---

## 9. Optimized Solution

### Fenwick-tree-based idea for larger constraints (conceptual)

![](../images/queries-on-a-permutation-with-key/1785415033239-591890077.png)

*A Fenwick tree over a large virtual index space supports fast position queries and front-insertions*

- Assign each of the m values a virtual position m, m+1, ..., 2m initially (using the back half of a doubled index space).
- Mark each initial position as occupied in a Fenwick tree (a 1 at every occupied virtual index).
- To find a value's current index among ACTIVE elements: use the Fenwick tree's prefix sum up to (but excluding) its virtual position, minus 1 (values that have been moved to the front and since removed no longer count).
- To move a value to the front: assign it a new virtual position one less than the smallest virtual position used so far, mark it occupied, and unmark its old virtual position.

This mirrors the well-known "assign decreasing virtual timestamps for move-to-front operations, use a Fenwick tree for rank queries" technique, but for this problem's given constraints, the straightforward array simulation below is what is actually submitted.

**python**

```python
def process_queries(queries, m):
    P = list(range(1, m + 1))
    result = []
    for q in queries:
        idx = P.index(q)
        result.append(idx)
        P.pop(idx)
        P.insert(0, q)
    return result
```

**java**

```java
import java.util.*;

public class Main {
    static int[] processQueries(int[] queries, int m) {
        List<Integer> P = new ArrayList<>();
        for (int i = 1; i <= m; i++) P.add(i);
        int[] result = new int[queries.length];
        for (int i = 0; i < queries.length; i++) {
            int idx = P.indexOf(queries[i]);
            result[i] = idx;
            P.remove(idx);
            P.add(0, queries[i]);
        }
        return result;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> processQueries(vector<int>& queries, int m) {
    vector<int> P(m);
    for (int i = 0; i < m; i++) P[i] = i + 1;
    vector<int> result;
    for (int q : queries) {
        int idx = find(P.begin(), P.end(), q) - P.begin();
        result.push_back(idx);
        P.erase(P.begin() + idx);
        P.insert(P.begin(), q);
    }
    return result;
}
```

### Why This Works

The permutation is small enough (at most 1000 elements) that maintaining it directly as an array, with a linear scan to locate each query value and a shift to move it to the front, correctly and efficiently reproduces the exact semantics described in the problem: find the current index, then reorder.

> **Time and Space Complexity**
> 
> **Time:** O(m times queries.length) for the direct simulation, comfortably within limits for m, queries.length up to 1000.  
> **Space:** O(m) for the permutation array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Array simulation (search + move-to-front) | O(m times queries.length) | O(m) | The expected, accepted solution for these constraints. |
| Fenwick tree over a doubling virtual index space | O((m + queries.length) log m) | O(m + queries.length) | Only needed if constraints were much larger; good to mention as a scaling technique. |

---

## 11. Key Takeaways

Queries on a Permutation With Key is a reminder that recognizing when constraints already permit a direct simulation is itself part of the pattern-matching skill, even inside a Fenwick Tree problem set.

### Common Mistakes

- Forgetting that indices are 0-based when recording the found position.
- Moving the value to the front AFTER recording the index, not before (order matters).

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A query for the value already at the front | Its recorded index is 0, and the permutation is otherwise unchanged. |
| Repeated queries for the same value in a row | After the first move, later queries for it in a row all record index 0. |

### Interview Tips

Explicitly stating "given m up to 1000, an O(m) per-query simulation is acceptable, but here is how a Fenwick tree would generalize this for larger inputs" shows both practical judgement and depth.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"what if m were 10^5 instead of 10^3"**, think: assign decreasing virtual positions for move-to-front, and use a Fenwick tree for rank/prefix-sum queries.

### Interview Follow-up Questions

- How would you support this efficiently if m were up to 10^5 with 10^5 queries?
- How would you support arbitrary move-to-position (not just move-to-front) efficiently?

### Pattern Connections

- LFU/LRU cache style "move to front on access" logic.
- Any problem needing fast rank-of-value queries under insertions/deletions, solved with a Fenwick tree over a virtual coordinate space.

> **Complexity Summary**
> 
> The direct array simulation runs in O(m times queries.length) time and O(m) space, which is optimal given the constraints of this specific problem.

---

## 12. Final Summary

- **Pattern:** maintain a permutation directly as an array; for each query, find-index-then-move-to-front.
- **Core Idea:** a linear scan plus array shift correctly and efficiently reproduces the required behavior given the small constraints.
- **Time:** O(m times queries.length).
- **Space:** O(m).
- **Most Important Observation:** recognizing that constraints already permit direct simulation is itself a valid, expected answer.
- **Interview Difficulty:** straightforward once the "search + move to front" operation is understood; the Fenwick-tree generalization adds depth.
- **One line memory trick:** find its spot, note it, then send it to the front.

---

# Practice in the code editor

## Problem

Given the array queries of positive integers between 1 and m, you have to process all queries[i] (from i = 0 to i = queries.length - 1) according to the following rules:

- In the beginning, you have the permutation P = [1, 2, 3, ..., m].
- For the current i, find the position of queries[i] in the permutation P (indexing from 0) and then move this element to the beginning of the permutation P. Notice that the position of queries[i] in P is the result for queries[i].

Return an array containing the result for the given queries.

Positions are always measured in the current P, after all the earlier moves have been applied. Moving an element shifts every element that was in front of it one place to the right. If queries[i] is already at the front of P, its result is 0 and P does not change. The same value can be queried several times.

Input format: the first line contains two integers: q, the number of queries, and m. The second line contains the q integers of queries separated by spaces.

Output format: print the q results on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  queries = [3,1,2,1], m = 5
Output: [2,1,2,1]
```

P starts as [1,2,3,4,5]. 3 is at position 2, so the first result is 2 and P becomes [3,1,2,4,5]. 1 is at position 1, result 1, P becomes [1,3,2,4,5]. 2 is at position 2, result 2, P becomes [2,1,3,4,5]. 1 is at position 1, result 1, P becomes [1,2,3,4,5]. The answer is [2,1,2,1].
**Example 2**

```
Input:  queries = [4,1,2,2], m = 4
Output: [3,1,2,0]
```

P starts as [1,2,3,4]. 4 is at position 3, P becomes [4,1,2,3]. 1 is at position 1, P becomes [1,4,2,3]. 2 is at position 2, P becomes [2,1,4,3]. 2 is now at the front, position 0, and P stays the same.

## Constraints

- `1 <= m <= 10^3`
- `1 <= queries.length <= m`
- `1 <= queries[i] <= m`

## Hints

<details><summary>Hint 1</summary>

Maintain P directly as an array of size m.

</details>

<details><summary>Hint 2</summary>

For each query, scan for the value's index, record it.

</details>

<details><summary>Hint 3</summary>

Remove the value from its position and insert it at index 0.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q, m;
    cin >> q >> m;
    vector<int> queries(q);
    for (int i = 0; i < q; i++) cin >> queries[i];

    // Write your solution here.
    // Print the result array, space-separated.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int q = sc.nextInt(), m = sc.nextInt();
        int[] queries = new int[q];
        for (int i = 0; i < q; i++) queries[i] = sc.nextInt();

        // Write your solution here.
        // Print the result array, space-separated.
    }
}

```

**python**

```python
def main():
    q, m = map(int, input().split())
    queries = list(map(int, input().split()))

    # Write your solution here.
    # Print the result array, space-separated.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [q, m] = data[0].split(' ').map(Number);
const queries = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the result array, space-separated.

```

## Sample test cases

**Test 1**

Input:

```
4 5
3 1 2 1
```

Expected output:

```
2 1 2 1
```

