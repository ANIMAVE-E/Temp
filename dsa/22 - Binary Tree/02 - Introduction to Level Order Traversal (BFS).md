# Introduction to Level Order Traversal (BFS)

*Binary Tree › Level Order Traversal*

Source: https://algorithmxlr8.io/dsa-topic/binary-tree-level-order

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/binary-tree-level-order-5c278ed4cd8b8a393b54.mp4)

[![Video lesson](images/binary-tree-level-order/video-poster.webp)](https://media.algorithmxlr8.io/dsa/binary-tree-level-order-5c278ed4cd8b8a393b54.mp4)

## Introduction

**Level order traversal** visits every node of a binary tree one level at a time. It starts at the root. Then it visits every node one step below the root, then every node two steps below. Inside each level it goes from left to right.

Think of a family tree drawn on a wall. You first read the grandparent at the top. Then you read every parent in the next row from left to right. Only after that do you read the children in the row below.

Level order traversal is **breadth first search** (BFS) run on a tree. Many tree questions in interviews are small changes to it. Right side view and minimum depth are two common ones. It runs in O(n) time with one simple queue.

By the end of this doc you will be able to write level order traversal from memory and adapt it to any level based question.

![Binary tree with root 1, children 2 and 3, and leaves 4, 5, 6 and 7. Level 0 holds 1, level 1 holds 2 and 3, level 2 holds 4 to 7](images/binary-tree-level-order/01-overview-0a44b22c.png)

*Level order reads the tree row by row: 1, then 2 and 3, then 4 to 7.*

## 1. The Problem It Solves

We will use one tree through the whole doc. The root is 1 with children 2 and 3. Node 2 has children 4 and 5. Node 3 has children 6 and 7.

A **binary tree** is made of nodes where each node has at most two children, a left child and a right child. The top node is the **root**. A node with no children is a **leaf**. The **level** of a node is the number of edges from the root down to it. So the root is at level 0 and its children are at level 1.

The task is to list the nodes level by level, left to right. For our tree the answer is **1, 2, 3, 4, 5, 6, 7**. Interview versions usually want the nodes grouped by level as `[[1], [2, 3], [4, 5, 6, 7]]`.

### The Naive Way

Trees are usually walked with recursion that goes deep first. This is called **depth first search** (DFS). Preorder DFS on our tree gives 1, 2, 4, 5, 3, 6, 7. It finishes the whole left side before it ever reaches 3, so the levels get mixed.

A simple fix is to print one level at a time. A helper `printLevel(root, d)` walks down from the root and prints only the nodes at level d. We call it for d = 0, then d = 1, then d = 2.

![printLevel for level 0 visits 1 node, for level 1 visits 3 nodes and for level 2 visits 7 nodes. The total is 11 visits for 7 nodes](images/binary-tree-level-order/02-naive-dd3632d5.png)

*Every call starts again from the root, so the top levels are walked again and again.*

### Why the Naive Way Is Slow

Each call starts again at the root. To reach level 2 it walks through levels 0 and 1 again. Our small tree needs 1 + 3 + 7 = 11 node visits for only 7 nodes.

A tree shaped like a chain is much worse. A chain of n nodes has n levels and level d costs d + 1 visits. The total is about n² / 2, which is **O(n²)**. For a chain of 1000 nodes that is about half a million visits.

## 2. The Core Idea

We want to visit nodes in the same order in which we discover them. A **queue** does exactly that. It works like the line at a ticket counter. People join at the back and leave from the front. This rule is called **FIFO**, which means first in first out.

Here is the trick. When we take a node out of the queue, we put its children at the back. A child is always one level deeper than its parent. So the children wait behind every node that joined before them.

![Queue holding 3 at the front from level 1, then 4 and 5 at the back from level 2](images/binary-tree-level-order/03-core-idea-92bcc708.png)

*Node 3 from level 1 leaves before 4 and 5 from level 2 because it joined first.*

Look at the queue after nodes 1 and 2 are done. Node 3 is from level 1 and it is at the front. Nodes 4 and 5 are from level 2 and they wait behind it.

> 💡 **Pop a node from the front and push its children to the back.** The queue then hands out the nodes level by level, left to right.

### Why It Always Works

Nodes of level d are pushed only while their parents from level d − 1 are being handled. By that time every node of level d − 1 is already in the queue. A queue never lets anyone jump ahead. So all of level d − 1 leaves before any node of level d.

The left to right order is kept too. A node that leaves earlier pushes its children earlier. Each node also pushes its left child before its right child.

This is why level order is called BFS. Breadth means width. BFS covers the full width of one level before it goes one step deeper. DFS does the opposite and goes deep first.

## 3. How It Works

To **push** (also called enqueue) means to add a node at the back of the queue. To **pop** (also called dequeue) means to remove the node at the front. The whole algorithm is one loop around the queue.

- If the tree is empty, stop. There is nothing to visit.
- Push the root into the queue.
- While the queue is not empty, pop the front node and add its value to the output.
- Push its left child if it exists. Then push its right child if it exists.

![Loop: if the queue is empty we are done. Otherwise pop the front node, add it to the output, push its left and right child if they exist and check again](images/binary-tree-level-order/04-loop-c4af7e25.png)

*One loop does all the work: pop the front node, then push its children.*

The left child goes in before the right child. That keeps every level in left to right order. The loop ends when the queue is empty, which happens right after the last leaf is popped.

> **Note:** Never push a missing child. Check that the child exists before you push it. Otherwise you will later pop a null and crash when you read its value.

## 4. Step by Step Example

Let us run the loop on our tree. We track two things. `queue` holds the nodes waiting to be visited with the front on the left. `output` is the order of visits so far.

### Push the Root

The queue starts with just the root. Nothing has been visited yet.

![Tree with node 1 highlighted. Queue is 1 and the output is empty](images/binary-tree-level-order/05-start-df831eca.png)

*Start: the queue holds only the root 1.*

### Pop 1

Pop 1 and add it to the output. Its children 2 and 3 go to the back of the queue. Level 0 is now done.

![Node 1 is popped and nodes 2 and 3 are pushed. Queue is 2, 3 and output is 1](images/binary-tree-level-order/06-pop-1-1d865731.png)

*Pop 1, push 2 and 3.*

### Pop 2

Pop 2 and add it to the output. Push 4 and then 5. Node 3 stays ahead of them because it joined earlier.

![Node 2 is popped and nodes 4 and 5 are pushed. Queue is 3, 4, 5 and output is 1, 2](images/binary-tree-level-order/07-pop-2-1a51c68e.png)

*Pop 2, push 4 and 5. Node 3 is still first in line.*

### Pop 3

Pop 3 and push 6 and 7. Level 1 is finished. The queue now holds exactly level 2, which is 4, 5, 6 and 7.

![Node 3 is popped and nodes 6 and 7 are pushed. Queue is 4, 5, 6, 7 and output is 1, 2, 3](images/binary-tree-level-order/08-pop-3-75a8cfc1.png)

*Pop 3, push 6 and 7. The queue now holds all of level 2.*

### Pop the Leaves

Nodes 4, 5, 6 and 7 are leaves. Each one is popped and added to the output, but nothing new is pushed. Once node 7 is popped the queue is empty and the loop stops.

![Leaves 4, 5, 6 and 7 are popped with no children to push. Queue is empty and output is 1, 2, 3, 4, 5, 6, 7](images/binary-tree-level-order/09-leaves-e2cba85b.png)

*The leaves add nothing new. The queue empties and the traversal is complete.*

| Step | Pop | Push | Queue after | Output |
|---|---|---|---|---|
| 0 | none | 1 | [1] | empty |
| 1 | 1 | 2, 3 | [2, 3] | 1 |
| 2 | 2 | 4, 5 | [3, 4, 5] | 1, 2 |
| 3 | 3 | 6, 7 | [4, 5, 6, 7] | 1, 2, 3 |
| 4 | 4 | none | [5, 6, 7] | 1, 2, 3, 4 |
| 5 | 5 | none | [6, 7] | 1 to 5 |
| 6 | 6 | none | [7] | 1 to 6 |
| 7 | 7 | none | [] | **1, 2, 3, 4, 5, 6, 7** |

The output is **1, 2, 3, 4, 5, 6, 7**. Each node was visited exactly once. The naive way needed 11 visits for the same tree.

The queue was largest after step 3, when it held 4 nodes. That is the number of nodes on level 2, the widest level.

## 5. Grouping Nodes by Level

Most interview questions want the nodes grouped by level. LeetCode 102 is the classic one. For our tree the answer is `[[1], [2, 3], [4, 5, 6, 7]]`. The plain loop cannot tell where one level ends and the next one begins.

### Take a Snapshot of the Size

Look back at the dry run. Each time a level was finished, the queue held exactly the next level and nothing else. So at the start of a level the queue size equals the number of nodes in that level.

Save that number in `levelSize` before the inner loop. Then pop exactly `levelSize` nodes into a list called `level`. Their children are pushed during this loop, but they wait for the next round.

![Queue 2, 3, 4, 5, 6, 7. levelSize is 2 so only 2 and 3 are popped now while 4, 5, 6 and 7 wait for the next level](images/binary-tree-level-order/10-level-size-7b954994.png)

*levelSize = 2 means pop only 2 and 3. The children pushed meanwhile wait.*

For level 1 the queue starts as [2, 3], so `levelSize = 2`. We pop 2 and 3. Meanwhile 4, 5, 6 and 7 join the back. They are not touched until the next round.

> 💡 **Read the queue size once, before the inner loop.** It tells you exactly how many nodes belong to the current level.

### Dry Run by Level

| Round | Queue at start | levelSize | Pops | Pushes | level |
|---|---|---|---|---|---|
| 0 | [1] | 1 | 1 | 2, 3 | [1] |
| 1 | [2, 3] | 2 | 2, 3 | 4, 5, 6, 7 | [2, 3] |
| 2 | [4, 5, 6, 7] | 4 | 4, 5, 6, 7 | none | [4, 5, 6, 7] |

After round 2 the queue is empty and the loop stops. Each `level` list was added to `result` at the end of its round.

![Level 0 gives 1, level 1 gives 2, 3 and level 2 gives 4, 5, 6, 7. Together they make the result 1, 2, 3, 4, 5, 6, 7](images/binary-tree-level-order/11-grouped-6065e674.png)

*One round per level gives one list per level.*

> **Note:** Do not use the live queue size in the loop condition. In C++ or Java `for (i = 0; i < q.size(); i++)` reads the size again after every push. On our tree it wrongly returns [[1, 2, 3, 4], [5, 6], [7]].

## 6. Code Implementation

`printLevelOrder` prints the nodes in level order on one line. `levelOrder` returns the nodes grouped by level as a list of lists. It returns an empty list for an empty tree. The `main` function builds our 7 node tree and runs both, then checks the empty tree.

C# uses PascalCase method names and Python uses snake_case names. Go names the node fields `Val`, `Left` and `Right` as LeetCode does.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <queue>
using namespace std;

struct TreeNode {
    int val;
    TreeNode* left;
    TreeNode* right;
    TreeNode(int v, TreeNode* l = nullptr, TreeNode* r = nullptr) : val(v), left(l), right(r) {}
};

void printLevelOrder(TreeNode* root) {
    if (!root) return;

    queue<TreeNode*> q;
    q.push(root);

    while (!q.empty()) {
        TreeNode* node = q.front();
        q.pop();

        cout << node->val << " ";

        if (node->left) q.push(node->left);
        if (node->right) q.push(node->right);
    }
    cout << "\n";
}

vector<vector<int>> levelOrder(TreeNode* root) {
    vector<vector<int>> result;
    if (!root) return result;

    queue<TreeNode*> q;
    q.push(root);

    while (!q.empty()) {
        int levelSize = q.size();
        vector<int> level;

        for (int i = 0; i < levelSize; i++) {
            TreeNode* node = q.front();
            q.pop();

            level.push_back(node->val);

            if (node->left) q.push(node->left);
            if (node->right) q.push(node->right);
        }

        result.push_back(level);
    }

    return result;
}

int main() {
    TreeNode* root = new TreeNode(1,
        new TreeNode(2, new TreeNode(4), new TreeNode(5)),
        new TreeNode(3, new TreeNode(6), new TreeNode(7)));

    printLevelOrder(root);

    vector<vector<int>> result = levelOrder(root);
    for (const vector<int>& level : result) {
        cout << "[";
        for (int i = 0; i < (int)level.size(); i++) {
            if (i > 0) cout << ", ";
            cout << level[i];
        }
        cout << "]\n";
    }

    cout << "empty tree levels: " << levelOrder(nullptr).size() << "\n";
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static void printLevelOrder(TreeNode root) {
        if (root == null) return;

        Queue<TreeNode> q = new LinkedList<>();
        q.offer(root);

        while (!q.isEmpty()) {
            TreeNode node = q.poll();

            System.out.print(node.val + " ");

            if (node.left != null) q.offer(node.left);
            if (node.right != null) q.offer(node.right);
        }
        System.out.println();
    }

    static List<List<Integer>> levelOrder(TreeNode root) {
        List<List<Integer>> result = new ArrayList<>();
        if (root == null) return result;

        Queue<TreeNode> q = new LinkedList<>();
        q.offer(root);

        while (!q.isEmpty()) {
            int levelSize = q.size();
            List<Integer> level = new ArrayList<>();

            for (int i = 0; i < levelSize; i++) {
                TreeNode node = q.poll();

                level.add(node.val);

                if (node.left != null) q.offer(node.left);
                if (node.right != null) q.offer(node.right);
            }

            result.add(level);
        }

        return result;
    }

    public static void main(String[] args) {
        TreeNode root = new TreeNode(1,
            new TreeNode(2, new TreeNode(4), new TreeNode(5)),
            new TreeNode(3, new TreeNode(6), new TreeNode(7)));

        printLevelOrder(root);

        List<List<Integer>> result = levelOrder(root);
        for (List<Integer> level : result) {
            System.out.println(level);
        }

        System.out.println("empty tree levels: " + levelOrder(null).size());
    }
}

class TreeNode {
    int val;
    TreeNode left;
    TreeNode right;

    TreeNode(int val) {
        this.val = val;
    }

    TreeNode(int val, TreeNode left, TreeNode right) {
        this.val = val;
        this.left = left;
        this.right = right;
    }
}

```

**python**

```python
from collections import deque


class TreeNode:
    def __init__(self, val, left=None, right=None):
        self.val = val
        self.left = left
        self.right = right


def print_level_order(root):
    if root is None:
        return

    q = deque([root])

    while q:
        node = q.popleft()

        print(node.val, end=" ")

        if node.left is not None:
            q.append(node.left)
        if node.right is not None:
            q.append(node.right)
    print()


def level_order(root):
    result = []
    if root is None:
        return result

    q = deque([root])

    while q:
        level_size = len(q)
        level = []

        for _ in range(level_size):
            node = q.popleft()

            level.append(node.val)

            if node.left is not None:
                q.append(node.left)
            if node.right is not None:
                q.append(node.right)

        result.append(level)

    return result


if __name__ == "__main__":
    root = TreeNode(1,
                    TreeNode(2, TreeNode(4), TreeNode(5)),
                    TreeNode(3, TreeNode(6), TreeNode(7)))

    print_level_order(root)

    for level in level_order(root):
        print(level)

    print("empty tree levels:", len(level_order(None)))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class TreeNode
{
    public int val;
    public TreeNode left;
    public TreeNode right;

    public TreeNode(int val, TreeNode left = null, TreeNode right = null)
    {
        this.val = val;
        this.left = left;
        this.right = right;
    }
}

class Program
{
    static void PrintLevelOrder(TreeNode root)
    {
        if (root == null) return;

        Queue<TreeNode> q = new Queue<TreeNode>();
        q.Enqueue(root);

        while (q.Count > 0)
        {
            TreeNode node = q.Dequeue();

            Console.Write(node.val + " ");

            if (node.left != null) q.Enqueue(node.left);
            if (node.right != null) q.Enqueue(node.right);
        }
        Console.WriteLine();
    }

    static List<List<int>> LevelOrder(TreeNode root)
    {
        List<List<int>> result = new List<List<int>>();
        if (root == null) return result;

        Queue<TreeNode> q = new Queue<TreeNode>();
        q.Enqueue(root);

        while (q.Count > 0)
        {
            int levelSize = q.Count;
            List<int> level = new List<int>();

            for (int i = 0; i < levelSize; i++)
            {
                TreeNode node = q.Dequeue();

                level.Add(node.val);

                if (node.left != null) q.Enqueue(node.left);
                if (node.right != null) q.Enqueue(node.right);
            }

            result.Add(level);
        }

        return result;
    }

    static void Main()
    {
        TreeNode root = new TreeNode(1,
            new TreeNode(2, new TreeNode(4), new TreeNode(5)),
            new TreeNode(3, new TreeNode(6), new TreeNode(7)));

        PrintLevelOrder(root);

        List<List<int>> result = LevelOrder(root);
        foreach (List<int> level in result)
        {
            Console.WriteLine("[" + string.Join(", ", level) + "]");
        }

        Console.WriteLine("empty tree levels: " + LevelOrder(null).Count);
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

func printLevelOrder(root *TreeNode) {
	if root == nil {
		return
	}

	q := []*TreeNode{root}

	for len(q) > 0 {
		node := q[0]
		q = q[1:]

		fmt.Print(node.Val, " ")

		if node.Left != nil {
			q = append(q, node.Left)
		}
		if node.Right != nil {
			q = append(q, node.Right)
		}
	}
	fmt.Println()
}

func levelOrder(root *TreeNode) [][]int {
	result := [][]int{}
	if root == nil {
		return result
	}

	q := []*TreeNode{root}

	for len(q) > 0 {
		levelSize := len(q)
		level := []int{}

		for i := 0; i < levelSize; i++ {
			node := q[0]
			q = q[1:]

			level = append(level, node.Val)

			if node.Left != nil {
				q = append(q, node.Left)
			}
			if node.Right != nil {
				q = append(q, node.Right)
			}
		}

		result = append(result, level)
	}

	return result
}

func main() {
	root := &TreeNode{Val: 1,
		Left:  &TreeNode{Val: 2, Left: &TreeNode{Val: 4}, Right: &TreeNode{Val: 5}},
		Right: &TreeNode{Val: 3, Left: &TreeNode{Val: 6}, Right: &TreeNode{Val: 7}},
	}

	printLevelOrder(root)

	for _, level := range levelOrder(root) {
		parts := []string{}
		for _, v := range level {
			parts = append(parts, strconv.Itoa(v))
		}
		fmt.Println("[" + strings.Join(parts, ", ") + "]")
	}

	fmt.Println("empty tree levels:", len(levelOrder(nil)))
}

```

- `TreeNode` holds a value and a link to each child. A missing child is null (`nullptr` in C++, `None` in Python and `nil` in Go).
- Both functions return early on an empty tree. That stops a crash when `root` is null.
- In `printLevelOrder` each pass of the `while` loop pops one node and prints it. Then it pushes the left child and the right child if they exist.
- In `levelOrder` the value `levelSize` is read once per round. The `for` loop then pops exactly that many nodes into `level`.
- Python uses `deque` because `popleft` is O(1). Go uses a slice and drops the front with `q = q[1:]`.
- The program prints `1 2 3 4 5 6 7`. Then it prints [1], [2, 3] and [4, 5, 6, 7] on separate lines, and finally `empty tree levels: 0`. These match the dry runs.

## 7. Variations of Level Order

Once you know the `levelSize` template, many questions need only a small change. Each example below uses our tree.

### Right Side View

Stand on the right side of the tree and look at it. You see one node per level, the last one. So inside the inner loop, record the node when `i == levelSize - 1`.

![Nodes 1, 3 and 7 are highlighted as the last node of each level. The right side view is 1, 3, 7](images/binary-tree-level-order/12-right-view-5e873136.png)

*The last node of each level forms the right side view: 1, 3, 7.*

For our tree the right side view is **1, 3, 7**. This is LeetCode 199.

### More Small Changes

| Variation | Change to the template | Our tree |
|---|---|---|
| Zigzag order (LeetCode 103) | Reverse every second level list | [1], [3, 2], [4, 5, 6, 7] |
| Average of levels (LeetCode 637) | Add the level values and divide by levelSize | 1, 2.5, 5.5 |
| Maximum depth (LeetCode 104) | Count the rounds | 3 |
| Minimum depth (LeetCode 111) | Return the depth of the first leaf popped | 3 |
| Maximum width (LeetCode 662) | Store a position with each node | 4 |

Depth in these questions counts nodes, not edges. So a tree with only a root has depth 1 even though the root sits at level 0. In our tree the first leaf popped is 4, which is on the third level. So the minimum depth is 3.

Maximum width counts positions, not nodes. Give the root position 0. A node at position p has its children at 2p + 1 and 2p + 2. The width of a level is the last position minus the first position plus 1, and empty spots in between also count.

Some books mark the end of a level by pushing a null marker into the queue. It works, but you must handle the marker carefully at the very end. The `levelSize` way is shorter and safer.

## 8. Time and Space Complexity

Let n be the number of nodes and h the number of levels. Let w be the **width** of the tree, which is the largest number of nodes on any one level.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive printLevel per level | O(n × h), O(n²) worst | O(h) | Every level starts again from the root |
| Queue BFS (printLevelOrder) | O(n) | O(w) | Each node is pushed once and popped once |
| Grouped BFS (levelOrder) | O(n) | O(w) extra, O(n) with the result | Same queue work plus the output lists |

Time is O(n) because each node enters the queue once and leaves once. Each push and pop costs O(1). The inner `for` loop does not add extra work because the rounds together pop each node only once.

The queue never holds nodes from more than two neighbouring levels. Between rounds it holds exactly one level. So its size is at most 2w, which is O(w).

In a **perfect binary tree** every level is full. Its last level holds (n + 1) / 2 nodes, about half the tree. In our tree that is 4 of the 7 nodes. So the worst case space is O(n). A chain shaped tree has width 1 and its queue stays O(1).

## 9. Common Mistakes

These are the bugs beginners hit most often with level order traversal.

- **Not checking for an empty tree.** Pushing a null root and then reading its value crashes. Fix: return early (or return an empty list) when `root` is null.
- **Using a stack instead of a queue.** A stack is last in first out, so it goes deep like DFS. On our tree it gives 1, 3, 7, 6, 2, 5, 4. Fix: use a queue and pop from the front.
- **Reading the size inside the loop condition.** The queue grows while you push children, so the loop runs too many times. Our tree turns into [[1, 2, 3, 4], [5, 6], [7]]. Fix: save `levelSize` before the inner loop.
- **Pushing missing children.** Nulls in the queue crash the code or put empty values in the output. Fix: guard every push with a check that the child exists.
- **Removing the front of a plain list.** In Python `list.pop(0)` and in Java `ArrayList.remove(0)` shift every element and cost O(n). The whole traversal becomes O(n²). Fix: use `deque` in Python and `LinkedList` or `ArrayDeque` in Java.
- **Mixing up level numbers.** This doc counts the root as level 0, but LeetCode depth counts the root as 1. Fix: read the question and add 1 if it counts nodes.

## 10. When To Use It

Look for these signals in the problem statement.

- The words **level**, **row** or **depth** appear, such as "each level" or "row by row".
- The answer is one value or one list per level. Examples are the largest value in each level or the average of each level.
- The question asks for the **nearest** thing from the root, like the minimum depth. BFS finds it without exploring deeper levels.
- Nodes on the same level must be compared or linked. Cousins and next right pointers are examples.

![Decision: if the work is not level by level, DFS is usually simpler. If it is and the nodes must be grouped by level, use BFS with levelSize. Otherwise use plain BFS with a queue](images/binary-tree-level-order/13-when-to-use-ab9a703c.png)

*First ask if levels matter, then ask if you need them grouped.*

### Classic Problems

- Binary Tree Level Order Traversal, LeetCode 102 (Medium, the grouped template above)
- Binary Tree Right Side View, LeetCode 199 (Medium)
- Binary Tree Zigzag Level Order Traversal, LeetCode 103 (Medium)
- Average of Levels in Binary Tree, LeetCode 637 (Easy)
- Minimum Depth of Binary Tree, LeetCode 111 (Easy)

## 11. Key Takeaways

- Level order traversal visits a tree level by level, left to right. It is BFS on a tree.
- A queue makes it work. Pop a node from the front and push its left child and then its right child to the back.
- A child is always one level deeper than its parent. So a whole level leaves the queue before the next level starts.
- For output grouped by level, save `levelSize` before the inner loop and pop exactly that many nodes.
- It runs in O(n) time and O(w) extra space, where w is the widest level. In the worst case that is O(n).
- Right side view, zigzag order, level averages and minimum depth are small changes to the same template.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Binary Tree Level Order Traversal](https://leetcode.com/problems/binary-tree-level-order-traversal/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/binary-tree-level-order-traversal.md) |
| 2 | [Binary Tree Right Side View](https://leetcode.com/problems/binary-tree-right-side-view/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/binary-tree-right-side-view.md) |
| 3 | [Binary Tree Zigzag Level Order Traversal](https://leetcode.com/problems/binary-tree-zigzag-level-order-traversal/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Queues/binary-tree-zigzag-level-order-traversal.md) |
| 4 | [Populating Next Right Pointers in Each Node II](https://leetcode.com/problems/populating-next-right-pointers-in-each-node-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/populating-next-right-pointers-in-each-node-ii.md) |
| 5 | [Maximum Width of Binary Tree](https://leetcode.com/problems/maximum-width-of-binary-tree/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Tree/maximum-width-of-binary-tree.md) |
