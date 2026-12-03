# Count Pairs With XOR in a Range

Difficulty: **Advanced** · Level 2 · 10 min read · Tags: trie, bit manipulation · Category: Tries

> Brute force to optimized: checking every pair directly versus a bitwise binary trie with an at-most-threshold subtraction.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/count-pairs-with-xor-in-a-range  
Code editor: https://algorithmxlr8.io/solve-dsa/count-pairs-with-xor-in-a-range

## 1. Problem Statement

**Problem Summary:** Given an integer array nums and two integers low and high, return the number of index pairs (i, j) with i less than j such that low is less than or equal to (nums[i] XOR nums[j]), which is less than or equal to high.

![](../images/count-pairs-with-xor-in-a-range/1785429700344-294000644.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | nums array, low, high |
| Output | Count of pairs whose XOR falls within [low, high] inclusive |
| Key Insight | A range count "between low and high" splits cleanly into "at most high" minus "at most low minus 1" |
| Constraints | Up to 2 times 10^4 numbers, values up to 2*10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Count pairs whose XOR falls in a range" | A binary trie built bit by bit (most significant bit first) lets XOR-related counting be done incrementally as numbers are inserted |
| "Between low and high" (a range, not a single threshold) | Reduce to two at-most-a-threshold queries and subtract |

---

## 3. Understand the Problem

Counting pairs with XOR in [low, high] is equivalent to (count of pairs with XOR at most high) minus (count of pairs with XOR at most low minus 1). Each "at most a threshold" count can be computed by inserting numbers one at a time into a binary trie (bit by bit, most significant bit first), and for each new number, walking the trie alongside the threshold's bits to count how many already-inserted numbers would XOR with it to something at most that threshold, all in one pass proportional to the bit width.

> **Analogy: Counting How Many Prior Visitors Fall Within a Height Difference Limit**
> 
> Picture recording each visitor's height in binary form into a structured cabinet as they arrive, and for each new visitor, quickly tallying how many EARLIER visitors would have a height difference (measured bit by bit as XOR) within an allowed limit, using the structure to avoid comparing against every earlier visitor individually.

![](../images/count-pairs-with-xor-in-a-range/1785429702229-588319862.png)

*A range count splits into two at-most queries: count(XOR <= high) minus count(XOR <= low minus 1)*

---

## 4. Understand with Examples

### Example: nums = [1, 4, 2, 7], low = 2, high = 6

Result: 6. Pairs like (1,4) XOR to 5, (1,2) XOR to 3, and others fall within [2,6].

### Example: nums = [9, 8, 4, 2, 1], low = 5, high = 14

Result: 8.

---

## 5. How Should We Think?

Before checking every pair directly (an O(n squared) scan), notice that XOR is computed bit by bit independently, which is exactly what a binary trie (branching on 0 or 1 at each bit position) is built to exploit: inserting numbers one at a time and querying "how many already-inserted numbers XOR with this one to at most a threshold" can be done in one trie walk per number.

> 💡 **Building the Intuition**
> 
> Observation 1: "XOR in range [low, high]" splits into two simpler "XOR at most a threshold" queries, subtracted: countAtMost(high) minus countAtMost(low minus 1).  
>   
> Observation 2: For a single "at most threshold" query, process numbers one at a time, maintaining a binary trie of ALREADY-INSERTED numbers (most significant bit first).  
>   
> Observation 3: For each new number, walk the trie alongside the threshold's bits. At each bit position where the threshold has a 1, taking the SAME bit as the current number (making that XOR bit 0, which is already less than the threshold's 1) guarantees every number under that branch satisfies the threshold regardless of remaining bits, so its whole subtree count can be added immediately; then continue down the OPPOSITE bit branch to keep matching the threshold's bits exactly.  
>   
> Observation 4: Where the threshold has a 0, only the SAME bit as the current number keeps the running XOR at exactly 0 so far (not yet exceeding), so the walk must continue down that single branch, with no immediate count added.  
>   
> Observation 5: If the walk survives to the very end without running out of trie path, the accumulated XOR along that path equals the threshold EXACTLY, so that final node's count is also added.

This leads to inserting numbers into a binary trie one at a time, walking the trie alongside the threshold's bits before each insertion to accumulate counts, and computing the answer as countAtMost(high) minus countAtMost(low minus 1).

---

## 6. Brute Force Solution

Try every pair of indices directly, computing the XOR and checking if it falls within [low, high].

**python**

```python
def count_pairs_brute(nums, low, high):
    count = 0
    n = len(nums)
    for i in range(n):
        for j in range(i + 1, n):
            x = nums[i] ^ nums[j]
            if low <= x <= high:                     # check every pair directly
                count += 1
    return count
```

**java**

```java
// Conceptually: for every pair of indices i<j, compute nums[i]^nums[j]
// directly and check if it falls within [low, high]. Correct, but O(n^2)
// pairwise checks, too slow for n up to 2*10^4.
```

### Why the code is written this way

- Checking every pair directly implements the definition simply.
- This costs O(n squared), far too slow for up to 2*10^4 numbers; a binary trie counts matches for one number against ALL previously inserted numbers in one walk proportional to the bit width.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared).  
> **Space:** O(1) extra.

**Limitation:** a binary trie, combined with the "at most threshold, subtracted" range trick, brings this down to roughly O(n times bit width).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Define countAtMost(nums, limit) using a binary trie: for each number, before inserting it, walk the trie alongside limit's bits (most significant bit first). At a 1-bit of limit, add the count of the SAME-bit child (its subtree all satisfies the bound regardless of further bits), then descend the OPPOSITE-bit child to keep tracking exact equality. At a 0-bit of limit, simply descend the SAME-bit child with no addition. If the walk survives to the end, add that final node's count too (exact equality case). Then insert the number into the trie. The final answer is countAtMost(nums, high) minus countAtMost(nums, low minus 1).

Use a binary trie built incrementally per "at most threshold" query, and compute the range count as a subtraction of two such queries.

---

## 9. Optimized Solution

### Dry run intuition for countAtMost([1,4,2,7], 6) with a few bits

| Step | Number inserted so far | What happens for the next number |
|---|---|---|
| 1st number (1) | none yet | No prior numbers, count contribution is 0 |
| 2nd number (4) | {1} | Trie walk alongside limit=6's bits finds how many prior numbers XOR with 4 to at most 6 |
| 3rd number (2) | {1,4} | Similarly checks against both prior numbers in one trie walk |
| 4th number (7) | {1,4,2} | Checks against all three prior numbers in one trie walk |

**python**

```python
BITS = 14

class TrieNode:
    def __init__(self):
        self.children = [None, None]
        self.count = 0

def count_at_most(nums, limit):
    if limit < 0:
        return 0
    root = TrieNode()
    total = 0
    for num in nums:
        node = root
        b = BITS
        while b >= 0 and node:
            num_bit = (num >> b) & 1
            lim_bit = (limit >> b) & 1
            if lim_bit == 1:
                same_child = node.children[num_bit]
                if same_child:
                    total += same_child.count                     # whole subtree satisfies the bound
                node = node.children[1 - num_bit]                  # continue matching limit exactly
            else:
                node = node.children[num_bit]                        # must match exactly, no addition yet
            b -= 1
        if node:
            total += node.count                                     # exact equality case
        node2 = root
        for b in range(BITS, -1, -1):                              # insert num into the trie
            bit = (num >> b) & 1
            if node2.children[bit] is None:
                node2.children[bit] = TrieNode()
            node2 = node2.children[bit]
            node2.count += 1
    return total

def count_pairs(nums, low, high):
    return count_at_most(nums, high) - count_at_most(nums, low - 1)
```

**java**

```java
public class Main {
    static final int BITS = 14;

    static class TrieNode {
        TrieNode[] children = new TrieNode[2];
        int count = 0;
    }

    static int countAtMost(int[] nums, int limit) {
        if (limit < 0) return 0;
        TrieNode root = new TrieNode();
        int total = 0;
        for (int num : nums) {
            TrieNode node = root;
            for (int b = BITS; b >= 0 && node != null; b--) {
                int numBit = (num >> b) & 1;
                int limBit = (limit >> b) & 1;
                if (limBit == 1) {
                    TrieNode sameChild = node.children[numBit];
                    if (sameChild != null) total += sameChild.count;      // whole subtree satisfies the bound
                    node = node.children[1 - numBit];                       // continue matching limit exactly
                } else {
                    node = node.children[numBit];                              // must match exactly
                }
            }
            if (node != null) total += node.count;                        // exact equality case
            TrieNode node2 = root;
            for (int b = BITS; b >= 0; b--) {                            // insert num into the trie
                int bit = (num >> b) & 1;
                if (node2.children[bit] == null) node2.children[bit] = new TrieNode();
                node2 = node2.children[bit];
                node2.count++;
            }
        }
        return total;
    }

    static int countPairs(int[] nums, int low, int high) {
        return countAtMost(nums, high) - countAtMost(nums, low - 1);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;
const int BITS = 14;

struct TrieNode { TrieNode* children[2] = {nullptr, nullptr}; int count = 0; };

int countAtMost(vector<int>& nums, int limit) {
    if (limit < 0) return 0;
    TrieNode* root = new TrieNode();
    int total = 0;
    for (int num : nums) {
        TrieNode* node = root;
        for (int b = BITS; b >= 0 && node; b--) {
            int numBit = (num >> b) & 1;
            int limBit = (limit >> b) & 1;
            if (limBit == 1) {
                TrieNode* sameChild = node->children[numBit];
                if (sameChild) total += sameChild->count;                 // whole subtree satisfies the bound
                node = node->children[1 - numBit];                          // continue matching limit exactly
            } else {
                node = node->children[numBit];                                 // must match exactly
            }
        }
        if (node) total += node->count;                                  // exact equality case
        TrieNode* node2 = root;
        for (int b = BITS; b >= 0; b--) {                               // insert num into the trie
            int bit = (num >> b) & 1;
            if (!node2->children[bit]) node2->children[bit] = new TrieNode();
            node2 = node2->children[bit];
            node2->count++;
        }
    }
    return total;
}

int countPairs(vector<int>& nums, int low, int high) {
    return countAtMost(nums, high) - countAtMost(nums, low - 1);
}
```

### Why This Works

The trie walk mirrors the limit's bits exactly: wherever the limit has a 1-bit, choosing the matching bit (XOR contributes 0 there, strictly less than the limit's 1) guarantees the ENTIRE subtree beneath satisfies the bound no matter what the remaining bits are, so its count is safely added in bulk; the walk then follows the opposite branch to keep tracking numbers that could still exactly equal the limit going forward. Wherever the limit has a 0-bit, only matching exactly (XOR contributes 0) keeps the running comparison undecided, so the walk must continue there with no immediate addition. If the walk survives every bit this way, the surviving numbers have XOR exactly equal to the limit, correctly included at the end.

> **Time and Space Complexity**
> 
> **Time:** O(n times bit width) for both the counting queries.  
> **Space:** O(n times bit width) for the trie.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Check every pair directly | O(n squared) | O(1) extra | Correct, but far too slow for the given constraints. |
| Binary trie with at-most-threshold subtraction | O(n times bit width) | O(n times bit width) | The expected, efficient solution. |

---

## 11. Key Takeaways

Count Pairs With XOR in a Range combines the classic "range count via two at-most queries" trick with a bitwise binary trie that exploits how XOR is decided bit by bit.

### Common Mistakes

- Forgetting to add the final node's count for the exact-equality case at the end of the trie walk.
- Mixing up which child to add counts from versus which child to continue walking into, at a limit bit of 1.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| low equals 0 | countAtMost(low minus 1) becomes countAtMost(-1), which is defined as 0. |
| All XOR values fall outside [low, high] | The final count is 0. |

### Interview Tips

Explicitly stating "range count splits into two at-most queries, and each at-most query is a binary trie walk mirroring the threshold's bits" demonstrates both key techniques used here clearly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"count pairs whose XOR falls within a numeric range"**, think: reduce to two at-most-threshold queries, each solved via a binary trie walked alongside the threshold's bits.

### Interview Follow-up Questions

- How would you adapt this trie to also support finding the MAXIMUM XOR pair, a related but distinct bitwise trie technique?

### Pattern Connections

- Maximum XOR of Two Numbers in an Array, another classic binary-trie-on-bits problem.

> **Complexity Summary**
> 
> The pairwise-check approach costs O(n squared); the binary-trie approach costs O(n times bit width), the standard efficient solution for XOR-range counting.

---

## 12. Final Summary

- **Pattern:** binary trie over bits, combined with a range-to-two-at-most-queries reduction.
- **Core Idea:** XOR is decided bit by bit; a trie walk mirroring the threshold's bits bulk-counts entire subtrees wherever the bound is already guaranteed.
- **Time:** O(n squared) for the brute force, O(n times bit width) for the trie approach.
- **Space:** O(1) extra for the brute force, O(n times bit width) for the trie approach.
- **Most Important Observation:** a range count reduces cleanly to two at-most-threshold queries subtracted.
- **Interview Difficulty:** a hard bitwise-trie problem.
- **One line memory trick:** at-most(high) minus at-most(low minus one), via a bitwise trie walk.

---

# Practice in the code editor

## Problem

Given a (0 indexed) integer array nums and two integers low and high, return the number of nice pairs.

A nice pair is a pair (i, j) where 0 <= i < j < nums.length and low <= (nums[i] XOR nums[j]) <= high.

XOR is the bitwise exclusive or operator (written ^ in most languages). Both bounds low and high are inclusive. Each pair of positions is counted once because i must be strictly smaller than j, and a position is never paired with itself. Two different positions that hold the same value still form a pair, but their XOR is 0, which is never nice because low is at least 1.

Input format: the first line contains an integer n, the length of nums. The second line contains the n elements of nums separated by spaces. The third line contains the two integers low and high separated by a space.

Output format: print a single integer, the number of nice pairs.

## Examples

**Example 1**

```
Input:  nums = [1,4,2,7], low = 2, high = 6
Output: 6
```

All nice pairs (i, j) are as follows: (0, 1): nums[0] XOR nums[1] = 5, (0, 2): nums[0] XOR nums[2] = 3, (0, 3): nums[0] XOR nums[3] = 6, (1, 2): nums[1] XOR nums[2] = 6, (1, 3): nums[1] XOR nums[3] = 3, (2, 3): nums[2] XOR nums[3] = 5. Every one of the 6 pairs has an XOR between 2 and 6.
**Example 2**

```
Input:  nums = [9,8,4,2,1], low = 5, high = 14
Output: 8
```

All nice pairs (i, j) are as follows: (0, 2): 9 XOR 4 = 13, (0, 3): 9 XOR 2 = 11, (0, 4): 9 XOR 1 = 8, (1, 2): 8 XOR 4 = 12, (1, 3): 8 XOR 2 = 10, (1, 4): 8 XOR 1 = 9, (2, 3): 4 XOR 2 = 6, (2, 4): 4 XOR 1 = 5. The pairs (0, 1) with XOR 1 and (3, 4) with XOR 3 are below low, so the answer is 8.

## Constraints

- `1 <= nums.length <= 2 * 10^4`
- `1 <= nums[i] <= 2 * 10^4`
- `1 <= low <= high <= 2 * 10^4`

## Hints

<details><summary>Hint 1</summary>

Reduce the range count to countAtMost(high) minus countAtMost(low minus 1).

</details>

<details><summary>Hint 2</summary>

Build a binary trie of bits, most significant bit first, inserting numbers one at a time.

</details>

<details><summary>Hint 3</summary>

For each number, walk the trie alongside the threshold's bits before inserting, bulk-adding counts wherever the bound is already guaranteed.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    // Write your solution here.

    return 0;
}

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Write your solution here.
    }
}

```

**python**

```python
def main():
    pass
    # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
// Write your solution here.

```

## Sample test cases

**Test 1**

Input:

```
4
1 4 2 7
2 6
```

Expected output:

```
6
```

