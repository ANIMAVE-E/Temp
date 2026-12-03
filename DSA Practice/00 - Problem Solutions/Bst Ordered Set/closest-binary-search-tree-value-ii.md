# Closest Binary Search Tree Value II

Difficulty: **Advanced** · Level 2 · 9 min read · Tags: binary-search-tree, binary-search · Category: Bst Ordered Set

> Brute force to optimized: sorting by distance versus flattening via in-order traversal and applying the Find K Closest Elements binary search.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/closest-binary-search-tree-value-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/closest-binary-search-tree-value-ii

## 1. Problem Statement

**Problem Summary:** Given the root of a BST, a target value, and an integer k, return the k values in the BST closest to target. The result may be returned in any order.

![](../images/closest-binary-search-tree-value-ii/1785428093755-520923577.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | root (a BST), target (a floating-point value), k |
| Output | The k closest values to target |
| Goal | Reduce to Find K Closest Elements by exploiting sorted in-order traversal |
| Constraints | Up to 10^4 nodes, k less than or equal to total nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "K closest values to a target, in a BST" | In-order traversal gives sorted values; this reduces exactly to Find K Closest Elements |
| A sorted array plus a target | Binary search for the best window of k consecutive values |

---

## 3. Understand the Problem

Once the BST is flattened via in-order traversal into a sorted array, this problem is IDENTICAL to Find K Closest Elements: the k closest values to a target in a sorted array always form a contiguous window, found via binary search.

> **Analogy: Finding the k Closest Prices in an Already-Sorted Price List**
> 
> Picture a price list already sorted, and wanting the k prices closest to a target price. Since the list is sorted, those k prices always form one continuous stretch, found by binary searching for where that stretch should begin.

![](../images/closest-binary-search-tree-value-ii/1785428095710-130263722.png)

*In-order traversal flattens the BST to sorted values, reducing this to Find K Closest Elements*

---

## 4. Understand with Examples

### Example: root = [4,2,5,1,3], target=3.714286, k=2

Result: [3, 4]. In-order gives [1,2,3,4,5]; the window [3,4] is closest to 3.714.

---

## 5. How Should We Think?

Before scanning the tree for the closest values directly, notice that in-order traversal produces a sorted array, and the k closest values to a target in ANY sorted array always form a contiguous window, solvable via the same binary search technique as Find K Closest Elements.

> 💡 **Building the Intuition**
> 
> Observation 1: In-order traversal of a BST always produces its values in sorted order, regardless of tree shape.  
>   
> Observation 2: In a sorted array, the k values closest to a target always form ONE contiguous window, since anything outside that window is provably farther from target than something at the window's edge.  
>   
> Observation 3: Binary searching for the correct starting index of this window (comparing the distance from target to the window's potential new left edge versus the value it would drop from the right) finds the answer in O(log(n-k)).  
>   
> Observation 4: This is EXACTLY the Find K Closest Elements technique, applied after flattening the BST via in-order traversal.

This leads to: flatten the BST via in-order traversal into a sorted array, then binary search for the best window of k consecutive values closest to target (same technique as Find K Closest Elements).

---

## 6. Brute Force Solution

Collect all values via traversal, sort them by their distance to target, and take the first k.

**python**

```python
def closest_k_values_brute(root, target, k):
    values = []
    def collect(node):
        if node:
            collect(node.left); values.append(node.val); collect(node.right)
    collect(root)
    values.sort(key=lambda x: abs(x - target))          # sort by distance to target
    return values[:k]
```

**java**

```java
// Conceptually: collect all values via traversal, sort by distance to
// target, take the first k. Correct, but O(n log n) instead of exploiting
// the sorted in-order property for an O(log(n-k)) binary search.
```

### Why the code is written this way

- Sorting by distance directly finds the k closest values, correct regardless of tree structure.
- This costs O(n log n), ignoring that in-order traversal already gives sorted values, enabling a much faster binary search.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n log n).  
> **Space:** O(n).

**Limitation:** flattening via in-order traversal (already O(n)) then binary searching for the best window achieves O(n + log(n-k)) overall.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Flatten the BST via in-order traversal into a sorted array (O(n)). Then, exactly as in Find K Closest Elements, binary search for the window's starting index: compare the distance from target to the window's potential new left edge against the value it would drop from the right, narrowing the search accordingly.

In-order traversal to get sorted values; binary search for the best window of k consecutive values using the Find K Closest Elements technique.

---

## 9. Optimized Solution

### Dry run for values=[1,2,3,4,5], target=3.714286, k=2

| lo | hi | mid | Compare | Action |
|---|---|---|---|---|
| 0 | 3 | 1 | target-vals[1]=1.71 vs vals[3]-target=0.29 | target-mid > mid+k-target, lo=2 |
| 2 | 3 | 2 | target-vals[2]=0.71 vs vals[4]-target=1.29 | not >, hi=2 |
| 2 | 2 | - | - | window starts at 2: [3,4] |

**python**

```python
def closest_k_values(root, target, k):
    values = []
    def inorder(node):
        if node:
            inorder(node.left); values.append(node.val); inorder(node.right)
    inorder(root)                                          # flatten to sorted values

    lo, hi = 0, len(values) - k
    while lo < hi:
        mid = (lo + hi) // 2
        if target - values[mid] > values[mid + k] - target:    # left edge farther than right edge dropped
            lo = mid + 1
        else:
            hi = mid
    return values[lo:lo + k]
```

**java**

```java
import java.util.*;

public class Main {
    static List<Integer> vals = new ArrayList<>();
    static void inorder(TreeNode node) {
        if (node == null) return;
        inorder(node.left); vals.add(node.val); inorder(node.right);
    }
    static List<Integer> closestKValues(TreeNode root, double target, int k) {
        inorder(root);                                          // flatten to sorted values
        int lo = 0, hi = vals.size() - k;
        while (lo < hi) {
            int mid = (lo + hi) / 2;
            if (target - vals.get(mid) > vals.get(mid + k) - target) lo = mid + 1;
            else hi = mid;
        }
        return vals.subList(lo, lo + k);
    }
}
```

**cpp**

```cpp
vector<int> vals;
void inorder(TreeNode* node) {
    if (!node) return;
    inorder(node->left); vals.push_back(node->val); inorder(node->right);
}
vector<int> closestKValues(TreeNode* root, double target, int k) {
    inorder(root);                                              // flatten to sorted values
    int lo = 0, hi = vals.size() - k;
    while (lo < hi) {
        int mid = (lo + hi) / 2;
        if (target - vals[mid] > vals[mid + k] - target) lo = mid + 1;
        else hi = mid;
    }
    return vector<int>(vals.begin() + lo, vals.begin() + lo + k);
}
```

### Why This Works

In-order traversal correctly produces the sorted values regardless of tree shape, and once sorted, the k closest values to target form a contiguous window, exactly as in Find K Closest Elements, findable via the same binary search on the window's starting index.

> **Time and Space Complexity**
> 
> **Time:** O(n) for the traversal, O(log(n-k)) for the binary search.  
> **Space:** O(n) for the values array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Sort by distance | O(n log n) | O(n) | Correct, but ignores the sorted in-order property. |
| In-order flatten, binary search window | O(n + log(n-k)) | O(n) | The expected, efficient solution. |

---

## 11. Key Takeaways

Closest Binary Search Tree Value II is a clean reduction: flatten via in-order traversal, then directly apply the Find K Closest Elements binary search technique.

### Common Mistakes

- Sorting by distance instead of recognizing the sorted-window structure, missing the faster binary search approach.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| k equals the total number of nodes | Returns all values. |
| target exactly matches an existing value | That value and its nearest neighbors form the window. |

### Interview Tips

Explicitly stating "flatten via in-order traversal, this becomes exactly Find K Closest Elements" demonstrates strong problem-reduction skills.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"k closest values to a target, in a BST"**, think: flatten via in-order traversal, apply the Find K Closest Elements binary search.

### Interview Follow-up Questions

- How would you solve this using two stacks (predecessor/successor pointers) without flattening the whole tree, for O(k + log n) instead?

### Pattern Connections

- Find K Closest Elements, the exact technique this problem reduces to.

> **Complexity Summary**
> 
> Sorting by distance costs O(n log n) time; the in-order-flatten-plus-binary-search approach costs O(n + log(n-k)) time, both using O(n) space.

---

## 12. Final Summary

- **Pattern:** flatten via in-order traversal, then apply the Find K Closest Elements binary search technique.
- **Core Idea:** the k closest values to a target in a sorted array always form a contiguous window, found via binary search on the window's start.
- **Time:** O(n log n) for sorting by distance, O(n + log(n-k)) for the optimized approach.
- **Space:** O(n) for both.
- **Most Important Observation:** in-order traversal reduces this BST problem directly to the classic Find K Closest Elements problem.
- **Interview Difficulty:** a satisfying reduction problem connecting BST traversal to a previously-seen binary search technique.
- **One line memory trick:** in-order flatten, then Find K Closest Elements binary search.

---

# Practice in the code editor

## Problem

Given the root of a binary search tree, a target value, and an integer k, return the k values in the BST that are closest to the target.

A value v is closer to the target than a value w if |v - target| < |w - target|. The target is a real number and may have a fractional part.

You are guaranteed to have only one unique set of k values in the BST that are closest to the target, so there are no ties that would change which values are chosen.

LeetCode allows the answer in any order. This judge asks for one fixed order: print the chosen values sorted in ascending order.

Follow up: assume that the BST is balanced. Could you solve it in less than O(n) runtime (where n is the total number of nodes)?

Input format: the first line contains n, the number of entries in the level order list. The second line contains the n level order entries of the tree separated by spaces, where null marks a missing child. The third line contains the target (a decimal number) and k, separated by a space.

Output format: print the k closest values in ascending order, separated by spaces, on one line.

## Examples

**Example 1**

```
Input:  root = [4,2,5,1,3], target = 3.714286, k = 2
Output: [3,4]
```

The distances to the target are 4: 0.285714, 3: 0.714286, 5: 1.285714, 2: 1.714286 and 1: 2.714286. The two closest values are 4 and 3, printed in ascending order as 3 4.

## Constraints

- `The number of nodes in the tree is n.`
- `1 <= k <= n <= 10^4`
- `0 <= Node.val <= 10^9`
- `-10^9 <= target <= 10^9`

## Hints

<details><summary>Hint 1</summary>

In-order traversal gives sorted values.

</details>

<details><summary>Hint 2</summary>

The k closest values form a contiguous window in this sorted array.

</details>

<details><summary>Hint 3</summary>

Binary search for the window's starting index, same as Find K Closest Elements.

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
5
4 2 5 1 3
3.714286 2
```

Expected output:

```
3 4
```

