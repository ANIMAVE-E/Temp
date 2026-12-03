# Serialize and Deserialize Binary Tree

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: tree, design, dfs · Category: Binary Tree

> Brute force to optimized: level-order encoding without markers versus preorder encoding with explicit null markers.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/serialize-and-deserialize-binary-tree  
Code editor: https://algorithmxlr8.io/solve-dsa/serialize-and-deserialize-binary-tree

## 1. Problem Statement

**Problem Summary:** Design an algorithm to serialize a binary tree into a string, and deserialize that string back into the exact original tree structure and values.

![](../images/serialize-and-deserialize-binary-tree/1785431076164-25016004.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| serialize(root) | Encodes the tree into a string |
| deserialize(data) | Rebuilds the exact original tree from that string |
| Key Insight | A preorder traversal with explicit markers for missing children uniquely encodes both shape and values, with no ambiguity |
| Constraints | Up to 10^4 nodes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Encode a tree so it can be perfectly reconstructed" | A traversal order that visits a node before its children (preorder), combined with explicit markers for missing children, avoids ambiguity entirely |
| "Rebuild the tree from the encoded string" | Deserializing by consuming tokens in the SAME order they were produced naturally reconstructs the recursive structure |

---

## 3. Understand the Problem

Encoding only the non-null node values (like a plain level-order list without markers) is ambiguous, since different tree shapes can produce the same sequence of values. Explicitly recording a marker (like the string "null") for every missing child, in a PREORDER traversal (root, then left, then right), uniquely captures both the tree's shape and its values, since a node is always recorded before its children, letting deserialize consume tokens in that exact same order to rebuild the structure recursively.

> **Analogy: Writing Down Assembly Instructions That Include Explicit "No Part Here" Markers**
> 
> Picture writing assembly instructions for a branching structure, always describing a piece before its two possible attachments, and explicitly writing "nothing here" whenever an attachment point is empty, rather than silently skipping it. Following the instructions in the same written order perfectly reconstructs the original structure, with no guessing needed.

![](../images/serialize-and-deserialize-binary-tree/1785431078128-698142882.png)

*Preorder traversal with explicit null markers uniquely encodes both shape and values*

---

## 4. Understand with Examples

### Example: tree = [1, 2, 3, null, null, 4, 5]

Serialized: "1,2,null,null,3,4,null,null,5,null,null". Deserializing this string and re-serializing it gives back "1,2,null,null,3,4,null,null,5,null,null", confirming a perfect round trip.

### Example: empty tree

Serialized: "null".

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Encoding only non-null values (without markers) is ambiguous, since multiple different tree shapes can share the same sequence of visited values.  
>   
> Observation 2: Explicitly writing a marker for every missing (null) child, at exactly the point it would have been visited during a normal traversal, removes this ambiguity completely.  
>   
> Observation 3: A PREORDER traversal (visit the node itself, then recurse left, then recurse right) is convenient because it visits a node BEFORE its children, matching the natural order in which deserialize needs to reconstruct nodes (create the current node first, then recursively build its children).  
>   
> Observation 4: Deserializing simply consumes tokens one at a time, in the exact same preorder sequence they were written: reading "null" means this position is empty (return null immediately), otherwise create a node with this value and RECURSIVELY consume tokens to build its left child, then its right child.

This leads to serializing via preorder traversal with explicit null markers, and deserializing by consuming tokens in that same recursive preorder order.

---

## 6. Brute Force Solution

Conceptually, encode the tree using level order (BFS) without explicit markers for deeper missing nodes, relying on careful index arithmetic (like a complete binary tree's array representation) to reconstruct it, which becomes complicated or ambiguous for trees that are not nearly complete.

**python**

```python
# Conceptually: encode using level order (BFS), listing only non-null
# values without explicit markers for every missing position, similar to
# a complete binary tree's array representation. This works cleanly only
# for complete or near-complete trees; for general, sparse trees, this
# encoding becomes ambiguous or requires complex index bookkeeping to
# correctly place children at their intended positions.
```

**java**

```java
// Conceptually: encode using level order (BFS) without explicit markers
// for every missing position, relying on index arithmetic similar to a
// complete binary tree's array form. This is ambiguous or overly complex
// for general, sparse tree shapes.
```

### Why the code is written this way

- Level-order encoding without explicit null markers works cleanly for complete binary trees, following the well-known 2i+1/2i+2 child index pattern.
- This becomes ambiguous or requires complicated bookkeeping for arbitrary, sparse tree shapes, since missing positions are not explicitly marked; a preorder encoding WITH explicit null markers avoids this issue entirely, for any tree shape.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n) for a complete tree, but the encoding size can be much larger (or ambiguous) for sparse, unbalanced trees.  
> **Space:** Depends heavily on tree shape, potentially wasteful for sparse trees.

**Limitation:** a preorder encoding with explicit null markers has size directly proportional to the actual number of nodes, regardless of tree shape, and is never ambiguous.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> For serialize: perform a preorder DFS, appending the current node's value to a list (or the literal string "null" for a missing child), then recursing into the left child, then the right child. Join the list with a separator (like a comma) into the final string. For deserialize: split the string back into tokens by that same separator, then recursively consume tokens one at a time: if the current token is "null", return null immediately (consuming just that one token); otherwise, create a node with the token's value, then recursively consume further tokens to build its left child, then its right child.

Serialize via preorder DFS with explicit null markers; deserialize by recursively consuming tokens in that same preorder order.

---

## 9. Optimized Solution

### Dry run for tree = [1, 2, 3, null, null, 4, 5]

| Step | Action |
|---|---|
| Serialize | Preorder DFS produces: "1,2,null,null,3,4,null,null,5,null,null" |
| Deserialize | Consume "1" (create root), recurse left: consume "2" then "null","null" (leaf), recurse right: consume "3" then "4","null","null" and "5","null","null" |

**python**

```python
def serialize(root):
    result = []
    def dfs(node):
        if node is None:
            result.append('null')                        # explicit marker for a missing child
            return
        result.append(str(node.val))
        dfs(node.left)
        dfs(node.right)
    dfs(root)
    return ','.join(result)

def deserialize(data):
    values = iter(data.split(','))
    def build():
        token = next(values)
        if token == 'null':
            return None
        node = TreeNode(int(token))
        node.left = build()                                  # consume tokens in the SAME preorder sequence
        node.right = build()
        return node
    return build()
```

**java**

```java
public class Main {
    public static String serialize(TreeNode root) {
        StringBuilder sb = new StringBuilder();
        dfs(root, sb);
        return sb.toString();
    }

    static void dfs(TreeNode node, StringBuilder sb) {
        if (node == null) { sb.append("null,"); return; }        // explicit marker for a missing child
        sb.append(node.val).append(",");
        dfs(node.left, sb);
        dfs(node.right, sb);
    }

    static int idx;
    public static TreeNode deserialize(String data) {
        String[] tokens = data.split(",");
        idx = 0;
        return build(tokens);
    }

    static TreeNode build(String[] tokens) {
        String token = tokens[idx++];
        if (token.equals("null")) return null;
        TreeNode node = new TreeNode(Integer.parseInt(token));
        node.left = build(tokens);                                  // consume tokens in the SAME preorder sequence
        node.right = build(tokens);
        return node;
    }
}
```

**cpp**

```cpp
string serialize(TreeNode* root) {
    string result;
    function<void(TreeNode*)> dfs = [&](TreeNode* node) {
        if (!node) { result += "null,"; return; }               // explicit marker for a missing child
        result += to_string(node->val) + ",";
        dfs(node->left);
        dfs(node->right);
    };
    dfs(root);
    return result;
}

TreeNode* deserialize(string data) {
    stringstream ss(data);
    string token;
    vector<string> tokens;
    while (getline(ss, token, ',')) tokens.push_back(token);
    int idx = 0;
    function<TreeNode*()> build = [&]() -> TreeNode* {
        string token = tokens[idx++];
        if (token == "null") return nullptr;
        TreeNode* node = new TreeNode(stoi(token));
        node->left = build();                                       // consume tokens in the SAME preorder sequence
        node->right = build();
        return node;
    };
    return build();
}
```

### Why This Works

Because serialize records a node (or an explicit null marker) BEFORE recursing into its children, and deserialize consumes tokens in that EXACT same order, reconstructing a node then immediately recursively building its left and right children, the two processes mirror each other perfectly: every token produced during serialization corresponds to exactly one consumption step during deserialization, correctly and unambiguously rebuilding the original tree's shape and values.

> **Time and Space Complexity**
> 
> **Time:** O(n) for both serialize and deserialize.  
> **Space:** O(n) for the encoded string and the reconstructed tree.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Level order without explicit null markers | O(n) for complete trees, ambiguous/complex otherwise | Depends on tree shape | Works only for complete or near-complete trees. |
| Preorder with explicit null markers | O(n) | O(n) | The expected, general-purpose solution. |

---

## 11. Key Takeaways

Serialize and Deserialize Binary Tree is the foundational tree-encoding problem: explicit null markers in a preorder traversal remove all ambiguity, working correctly for ANY tree shape.

### Common Mistakes

- Omitting explicit markers for missing children, which works only for complete or near-complete trees and becomes ambiguous or broken for general, sparse shapes.
- Using a traversal order (like inorder alone) that does not visit a node strictly before its children, making straightforward recursive reconstruction impossible.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| An empty tree | Serializes to just a single "null" marker, and deserializes back to an empty tree. |
| A tree with negative or multi-digit values | The comma separator correctly disambiguates individual value tokens. |

### Interview Tips

Explicitly stating "preorder visits a node before its children, matching exactly how deserialize needs to reconstruct them" demonstrates why this particular traversal order is the natural choice.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"encode a tree so it can be perfectly reconstructed later"**, think: preorder traversal with explicit null markers, deserialized by consuming tokens in that same order.

### Interview Follow-up Questions

- How would you make the serialized encoding more compact, for instance using a more efficient marker or binary encoding instead of comma-separated text?

### Pattern Connections

- Construct Binary Tree from Preorder and Inorder Traversal, another problem centered on reconstructing a tree from traversal information.

> **Complexity Summary**
> 
> The level-order-without-markers approach only works cleanly for complete trees; the preorder-with-null-markers approach costs O(n) and works correctly for any tree shape, the standard general-purpose solution.

---

## 12. Final Summary

- **Pattern:** preorder traversal with explicit markers for missing children, for unambiguous encoding and decoding.
- **Core Idea:** serialize records a node before its children; deserialize consumes tokens in that exact same order to reconstruct recursively.
- **Time:** O(n) for both serialize and deserialize.
- **Space:** O(n) for the encoded string and reconstructed tree.
- **Most Important Observation:** explicit null markers remove all ambiguity, working correctly for any tree shape, not just complete ones.
- **Interview Difficulty:** a classic, frequently asked hard design problem.
- **One line memory trick:** preorder plus null markers, decoded in the same order.

---

# Practice in the code editor

## Problem

Serialization is the process of converting a data structure or object into a sequence of bits so that it can be stored in a file or memory buffer, or transmitted across a network connection link to be reconstructed later in the same or another computer environment.

Design an algorithm to serialize and deserialize a binary tree. Serializing turns a tree into a string, and deserializing must turn that string back into exactly the original tree structure. On LeetCode any encoding is accepted as long as the round trip works. On this judge the encoding is fixed so that the output can be compared exactly.

Serialize the tree with a preorder traversal (the node first, then its left subtree, then its right subtree), writing tokens as follows:
- A node is written as its value.
- A missing child (an empty subtree) is written as the marker null.
- All tokens are joined with commas, with no spaces.

So a leaf with value v is written as v,null,null, and every node contributes its value followed by the encodings of its two subtrees. The null markers show exactly where each subtree ends, which is why this string is enough for a deserialize function to rebuild the same tree. An empty tree is encoded as the single token null.

Input format: A single line containing the tree in level order (the LeetCode array form), with values separated by spaces and the word null standing for a missing node.

Output format: Print the serialized string of the tree on one line: the comma separated preorder sequence with a null marker for every missing child, as described above.

## Examples

**Example 1**

```
Input:  root = [1,2,3,null,null,4,5]
Output: 1,2,null,null,3,4,null,null,5,null,null
```

The root is 1 with left child 2 and right child 3, and node 3 has children 4 and 5. Preorder visits 1, then the subtree of 2, which is a leaf and is written 2,null,null, then the subtree of 3, which is written 3 followed by 4,null,null and 5,null,null.

## Constraints

- `The number of nodes in the tree is in the range [0, 10^4]`
- `-1000 <= Node.val <= 1000`

## Hints

<details><summary>Hint 1</summary>

Use preorder: visit the node before its children.

</details>

<details><summary>Hint 2</summary>

Write an explicit marker (like "null") for every missing child.

</details>

<details><summary>Hint 3</summary>

Deserialize by consuming tokens in that same recursive preorder order.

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
1 2 3 null null 4 5
```

Expected output:

```
1,2,null,null,3,4,null,null,5,null,null
```

