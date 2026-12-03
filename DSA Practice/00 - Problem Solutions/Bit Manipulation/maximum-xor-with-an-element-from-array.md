# Maximum XOR With an Element From Array

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: bit-manipulation, tries, sorting · Category: Bit Manipulation

> Brute force to optimized: rescanning per query versus offline queries sorted by limit with an incrementally built trie.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-xor-with-an-element-from-array  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-xor-with-an-element-from-array

## 1. Problem Statement

Given an array **nums** and a list of queries, where each query is a pair (xi, mi), find for each query the maximum XOR of xi with any element of nums that is less than or equal to mi. If no element of nums is less than or equal to mi, the answer for that query is -1.

![](../images/maximum-xor-with-an-element-from-array/1784884618003-76476195.png)

*Sort queries by their limit and grow one shared trie, instead of rescanning nums per query*

| Aspect | Detail |
|---|---|
| Input | nums, an integer array, and queries, a list of [xi, mi] pairs |
| Output | For each query, the maximum XOR of xi with any element of nums at most mi, or -1 if none qualify |
| Goal | Answer all queries efficiently by reusing work across them, not by rescanning nums per query |
| Constraints | 1 <= nums.length, queries.length <= 100000, 0 <= nums[i], xi, mi <= 1000000000 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Many independent queries, each needing "best XOR partner under a limit" | Offline queries: since all queries are known upfront, reorder them to share work |
| A limit (at most mi) restricting which elements are eligible per query | Sort candidates and queries by the limit, using a forward-only pointer so nothing is ever un-inserted |
| Best XOR partner among currently eligible elements | A binary trie built incrementally, walked greedily per query, the same core idea as Maximum XOR of Two Numbers |

---

## 3. Understand the Problem

Given an array **nums** and a list of queries, where each query is a pair (xi, mi), find for each query the maximum XOR of xi with any element of nums that is less than or equal to mi. If no element of nums is less than or equal to mi, the answer for that query is -1.

> **Analogy: Best Match Within a Budget, Across Many Shopping Trips**
> 
> Like making many separate shopping trips, each with its own spending limit, and each time searching among only the items priced within that trip's limit for the one item that best complements a given target combination.

![](../images/maximum-xor-with-an-element-from-array/1784727876226-865906307.png)

*For each query, find the best XOR partner among only the elements at or below that query's limit*

---

## 4. Understand with Examples

### Example: nums = [0, 1, 2, 3, 4], queries = [[3, 1], [1, 3], [5, 6]]

| Query (xi, mi) | Allowed elements (at most mi) | Best XOR | Why |
|---|---|---|---|
| (3, 1) | 0, 1 | 3 XOR 0 = 3 is the best among these | 3 XOR 0 = 3 beats 3 XOR 1 = 2, since 0 disagrees with 3 in more bit positions than 1 does |
| (1, 3) | 0, 1, 2, 3 | 1 XOR 2 = 3 is the best among these | 1 (binary 01) and 2 (binary 10) disagree in both bits, producing the largest possible 2-bit XOR |
| (5, 6) | 0, 1, 2, 3, 4 | 5 XOR 2 = 7 is the best among these | 5 (binary 101) and 2 (binary 010) disagree in every bit position, producing the maximum possible XOR for these values |

### Example: nums = [5, 2, 4, 6, 6, 3], queries = [[12, 4]]

| Step | Result | Why |
|---|---|---|
| Allowed elements at or below 4: 2, 4, 3 | 12 XOR 3 = 15 is the best among these | 12 (binary 1100) and 3 (binary 0011) disagree in every one of their 4 bit positions, the maximum possible XOR achievable between them |
| Answer | 15 | 15 beats both other candidates: 12 XOR 2 = 14 and 12 XOR 4 = 8 |

### Edge case: a query whose limit is smaller than every element in nums

If no element of nums is small enough to qualify for a query's limit, that query's answer is **-1**, since no valid partner exists.

---

## 5. How Should We Think?

Before optimizing anything, notice the real inefficiency is not in any single query, it is in treating every query as if it were the very first one ever asked, rescanning and refiltering the same array from scratch every time.

> 💡 **Building the Intuition**
> 
> Observation 1: Each individual query, "best XOR partner among elements at most m", is exactly the same greedy bit-trie problem as Maximum XOR of Two Numbers, just restricted to a filtered subset of nums.  
>   
> Observation 2: Since every query is known in advance, this is an "offline" setting, not a live stream, so queries do not have to be answered in the order they were given; they can be reordered however is most convenient, as long as each answer is placed back at its original position.  
>   
> Observation 3: If both nums and the queries are sorted by their limit value, then processing queries in increasing limit order means the set of "currently qualifying" elements only ever grows, one element added at a time, and never needs anything removed.  
>   
> Observation 4: A single forward-moving pointer through sorted nums, combined with an incrementally growing trie that elements are inserted into and never removed from as each query's limit is reached, lets every query reuse all the trie-building work done for every earlier, smaller-limit query.  
>   
> Whenever a batch of queries share a common filtering structure, like "elements at most m", consider processing them offline, sorted by that filter value, so a single incrementally growing data structure serves every query instead of being rebuilt from scratch each time.

This turns n times q independent element scans into one shared sweep, with the underlying per-query cost reduced to the same greedy trie walk already used for the pairwise maximum XOR problem.

---

## 6. Brute Force Solution

For every query independently, scan through the entire array, filter out elements larger than the query's limit, and compute the XOR with every remaining element to find the best one.

### Step by step algorithm

- For each query, scan the whole array.
- Skip any element larger than the query's limit.
- Compute the XOR of the query's value with every remaining element, tracking the best one.

**python**

```python
def maximize_xor(nums, queries):
    results = []
    for x, m in queries:
        best = -1
        for num in nums:                                        # rescans the whole array for every query
            if num <= m:
                best = max(best, x ^ num)
        results.append(best)
    return results


if __name__ == "__main__":
    print(maximize_xor([0, 1, 2, 3, 4], [[3, 1], [1, 3], [5, 6]]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] maximizeXor(int[] nums, int[][] queries) {
        int[] results = new int[queries.length];
        for (int q = 0; q < queries.length; q++) {
            int x = queries[q][0], m = queries[q][1];
            int best = -1;
            for (int num : nums) {                                      // rescans the whole array for every query
                if (num <= m) best = Math.max(best, x ^ num);
            }
            results[q] = best;
        }
        return results;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.maximizeXor(new int[]{0, 1, 2, 3, 4}, new int[][]{{3, 1}, {1, 3}, {5, 6}})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> maximizeXor(vector<int>& nums, vector<vector<int>>& queries) {
    vector<int> results;
    for (auto& q : queries) {
        int x = q[0], m = q[1];
        int best = -1;
        for (int num : nums) {                                        // rescans the whole array for every query
            if (num <= m) best = max(best, x ^ num);
        }
        results.push_back(best);
    }
    return results;
}

int main() {
    vector<int> nums = {0, 1, 2, 3, 4};
    vector<vector<int>> queries = {{3, 1}, {1, 3}, {5, 6}};
    vector<int> result = maximizeXor(nums, queries);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- best starts at -1 for every query, directly matching the problem's required fallback answer when no element of nums ends up qualifying under that query's limit.
- The if num <= m filter is checked before computing any XOR, so disqualified elements never influence the running best for that query.
- Each query is handled with its own completely independent scan of nums, since the brute force intentionally does not try to share any work between queries.

---

## 7. Analyze the Brute Force

Every query directly checks every qualifying element, so the true best XOR for each query is correctly found.

> **Time and Space Complexity**
> 
> **Time:** O(q times n), rescanning the whole array for every one of q queries.  
> **Space:** O(1) extra, not counting the output.

**Limitation:** each query rescans the entire array from scratch, repeating the same filtering work and search for a similar limit across many queries, when processing all queries together in a smart order could reuse work between them.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force wastes effort in a specific, structural way: many queries share overlapping sets of qualifying elements, especially any two queries whose limits are close together, yet each one re-filters and re-scans the entire array as if starting from zero. The key unlock is realizing all queries are available upfront, so their processing order is a free choice, not fixed by the input order. Sorting queries by their limit value turns "which elements currently qualify" into a strictly growing set as processing proceeds: a query with a larger limit only ever needs the elements already inserted for smaller-limit queries, plus whatever newly qualifies in between. That means a single forward-only pointer through sorted nums, combined with a trie that only ever receives insertions and never deletions, correctly reflects the exact right candidate set at every query, without ever reprocessing an already-inserted element.

Sort both nums and the queries by their limit value. Process the queries in increasing order of their limit, and maintain a binary trie that gets incrementally built up: as each query is processed, insert every element of nums that is now small enough to qualify (using a pointer that only ever moves forward through the sorted nums array, never backward) before answering that query using a greedy trie walk. Since queries are handled in increasing limit order, every element that qualifies for an earlier query also automatically qualifies for every later one, so nothing ever needs to be removed from the trie.

---

## 9. Optimized Solution

Sort nums and queries by limit, incrementally inserting qualifying elements into a trie as queries are processed in increasing limit order.

### Dry run for nums = [0, 1, 2, 3, 4], queries = [[3, 1], [1, 3], [5, 6]]

| Step | Result | Why |
|---|---|---|
| Sort queries by limit: (3,1), (1,3), (5,6) already in increasing limit order | process in this order | Processing smallest limits first guarantees the qualifying-element set only ever grows, never needing removal |
| For limit 1: insert nums 0 and 1 into the trie (both at most 1) | query (3,1): greedy walk finds the best partner is 0, giving 3 XOR 0 = 3 | Among the currently inserted elements 0 and 1, 0 produces the larger XOR with 3 |
| For limit 3: insert nums 2 and 3 as well (now qualify) | query (1,3): greedy walk finds best partner 2, giving 1 XOR 2 = 3 | Among the now-larger set 0, 1, 2, 3, element 2 produces the largest XOR with 1 |
| For limit 6: insert num 4 as well (now qualifies) | query (5,6): greedy walk finds best partner 2, giving 5 XOR 2 = 7 | Among the full set 0 through 4, element 2 produces the largest XOR with 5 |

![](../images/maximum-xor-with-an-element-from-array/1784727878375-2570712.png)

*Optimized: sort queries by limit, incrementally build the trie, greedy walk per query*

**python**

```python
class TrieNode:
    def __init__(self):
        self.children = {}

def maximize_xor(nums, queries):
    nums.sort()
    indexed_queries = sorted(range(len(queries)), key=lambda i: queries[i][1])  # process queries by increasing limit
    root = TrieNode()
    results = [-1] * len(queries)
    num_index = 0

    def insert(num):
        node = root
        for bit in range(30, -1, -1):
            b = (num >> bit) & 1
            if b not in node.children:
                node.children[b] = TrieNode()
            node = node.children[b]

    def best_xor(x):
        node = root
        result = 0
        for bit in range(30, -1, -1):
            b = (x >> bit) & 1
            opposite = 1 - b
            if opposite in node.children:
                result |= (1 << bit)
                node = node.children[opposite]
            else:
                node = node.children[b]
        return result

    for q_index in indexed_queries:
        x, m = queries[q_index]
        while num_index < len(nums) and nums[num_index] <= m:
            insert(nums[num_index])                                   # only elements that now qualify are inserted
            num_index += 1
        if num_index > 0:
            results[q_index] = best_xor(x)
    return results


if __name__ == "__main__":
    print(maximize_xor([0, 1, 2, 3, 4], [[3, 1], [1, 3], [5, 6]]))
```

**java**

```java
import java.util.*;

public class Main {
    class TrieNode {
        TrieNode[] children = new TrieNode[2];
    }

    int[] maximizeXor(int[] nums, int[][] queries) {
        Arrays.sort(nums);
        int q = queries.length;
        Integer[] order = new Integer[q];
        for (int i = 0; i < q; i++) order[i] = i;
        Arrays.sort(order, (a, b) -> queries[a][1] - queries[b][1]);         // process queries by increasing limit
        TrieNode root = new TrieNode();
        int[] results = new int[q];
        Arrays.fill(results, -1);
        int numIndex = 0;
        for (int qi : order) {
            int x = queries[qi][0], m = queries[qi][1];
            while (numIndex < nums.length && nums[numIndex] <= m) {
                TrieNode node = root;
                for (int bit = 30; bit >= 0; bit--) {
                    int b = (nums[numIndex] >> bit) & 1;
                    if (node.children[b] == null) node.children[b] = new TrieNode();
                    node = node.children[b];
                }
                numIndex++;                                                    // only elements that now qualify are inserted
            }
            if (numIndex > 0) {
                TrieNode node = root;
                int result = 0;
                for (int bit = 30; bit >= 0; bit--) {
                    int b = (x >> bit) & 1;
                    int opposite = 1 - b;
                    if (node.children[opposite] != null) {
                        result |= (1 << bit);
                        node = node.children[opposite];
                    } else {
                        node = node.children[b];
                    }
                }
                results[qi] = result;
            }
        }
        return results;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(Arrays.toString(solution.maximizeXor(new int[]{0, 1, 2, 3, 4}, new int[][]{{3, 1}, {1, 3}, {5, 6}})));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TrieNode {
    TrieNode* children[2] = {nullptr, nullptr};
};

vector<int> maximizeXor(vector<int>& nums, vector<vector<int>>& queries) {
    sort(nums.begin(), nums.end());
    int q = (int)queries.size();
    vector<int> order(q);
    iota(order.begin(), order.end(), 0);
    sort(order.begin(), order.end(), [&](int a, int b) {
        return queries[a][1] < queries[b][1];                                // process queries by increasing limit
    });
    TrieNode* root = new TrieNode();
    vector<int> results(q, -1);
    int numIndex = 0;
    for (int qi : order) {
        int x = queries[qi][0], m = queries[qi][1];
        while (numIndex < (int)nums.size() && nums[numIndex] <= m) {
            TrieNode* node = root;
            for (int bit = 30; bit >= 0; bit--) {
                int b = (nums[numIndex] >> bit) & 1;
                if (!node->children[b]) node->children[b] = new TrieNode();
                node = node->children[b];
            }
            numIndex++;                                                        // only elements that now qualify are inserted
        }
        if (numIndex > 0) {
            TrieNode* node = root;
            int result = 0;
            for (int bit = 30; bit >= 0; bit--) {
                int b = (x >> bit) & 1;
                int opposite = 1 - b;
                if (node->children[opposite]) {
                    result |= (1 << bit);
                    node = node->children[opposite];
                } else {
                    node = node->children[b];
                }
            }
            results[qi] = result;
        }
    }
    return results;
}

int main() {
    vector<int> nums = {0, 1, 2, 3, 4};
    vector<vector<int>> queries = {{3, 1}, {1, 3}, {5, 6}};
    vector<int> result = maximizeXor(nums, queries);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O((n plus q) times log(n plus q)) for sorting, plus O((n plus q) times 30) for the trie insertions and queries.  
> **Space:** O(n times 30), for the trie nodes.

### Why This Works

Sorting queries by limit and only ever inserting elements forward through sorted nums guarantees that, at the moment any query is processed, the trie contains exactly the set of elements less than or equal to that query's limit, no more and no fewer, since every element with a smaller or equal value was already reached by the forward pointer, and no element with a larger value has been inserted yet. Because nothing is ever removed from the trie once inserted, every earlier query's insertion work is fully reused by every later query.

| Condition | What it guarantees |
|---|---|
| nums sorted ascending, queries sorted by limit ascending | The forward pointer only ever needs to move forward, never backward, to reach exactly the right qualifying prefix of nums for each query |
| Trie insertions only, never deletions | Every element inserted for an earlier, smaller-limit query remains available for every later, larger-limit query, with no repeated work |

### Code walkthrough

- indexed_queries / order sorts query indices by their limit value, not the queries themselves, so each answer can still be placed back into results at its original position.
- The while loop condition nums[num_index] <= m advances the shared pointer forward, inserting every newly-qualifying element into the trie exactly once, right before that query is answered.
- Checking whether any element has qualified yet (num_index > 0) guards against answering a query with an empty trie, correctly leaving that query's result at its initialized -1 fallback instead of computing a meaningless XOR.
- best_xor(x) is the exact same greedy opposite-bit trie walk used in Maximum XOR of Two Numbers, applied here against whatever subset of nums currently qualifies rather than the full array.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (rescan per query) | O(q times n) | O(1) extra | Every query independently rescans and refilters the entire array from scratch |
| Optimized (offline sort + incremental trie) | O((n+q) log(n+q)) sorting, plus O((n+q) times 30) for trie ops | O(n times 30) | Sorting once, then a single shared forward sweep with trie insertions and greedy walks reused across all queries |

---

## 11. Key Takeaways

This is the classic "offline query" pattern: since all queries are known in advance, they can be reordered and processed together against an incrementally growing structure, turning what would otherwise be repeated per-query work into a single shared pass.

### Common mistakes

- Forgetting to sort both nums and the queries by limit, which is what allows the single forward-moving pointer to correctly and completely track which elements qualify as processing proceeds.
- Answering a query before any elements have qualified yet, instead of correctly returning -1 when the trie is still empty for that query's limit.
- Writing each query's answer back using the sorted processing order's index instead of its original query index, which silently shuffles every answer to the wrong position in the output.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| A query whose limit is smaller than every element in nums | Correctly returns -1, since the trie has nothing inserted for it yet at the time that query is processed |
| Multiple queries sharing the exact same limit | Naturally handled together, since the forward pointer only advances past a given element once, regardless of how many queries share that threshold |

### Interview tips

- Emphasize explicitly why processing queries out of their original order is safe here: the final answers are placed back into a results array indexed by each query's original position, so reordering for processing efficiency never changes which answer belongs to which query.

> **If The Interviewer Says This, Think This**
> 
> "Many queries, each filtered by some threshold, against the same underlying data" points toward offline processing: sort the queries by that threshold and build up a shared structure incrementally, instead of answering each query in isolation.

### Interview Follow-up Questions

- How would you handle queries arriving one at a time, live, where future queries cannot be seen in advance? The offline sort-by-limit trick no longer applies directly; a persistent or version-aware trie, or accepting a slower per-query rebuild, would be needed instead.
- What if a query's condition were "at least m" instead of "at most m"? The sort direction and pointer direction would simply reverse, processing queries in decreasing limit order while a pointer moves backward through nums, inserting progressively smaller elements.
- How would memory be reduced if nums were extremely large? Elements could be inserted into the trie and then discarded from any separate storage once inserted, since the trie itself is the only structure that needs to persist across queries.

### Pattern Connections

- Same "offline queries sorted by a threshold, processed against an incrementally growing structure" pattern as many range-query and Fenwick-tree or segment-tree offline problems outside of bit manipulation.
- Same greedy opposite-bit trie walk as Maximum XOR of Two Numbers in an Array, just applied to a filtered, incrementally growing subset instead of the full array at once.
- Same "sort both sides and use a single forward pointer" technique as classic two-pointer merge-style problems, here applied to synchronize elements and queries by limit instead of by array position.

> **Complexity Summary**
> 
> Brute force: O(q times n) time, O(1) extra space.  
> Optimized (offline queries sorted by limit, incremental trie): O((n plus q) log(n plus q)) time for sorting plus O((n plus q) times 30) for trie operations, O(n times 30) space.

---

## 12. Final Summary

- **Pattern:** Offline queries sorted by limit, answered against an incrementally built binary trie
- **Core Idea:** Reorder queries by their limit so the set of qualifying elements only ever grows, letting one shared trie and one forward pointer serve every query instead of rescanning per query
- **Time:** O((n+q) log(n+q)) for sorting plus O((n+q) times 30) for trie operations
- **Space:** O(n times 30), for the trie nodes
- **Most Important Observation:** When all queries are known in advance and share a common filtering threshold, reordering them by that threshold turns repeated re-filtering into one shared incremental sweep
- **Interview Difficulty:** Hard
- **One-line memory trick:** Sort queries by limit, grow the trie, never shrink it

---

# Practice in the code editor

## Problem

You are given an array nums consisting of non-negative integers. You are also given a queries array, where queries[i] = [xi, mi].

The answer to the ith query is the maximum bitwise XOR value of xi and any element of nums that does not exceed mi. In other words, the answer is max(nums[j] XOR xi) for all j such that nums[j] <= mi. If all elements in nums are larger than mi, then the answer is -1.

Return an integer array answer where answer.length == queries.length and answer[i] is the answer to the ith query.

Input format: the first line contains two integers n and m, the length of nums and the number of queries. The second line contains the n integers of nums separated by spaces. Each of the next m lines contains two integers xi and mi describing one query.

Output format: print m lines. The ith line contains the answer to the ith query, in the original query order.

## Examples

**Example 1**

```
Input:  nums = [0,1,2,3,4], queries = [[3,1],[1,3],[5,6]]
Output: 3
3
7
```

1) 0 and 1 are the only two integers not greater than 1. 0 XOR 3 = 3 and 1 XOR 3 = 2. The larger of the two is 3.
2) 1 XOR 2 = 3, and no element up to 3 gives more when XORed with 1.
3) 5 XOR 2 = 7, the largest value over all elements up to 6.

## Constraints

- `1 <= nums.length, queries.length <= 10^5`
- `queries[i].length == 2`
- `0 <= nums[j], xi, mi <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Checking every element of nums against every query directly works but is too slow when both nums and queries are large.

</details>

<details><summary>Hint 2</summary>

Sort the queries by their mi value, and sort nums as well; then process queries in increasing order of mi, incrementally inserting nums elements into a data structure as they become 'allowed' (nums[j] <= current mi).

</details>

<details><summary>Hint 3</summary>

A trie (prefix tree) built over the binary representations of the inserted numbers lets you greedily search, bit by bit from the most significant bit down, for whichever inserted number maximizes the XOR with the current query's xi, the same technique used in Maximum XOR of Two Numbers in an Array.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, m;
    cin >> n >> m;
    vector<int> nums(n);
    for (int i = 0; i < n; i++) cin >> nums[i];
    vector<pair<int,int>> queries(m);
    for (int i = 0; i < m; i++) cin >> queries[i].first >> queries[i].second;

    // Write your solution here.
    // For each query [xi, mi], print the maximum value of xi XOR nums[j] over
    // every nums[j] <= mi, one answer per line, or -1 if no such element exists.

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
        int m = sc.nextInt();
        int[] nums = new int[n];
        for (int i = 0; i < n; i++) nums[i] = sc.nextInt();
        int[][] queries = new int[m][2];
        for (int i = 0; i < m; i++) {
            queries[i][0] = sc.nextInt();
            queries[i][1] = sc.nextInt();
        }

        // Write your solution here.
        // For each query [xi, mi], print the maximum value of xi XOR nums[j] over
        // every nums[j] <= mi, one answer per line, or -1 if no such element exists.
    }
}

```

**python**

```python
def main():
    n, m = map(int, input().split())
    nums = list(map(int, input().split()))
    queries = [tuple(map(int, input().split())) for _ in range(m)]

    # Write your solution here.
    # For each query (xi, mi), print the maximum value of xi XOR nums[j] over
    # every nums[j] <= mi, one answer per line, or -1 if no such element exists.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, m] = data[0].split(/\s+/).map(Number);
const nums = data[1].split(/\s+/).map(Number);
const queries = [];
for (let i = 0; i < m; i++) {
  queries.push(data[2 + i].split(/\s+/).map(Number));
}

// Write your solution here.
// For each query [xi, mi], print the maximum value of xi XOR nums[j] over
// every nums[j] <= mi, one answer per line, or -1 if no such element exists.

```

## Sample test cases

**Test 1**

Input:

```
5 3
0 1 2 3 4
3 1
1 3
5 6
```

Expected output:

```
3
3
7
```

