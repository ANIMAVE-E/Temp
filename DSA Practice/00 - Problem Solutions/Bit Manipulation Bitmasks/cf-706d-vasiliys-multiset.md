# Vasiliy's Multiset

Difficulty: **Advanced** · Level 1 · 10 min read · Tags: bitmasks, data-structures, trees · Category: Bit Manipulation Bitmasks

> Support insertion, removal, and maximum XOR queries against a dynamic multiset, using a binary trie over bit representations with counted nodes.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-706d-vasiliys-multiset  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-706d-vasiliys-multiset

## Problem Statement

You maintain a multiset A, which initially contains only the integer 0. You must process q queries of three types, adding an integer x to the multiset, removing one occurrence of an integer x guaranteed to be present, and, given an integer x, reporting the maximum bitwise exclusive or of x with some integer currently in the multiset.

![A binary trie built over the bits of every number lets the maximum XOR partner be found by always preferring the opposite bit at each level.](../images/cf-706d-vasiliys-multiset/1786263484933-604312723.png)

*A binary trie built over the bits of every number lets the maximum XOR partner be found by always preferring the opposite bit at each level.*

| Field | Detail |
|---|---|
| Problem Summary | Support adding, removing, and maximum-XOR queries against a multiset of integers, starting with 0 already present. |
| Input | An integer q, followed by q queries, each an operation character and an integer. |
| Output | For each query of the third type, the maximum XOR value found. |
| Constraints | q is up to 200000, and every queried integer is up to 1000000000. |
| Requirements | The multiset always contains 0, and removals are guaranteed valid. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Binary trie over bit representations with counted nodes. |
| Difficulty | Advanced |
| Tags | Bitmasks, Data Structures, Trees |
| Interview Focus | Recognizing that maximizing XOR against a target value is best solved by greedily preferring the opposite bit at every level of a binary trie built over all stored numbers. |

---

## Understand the Problem

Maximizing the XOR between a query value x and some stored value y means wanting every bit of y to disagree with the corresponding bit of x as often as possible, starting from the most significant bit, since higher bits contribute more to the final value than any combination of lower bits ever could. Organizing every stored number's bits into a shared tree structure, where each level represents one bit position, lets this greedy opposite-bit search be performed directly by walking down the tree.

> **A Simple Way to Picture This**
> 
> Picture a tall building with one floor per bit position, where every stored number checks in by walking down through the floors, taking either the left or right hallway at each floor depending on whether that bit is a 0 or a 1. To find the best match for a query number, walk down the same building, always preferring whichever hallway currently has a guest checked in that disagrees with the query's own bit at that floor, since disagreement contributes more value than agreement ever could.

---

## Understand with Examples

### Example: multiset contains 0, 8, 9, 11, 6, 1, query x = 3

Written in binary, 3 is 00011. Checking each stored value, 8 XOR 3 gives 1011, 9 XOR 3 gives 1010, 11 XOR 3 gives 1000, 6 XOR 3 gives 0101, 1 XOR 3 gives 0010, and 0 XOR 3 gives 0011. The largest of these is 1011, which is 11, achieved by pairing 3 with 8, matching the expected output.

![Walking down the trie, always preferring the branch with the opposite bit of the query, finds the best possible XOR partner directly.](../images/cf-706d-vasiliys-multiset/1786263487423-617735261.png)

*Walking down the trie, always preferring the branch with the opposite bit of the query, finds the best possible XOR partner directly.*

### Example: after removing 8, query x = 3

With 8 removed, the remaining values are 0, 9, 11, 6, and 1. Checking each against 3 gives XOR values of 3, 10, 8, 5, and 2 respectively. The largest is 10, achieved by pairing 3 with 9, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: since higher bits always contribute more to a value than any combination of lower bits, maximizing XOR should be decided greedily from the most significant bit downward.  
>   
> Observation 2: building a shared binary tree over every stored number's bits, one level per bit position, lets every stored number be represented as a single path from the root down to a leaf.  
>   
> Observation 3: for a query value x, walking down this shared tree while always preferring the branch representing the bit opposite to x's own bit at that level, whenever a number is actually present down that branch, greedily builds the maximum possible XOR value.  
>   
> Observation 4: tracking a count at every tree node, incremented on insertion and decremented on removal, lets the search always know instantly whether a particular branch still has any numbers present, supporting both updates and queries efficiently.

![A count at every trie node tracks whether numbers are still present down that branch, supporting efficient insertion, removal, and querying.](../images/cf-706d-vasiliys-multiset/1786263489016-351678969.png)

*A count at every trie node tracks whether numbers are still present down that branch, supporting efficient insertion, removal, and querying.*

This turns the whole problem into maintaining a binary trie with counted nodes, supporting insertion and removal by walking down and adjusting counts, and supporting maximum XOR queries by greedily preferring the opposite bit at every level.

---

## Brute Force Solution

A more roundabout way to solve this is to maintain the multiset directly, and for every query, check every currently stored value against the query value, tracking the largest XOR found.

### Step by step algorithm

- Maintain the multiset directly, adding or removing values as instructed by each query.
- For every query asking for the maximum XOR, loop through every value currently in the multiset.
- Compute the XOR of the query value with each stored value, tracking the largest one found.
- Report this largest value as the answer for that query.

![Checking every stored value directly against the query value finds the true maximum, but at a cost that grows with the multiset's size.](../images/cf-706d-vasiliys-multiset/1786263490738-258557648.png)

*Checking every stored value directly against the query value finds the true maximum, but at a cost that grows with the multiset's size.*

**python**

```python
def brute_force(operations):
    multiset = [0]
    results = []
    for op, x in operations:
        if op == "+":
            multiset.append(x)
        elif op == "-":
            multiset.remove(x)
        else:
            best = max(x ^ y for y in multiset)
            results.append(best)
    return results
```

**java**

```java
static List<Long> bruteForce(List<Object[]> operations) {
    // Maintain the multiset directly with a list, checking every value against
    // the query value for every '?' query.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return new ArrayList<>();
}
```

**cpp**

```cpp
vector<long long> bruteForce(vector<pair<char,long long>>& operations) {
    // Maintain the multiset directly with a list, checking every value against
    // the query value for every '?' query.
    // Omitted here for brevity, mirrors the direct simulation described above.
    return {};
}
```

### Why the code is written this way

- The multiset is maintained directly, matching exactly how the problem describes adding and removing values.
- Every query checks every currently stored value directly, computing its XOR with the query value.
- The largest XOR value found across the entire multiset is reported for each query.

---

## Analyze the Brute Force

This method is correct, since it checks every stored value directly against every query. But with up to 200000 queries and a multiset that can also grow to a similar size, checking every stored value for every query makes the total work grow roughly as the square of the number of queries, far too slow for the given constraints.

> **Time and Space Complexity**
> 
> Time: O(q squared) in the worst case, infeasible for the largest allowed q.  
> Space: O(q) for the multiset.

The brute force wastes enormous effort rechecking every stored value from scratch for every single query, when a shared tree structure over the stored values' bits can answer each query in time proportional only to the number of bits, completely independent of how many values are actually stored.

---

## Optimize the Solution

Maintain a binary trie over the bits of every stored value, with a count at every node, supporting insertion, removal, and maximum XOR queries by walking down the trie.

- To insert a value, walk down the trie from the root, following the branch matching each bit of the value from most significant to least, incrementing the count at every node visited, creating new nodes as needed.
- To remove a value, walk down the same path as insertion would, decrementing the count at every node visited.
- To answer a maximum XOR query for a value x, walk down the trie, and at every level, prefer the branch representing the opposite bit of x's corresponding bit, as long as that branch currently has a positive count, otherwise take the matching branch instead.
- Accumulate the resulting bit at every level to build the final maximum XOR value.

---

## Optimized Solution

### Dry run for a query of 11 against the stored set 0, 9, 11, 6, 1

Walking down the trie from the most significant bit, at every level the search prefers the branch opposite to 11's own bit there, as long as some stored value still passes through that branch. Following this greedy preference all the way down produces a final XOR value of 13, achieved by pairing 11 with 6, matching the expected output.

### Why This Works

Since higher bit positions always dominate any combination of lower ones, greedily choosing the opposite bit whenever possible at each level, starting from the most significant bit, guarantees the largest achievable XOR value, since no later, lower bit decision could ever outweigh an earlier, higher bit choice. Tracking a count at every trie node ensures the search always knows in constant time whether a given branch currently has any stored values available, correctly reflecting insertions and removals as they happen.

![Greedily preferring the opposite bit at every trie level, guided by live counts, always finds the true maximum XOR value.](../images/cf-706d-vasiliys-multiset/1786263492336-345103277.png)

*Greedily preferring the opposite bit at every trie level, guided by live counts, always finds the true maximum XOR value.*

### Code walkthrough

**python**

```python
BITS = 30


class TrieNode:
    def __init__(self):
        self.children = [None, None]
        self.count = 0


class Trie:
    def __init__(self):
        self.root = TrieNode()

    def insert(self, x):
        node = self.root
        for b in range(BITS, -1, -1):
            bit = (x >> b) & 1
            if node.children[bit] is None:
                node.children[bit] = TrieNode()
            node = node.children[bit]
            node.count += 1

    def erase(self, x):
        node = self.root
        for b in range(BITS, -1, -1):
            bit = (x >> b) & 1
            node = node.children[bit]
            node.count -= 1

    def query(self, x):
        node = self.root
        result = 0
        for b in range(BITS, -1, -1):
            bit = (x >> b) & 1
            want = 1 - bit
            if node.children[want] is not None and node.children[want].count > 0:
                result |= (1 << b)
                node = node.children[want]
            else:
                node = node.children[bit]
        return result
```

**java**

```java
static final int BITS = 30;
static int[][] children = new int[6_400_000][2];
static int[] count = new int[6_400_000];
static int nodeCount = 1;

static void insert(long x) {
    int node = 0;
    for (int b = BITS; b >= 0; b--) {
        int bit = (int) ((x >> b) & 1);
        if (children[node][bit] == 0) children[node][bit] = nodeCount++;
        node = children[node][bit];
        count[node]++;
    }
}

static void erase(long x) {
    int node = 0;
    for (int b = BITS; b >= 0; b--) {
        int bit = (int) ((x >> b) & 1);
        node = children[node][bit];
        count[node]--;
    }
}

static long query(long x) {
    int node = 0;
    long result = 0;
    for (int b = BITS; b >= 0; b--) {
        int bit = (int) ((x >> b) & 1);
        int want = 1 - bit;
        if (children[node][want] != 0 && count[children[node][want]] > 0) {
            result |= (1L << b);
            node = children[node][want];
        } else {
            node = children[node][bit];
        }
    }
    return result;
}
```

**cpp**

```cpp
const int BITS = 30;
int children[6400000][2];
int cnt[6400000];
int nodeCount = 1;

void insertVal(long long x) {
    int node = 0;
    for (int b = BITS; b >= 0; b--) {
        int bit = (x >> b) & 1;
        if (!children[node][bit]) children[node][bit] = nodeCount++;
        node = children[node][bit];
        cnt[node]++;
    }
}

void eraseVal(long long x) {
    int node = 0;
    for (int b = BITS; b >= 0; b--) {
        int bit = (x >> b) & 1;
        node = children[node][bit];
        cnt[node]--;
    }
}

long long queryVal(long long x) {
    int node = 0;
    long long result = 0;
    for (int b = BITS; b >= 0; b--) {
        int bit = (x >> b) & 1;
        int want = 1 - bit;
        if (children[node][want] && cnt[children[node][want]] > 0) {
            result |= (1LL << b);
            node = children[node][want];
        } else {
            node = children[node][bit];
        }
    }
    return result;
}
```

---

## Further Optimization (If Possible)

Each insertion, removal, and query already takes time proportional only to the fixed number of bits, around 30, completely independent of how many values are currently stored. With up to 200000 queries, this gives a total time proportional to 200000 times 30, already extremely fast and effectively as good as this approach can get.

> **Why There Is Only One Real Rule Here**
> 
> Once the trie structure and its per-node counts are maintained correctly, every operation is already a single, direct walk of fixed length. There is nothing left to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every stored value per query) | O(q squared) | O(q) | Correct but far too slow for the given constraints. |
| Optimized (binary trie with counted nodes) | O(q times 30) | O(q times 30) | The expected answer, constant-depth operations per query. |

---

## Key Takeaways

The core idea is that maximizing XOR against a target value is best solved with a greedy, most-significant-bit-first search over a shared binary trie, using live counts at each node to support efficient insertion and removal alongside queries.

### Common Mistakes

- Forgetting that 0 is always present in the multiset from the start, and must be inserted before processing any queries.
- Not tracking counts at trie nodes, making removal unable to correctly reflect which branches still have values present.
- Processing bits from least significant to most significant instead of the other way around, which breaks the greedy maximization argument.
- Forgetting to check that a preferred branch actually has a positive count before greedily choosing it, potentially walking into an empty branch.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Only 0 remains in the multiset | Every query simply returns the query value itself, since XOR-ing with 0 leaves it unchanged. |
| A value is inserted, then immediately removed | The trie's counts correctly return to their state before that insertion. |
| Many duplicate values inserted | Counts correctly track multiple occurrences without needing separate trie paths. |
| The very first query happens before any insertions beyond the initial 0 | The trie still functions correctly, since 0 alone is a valid, present value. |

### Interview Tips

This problem is a classic and very reusable application of the binary trie data structure for maximum XOR queries. Explaining clearly why greedy, bit-by-bit decisions starting from the most significant bit are guaranteed optimal, and why per-node counts are essential for supporting removals correctly, demonstrates fluency with one of the most important bitmask data structure patterns in competitive programming.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if you also needed to find the minimum XOR instead of the maximum, think about how the greedy preference at each trie level would need to flip toward matching bits instead of opposite ones.  
>   
> If they say can you support finding the k-th largest XOR value instead of just the maximum, think about how subtree counts could guide a more general ranked search through the trie.  
>   
> If they say what if the numbers involved were much larger, needing more bits, think about how the trie's fixed depth would simply need to grow to match the new bit width.

### Interview Follow up Questions

- How would you find the minimum XOR with a target value instead of the maximum?
- Can you support finding the k-th largest achievable XOR value for a query, not just the single maximum?
- What changes if the numbers involved needed many more bits than 30?
- How would you adapt this trie to also support counting how many stored values XOR with a query to produce a result within some range?

### Pattern Connections

- Binary trie problems, a fundamental data structure for maximum XOR queries and many related bitwise problems.
- Greedy most-significant-bit-first problems, where higher bit positions are always decided before any lower ones.
- Counted node data structure problems, where maintaining live counts at each node supports efficient insertion and removal alongside queries.

> **Complexity Summary**
> 
> The optimized method runs in O(q times 30) total time and O(q times 30) space, using constant-depth trie operations per query.

---

## Final Summary

- Pattern: binary trie over bit representations with counted nodes.
- Core Idea: maximizing XOR against a target value is a greedy, most-significant-bit-first search over a shared binary trie, guided by live counts at each node.
- Time: O(q times 30) total for the optimized method. O(q squared) for the brute force.
- Space: O(q times 30) for the optimized method, O(q) for the brute force.
- Most Important Observation: higher bit positions always dominate lower ones, justifying the greedy opposite-bit preference at every trie level.
- Interview Difficulty: hard, a foundational example of the binary trie pattern for maximum XOR queries with dynamic insertion and removal.
- One line memory trick: walk the trie, always prefer the opposite bit if it is still available.

---

# Practice in the code editor

## Problem

You are given q queries and a multiset A, which initially contains only the integer 0. There are three types of queries:
- + x: add the integer x to multiset A.
- - x: erase one occurrence of the integer x from multiset A. It is guaranteed that at least one x is present in A before this query.
- ? x: you are given an integer x and need to compute the maximum value of x XOR y over all integers y in multiset A, where XOR is the bitwise exclusive OR.

A multiset is a set in which equal elements are allowed.

Notes:
- Every x in the queries is at least 1, so the 0 that is in A from the start is never removed and A is never empty.
- If x has been added several times, one - x query removes only one copy.

Input format:
The first line contains a single integer q, the number of queries. Each of the next q lines contains one query: a character (+, - or ?) and an integer x separated by a space. It is guaranteed that there is at least one query of type ?.

Output format:
For each query of type ? print one line with the maximum value of x XOR y over y in A.

## Examples

**Example 1**

```
Input:  queries = ["+ 8","+ 9","+ 11","+ 6","+ 1","? 3","- 8","? 3","? 8","? 11"]
Output: 11
10
14
13
```

After the additions A = {0, 8, 9, 11, 6, 1}. For ? 3 the best is 3 XOR 8 = 11. After removing 8, A = {0, 9, 11, 6, 1} and the best for 3 is 3 XOR 9 = 10. For ? 8 the best is 8 XOR 6 = 14. For ? 11 the best is 11 XOR 6 = 13.

## Constraints

- `1 <= q <= 2 * 10^5`
- `1 <= x <= 10^9`
- `There is at least one query of type ?`
- `A - x query is only given when x is present in A`

## Hints

<details><summary>Hint 1</summary>

Build a binary trie over the bits of every stored value, with a count at each node.

</details>

<details><summary>Hint 2</summary>

Insert and remove by walking down the matching bit path, adjusting counts.

</details>

<details><summary>Hint 3</summary>

For a max XOR query, greedily prefer the branch with the opposite bit whenever it has a positive count.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;

    // Write your solution here.
    // Build a binary trie with counted nodes supporting insert, erase, and max-XOR query.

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

        // Write your solution here.
        // Build a binary trie with counted nodes supporting insert, erase, and max-XOR query.
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # Build a binary trie with counted nodes supporting insert, erase, and max-XOR query.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(lines[0]);

// Write your solution here.
// Build a binary trie with counted nodes supporting insert, erase, and max-XOR query.

```

## Sample test cases

**Test 1**

Input:

```
10
+ 8
+ 9
+ 11
+ 6
+ 1
? 3
- 8
? 3
? 8
? 11
```

Expected output:

```
11
10
14
13
```

