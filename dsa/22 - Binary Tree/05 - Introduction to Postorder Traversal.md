# Introduction to Postorder Traversal

*Binary Tree › Postorder Traversal*

Source: https://algorithmxlr8.io/dsa-topic/binary-tree-postorder

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/binary-tree-postorder-758665115c6c79a1038a.mp4)

[![Video lesson](images/binary-tree-postorder/video-poster.webp)](https://media.algorithmxlr8.io/dsa/binary-tree-postorder-758665115c6c79a1038a.mp4)

## Introduction

**Postorder traversal** is a way to visit every node of a binary tree in the order **Left → Right → Root**. A node is visited only after its whole left part and its whole right part are done.

Think of a manager who needs a report from two team leads. Each team lead first collects reports from their own people. The manager writes the final report last, once both team leads have handed theirs in.

Many tree questions work the same way. To find the height of a node you first need the heights of its children. Interviewers ask such questions often, and postorder is the pattern behind them.

By the end you will be able to write postorder with recursion or with a stack, and use it to solve bottom up tree problems.

![Binary tree with root 1, children 2 and 3, and leaves 4, 5, 6 and 7. Node 4 is visited first and node 1 last](images/binary-tree-postorder/01-overview-59e1a805.png)

*Postorder visits 4, 5, 2, 6, 7, 3, 1. The root comes last.*

## 1. The Problem It Solves

A **binary tree** is a tree where each node has at most two children, called left and right. We will use one tree through the whole doc.

Node 1 is the **root**, the node at the top. Its **children** are 2 and 3. Node 2 has children 4 and 5. Node 3 has children 6 and 7. The link between a parent and a child is an **edge**.

A node with no children is a **leaf**. Here 4, 5, 6 and 7 are leaves. A node together with everything below it is a **subtree**. The left subtree of 1 holds 2, 4 and 5.

Now the problem. Find the **height** of every node. The height of a node is the number of edges on the longest path from it down to a leaf. A leaf has height 0.

### The Naive Way

The first idea is to treat each node on its own. For each node we start a fresh walk over its whole subtree and look for the deepest leaf.

| Node | Nodes walked | Visits |
|---|---|---|
| 1 | 1, 2, 3, 4, 5, 6, 7 | 7 |
| 2 | 2, 4, 5 | 3 |
| 3 | 3, 6, 7 | 3 |
| 4, 5, 6, 7 | only itself | 1 each, 4 in total |
| **Total** |  | **17** |

![Height of node 1 walks 7 nodes. Nodes 2 and 3 walk 3 each and the 4 leaves walk 1 each, for 17 visits](images/binary-tree-postorder/02-naive-e36e31c1.png)

*The naive way walks the same nodes again and again.*

### Why the Naive Way Is Slow

Node 4 was visited three times. Once for itself, once for node 2 and once for node 1. The deeper a node sits, the more often it is walked again.

In the worst case the tree is a single chain of n nodes. Then the walks cost n + (n − 1) + ... + 1 = n(n + 1) / 2 visits. That is **O(n²)**. For a chain of 1,000 nodes it is 500,500 visits.

The waste is easy to see. Node 2 already walked 4 and 5. Node 1 then walks them again instead of simply asking node 2 for its answer.

## 2. The Core Idea

Let every node ask its children first. Node 2 asks 4 and 5 for their heights and gets 0 and 0. Its own height is then 1 + max(0, 0) = 1.

Node 3 gets 1 in the same way. Node 1 asks 2 and 3, gets 1 and 1, and its height is 1 + max(1, 1) = 2. Nobody walks a subtree twice.

For this to work a node must be handled **after** both its children. That order is exactly postorder. "Post" means after. The root of each subtree comes after its two subtrees.

![If the node is null return. Otherwise run postorder on the left subtree, then on the right subtree, then visit the node](images/binary-tree-postorder/03-core-idea-0f3a503c.png)

*The visit line comes last, after both recursive calls.*

> 💡 **Postorder = Left → Right → Root.** Finish both subtrees completely, then visit the node.

Why does every node see finished children? The rule is applied at every node, not only at the root. So before a node is visited its children were visited. Before them their own children were visited.

Each node is now visited once. The 17 visits drop to 7. A chain of 1,000 nodes needs only 1,000 visits.

## 3. How It Works

In code the rule becomes a **recursive** function. That is a function that calls itself on a smaller part of the problem. `postorder(node)` does these three things in order.

- Call `postorder(node.left)` to finish the whole left subtree.
- Call `postorder(node.right)` to finish the whole right subtree.
- Visit the node. Here visiting means adding its value to `result`.

The **base case** stops the recursion. If the node is `null`, meaning there is no node at that spot, the function returns at once.

![Left subtree 4, 5, 2 is finished first, then the right subtree 6, 7, 3, and finally the root 1](images/binary-tree-postorder/04-subtrees-4e071ac7.png)

*Each subtree is finished completely before the root is visited.*

### The Call Stack

When a function calls another function, the first one pauses. The computer keeps the paused calls on the **call stack**. The newest call sits on top and finishes first.

While `postorder(4)` runs, both `postorder(2)` and `postorder(1)` are paused. Each one is waiting for its left call to return. They visit their own node much later.

![Call stack with postorder(4) on top running now. Below it postorder(2) and postorder(1) wait for their left calls](images/binary-tree-postorder/05-call-stack-caef7d5c.png)

*A parent stays paused on the stack until both its children are done.*

### Three Orders One Line Apart

**Preorder** visits Root → Left → Right. **Inorder** visits Left → Root → Right. All three use the same two recursive calls.

| Order | Rule | Our tree |
|---|---|---|
| Preorder | Root → Left → Right | 1, 2, 4, 5, 3, 6, 7 |
| Inorder | Left → Root → Right | 4, 2, 5, 1, 6, 3, 7 |
| **Postorder** | Left → Right → Root | **4, 5, 2, 6, 7, 3, 1** |

> **Note:** The only difference is where the visit line sits. Put it first for preorder, in the middle for inorder and last for postorder.

## 4. Step by Step Example

Let us run `postorder(1)` on our tree. `result` starts empty. A node counts as **visited** when its value is added to `result`.

### Go Down the Left Side

We start at 1. Postorder cannot visit 1 yet, so it goes to the left child 2. Node 2 cannot be visited yet either. It goes left to 4.

Node 4 is a leaf. Both its children are null and return at once. So 4 is visited first and `result = [4]`.

![Tree with node 4 visited first while nodes 1 and 2 wait](images/binary-tree-postorder/06-dry-first-a440845a.png)

*4 is the first node visited while 1 and 2 wait.*

### Finish the Left Subtree

Back at 2 we go right to 5. It is also a leaf, so we visit it. Now `result = [4, 5]`.

Both subtrees of 2 are done. Only now do we visit 2. Now `result = [4, 5, 2]`.

![Nodes 4 and 5 are done and node 2 is visited. The result is 4, 5, 2](images/binary-tree-postorder/07-dry-left-1cf09b42.png)

*Node 2 is visited only after 4 and 5.*

### Finish the Right Subtree

Back at 1 the left subtree is complete. We go right to 3 and the same pattern repeats. Visit 6, then 7, then 3. Now `result = [4, 5, 2, 6, 7, 3]`.

![Left subtree done and nodes 6, 7 and 3 visited. The result is 4, 5, 2, 6, 7, 3](images/binary-tree-postorder/08-dry-right-0a08de5f.png)

*Node 3 waits for 6 and 7 just like 2 waited for 4 and 5.*

### Visit the Root Last

Both subtrees of 1 are done. We visit 1 and the traversal ends.

![All nodes done with the root 1 visited last. The result is 4, 5, 2, 6, 7, 3, 1](images/binary-tree-postorder/09-dry-final-90c389f6.png)

*The root is always the last node visited.*

| Step | Node | What happens | result |
|---|---|---|---|
| 1 | 1 | Not ready. Go left to 2 | empty |
| 2 | 2 | Not ready. Go left to 4 | empty |
| 3 | 4 | Leaf. Visit 4 | 4 |
| 4 | 5 | Back at 2, go right. Leaf. Visit 5 | 4, 5 |
| 5 | 2 | Both subtrees done. Visit 2 | 4, 5, 2 |
| 6 | 3 | Back at 1, go right to 3. Not ready | 4, 5, 2 |
| 7 | 6 | Leaf. Visit 6 | 4, 5, 2, 6 |
| 8 | 7 | Back at 3, go right. Leaf. Visit 7 | 4, 5, 2, 6, 7 |
| 9 | 3 | Both subtrees done. Visit 3 | 4, 5, 2, 6, 7, 3 |
| 10 | 1 | Both subtrees done. Visit 1 | **4, 5, 2, 6, 7, 3, 1** |

The final answer is **4, 5, 2, 6, 7, 3, 1**. Each node was visited exactly once. The root came last, as postorder promises.

## 5. Iterative Postorder

Recursion uses the call stack for us. A very deep tree can overflow that stack. So interviewers often ask for a version with our own **stack**, a list where the last item pushed is the first item popped.

Iterative postorder is the trickiest of the three orders. A node must wait until both children are done, and a plain stack does not remember that. There is a neat way around it.

### The Reverse Trick

Preorder with a stack is easy. Pop a node and collect it. Then push its children. If we push the left child before the right child, the order becomes Root → Right → Left.

Read Root → Right → Left backwards and you get Left → Right → Root. That is postorder. So we collect in Root → Right → Left order and reverse the list once at the end.

![Preorder Root → Left → Right becomes Root → Right → Left after swapping the pushes. Reversing it gives postorder Left → Right → Root](images/binary-tree-postorder/10-reverse-trick-9e6a9485.png)

*Swap the pushes, then reverse the list.*

Why push left before right? A stack pops the last item first. Pushing left first means right is popped first, which gives Root → Right → Left.

![After popping 1, node 2 is pushed first and node 3 last. Node 3 is on top and pops next](images/binary-tree-postorder/11-stack-push-c61cd36c.png)

*Left is pushed first, so right pops first.*

### Dry Run With the Stack

The stack starts as [1] and the collected list is empty. The top of the stack is on the right.

| Step | Pop | Push | Stack after | Collected |
|---|---|---|---|---|
| 1 | 1 | 2, 3 | [2, 3] | 1 |
| 2 | 3 | 6, 7 | [2, 6, 7] | 1, 3 |
| 3 | 7 | none | [2, 6] | 1, 3, 7 |
| 4 | 6 | none | [2] | 1, 3, 7, 6 |
| 5 | 2 | 4, 5 | [4, 5] | 1, 3, 7, 6, 2 |
| 6 | 5 | none | [4] | 1, 3, 7, 6, 2, 5 |
| 7 | 4 | none | [ ] empty | 1, 3, 7, 6, 2, 5, 4 |

The stack is empty, so the loop stops. The collected list is 1, 3, 7, 6, 2, 5, 4. Reversed it becomes **4, 5, 2, 6, 7, 3, 1**. That is the same answer as the recursion.

![Collected list 1 3 7 6 2 5 4 reversed into postorder 4 5 2 6 7 3 1](images/binary-tree-postorder/12-reverse-list-489f0ac6.png)

*One reverse at the end turns the collected list into postorder.*

> **Note:** The reverse trick gives the right order, but it does not handle a node after its children. Node 1 is collected first. When a parent truly needs its children finished first, use recursion or a one stack version that remembers the last visited node.

## 6. Computing Answers Bottom Up

Printing values is only the start. The real strength of postorder is that a node can use the answers its children return. Answers flow from the leaves up to the root. We call this **bottom up**.

### Height of Every Node

`height(node)` first gets `leftHeight` and `rightHeight` from the two children. Then it returns `1 + max(leftHeight, rightHeight)`. Two calls first and the work last. That is postorder.

A null child returns −1. This makes a leaf come out right: 1 + max(−1, −1) = 0. Here height counts edges. Some books count nodes instead and return 0 for null.

| Node | leftHeight | rightHeight | height |
|---|---|---|---|
| 4 | −1 | −1 | 0 |
| 5 | −1 | −1 | 0 |
| 2 | 0 | 0 | 1 |
| 6 | −1 | −1 | 0 |
| 7 | −1 | −1 | 0 |
| 3 | 0 | 0 | 1 |
| 1 | 1 | 1 | **2** |

The rows are in the order the answers are computed. That order is exactly the postorder 4, 5, 2, 6, 7, 3, 1. The height of the tree is the height of the root, which is **2**.

![Tree with heights. Leaves 4, 5, 6 and 7 have height 0. Nodes 2 and 3 have height 1 and the root 1 has height 2](images/binary-tree-postorder/13-heights-db174dfb.png)

*Each height is 1 more than the taller child.*

> 💡 **Bottom up template:** get the answer from the left child and the answer from the right child. Then combine them at the node and return the result.

### Other Bottom Up Answers

- **Size of a subtree**: size = left size + right size + 1. For node 2 that is 1 + 1 + 1 = 3.
- **Balanced check**: a tree is **balanced** when the two subtree heights differ by at most 1 at every node. Each node compares the heights its children return.
- **Diameter**: the longest path between any two nodes. The longest path through a node has leftHeight + rightHeight + 2 edges. At the root of our tree it is 1 + 1 + 2 = 4 edges, from 4 up to 1 and down to 6.
- **Deleting a tree**: free both children before the parent. If the parent is freed first, the links to its children are lost.

## 7. Code Implementation

The program has three functions. `postorder` fills `result` with the recursive traversal. `postorderIterative` uses one stack and the reverse trick. `height` returns the height of a node with null counted as −1.

The `main` function builds the tree from the dry run. It prints both traversals and then the height of the root. The expected output is `4 5 2 6 7 3 1` twice and then `2`.

C# uses PascalCase names. Python uses snake_case names such as `postorder_iterative` and `left_height`.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <stack>
#include <algorithm>
using namespace std;

struct TreeNode {
    int val;
    TreeNode* left;
    TreeNode* right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

void postorder(TreeNode* root, vector<int>& result) {
    if (!root) return;
    postorder(root->left, result);
    postorder(root->right, result);
    result.push_back(root->val);
}

vector<int> postorderIterative(TreeNode* root) {
    vector<int> result;
    if (!root) return result;
    stack<TreeNode*> st;
    st.push(root);
    while (!st.empty()) {
        TreeNode* node = st.top();
        st.pop();
        result.push_back(node->val);
        if (node->left) st.push(node->left);
        if (node->right) st.push(node->right);
    }
    reverse(result.begin(), result.end());
    return result;
}

int height(TreeNode* root) {
    if (!root) return -1;
    int leftHeight = height(root->left);
    int rightHeight = height(root->right);
    return 1 + max(leftHeight, rightHeight);
}

void printList(const vector<int>& values) {
    for (size_t i = 0; i < values.size(); i++) {
        if (i > 0) cout << " ";
        cout << values[i];
    }
    cout << endl;
}

int main() {
    TreeNode* root = new TreeNode(1);
    root->left = new TreeNode(2);
    root->right = new TreeNode(3);
    root->left->left = new TreeNode(4);
    root->left->right = new TreeNode(5);
    root->right->left = new TreeNode(6);
    root->right->right = new TreeNode(7);

    vector<int> result;
    postorder(root, result);
    printList(result);
    printList(postorderIterative(root));
    cout << height(root) << endl;
    return 0;
}

```

**java**

```java
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Deque;
import java.util.List;

public class Main {
    static class TreeNode {
        int val;
        TreeNode left;
        TreeNode right;

        TreeNode(int val) {
            this.val = val;
        }
    }

    static void postorder(TreeNode root, List<Integer> result) {
        if (root == null) return;
        postorder(root.left, result);
        postorder(root.right, result);
        result.add(root.val);
    }

    static List<Integer> postorderIterative(TreeNode root) {
        List<Integer> result = new ArrayList<>();
        if (root == null) return result;
        Deque<TreeNode> st = new ArrayDeque<>();
        st.push(root);
        while (!st.isEmpty()) {
            TreeNode node = st.pop();
            result.add(node.val);
            if (node.left != null) st.push(node.left);
            if (node.right != null) st.push(node.right);
        }
        Collections.reverse(result);
        return result;
    }

    static int height(TreeNode root) {
        if (root == null) return -1;
        int leftHeight = height(root.left);
        int rightHeight = height(root.right);
        return 1 + Math.max(leftHeight, rightHeight);
    }

    static void printList(List<Integer> values) {
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < values.size(); i++) {
            if (i > 0) sb.append(" ");
            sb.append(values.get(i));
        }
        System.out.println(sb);
    }

    public static void main(String[] args) {
        TreeNode root = new TreeNode(1);
        root.left = new TreeNode(2);
        root.right = new TreeNode(3);
        root.left.left = new TreeNode(4);
        root.left.right = new TreeNode(5);
        root.right.left = new TreeNode(6);
        root.right.right = new TreeNode(7);

        List<Integer> result = new ArrayList<>();
        postorder(root, result);
        printList(result);
        printList(postorderIterative(root));
        System.out.println(height(root));
    }
}

```

**python**

```python
class TreeNode:
    def __init__(self, val):
        self.val = val
        self.left = None
        self.right = None


def postorder(root, result):
    if root is None:
        return
    postorder(root.left, result)
    postorder(root.right, result)
    result.append(root.val)


def postorder_iterative(root):
    result = []
    if root is None:
        return result
    stack = [root]
    while stack:
        node = stack.pop()
        result.append(node.val)
        if node.left:
            stack.append(node.left)
        if node.right:
            stack.append(node.right)
    result.reverse()
    return result


def height(root):
    if root is None:
        return -1
    left_height = height(root.left)
    right_height = height(root.right)
    return 1 + max(left_height, right_height)


if __name__ == "__main__":
    root = TreeNode(1)
    root.left = TreeNode(2)
    root.right = TreeNode(3)
    root.left.left = TreeNode(4)
    root.left.right = TreeNode(5)
    root.right.left = TreeNode(6)
    root.right.right = TreeNode(7)

    result = []
    postorder(root, result)
    print(" ".join(map(str, result)))
    print(" ".join(map(str, postorder_iterative(root))))
    print(height(root))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class TreeNode
{
    public int Val;
    public TreeNode Left;
    public TreeNode Right;

    public TreeNode(int val)
    {
        Val = val;
    }
}

public class Program
{
    static void Postorder(TreeNode root, List<int> result)
    {
        if (root == null) return;
        Postorder(root.Left, result);
        Postorder(root.Right, result);
        result.Add(root.Val);
    }

    static List<int> PostorderIterative(TreeNode root)
    {
        List<int> result = new List<int>();
        if (root == null) return result;
        Stack<TreeNode> st = new Stack<TreeNode>();
        st.Push(root);
        while (st.Count > 0)
        {
            TreeNode node = st.Pop();
            result.Add(node.Val);
            if (node.Left != null) st.Push(node.Left);
            if (node.Right != null) st.Push(node.Right);
        }
        result.Reverse();
        return result;
    }

    static int Height(TreeNode root)
    {
        if (root == null) return -1;
        int leftHeight = Height(root.Left);
        int rightHeight = Height(root.Right);
        return 1 + Math.Max(leftHeight, rightHeight);
    }

    static void Main()
    {
        TreeNode root = new TreeNode(1);
        root.Left = new TreeNode(2);
        root.Right = new TreeNode(3);
        root.Left.Left = new TreeNode(4);
        root.Left.Right = new TreeNode(5);
        root.Right.Left = new TreeNode(6);
        root.Right.Right = new TreeNode(7);

        List<int> result = new List<int>();
        Postorder(root, result);
        Console.WriteLine(string.Join(" ", result));
        Console.WriteLine(string.Join(" ", PostorderIterative(root)));
        Console.WriteLine(Height(root));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"strconv"
	"strings"
)

type TreeNode struct {
	Val   int
	Left  *TreeNode
	Right *TreeNode
}

func postorder(root *TreeNode, result *[]int) {
	if root == nil {
		return
	}
	postorder(root.Left, result)
	postorder(root.Right, result)
	*result = append(*result, root.Val)
}

func postorderIterative(root *TreeNode) []int {
	result := []int{}
	if root == nil {
		return result
	}
	st := []*TreeNode{root}
	for len(st) > 0 {
		node := st[len(st)-1]
		st = st[:len(st)-1]
		result = append(result, node.Val)
		if node.Left != nil {
			st = append(st, node.Left)
		}
		if node.Right != nil {
			st = append(st, node.Right)
		}
	}
	for i, j := 0, len(result)-1; i < j; i, j = i+1, j-1 {
		result[i], result[j] = result[j], result[i]
	}
	return result
}

func height(root *TreeNode) int {
	if root == nil {
		return -1
	}
	leftHeight := height(root.Left)
	rightHeight := height(root.Right)
	if leftHeight > rightHeight {
		return 1 + leftHeight
	}
	return 1 + rightHeight
}

func printList(values []int) {
	parts := make([]string, len(values))
	for i, v := range values {
		parts[i] = strconv.Itoa(v)
	}
	fmt.Println(strings.Join(parts, " "))
}

func main() {
	root := &TreeNode{Val: 1}
	root.Left = &TreeNode{Val: 2}
	root.Right = &TreeNode{Val: 3}
	root.Left.Left = &TreeNode{Val: 4}
	root.Left.Right = &TreeNode{Val: 5}
	root.Right.Left = &TreeNode{Val: 6}
	root.Right.Right = &TreeNode{Val: 7}

	result := []int{}
	postorder(root, &result)
	printList(result)
	printList(postorderIterative(root))
	fmt.Println(height(root))
}

```

- The null check at the top of `postorder` is the base case. Without it the recursion would follow a null link and crash.
- Both recursive calls come before the line that adds `root.val` to `result`. Moving that one line changes the order to preorder or inorder.
- In `postorderIterative` the left child is pushed before the right child. So the right child pops first and the list is built as Root → Right → Left.
- The reverse at the end turns that list into Left → Right → Root.
- `height` makes both recursive calls first and then returns `1 + max(leftHeight, rightHeight)`. The Go version picks the bigger height with an if statement.
- Go passes `result` as a pointer (`*[]int`). That way the values appended in deeper calls are seen by the caller.

## 8. Time and Space Complexity

Here n is the number of nodes and h is the height of the tree. Every version below touches each node a fixed number of times, except the naive one.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive height of every node | O(n²) worst | O(h) | Each node walks its whole subtree again |
| Recursive postorder | O(n) | O(h) | One call per node. The call stack holds one path |
| Iterative with reverse | O(n) | O(h) stack | At most one waiting child per level |
| Height bottom up | O(n) | O(h) | One call per node and O(1) work to combine |

The naive way costs O(n²) on a chain. On a balanced tree it is O(n log n), because each node is walked once for every ancestor above it.

The recursion depth equals the height h. A balanced tree has h close to log n, so the stack is O(log n). A skewed tree is a chain with h = n − 1. Then the stack grows to O(n).

The output list itself holds n values in every version. That is the answer, so it is not counted as extra space.

## 9. Common Mistakes

These are the bugs beginners hit most often with postorder.

- **Visiting the node before its children.** Putting the visit line first gives preorder. Fix: the visit line goes after both recursive calls.
- **Forgetting to reverse in the iterative version.** Without the reverse you get 1, 3, 7, 6, 2, 5, 4, which is Root → Right → Left. Fix: reverse the list once at the end.
- **Pushing right before left in the reverse trick.** That collects Root → Left → Right, and reversing it gives Right → Left → Root. Fix: push left first so that right pops first.
- **Thinking postorder is preorder reversed.** Preorder reversed is Right → Left → Root. For our tree that is 7, 6, 3, 5, 4, 2, 1 and not 4, 5, 2, 6, 7, 3, 1. Fix: reverse Root → Right → Left, not plain preorder.
- **Mixing up the base case for height.** Returning 0 for null counts nodes and a leaf gets height 1. Returning −1 counts edges and a leaf gets 0. Fix: pick one meaning and keep it through the whole problem.
- **Mixing the return value with the global answer.** In diameter a node returns its height to the parent but updates a separate best path length. Fix: return what the parent needs and keep the answer in its own variable.

## 10. When To Use It

Look for these signals in the problem statement.

- A node's answer depends on the answers of its left and right subtrees.
- The question asks for a property of the whole tree. Height, size, diameter and balance are common ones.
- You must delete or free a tree, so children have to go before their parent.
- Words like "bottom up" or "for every subtree" appear.

![Decision: if a node needs its children's answers use postorder. If it needs its parent's information use preorder. Otherwise any traversal or BFS works](images/binary-tree-postorder/14-when-to-use-a9d03b7b.png)

*First ask whether a node needs its children's answers.*

### Classic Problems

- Maximum Depth of Binary Tree, LeetCode 104 (height bottom up)
- Balanced Binary Tree, LeetCode 110 (compare the child heights)
- Diameter of Binary Tree, LeetCode 543 (left height + right height at each node)
- Lowest Common Ancestor of a Binary Tree, LeetCode 236 (each subtree reports what it found)
- Binary Tree Maximum Path Sum, LeetCode 124 (best gain from each child)

## 11. Key Takeaways

- Postorder visits Left → Right → Root. The root of every subtree comes after both its subtrees.
- Recursively it is two calls and then the visit line. Moving that one line gives preorder or inorder.
- Iteratively, push left before right to collect Root → Right → Left. Then reverse the list.
- It is the bottom up pattern. Children return answers and the parent combines them, as in height = 1 + max(left, right).
- It runs in O(n) time with O(h) extra space. h is about log n for a balanced tree and up to n for a chain.
- Reach for it when a node needs its children's answers first, as in height, diameter and balance checks.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Binary Tree Postorder Traversal](https://leetcode.com/problems/binary-tree-postorder-traversal/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/binary-tree-postorder-traversal.md) |
| 2 | [Invert Binary Tree](https://leetcode.com/problems/invert-binary-tree/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/invert-binary-tree.md) |
| 3 | [Diameter of Binary Tree](https://leetcode.com/problems/diameter-of-binary-tree/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/diameter-of-binary-tree.md) |
