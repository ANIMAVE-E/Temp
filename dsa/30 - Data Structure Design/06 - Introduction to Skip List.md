# Introduction to Skip List

*Data Structure Design › Skip List*

> Learn how a skip list uses randomized express lane levels on top of a sorted linked list to achieve expected O(log n) search without any rotations

Source: https://algorithmxlr8.io/dsa-topic/data-structure-design-skip-list

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/data-structure-design-skip-list-bef3110b2c299aca1d42.mp4)

[![Video lesson](images/data-structure-design-skip-list/video-poster.webp)](https://media.algorithmxlr8.io/dsa/data-structure-design-skip-list-bef3110b2c299aca1d42.mp4)

## Introduction

A **skip list** is a sorted linked list with extra **express lanes** stacked on top of it. The lanes let a search jump over many nodes at once instead of walking one node at a time.

Think of a metro line with local and express trains. The local train stops at every station. The express train stops only at a few big stations. You ride the express first and switch to the local train near your stop.

On average a skip list does search, insert and delete in O(log n) time. A balanced binary search tree does the same, but a skip list needs much simpler code and no rotations. Redis uses it for sorted sets. LeetCode 1206 asks you to build one.

By the end you will be able to trace every operation by hand on the list 1, 3, 5, 7, 9 and write a skip list yourself.

![Skip list of 1, 3, 5, 7, 9: level 0 holds all five, level 1 holds 1, 5, 9 and level 2 holds 1 and 9](images/data-structure-design-skip-list/01-overview-711a6692.png)

*Level 0 holds every value. Each higher level is an express lane with fewer nodes.*

## 1. The Problem It Solves

We want a collection that stays **sorted**. It must let us search for a value, insert a value and delete a value quickly. Our example values are 1, 3, 5, 7 and 9.

### The Naive Way

Keep the values in a **sorted linked list**. A linked list is a chain of nodes where each node points to the next one. Inserting is cheap once you are at the right spot, because you only change two pointers.

The trouble is getting to that spot. A linked list has no index, so you cannot jump to the middle like binary search does on an array. To find 7 you must walk through 1, 3, 5 and 7 one node at a time.

![Plain sorted linked list head, 1, 3, 5, 7, 9. Nodes 1, 3 and 5 are walked before 7 is found](images/data-structure-design-skip-list/02-naive-b03a4dff.png)

*A plain list must visit 1, 3 and 5 before it reaches 7.*

### Why the Naive Way Is Slow

Search in a sorted linked list costs **O(n)**. Insert and delete need that search first, so they cost O(n) too. For one million values an average search walks about 500,000 nodes.

A sorted array allows binary search in O(log n). But insert and delete must shift elements, and that costs O(n). A balanced binary search tree fixes both problems. Its rotations, though, are long and tricky to code.

## 2. The Core Idea

Now add a second list on top of the sorted list. It holds only some of the nodes, roughly every second one. A search runs along this upper list first and skips about half of the nodes.

Then add a third list on top. It holds roughly every second node of the second list. Keep going like this. Each list above has about half the nodes of the list below it.

![Level 0 has n nodes, level 1 about n/2, level 2 about n/4, halving up to a top level with about 1 node, giving about log2 n levels](images/data-structure-design-skip-list/03-core-idea-ad402fd6.png)

*Halving the nodes on each level gives about log2 n levels.*

If you halve n again and again, you reach 1 after about log2 n steps. So there are about **log2 n levels**. A search spends only a couple of steps on each level. That is why the whole search costs about O(log n).

Keeping exactly every second node would break after each insert. So a skip list does not try to be exact. Every new node **flips a coin** to decide how high it goes. On average half the nodes reach level 1 and a quarter reach level 2. The shape stays balanced by itself.

> 💡 **Each level is a sorted list with about half the nodes of the level below, chosen by coin flips.** Search runs right on high levels and drops down when it would pass the target.

This is why a skip list needs no rebalancing step. There are no rotations and no colours. Randomness alone keeps the levels balanced on average.

## 3. The Layered Structure

Every skip list has **level 0** at the bottom. Level 0 is a normal sorted linked list that holds every value. Each level above holds a subset of the level below it, still in sorted order.

A **head** node sits at the left of every level. It holds no real value and is the starting point of every search. In code the head has one pointer for each possible level.

![Skip list of 1, 3, 5, 7, 9: level 0 holds all five, level 1 holds 1, 5, 9 and level 2 holds 1 and 9](images/data-structure-design-skip-list/01-overview-711a6692.png)

*Nodes 1 and 9 reach level 2 and node 5 reaches level 1. Nodes 3 and 7 stay on level 0.*

### Nodes and Forward Pointers

A node is stored only once, even if it appears on several levels. It keeps an array called `forward`. `forward[i]` points to the next node on level i. The **level of a node** is the highest level it reaches. So a node of level k has k + 1 forward pointers.

| Value | Level of node | Levels it is on | Forward pointers |
|---|---|---|---|
| 1 | 2 | 0, 1, 2 | 3 |
| 3 | 0 | 0 | 1 |
| 5 | 1 | 0, 1 | 2 |
| 7 | 0 | 0 | 1 |
| 9 | 2 | 0, 1, 2 | 3 |

### Choosing a Level with Coin Flips

When a node is inserted, its level is chosen at random. Start at level 0 and flip a coin. On heads go up one level and flip again. On tails stop.

![Decision chart. A new node starts at level 0 and goes up one level on each heads while it is below maxLevel. It stops on tails](images/data-structure-design-skip-list/04-coin-flip-12ee1a14.png)

*Keep going up while the coin shows heads.*

The chance to reach level 1 is 1/2. For level 2 it is 1/4 and for level 3 it is 1/8. It halves each time. The chance of going up is called `p` and the usual value is 0.5. A cap called `maxLevel` stops a run of lucky flips from growing the node forever.

For example, heads then heads then tails gives level 2. That is node 1 above. A single tails gives level 0, like node 3.

> **Note:** Pick `maxLevel` close to log2 of the largest size you expect. `maxLevel` = 16 suits about 65,000 values because 2 to the power 16 is 65,536. A cap of 32 suits billions of values. Redis uses 32 with p = 0.25.

## 4. How Search Works

Search starts at the head on the **highest level in use**. It keeps a pointer `curr` on the node we are standing on. Only two moves are allowed. We either move right on the same level or drop down one level.

- **Move right** while the next node on this level is smaller than the target.
- **Drop down** one level when the next node is missing or is not smaller than the target.
- **Check** after level 0. The target is found only if the next node on level 0 equals it.

![Decision chart. Move right while the next node is smaller than the target, otherwise drop down. On level 0 check whether the next node equals the target](images/data-structure-design-skip-list/05-search-rule-538a4404.png)

*Move right while the next value is smaller. Drop down when it is not.*

Why is this correct? After each level, `curr` is the last node on that level whose value is smaller than the target. Dropping down keeps that true because level 0 has all the nodes that the upper levels skipped. So at the end the node right after `curr` on level 0 is the first value that is not smaller than the target.

If that node equals the target, the value is present. If it is bigger or there is no node at all, the value is not in the list.

> 💡 **Move right while next < target, otherwise drop down.** At the bottom, `curr.forward[0]` is where the target is or would be.

## 5. Step by Step Example

Let us search for **7** in the skip list from the Introduction. Level 2 holds 1 and 9. Level 1 holds 1, 5 and 9. Level 0 holds 1, 3, 5, 7 and 9. `curr` starts at the head on level 2.

### Search on level 2

The next node is 1. Since 1  7, we stop and drop to level 1. We stay on node 1.

![On level 2 curr moves from the head to node 1. It then sees 9, which is bigger than 7, and drops](images/data-structure-design-skip-list/06-search-level-2-6fe55ddd.png)

*On level 2 we move to 1. Then 9 > 7, so we drop down.*

### Search on level 1

From node 1 the next node on level 1 is 5. Since 5  7, we drop to level 0. We stay on node 5.

![On level 1 curr moves from node 1 to node 5. It then sees 9, which is bigger than 7, and drops. Node 1 on level 2 is done](images/data-structure-design-skip-list/07-search-level-1-c11ec525.png)

*On level 1 we move to 5. Then 9 > 7, so we drop down.*

### Search on level 0

From node 5 the next node on level 0 is 7. It is not smaller than 7, so we do not move. Level 0 is the last level and the loop ends here. `curr.forward[0]` is 7 and it equals the target. The value is **found**.

![On level 0 curr stays on node 5. The next node is 7, which equals the target, so 7 is found](images/data-structure-design-skip-list/08-search-level-0-acff9bd3.png)

*On level 0 the next node is 7, so the search succeeds.*

| Step | Level | curr | Next node | Check | Action |
|---|---|---|---|---|---|
| 1 | 2 | head | 1 | 1 < 7 | move right to 1 |
| 2 | 2 | 1 | 9 | 9 > 7 | drop to level 1 |
| 3 | 1 | 1 | 5 | 5 < 7 | move right to 5 |
| 4 | 1 | 5 | 9 | 9 > 7 | drop to level 0 |
| 5 | 0 | 5 | 7 | 7 is not < 7 | loop ends |
| 6 | end | 5 | 7 | 7 = 7 | **found** |

The skip list visited nodes 1, 5 and 7 and skipped node 3. The plain list visited 1, 3, 5 and 7. On five values the saving is tiny. The skip list even makes about the same number of comparisons.

The gap shows on big lists. For one million values a plain list walks about 500,000 nodes on average. A skip list makes only about 2 × log2 n ≈ 40 comparisons.

> **Note:** Search for 4 starts the same way and moves to 1 on level 2. On level 1 it stays on 1 because 5 is not smaller than 4. On level 0 it moves to 3 and the next node is 5. Since 5 ≠ 4, the value 4 is not in the list.

## 6. How Insert Works

Insert does a search first. On the way it writes down the node where it dropped down on every level. These nodes are stored in an array called `update`. `update[i]` is the last node on level i whose value is smaller than the new value.

The new node must go right after `update[i]` on every level it reaches. So `update` tells us exactly which pointers to change.

### Find the Update Nodes

Let us insert **6**. On level 2 we move to 1 and stop before 9, so `update[2] = 1`. On level 1 we move to 5 and stop before 9, so `update[1] = 5`. On level 0 we stay on 5 and stop before 7, so `update[0] = 5`.

![Search path for 6. update2 is node 1 while update1 and update0 are node 5. The new node goes after 5 on levels 1 and 0](images/data-structure-design-skip-list/09-insert-path-8b52fa3e.png)

*The blue nodes are update[2], update[1] and update[0].*

### Flip Coins for the Level

Say the coin shows heads and then tails. The new node gets **level 1**. It joins levels 0 and 1 and has two forward pointers. If the new level were higher than the current top level, the head would be its `update` node there.

### Splice Into Each Level

Go through each level i from 0 up to the new node's level. On each one, change two pointers in this order. First set `node.forward[i] = update[i].forward[i]`. Then set `update[i].forward[i] = node`.

| Level | update[i] | Old next | After the splice |
|---|---|---|---|
| 0 | 5 | 7 | 5 → 6 → 7 |
| 1 | 5 | 9 | 5 → 6 → 9 |
| 2 | 1 | 9 | not touched as 6 has level 1 |

![After inserting 6 with level 1. Level 1 is 1, 5, 6, 9 and level 0 is 1, 3, 5, 6, 7, 9. Level 2 is unchanged](images/data-structure-design-skip-list/10-insert-after-0c3b7a14.png)

*6 now sits on levels 0 and 1.*

> **Note:** Set the new node's pointer first and the old node's pointer second. If you do it the other way round, you lose the link to the rest of the list.

## 7. How Delete Works

Delete uses the same search with the `update` array. After the search, the node to remove is `update[0].forward[0]`. If it is missing or holds another value, there is nothing to delete.

### Find the Update Nodes

Let us delete **5** from the list after the insert. On level 2 we move to 1 and stop before 9, so `update[2] = 1`. On level 1 the next node after 1 is 5. It is not smaller than 5, so `update[1] = 1`. On level 0 we move to 3 and stop before 5, so `update[0] = 3`.

![Deleting 5. The update nodes are 1 on level 2, 1 on level 1 and 3 on level 0. Node 5 on levels 1 and 0 is marked for removal](images/data-structure-design-skip-list/11-delete-path-31026344.png)

*The blue nodes are the update nodes. The red node 5 will be removed.*

### Unlink on Each Level

Go up from level 0. On each level where `update[i].forward[i]` is the node to delete, skip over it with `update[i].forward[i] = target.forward[i]`. Stop at the first level where it is not.

| Level | update[i] | Points to 5 | Change |
|---|---|---|---|
| 0 | 3 | yes | 3 → 6 |
| 1 | 1 | yes | 1 → 6 |
| 2 | 1 | no, it points to 9 | stop |

![After deleting 5. Level 2 is 1, 9. Level 1 is 1, 6, 9. Level 0 is 1, 3, 6, 7, 9](images/data-structure-design-skip-list/12-delete-after-afd50310.png)

*5 is gone from every level it was on.*

Finally, if the top level is now empty, lower `level` until the head has a next node on it. Here level 2 still holds 1 and 9, so `level` stays 2.

## 8. Code Implementation

`SkipList` stores integers in sorted order. `search` tells you whether a value is present. `insert` adds a value, and duplicates are allowed. `erase` removes one copy of a value and returns whether it was there. `main` runs the dry run from this doc and prints each result.

Each `Node` keeps its `value` and its `forward` array. The list keeps `head`, `maxLevel` and the promotion chance `p`. It also keeps `level`, which is the highest level in use. C# and Go use PascalCase names for the public methods and Python uses snake_case.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <climits>
#include <cstdlib>
using namespace std;

struct Node {
    int value;
    vector<Node*> forward;
    Node(int v, int level) : value(v), forward(level + 1, nullptr) {}
};

class SkipList {
    Node* head;
    int maxLevel;
    double p;
    int level;

public:
    SkipList(int maxLvl = 16, double prob = 0.5) : maxLevel(maxLvl), p(prob), level(0) {
        head = new Node(INT_MIN, maxLevel);
    }

    int randomLevel() {
        int lvl = 0;
        while ((double) rand() / RAND_MAX < p && lvl < maxLevel) lvl++;
        return lvl;
    }

    bool search(int target) {
        Node* curr = head;
        for (int i = level; i >= 0; i--) {
            while (curr->forward[i] && curr->forward[i]->value < target) {
                curr = curr->forward[i];
            }
        }
        curr = curr->forward[0];
        return curr && curr->value == target;
    }

    void insert(int value) {
        vector<Node*> update(maxLevel + 1, head);
        Node* curr = head;
        for (int i = level; i >= 0; i--) {
            while (curr->forward[i] && curr->forward[i]->value < value) {
                curr = curr->forward[i];
            }
            update[i] = curr;
        }
        int lvl = randomLevel();
        if (lvl > level) level = lvl;
        Node* node = new Node(value, lvl);
        for (int i = 0; i <= lvl; i++) {
            node->forward[i] = update[i]->forward[i];
            update[i]->forward[i] = node;
        }
    }

    bool erase(int value) {
        vector<Node*> update(maxLevel + 1, head);
        Node* curr = head;
        for (int i = level; i >= 0; i--) {
            while (curr->forward[i] && curr->forward[i]->value < value) {
                curr = curr->forward[i];
            }
            update[i] = curr;
        }
        Node* target = curr->forward[0];
        if (!target || target->value != value) return false;
        for (int i = 0; i <= level; i++) {
            if (update[i]->forward[i] != target) break;
            update[i]->forward[i] = target->forward[i];
        }
        delete target;
        while (level > 0 && !head->forward[level]) level--;
        return true;
    }
};

int main() {
    SkipList list;
    for (int v : {1, 3, 5, 7, 9}) list.insert(v);
    cout << boolalpha;
    cout << "search(7): " << list.search(7) << endl;
    cout << "search(4): " << list.search(4) << endl;
    list.insert(6);
    cout << "erase(5): " << list.erase(5) << endl;
    cout << "search(5): " << list.search(5) << endl;
    cout << "erase(5): " << list.erase(5) << endl;
    cout << "search(6): " << list.search(6) << endl;
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        SkipList list = new SkipList();
        for (int v : new int[]{1, 3, 5, 7, 9}) list.insert(v);
        System.out.println("search(7): " + list.search(7));
        System.out.println("search(4): " + list.search(4));
        list.insert(6);
        System.out.println("erase(5): " + list.erase(5));
        System.out.println("search(5): " + list.search(5));
        System.out.println("erase(5): " + list.erase(5));
        System.out.println("search(6): " + list.search(6));
    }
}

class Node {
    int value;
    Node[] forward;

    Node(int v, int level) {
        value = v;
        forward = new Node[level + 1];
    }
}

class SkipList {
    Node head;
    int maxLevel;
    double p;
    int level = 0;
    Random rand = new Random();

    SkipList() { this(16, 0.5); }

    SkipList(int maxLvl, double prob) {
        maxLevel = maxLvl;
        p = prob;
        head = new Node(Integer.MIN_VALUE, maxLevel);
    }

    int randomLevel() {
        int lvl = 0;
        while (rand.nextDouble() < p && lvl < maxLevel) lvl++;
        return lvl;
    }

    boolean search(int target) {
        Node curr = head;
        for (int i = level; i >= 0; i--) {
            while (curr.forward[i] != null && curr.forward[i].value < target) {
                curr = curr.forward[i];
            }
        }
        curr = curr.forward[0];
        return curr != null && curr.value == target;
    }

    void insert(int value) {
        Node[] update = new Node[maxLevel + 1];
        Arrays.fill(update, head);
        Node curr = head;
        for (int i = level; i >= 0; i--) {
            while (curr.forward[i] != null && curr.forward[i].value < value) {
                curr = curr.forward[i];
            }
            update[i] = curr;
        }
        int lvl = randomLevel();
        if (lvl > level) level = lvl;
        Node node = new Node(value, lvl);
        for (int i = 0; i <= lvl; i++) {
            node.forward[i] = update[i].forward[i];
            update[i].forward[i] = node;
        }
    }

    boolean erase(int value) {
        Node[] update = new Node[maxLevel + 1];
        Arrays.fill(update, head);
        Node curr = head;
        for (int i = level; i >= 0; i--) {
            while (curr.forward[i] != null && curr.forward[i].value < value) {
                curr = curr.forward[i];
            }
            update[i] = curr;
        }
        Node target = curr.forward[0];
        if (target == null || target.value != value) return false;
        for (int i = 0; i <= level; i++) {
            if (update[i].forward[i] != target) break;
            update[i].forward[i] = target.forward[i];
        }
        while (level > 0 && head.forward[level] == null) level--;
        return true;
    }
}

```

**python**

```python
import random


class Node:
    def __init__(self, value, level):
        self.value = value
        self.forward = [None] * (level + 1)


class SkipList:
    def __init__(self, max_level=16, p=0.5):
        self.max_level = max_level
        self.p = p
        self.level = 0
        self.head = Node(float('-inf'), max_level)

    def random_level(self):
        lvl = 0
        while random.random() < self.p and lvl < self.max_level:
            lvl += 1
        return lvl

    def search(self, target):
        curr = self.head
        for i in range(self.level, -1, -1):
            while curr.forward[i] and curr.forward[i].value < target:
                curr = curr.forward[i]
        curr = curr.forward[0]
        return curr is not None and curr.value == target

    def insert(self, value):
        update = [self.head] * (self.max_level + 1)
        curr = self.head
        for i in range(self.level, -1, -1):
            while curr.forward[i] and curr.forward[i].value < value:
                curr = curr.forward[i]
            update[i] = curr
        lvl = self.random_level()
        if lvl > self.level:
            self.level = lvl
        node = Node(value, lvl)
        for i in range(lvl + 1):
            node.forward[i] = update[i].forward[i]
            update[i].forward[i] = node

    def erase(self, value):
        update = [self.head] * (self.max_level + 1)
        curr = self.head
        for i in range(self.level, -1, -1):
            while curr.forward[i] and curr.forward[i].value < value:
                curr = curr.forward[i]
            update[i] = curr
        target = curr.forward[0]
        if target is None or target.value != value:
            return False
        for i in range(self.level + 1):
            if update[i].forward[i] is not target:
                break
            update[i].forward[i] = target.forward[i]
        while self.level > 0 and self.head.forward[self.level] is None:
            self.level -= 1
        return True


if __name__ == "__main__":
    skip = SkipList()
    for v in [1, 3, 5, 7, 9]:
        skip.insert(v)
    print("search(7):", str(skip.search(7)).lower())
    print("search(4):", str(skip.search(4)).lower())
    skip.insert(6)
    print("erase(5):", str(skip.erase(5)).lower())
    print("search(5):", str(skip.search(5)).lower())
    print("erase(5):", str(skip.erase(5)).lower())
    print("search(6):", str(skip.search(6)).lower())

```

**csharp**

```csharp
using System;

class Node
{
    public int value;
    public Node[] forward;

    public Node(int v, int level)
    {
        value = v;
        forward = new Node[level + 1];
    }
}

class SkipList
{
    Node head;
    int maxLevel;
    double p;
    int level = 0;
    Random rand = new Random();

    public SkipList(int maxLvl = 16, double prob = 0.5)
    {
        maxLevel = maxLvl;
        p = prob;
        head = new Node(int.MinValue, maxLevel);
    }

    int RandomLevel()
    {
        int lvl = 0;
        while (rand.NextDouble() < p && lvl < maxLevel) lvl++;
        return lvl;
    }

    public bool Search(int target)
    {
        Node curr = head;
        for (int i = level; i >= 0; i--)
        {
            while (curr.forward[i] != null && curr.forward[i].value < target)
            {
                curr = curr.forward[i];
            }
        }
        curr = curr.forward[0];
        return curr != null && curr.value == target;
    }

    public void Insert(int value)
    {
        Node[] update = new Node[maxLevel + 1];
        Array.Fill(update, head);
        Node curr = head;
        for (int i = level; i >= 0; i--)
        {
            while (curr.forward[i] != null && curr.forward[i].value < value)
            {
                curr = curr.forward[i];
            }
            update[i] = curr;
        }
        int lvl = RandomLevel();
        if (lvl > level) level = lvl;
        Node node = new Node(value, lvl);
        for (int i = 0; i <= lvl; i++)
        {
            node.forward[i] = update[i].forward[i];
            update[i].forward[i] = node;
        }
    }

    public bool Erase(int value)
    {
        Node[] update = new Node[maxLevel + 1];
        Array.Fill(update, head);
        Node curr = head;
        for (int i = level; i >= 0; i--)
        {
            while (curr.forward[i] != null && curr.forward[i].value < value)
            {
                curr = curr.forward[i];
            }
            update[i] = curr;
        }
        Node target = curr.forward[0];
        if (target == null || target.value != value) return false;
        for (int i = 0; i <= level; i++)
        {
            if (update[i].forward[i] != target) break;
            update[i].forward[i] = target.forward[i];
        }
        while (level > 0 && head.forward[level] == null) level--;
        return true;
    }
}

class Program
{
    static string Show(bool b)
    {
        return b ? "true" : "false";
    }

    static void Main()
    {
        SkipList list = new SkipList();
        foreach (int v in new int[] { 1, 3, 5, 7, 9 }) list.Insert(v);
        Console.WriteLine("search(7): " + Show(list.Search(7)));
        Console.WriteLine("search(4): " + Show(list.Search(4)));
        list.Insert(6);
        Console.WriteLine("erase(5): " + Show(list.Erase(5)));
        Console.WriteLine("search(5): " + Show(list.Search(5)));
        Console.WriteLine("erase(5): " + Show(list.Erase(5)));
        Console.WriteLine("search(6): " + Show(list.Search(6)));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"math/rand"
)

type Node struct {
	value   int
	forward []*Node
}

func newNode(v int, level int) *Node {
	return &Node{value: v, forward: make([]*Node, level+1)}
}

type SkipList struct {
	head     *Node
	maxLevel int
	p        float64
	level    int
}

func NewSkipList(maxLvl int, prob float64) *SkipList {
	return &SkipList{head: newNode(math.MinInt32, maxLvl), maxLevel: maxLvl, p: prob}
}

func (s *SkipList) randomLevel() int {
	lvl := 0
	for rand.Float64() < s.p && lvl < s.maxLevel {
		lvl++
	}
	return lvl
}

func (s *SkipList) Search(target int) bool {
	curr := s.head
	for i := s.level; i >= 0; i-- {
		for curr.forward[i] != nil && curr.forward[i].value < target {
			curr = curr.forward[i]
		}
	}
	curr = curr.forward[0]
	return curr != nil && curr.value == target
}

func (s *SkipList) Insert(value int) {
	update := make([]*Node, s.maxLevel+1)
	for i := range update {
		update[i] = s.head
	}
	curr := s.head
	for i := s.level; i >= 0; i-- {
		for curr.forward[i] != nil && curr.forward[i].value < value {
			curr = curr.forward[i]
		}
		update[i] = curr
	}
	lvl := s.randomLevel()
	if lvl > s.level {
		s.level = lvl
	}
	node := newNode(value, lvl)
	for i := 0; i <= lvl; i++ {
		node.forward[i] = update[i].forward[i]
		update[i].forward[i] = node
	}
}

func (s *SkipList) Erase(value int) bool {
	update := make([]*Node, s.maxLevel+1)
	for i := range update {
		update[i] = s.head
	}
	curr := s.head
	for i := s.level; i >= 0; i-- {
		for curr.forward[i] != nil && curr.forward[i].value < value {
			curr = curr.forward[i]
		}
		update[i] = curr
	}
	target := curr.forward[0]
	if target == nil || target.value != value {
		return false
	}
	for i := 0; i <= s.level; i++ {
		if update[i].forward[i] != target {
			break
		}
		update[i].forward[i] = target.forward[i]
	}
	for s.level > 0 && s.head.forward[s.level] == nil {
		s.level--
	}
	return true
}

func main() {
	list := NewSkipList(16, 0.5)
	for _, v := range []int{1, 3, 5, 7, 9} {
		list.Insert(v)
	}
	fmt.Println("search(7):", list.Search(7))
	fmt.Println("search(4):", list.Search(4))
	list.Insert(6)
	fmt.Println("erase(5):", list.Erase(5))
	fmt.Println("search(5):", list.Search(5))
	fmt.Println("erase(5):", list.Erase(5))
	fmt.Println("search(6):", list.Search(6))
}

```

- The head is built with `maxLevel + 1` pointers, so every level has a starting point. Its value is never compared.
- `randomLevel` is the coin flip loop. It goes up while a random number between 0 and 1 is below `p`. It never goes past `maxLevel`.
- `search` starts at `level` instead of `maxLevel`. So a small list does not scan 16 empty levels.
- The inner `while` uses a strict `<`. So `curr` stops just before the target and `curr.forward[0]` is the candidate.
- `update` starts filled with `head`. If the new node is taller than the list, the head links to it on the new levels.
- In `erase` the loop breaks at the first level that does not point to `target`. A node sits on every level from 0 up to its own level, so no higher level can point to it.
- `main` inserts 1, 3, 5, 7 and 9. Then `search(7)` prints true and `search(4)` prints false. After `insert(6)` the call `erase(5)` prints true and `search(5)` prints false. A second `erase(5)` prints false and `search(6)` prints true.

## 9. Time and Space Complexity

All three operations walk the same top down path. There are about log2 n levels and on average about 2 steps on each level. So the path has about 2 × log2 n steps.

| Operation | Time | Space | Why |
|---|---|---|---|
| Search | O(log n) expected | O(1) | About log2 n levels, about 2 steps per level |
| Insert | O(log n) expected | O(maxLevel) | Search path plus at most level + 1 splices |
| Delete | O(log n) expected | O(maxLevel) | Search path plus at most level + 1 unlinks |
| Worst case, any | O(n) | as above | Very unlucky coin flips make it a plain list |
| Build from n values | O(n log n) expected | O(n) expected | n inserts, about 2 pointers per node |

Why about 2 steps per level? Read the search path backwards from the end. Each node on it reached the level above with chance 1/2. So on average you meet a taller node after 2 nodes and climb up. That means each level adds about 2 steps.

Why O(n) space? Each node has 1 pointer for level 0. It has 1 more with chance 1/2 and another with chance 1/4, and so on. That adds up to 1 + 1/2 + 1/4 + ... = 2 pointers per node on average.

**Expected** means the average over the random coin flips, not over the input. Any input gets O(log n) on average. The chance of a slow search is tiny. With high probability the list has O(log n) levels and every search is O(log n). Still, there is no hard limit.

### Skip List vs Balanced BST

| Point | Skip list | AVL or Red Black tree |
|---|---|---|
| Guarantee | Expected O(log n) | Worst case O(log n) |
| Balancing | Random levels, no rotations | Rotations and recolouring |
| Code size | Short, few cases | Long, many rotation cases |
| Sorted walk | Walk level 0 left to right | In order traversal |
| Concurrency | Local pointer changes, easier | Rotations touch many nodes |

Insert and delete change only the pointers next to one node. That is why lock free versions exist, such as Java's `ConcurrentSkipListMap`. It is also why Redis and the LevelDB and RocksDB storage engines use skip lists. They still need careful atomic operations, but no tree rotations.

## 10. Common Mistakes

These are the bugs beginners hit most often with skip lists.

- **Using ≤ instead of < when moving right.** Then `curr` lands on the target itself. `curr.forward[0]` becomes the node after it and search says not found. Fix: move right only while the next value is strictly smaller.
- **Updating only level 0.** Insert or delete that skips the upper levels leaves express lanes pointing at missing or wrong nodes. Fix: splice or unlink on every level from 0 to the node's level using `update`.
- **Splicing pointers in the wrong order.** Writing `update[i].forward[i] = node` first loses the rest of the list. Fix: set `node.forward[i]` first.
- **Forgetting the head for new top levels.** If the new node is taller than the list and `update` has no entry there, the code crashes or never links it. Fix: fill `update` with `head` and raise `level`.
- **A bad value of p or no cap.** p near 0 gives almost no upper levels, so search becomes O(n). p near 1 puts almost every node on every level. That wastes memory and makes each level as long as level 0. Fix: use p = 0.5 or 0.25 and cap with `maxLevel`.
- **Starting search at maxLevel every time.** It is correct but scans many empty levels. Fix: keep `level` as the highest level in use and lower it after deletes.

## 11. When To Use It

Look for these signals in a problem or a design question.

- You need data kept in **sorted order** while values are inserted and deleted often.
- You need ordered queries. Examples are the next bigger or smaller value, the minimum or maximum, or all values in a range.
- The question says **design a skiplist** or asks how a sorted structure is built without a tree.
- Many threads read and write the sorted data at once. Questions about Redis sorted sets or the in memory tables of LevelDB and RocksDB also point here.

![Decision: if you need sorted data with insert and delete, use a balanced BST when a strict worst case is required, otherwise a skip list](images/data-structure-design-skip-list/13-when-to-use-fd0aa5da.png)

*Need sorted data with updates? A skip list fits unless a hard worst case bound is required.*

### Classic Problems

- Design Skiplist, LeetCode 1206 (build search, add and erase)
- My Calendar I, LeetCode 729 (find the booking just before and just after)
- Stock Price Fluctuation, LeetCode 2034 (sorted prices with updates, min and max)
- Seat Reservation Manager, LeetCode 1845 (smallest free seat with inserts and deletes)
- Leaderboard with Redis sorted sets, a common system design question (rank players by score)

## 12. Key Takeaways

- A skip list is a sorted linked list with express lanes. Level 0 holds every value and each level above holds about half of the level below.
- A node's level is chosen by coin flips with chance p, which is usually 0.5. `maxLevel` caps it. No rotations or rebalancing are needed.
- Search starts at the top level. It moves right while the next value is smaller than the target and drops down otherwise.
- Insert and delete reuse the search and record the `update` node on each level. Then they change only those pointers.
- Search, insert and delete take O(log n) expected time and O(n) only in a very unlikely worst case. The list uses O(n) expected space.
- Pick it for sorted data with frequent updates, ordered queries or concurrent access. Redis sorted sets and LeetCode 1206 are good examples.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Design Skiplist](https://leetcode.com/problems/design-skiplist/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Bst%20Ordered%20Set/design-skiplist.md) |
