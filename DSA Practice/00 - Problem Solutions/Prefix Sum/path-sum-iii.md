# Path Sum III

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: trees, prefix-sum, hash-table · Category: Prefix Sum

> Starting a fresh downward search from every node versus one traversal with a running prefix sum map.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/path-sum-iii  
Code editor: https://algorithmxlr8.io/solve-dsa/path-sum-iii

## 1. Problem Statement

**Problem Summary:** Given the root of a binary tree and an integer targetSum, return the number of paths where the sum of the values along the path equals targetSum. A path does not need to start at the root or end at a leaf, but it must always move strictly downward, from parent to child.

![](../images/path-sum-iii/1786174043676-381485506.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | root, the root node of a binary tree, and targetSum, an integer. |
| Output | An integer, the count of downward paths whose values sum to targetSum. |
| Constraint | Node values can be negative, so a longer path is not always a larger sum. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Prefix sum along a tree path, the same idea as Subarray Sum Equals K, just applied to root to node paths instead of array prefixes. |
| Difficulty | Intermediate |
| Tags | Trees, Prefix Sum, Hash Table, Depth First Search |
| Interview Focus | Recognising that a path anywhere in the tree can be expressed as the difference between two prefix sums along the same root to node chain. |

---

## 3. Understand the Problem

Since a valid path can start and end anywhere as long as it moves downward, the total number of possible paths can be large. The prefix sum from the root down to any node captures everything needed to check any path ending at that node.

> **Imagine a single road from the root down to a node, with milestones marking the total distance travelled so far at each point. The distance between any two milestones is just their difference. Checking if some segment of the road matches a target distance becomes a question about which pairs of milestones differ by exactly that amount.**
> 
> Analogy: Checking Distance Between Two Milestones On One Road

![](../images/path-sum-iii/1786174044630-681901514.png)

*A valid path must move only downward, it does not need to start at the root or end at a leaf*

---

## 4. Understand with Examples

### Example: a tree with root 10, left child 5, right child minus 3, targetSum 8

| Step | Result |
|---|---|
| Path 5 then 3 | sums to 8, counted |
| Path 5 then 2 then 1 | sums to 8, counted |
| Path minus 3 then 11 | sums to 8, counted |
| Answer | 3 |

### Example: a single node tree with value 1, targetSum 1

| Step | Result |
|---|---|
| Only path is the node itself | sums to 1 |
| Answer | 1 |

### Edge case: an empty tree

With no nodes at all, there are no possible paths, so the answer is simply 0.

---

## 5. How Should We Think?

The brute force idea of starting a fresh search from every node works, but it repeats a lot of addition. Thinking in terms of prefix sums removes that repetition.

> 💡 **How Should We Think?**
> 
> Observation 1: The sum of any downward path from node A to node B equals the prefix sum from the root down to B, minus the prefix sum from the root down to A's parent.  
>   
> Observation 2: This is exactly the same relationship used in Subarray Sum Equals K, just following a tree path from root to node instead of an array index.  
>   
> Observation 3: While doing a single depth first traversal, keeping a hash map of how many times each prefix sum has appeared so far along the current root path lets every node check, in constant time, how many earlier ancestors would complete a valid path ending here.  
>   
> Observation 4: Since the tree is being explored depth first, the hash map only ever contains prefix sums from ancestors of the current node, which is exactly what is needed, and entries must be removed once a subtree is fully explored, so sibling branches do not see each other's prefix sums.

![](../images/path-sum-iii/1786174045613-264930195.png)

*Same running sum idea as arrays, applied along a root to node path*

Seeing tree paths as differences of prefix sums turns an expensive repeated search into a single traversal with simple lookups.

---

## 6. Brute Force Solution

For every single node in the tree, start a fresh downward search and count every path from that node whose sum equals targetSum.

### Step by step algorithm

- Visit every node in the tree using any traversal.
- From each node, do a separate downward search, adding up values along every path starting there.
- Count a path whenever its running sum equals targetSum.

![](../images/path-sum-iii/1786174046561-526525309.png)

*Brute force, a fresh downward search starting from every node*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

int countFrom(TreeNode* node, long long target, long long currentSum) {
    if (!node) return 0;
    currentSum += node->val;
    int count = (currentSum == target) ? 1 : 0;
    count += countFrom(node->left, target, currentSum);
    count += countFrom(node->right, target, currentSum);
    return count;
}

int pathSum(TreeNode* root, int targetSum) {
    if (!root) return 0;
    int fromHere = countFrom(root, targetSum, 0);          // paths starting exactly at root
    int fromLeft = pathSum(root->left, targetSum);          // paths starting anywhere in the left subtree
    int fromRight = pathSum(root->right, targetSum);        // paths starting anywhere in the right subtree
    return fromHere + fromLeft + fromRight;
}
```

**java**

```java
public class Main {
    static class TreeNode {
        int val;
        TreeNode left, right;
        TreeNode(int v) { val = v; }
    }

    int countFrom(TreeNode node, long target, long currentSum) {
        if (node == null) return 0;
        currentSum += node.val;
        int count = (currentSum == target) ? 1 : 0;
        count += countFrom(node.left, target, currentSum);
        count += countFrom(node.right, target, currentSum);
        return count;
    }

    int pathSum(TreeNode root, int targetSum) {
        if (root == null) return 0;
        int fromHere = countFrom(root, targetSum, 0);           // paths starting exactly at root
        int fromLeft = pathSum(root.left, targetSum);            // paths starting anywhere in the left subtree
        int fromRight = pathSum(root.right, targetSum);          // paths starting anywhere in the right subtree
        return fromHere + fromLeft + fromRight;
    }
}
```

**python**

```python
class TreeNode:
    def __init__(self, val, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right


def count_from(node, target, current_sum):
    if not node:
        return 0
    current_sum += node.val
    count = 1 if current_sum == target else 0
    count += count_from(node.left, target, current_sum)
    count += count_from(node.right, target, current_sum)
    return count


def path_sum(root, target_sum):
    if not root:
        return 0
    from_here = count_from(root, target_sum, 0)          # paths starting exactly at root
    from_left = path_sum(root.left, target_sum)           # paths starting anywhere in the left subtree
    from_right = path_sum(root.right, target_sum)         # paths starting anywhere in the right subtree
    return from_here + from_left + from_right
```

### Why the code is written this way

- countFrom explores every downward path starting at a fixed node, so calling it once per node covers every possible path in the tree.
- The outer pathSum function makes sure every node gets a turn as a potential starting point, by recursing into both subtrees.

---

## 7. Analyze the Brute Force

This checks every possible downward path exactly once, so the count it produces is always correct.

> **Note**
> 
> **Time:** O(n squared) in the worst case, for a skewed tree where each of the n nodes can start a search covering up to n other nodes.  
> **Space:** O(n), for the recursion stack in the worst case of a skewed tree.

**Limitation:** the same downward segments of the tree get re-added many times across different starting points, which is exactly the kind of repeated work a prefix sum approach avoids.

---

## 8. Optimize the Solution

> 💡 **Why One Traversal With A Prefix Map Is Enough**
> 
> Why starting fresh from every node is wasteful: the sum from any ancestor down to the current node has already been computed once as part of the current node's own prefix sum, so recomputing it again for every possible starting ancestor throws that work away.  
>   
> What changes: during a single depth first traversal, keep a running prefix sum from the root to the current node, and a hash map counting how many times each prefix sum value has appeared among the current node's ancestors. A valid path ending at the current node exists for every ancestor whose prefix sum equals current prefix sum minus targetSum.

Do a depth first traversal, keeping a running sum from the root. At each node, add its value to the running sum, then look up how many times running sum minus targetSum has appeared among ancestors, and add that count to the answer. Increase the map's count for the current running sum by one, recurse into both children, then decrease that count by one again before returning, so sibling subtrees never see each other's path sums.

---

## 9. Optimized Solution

The prefix sum map always reflects only the current path from the root, growing as the traversal goes deeper and shrinking again as it backs out of a subtree.

### Dry run for root 10, left child 5, right child minus 3, targetSum 8

| Node | Running Sum | Looks Up | Match Found |
|---|---|---|---|
| 10 | 10 | 10 minus 8 equals 2 | no |
| 5 | 15 | 15 minus 8 equals 7 | no |
| 3 (child of 5) | 18 | 18 minus 8 equals 10 | yes, matches root's prefix sum |

![](../images/path-sum-iii/1786174048024-390825227.png)

*Each node checks earlier prefix sums along its own root path only*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

struct TreeNode {
    int val;
    TreeNode *left, *right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

void dfs(TreeNode* node, long long target, long long currentSum,
         unordered_map<long long, int>& prefixCount, int& answer) {
    if (!node) return;
    currentSum += node->val;
    answer += prefixCount[currentSum - target];      // count ancestors that complete a valid path here
    prefixCount[currentSum]++;
    dfs(node->left, target, currentSum, prefixCount, answer);
    dfs(node->right, target, currentSum, prefixCount, answer);
    prefixCount[currentSum]--;                        // remove this node before returning to the parent
}

int pathSum(TreeNode* root, int targetSum) {
    unordered_map<long long, int> prefixCount;
    prefixCount[0] = 1;                               // an empty prefix before the root
    int answer = 0;
    dfs(root, targetSum, 0, prefixCount, answer);
    return answer;
}
```

**java**

```java
import java.util.*;

public class Main {
    static class TreeNode {
        int val;
        TreeNode left, right;
        TreeNode(int v) { val = v; }
    }

    void dfs(TreeNode node, long target, long currentSum,
             Map<Long, Integer> prefixCount, int[] answer) {
        if (node == null) return;
        currentSum += node.val;
        answer[0] += prefixCount.getOrDefault(currentSum - target, 0);   // ancestors that complete a valid path here
        prefixCount.put(currentSum, prefixCount.getOrDefault(currentSum, 0) + 1);
        dfs(node.left, target, currentSum, prefixCount, answer);
        dfs(node.right, target, currentSum, prefixCount, answer);
        prefixCount.put(currentSum, prefixCount.get(currentSum) - 1);    // remove this node before returning
    }

    int pathSum(TreeNode root, int targetSum) {
        Map<Long, Integer> prefixCount = new HashMap<>();
        prefixCount.put(0L, 1);              // an empty prefix before the root
        int[] answer = {0};
        dfs(root, targetSum, 0, prefixCount, answer);
        return answer[0];
    }
}
```

**python**

```python
class TreeNode:
    def __init__(self, val, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right


def path_sum(root, target_sum):
    prefix_count = {0: 1}          # an empty prefix before the root
    answer = 0

    def dfs(node, current_sum):
        nonlocal answer
        if not node:
            return
        current_sum += node.val
        answer += prefix_count.get(current_sum - target_sum, 0)   # ancestors that complete a valid path here
        prefix_count[current_sum] = prefix_count.get(current_sum, 0) + 1
        dfs(node.left, current_sum)
        dfs(node.right, current_sum)
        prefix_count[current_sum] -= 1                             # remove this node before returning

    dfs(root, 0)
    return answer
```

### Why This Works

Since the traversal only keeps prefix sums of the current node's ancestors in the map at any moment, every lookup only ever matches genuine downward paths, never paths that would jump across unrelated branches. Removing a node's prefix count right after exploring its subtree ensures sibling branches never accidentally see each other's path sums.

> **Note**
> 
> **Time:** O(n), a single traversal visiting each node once, with constant time average hash map operations.  
> **Space:** O(n), for the prefix sum map and the recursion stack in the worst case.

---

## 10. Complexity Comparison

![](../images/path-sum-iii/1786174050105-268500882.png)

*A single traversal replaces many repeated downward searches*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Fresh search from every node | O(n squared) | O(n) | Correct but slow for large or skewed trees. |
| Single traversal with prefix sum map | O(n) | O(n) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a strong example of carrying an array based technique, prefix sums, over to a tree structure, which is a very common style of twist in interview questions.

### Common Mistakes

- Forgetting to remove the current prefix sum count after exploring a subtree, which would let unrelated sibling branches match against each other incorrectly.
- Forgetting to seed the map with prefix sum 0 appearing once, which would miss paths starting exactly at the root.
- Assuming a path must start at the root or end at a leaf, when the problem allows it to start and end anywhere along a downward chain.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Tree with negative values | Handled correctly, since prefix sums work the same regardless of sign. |
| targetSum equal to 0 with some node value also 0 | That single node alone can count as a valid path. |
| A tree that is really just a straight line, all left children or all right children | The prefix sum map still works correctly, since it only depends on the current root path. |

### Interview Tips

Draw the connection to Subarray Sum Equals K early, since this is essentially the same technique applied to a tree path instead of an array. Also explicitly mention the need to undo the map update after visiting each subtree, since this detail is easy to forget.

> **Note**
> 
> If the interviewer asks **"why remove the prefix sum after visiting a subtree"**, think: without removing it, a later sibling branch could incorrectly match against a prefix sum that only existed on a completely different branch of the tree.

### Interview Follow-up Questions

- How would you also return the actual paths, not just their count?
- How would this change if the tree were not binary, but allowed any number of children?
- Can you solve this problem with O(1) extra space, ignoring the recursion stack?

### Pattern Connections

- Subarray Sum Equals K, the array based ancestor of this exact same prefix sum matching idea.
- Any tree problem asking about downward path sums, where a running prefix sum from the root usually leads to an efficient single traversal solution.

> **Note**
> 
> Brute force: O(n squared) time, O(n) space. Optimized: O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** prefix sum along a tree path, combined with a hash map counting ancestor prefix sums.
- **Core Idea:** a downward path sum equals the difference of two prefix sums along the same root path, so matching remainders count valid paths directly.
- **Time:** O(n squared) for the brute force, O(n) for the optimized version.
- **Space:** O(n) for both, though the brute force uses it only for recursion, the optimized version also uses it for the prefix sum map.
- **Most Important Observation:** the hash map must only ever reflect the current path's ancestors, which is why entries are removed after a subtree is finished.
- **Interview Difficulty:** medium, connecting this back to Subarray Sum Equals K is the insight that makes the optimized solution feel natural rather than surprising.
- **One line memory trick:** same prefix sum trick as arrays, just walked from the root down instead of left to right.

---

# Practice in the code editor

## Problem

Given the root of a binary tree and an integer targetSum, return the number of paths where the sum of the values along the path equals targetSum.

The path does not need to start or end at the root or a leaf, but it must go downwards (i.e., traveling only from parent nodes to child nodes).

A path is a sequence of one or more nodes in which each node is the parent of the next one, so a single node is a valid path. Paths are counted by the nodes they use, so two different paths with the same sum both count. Node values can be as large as 10^9 in absolute value, so use 64-bit integers for path sums.

Input format: The first line contains the tree in level order as on LeetCode: node values separated by spaces, with null for a missing child. The second line contains targetSum.

Output format: Print a single integer, the number of downward paths whose sum equals targetSum.

## Examples

**Example 1**

```
Input:  root = [10,5,-3,3,2,null,11,3,-2,null,1], targetSum = 8
Output: 3
```

The paths that sum to 8 are 5 -> 3, 5 -> 2 -> 1 and -3 -> 11.
**Example 2**

```
Input:  root = [5,4,8,11,null,13,4,7,2,null,null,5,1], targetSum = 22
Output: 3
```

The paths that sum to 22 are 5 -> 4 -> 11 -> 2, 5 -> 8 -> 4 -> 5 and 4 -> 11 -> 7.
**Example 3**

```
Input:  root = [1,-2,-3,1,3,-2,null,-1], targetSum = -1
Output: 4
```

The paths that sum to -1 are 1 -> -2, -2 -> 1, the single node -1, and 1 -> -2 -> 1 -> -1.

## Constraints

- `The number of nodes in the tree is in the range [0, 1000]`
- `-10^9 <= Node.val <= 10^9`
- `-1000 <= targetSum <= 1000`

## Hints

<details><summary>Hint 1</summary>

Track the running sum from the root to the current node.

</details>

<details><summary>Hint 2</summary>

A path ending here works if (running sum - targetSum) was seen higher up.

</details>

<details><summary>Hint 3</summary>

Keep a map of prefix sums on the current root-to-node path, undoing it on the way back.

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
10 5 -3 3 2 null 11 3 -2 null 1
8
```

Expected output:

```
3
```

