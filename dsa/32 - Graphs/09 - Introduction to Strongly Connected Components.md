# Introduction to Strongly Connected Components

*Graphs › Strongly Connected Components*

> Find groups of nodes in a directed graph that can all reach each other

Source: https://algorithmxlr8.io/dsa-topic/graphs-strongly-connected-components

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/graphs-strongly-connected-components-e1f01310b3af5f2156e3.mp4)

[![Video lesson](images/graphs-strongly-connected-components/video-poster.webp)](https://media.algorithmxlr8.io/dsa/graphs-strongly-connected-components-e1f01310b3af5f2156e3.mp4)

## Introduction

A **strongly connected component** (SCC) is a group of nodes in a directed graph where every node can reach every other node of the group by following the arrows.

Think of a city with one way streets. In some areas you can drive from any corner to any other corner and still find a way back. Each such area is an SCC. A road that leaves an area and never lets you come back joins two different SCCs.

SCCs explain the cycles of a directed graph. Shrink every SCC to a single node and all cycles disappear. Then tools like topological sort and DP on a DAG work again. Interview problems use SCCs for circular dependencies, 2 SAT and reachability questions.

After this doc you will be able to find every SCC by hand and in code with two linear time algorithms called Kosaraju and Tarjan.

![Directed graph with a loop A to B to C to A and a loop D to E to D, joined by a single edge C to D](images/graphs-strongly-connected-components/01-overview-34b1cc16.png)

*Two loops form two SCCs. The one way edge C → D joins them.*

## 1. The Problem It Solves

Here is the graph we use through the whole doc. The edges A → B, B → C and C → A form one loop. The edges D → E and E → D form a second loop. One more edge C → D joins them in one direction only.

In a **directed** graph every edge has a direction. Node v is **reachable** from u when you can walk from u to v along the arrows. A path from u to v does not mean there is a path back.

The task is to split the nodes into groups where every node of a group reaches every other node of that group. Each group must be **maximal**. That means you cannot add one more node and keep the property. Such a group is a strongly connected component.

Every node belongs to exactly one SCC. A node that sits on no cycle is still an SCC of size 1.

### The Naive Way

The simple idea is to run a DFS from every node and note which nodes it reaches. Then u and v share an SCC exactly when u reaches v and v reaches u.

| Start node | Nodes it reaches |
|---|---|
| A | A, B, C, D, E |
| B | A, B, C, D, E |
| C | A, B, C, D, E |
| D | D, E |
| E | D, E |

A, B and C reach each other. So they form one SCC. D and E reach each other too. But D cannot reach A, so D is not in the first group. The answer is two SCCs: `{A, B, C}` and `{D, E}`.

![Node A reaches D through B and C, but a dotted arrow from D back to A is marked no path back](images/graphs-strongly-connected-components/02-no-way-back-419d2907.png)

*A reaches D but D has no path back to A. So they are in different SCCs.*

### Why the Naive Way Is Slow

One DFS costs O(V + E), where V is the number of nodes and E is the number of edges. Running it from all V nodes costs **O(V × (V + E))**. The reach table alone needs O(V²) space.

For a graph with 10⁵ nodes and 10⁵ edges that is about 2 × 10¹⁰ steps. We want all SCCs in one or two DFS passes instead. That is O(V + E).

## 2. The Core Idea

Look at the graph again. Edges inside an SCC form loops. Edges between two SCCs can only go one way. If they went both ways, the two groups would reach each other and merge into one SCC.

An SCC with no edge going out to another SCC is called a **sink SCC**. Here `{D, E}` is a sink SCC. An SCC with no edge coming in from another SCC is a **source SCC**. Here `{A, B, C}` is the source.

![The example graph with D and E highlighted in blue as the nodes reached by a DFS that starts at D](images/graphs-strongly-connected-components/03-core-idea-291ec013.png)

*A DFS that starts at D stays inside the sink SCC D, E.*

Now the key fact. A DFS that starts inside a sink SCC can never leave it, because no edge leads out. It visits exactly the nodes of that SCC and nothing more.

> 💡 **Start a DFS inside a sink SCC and it collects exactly one SCC.** Mark it visited and repeat with the next sink.

Why is this enough? Once `{D, E}` is found and marked visited, `{A, B, C}` becomes a sink of what is left. A DFS from any of its nodes now reaches only unvisited nodes of its own group.

The hard part is finding a node inside a sink SCC before we know the groups. Kosaraju does it with finish times and a reversed graph. Tarjan does it with a stack and one extra number per node.

## 3. Kosaraju Algorithm

**Kosaraju algorithm** finds all SCCs with two DFS passes and one reversal of the edges. Each pass is an ordinary DFS.

![Kosaraju steps. Pass 1 records finish order. Then every edge is reversed. Pass 2 runs DFS on the transpose in reverse finish order and each DFS tree is one SCC](images/graphs-strongly-connected-components/04-kosaraju-steps-22f5aeae.png)

*Kosaraju in three steps. Each DFS tree of pass 2 is one SCC.*

### Finish Order

A node **finishes** in DFS when all its neighbours are explored and its call returns. Pass 1 appends each node to a list called `order` at that moment.

The rule that makes everything work is simple. The node that finishes last always lies in a source SCC.

Take an edge from SCC X to SCC Y. If DFS enters X first, it walks into Y and finishes all of Y before X ends. If DFS enters Y first, it cannot get back to X. So Y finishes completely before X even starts. Either way the last finish in X comes after every finish in Y.

### The Transpose Graph

The **transpose** of a graph is the same graph with every edge reversed. A → B becomes B → A.

Reversing keeps every SCC the same, because a loop walked backwards is still a loop. But the edges between SCCs flip. The source SCC of the original graph becomes a sink SCC of the transpose.

### Peel the SCCs

Pass 2 takes nodes from the end of `order`, the latest finisher first. If a node is not visited yet, it starts a DFS on the transpose. Everything that DFS reaches is one SCC.

The first start node lies in a source SCC of the original graph. That SCC is a sink in the transpose, so the DFS is trapped inside it. The next unvisited node in the order lies in a source SCC of what remains, and the same reasoning repeats.

> **Note:** Pass 2 must use the transpose. On the original graph the DFS from A walks through C → D into the other group and puts all five nodes in one wrong SCC.

## 4. Kosaraju Step by Step

Let us run Kosaraju on our graph. The table lists the neighbours of each node in the order DFS tries them, for the graph and for its transpose.

| Node | Neighbours in graph | Neighbours in transpose |
|---|---|---|
| A | B | C |
| B | C | A |
| C | A, D | B |
| D | E | C, E |
| E | D | D |

### Pass 1 on the Graph

Start at A and go A → B → C. From C the edge to A leads to a visited node, so skip it. Take C → D and then D → E. From E the edge to D is visited too.

E has nothing new left, so E finishes first. D finishes next and then C. B and A finish last. So `order = [E, D, C, B, A]`.

![DFS from A with the finish position written in each node. E finishes first and A finishes fifth](images/graphs-strongly-connected-components/05-finish-order-c3713217.png)

*Pass 1 finishes E first and A last.*

### Reverse the Edges

Flip all six edges. The loop A → B → C → A becomes A → C → B → A. The edge C → D becomes D → C. D and E still point at each other.

![The transpose graph with the loop A to C to B to A, the pair D and E and one edge from D to C](images/graphs-strongly-connected-components/06-transpose-2810665c.png)

*In the transpose every arrow points the other way. C → D became D → C.*

### Pass 2 on the Transpose

Read `order` from the end. The nodes then come as `A, B, C, D, E`. A is not visited. A DFS from A on the transpose goes A → C → B, and B → A leads back to a visited node. Nothing else is reachable. So **SCC 0 = {A, C, B}**.

![Transpose graph with A and C and B highlighted as reached from A. D and E stay white](images/graphs-strongly-connected-components/07-pass2-abc-93ec5abb.png)

*The DFS from A cannot reach D or E in the transpose.*

B and C are already visited, so skip them. D is not. A DFS from D tries D → C, but C is done. It goes D → E instead, and E → D is visited. So **SCC 1 = {D, E}**. E is already visited and the pass ends.

![Transpose graph with A, B and C grey as done and D and E red as the second SCC](images/graphs-strongly-connected-components/08-pass2-de-4eaa3709.png)

*The DFS from D skips the finished node C and collects D and E.*

| Step | Node from order | Visited already? | DFS on transpose reaches | Result |
|---|---|---|---|---|
| 1 | A | no | A, C, B | SCC 0 |
| 2 | B | yes | nothing | skip |
| 3 | C | yes | nothing | skip |
| 4 | D | no | D, E | SCC 1 |
| 5 | E | yes | nothing | skip |

Kosaraju found **2 SCCs**. `{A, B, C}` got label 0 and `{D, E}` got label 1. This matches the naive answer.

## 5. Tarjan Algorithm

**Tarjan algorithm** finds every SCC in a single DFS on the original graph. It needs no transpose. It keeps two numbers per node and one stack.

### Discovery Time and Low Link

`disc[u]` is the **discovery time** of u. The first node DFS visits gets 0, the next gets 1 and so on.

`low[u]` is the **low link** of u. It is the smallest discovery time u can reach by going down its own DFS subtree and then taking at most one edge to a node that is still on the stack.

Each node is pushed on a stack when it is discovered. It stays there until its whole SCC is found. So the stack holds the nodes whose SCC is still open.

![Path A to B to C with disc and low values, and a dotted edge from C back to A which is on the stack, giving low of C equal to 0](images/graphs-strongly-connected-components/09-tarjan-low-fadc03d8.png)

*C sees A on the stack, so low[C] drops to 0.*

### Updating Low

- **Tree edge u → v** where v is not visited yet. Run DFS on v first. Then set `low[u] = min(low[u], low[v])`, because whatever v can reach u can reach too.
- **Edge u → v where v is still on the stack.** v belongs to the same open SCC as u. Set `low[u] = min(low[u], disc[v])`.
- **Edge u → v where v is visited but off the stack.** v already belongs to a finished SCC. Ignore the edge.

### When to Pop

After all edges of u are done, check whether `low[u] == disc[u]`. If it is true, nothing below u can climb above u. So u is the **root** of its SCC, the first node of that SCC that DFS discovered.

Pop the stack until u itself comes off. The popped nodes form one SCC.

> 💡 **If low[u] equals disc[u], pop the stack down to u.** Those nodes are one SCC.

Why does this work? The first SCC to be popped has no edge to any node still on the stack and no finished SCC exists yet. So it is a sink SCC, the same idea as in section 2. That is also why Tarjan reports SCCs in **reverse topological order**. The sink group with no edge leaving it comes out first.

## 6. Tarjan Step by Step

Now run Tarjan on the same graph. DFS starts at A and tries neighbours in the same order as before.

### Going Down

A gets disc 0, B gets disc 1 and C gets disc 2. Each one is pushed on the stack. Now it holds A, B and C from bottom to top. At first every low equals its disc.

C looks at A. A is on the stack, so `low[C] = min(2, 0) = 0`. C now knows it can climb back to A.

C then visits D with disc 3, and D visits E with disc 4. E looks at D, which is on the stack. So `low[E] = min(4, 3) = 3`.

### The First SCC

E has no more edges. Its low is 3 and its disc is 4, so E is not a root and it stays on the stack.

Back at D, `low[D] = min(3, low[E]) = min(3, 3) = 3`. That equals `disc[D] = 3`, so D is a root. Pop E and then D. **SCC 0 = {E, D}**.

![Stack of five nodes from A at the bottom to E at the top. D and E are popped in red as SCC 0 and the rest stay](images/graphs-strongly-connected-components/10-tarjan-pop-de-8d0398a4.png)

*At D the low link equals the discovery time, so E and D are popped.*

### The Second SCC

Back at C, `low[C] = min(0, low[D]) = min(0, 3) = 0`. Low 0 is not disc 2, so C stays. Back at B, `low[B] = min(1, 0) = 0`. That is not disc 1 either.

Back at A, `low[A] = min(0, 0) = 0`. That equals `disc[A]`, so A is a root. Pop C, then B, then A. **SCC 1 = {C, B, A}**.

![Stack A, B, C all popped in red as SCC 1](images/graphs-strongly-connected-components/11-tarjan-pop-abc-a693ad27.png)

*At A the low link equals the discovery time. C, B and A are popped.*

| Step | Event | disc / low | Stack, bottom to top | SCC found |
|---|---|---|---|---|
| 1 | visit A | A: 0 / 0 | A | none |
| 2 | visit B | B: 1 / 1 | A B | none |
| 3 | visit C | C: 2 / 2 | A B C | none |
| 4 | C sees A on stack | C: 2 / 0 | A B C | none |
| 5 | visit D | D: 3 / 3 | A B C D | none |
| 6 | visit E | E: 4 / 4 | A B C D E | none |
| 7 | E sees D on stack | E: 4 / 3 | A B C D E | none |
| 8 | E done, 3 ≠ 4 | no change | A B C D E | none |
| 9 | D done, 3 = 3 | D: 3 / 3 | A B C | {E, D} |
| 10 | C done, 0 ≠ 2 | C: 2 / 0 | A B C | none |
| 11 | B done, 0 ≠ 1 | B: 1 / 0 | A B C | none |
| 12 | A done, 0 = 0 | A: 0 / 0 | empty | {C, B, A} |

Tarjan also finds 2 SCCs. It found `{D, E}` first while Kosaraju found `{A, B, C}` first. The groups are the same and only the labels differ.

## 7. Code Implementation

`kosaraju(n, adj)` and `tarjan(n, adj)` both take the number of nodes and the adjacency list. The program runs both on our example graph and prints the labels. Nodes are numbered 0 to n − 1. Both return `comp`, where `comp[u]` is the SCC label of node u.

C# uses PascalCase method names. Python writes `on_stack` for `onStack` and raises the recursion limit, because a deep graph needs a deep DFS.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <functional>
#include <algorithm>
#include <string>
using namespace std;

void dfs1(int u, vector<vector<int>>& adj, vector<bool>& vis, vector<int>& order) {
    vis[u] = true;
    for (int v : adj[u]) {
        if (!vis[v]) dfs1(v, adj, vis, order);
    }
    order.push_back(u);
}

void dfs2(int u, vector<vector<int>>& radj, vector<bool>& vis, vector<int>& comp, int c) {
    vis[u] = true;
    comp[u] = c;
    for (int v : radj[u]) {
        if (!vis[v]) dfs2(v, radj, vis, comp, c);
    }
}

vector<int> kosaraju(int n, vector<vector<int>>& adj) {
    vector<vector<int>> radj(n);
    for (int u = 0; u < n; u++) {
        for (int v : adj[u]) radj[v].push_back(u);
    }
    vector<bool> vis(n, false);
    vector<int> order;
    for (int i = 0; i < n; i++) {
        if (!vis[i]) dfs1(i, adj, vis, order);
    }
    fill(vis.begin(), vis.end(), false);
    vector<int> comp(n, -1);
    int c = 0;
    for (int i = n - 1; i >= 0; i--) {
        int u = order[i];
        if (!vis[u]) {
            dfs2(u, radj, vis, comp, c);
            c++;
        }
    }
    return comp;
}

vector<int> tarjan(int n, vector<vector<int>>& adj) {
    vector<int> disc(n, -1), low(n, 0), comp(n, -1), st;
    vector<bool> onStack(n, false);
    int timer = 0, c = 0;
    function<void(int)> dfs = [&](int u) {
        disc[u] = low[u] = timer++;
        st.push_back(u);
        onStack[u] = true;
        for (int v : adj[u]) {
            if (disc[v] == -1) {
                dfs(v);
                low[u] = min(low[u], low[v]);
            } else if (onStack[v]) {
                low[u] = min(low[u], disc[v]);
            }
        }
        if (low[u] == disc[u]) {
            while (true) {
                int w = st.back();
                st.pop_back();
                onStack[w] = false;
                comp[w] = c;
                if (w == u) break;
            }
            c++;
        }
    };
    for (int i = 0; i < n; i++) {
        if (disc[i] == -1) dfs(i);
    }
    return comp;
}

void show(const string& name, const vector<int>& comp) {
    cout << name << ": [";
    for (int i = 0; i < (int)comp.size(); i++) {
        if (i > 0) cout << ", ";
        cout << comp[i];
    }
    cout << "]" << endl;
}

int main() {
    vector<vector<int>> adj = {{1}, {2}, {0, 3}, {4}, {3}};
    show("kosaraju", kosaraju(5, adj));
    show("tarjan", tarjan(5, adj));
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    public static void dfs1(int u, List<List<Integer>> adj, boolean[] vis, List<Integer> order) {
        vis[u] = true;
        for (int v : adj.get(u)) {
            if (!vis[v]) dfs1(v, adj, vis, order);
        }
        order.add(u);
    }

    public static void dfs2(int u, List<List<Integer>> radj, boolean[] vis, int[] comp, int c) {
        vis[u] = true;
        comp[u] = c;
        for (int v : radj.get(u)) {
            if (!vis[v]) dfs2(v, radj, vis, comp, c);
        }
    }

    public static int[] kosaraju(int n, List<List<Integer>> adj) {
        List<List<Integer>> radj = new ArrayList<>();
        for (int i = 0; i < n; i++) radj.add(new ArrayList<>());
        for (int u = 0; u < n; u++) {
            for (int v : adj.get(u)) radj.get(v).add(u);
        }
        boolean[] vis = new boolean[n];
        List<Integer> order = new ArrayList<>();
        for (int i = 0; i < n; i++) {
            if (!vis[i]) dfs1(i, adj, vis, order);
        }
        Arrays.fill(vis, false);
        int[] comp = new int[n];
        Arrays.fill(comp, -1);
        int c = 0;
        for (int i = n - 1; i >= 0; i--) {
            int u = order.get(i);
            if (!vis[u]) {
                dfs2(u, radj, vis, comp, c);
                c++;
            }
        }
        return comp;
    }

    static int[] disc, low, comp;
    static boolean[] onStack;
    static Deque<Integer> stack;
    static int timer, c;

    public static void dfs(int u, List<List<Integer>> adj) {
        disc[u] = low[u] = timer++;
        stack.push(u);
        onStack[u] = true;
        for (int v : adj.get(u)) {
            if (disc[v] == -1) {
                dfs(v, adj);
                low[u] = Math.min(low[u], low[v]);
            } else if (onStack[v]) {
                low[u] = Math.min(low[u], disc[v]);
            }
        }
        if (low[u] == disc[u]) {
            while (true) {
                int w = stack.pop();
                onStack[w] = false;
                comp[w] = c;
                if (w == u) break;
            }
            c++;
        }
    }

    public static int[] tarjan(int n, List<List<Integer>> adj) {
        disc = new int[n];
        low = new int[n];
        comp = new int[n];
        Arrays.fill(disc, -1);
        Arrays.fill(comp, -1);
        onStack = new boolean[n];
        stack = new ArrayDeque<>();
        timer = 0;
        c = 0;
        for (int i = 0; i < n; i++) {
            if (disc[i] == -1) dfs(i, adj);
        }
        return comp;
    }

    public static void main(String[] args) {
        List<List<Integer>> adj = List.of(List.of(1), List.of(2), List.of(0, 3), List.of(4), List.of(3));
        System.out.println("kosaraju: " + Arrays.toString(kosaraju(5, adj)));
        System.out.println("tarjan: " + Arrays.toString(tarjan(5, adj)));
    }
}
```

**python**

```python
import sys

sys.setrecursionlimit(1 << 20)


def kosaraju(n, adj):
    radj = [[] for _ in range(n)]
    for u in range(n):
        for v in adj[u]:
            radj[v].append(u)
    vis = [False] * n
    order = []

    def dfs1(u):
        vis[u] = True
        for v in adj[u]:
            if not vis[v]:
                dfs1(v)
        order.append(u)

    for i in range(n):
        if not vis[i]:
            dfs1(i)
    vis = [False] * n
    comp = [-1] * n

    def dfs2(u, c):
        vis[u] = True
        comp[u] = c
        for v in radj[u]:
            if not vis[v]:
                dfs2(v, c)

    c = 0
    for u in reversed(order):
        if not vis[u]:
            dfs2(u, c)
            c += 1
    return comp


def tarjan(n, adj):
    disc = [-1] * n
    low = [0] * n
    on_stack = [False] * n
    stack = []
    comp = [-1] * n
    timer = 0
    c = 0

    def dfs(u):
        nonlocal timer, c
        disc[u] = timer
        low[u] = timer
        timer += 1
        stack.append(u)
        on_stack[u] = True
        for v in adj[u]:
            if disc[v] == -1:
                dfs(v)
                low[u] = min(low[u], low[v])
            elif on_stack[v]:
                low[u] = min(low[u], disc[v])
        if low[u] == disc[u]:
            while True:
                w = stack.pop()
                on_stack[w] = False
                comp[w] = c
                if w == u:
                    break
            c += 1

    for i in range(n):
        if disc[i] == -1:
            dfs(i)
    return comp


if __name__ == "__main__":
    adj = [[1], [2], [0, 3], [4], [3]]
    print("kosaraju:", kosaraju(5, adj))
    print("tarjan:", tarjan(5, adj))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    public static void Dfs1(int u, List<List<int>> adj, bool[] vis, List<int> order)
    {
        vis[u] = true;
        foreach (int v in adj[u])
        {
            if (!vis[v]) Dfs1(v, adj, vis, order);
        }
        order.Add(u);
    }

    public static void Dfs2(int u, List<List<int>> radj, bool[] vis, int[] comp, int c)
    {
        vis[u] = true;
        comp[u] = c;
        foreach (int v in radj[u])
        {
            if (!vis[v]) Dfs2(v, radj, vis, comp, c);
        }
    }

    public static int[] Kosaraju(int n, List<List<int>> adj)
    {
        var radj = new List<List<int>>();
        for (int i = 0; i < n; i++) radj.Add(new List<int>());
        for (int u = 0; u < n; u++)
        {
            foreach (int v in adj[u]) radj[v].Add(u);
        }
        bool[] vis = new bool[n];
        var order = new List<int>();
        for (int i = 0; i < n; i++)
        {
            if (!vis[i]) Dfs1(i, adj, vis, order);
        }
        Array.Fill(vis, false);
        int[] comp = new int[n];
        Array.Fill(comp, -1);
        int c = 0;
        for (int i = n - 1; i >= 0; i--)
        {
            int u = order[i];
            if (!vis[u])
            {
                Dfs2(u, radj, vis, comp, c);
                c++;
            }
        }
        return comp;
    }

    static int[] disc, low, comp;
    static bool[] onStack;
    static Stack<int> stack;
    static int timer, c;

    public static void Dfs(int u, List<List<int>> adj)
    {
        disc[u] = low[u] = timer++;
        stack.Push(u);
        onStack[u] = true;
        foreach (int v in adj[u])
        {
            if (disc[v] == -1)
            {
                Dfs(v, adj);
                low[u] = Math.Min(low[u], low[v]);
            }
            else if (onStack[v])
            {
                low[u] = Math.Min(low[u], disc[v]);
            }
        }
        if (low[u] == disc[u])
        {
            while (true)
            {
                int w = stack.Pop();
                onStack[w] = false;
                comp[w] = c;
                if (w == u) break;
            }
            c++;
        }
    }

    public static int[] Tarjan(int n, List<List<int>> adj)
    {
        disc = new int[n];
        low = new int[n];
        comp = new int[n];
        Array.Fill(disc, -1);
        Array.Fill(comp, -1);
        onStack = new bool[n];
        stack = new Stack<int>();
        timer = 0;
        c = 0;
        for (int i = 0; i < n; i++)
        {
            if (disc[i] == -1) Dfs(i, adj);
        }
        return comp;
    }

    public static void Main()
    {
        var adj = new List<List<int>>
        {
            new List<int> { 1 },
            new List<int> { 2 },
            new List<int> { 0, 3 },
            new List<int> { 4 },
            new List<int> { 3 }
        };
        Console.WriteLine("kosaraju: [" + string.Join(", ", Kosaraju(5, adj)) + "]");
        Console.WriteLine("tarjan: [" + string.Join(", ", Tarjan(5, adj)) + "]");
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

func kosaraju(n int, adj [][]int) []int {
	radj := make([][]int, n)
	for u := 0; u < n; u++ {
		for _, v := range adj[u] {
			radj[v] = append(radj[v], u)
		}
	}
	vis := make([]bool, n)
	order := []int{}
	var dfs1 func(u int)
	dfs1 = func(u int) {
		vis[u] = true
		for _, v := range adj[u] {
			if !vis[v] {
				dfs1(v)
			}
		}
		order = append(order, u)
	}
	for i := 0; i < n; i++ {
		if !vis[i] {
			dfs1(i)
		}
	}
	vis = make([]bool, n)
	comp := make([]int, n)
	for i := range comp {
		comp[i] = -1
	}
	var dfs2 func(u, c int)
	dfs2 = func(u, c int) {
		vis[u] = true
		comp[u] = c
		for _, v := range radj[u] {
			if !vis[v] {
				dfs2(v, c)
			}
		}
	}
	c := 0
	for i := n - 1; i >= 0; i-- {
		u := order[i]
		if !vis[u] {
			dfs2(u, c)
			c++
		}
	}
	return comp
}

func tarjan(n int, adj [][]int) []int {
	disc := make([]int, n)
	low := make([]int, n)
	comp := make([]int, n)
	for i := 0; i < n; i++ {
		disc[i] = -1
		comp[i] = -1
	}
	onStack := make([]bool, n)
	stack := []int{}
	timer, c := 0, 0
	var dfs func(u int)
	dfs = func(u int) {
		disc[u] = timer
		low[u] = timer
		timer++
		stack = append(stack, u)
		onStack[u] = true
		for _, v := range adj[u] {
			if disc[v] == -1 {
				dfs(v)
				low[u] = min(low[u], low[v])
			} else if onStack[v] {
				low[u] = min(low[u], disc[v])
			}
		}
		if low[u] == disc[u] {
			for {
				w := stack[len(stack)-1]
				stack = stack[:len(stack)-1]
				onStack[w] = false
				comp[w] = c
				if w == u {
					break
				}
			}
			c++
		}
	}
	for i := 0; i < n; i++ {
		if disc[i] == -1 {
			dfs(i)
		}
	}
	return comp
}

func show(name string, comp []int) {
	fmt.Println(name+":", strings.ReplaceAll(fmt.Sprint(comp), " ", ", "))
}

func main() {
	adj := [][]int{{1}, {2}, {0, 3}, {4}, {3}}
	show("kosaraju", kosaraju(5, adj))
	show("tarjan", tarjan(5, adj))
}

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}

```

- Kosaraju first builds `radj`, the transpose. For every edge u → v it adds u to the list of v.
- `dfs1` appends u to `order` only after all its neighbours are done. That records the finish order.
- The second loop walks `order` from the end. It starts `dfs2` on the transpose from every node not yet visited, and each start gets the next label `c`.
- In `tarjan`, `disc[u] = -1` means not visited yet. A new node gets the current `timer` as both its `disc` and its `low`.
- The `onStack` check makes sure an edge into a finished SCC never lowers `low[u]`.
- When `low[u] == disc[u]` the loop pops nodes and labels them with `c` until it removes u itself. Java and C# keep these arrays in static fields so the recursive `dfs` can share them.
- With A to E numbered 0 to 4 and `adj = [[1], [2], [0, 3], [4], [3]]`, `kosaraju` returns `[0, 0, 0, 1, 1]` and `tarjan` returns `[1, 1, 1, 0, 0]`. The groups match the dry runs and only the labels differ.

## 8. The Condensation Graph

The **condensation graph** replaces each SCC with one node. It has an edge from SCC X to SCC Y when some edge of the original graph goes from a node in X to a node in Y.

![Box SCC 0 holds A and B and C. Box SCC 1 holds D and E. One arrow joins them and comes from the edge C to D](images/graphs-strongly-connected-components/12-condensation-38e597b8.png)

*The condensation of our graph has two nodes and one edge.*

The condensation is always a **DAG**, a directed acyclic graph. If two SCCs had edges both ways, every node of one could reach every node of the other. Then they would be one SCC and not two.

To build it, loop over every edge u → v. If `comp[u] ≠ comp[v]`, add the edge `comp[u] → comp[v]`. This takes O(V + E). Skip repeated edges if the problem needs them only once.

Now DAG tools work on any directed graph. Topological sort gives an order of the groups. DP on the condensation solves problems like CSES Coin Collector. There you may revisit rooms and want the most coins, so each SCC becomes one node worth the sum of its coins.

> **Note:** The condensation does not solve longest simple path in the original graph. That problem stays hard when cycles exist. It helps when a path is allowed to repeat nodes inside an SCC.

## 9. Time and Space Complexity

Each pass visits every node once and checks every edge once. So both algorithms are linear in the size of the graph.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive DFS from every node | O(V × (V + E)) | O(V²) | V separate DFS runs and a V × V reach table |
| Kosaraju | O(V + E) | O(V + E) | Two DFS passes plus a full copy of the edges for the transpose |
| Tarjan | O(V + E) | O(V) | One DFS with disc, low and a stack |
| Build the condensation | O(V + E) | O(V + E) | One look at every edge |

Space here means extra memory beyond the input adjacency list. Kosaraju stores every edge again in the transpose. Tarjan only needs a few arrays of size V and the stack.

Recursion depth can reach V on a long chain. That costs O(V) call stack memory in both algorithms.

These bounds assume an adjacency list. With an adjacency matrix each DFS scans a full row for every node, so both algorithms become O(V²).

### Kosaraju or Tarjan

Pick Kosaraju when you want code that is easy to get right in an interview. Pick Tarjan when memory is tight or you want the SCCs in reverse topological order from one pass.

## 10. Common Mistakes

These are the bugs beginners hit most often with SCCs.

- **Using SCCs on an undirected graph.** There every connected group is already strongly connected. Fix: use connected components or union find.
- **Running pass 2 on the original graph.** The DFS from A flows through C → D and puts all five nodes in one group. Fix: pass 2 always runs on the transpose.
- **Wrong order in pass 2.** If you start with E, the first node to finish, the DFS on the transpose walks E → D → C → B → A and merges everything. Fix: start from the node that finished last.
- **Skipping the on stack check in Tarjan.** An edge into an SCC that was already popped then lowers `low[u]` by mistake. The root test fails and the SCC is never popped correctly. Fix: use `disc[v]` only when v is still on the stack.
- **Forgetting lone nodes and unreached parts.** A node on no cycle is still an SCC of size 1. Fix: start a DFS from every unvisited node and not only from node 0.
- **Stack overflow on deep graphs.** A chain of 10⁵ nodes needs 10⁵ nested calls. Fix: raise the recursion limit in Python or write the DFS with an explicit stack.

## 11. When To Use It

Look for these signals in the problem statement.

- The graph is **directed** and it may have cycles.
- It asks which nodes can reach each other in **both directions**, or whether every node can reach every other node.
- It talks about circular dependencies or groups of items that depend on each other.
- You want a DAG for topological sort or DP, but the graph has cycles. Collapse the SCCs first.
- It is a **2 SAT** problem with many either or conditions on true or false variables.

![Decision chart: if the graph is not directed use connected components. If cycles or two way reachability do not matter use plain DFS, BFS or topological sort. Otherwise find SCCs](images/graphs-strongly-connected-components/13-when-to-use-f944f5f6.png)

*A quick check before you reach for SCCs.*

### Classic Problems

- Planets and Kingdoms, CSES: give every node its SCC label.
- Flight Routes Check, CSES: the graph is strongly connected exactly when it has one SCC.
- Coin Collector, CSES: find SCCs and then run DP on the condensation.
- Giant Pizza, CSES: a 2 SAT problem. A solution exists only when no x and not x share an SCC.
- Longest Cycle in a Graph, LeetCode 2360: every node has at most one outgoing edge. So each SCC with two or more nodes is one cycle.

## 12. Key Takeaways

- An SCC is a maximal group of nodes in a directed graph where every node reaches every other node.
- Edges between SCCs only go one way, so the condensation graph is always a DAG.
- A DFS that starts inside a sink SCC collects exactly that SCC. Both algorithms are built on this fact.
- Kosaraju runs DFS for finish order, reverses the edges and then runs DFS again in reverse finish order.
- Tarjan uses one DFS with `disc`, `low` and a stack. It pops an SCC when `low[u]` equals `disc[u]`.
- Both run in O(V + E). Tarjan saves the memory of the transpose.
- Use SCCs for cycles in directed graphs, for 2 SAT and for DP on a condensed DAG.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Course Schedule](https://leetcode.com/problems/course-schedule/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/course-schedule.md) |
| 2 | [Course Schedule II](https://leetcode.com/problems/course-schedule-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/course-schedule-ii.md) |
