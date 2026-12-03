# Introduction to Union Find (Disjoint Set)

*Graphs › Union Find*

Source: https://algorithmxlr8.io/dsa-topic/graphs-union-find

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/graphs-union-find-7deec1a5b1e757b3b51c.mp4)

[![Video lesson](images/graphs-union-find/video-poster.webp)](https://media.algorithmxlr8.io/dsa/graphs-union-find-7deec1a5b1e757b3b51c.mp4)

## Introduction

**Union Find** is a data structure that keeps items in groups that never overlap. It quickly tells you whether two items are in the same group, and it can merge two groups into one.

Think of a big family wedding. Guests arrive in small groups. Each group sends one person to the reception desk, and when two groups find they are related, the desk simply notes that one group now belongs under the other group's head.

Union Find is also called **Disjoint Set Union**, or **DSU**. It powers Kruskal's minimum spanning tree, cycle checks in undirected graphs and many grid and network questions. Interviewers love it because the code is short and the speed is close to O(1) per operation.

By the end you will be able to build a Union Find by hand and in code, and you will know when a problem is asking for one.

![Three separate trees: 1 and 2 under root 3, 4 and 5 under root 6, 7 and 8 under root 9](images/graphs-union-find/01-overview-fef95c33.png)

*Three groups. Each group is a small tree with one root at the top.*

## 1. The Problem It Solves

Picture a network of computers numbered 1 to 6. Cables are added one at a time. At any moment someone asks: **are computer a and computer b in the same connected group?**

Right now computers 1, 2 and 3 form one group and 4, 5 and 6 form another. A new cable then joins computer 1 and computer 4, so the two groups become one.

### The Naive Way

A simple idea is to keep a label for every computer. All members of a group share the same label. Here `group = [1, 1, 1, 4, 4, 4]` for computers 1 to 6.

Checking two computers is now easy. Compare their labels in O(1). The trouble starts when two groups merge.

![After joining 1 and 4 the labels of computers 4, 5 and 6 are rewritten from 4 to 1](images/graphs-union-find/02-naive-labels-c242392a.png)

*To merge, every label of one group has to be rewritten.*

### Why the Naive Way Is Slow

To merge the two groups we must find every computer labelled 4 and change it to 1. That means scanning all n labels, so each merge costs **O(n)**.

With n = 100,000 computers and 100,000 cables that is about 10 billion steps. Another option is to run a BFS or DFS for every question. Here E is the number of cables. That costs O(n + E) per question, which is just as bad.

## 2. The Core Idea

Instead of giving every member a label, store each group as a small **tree**. Every item keeps a pointer to one other item in its group, called its **parent**.

Follow the parents upward and you always reach one special item that points to itself. That item is the **root**. The root acts as the name of the whole group, also called its **representative**.

![find(1) and find(2) both give 3 so they are in the same set. find(1) gives 3 and find(4) gives 6 so they are in different sets](images/graphs-union-find/03-core-idea-f52aa591.png)

*Two items are in the same set exactly when they reach the same root.*

> 💡 **Same root means same set.** To merge two sets, make one root the parent of the other root.

Why does merging become cheap? We never touch the members. We change a single pointer at the top, and every member below it now reaches the new root automatically.

This gives two operations. `find(x)` returns the root of x. `union(x, y)` merges the sets of x and y. A third helper, `connected(x, y)`, just checks `find(x) == find(y)`.

## 3. How It Works

All the trees live in one array called `parent`. `parent[x]` is the parent of item x. If `parent[x] == x` then x is a root.

At the start every item is its own root, so `parent[i] = i` for all i. That means n sets with one item each.

![parent array for items 1 to 6 is 3, 3, 3, 6, 6, 6. Items 3 and 6 point to themselves and are roots](images/graphs-union-find/04-parent-array-39ebf9f3.png)

*The parent array for the two groups of computers.*

### Find the Root

`find(x)` keeps moving x to `parent[x]` until it reaches an item that points to itself.

![find(1): x = 1, parent1 = 3, move to 3. parent3 = 3 so stop and the root is 3](images/graphs-union-find/05-find-walk-742acb84.png)

*find(1) moves from 1 to 3 and stops because 3 points to itself.*

For example, `find(1)` looks at `parent[1] = 3` and moves to 3. Then `parent[3] = 3`, so the root is **3**.

### Join Two Roots

`union(x, y)` first finds both roots. If they are the same, the items are already together and nothing changes. Otherwise one root becomes the child of the other. The simple version always puts the root of x under the root of y.

Take `union(1, 4)`. The roots are 3 and 6. The simple rule sets `parent[3] = 6`. Items 1 and 2 still point to 3, and 3 now points to 6, so all six computers reach root 6.

![After union(1, 4) root 3 gets a new link to root 6. Items 1 and 2 hang under 3, and 3, 4 and 5 hang under 6](images/graphs-union-find/06-union-naive-516a23fd.png)

*Only parent[3] changed, yet the whole group of 3 joined root 6.*

> **Note:** Never link x to y directly. Always link **root to root**. Linking a member breaks its old parent link and can split a group.

## 4. The Long Chain Problem

This simple version has one weakness. The tree can grow into a long line, and then `find` has to walk the whole line.

Start with items 1 to 5 apart and run `union(1, 2)`, `union(2, 3)`, `union(3, 4)` and `union(4, 5)`. Each call puts the first root under the second root, so we get 1 → 2 → 3 → 4 → 5.

![A chain where 1 points to 2, 2 to 3, 3 to 4 and 4 to 5, the root](images/graphs-union-find/07-chain-94796ea3.png)

*After four simple unions the tree is one long chain.*

Now `find(1)` follows 4 links before it reaches root 5. With n items in a chain one find costs **O(n)**. That is no better than the label array.

Two small changes fix this. **Path compression** flattens a tree while we search it. **Union by rank** stops tall trees from forming in the first place.

## 5. Path Compression

While `find(x)` walks up to the root, it already passes every item on the path. So on the way back it points each of them **directly at the root**.

In code this is one line: `parent[x] = find(parent[x])`. The recursive call returns the root, and we store that root as the new parent of x.

Run `find(1)` on the chain. It goes down to 5, and on the way back it sets `parent[4]`, `parent[3]`, `parent[2]` and `parent[1]` to 5.

![After find(1) with path compression items 1, 2, 3 and 4 all point straight to root 5](images/graphs-union-find/08-compressed-334bc36b.png)

*After one find every item on the path points straight to the root.*

This first find still took 4 steps. But any later `find` on 1, 2, 3 or 4 now takes a single step. The cost of one slow find is paid back by many fast ones.

> 💡 **Path compression:** every item you pass during find is pointed straight at the root.

## 6. Union by Rank

Path compression repairs tall trees after the fact. Union by rank avoids building them. When two trees join, the shorter one should go under the taller one. Then the height does not grow.

Each root keeps a number called its **rank**. It is an upper limit on the height of its tree. Every rank starts at 0.

![If rankrx < rankry set parentrx = ry. Else if rankrx > rankry set parentry = rx. On a tie set parentry = rx and add 1 to rankrx](images/graphs-union-find/09-rank-rule-e6d1701d.png)

*The lower rank root goes under the higher one. Only a tie raises a rank.*

Here `rx` and `ry` are the roots of x and y. Putting a shorter tree under a taller one keeps the taller height. Only when both have the same rank does the new tree get one level taller, so only then does the rank go up by 1.

Try the four unions from the chain again with this rule. `union(1, 2)` is a tie, so 2 goes under 1 and `rank[1]` becomes 1. Each later union puts a rank 0 root under 1. The result is one flat tree of height 1 instead of a chain.

Why is height now small? A root of rank r always has at least 2 to the power r items in its tree, so rank can never pass log₂ n. Even without path compression each find takes at most O(log n) steps.

> **Note:** Some code uses **union by size** instead. It puts the root with fewer items under the root with more items. It gives the same speed, and the size array also tells you how big each group is.

## 7. Step by Step Example

Let us run the full version, with both fixes, on items 1, 2, 3 and 4. We create `UnionFind(5)` so that indices 1 to 4 exist. Index 0 is never used.

At the start `parent = [0, 1, 2, 3, 4]` and every rank is 0. There are 4 separate sets among items 1 to 4.

### Union 1 and 2

`find(1) = 1` and `find(2) = 2`. Both ranks are 0, which is a tie. So `parent[2] = 1` and `rank[1]` becomes 1. Now 3 sets are left.

![Item 2 points to root 1. Items 3 and 4 are still separate roots. rank1 = 1 and 3 sets are left](images/graphs-union-find/10-union-1-2-da2d7a95.png)

*union(1, 2): a tie, so 2 goes under 1 and rank[1] becomes 1.*

### Union 2 and 3

`find(2)` moves from 2 to 1, so its root is 1. `find(3) = 3`. `rank[1] = 1` is bigger than `rank[3] = 0`, so `parent[3] = 1`. No rank changes and 2 sets are left.

![Items 2 and 3 both point to root 1. Item 4 is still alone. rank1 stays 1 and 2 sets are left](images/graphs-union-find/11-union-2-3-f1e4eb80.png)

*union(2, 3): the rank 0 root 3 goes under root 1.*

### Union 1 and 4

`find(1) = 1` and `find(4) = 4`. Again 1 > 0, so `parent[4] = 1`. All four items are now in one set under root 1.

![Items 2, 3 and 4 all point to root 1. rank1 stays 1 and 1 set is left](images/graphs-union-find/12-union-1-4-a935dc88.png)

*union(1, 4): the tree stays flat with height 1.*

### Ask a Question

`connected(3, 4)` finds root 1 for both, so it returns **true**. A later `union(2, 4)` finds the same root 1 for both and returns **false** because nothing needs to merge.

| Step | Operation | Roots | Rank check | Change | parent[1..4] |
|---|---|---|---|---|---|
| 0 | start | none | none | none | 1 2 3 4 |
| 1 | union(1, 2) | 1 and 2 | 0 = 0, a tie | parent[2] = 1, rank[1] = 1 | 1 1 3 4 |
| 2 | union(2, 3) | 1 and 3 | 1 > 0 | parent[3] = 1 | 1 1 1 4 |
| 3 | union(1, 4) | 1 and 4 | 1 > 0 | parent[4] = 1 | 1 1 1 1 |
| 4 | connected(3, 4) | 1 and 1 | none | returns true | 1 1 1 1 |

The final tree has root 1 and height 1. With the simple rule the same unions would have built a taller tree. These are the exact values the code below prints.

## 8. Cycle Detection

The most common interview use is checking whether an undirected graph has a **cycle**, a path that starts and ends at the same node without reusing an edge.

Go through the edges one by one. For an edge (u, v), if u and v already have the same root then a path between them already exists. Adding this edge closes a loop, so there is a cycle. Otherwise merge them.

Take 4 nodes numbered 0 to 3 and the edges (0, 1), (1, 2), (2, 3) and (3, 1).

![Graph with edges 0-1, 1-2 and 2-3 added first. The 4th edge 3-1 joins two nodes that already share root 0, which makes a cycle](images/graphs-union-find/13-cycle-48f52303.png)

*The 4th edge joins 3 and 1, which already share root 0.*

| Edge | find(u) | find(v) | Same root? | Action |
|---|---|---|---|---|
| (0, 1) | 0 | 1 | no | union: parent[1] = 0 |
| (1, 2) | 0 | 2 | no | union: parent[2] = 0 |
| (2, 3) | 0 | 3 | no | union: parent[3] = 0 |
| (3, 1) | 0 | 0 | yes | cycle found, return true |

The first edge is a tie, so 1 goes under 0 and `rank[0]` becomes 1. After that every new root has rank 0 and goes under 0. The last edge finds root 0 on both sides, so `hasCycle` returns **true**.

> **Note:** This check works for **undirected** graphs only. In a directed graph two nodes can share a root without any cycle, so use DFS with colours or Kahn's algorithm there.

## 9. Code Implementation

The `UnionFind` class uses path compression and union by rank. `find` returns the root of x. `unite` merges two sets and returns true only if they were different. `connected` checks for the same root. `hasCycle` uses the class to test an undirected graph with n nodes. The `main` part runs the dry run and the cycle example.

The merge method is called `unite` because `union` is a keyword in C++. C# uses PascalCase names such as `Find` and `HasCycle`. Go builds the struct with `NewUnionFind`.

**cpp**

```cpp
#include <iostream>
#include <vector>
using namespace std;

class UnionFind {
public:
    vector<int> parent, rank;

    UnionFind(int n) {
        parent.resize(n);
        rank.assign(n, 0);
        for (int i = 0; i < n; i++) {
            parent[i] = i;
        }
    }

    int find(int x) {
        if (parent[x] != x) {
            parent[x] = find(parent[x]);
        }
        return parent[x];
    }

    bool unite(int x, int y) {
        int rx = find(x);
        int ry = find(y);
        if (rx == ry) {
            return false;
        }
        if (rank[rx] < rank[ry]) {
            parent[rx] = ry;
        } else if (rank[rx] > rank[ry]) {
            parent[ry] = rx;
        } else {
            parent[ry] = rx;
            rank[rx]++;
        }
        return true;
    }

    bool connected(int x, int y) {
        return find(x) == find(y);
    }
};

bool hasCycle(const vector<vector<int>>& edges, int n) {
    UnionFind uf(n);
    for (const auto& edge : edges) {
        int u = edge[0], v = edge[1];
        if (uf.connected(u, v)) {
            return true;
        }
        uf.unite(u, v);
    }
    return false;
}

void printParent(const UnionFind& uf) {
    for (int p : uf.parent) {
        cout << p << " ";
    }
    cout << "\n";
}

int main() {
    UnionFind uf(5);
    uf.unite(1, 2);
    printParent(uf);
    uf.unite(2, 3);
    printParent(uf);
    uf.unite(1, 4);
    printParent(uf);
    cout << boolalpha;
    cout << "connected(3, 4) = " << uf.connected(3, 4) << "\n";
    cout << "unite(2, 4) = " << uf.unite(2, 4) << "\n";
    vector<vector<int>> edges = {{0, 1}, {1, 2}, {2, 3}, {3, 1}};
    cout << "hasCycle = " << hasCycle(edges, 4) << "\n";
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static boolean hasCycle(int[][] edges, int n) {
        UnionFind uf = new UnionFind(n);
        for (int[] edge : edges) {
            int u = edge[0], v = edge[1];
            if (uf.connected(u, v)) {
                return true;
            }
            uf.unite(u, v);
        }
        return false;
    }

    public static void main(String[] args) {
        UnionFind uf = new UnionFind(5);
        uf.unite(1, 2);
        System.out.println(Arrays.toString(uf.parent));
        uf.unite(2, 3);
        System.out.println(Arrays.toString(uf.parent));
        uf.unite(1, 4);
        System.out.println(Arrays.toString(uf.parent));
        System.out.println("connected(3, 4) = " + uf.connected(3, 4));
        System.out.println("unite(2, 4) = " + uf.unite(2, 4));
        int[][] edges = {{0, 1}, {1, 2}, {2, 3}, {3, 1}};
        System.out.println("hasCycle = " + hasCycle(edges, 4));
    }
}

class UnionFind {
    int[] parent, rank;

    UnionFind(int n) {
        parent = new int[n];
        rank = new int[n];
        for (int i = 0; i < n; i++) {
            parent[i] = i;
        }
    }

    int find(int x) {
        if (parent[x] != x) {
            parent[x] = find(parent[x]);
        }
        return parent[x];
    }

    boolean unite(int x, int y) {
        int rx = find(x);
        int ry = find(y);
        if (rx == ry) {
            return false;
        }
        if (rank[rx] < rank[ry]) {
            parent[rx] = ry;
        } else if (rank[rx] > rank[ry]) {
            parent[ry] = rx;
        } else {
            parent[ry] = rx;
            rank[rx]++;
        }
        return true;
    }

    boolean connected(int x, int y) {
        return find(x) == find(y);
    }
}

```

**python**

```python
class UnionFind:
    def __init__(self, n):
        self.parent = list(range(n))
        self.rank = [0] * n

    def find(self, x):
        if self.parent[x] != x:
            self.parent[x] = self.find(self.parent[x])
        return self.parent[x]

    def unite(self, x, y):
        rx = self.find(x)
        ry = self.find(y)
        if rx == ry:
            return False
        if self.rank[rx] < self.rank[ry]:
            self.parent[rx] = ry
        elif self.rank[rx] > self.rank[ry]:
            self.parent[ry] = rx
        else:
            self.parent[ry] = rx
            self.rank[rx] += 1
        return True

    def connected(self, x, y):
        return self.find(x) == self.find(y)


def has_cycle(edges, n):
    uf = UnionFind(n)
    for u, v in edges:
        if uf.connected(u, v):
            return True
        uf.unite(u, v)
    return False


if __name__ == "__main__":
    uf = UnionFind(5)
    uf.unite(1, 2)
    print(uf.parent)
    uf.unite(2, 3)
    print(uf.parent)
    uf.unite(1, 4)
    print(uf.parent)
    print("connected(3, 4) =", uf.connected(3, 4))
    print("unite(2, 4) =", uf.unite(2, 4))
    edges = [[0, 1], [1, 2], [2, 3], [3, 1]]
    print("has_cycle =", has_cycle(edges, 4))
```

**csharp**

```csharp
using System;

class UnionFind
{
    public int[] parent, rank;

    public UnionFind(int n)
    {
        parent = new int[n];
        rank = new int[n];
        for (int i = 0; i < n; i++)
        {
            parent[i] = i;
        }
    }

    public int Find(int x)
    {
        if (parent[x] != x)
        {
            parent[x] = Find(parent[x]);
        }
        return parent[x];
    }

    public bool Unite(int x, int y)
    {
        int rx = Find(x);
        int ry = Find(y);
        if (rx == ry)
        {
            return false;
        }
        if (rank[rx] < rank[ry])
        {
            parent[rx] = ry;
        }
        else if (rank[rx] > rank[ry])
        {
            parent[ry] = rx;
        }
        else
        {
            parent[ry] = rx;
            rank[rx]++;
        }
        return true;
    }

    public bool Connected(int x, int y)
    {
        return Find(x) == Find(y);
    }
}

class Program
{
    static bool HasCycle(int[][] edges, int n)
    {
        UnionFind uf = new UnionFind(n);
        foreach (int[] edge in edges)
        {
            int u = edge[0], v = edge[1];
            if (uf.Connected(u, v))
            {
                return true;
            }
            uf.Unite(u, v);
        }
        return false;
    }

    static void Main()
    {
        UnionFind uf = new UnionFind(5);
        uf.Unite(1, 2);
        Console.WriteLine(string.Join(" ", uf.parent));
        uf.Unite(2, 3);
        Console.WriteLine(string.Join(" ", uf.parent));
        uf.Unite(1, 4);
        Console.WriteLine(string.Join(" ", uf.parent));
        Console.WriteLine("Connected(3, 4) = " + uf.Connected(3, 4));
        Console.WriteLine("Unite(2, 4) = " + uf.Unite(2, 4));
        int[][] edges = { new[] { 0, 1 }, new[] { 1, 2 }, new[] { 2, 3 }, new[] { 3, 1 } };
        Console.WriteLine("HasCycle = " + HasCycle(edges, 4));
    }
}
```

**go**

```go
package main

import "fmt"

type UnionFind struct {
	parent []int
	rank   []int
}

func NewUnionFind(n int) *UnionFind {
	uf := &UnionFind{parent: make([]int, n), rank: make([]int, n)}
	for i := 0; i < n; i++ {
		uf.parent[i] = i
	}
	return uf
}

func (uf *UnionFind) find(x int) int {
	if uf.parent[x] != x {
		uf.parent[x] = uf.find(uf.parent[x])
	}
	return uf.parent[x]
}

func (uf *UnionFind) unite(x, y int) bool {
	rx := uf.find(x)
	ry := uf.find(y)
	if rx == ry {
		return false
	}
	if uf.rank[rx] < uf.rank[ry] {
		uf.parent[rx] = ry
	} else if uf.rank[rx] > uf.rank[ry] {
		uf.parent[ry] = rx
	} else {
		uf.parent[ry] = rx
		uf.rank[rx]++
	}
	return true
}

func (uf *UnionFind) connected(x, y int) bool {
	return uf.find(x) == uf.find(y)
}

func hasCycle(edges [][]int, n int) bool {
	uf := NewUnionFind(n)
	for _, edge := range edges {
		u, v := edge[0], edge[1]
		if uf.connected(u, v) {
			return true
		}
		uf.unite(u, v)
	}
	return false
}

func main() {
	uf := NewUnionFind(5)
	uf.unite(1, 2)
	fmt.Println(uf.parent)
	uf.unite(2, 3)
	fmt.Println(uf.parent)
	uf.unite(1, 4)
	fmt.Println(uf.parent)
	fmt.Println("connected(3, 4) =", uf.connected(3, 4))
	fmt.Println("unite(2, 4) =", uf.unite(2, 4))
	edges := [][]int{{0, 1}, {1, 2}, {2, 3}, {3, 1}}
	fmt.Println("hasCycle =", hasCycle(edges, 4))
}
```

- The constructor sets `parent[i] = i` so every item starts as its own root, and every rank starts at 0.
- `parent[x] = find(parent[x])` is path compression. The call returns the root, and x is pointed straight at it.
- `unite` works on the roots `rx` and `ry`, never on x and y. If they match it returns false at once.
- The three rank branches follow the rule: lower rank goes under higher rank, and only a tie adds 1 to the rank of the new root.
- Returning true or false from `unite` is handy. Kruskal's algorithm keeps an edge only when it returns true, and a counter of sets drops by 1 on every true.
- The program prints the parent array after each union: [0, 1, 1, 3, 4], then [0, 1, 1, 1, 4], then [0, 1, 1, 1, 1]. These match the dry run table.
- It then prints that `connected(3, 4)` is true and `unite(2, 4)` is false. `hasCycle` prints true for the edges (0, 1), (1, 2), (2, 3) and (3, 1). C# and Python print True and False with a capital letter.

## 10. Time and Space Complexity

Here n is the number of items. With both fixes the cost is measured as **amortised** time. That means the average cost per operation over a long run of operations, even if one single call is slower.

| Operation or Approach | Time | Space | Why |
|---|---|---|---|
| Build UnionFind(n) | O(n) | O(n) | Fill parent and rank once |
| find, union, connected (both fixes) | O(α(n)) amortised | O(1) extra | Trees stay almost flat |
| Union by rank only | O(log n) | O(1) extra | Height never passes log₂ n |
| No fixes | O(n) | O(1) extra | The tree can become a chain |
| hasCycle with E edges | O(n + E × α(n)) | O(n) | One build plus two finds per edge |

α(n) is the **inverse Ackermann function**. It grows so slowly that it is at most 4 for any n you could ever store, even 10⁸⁰. So in practice each operation is constant time.

Path compression alone also gives O(log n) amortised. The near constant bound needs both fixes together.

Space is O(n) for the two arrays. The recursive `find` also uses stack space equal to the path length. With union by rank that is at most O(log n), so deep recursion is not a worry.

## 11. Common Mistakes

These are the bugs beginners hit most often with Union Find.

- **Linking the items instead of the roots.** Writing `parent[x] = y` can cut x away from its old group. Fix: always find both roots first and link root to root.
- **Forgetting to initialise parent.** If `parent` starts as all zeros then every item looks like a child of 0. Fix: set `parent[i] = i` for every i.
- **Comparing parents instead of roots.** `parent[x] == parent[y]` is only true for direct siblings. Fix: compare `find(x) == find(y)`.
- **Raising the rank on every union.** The rank grows only on a tie. Fix: add 1 to the new root's rank only when both ranks were equal.
- **Off by one with 1 based labels.** Items numbered 1 to n need an array of size n + 1. Fix: create `UnionFind(n + 1)` or subtract 1 from every label.
- **Using it for directed cycles or for deleting edges.** Union Find can only merge sets. It cannot split them. Fix: use DFS for directed graphs and rebuild when edges are removed.

## 12. When To Use It

Look for these signals in the problem statement.

- Items fall into **groups**, and groups only ever **merge**. Nothing is ever split.
- The question asks again and again whether two items are **connected** or in the same group.
- It asks for the **number of components** or the size of each group after some joins.
- Edges arrive one by one and you must react to each, for example to skip an edge that makes a cycle.
- The problem says things like friends of friends, accounts with a shared email or equal variables.

![Decision: if groups only merge and connected is asked again and again, use Union Find. Otherwise BFS or DFS also works](images/graphs-union-find/14-when-to-use-ab74d57c.png)

*Merge only groups plus repeated questions point to Union Find.*

### Classic Problems

- Number of Provinces, LeetCode 547 (count the sets)
- Redundant Connection, LeetCode 684 (the cycle check above)
- Graph Valid Tree, LeetCode 261 (no cycle and one set)
- Accounts Merge, LeetCode 721 (union accounts with a shared email)
- Min Cost to Connect All Points, LeetCode 1584 (Kruskal's algorithm)

## 13. Key Takeaways

- Union Find keeps items in groups that never overlap. It answers whether two items are together and merges two groups.
- Each group is a tree in a `parent` array. The root points to itself and names the group.
- Same root means same set. A union finds both roots and links one under the other.
- Path compression points every item on a find path straight at the root.
- Union by rank puts the shorter tree under the taller one and raises a rank only on a tie.
- With both fixes each operation costs O(α(n)) amortised, which is constant in practice. The space is O(n).
- Reach for it when groups only merge and connectivity is asked again and again, as in cycle checks and Kruskal's algorithm.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Number of Provinces](https://leetcode.com/problems/number-of-provinces/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/number-of-provinces.md) |
| 2 | [Redundant Connection](https://leetcode.com/problems/redundant-connection/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/redundant-connection.md) |
| 3 | [Accounts Merge](https://leetcode.com/problems/accounts-merge/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/accounts-merge.md) |
| 4 | [Min Cost to Connect All Points](https://leetcode.com/problems/min-cost-to-connect-all-points/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/min-cost-to-connect-all-points.md) |
