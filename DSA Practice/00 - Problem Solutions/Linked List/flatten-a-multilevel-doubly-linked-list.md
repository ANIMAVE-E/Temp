# Flatten a Multilevel Doubly Linked List

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: linked-list · Category: Linked List

> Brute force to optimized: a recursive depth-first value collection versus an in-place splicing technique that flattens the structure directly during a single forward walk.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/flatten-a-multilevel-doubly-linked-list  
Code editor: https://algorithmxlr8.io/solve-dsa/flatten-a-multilevel-doubly-linked-list

## 1. Problem Statement

You are given a doubly linked list, which, in addition to the next and previous pointers, could have a CHILD pointer, possibly pointing to a separate doubly linked list. Flatten the list so that all the nodes appear in a single-level doubly linked list. Flatten the list so that only the next and previous pointers are used (children are spliced in right after their parent node, and a child's own child list, if any, is flattened first).

![](../images/flatten-a-multilevel-doubly-linked-list/1785021558522-16730152.png)

*Whenever a node has a child, its entire child branch is spliced in directly after it, before continuing forward*

| Aspect | Detail |
|---|---|
| Input | The head of a multilevel doubly linked list (nodes may have a child pointer to a separate sub-list) |
| Output | The head of the resulting single-level doubly linked list |
| Goal | Flatten every child branch into the main list, in depth-first order, using O(1) extra space (excluding recursion, if used) |
| Constraints | The number of nodes will not exceed 1000; 1 <= Node.val <= 10^5 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A node can have a nested "child" list, itself possibly containing further nested child lists | A depth-first traversal: whenever a child is found, it (and everything nested within IT) must be fully processed before continuing to the current node's own next |
| The final structure must be a SINGLE flat list (just next/prev pointers) | Splicing: reconnect pointers directly, in place, rather than building a brand new list from scratch |

---

## 3. Understand the Problem

Whenever a node has a child pointer, that ENTIRE child branch (which may itself contain further nested children) must be inserted directly after that node, before whatever originally followed it, following a depth-first flattening order.

> **Analogy: Flattening a Nested Outline Into a Single To-Do List**
> 
> Imagine a to-do list where some items have their own indented sub-list of steps underneath them, and those sub-steps might have their OWN further-indented sub-steps. "Flattening" this into one single linear list means: for each item, if it has sub-steps, insert them immediately after it (fully expanded, sub-steps of sub-steps included), before moving on to what was originally the NEXT item at the current level.

![](../images/flatten-a-multilevel-doubly-linked-list/1785021560220-677633917.png)

*Splicing a child branch in place: the parent connects to the child's head, and the child branch's tail reconnects to whatever originally followed the parent*

---

## 4. Understand with Examples

### Example: main list 1-2-3-4-5-6, node 3 has child 7-8-9-10, node 8 (within that child branch) has its OWN child 11-12

| Step | Result | Why |
|---|---|---|
| Node 3's child branch (7-8-9-10) is spliced in right after node 3 | So far: 1,2,3,7,8,9,10,4,5,6 | Depth-first: fully process node 3's child before continuing to node 3's original next (which was 4) |
| Within that branch, node 8's OWN child (11-12) is spliced in right after node 8 | Final: 1,2,3,7,8,11,12,9,10,4,5,6 | The nested child is processed before continuing to node 8's original next (node 9) |
| Answer | [1,2,3,7,8,11,12,9,10,4,5,6] | Every child branch fully expanded in depth-first order |

### Example: main list 1-2, node 1 has child 3 (no further nesting)

| Step | Result | Why |
|---|---|---|
| Node 1's child (just node 3) is spliced in right after node 1, before node 1's original next (node 2) | [1,3,2] | The child branch, however short, is fully inserted before continuing at the original level |

---

## 5. How Should We Think?

Before building an entirely new list via a separate traversal-and-collect pass, notice that each child branch can be spliced directly into place, in a single forward walk, by carefully redirecting a few pointers at each node that has a child.

> 💡 **Building the Intuition**
> 
> Observation 1: Walking forward through the list, the moment a node with a child is found, that child branch needs to be inserted RIGHT THERE, before whatever originally came next.  
>   
> Observation 2: Splicing requires three pointer updates: the current node's next becomes the child's head; the child branch's TAIL (found by walking to the end of the child branch) needs its next set to whatever the current node's ORIGINAL next was; and that original next node's prev needs updating to point back to the child branch's tail.  
>   
> Observation 3: After splicing, simply continuing the SAME forward walk (node = node.next) naturally walks INTO the just-spliced child branch next, which is exactly the depth-first order required, including correctly handling any further nested children within that branch.  
>   
> Observation 4: No recursion or extra stack is strictly needed, since continuing the walk forward after splicing naturally reaches nested children in the correct order on its own.  
>   
> Recognizing that "splice in place, then simply keep walking forward" naturally produces depth-first order (without needing an explicit stack) is the key simplifying insight.

This is an in-place splicing technique: whenever a child is found, its branch is spliced directly into the main list, and continuing the SAME forward walk naturally achieves depth-first flattening.

---

## 6. Brute Force Solution

Recursively walk the structure in depth-first order (whenever a child is found, fully recurse into it before continuing), collecting values into a new list as they are visited.

### Step by step algorithm

- Walk the current level: for each node, record its value.
- If the node has a child, recursively process that ENTIRE child branch immediately (depth-first), before continuing to the current node's own next.

**python**

```python
def flatten(nodes, start):                                                  # nodes: list of {val, next, child} (indices, -1 = none)
    result = []
    def walk(idx):
        while idx != -1:
            result.append(nodes[idx]['val'])
            if nodes[idx]['child'] != -1:
                walk(nodes[idx]['child'])                                  # recursively flatten this child branch FIRST (depth-first order)
            idx = nodes[idx]['next']
    walk(start)
    return result


if __name__ == "__main__":
    nodes = [
        {"val": 1, "next": 1, "child": -1},
        {"val": 2, "next": -1, "child": 2},
        {"val": 3, "next": -1, "child": -1},
    ]
    print(flatten(nodes, 0))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> flatten(int[][] nodes, int start) {                              // nodes[i] = {val, next, child} (indices, -1 = none)
        List<Integer> result = new ArrayList<>();
        flattenHelper(nodes, start, result);
        return result;
    }

    void flattenHelper(int[][] nodes, int idx, List<Integer> result) {
        while (idx != -1) {
            result.add(nodes[idx][0]);
            if (nodes[idx][2] != -1) {
                flattenHelper(nodes, nodes[idx][2], result);                          // recursively flatten this child branch FIRST (depth-first order)
            }
            idx = nodes[idx][1];
        }
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[][] nodes = {{1, 1, -1}, {2, -1, 2}, {3, -1, -1}};
        System.out.println(solution.flatten(nodes, 0));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void flattenHelper(vector<array<int,3>>& nodes, int idx, vector<int>& result) {   // nodes[i] = {val, next, child} (indices, -1 = none)
    while (idx != -1) {
        result.push_back(nodes[idx][0]);
        if (nodes[idx][2] != -1) {
            flattenHelper(nodes, nodes[idx][2], result);                                // recursively flatten this child branch FIRST (depth-first order)
        }
        idx = nodes[idx][1];
    }
}

vector<int> flatten(vector<array<int,3>>& nodes, int start) {
    vector<int> result;
    flattenHelper(nodes, start, result);
    return result;
}

int main() {
    vector<array<int,3>> nodes = {{1, 1, -1}, {2, -1, 2}, {3, -1, -1}};
    vector<int> result = flatten(nodes, 0);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Recursing into a child BEFORE continuing to the current node's own next directly encodes the required depth-first flattening order.
- Building a brand new result list (rather than modifying pointers) makes the recursive logic simpler to express, at the cost of not producing an actual re-linked doubly linked list.

---

## 7. Analyze the Brute Force

Correctly visits every node in the required depth-first order, since child branches are always fully recursed into before continuing at the current level.

> **Time and Space Complexity**
> 
> **Time:** O(n), every node is visited exactly once.  
> **Space:** O(n) for the result list, plus O(d) recursion stack depth (d = maximum nesting depth).

**Limitation:** building a brand new result list does not actually produce the required re-linked doubly linked list structure (with correct next/prev pointers); an in-place splicing approach achieves the actual required structure directly.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force only collects values, not an actual re-linked structure. Instead, walk the list with a single pointer. Whenever the current node has a child, splice that child branch in directly: redirect the current node's next to the child's head, find the child branch's tail, and reconnect that tail to whatever originally followed the current node. Continuing the SAME forward walk then naturally proceeds into the newly spliced branch, achieving depth-first order without any explicit recursion or stack.

Walk node through the list. Whenever node.child exists: save next = node.next; set node.next = node.child and node.child.prev = node; clear node.child; walk to the child branch's tail; set tail.next = next (and next.prev = tail, if next exists). Then continue the outer walk with node = node.next as usual.

---

## 9. Optimized Solution

Splice each child branch in place as it is encountered, and simply continue walking forward to naturally achieve depth-first order.

### Dry run for main list 1-2, node 1 has child 3

| Step | Action | State |
|---|---|---|
| At node 1 | node.child = node 3 exists; save next = node 2 | - |
| Splice | node1.next = node3; node3.prev = node1; node1.child = null | 1 -> 3 -> (still needs reconnecting) |
| Find child tail | Child branch is just node 3 itself (no further next) | tail = node 3 |
| Reconnect | tail.next (node3.next) = saved next (node 2); node2.prev = node 3 | 1 -> 3 -> 2 |
| Continue walk | node = node.next = node 3 (the just-spliced child); node 3 has no child, continue to node 2; node 2 has no child, done | - |

> **Final answer**
> 
> The flattened list is [1,3,2], matching the expected result.

**python**

```python
def flatten(head):
    node = head
    while node:
        if node.child:
            next_node = node.next                                          # remember what originally came after this node
            child = node.child
            node.next = child                                              # splice: this node now connects directly to its child
            child.prev = node
            node.child = None

            tail = child                                                    # walk to the child branch's own tail
            while tail.next:
                tail = tail.next
            tail.next = next_node                                          # the child branch's tail reconnects to the ORIGINAL next
            if next_node:
                next_node.prev = tail
        node = node.next                                                    # continue forward (now walking INTO the just-spliced child)
    return head


if __name__ == "__main__":
    n3 = ListNode(3)
    n2 = ListNode(2)
    n1 = ListNode(1)
    n1.next = n2
    n2.prev = n1
    n1.child = n3
    result = flatten(n1)
    values = []
    node = result
    while node:
        values.append(node.val)
        node = node.next
    print(values)
```

**java**

```java
import java.util.*;

public class Main {
    Node flatten(Node head) {
        Node node = head;
        while (node != null) {
            if (node.child != null) {
                Node next = node.next;                                                 // remember what originally came after this node
                Node child = node.child;
                node.next = child;                                                       // splice: this node now connects directly to its child
                child.prev = node;
                node.child = null;

                Node tail = child;                                                       // walk to the child branch's own tail
                while (tail.next != null) tail = tail.next;
                tail.next = next;                                                        // the child branch's tail reconnects to the ORIGINAL next
                if (next != null) next.prev = tail;
            }
            node = node.next;                                                            // continue forward (now walking INTO the just-spliced child)
        }
        return head;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        Node n3 = new Node(3);
        Node n2 = new Node(2);
        Node n1 = new Node(1);
        n1.next = n2; n2.prev = n1;
        n1.child = n3;
        Node result = solution.flatten(n1);
        StringBuilder sb = new StringBuilder();
        while (result != null) { sb.append(result.val).append(" "); result = result.next; }
        System.out.println(sb.toString().trim());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

Node* flatten(Node* head) {
    Node* node = head;
    while (node) {
        if (node->child) {
            Node* next = node->next;                                                    // remember what originally came after this node
            Node* child = node->child;
            node->next = child;                                                           // splice: this node now connects directly to its child
            child->prev = node;
            node->child = nullptr;

            Node* tail = child;                                                            // walk to the child branch's own tail
            while (tail->next) tail = tail->next;
            tail->next = next;                                                             // the child branch's tail reconnects to the ORIGINAL next
            if (next) next->prev = tail;
        }
        node = node->next;                                                                 // continue forward (now walking INTO the just-spliced child)
    }
    return head;
}

int main() {
    Node* n3 = new Node(3);
    Node* n2 = new Node(2);
    Node* n1 = new Node(1);
    n1->next = n2; n2->prev = n1;
    n1->child = n3;
    Node* result = flatten(n1);
    while (result) { cout << result->val << " "; result = result->next; }
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n) overall: although finding each child branch's tail looks like it could add extra cost, each node's "next" pointer is followed at most a constant number of extra times in total, keeping the total work linear.  
> **Space:** O(1) extra, entirely in-place pointer manipulation (no recursion needed).

### Why This Works

Continuing the SAME outer forward walk after a splice is the key trick: since the current node now points directly at the (just-spliced) child's head, the very next iteration naturally walks INTO that child branch. If a node within that branch ALSO has its own child, the exact same splicing logic applies again, naturally handling arbitrarily deep nesting without any explicit recursion or stack, purely by continuing the same simple forward walk.

| Case | What happens |
|---|---|
| A node has no child | Simply continue forward, no splicing needed |
| A node has a child | Splice the child branch in directly (3 pointer updates), then continue forward, walking into the branch next |
| A nested node ALSO has a child | The same splicing logic applies again naturally, since the outer walk is now positioned inside that nested branch |

### Code walkthrough

- Saving "next" (the node's ORIGINAL next) before modifying node.next is essential, since it would otherwise be lost the moment node.next is reassigned.
- Finding the child branch's tail requires an inner walk (following .next until reaching a node with no next), which is where the child branch's reconnection point is.
- Clearing node.child after splicing prevents ever re-processing the same child link again, keeping the structure a clean single-level doubly linked list.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (recursive depth-first collection) | O(n) | O(n) result + O(d) recursion | Collects values correctly, but does not produce an actual re-linked structure |
| Optimized (in-place splicing, single walk) | O(n) | O(1) extra | Directly produces the required re-linked doubly linked list, no recursion needed |

---

## 11. Key Takeaways

Flattening a nested (multilevel) linked structure can often be done in a SINGLE forward walk with no explicit recursion: splicing each child branch in place, then simply continuing the same walk, naturally achieves depth-first order because the walk flows directly into the newly spliced nodes.

### Common mistakes

- Forgetting to save the node's ORIGINAL next pointer before overwriting it during the splice, losing track of where the child branch's tail needs to reconnect.
- Forgetting to update the reconnected node's prev pointer (not just its next), leaving the doubly linked list's backward pointers inconsistent.
- Using unnecessary recursion when a simple continued forward walk already handles nested children correctly on its own.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| Empty list | Returned as null/None directly, nothing to flatten |
| No node has any child at all | The list is already flat; the walk simply passes through without ever splicing |
| A child branch itself has no next (a single-node child) | Its tail is itself; reconnection still works correctly since the inner tail-finding walk handles this directly |

### Interview tips

- Explicitly stating that "continuing the outer walk after a splice naturally achieves depth-first order, without needing recursion" demonstrates a deeper understanding than simply describing a recursive solution.

> **If The Interviewer Says This, Think This**
> 
> "Flatten a NESTED/multilevel linked structure" points toward in-place splicing during a single forward walk, letting the walk naturally flow into (and out of) each spliced child branch.

### Interview Follow-up Questions

- Why does continuing the same outer walk after splicing correctly handle arbitrarily deep nesting? Because the walk's very next step lands on the child's head, and if THAT node also has a child, the same splicing logic simply triggers again.
- What is the actual total time complexity, given the extra "find the child branch's tail" inner walk? Still O(n) overall, since every node's next pointer is followed a bounded number of times in total across the whole process (each node is either the outer walk's current position exactly once, or part of exactly one tail-finding inner walk).
- How would you adapt this if children could ALSO have a "sibling child" (multiple child branches per node)? A different data model would be needed, and a stack-based or explicit recursive approach would likely become necessary to track multiple pending branches.

### Pattern Connections

- A specialized in-place splicing technique, conceptually related to the general linked-list re-linking skills built throughout this category, applied here to a genuinely nested (tree-like) linked structure rather than a flat one.

> **Complexity Summary**
> 
> Brute force: O(n) time, O(n) space + O(d) recursion.  
> Optimized (in-place splicing, single walk): O(n) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** In-place splicing during a single forward walk
- **Core Idea:** Whenever a child is found, splice its branch directly into the main list (redirect next/prev pointers around it), then simply continue the SAME walk, which naturally flows into the branch and achieves depth-first order without recursion
- **Time:** O(n)
- **Space:** O(1)
- **Most Important Observation:** Continuing the outer walk after a splice automatically produces depth-first traversal order, since the walk's next step lands directly on the spliced-in child
- **Interview Difficulty:** Hard
- **One-line memory trick:** On a child: next=node.next; node.next=child; find child's tail; tail.next=next; continue walking

---

# Practice in the code editor

## Problem

You are given a doubly linked list, which contains nodes that have a next pointer, a previous pointer, and an additional child pointer. This child pointer may or may not point to a separate doubly linked list, also containing these special nodes. These child lists may have one or more children of their own, and so on, to produce a multilevel data structure.

Given the head of the first level of the list, flatten the list so that all the nodes appear in a single-level, doubly linked list. Let curr be a node with a child list. The nodes in the child list should appear after curr and before curr.next in the flattened list.

Return the head of the flattened list. The nodes in the list must have all of their child pointers set as null.

This is a depth-first order: when a node has a child, the whole child list (itself flattened first) is inserted right after that node, and the rest of the original level continues after the last node of the child list.

Input format: the first line contains two integers n and start: the number of nodes and the index of the head node (-1 if the list is empty). Nodes are numbered 0 to n - 1 in the order of the following lines. Each of the next n lines describes one node with three integers: its value, the index of its next node (-1 if none) and the index of its child node (-1 if none). Previous pointers are not given; they are the reverse of the next pointers.

Output format: print the values of the flattened list from head to tail on one line, separated by single spaces. If the list is empty, print (empty).

## Examples

**Example 1**

```
Input:  head = [1,2,3,4,5,6,null,null,null,7,8,9,10,null,null,11,12]
Output: [1,2,3,7,8,11,12,9,10,4,5,6]
```

The first level is 1-2-3-4-5-6. Node 3 has the child list 7-8-9-10, and node 8 has the child list 11-12. Flattening the deepest level first turns the second level into 7-8-11-12-9-10, and inserting it between 3 and 4 gives 1-2-3-7-8-11-12-9-10-4-5-6.
**Example 2**

```
Input:  head = [1,2,null,3]
Output: [1,3,2]
```

Node 1 has next node 2 and child node 3. The child list [3] is placed between 1 and 2, giving 1-3-2.

## Constraints

- `0 <= number of nodes <= 1000`
- `1 <= Node.val <= 10^5`

## Hints

<details><summary>Hint 1</summary>

Walk the list with a single pointer; whenever the current node has a child, splice that entire branch in right after it.

</details>

<details><summary>Hint 2</summary>

To splice: save the node's original next, connect the node directly to its child's head, find the child branch's tail, then reconnect that tail to the saved original next.

</details>

<details><summary>Hint 3</summary>

Simply continuing the same forward walk after splicing naturally flows into the branch next, achieving depth-first order without any explicit recursion.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, start;
    cin >> n >> start;
    vector<int> val(n), nxt(n), child(n);
    for (int i = 0; i < n; i++) cin >> val[i] >> nxt[i] >> child[i];

    // Write your solution here.
    // Each node i has value val[i], next pointer nxt[i] (index or -1),
    // and child pointer child[i] (index or -1). "start" is the index of
    // the head node (or -1 if the list is empty). Flatten the multilevel
    // structure (splicing each child branch in right after its parent,
    // depth-first) and print the resulting flat list's values,
    // space-separated (or "(empty)" if empty).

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
        int start = sc.nextInt();
        int[] val = new int[n], nxt = new int[n], child = new int[n];
        for (int i = 0; i < n; i++) {
            val[i] = sc.nextInt();
            nxt[i] = sc.nextInt();
            child[i] = sc.nextInt();
        }

        // Write your solution here.
        // Each node i has value val[i], next pointer nxt[i] (index or -1),
        // and child pointer child[i] (index or -1). "start" is the index of
        // the head node (or -1 if the list is empty). Flatten the multilevel
        // structure (splicing each child branch in right after its parent,
        // depth-first) and print the resulting flat list's values,
        // space-separated (or "(empty)" if empty).
    }
}

```

**python**

```python
def main():
    n, start = map(int, input().split())
    val, nxt, child = [], [], []
    for _ in range(n):
        v, nx, c = map(int, input().split())
        val.append(v)
        nxt.append(nx)
        child.append(c)

    # Write your solution here.
    # Each node i has value val[i], next pointer nxt[i] (index or -1),
    # and child pointer child[i] (index or -1). "start" is the index of
    # the head node (or -1 if the list is empty). Flatten the multilevel
    # structure (splicing each child branch in right after its parent,
    # depth-first) and print the resulting flat list's values,
    # space-separated (or "(empty)" if empty).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, start] = data[0].split(' ').map(Number);
const val = [], nxt = [], child = [];
for (let i = 0; i < n; i++) {
  const [v, nx, c] = data[1 + i].split(' ').map(Number);
  val.push(v);
  nxt.push(nx);
  child.push(c);
}

// Write your solution here.
// Each node i has value val[i], next pointer nxt[i] (index or -1),
// and child pointer child[i] (index or -1). "start" is the index of
// the head node (or -1 if the list is empty). Flatten the multilevel
// structure (splicing each child branch in right after its parent,
// depth-first) and print the resulting flat list's values,
// space-separated (or "(empty)" if empty).

```

## Sample test cases

**Test 1**

Input:

```
12 0
1 1 -1
2 2 -1
3 3 6
4 4 -1
5 5 -1
6 -1 -1
7 7 -1
8 8 10
9 9 -1
10 -1 -1
11 11 -1
12 -1 -1
```

Expected output:

```
1 2 3 7 8 11 12 9 10 4 5 6
```
**Test 2**

Input:

```
3 0
1 1 2
2 -1 -1
3 -1 -1
```

Expected output:

```
1 3 2
```

