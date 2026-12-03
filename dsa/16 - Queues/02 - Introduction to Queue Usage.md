# Introduction to Queue Usage

*Queues › Basic Queue Usage*

Source: https://algorithmxlr8.io/dsa-topic/queues-basic-usage

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/queues-basic-usage-e91b721fbb4f86fa7ccd.mp4)

[![Video lesson](images/queues-basic-usage/video-poster.webp)](https://media.algorithmxlr8.io/dsa/queues-basic-usage-e91b721fbb4f86fa7ccd.mp4)

## Introduction

A **queue** is a list where items join at the back and leave from the front. The item that goes in first is the item that comes out first. This rule is called **FIFO**, short for first in first out.

Think of the line at a railway ticket counter. The person who came first gets the ticket first. A new person never jumps to the front. They join at the end and wait for their turn.

Software works the same way. Chat messages are delivered in the order they were sent, and bank transactions are handled one by one. In interviews the queue is the engine behind BFS, level order traversal and sliding window maximum.

By the end of this doc you will be able to spot where a queue fits and write the five most common queue patterns yourself.

![Tasks T1 to T4 join the back of a queue and are served from the front in the same order](images/queues-basic-usage/01-overview-a99ad858.png)

*Items join at the back and leave from the front in the same order.*

## 1. The Problem It Solves

Here is the simplest problem. Four tasks `T1`, `T2`, `T3` and `T4` arrive one after another. We must run them one at a time in the order they arrived.

### The Naive Way

The first idea is to keep the tasks in a plain array. To take the next task we read `arr[0]` and delete it.

But an array cannot keep a hole at index 0. Every remaining task must move one cell to the left. This move is called a **shift**.

![Removing T1 from index 0 makes T2, T3 and T4 each move one cell left](images/queues-basic-usage/02-naive-shift-9f0fdfa7.png)

*Deleting from the front of an array shifts every other element.*

| Removal | Task taken | Shifts | Array after |
|---|---|---|---|
| 1 | T1 | 3 | T2, T3, T4 |
| 2 | T2 | 2 | T3, T4 |
| 3 | T3 | 1 | T4 |
| 4 | T4 | 0 | empty |

That is 3 + 2 + 1 + 0 = **6** shifts just to take 4 tasks off the front.

### Why the Naive Way Is Slow

With n tasks the shifts add up to (n − 1) + (n − 2) + ... + 1 + 0. That is about n²/2 moves, written **O(n²)**.

For 100,000 tasks that is about 5 billion moves just to take items off the front. The tasks themselves have not even run yet.

Python `list.pop(0)` and Java `ArrayList.remove(0)` do exactly this shifting. They look like one step but each call costs O(n).

## 2. The Core Idea

A queue never shifts anything. It only remembers where the **front** is and where the **back** is. The front is the item that leaves next. The back is where a new item joins.

Adding at the back is called **enqueue**. Removing from the front is called **dequeue**. Each one touches only one end, so each one takes O(1) time.

![T1 leaves from the front while T2 to T4 wait and T5 joins at the back](images/queues-basic-usage/03-core-idea-b4037afd.png)

*Dequeue takes T1 from the front and enqueue adds T5 at the back.*

> 💡 **Enqueue at the back and dequeue from the front.** Whatever went in first comes out first.

Why does this keep the order right? A new item always joins behind every item already waiting. So it can only come out after all of them. The order of leaving is always the order of joining.

This one fact powers every pattern in this doc. Whenever older work must finish before newer work, a queue gives you that order for free.

## 3. Queue Operations in Code

Every language gives you a ready made queue. You need only four operations. Add at the back and remove from the front. Look at the front without removing it. Check whether the queue is empty.

| Language | Type | Enqueue | Dequeue | Front | Empty check |
|---|---|---|---|---|---|
| C++ | `queue` | `push(x)` | `pop()` | `front()` | `empty()` |
| Java | `ArrayDeque` | `offer(x)` | `poll()` | `peek()` | `isEmpty()` |
| Python | `deque` | `append(x)` | `popleft()` | `q[0]` | `not q` |
| C# | `Queue` | `Enqueue(x)` | `Dequeue()` | `Peek()` | `Count == 0` |
| Go | slice | `q = append(q, x)` | `q = q[1:]` | `q[0]` | `len(q) == 0` |

In C++ `pop()` removes the front but returns nothing. So read `front()` first and then call `pop()`.

Go has no queue type, so we use a slice. `q = q[1:]` only moves the start of the slice forward by one. No element is copied, so it is O(1).

### A Deque Has Two Open Ends

A **deque** is a double ended queue. You can add and remove at both the front and the back in O(1). We need it for the sliding window pattern later.

C++ has `deque` and Java has `ArrayDeque`. Python has `collections.deque`. C# has no deque type, so we use `LinkedList` with `AddLast`, `RemoveFirst` and `RemoveLast`. In Go a slice works again.

> **Note:** In Java prefer `ArrayDeque` for queues. It is faster than `LinkedList`. It throws an error if you offer `null`, so always check a child before you add it.

## 4. Task Scheduling

The plainest use of a queue is **task scheduling**. Tasks arrive in some order. A worker runs them one at a time in that same order.

Put `T1`, `T2`, `T3` and `T4` into the queue. The worker dequeues `T1` and runs it. When `T1` is done, `T2` is at the front and runs next. Then come `T3` and `T4`.

![T1 is done. T2 runs at the front while T3 and T4 wait](images/queues-basic-usage/04-task-scheduling-06af2287.png)

*After T1 finishes, T2 becomes the new front.*

| Step | Dequeued | Queue after |
|---|---|---|
| 0 | none | T1, T2, T3, T4 |
| 1 | T1 | T2, T3, T4 |
| 2 | T2 | T3, T4 |
| 3 | T3 | T4 |
| 4 | T4 | empty |

The tasks run as **T1, T2, T3, T4**. That is exactly the order they arrived in. Each dequeue is O(1), so four tasks cost four steps and no shifts.

Many real systems follow the same first come first served rule.

| Scenario | How the queue is used |
|---|---|
| Chat messages | Delivered in the order they were sent |
| Video buffering | Chunks are loaded and played in order |
| Food delivery apps | Orders are queued and dispatched in order |
| Bank transactions | Processed one by one in the order received |
| Printers | Documents print in the order they were sent |

## 5. Breadth First Search

**Breadth First Search (BFS)** is the most famous use of a queue in interviews. It visits a tree or graph **level by level**. First the start node, then every node one step away, then every node two steps away.

We will use this tree. Node 1 is the **root**, the node at the top. Its **children** are 2 and 3. Node 2 has children 4 and 5. Node 3 has children 6 and 7.

The **level** of a node is how many edges it sits below the root. Node 1 is at level 0. Nodes 2 and 3 are at level 1. Nodes 4 to 7 are at level 2.

![Binary tree with root 1, children 2 and 3, and leaves 4 to 7](images/queues-basic-usage/05-bfs-tree-8875773e.png)

*Nodes 2 and 3 are one level below 1. Nodes 4 to 7 are two levels below.*

### Why a Queue Gives Level Order

When we take a node out, we add its children at the back. Those children are one level deeper. They wait behind every node of the current level that is already in the queue.

So a whole level always comes out before the next level starts. Nobody has to sort anything.

### The BFS Loop

- Enqueue the root.
- While the queue is not empty, dequeue the front node and visit it.
- Enqueue its left child and then its right child. Skip a child that does not exist.

### Dry Run on the Tree

| Step | Dequeue | Enqueue | Queue after | Visited so far |
|---|---|---|---|---|
| 0 | none | 1 | [1] | none |
| 1 | 1 | 2, 3 | [2, 3] | 1 |
| 2 | 2 | 4, 5 | [3, 4, 5] | 1, 2 |
| 3 | 3 | 6, 7 | [4, 5, 6, 7] | 1, 2, 3 |
| 4 | 4 | none | [5, 6, 7] | 1 to 4 |
| 5 | 5 | none | [6, 7] | 1 to 5 |
| 6 | 6 | none | [7] | 1 to 6 |
| 7 | 7 | none | [ ] | 1 to 7 |

Look at step 3. Node 3 leaves and its children 6 and 7 join behind 4 and 5. Now the queue holds the whole of level 2 and nothing else.

![Node 3 is dequeued. Nodes 4 and 5 wait and 6 and 7 are enqueued at the back](images/queues-basic-usage/06-bfs-step-3fbc481e.png)

*After step 3 the queue holds all of level 2.*

Nodes 4 to 7 have no children, so steps 4 to 7 only remove them. The queue is empty after step 7 and BFS ends. The visit order is **1, 2, 3, 4, 5, 6, 7**.

> **Note:** In a graph one node can be reached from two neighbours. Mark a node as visited when you enqueue it. Otherwise it can enter the queue twice.

## 6. Level Order Traversal

**Level order traversal** is BFS on a tree where the answer must be grouped by level. For our tree the answer is `[[1], [2, 3], [4, 5, 6, 7]]`.

Plain BFS gives 1 to 7 in one line. It does not tell us where one level ends and the next one begins.

### The Level Size Trick

At the start of each round, count the nodes in the queue. Call this number `levelSize`. At that moment the queue holds exactly one full level and nothing else.

Now dequeue exactly `levelSize` nodes and put them in one group. Their children go to the back. When the round ends, the queue holds exactly the next level.

![Level 0 starts with queue 1 and levelSize 1. Level 1 starts with 2 and 3 and levelSize 2. Level 2 starts with 4 to 7 and levelSize 4](images/queues-basic-usage/07-level-order-ce6d511c.png)

*The queue size at the start of a level is the number of nodes in that level.*

| Level | Queue at start | levelSize | Nodes taken | Children added |
|---|---|---|---|---|
| 0 | [1] | 1 | 1 | 2, 3 |
| 1 | [2, 3] | 2 | 2, 3 | 4, 5, 6, 7 |
| 2 | [4, 5, 6, 7] | 4 | 4, 5, 6, 7 | none |

After level 2 the queue is empty. The three groups give **[[1], [2, 3], [4, 5, 6, 7]]**.

> 💡 **Read `levelSize` before the inner loop starts.** The queue grows while children are added. Reading the size inside the loop mixes two levels.

## 7. Generating Binary Numbers

Here is a less obvious use. Print the first `n` binary numbers in increasing order. For `n = 6` the answer is **1, 10, 11, 100, 101, 110**. These are 1 to 6 written in base 2.

Notice a pattern. Every binary number makes two bigger ones when you add a 0 or a 1 at the end. From `1` we get `10` and `11`. From `10` we get `100` and `101`.

![Tree of binary strings. 1 makes 10 and 11. 10 makes 100 and 101. 11 makes 110 and 111. The first six are printed and 111 still waits](images/queues-basic-usage/08-binary-tree-88e1a675.png)

*Each number adds a 0 and a 1 at the end. The queue reads this tree level by level.*

### Why the Order Comes Out Right

This is BFS again, on the tree of strings above. Every number with fewer digits is handled before any longer number.

Inside one length, the children of a smaller parent come first. The child ending in 0 also comes before the child ending in 1. So every number comes out smaller than the one after it.

### The Loop

- Enqueue the string `"1"`.
- Repeat n times. Dequeue the front string, call it `front`, and add it to the answer.
- Enqueue `front + "0"` and then `front + "1"`.

### Dry Run for n = 6

| Round | Dequeue (front) | Enqueue | Queue after |
|---|---|---|---|
| 1 | 1 | 10, 11 | [10, 11] |
| 2 | 10 | 100, 101 | [11, 100, 101] |
| 3 | 11 | 110, 111 | [100, 101, 110, 111] |
| 4 | 100 | 1000, 1001 | [101, 110, 111, 1000, 1001] |
| 5 | 101 | 1010, 1011 | [110, 111, 1000, 1001, 1010, 1011] |
| 6 | 110 | 1100, 1101 | [111, 1000, 1001, 1010, 1011, 1100, 1101] |

After 6 rounds the answer is **1, 10, 11, 100, 101, 110**. The 7 strings left in the queue are never printed. Each round removes one string and adds two, so n rounds leave n + 1 strings behind.

> **Note:** We never compare two numbers here. The order in which they join the queue is already the right order.

## 8. Sliding Window Maximum With a Deque

The last pattern uses a deque. A **window** is a block of k neighbouring cells that slides right one step at a time. Given `arr = [3, 1, 5, 2, 4]` and `k = 3`, find the **maximum of every window**.

There are 3 windows. They are [3, 1, 5] and [1, 5, 2] and [5, 2, 4]. The maximum of each one is 5, so the answer is [5, 5, 5].

The naive way scans all k cells of every window. That costs O(n × k). A deque brings it down to O(n).

### Keep Only Useful Candidates

The deque stores **indices**, not values. The values at those indices always go down from front to back. A deque kept in sorted order like this is called a **monotonic deque**.

Why can we throw elements away? Say a new value `arr[i]` arrives and an older value in the deque is smaller. The older one leaves the window first. While both are inside, the new one is bigger. So the older one can never be a maximum again.

- **Expire the front.** If the front index is less than `i − k + 1`, it is outside the window. Remove it.
- **Drop smaller values from the back.** While the value at the back is less than `arr[i]`, remove it.
- **Add `i` at the back.**
- **Record the answer.** Once `i ≥ k − 1` a full window exists. The value at the front index is its maximum.

### Build Up the Deque

At `i = 0` the deque is empty, so we add 0. At `i = 1` the value 1 is smaller than 3, so nothing is dropped and we add 1. The deque is [0, 1] with values 3 and 1. No window is complete yet.

### First Window

At `i = 2` the value 5 arrives. The back value 1 is smaller than 5, so index 1 is dropped. The next back value 3 is also smaller, so index 0 is dropped too. We add 2 and the deque is [2].

The window 3, 1, 5 is complete. Its maximum is `arr[2]` = **5**.

![Window 3, 1, 5. Indices 0 and 1 are dropped when 5 enters. The deque is 2 and the max is 5](images/queues-basic-usage/09-window-1-42292f7e.png)

*5 removes the smaller 3 and 1. They can never be a maximum again.*

### Second Window

At `i = 3` the value 2 arrives. The front index 2 is not less than 3 − 3 + 1 = 1, so it stays. The back value 5 is not smaller than 2, so nothing is dropped.

We add 3 and the deque is [2, 3] with values 5 and 2. The maximum is **5**.

![Window 1, 5, 2. Index 0 is outside and index 1 was dropped earlier. The deque is 2, 3 and the max is 5](images/queues-basic-usage/10-window-2-c03ec82e.png)

*2 is smaller than 5, so it waits behind 5 in the deque.*

### Third Window

At `i = 4` the value 4 arrives. The front index 2 is not less than 4 − 3 + 1 = 2, so it is still inside. The back value 2 is smaller than 4, so index 3 is dropped. The next back value 5 is not smaller, so we stop.

We add 4 and the deque is [2, 4] with values 5 and 4. The maximum is **5**.

![Window 5, 2, 4. Index 3 is dropped when 4 enters. The deque is 2, 4 and the max is 5](images/queues-basic-usage/11-window-3-0749e5ce.png)

*4 removes the smaller 2 and waits behind 5.*

| i | arr[i] | Expired | Dropped from back | Deque (indices) | Values | Max |
|---|---|---|---|---|---|---|
| 0 | 3 | none | none | [0] | 3 | not yet |
| 1 | 1 | none | none | [0, 1] | 3, 1 | not yet |
| 2 | 5 | none | 1, 0 | [2] | 5 | 5 |
| 3 | 2 | none | none | [2, 3] | 5, 2 | 5 |
| 4 | 4 | none | 3 | [2, 4] | 5, 4 | 5 |

The answer is **[5, 5, 5]**. In this small example the front never expires. With one more cell, index 2 would expire at `i = 5` because 2 is less than 5 − 3 + 1 = 3.

> **Note:** Store indices and not values. A value alone cannot tell you whether it has already left the window.

## 9. Code Implementation

The program has one function for each pattern in this doc. `processTasks` runs tasks in arrival order. `bfs` returns the visit order of a tree. `levelOrder` returns the nodes grouped by level.

`generateBinary` returns the first n binary numbers as strings. `maxInWindows` returns the maximum of every window of size k. `main` builds the tree 1 to 7 and runs every example from the dry runs. C# uses PascalCase names and Python uses snake_case names.

**cpp**

```cpp
#include <iostream>
#include <queue>
#include <deque>
#include <vector>
#include <string>
using namespace std;

struct TreeNode {
    int val;
    TreeNode* left;
    TreeNode* right;
    TreeNode(int v) : val(v), left(nullptr), right(nullptr) {}
};

vector<string> processTasks(const vector<string>& tasks) {
    queue<string> q;
    for (const string& task : tasks) {
        q.push(task);
    }
    vector<string> done;
    while (!q.empty()) {
        done.push_back(q.front());
        q.pop();
    }
    return done;
}

vector<int> bfs(TreeNode* root) {
    vector<int> order;
    if (root == nullptr) {
        return order;
    }
    queue<TreeNode*> q;
    q.push(root);
    while (!q.empty()) {
        TreeNode* node = q.front();
        q.pop();
        order.push_back(node->val);
        if (node->left != nullptr) {
            q.push(node->left);
        }
        if (node->right != nullptr) {
            q.push(node->right);
        }
    }
    return order;
}

vector<vector<int>> levelOrder(TreeNode* root) {
    vector<vector<int>> levels;
    if (root == nullptr) {
        return levels;
    }
    queue<TreeNode*> q;
    q.push(root);
    while (!q.empty()) {
        int levelSize = q.size();
        vector<int> level;
        for (int i = 0; i < levelSize; i++) {
            TreeNode* node = q.front();
            q.pop();
            level.push_back(node->val);
            if (node->left != nullptr) {
                q.push(node->left);
            }
            if (node->right != nullptr) {
                q.push(node->right);
            }
        }
        levels.push_back(level);
    }
    return levels;
}

vector<string> generateBinary(int n) {
    vector<string> result;
    queue<string> q;
    q.push("1");
    for (int i = 0; i < n; i++) {
        string front = q.front();
        q.pop();
        result.push_back(front);
        q.push(front + "0");
        q.push(front + "1");
    }
    return result;
}

vector<int> maxInWindows(const vector<int>& arr, int k) {
    vector<int> result;
    deque<int> dq;
    for (int i = 0; i < (int)arr.size(); i++) {
        if (!dq.empty() && dq.front() < i - k + 1) {
            dq.pop_front();
        }
        while (!dq.empty() && arr[dq.back()] < arr[i]) {
            dq.pop_back();
        }
        dq.push_back(i);
        if (i >= k - 1) {
            result.push_back(arr[dq.front()]);
        }
    }
    return result;
}

int main() {
    vector<TreeNode*> nodes;
    for (int v = 0; v <= 7; v++) {
        nodes.push_back(new TreeNode(v));
    }
    for (int v = 1; v <= 3; v++) {
        nodes[v]->left = nodes[2 * v];
        nodes[v]->right = nodes[2 * v + 1];
    }
    TreeNode* root = nodes[1];

    cout << "Tasks:";
    for (const string& task : processTasks({"T1", "T2", "T3", "T4"})) {
        cout << " " << task;
    }
    cout << endl;

    cout << "BFS:";
    for (int v : bfs(root)) {
        cout << " " << v;
    }
    cout << endl;

    cout << "Levels:";
    for (const vector<int>& level : levelOrder(root)) {
        cout << " [";
        for (int i = 0; i < (int)level.size(); i++) {
            cout << (i > 0 ? ", " : "") << level[i];
        }
        cout << "]";
    }
    cout << endl;

    cout << "Binary:";
    for (const string& s : generateBinary(6)) {
        cout << " " << s;
    }
    cout << endl;

    cout << "Window max:";
    for (int v : maxInWindows({3, 1, 5, 2, 4}, 3)) {
        cout << " " << v;
    }
    cout << endl;
    return 0;
}
```

**java**

```java
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Deque;
import java.util.List;
import java.util.Queue;

public class Main {
    static List<String> processTasks(String[] tasks) {
        Queue<String> q = new ArrayDeque<>();
        for (String task : tasks) {
            q.offer(task);
        }
        List<String> done = new ArrayList<>();
        while (!q.isEmpty()) {
            done.add(q.poll());
        }
        return done;
    }

    static List<Integer> bfs(TreeNode root) {
        List<Integer> order = new ArrayList<>();
        if (root == null) {
            return order;
        }
        Queue<TreeNode> q = new ArrayDeque<>();
        q.offer(root);
        while (!q.isEmpty()) {
            TreeNode node = q.poll();
            order.add(node.val);
            if (node.left != null) {
                q.offer(node.left);
            }
            if (node.right != null) {
                q.offer(node.right);
            }
        }
        return order;
    }

    static List<List<Integer>> levelOrder(TreeNode root) {
        List<List<Integer>> levels = new ArrayList<>();
        if (root == null) {
            return levels;
        }
        Queue<TreeNode> q = new ArrayDeque<>();
        q.offer(root);
        while (!q.isEmpty()) {
            int levelSize = q.size();
            List<Integer> level = new ArrayList<>();
            for (int i = 0; i < levelSize; i++) {
                TreeNode node = q.poll();
                level.add(node.val);
                if (node.left != null) {
                    q.offer(node.left);
                }
                if (node.right != null) {
                    q.offer(node.right);
                }
            }
            levels.add(level);
        }
        return levels;
    }

    static List<String> generateBinary(int n) {
        List<String> result = new ArrayList<>();
        Queue<String> q = new ArrayDeque<>();
        q.offer("1");
        for (int i = 0; i < n; i++) {
            String front = q.poll();
            result.add(front);
            q.offer(front + "0");
            q.offer(front + "1");
        }
        return result;
    }

    static List<Integer> maxInWindows(int[] arr, int k) {
        List<Integer> result = new ArrayList<>();
        Deque<Integer> dq = new ArrayDeque<>();
        for (int i = 0; i < arr.length; i++) {
            if (!dq.isEmpty() && dq.peekFirst() < i - k + 1) {
                dq.pollFirst();
            }
            while (!dq.isEmpty() && arr[dq.peekLast()] < arr[i]) {
                dq.pollLast();
            }
            dq.offerLast(i);
            if (i >= k - 1) {
                result.add(arr[dq.peekFirst()]);
            }
        }
        return result;
    }

    public static void main(String[] args) {
        TreeNode[] nodes = new TreeNode[8];
        for (int v = 1; v <= 7; v++) {
            nodes[v] = new TreeNode(v);
        }
        for (int v = 1; v <= 3; v++) {
            nodes[v].left = nodes[2 * v];
            nodes[v].right = nodes[2 * v + 1];
        }
        TreeNode root = nodes[1];

        System.out.println("Tasks: " + String.join(" ", processTasks(new String[] {"T1", "T2", "T3", "T4"})));

        StringBuilder sb = new StringBuilder("BFS:");
        for (int v : bfs(root)) {
            sb.append(" ").append(v);
        }
        System.out.println(sb);

        sb = new StringBuilder("Levels:");
        for (List<Integer> level : levelOrder(root)) {
            sb.append(" ").append(level);
        }
        System.out.println(sb);

        System.out.println("Binary: " + String.join(" ", generateBinary(6)));

        sb = new StringBuilder("Window max:");
        for (int v : maxInWindows(new int[] {3, 1, 5, 2, 4}, 3)) {
            sb.append(" ").append(v);
        }
        System.out.println(sb);
    }
}

class TreeNode {
    int val;
    TreeNode left;
    TreeNode right;

    TreeNode(int val) {
        this.val = val;
    }
}

```

**python**

```python
from collections import deque


class TreeNode:
    def __init__(self, val):
        self.val = val
        self.left = None
        self.right = None


def process_tasks(tasks):
    q = deque()
    for task in tasks:
        q.append(task)
    done = []
    while q:
        done.append(q.popleft())
    return done


def bfs(root):
    order = []
    if root is None:
        return order
    q = deque([root])
    while q:
        node = q.popleft()
        order.append(node.val)
        if node.left is not None:
            q.append(node.left)
        if node.right is not None:
            q.append(node.right)
    return order


def level_order(root):
    levels = []
    if root is None:
        return levels
    q = deque([root])
    while q:
        level_size = len(q)
        level = []
        for i in range(level_size):
            node = q.popleft()
            level.append(node.val)
            if node.left is not None:
                q.append(node.left)
            if node.right is not None:
                q.append(node.right)
        levels.append(level)
    return levels


def generate_binary(n):
    result = []
    q = deque(["1"])
    for i in range(n):
        front = q.popleft()
        result.append(front)
        q.append(front + "0")
        q.append(front + "1")
    return result


def max_in_windows(arr, k):
    result = []
    dq = deque()
    for i in range(len(arr)):
        if dq and dq[0] < i - k + 1:
            dq.popleft()
        while dq and arr[dq[-1]] < arr[i]:
            dq.pop()
        dq.append(i)
        if i >= k - 1:
            result.append(arr[dq[0]])
    return result


if __name__ == "__main__":
    nodes = [None] + [TreeNode(v) for v in range(1, 8)]
    for v in range(1, 4):
        nodes[v].left = nodes[2 * v]
        nodes[v].right = nodes[2 * v + 1]
    root = nodes[1]

    print("Tasks:", " ".join(process_tasks(["T1", "T2", "T3", "T4"])))
    print("BFS:", " ".join(str(v) for v in bfs(root)))
    print("Levels:", " ".join(str(level) for level in level_order(root)))
    print("Binary:", " ".join(generate_binary(6)))
    print("Window max:", " ".join(str(v) for v in max_in_windows([3, 1, 5, 2, 4], 3)))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class TreeNode
{
    public int Val;
    public TreeNode Left;
    public TreeNode Right;

    public TreeNode(int val)
    {
        Val = val;
    }
}

class Program
{
    static List<string> ProcessTasks(string[] tasks)
    {
        Queue<string> q = new Queue<string>();
        foreach (string task in tasks)
        {
            q.Enqueue(task);
        }
        List<string> done = new List<string>();
        while (q.Count > 0)
        {
            done.Add(q.Dequeue());
        }
        return done;
    }

    static List<int> Bfs(TreeNode root)
    {
        List<int> order = new List<int>();
        if (root == null)
        {
            return order;
        }
        Queue<TreeNode> q = new Queue<TreeNode>();
        q.Enqueue(root);
        while (q.Count > 0)
        {
            TreeNode node = q.Dequeue();
            order.Add(node.Val);
            if (node.Left != null)
            {
                q.Enqueue(node.Left);
            }
            if (node.Right != null)
            {
                q.Enqueue(node.Right);
            }
        }
        return order;
    }

    static List<List<int>> LevelOrder(TreeNode root)
    {
        List<List<int>> levels = new List<List<int>>();
        if (root == null)
        {
            return levels;
        }
        Queue<TreeNode> q = new Queue<TreeNode>();
        q.Enqueue(root);
        while (q.Count > 0)
        {
            int levelSize = q.Count;
            List<int> level = new List<int>();
            for (int i = 0; i < levelSize; i++)
            {
                TreeNode node = q.Dequeue();
                level.Add(node.Val);
                if (node.Left != null)
                {
                    q.Enqueue(node.Left);
                }
                if (node.Right != null)
                {
                    q.Enqueue(node.Right);
                }
            }
            levels.Add(level);
        }
        return levels;
    }

    static List<string> GenerateBinary(int n)
    {
        List<string> result = new List<string>();
        Queue<string> q = new Queue<string>();
        q.Enqueue("1");
        for (int i = 0; i < n; i++)
        {
            string front = q.Dequeue();
            result.Add(front);
            q.Enqueue(front + "0");
            q.Enqueue(front + "1");
        }
        return result;
    }

    static List<int> MaxInWindows(int[] arr, int k)
    {
        List<int> result = new List<int>();
        LinkedList<int> dq = new LinkedList<int>();
        for (int i = 0; i < arr.Length; i++)
        {
            if (dq.Count > 0 && dq.First.Value < i - k + 1)
            {
                dq.RemoveFirst();
            }
            while (dq.Count > 0 && arr[dq.Last.Value] < arr[i])
            {
                dq.RemoveLast();
            }
            dq.AddLast(i);
            if (i >= k - 1)
            {
                result.Add(arr[dq.First.Value]);
            }
        }
        return result;
    }

    static void Main()
    {
        TreeNode[] nodes = new TreeNode[8];
        for (int v = 1; v <= 7; v++)
        {
            nodes[v] = new TreeNode(v);
        }
        for (int v = 1; v <= 3; v++)
        {
            nodes[v].Left = nodes[2 * v];
            nodes[v].Right = nodes[2 * v + 1];
        }
        TreeNode root = nodes[1];

        Console.WriteLine("Tasks: " + string.Join(" ", ProcessTasks(new string[] { "T1", "T2", "T3", "T4" })));
        Console.WriteLine("BFS: " + string.Join(" ", Bfs(root)));
        List<string> parts = new List<string>();
        foreach (List<int> level in LevelOrder(root))
        {
            parts.Add("[" + string.Join(", ", level) + "]");
        }
        Console.WriteLine("Levels: " + string.Join(" ", parts));
        Console.WriteLine("Binary: " + string.Join(" ", GenerateBinary(6)));
        Console.WriteLine("Window max: " + string.Join(" ", MaxInWindows(new int[] { 3, 1, 5, 2, 4 }, 3)));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type TreeNode struct {
	Val   int
	Left  *TreeNode
	Right *TreeNode
}

func processTasks(tasks []string) []string {
	q := []string{}
	for _, task := range tasks {
		q = append(q, task)
	}
	done := []string{}
	for len(q) > 0 {
		done = append(done, q[0])
		q = q[1:]
	}
	return done
}

func bfs(root *TreeNode) []int {
	order := []int{}
	if root == nil {
		return order
	}
	q := []*TreeNode{root}
	for len(q) > 0 {
		node := q[0]
		q = q[1:]
		order = append(order, node.Val)
		if node.Left != nil {
			q = append(q, node.Left)
		}
		if node.Right != nil {
			q = append(q, node.Right)
		}
	}
	return order
}

func levelOrder(root *TreeNode) [][]int {
	levels := [][]int{}
	if root == nil {
		return levels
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
		levels = append(levels, level)
	}
	return levels
}

func generateBinary(n int) []string {
	result := []string{}
	q := []string{"1"}
	for i := 0; i < n; i++ {
		front := q[0]
		q = q[1:]
		result = append(result, front)
		q = append(q, front+"0")
		q = append(q, front+"1")
	}
	return result
}

func maxInWindows(arr []int, k int) []int {
	result := []int{}
	dq := []int{}
	for i := 0; i < len(arr); i++ {
		if len(dq) > 0 && dq[0] < i-k+1 {
			dq = dq[1:]
		}
		for len(dq) > 0 && arr[dq[len(dq)-1]] < arr[i] {
			dq = dq[:len(dq)-1]
		}
		dq = append(dq, i)
		if i >= k-1 {
			result = append(result, arr[dq[0]])
		}
	}
	return result
}

func main() {
	nodes := make([]*TreeNode, 8)
	for v := 1; v <= 7; v++ {
		nodes[v] = &TreeNode{Val: v}
	}
	for v := 1; v <= 3; v++ {
		nodes[v].Left = nodes[2*v]
		nodes[v].Right = nodes[2*v+1]
	}
	root := nodes[1]

	fmt.Println("Tasks:", strings.Join(processTasks([]string{"T1", "T2", "T3", "T4"}), " "))
	fmt.Println("BFS:", strings.Trim(fmt.Sprint(bfs(root)), "[]"))
	parts := []string{}
	for _, level := range levelOrder(root) {
		parts = append(parts, strings.ReplaceAll(fmt.Sprint(level), " ", ", "))
	}
	fmt.Println("Levels:", strings.Join(parts, " "))
	fmt.Println("Binary:", strings.Join(generateBinary(6), " "))
	fmt.Println("Window max:", strings.Trim(fmt.Sprint(maxInWindows([]int{3, 1, 5, 2, 4}, 3)), "[]"))
}
```

All five versions print the same five lines.

| Line | Printed |
|---|---|
| Tasks | T1 T2 T3 T4 |
| BFS | 1 2 3 4 5 6 7 |
| Levels | [1] [2, 3] [4, 5, 6, 7] |
| Binary | 1 10 11 100 101 110 |
| Window max | 5 5 5 |

- In `bfs` and `levelOrder` a child is enqueued only when it is not null. A missing child in the queue would crash the next dequeue.
- `levelSize` is read once before the inner `for` loop. The loop then takes exactly one level out of the queue.
- In `generateBinary` each round dequeues one string and enqueues two. That is why the queue keeps growing by one string per round.
- In `maxInWindows` the first `if` removes the front index once it is less than `i − k + 1`. That index has left the window.
- The inner `while` pops smaller values from the back. This keeps the values falling from front to back, so the front is always the window maximum.
- Go uses a slice for both the queue and the deque. C# uses `Queue` for the queue and `LinkedList` for the deque.

## 10. Time and Space Complexity

Every queue and deque operation touches only one end. So each enqueue and each dequeue costs O(1).

| Operation or Approach | Time | Space | Why |
|---|---|---|---|
| Enqueue, dequeue, front | O(1) | O(1) | Only one end is touched |
| Array with delete at index 0 | O(n) per removal | O(1) | Every other element shifts left |
| Task scheduling | O(n) | O(n) | Each task goes in and out once |
| BFS and level order | O(n) | O(w) | Each node goes in and out once |
| Generate n binary numbers | O(n log n) | O(n log n) | About n strings of about log n digits |
| Sliding window maximum | O(n) | O(k) | Each index is added once and removed at most once |

In BFS every node is enqueued once and dequeued once, so the time is O(n). Here **w** means the number of nodes in the widest level. The queue never holds much more than one level. In a full binary tree the bottom level has about n/2 nodes, so w can be as big as O(n).

The binary number with value i has about log₂ i digits. Building and storing each string costs that many steps. So n rounds cost O(n log n) time and the strings in the queue take O(n log n) characters.

In the sliding window the inner `while` looks like it could make the work O(n × k). It cannot. Each index enters the deque once and leaves at most once, so all the pops together are at most n. The deque only holds indices inside the window, so its size is at most k.

## 11. Common Mistakes

These are the bugs beginners hit most often with queues.

- **Removing from the front of a plain list.** Python `list.pop(0)` and Java `ArrayList.remove(0)` shift every element and cost O(n). Fix: use `collections.deque`, `ArrayDeque` or another real queue type.
- **Enqueueing null children.** Adding `node.left` without a check puts null in the queue. Java `ArrayDeque` throws an error and other languages crash on the next dequeue. Fix: check that the child exists first.
- **Reading the queue size inside the level loop.** The size grows as children are added, so two levels get mixed. Fix: save `levelSize` before the inner loop.
- **Using pop to read the front in C++.** `q.pop()` removes the front but returns nothing. Fix: read `q.front()` first and then call `q.pop()`.
- **Storing values in the window deque.** A value cannot tell you when it has left the window. Fix: store indices and compare the front index with `i − k + 1`.
- **Marking graph nodes visited too late.** If you mark a node only when you dequeue it, two neighbours can enqueue it twice. Fix: mark it as visited when you enqueue it.

## 12. When To Use It

Look for these signals in the problem statement.

- Items must be handled **in the order they arrive**. Use a simple queue.
- The question says **level by level** or asks for the **fewest steps** or the **nearest** cell. Use BFS with a queue.
- It asks for the **maximum or minimum of every window**. Use a monotonic deque.
- It says **highest priority first**. Use a priority queue. That is a heap and not a plain FIFO queue.

![Decision chart that picks a simple queue, BFS, a monotonic deque or a priority queue from the problem signal](images/queues-basic-usage/12-when-to-use-7484349c.png)

*Ask these questions in order to pick the right kind of queue.*

### Classic Problems

- Binary Tree Level Order Traversal, LeetCode 102 (level size trick)
- Rotting Oranges, LeetCode 994 (BFS on a grid)
- Sliding Window Maximum, LeetCode 239 (monotonic deque)
- Implement Queue using Stacks, LeetCode 232 (queue basics)
- Generate binary numbers from 1 to n (queue of strings)

## 13. Key Takeaways

- A queue is FIFO. Items join at the back with enqueue and leave from the front with dequeue.
- Both operations are O(1). Deleting from the front of a plain array is O(n), so always use a real queue type.
- BFS works because children join behind the current level. A whole level always leaves before the next one starts.
- For level order traversal save `levelSize` before the inner loop. That many dequeues is exactly one level.
- A queue can give items in sorted order without sorting, as with the binary numbers 1, 10, 11, 100, 101, 110.
- A monotonic deque of indices gives the maximum of every window in O(n). Smaller values behind a bigger new value are dropped for good.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Number of Recent Calls](https://leetcode.com/problems/number-of-recent-calls/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Queues/number-of-recent-calls.md) |
| 2 | [Time Needed to Buy Tickets](https://leetcode.com/problems/time-needed-to-buy-tickets/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Queues/time-needed-to-buy-tickets.md) |
| 3 | [Reveal Cards In Increasing Order](https://leetcode.com/problems/reveal-cards-in-increasing-order/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Queues/reveal-cards-in-increasing-order.md) |
