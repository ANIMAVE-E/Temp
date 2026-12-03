# Introduction to Network Flow

*Graphs › Network Flow*

> Push as much flow as possible from a source to a sink through capacitated edges

Source: https://algorithmxlr8.io/dsa-topic/graphs-network-flow

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/graphs-network-flow-c4b6b08ba10bd9f0a418.mp4)

[![Video lesson](images/graphs-network-flow/video-poster.webp)](https://media.algorithmxlr8.io/dsa/graphs-network-flow-c4b6b08ba10bd9f0a418.mp4)

## Introduction

**Network flow** is about sending as much of something as possible through a network where every link has a limit.

Picture the water pipes of a big building. Each pipe can carry only so many litres per second. You want to know how much water can reach the top tank from the main tap at the same time.

Max flow is a favourite in contests and it hides inside many interview questions. Assigning jobs to people and cutting a network into two parts both turn into the same flow question.

By the end you will be able to find the maximum flow of a small network by hand and code it with the Edmonds-Karp algorithm.

![Flow network with source S, sink T and nodes A and B. Capacities: S to A 10, S to B 5, A to B 15, A to T 4, B to T 10.](images/graphs-network-flow/01-overview-77077cdf.png)

*Our example network. Each number is the capacity of that pipe.*

We use this one network through the whole doc. S is where flow starts and T is where it ends.

## 1. The Problem It Solves

Given the network above, find the largest amount that can flow from S to T at the same time. Every edge has a **capacity**, the most it can carry.

### The Naive Way

The first idea is greedy. Find any path from S to T that still has room and push as much as it can take. Repeat until no path has room.

Say greedy first picks the path S → A → B → T. Its edges can carry 10, 15 and 10. The smallest is 10, so it pushes 10.

![Greedy state: S to A 10/10 full, S to B 0/5, A to B 10/15, A to T 0/4, B to T 10/10 full. Stuck at 10, true max is 14.](images/graphs-network-flow/02-greedy-stuck-6739f02e.png)

*Greedy pushed 10 along S → A → B → T. Labels show flow/capacity.*

Now S → A is full and B → T is full. From S we can still reach B through the edge of capacity 5. But B → T has no room and B has no edge to A. Greedy stops at **10**.

### Why the Naive Way Fails

The true answer is **14**. Send 9 into A and 5 into B. A passes 4 straight to T and 5 to B. B then passes 10 to T.

Greedy made one bad early choice. It sent all 10 units from A through B and wasted the edge A → T.

Trying every possible way to split the flow is hopeless, because amounts can be split in endless ways. We need a method that can repair a bad choice.

## 2. The Core Idea

The repair is simple. Whenever we push flow along an edge, we also remember that this flow can be **sent back** later.

For an edge u → v with capacity c that already carries flow f, we keep two numbers. The forward room is c − f, the amount we can still add. The backward room is f, the amount we can take back.

![An edge u to v with capacity c and flow f gives a forward room u to v of c minus f and a backward room v to u of f.](images/graphs-network-flow/03-core-idea-0e49b742.png)

*Every edge gives a forward room of c − f and a backward room of f.*

Sending flow backward on v → u does not mean water runs uphill. It means we **cancel** some of the flow we sent earlier on u → v and send it somewhere better.

> 💡 **Keep pushing flow along any path that still has room, and let every push be undone later.** When no such path is left, the flow is the maximum.

Why does this work? Pushing some flow and then cancelling it is the same as never pushing it. So backward room lets the method rearrange old flow into any better plan. It never gets trapped by an early choice the way greedy did.

Section 8 shows the proof idea. The moment no path with room is left, a cut of the same size exists, and no flow can be bigger than a cut.

## 3. Flow Network Rules

A **flow network** is a directed graph where every edge has a capacity. One node is the **source** S, where flow starts. One node is the **sink** T, where flow ends.

A **flow** gives each edge an amount. We write it as flow/capacity. So 4/10 means 4 units move on an edge that can take 10.

### Two Rules of a Valid Flow

- **Capacity rule**: on every edge 0 ≤ flow ≤ capacity. A pipe never carries more than it can hold.
- **Conservation rule**: at every node except S and T, flow in = flow out. Nothing is stored or lost in the middle.

![Valid flow: S to A 9/10, S to B 5/5, A to B 5/15, A to T 4/4, B to T 10/10.](images/graphs-network-flow/04-valid-flow-e2b4ae5d.png)

*A valid flow of value 14. At A, 9 comes in and 4 + 5 = 9 goes out.*

Check node B in the picture. In comes 5 from S and 5 from A, which is 10 in total. Out goes 10 to T. The rule holds.

The **value** of a flow is the net amount that leaves S. Here it is 9 + 5 = 14, and the same 14 arrives at T.

The **maximum flow problem** asks for a valid flow with the biggest possible value.

> **Note:** Net means flow out of S minus flow into S. In most networks nothing flows back into S, so the value is just the total leaving S.

## 4. The Residual Graph

The **residual graph** shows the room that is left. For every edge it has a forward edge with the spare room and a backward edge with the flow that can be undone. Edges with 0 room are left out.

Take edge A → B from the greedy run in section 1. Its capacity is 15 and it carries 10.

![Residual edges between A and B: A to B with spare 5, B to A with undo 10.](images/graphs-network-flow/05-residual-edge-e1fd8725.png)

*Residual edges for A → B with capacity 15 and flow 10.*

So the residual graph has A → B with room 15 − 10 = 5 and B → A with room 10. A path may use either one.

### Augmenting Path and Bottleneck

An **augmenting path** is a path from S to T in the residual graph. Every edge on it has room greater than 0.

The **bottleneck** of the path is its smallest room. We can push exactly that much more flow along the path and no more.

For example, the path S → A → T in the fresh network has rooms 10 and 4. Its bottleneck is min(10, 4) = 4.

### Updating After a Push

When we push x along a path, each edge u → v on it loses x of forward room. Its reverse v → u gains x of backward room. These two changes are the whole update.

> **Note:** Store all rooms in one n × n matrix `cap`. The update is then `cap[u][v] -= x` and `cap[v][u] += x`. The same matrix is the capacity table and the residual graph at once.

## 5. Ford-Fulkerson and Edmonds-Karp

The **Ford-Fulkerson method** puts these pieces in a loop. Start with zero flow. While the residual graph has an augmenting path, push its bottleneck and update the rooms.

![Loop: start with flow 0, check for a path from S to T in the residual graph, if yes push the bottleneck and update residuals, if no the flow is maximum.](images/graphs-network-flow/06-method-loop-d6e1e73e.png)

*The Ford-Fulkerson loop stops when no augmenting path is left.*

It is called a method because it does not say how to find the path. A careless choice like plain DFS can be very slow when capacities are large.

With whole number capacities each push adds at least 1. So the loop runs at most F times, where F is the max flow value. The total time is O(E × F), and F can be huge.

### Edmonds-Karp Uses BFS

**Edmonds-Karp** is Ford-Fulkerson with one fixed rule. Always pick the augmenting path with the fewest edges, found by **BFS** (breadth first search).

With that rule the number of pushes is at most O(V × E), whatever the capacities are. Here V is the number of nodes and E is the number of edges.

This is the version we run by hand next and code in section 10.

## 6. Step by Step Example

Let us run Edmonds-Karp on the example. Number the nodes S = 0, A = 1, B = 2 and T = 3. BFS checks neighbours in this order, so ties go to the smaller number.

Edge labels in the pictures show flow/capacity. Blue nodes are on the path pushed in that round.

### First Augmenting Path

BFS from S reaches A and B. From A it reaches T. The shortest path is S → A → T.

Rooms on it are 10 and 4. The bottleneck is 4, so we push 4. Now S → A carries 4/10 and A → T is full at 4/4. Total = 4.

![After round 1: S to A 4/10, S to B 0/5, A to B 0/15, A to T 4/4 full, B to T 0/10. Total 4.](images/graphs-network-flow/07-round-1-a2bbdab2.png)

*Round 1 pushes 4 along S → A → T.*

### Second Augmenting Path

A → T has no room now. BFS reaches T through B instead. The path is S → B → T.

Rooms are 5 and 10. The bottleneck is 5, so we push 5. S → B is full at 5/5 and B → T carries 5/10. Total = 4 + 5 = 9.

![After round 2: S to A 4/10, S to B 5/5 full, A to B 0/15, A to T 4/4 full, B to T 5/10. Total 9.](images/graphs-network-flow/08-round-2-588f9c6b.png)

*Round 2 pushes 5 along S → B → T.*

### Third Augmenting Path

S → B and A → T are both full. The only way left is S → A → B → T. It has 3 edges and all of them still have room.

Rooms are 10 − 4 = 6, then 15, then 10 − 5 = 5. The bottleneck is 5, so we push 5. Total = 9 + 5 = 14.

![After round 3: S to A 9/10, S to B 5/5 full, A to B 5/15, A to T 4/4 full, B to T 10/10 full. Total 14.](images/graphs-network-flow/09-round-3-fb2bf3ee.png)

*Round 3 pushes 5 along S → A → B → T.*

### No Path Left

Now S → A has room 1 and S → B has room 0. From A we reach B through room 10. But A → T and B → T are both full.

The backward edges B → A, A → S and B → S only join S, A and B to each other. None of them leads to T. BFS cannot reach T and the loop stops.

| Round | BFS path | Rooms on path | Bottleneck | Total |
|---|---|---|---|---|
| 1 | S → A → T | 10, 4 | 4 | 4 |
| 2 | S → B → T | 5, 10 | 5 | 9 |
| 3 | S → A → B → T | 6, 15, 5 | 5 | 14 |
| 4 | none | none | none | **14** |

The maximum flow is **14**. That beats the 10 that greedy got in section 1.

## 7. Why Backward Edges Matter

Edmonds-Karp did not need a backward edge on this network. Other path choices do need them. Let us go back to the greedy start from section 1 and see a backward edge rescue it.

Greedy pushed 10 on S → A → B → T and plain greedy stopped at 10. The residual graph still has one path to T.

![Path S to B with spare 5, B to A backward undo 4 of 10, A to T with spare 4.](images/graphs-network-flow/10-backward-fix-c0ea0d6a.png)

*S → B → A → T uses the backward edge B → A to undo 4 units.*

The path is S → B with room 5, then the backward edge B → A with room 10, then A → T with room 4. The bottleneck is min(5, 10, 4) = 4. Push 4 and the total becomes 14.

What did the backward step mean? Pushing 4 on B → A lowered the flow on A → B from 10 to 6. Those 4 units now leave A by A → T. B gets 4 new units from S to make up for them.

| Edge | Greedy only | After the backward push |
|---|---|---|
| S → A | 10/10 | 10/10 |
| S → B | 0/5 | 4/5 |
| A → B | 10/15 | 6/15 |
| A → T | 0/4 | 4/4 |
| B → T | 10/10 | 10/10 |
| Value | 10 | **14** |

This final flow is different from the Edmonds-Karp one, but its value is the same 14. A network can have many maximum flows with one maximum value.

> **Note:** Without backward edges the method can get stuck below the maximum. Every max flow algorithm must add the reverse room on each push.

## 8. Max Flow Min Cut

A **cut** splits the nodes into two groups. The S side holds S and the T side holds T. The **capacity of a cut** is the sum of capacities on edges that go from the S side to the T side.

Every unit of flow must cross the cut to reach T. So no flow can be bigger than any cut.

The **max flow min cut theorem** says more. The maximum flow is exactly equal to the smallest cut capacity.

### Finding the Min Cut

After the algorithm stops, collect every node that S can still reach in the residual graph. Here S reaches A through room 1 and then B through room 10.

So the S side is `{S, A, B}` and the T side is `{T}`.

![Min cut between S, A, B on one side and T on the other. Cut edges A to T 4/4 and B to T 10/10. Cut = 4 + 10 = 14.](images/graphs-network-flow/11-min-cut-206be104.png)

*The min cut crosses A → T and B → T. Its capacity is 4 + 10 = 14.*

Edges crossing the cut are A → T with capacity 4 and B → T with capacity 10. The cut is 4 + 10 = 14, equal to the max flow. That equality proves 14 cannot be beaten.

Compare the cut around S alone. It crosses S → A and S → B, so its capacity is 10 + 5 = 15. That is bigger than 14 and so it is not the smallest.

This is also why Ford-Fulkerson is correct. When no augmenting path exists, every edge leaving the reachable group is full. So the flow equals that cut and must be the maximum.

> **Note:** The edges of the min cut are the real bottlenecks. Widening any pipe outside this cut cannot raise the max flow.

## 9. Modelling Problems as Flow

Coding max flow is the easy part. The real skill is turning a question into a network. These tricks cover most problems.

### Bipartite Matching

A **bipartite matching** pairs items from a left group with items from a right group. Each item is used at most once.

For example, Asha can do the Java job or the Go job. Ravi can do only the Java job. How many jobs can be filled?

Add a source with an edge to every person and a sink with an edge from every job. Join each person to every job they can do. Give every edge capacity 1.

![S links to Asha and Ravi. Asha links to Java and Go. Ravi links to Java. Java and Go link to T. Every edge has capacity 1.](images/graphs-network-flow/12-bipartite-5be3d19e.png)

*Every edge has capacity 1. The max flow is the size of the largest matching.*

Capacity 1 out of S means each person takes at most one job. Capacity 1 into T means each job goes to at most one person. The max flow here is 2. Asha takes Go and Ravi takes Java.

### Node Capacities

Sometimes a node has a limit, such as a router that can pass only 7 units. Split the node into an in copy and an out copy joined by one edge of capacity 7.

Edges that came into the node now go to the in copy. Edges that left the node now leave from the out copy.

### Many Sources or Sinks

If there are several starting points, add one super source with an edge to each of them. Do the same with a super sink for the end points.

Give each new edge the supply of that point. If there is no limit, use a very large number.

## 10. Code Implementation

`maxflow(n, s, t, cap)` returns the maximum flow from `s` to `t` using Edmonds-Karp. `cap` is an n × n matrix where `cap[u][v]` is the capacity of edge u → v, and 0 means no edge.

`main` builds the example with S = 0, A = 1, B = 2 and T = 3 and prints 14. C# names the method `MaxFlow` and uses the 2D array type `int[,]`.

**cpp**

```cpp
#include <climits>
#include <iostream>
#include <queue>
#include <vector>
using namespace std;

int maxflow(int n, int s, int t, vector<vector<int>> cap) {
    int total = 0;
    while (true) {
        vector<int> parent(n, -1);
        parent[s] = s;
        queue<int> q;
        q.push(s);
        while (!q.empty() && parent[t] == -1) {
            int u = q.front();
            q.pop();
            for (int v = 0; v < n; v++) {
                if (parent[v] == -1 && cap[u][v] > 0) {
                    parent[v] = u;
                    q.push(v);
                }
            }
        }
        if (parent[t] == -1) break;
        int bottleneck = INT_MAX;
        for (int v = t; v != s; v = parent[v])
            bottleneck = min(bottleneck, cap[parent[v]][v]);
        for (int v = t; v != s; v = parent[v]) {
            cap[parent[v]][v] -= bottleneck;
            cap[v][parent[v]] += bottleneck;
        }
        total += bottleneck;
    }
    return total;
}

int main() {
    int n = 4;
    vector<vector<int>> cap(n, vector<int>(n, 0));
    cap[0][1] = 10;
    cap[0][2] = 5;
    cap[1][2] = 15;
    cap[1][3] = 4;
    cap[2][3] = 10;
    cout << "Max flow = " << maxflow(n, 0, 3, cap) << endl;
    return 0;
}
```

**java**

```java
import java.util.*;

public class Main {
    static int maxflow(int n, int s, int t, int[][] cap) {
        int total = 0;
        while (true) {
            int[] parent = new int[n];
            Arrays.fill(parent, -1);
            parent[s] = s;
            Queue<Integer> q = new ArrayDeque<>();
            q.add(s);
            while (!q.isEmpty() && parent[t] == -1) {
                int u = q.poll();
                for (int v = 0; v < n; v++) {
                    if (parent[v] == -1 && cap[u][v] > 0) {
                        parent[v] = u;
                        q.add(v);
                    }
                }
            }
            if (parent[t] == -1) break;
            int bottleneck = Integer.MAX_VALUE;
            for (int v = t; v != s; v = parent[v])
                bottleneck = Math.min(bottleneck, cap[parent[v]][v]);
            for (int v = t; v != s; v = parent[v]) {
                cap[parent[v]][v] -= bottleneck;
                cap[v][parent[v]] += bottleneck;
            }
            total += bottleneck;
        }
        return total;
    }

    public static void main(String[] args) {
        int n = 4;
        int[][] cap = new int[n][n];
        cap[0][1] = 10;
        cap[0][2] = 5;
        cap[1][2] = 15;
        cap[1][3] = 4;
        cap[2][3] = 10;
        System.out.println("Max flow = " + maxflow(n, 0, 3, cap));
    }
}
```

**python**

```python
from collections import deque


def maxflow(n, s, t, cap):
    total = 0
    while True:
        parent = [-1] * n
        parent[s] = s
        q = deque([s])
        while q and parent[t] == -1:
            u = q.popleft()
            for v in range(n):
                if parent[v] == -1 and cap[u][v] > 0:
                    parent[v] = u
                    q.append(v)
        if parent[t] == -1:
            break
        bottleneck = float("inf")
        v = t
        while v != s:
            bottleneck = min(bottleneck, cap[parent[v]][v])
            v = parent[v]
        v = t
        while v != s:
            cap[parent[v]][v] -= bottleneck
            cap[v][parent[v]] += bottleneck
            v = parent[v]
        total += bottleneck
    return total


if __name__ == "__main__":
    n = 4
    cap = [[0] * n for _ in range(n)]
    cap[0][1] = 10
    cap[0][2] = 5
    cap[1][2] = 15
    cap[1][3] = 4
    cap[2][3] = 10
    print("Max flow =", maxflow(n, 0, 3, cap))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static int MaxFlow(int n, int s, int t, int[,] cap)
    {
        int total = 0;
        while (true)
        {
            int[] parent = new int[n];
            Array.Fill(parent, -1);
            parent[s] = s;
            Queue<int> q = new Queue<int>();
            q.Enqueue(s);
            while (q.Count > 0 && parent[t] == -1)
            {
                int u = q.Dequeue();
                for (int v = 0; v < n; v++)
                {
                    if (parent[v] == -1 && cap[u, v] > 0)
                    {
                        parent[v] = u;
                        q.Enqueue(v);
                    }
                }
            }
            if (parent[t] == -1) break;
            int bottleneck = int.MaxValue;
            for (int v = t; v != s; v = parent[v])
                bottleneck = Math.Min(bottleneck, cap[parent[v], v]);
            for (int v = t; v != s; v = parent[v])
            {
                cap[parent[v], v] -= bottleneck;
                cap[v, parent[v]] += bottleneck;
            }
            total += bottleneck;
        }
        return total;
    }

    static void Main()
    {
        int n = 4;
        int[,] cap = new int[n, n];
        cap[0, 1] = 10;
        cap[0, 2] = 5;
        cap[1, 2] = 15;
        cap[1, 3] = 4;
        cap[2, 3] = 10;
        Console.WriteLine("Max flow = " + MaxFlow(n, 0, 3, cap));
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"math"
)

func maxflow(n, s, t int, cap [][]int) int {
	total := 0
	for {
		parent := make([]int, n)
		for i := range parent {
			parent[i] = -1
		}
		parent[s] = s
		q := []int{s}
		for len(q) > 0 && parent[t] == -1 {
			u := q[0]
			q = q[1:]
			for v := 0; v < n; v++ {
				if parent[v] == -1 && cap[u][v] > 0 {
					parent[v] = u
					q = append(q, v)
				}
			}
		}
		if parent[t] == -1 {
			break
		}
		bottleneck := math.MaxInt64
		for v := t; v != s; v = parent[v] {
			if cap[parent[v]][v] < bottleneck {
				bottleneck = cap[parent[v]][v]
			}
		}
		for v := t; v != s; v = parent[v] {
			cap[parent[v]][v] -= bottleneck
			cap[v][parent[v]] += bottleneck
		}
		total += bottleneck
	}
	return total
}

func main() {
	n := 4
	cap := make([][]int, n)
	for i := range cap {
		cap[i] = make([]int, n)
	}
	cap[0][1] = 10
	cap[0][2] = 5
	cap[1][2] = 15
	cap[1][3] = 4
	cap[2][3] = 10
	fmt.Println("Max flow =", maxflow(n, 0, 3, cap))
}
```

- `parent[v]` stores the node BFS came from to reach v. A value of -1 means v is not seen yet. `parent[s] = s` marks the source as seen.
- BFS only steps on edges with `cap[u][v] > 0`. So it searches the residual graph and finds the path with the fewest edges.
- BFS stops as soon as `t` gets a parent. If `parent[t]` is still -1, no augmenting path exists and the outer loop ends.
- The first walk from `t` back to `s` follows `parent` and finds the bottleneck, the smallest room on the path.
- The second walk does the push. `cap[parent[v]][v] -= bottleneck` uses forward room and `cap[v][parent[v]] += bottleneck` adds the same backward room.
- In C++ the function gets its own copy of the matrix. The other four languages change the caller's matrix. Pass a copy there if you need the capacities later.

## 11. Time and Space Complexity

Each round is one BFS plus two walks along the path. The number of rounds depends on how the paths are chosen.

| Approach | Time | Space | Why |
|---|---|---|---|
| Ford-Fulkerson with DFS | O(E × F) | O(V + E) | Up to F pushes, each search O(E) |
| Edmonds-Karp, adjacency list | O(V × E²) | O(V + E) | O(V × E) rounds, each BFS O(V + E) |
| Edmonds-Karp, matrix (our code) | O(V³ × E) | O(V²) | O(V × E) rounds, each BFS scans V² cells |
| Dinic | O(V² × E) | O(V + E) | BFS levels plus blocking flows |

F is the max flow value. It can be huge even when the graph is tiny, so plain DFS is risky.

Why only O(V × E) rounds in Edmonds-Karp? BFS always takes a shortest path, and the BFS distance from S to a node never goes down between rounds. Each round fills at least one edge of the path. One edge can be the filled one only about V/2 times before distances pass V.

Our matrix code is simple and fine for a few hundred nodes. For bigger graphs use adjacency lists with Edmonds-Karp, or Dinic.

Space is O(V²) for the matrix plus O(V) for `parent` and the queue.

## 12. Common Mistakes

These are the bugs beginners hit most often with max flow.

- **Forgetting the backward edge.** Without `cap[v][u] += bottleneck` the method can stop at 10 instead of 14, as in section 1. Fix: add the reverse room on every push.
- **Using plain DFS with big capacities.** DFS may push 1 unit at a time and run F rounds. Fix: use BFS (Edmonds-Karp) or Dinic.
- **Pushing the wrong amount.** Pushing the room of the first or last edge can break the capacity rule somewhere in the middle. Fix: push the minimum room over the whole path.
- **Overwriting repeated edges.** If the input lists u → v twice, `cap[u][v] = c` loses one of them. Fix: write `cap[u][v] += c`.
- **Integer overflow.** With capacities near 10⁹ the total can pass the int limit. Fix: use `long long` in C++, `long` in Java and C#, and `int64` in Go.
- **Putting a node limit on its edges.** Capping every edge of a node does not cap the node itself. Fix: split the node into an in copy and an out copy joined by one edge.

## 13. When To Use It

Look for these signals in the problem statement.

- Something moves from a start to an end through links that each have a **limit** (pipes, roads, bandwidth, seats).
- It asks for the **most** that can get through at the same time.
- It asks for the largest set of **pairs** where each item is used at most once. That is matching.
- It asks for the **cheapest set of edges to remove** so that S and T are cut apart. That is min cut.
- It asks how many paths share no edge. Give every edge capacity 1 and the max flow is the answer.

![Decision chart: if stuff moves from a source to a sink with limits and the question asks for the most flow, most pairs or a min cut, model it as max flow.](images/graphs-network-flow/13-when-to-use-4bdb050c.png)

*A quick check for spotting a max flow problem.*

### Classic Problems

- Download Speed, CSES 1694 (plain max flow)
- Police Chase, CSES 1695 (min cut)
- School Dance, CSES 1696 (bipartite matching)
- Distinct Routes, CSES 1711 (edge disjoint paths)
- Maximum Bipartite Matching, the classic job assignment question

## 14. Key Takeaways

- A flow network is a directed graph with a capacity on every edge, a source S and a sink T.
- A valid flow never goes over a capacity and is conserved at every node except S and T.
- The residual graph keeps forward room c − f and backward room f for every edge. Backward room lets a later path undo earlier flow.
- Ford-Fulkerson pushes the bottleneck of augmenting paths until none is left. Edmonds-Karp finds each path with BFS and needs at most O(V × E) rounds.
- Max flow equals min cut. The nodes S can still reach at the end form the S side of a min cut.
- The hard part is modelling. Matching, disjoint paths and node limits all become max flow with the right network.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Maximum Students Taking Exam](https://leetcode.com/problems/maximum-students-taking-exam/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Graphs/maximum-students-taking-exam.md) |
