# Populating Next Right Pointers in Each Node II

Difficulty: **Intermediate** · Level 2 · 7 min read · Tags: binary tree, breadth first search, linked list · Category: Binary Tree

> Brute force to optimized: a level order BFS with a queue versus walking each finished level through its next pointers with constant extra space.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/populating-next-right-pointers-in-each-node-ii  
Code editor: https://algorithmxlr8.io/solve-dsa/populating-next-right-pointers-in-each-node-ii

## 1. Problem Statement

**Problem Summary:** Set every node's next pointer to the node directly to its right on the same level, or to null for the last node of a level, in a binary tree of any shape.

| Aspect | Detail |
|---|---|
| Input | The root of a binary tree with 0 to 6000 nodes, all next pointers null |
| Output | The same tree with every next pointer set to the next node on its level |
| Key Insight | A level whose next pointers are already set is a linked list, so it can be walked without a queue while the level below is linked |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Next right node" on the same level | Level order traversal |
| The tree is not perfect, levels have gaps | The next node may hang under a parent far to the right, so node.next.left is not enough |
| Follow up asks for constant extra space | Reuse the next pointers already built to walk a level |

---

## 3. Understand the Problem

Look at the tree one level at a time, from left to right. Every node on a level must point to the node that comes after it on that level, and the last node of the level must point to null. Because the tree can have any shape, two neighbours on a level can have different parents, and those parents can be far apart: missing children in between are simply skipped. In the end every level of the tree becomes a singly linked list through the next pointers.

> **Analogy: Forming Rows for a Class Photo**
> 
> Students stand on tiers. Once one tier has joined hands, the photographer can walk along that tier hand by hand and, behind each student, call the people standing on the tier below into a line, in order. The finished tier is the guide rope for building the tier below, so nobody needs a clipboard with everyone's names.

---

## 4. Understand with Examples

### Example: root = [1,2,3,4,5,null,7]

Level 1 is just 1, which points to null. Level 2 is 2 then 3, so 2.next = 3. Level 3 is 4, 5 and 7: 4.next = 5 and 5.next = 7, even though 5 and 7 have different parents. Serialized: [1,#,2,3,#,4,5,7,#].

### Example: root = [1,2,3,4,null,null,5]

Level 3 holds only 4 (the left child of 2) and 5 (the right child of 3). The gap between them is skipped, so 4.next = 5. Serialized: [1,#,2,3,#,4,5,#].

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: The nodes of one level must be linked in the order a level order traversal visits them, so a BFS that remembers the previous node of the level solves the problem.  
>   
> Observation 2: Once a level is fully linked, it can be walked from its leftmost node with next pointers alone, exactly like a linked list.  
>   
> Observation 3: While walking level L from left to right, its children appear exactly in the left to right order of level L + 1, so they can be appended one by one to a growing list for level L + 1.

So the linked level L replaces the queue: walking it produces level L + 1 in order, and a dummy head plus a tail pointer is all we need to link that level. Then we move down and repeat.

---

## 6. Brute Force Solution

Run a standard breadth first search with a queue and process the tree one level at a time. At the start of a level, read how many nodes it has, pop exactly that many and link each popped node to the previous node of the same level. Children are pushed into the queue for the next level.

**python**

```python
from collections import deque


def connect(root):
    if root is None:
        return None
    queue = deque([root])
    while queue:
        prev = None
        for _ in range(len(queue)):
            node = queue.popleft()
            if prev:
                prev.next = node
            prev = node
            if node.left:
                queue.append(node.left)
            if node.right:
                queue.append(node.right)
    return root
```

**java**

```java
import java.util.*;

class Solution {
    public Node connect(Node root) {
        if (root == null) return null;
        Deque<Node> queue = new ArrayDeque<>();
        queue.offer(root);
        while (!queue.isEmpty()) {
            int size = queue.size();
            Node prev = null;
            for (int i = 0; i < size; i++) {
                Node node = queue.poll();
                if (prev != null) prev.next = node;
                prev = node;
                if (node.left != null) queue.offer(node.left);
                if (node.right != null) queue.offer(node.right);
            }
        }
        return root;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    Node* connect(Node* root) {
        if (!root) return nullptr;
        queue<Node*> q;
        q.push(root);
        while (!q.empty()) {
            int size = q.size();
            Node* prev = nullptr;
            for (int i = 0; i < size; i++) {
                Node* node = q.front();
                q.pop();
                if (prev) prev->next = node;
                prev = node;
                if (node->left) q.push(node->left);
                if (node->right) q.push(node->right);
            }
        }
        return root;
    }
};
```

### Why the code is written this way

- Reading the queue size at the start of a level separates the levels, so the last node of a level is never linked to the first node of the next one.
- prev starts as null on every level, and the last node keeps next = null, which is what the problem asks for.
- Missing children are never pushed, so the gaps in a level disappear automatically.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n), every node is pushed and popped once.  
> **Space:** O(w) for the queue, where w is the widest level, which can be about n / 2 nodes.

**Limitation:** the queue holds a whole level at once, up to about n / 2 nodes. The follow up asks for constant extra space, and the next pointers we are building already describe each level, so the queue only duplicates information we have.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> After a level is linked, its nodes form a linked list through next. The root alone is the first level, and it is trivially linked. Walk the current level with cur = cur.next, and for every node append its left child and then its right child, when they exist, to the end of a list for the next level. Building that list needs a tail pointer, and a dummy node in front of it removes the special case of the first child: tail starts at the dummy, and at the end dummy.next is the leftmost node of the next level. When the walk is over, continue from dummy.next with a fresh dummy. If dummy.next is null, the level had no children and we are done. A tempting shortcut is to link node.right to node.next.left, but that only works in a perfect tree; here the next child can be several parents away, which the tail pointer handles for free.

Walk each linked level as a linked list and stitch its children together with a dummy head and a tail pointer: O(n) time and O(1) extra space.

---

## 9. Optimized Solution

### Dry run for root = [1,2,3,4,5,null,7]

| Level walked | Node cur | Children appended | Next level so far |
|---|---|---|---|
| 1 | 1 | 2, 3 | 2 -> 3 |
| 2 | 2 | 4, 5 | 4 -> 5 |
| 2 | 3 | 7 | 4 -> 5 -> 7 |
| 3 | 4, 5, 7 | none | empty, dummy.next is null, stop |

**python**

```python
def connect(root):
    head = root
    while head:
        dummy = Node(0)
        tail = dummy
        cur = head
        while cur:
            if cur.left:
                tail.next = cur.left
                tail = tail.next
            if cur.right:
                tail.next = cur.right
                tail = tail.next
            cur = cur.next
        head = dummy.next
    return root
```

**java**

```java
class Solution {
    public Node connect(Node root) {
        Node head = root;
        while (head != null) {
            Node dummy = new Node(0);
            Node tail = dummy;
            for (Node cur = head; cur != null; cur = cur.next) {
                if (cur.left != null) {
                    tail.next = cur.left;
                    tail = tail.next;
                }
                if (cur.right != null) {
                    tail.next = cur.right;
                    tail = tail.next;
                }
            }
            head = dummy.next;
        }
        return root;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    Node* connect(Node* root) {
        Node* head = root;
        while (head) {
            Node dummy(0);
            Node* tail = &dummy;
            for (Node* cur = head; cur; cur = cur->next) {
                if (cur->left) {
                    tail->next = cur->left;
                    tail = tail->next;
                }
                if (cur->right) {
                    tail->next = cur->right;
                    tail = tail->next;
                }
            }
            head = dummy.next;
        }
        return root;
    }
};
```

### Why This Works

Level L is walked from left to right through next pointers that are already correct. Each node's left child comes before its right child, and all children of a node come before the children of any node to its right, so the children are appended in exactly the left to right order of level L + 1. Each append links the previous child to the new one, and the last child keeps next = null. dummy.next is the first child appended, the leftmost node of level L + 1, which is where the next walk starts. Every node is walked once as a parent and appended once as a child.

> **Time and Space Complexity**
> 
> **Time:** O(n), every node is handled a constant number of times.  
> **Space:** O(1) extra space: a few pointers and one dummy node per level.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| BFS with a queue | O(n) | O(n) | Easy to write, the queue can hold a whole level. |
| Walk linked levels with a dummy head | O(n) | O(1) | Recommended, it answers the follow up. |

---

## 11. Key Takeaways

When the links you are building describe a level, use the links of the finished level to traverse it. A dummy head and a tail pointer turn the children of one level into the next linked level with constant extra space.

### Common Mistakes

- Linking node.right to node.next.left, which only works for a perfect binary tree; the next child may belong to a node much further to the right.
- Reusing one dummy for every level without resetting it, so a level is appended to the end of the previous one.
- Moving down with head = head.left; the leftmost node of the next level can be the child of a later node, so continue from dummy.next.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Empty tree | Return null, there is nothing to connect. |
| Single node | Its next stays null. |
| A chain | Every level has one node, so every next stays null. |
| Gaps between parents | In [1,2,3,4,null,null,5], 4.next must be 5 even though they have different parents. |

### Interview Tips

Start with the BFS solution, then say: once a level is linked it is a linked list, so I do not need the queue. That single sentence is what interviewers wait for in the constant space follow up.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"the tree is perfect"**, think: the simpler version, Populating Next Right Pointers in Each Node, where node.left.next = node.right and node.right.next = node.next.left. For a tree of any shape you need the dummy head and the tail pointer.

### Interview Follow-up Questions

- How does the solution simplify when the tree is a perfect binary tree?
- How would you read the right side view of the tree from the next pointers?
- How would you solve it recursively, and why must the recursion link the right subtree before the left one?

### Pattern Connections

- Populating Next Right Pointers in Each Node (the perfect tree version).
- Binary Tree Level Order Traversal (the BFS skeleton).
- Binary Tree Right Side View (the last node of each level).
- Merge Two Sorted Lists (the dummy head and tail pointer trick).

> **Complexity Summary**
> 
> BFS with a queue runs in O(n) time with O(n) extra space; walking each linked level with a dummy head keeps O(n) time and needs only O(1) extra space.

---

## 12. Final Summary

- **Pattern:** level order traversal that uses the next pointers as the queue.
- **Build:** a dummy head and a tail pointer for the next level.
- **Move down:** continue from dummy.next until it is null.
- **Time:** O(n); **Space:** O(1).

---

# Practice in the code editor

## Problem

Given a binary tree in which every node has the fields val, left, right and next:

struct Node { int val; Node *left; Node *right; Node *next; }

Populate each next pointer to point to its next right node. If there is no next right node, the next pointer should be set to NULL.

Initially, all next pointers are set to NULL.

The next right node of a node is the node directly to its right on the same level of the tree. The tree can have any shape, so a level may have gaps, and the next right node may be the child of a parent that is far to the right.

On this website your program reads the tree, connects the next pointers and prints the result in the serialized form LeetCode uses: level by level, following the next pointers from the leftmost node of each level, with # marking the end of each level.

Input format: one line with the tree in level order (the same format LeetCode uses): values separated by spaces, level by level from left to right, with null for a missing child and trailing nulls left out. An empty tree is the single word null.

Output format: one line. For every level, starting at its leftmost node and following the next pointers, print the values of the level and then the symbol #, everything separated by single spaces (for example 1 # 2 3 # 4 5 7 #). For an empty tree print an empty line.

Follow up: You may only use constant extra space. The recursive approach is fine. You may assume implicit stack space does not count as extra space for this problem.

## Examples

**Example 1**

```
Input:  root = [1,2,3,4,5,null,7]
Output: [1,#,2,3,#,4,5,7,#]
```

Each next pointer is set to the next node on the same level: 2 points to 3, 4 points to 5 and 5 points to 7, while 1, 3 and 7 point to NULL. The serialized output is in level order as connected by the next pointers, with '#' signifying the end of each level.
**Example 2**

```
Input:  root = []
Output: []
```

The tree is empty, so there is nothing to connect.

## Constraints

- `The number of nodes in the tree is in the range [0, 6000].`
- `-100 <= Node.val <= 100`

## Hints

<details><summary>Hint 1</summary>

A level order traversal (BFS) visits the nodes of each level from left to right. Link each node to the node visited after it on the same level.

</details>

<details><summary>Hint 2</summary>

For constant space: once a level is linked, you can walk it through the next pointers like a linked list, without any queue.

</details>

<details><summary>Hint 3</summary>

While walking a level, append each child to the list for the next level using a dummy head and a tail pointer. dummy.next is where the walk of the next level starts.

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
1 2 3 4 5 null 7
```

Expected output:

```
1 # 2 3 # 4 5 7 #
```
**Test 2**

Input:

```
null
```

Expected output:

```

```

