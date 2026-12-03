# Introduction to Deque Applications

*Deque › Deque Applications*

> Where a deque shines: sliding window maximum, BFS, and the monotonic deque pattern.

Source: https://algorithmxlr8.io/dsa-topic/deque-deque-applications

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/deque-deque-applications-fe0b2c39fcee822ef7c4.mp4)

[![Video lesson](images/deque-deque-applications/video-poster.webp)](https://media.algorithmxlr8.io/dsa/deque-deque-applications-fe0b2c39fcee822ef7c4.mp4)

## Introduction

A **deque** (double ended queue, said "deck") is a list where you can add and remove items at both the front and the back in O(1). This doc is about the problems where that power really pays off.

Think of a railway coach with a door at each end. Passengers can get in or out from either door. A plain queue has one way in and one way out. A deque opens both doors at both ends.

Many hard interview problems hide a deque inside the best solution. Sliding Window Maximum is the famous one. Shortest paths on a graph with edge weights of only 0 or 1 is another.

By the end of this doc you will be able to spot these problems and solve them in linear time with a deque.

![A deque in the centre with three uses below it: sliding window maximum, 0 1 BFS shortest paths, and palindrome check with recent history](images/deque-deque-applications/01-overview-dec51e24.png)

*One structure with two open ends powers all three patterns.*

## 1. The Problem It Solves

We use one problem through most of this doc. Given `nums = [1, 3, -1, -3, 5, 3]` and `k = 3`, report the **maximum of every window of size 3**.

A **window** is a block of k neighbouring elements. The first window starts at index 0. Then it slides right one step at a time until it touches the last element.

### The Naive Way

The first idea is to look at each window and scan all k numbers to find the biggest one.

| Window | Indices | Values | Max |
|---|---|---|---|
| 1 | 0 to 2 | 1, 3, −1 | 3 |
| 2 | 1 to 3 | 3, −1, −3 | 3 |
| 3 | 2 to 4 | −1, −3, 5 | 5 |
| 4 | 3 to 5 | −3, 5, 3 | 5 |

The answer is **3, 3, 5, 5**. It is correct, but every window is scanned from scratch.

![Four windows 1, 3, −1 then 3, −1, −3 then −1, −3, 5 then −3, 5, 3 with maximums 3, 3, 5 and 5](images/deque-deque-applications/02-naive-a8d6de45.png)

*The naive way scans 3 numbers for each of the 4 windows.*

### Why the Naive Way Is Slow

An array of n numbers has n − k + 1 windows. Each scan looks at k numbers. That is about n × k work, written **O(n × k)**.

For n = 100,000 and k = 50,000 that is about 2.5 billion comparisons. Most of them repeat work done for the window before.

The running sum trick of a sliding window does not help here. When the maximum leaves the window you cannot subtract it away. You need to know the next biggest value, and that is exactly what a deque can remember.

## 2. The Core Idea

Look at index 4. The value 5 enters the window 2 to 4. The older values −1 and −3 are still inside the window, but both are smaller than 5.

−1 and −3 came earlier, so they will leave the window before 5 does. As long as they stay, 5 stays too and beats them. So they can **never be the maximum again**, and we can throw them away right now.

![Array 1, 3, −1, −3, 5, 3. Indices 0 and 1 already left, indices 2 and 3 are useless now, index 4 with value 5 enters and index 5 is not reached](images/deque-deque-applications/03-core-idea-e725601d.png)

*Once 5 arrives, the older and smaller −1 and −3 can never win again.*

> 💡 **When a bigger value arrives, every older smaller value is useless.** Remove it and never look at it again.

After we throw away the useless values, the ones that remain are in decreasing order from oldest to newest. The oldest one sits at the front and is the biggest. So the maximum of the window is always at the front.

Useless values leave from the newest end. Values that slide out of the window leave from the oldest end. We need O(1) removal at both ends, and that is exactly what a deque gives.

## 3. How the Monotonic Deque Works

A **monotonic deque** is a deque whose values stay sorted in one direction. For the window maximum we keep them **decreasing** from front to back. Equal values may sit side by side.

We store **indices**, not values. `nums[index]` gives the value. The index itself tells us whether the element is still inside the window.

![Deque holding indices 1, 2 and 3 with values 3, −1 and −3. The front value 3 is the maximum](images/deque-deque-applications/04-monotonic-b2469df4.png)

*After index 3 the values fall from front to back, so the front holds the maximum.*

For example, after index 3 the deque holds indices 1, 2, 3. Their values are 3, −1, −3. The window 1 to 3 has maximum 3, which is the value at the front.

### Four Moves for Each Index

- **Drop the expired front.** If the front index is ≤ `i - k`, it is outside the window. Pop it from the front.
- **Drop smaller values from the back.** While the back value is smaller than `nums[i]`, pop it from the back.
- **Push i at the back.** The new index always goes in, because it may become the maximum later.
- **Record the answer.** Once `i ≥ k - 1` the window is full, and `nums[front]` is its maximum.

![Four moves in order. Pop the expired front and pop smaller values from the back. Push i at the back. Record nums of front when the window is full](images/deque-deque-applications/05-four-moves-77371215.png)

*Every index goes through the same four moves in the same order.*

Why is `i - k` the limit? The window that ends at `i` covers indices `i - k + 1` to `i`. So any index ≤ `i - k` is outside it.

> **Note:** Only one index can leave the window per step, so the front check is a simple `if`. The back check must be a `while`, because one big value can remove many smaller ones.

## 4. Step by Step Example

Run the four moves on `nums = [1, 3, -1, -3, 5, 3]` with `k = 3`. We write the deque as a list of indices from front to back.

### Indices 0 and 1

i = 0: the deque is empty, so push 0. The deque is [0]. The window is not full yet.

i = 1: the back value 1 is smaller than 3, so pop index 0. Push 1 and the deque is [1]. There is still no answer, because only 2 elements have been seen.

![Index 0 with value 1 is popped, index 1 with value 3 is in the deque and indices 2 to 5 are not reached. Deque is 1](images/deque-deque-applications/06-dry-i1-68769a14.png)

*After i = 1 the deque is [1] and the window is not full yet.*

### The First Full Window

i = 2: the front index 1 is not ≤ 2 − 3 = −1, so it stays. The back value 3 is not smaller than −1, so nothing is popped. Push 2 and the deque is [1, 2].

Now i = 2 is equal to k − 1 = 2, so the window is full. The front is index 1, so the maximum is **3**.

![Indices 1 and 2 with values 3 and −1 are in the deque. Index 0 was popped earlier. Maximum is 3](images/deque-deque-applications/07-dry-i2-d2158b1c.png)

*Window 0 to 2: the deque is [1, 2] and the maximum is 3.*

### A Smaller Value Joins

i = 3: the front index 1 is not ≤ 0, so it stays. The back value −1 is bigger than −3, so nothing is popped. Push 3 and the deque is [1, 2, 3] with values 3, −1, −3. The maximum is **3**.

![Indices 1, 2 and 3 with values 3, −1 and −3 are in the deque. Maximum is 3](images/deque-deque-applications/08-dry-i3-db37b4d1.png)

*Window 1 to 3: the deque is [1, 2, 3] and the maximum is still 3.*

### Five Clears the Deque

i = 4: the front index 1 is ≤ 4 − 3 = 1, so it has left the window. Pop it from the front. The deque is [2, 3].

Now 5 arrives. The back value −3 is smaller, so pop index 3. The next back value −1 is also smaller, so pop index 2. The deque is empty. Push 4 and the deque is [4], so the maximum is **5**.

![Index 1 expired from the front, indices 2 and 3 popped from the back, index 4 with value 5 pushed. Deque is 4 and maximum is 5](images/deque-deque-applications/09-dry-i4-a25d37fc.png)

*Window 2 to 4: one pop from the front and two from the back leave only 5.*

### The Last Window

i = 5: the front index 4 is not ≤ 2, so it stays. The back value 5 is bigger than 3, so nothing is popped. Push 5 and the deque is [4, 5] with values 5, 3. The maximum is **5**.

![Indices 4 and 5 with values 5 and 3 are in the deque. Maximum is 5 and the full answer is 3, 3, 5, 5](images/deque-deque-applications/10-dry-i5-58b027c9.png)

*Window 3 to 5: the maximum is 5 and the answer is complete.*

| i | nums[i] | Front pop | Back pops | Deque after | Max |
|---|---|---|---|---|---|
| 0 | 1 | none | none | [0] | not full |
| 1 | 3 | none | 0 (1 < 3) | [1] | not full |
| 2 | −1 | none | none | [1, 2] | 3 |
| 3 | −3 | none | none | [1, 2, 3] | 3 |
| 4 | 5 | 1 (1 ≤ 1) | 3 then 2 | [4] | 5 |
| 5 | 3 | none | none | [4, 5] | 5 |

The answer is **3, 3, 5, 5**, the same as the naive way. Every index was pushed once and popped at most once.

## 5. 0 1 BFS

Deques also help on graphs. **BFS** (breadth first search) visits nodes level by level with a queue. A deque works as that queue. New nodes go in at the back and the next node comes out of the front.

Now give each edge a **weight** of either 0 or 1. We want the shortest distance from a source node to every node. Plain BFS fails here because it treats every edge as weight 1.

Dijkstra's algorithm works, but it needs a priority queue and costs O((V + E) log V). Here V is the number of nodes and E is the number of edges. **0 1 BFS** solves the same problem with a deque in O(V + E).

### The Rule

Keep `dist[]`, the best known distance to each node. Pop node `u` from the front. For each edge from u to v with weight w, check whether `dist[u] + w` is smaller than `dist[v]`. If it is, update `dist[v]` and push v.

- Weight 0: push v to the **front**. It has the same distance as u, so it should be handled next.
- Weight 1: push v to the **back**. Its distance is one more, so it can wait.

![Decision: when dist of v gets smaller and the edge weight is 0, push v to the front. Otherwise push v to the back with distance of u plus 1](images/deque-deque-applications/12-zero-one-rule-629a13a3.png)

*Weight 0 goes to the front and weight 1 goes to the back.*

Why does this work? At any moment the deque holds nodes with only two distances, d and d + 1. The d nodes sit in front of the d + 1 nodes. So the front always holds a smallest distance, just as a priority queue would give.

### A Small Example

Take 4 nodes with these undirected edges. Nodes 0 and 1 have weight 0. Nodes 0 and 2 have weight 1. Nodes 1 and 2 have weight 0. Nodes 2 and 3 have weight 1. The source is node 0.

![Graph with nodes 0 to 3. Edge 0 to 1 weight 0, edge 0 to 2 weight 1, edge 1 to 2 weight 0 and edge 2 to 3 weight 1. Node 0 is the source](images/deque-deque-applications/11-zero-one-graph-1470f5ba.png)

*The example graph. Node 0 is the source.*

| Step | Pop | Updates | Deque after | dist |
|---|---|---|---|---|
| start | none | dist[0] = 0 | [0] | 0, ∞, ∞, ∞ |
| 1 | 0 | node 1 gets 0 (front)   node 2 gets 1 (back) | [1, 2] | 0, 0, 1, ∞ |
| 2 | 1 | node 2 gets 0 + 0 = 0 (front) | [2, 2] | 0, 0, 0, ∞ |
| 3 | 2 | node 3 gets 0 + 1 = 1 (back) | [2, 3] | 0, 0, 0, 1 |
| 4 | 2 | nothing smaller | [3] | 0, 0, 0, 1 |
| 5 | 3 | nothing smaller | [] | 0, 0, 0, 1 |

The final distances are **0, 0, 0, 1**. Node 2 first got distance 1 through its direct edge. Then the path 0 to 1 to 2 with weights 0 + 0 lowered it to 0.

> **Note:** After step 2 node 2 is in the deque twice. The old copy is popped in step 4 and changes nothing. This is normal in 0 1 BFS and does not affect the answer.

## 6. Other Everyday Uses

A deque also makes many small tasks simple. Each of them needs the oldest and the newest item at the same time.

### Palindrome Check

A **palindrome** reads the same from both ends, like "level". Put the letters in a deque. Compare the front and the back. If they match, pop both and repeat.

![The word level in cells 0 to 4 with front at l and back at l. The l letters match, then the e letters match, and only v is left so the answer is true](images/deque-deque-applications/13-palindrome-173396bd.png)

*Compare the two ends, pop both and move inward.*

For "level", l matches l and then e matches e. Only v is left, so the word is a palindrome. If any pair differs we stop and return false.

### Recent History With a Limit

A browser keeps only your last 3 pages. Each new page goes in at the back. When the deque is already full, the oldest page is dropped from the front.

![Pages home, shop, cart and pay. Home is dropped from the front, shop and cart are kept and pay is added at the back](images/deque-deque-applications/14-recent-history-8ef50697.png)

*With a limit of 3, the oldest page leaves from the front.*

You visit home, shop and cart. Now the deque is full. Then you open pay. Home is dropped and pay is added. The history is now shop, cart, pay.

### Undo With a Limit

An editor keeps your last 100 actions. Undo pops the newest action from the back. When action 101 arrives, the oldest one is dropped from the front. A stack cannot drop from its bottom, so a deque fits better.

> 💡 Every use here needs **fast access to both the oldest and the newest item**. That is the signal for a deque.

## 7. Code Implementation

The program has three functions. `maxSlidingWindow` returns the maximum of every window of size k with a monotonic deque. `zeroOneBfs` returns the shortest distance from `src` to every node when edge weights are 0 or 1. `isPalindrome` checks a word with a deque, and `main` runs the examples from this doc.

C# has no built in deque. It uses `LinkedList` instead, which adds and removes at both ends in O(1). Go uses a slice for the window and `container/list` for 0 1 BFS. Python uses `collections.deque` and snake_case names.

**cpp**

```cpp
#include <iostream>
#include <deque>
#include <vector>
#include <string>
#include <climits>
using namespace std;

vector<int> maxSlidingWindow(vector<int>& nums, int k) {
    deque<int> dq;
    vector<int> result;
    for (int i = 0; i < (int)nums.size(); i++) {
        if (!dq.empty() && dq.front() <= i - k)
            dq.pop_front();
        while (!dq.empty() && nums[dq.back()] < nums[i])
            dq.pop_back();
        dq.push_back(i);
        if (i >= k - 1)
            result.push_back(nums[dq.front()]);
    }
    return result;
}

vector<int> zeroOneBfs(int n, vector<vector<int>>& edges, int src) {
    vector<vector<pair<int, int>>> adj(n);
    for (auto& e : edges) {
        adj[e[0]].push_back({e[1], e[2]});
        adj[e[1]].push_back({e[0], e[2]});
    }
    vector<int> dist(n, INT_MAX);
    deque<int> dq;
    dist[src] = 0;
    dq.push_back(src);
    while (!dq.empty()) {
        int u = dq.front();
        dq.pop_front();
        for (auto& [v, w] : adj[u]) {
            if (dist[u] + w < dist[v]) {
                dist[v] = dist[u] + w;
                if (w == 0)
                    dq.push_front(v);
                else
                    dq.push_back(v);
            }
        }
    }
    return dist;
}

bool isPalindrome(const string& s) {
    deque<char> dq(s.begin(), s.end());
    while (dq.size() > 1) {
        if (dq.front() != dq.back())
            return false;
        dq.pop_front();
        dq.pop_back();
    }
    return true;
}

int main() {
    vector<int> nums = {1, 3, -1, -3, 5, 3};
    vector<int> maxes = maxSlidingWindow(nums, 3);
    for (size_t i = 0; i < maxes.size(); i++) cout << (i ? " " : "") << maxes[i];
    cout << "\n";
    vector<vector<int>> edges = {{0, 1, 0}, {0, 2, 1}, {1, 2, 0}, {2, 3, 1}};
    vector<int> dist = zeroOneBfs(4, edges, 0);
    for (size_t i = 0; i < dist.size(); i++) cout << (i ? " " : "") << dist[i];
    cout << "\n";
    cout << (isPalindrome("level") ? "true" : "false") << "\n";
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    static int[] maxSlidingWindow(int[] nums, int k) {
        Deque<Integer> dq = new ArrayDeque<>();
        int[] result = new int[nums.length - k + 1];
        int idx = 0;
        for (int i = 0; i < nums.length; i++) {
            if (!dq.isEmpty() && dq.peekFirst() <= i - k)
                dq.pollFirst();
            while (!dq.isEmpty() && nums[dq.peekLast()] < nums[i])
                dq.pollLast();
            dq.offerLast(i);
            if (i >= k - 1)
                result[idx++] = nums[dq.peekFirst()];
        }
        return result;
    }

    static int[] zeroOneBfs(int n, int[][] edges, int src) {
        List<List<int[]>> adj = new ArrayList<>();
        for (int i = 0; i < n; i++) adj.add(new ArrayList<>());
        for (int[] e : edges) {
            adj.get(e[0]).add(new int[]{e[1], e[2]});
            adj.get(e[1]).add(new int[]{e[0], e[2]});
        }
        int[] dist = new int[n];
        Arrays.fill(dist, Integer.MAX_VALUE);
        Deque<Integer> dq = new ArrayDeque<>();
        dist[src] = 0;
        dq.offerLast(src);
        while (!dq.isEmpty()) {
            int u = dq.pollFirst();
            for (int[] edge : adj.get(u)) {
                int v = edge[0], w = edge[1];
                if (dist[u] + w < dist[v]) {
                    dist[v] = dist[u] + w;
                    if (w == 0)
                        dq.offerFirst(v);
                    else
                        dq.offerLast(v);
                }
            }
        }
        return dist;
    }

    static boolean isPalindrome(String s) {
        Deque<Character> dq = new ArrayDeque<>();
        for (char c : s.toCharArray()) dq.offerLast(c);
        while (dq.size() > 1) {
            char first = dq.pollFirst();
            char last = dq.pollLast();
            if (first != last)
                return false;
        }
        return true;
    }

    public static void main(String[] args) {
        int[] nums = {1, 3, -1, -3, 5, 3};
        StringJoiner maxes = new StringJoiner(" ");
        for (int x : maxSlidingWindow(nums, 3)) maxes.add(String.valueOf(x));
        System.out.println(maxes);
        int[][] edges = {{0, 1, 0}, {0, 2, 1}, {1, 2, 0}, {2, 3, 1}};
        StringJoiner dist = new StringJoiner(" ");
        for (int d : zeroOneBfs(4, edges, 0)) dist.add(String.valueOf(d));
        System.out.println(dist);
        System.out.println(isPalindrome("level"));
    }
}

```

**python**

```python
from collections import deque


def max_sliding_window(nums, k):
    dq = deque()
    result = []
    for i in range(len(nums)):
        if dq and dq[0] <= i - k:
            dq.popleft()
        while dq and nums[dq[-1]] < nums[i]:
            dq.pop()
        dq.append(i)
        if i >= k - 1:
            result.append(nums[dq[0]])
    return result


def zero_one_bfs(n, edges, src):
    adj = [[] for _ in range(n)]
    for u, v, w in edges:
        adj[u].append((v, w))
        adj[v].append((u, w))
    dist = [float("inf")] * n
    dq = deque()
    dist[src] = 0
    dq.append(src)
    while dq:
        u = dq.popleft()
        for v, w in adj[u]:
            if dist[u] + w < dist[v]:
                dist[v] = dist[u] + w
                if w == 0:
                    dq.appendleft(v)
                else:
                    dq.append(v)
    return dist


def is_palindrome(s):
    dq = deque(s)
    while len(dq) > 1:
        if dq.popleft() != dq.pop():
            return False
    return True


if __name__ == "__main__":
    nums = [1, 3, -1, -3, 5, 3]
    print(*max_sliding_window(nums, 3))
    edges = [[0, 1, 0], [0, 2, 1], [1, 2, 0], [2, 3, 1]]
    print(*zero_one_bfs(4, edges, 0))
    print("true" if is_palindrome("level") else "false")

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static List<int> MaxSlidingWindow(int[] nums, int k)
    {
        var dq = new LinkedList<int>();
        var result = new List<int>();
        for (int i = 0; i < nums.Length; i++)
        {
            if (dq.Count > 0 && dq.First.Value <= i - k)
                dq.RemoveFirst();
            while (dq.Count > 0 && nums[dq.Last.Value] < nums[i])
                dq.RemoveLast();
            dq.AddLast(i);
            if (i >= k - 1)
                result.Add(nums[dq.First.Value]);
        }
        return result;
    }

    static int[] ZeroOneBfs(int n, int[][] edges, int src)
    {
        var adj = new List<(int, int)>[n];
        for (int i = 0; i < n; i++) adj[i] = new List<(int, int)>();
        foreach (var e in edges)
        {
            adj[e[0]].Add((e[1], e[2]));
            adj[e[1]].Add((e[0], e[2]));
        }
        var dist = new int[n];
        Array.Fill(dist, int.MaxValue);
        var dq = new LinkedList<int>();
        dist[src] = 0;
        dq.AddLast(src);
        while (dq.Count > 0)
        {
            int u = dq.First.Value;
            dq.RemoveFirst();
            foreach (var (v, w) in adj[u])
            {
                if (dist[u] + w < dist[v])
                {
                    dist[v] = dist[u] + w;
                    if (w == 0)
                        dq.AddFirst(v);
                    else
                        dq.AddLast(v);
                }
            }
        }
        return dist;
    }

    static bool IsPalindrome(string s)
    {
        var dq = new LinkedList<char>(s);
        while (dq.Count > 1)
        {
            if (dq.First.Value != dq.Last.Value)
                return false;
            dq.RemoveFirst();
            dq.RemoveLast();
        }
        return true;
    }

    static void Main()
    {
        int[] nums = { 1, 3, -1, -3, 5, 3 };
        Console.WriteLine(string.Join(" ", MaxSlidingWindow(nums, 3)));
        int[][] edges = { new[] { 0, 1, 0 }, new[] { 0, 2, 1 }, new[] { 1, 2, 0 }, new[] { 2, 3, 1 } };
        Console.WriteLine(string.Join(" ", ZeroOneBfs(4, edges, 0)));
        Console.WriteLine(IsPalindrome("level") ? "true" : "false");
    }
}

```

**go**

```go
package main

import (
	"container/list"
	"fmt"
	"math"
	"strings"
)

func maxSlidingWindow(nums []int, k int) []int {
	dq := []int{}
	result := []int{}
	for i := 0; i < len(nums); i++ {
		if len(dq) > 0 && dq[0] <= i-k {
			dq = dq[1:]
		}
		for len(dq) > 0 && nums[dq[len(dq)-1]] < nums[i] {
			dq = dq[:len(dq)-1]
		}
		dq = append(dq, i)
		if i >= k-1 {
			result = append(result, nums[dq[0]])
		}
	}
	return result
}

func zeroOneBfs(n int, edges [][]int, src int) []int {
	adj := make([][][2]int, n)
	for _, e := range edges {
		adj[e[0]] = append(adj[e[0]], [2]int{e[1], e[2]})
		adj[e[1]] = append(adj[e[1]], [2]int{e[0], e[2]})
	}
	dist := make([]int, n)
	for i := range dist {
		dist[i] = math.MaxInt32
	}
	dist[src] = 0
	dq := list.New()
	dq.PushBack(src)
	for dq.Len() > 0 {
		u := dq.Remove(dq.Front()).(int)
		for _, edge := range adj[u] {
			v, w := edge[0], edge[1]
			if dist[u]+w < dist[v] {
				dist[v] = dist[u] + w
				if w == 0 {
					dq.PushFront(v)
				} else {
					dq.PushBack(v)
				}
			}
		}
	}
	return dist
}

func isPalindrome(s string) bool {
	dq := []byte(s)
	for len(dq) > 1 {
		if dq[0] != dq[len(dq)-1] {
			return false
		}
		dq = dq[1 : len(dq)-1]
	}
	return true
}

func main() {
	nums := []int{1, 3, -1, -3, 5, 3}
	fmt.Println(strings.Trim(fmt.Sprint(maxSlidingWindow(nums, 3)), "[]"))
	edges := [][]int{{0, 1, 0}, {0, 2, 1}, {1, 2, 0}, {2, 3, 1}}
	fmt.Println(strings.Trim(fmt.Sprint(zeroOneBfs(4, edges, 0)), "[]"))
	fmt.Println(isPalindrome("level"))
}

```

- `dq.front() <= i - k` checks whether the front index has left the window. Only one index can leave per step, so an `if` is enough.
- The `while` loop pops every back index whose value is smaller than `nums[i]`. This keeps the values decreasing from front to back.
- `i >= k - 1` becomes true when the first window is full. From then on the front gives the maximum of each window.
- In `zeroOneBfs` each edge is added in both directions because the graph is undirected. `dist` starts as a very large number that means not reached yet.
- A weight 0 edge pushes to the front and a weight 1 edge pushes to the back. This keeps the smallest distance at the front.
- Java copies both characters into `char` variables before comparing them. Using `!=` on two `Character` objects checks whether they are the same object, not the same letter.
- `main` prints 3 3 5 5, then 0 0 0 1, then true. These match the dry runs. `maxSlidingWindow` assumes 1 ≤ k ≤ n.

## 8. Time and Space Complexity

Each index enters the deque once and leaves it at most once. So all the pops together cost at most n steps, however they are spread out.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive window max | O(n × k) | O(1) | n − k + 1 windows, k looks each |
| Monotonic deque | O(n) | O(k) | Each index pushed once and popped at most once |
| Dijkstra with a heap | O((V + E) log V) | O(V + E) | Each heap operation costs log V |
| 0 1 BFS | O(V + E) | O(V + E) | Each node is pushed at most twice |
| Palindrome check | O(n) | O(n) | Each letter is popped once |

The window code has a `while` inside a `for`, which looks like O(n²). It is not. There are only n pushes in total. So there can be at most n pops in total, and the work is O(n + n) = O(n).

The deque never holds more than k indices, because an index is dropped from the front once it leaves the window. So the extra space is O(k), plus the output list of n − k + 1 values.

In 0 1 BFS the deque only holds distances d and d + 1. A node first gets one of these two, and it can later drop from d + 1 to d at most once. So each node is pushed at most twice and each edge is checked a constant number of times.

## 9. Common Mistakes

These are the bugs beginners hit most often with deque problems.

- **Storing values instead of indices.** With only values you cannot tell when the front has left the window. Fix: store indices and read values with `nums[index]`.
- **Popping from the wrong end.** Expired indices leave from the front. Smaller values leave from the back. Fix: front pops are for the window and back pops are for the order.
- **Recording the answer too early.** Writing an answer at i = 0 or i = 1 gives windows that are not full. Fix: record only when `i ≥ k - 1`.
- **A wrong expiry check.** Using `front < i - k` keeps one index too many. Fix: the front is outside when `front ≤ i - k`. At i = 4 with k = 3 index 1 must go.
- **Using if instead of while at the back.** At i = 4 the value 5 had to remove two values. Fix: keep popping in a `while` loop.
- **Pushing every 0 1 BFS node to the back.** Then nodes are no longer handled in order of distance and the run can get much slower. Fix: weight 0 goes to the front and weight 1 goes to the back.

## 10. When To Use It

Look for these signals in the problem statement.

- It asks for the **maximum or minimum of every window** of size k, or of a window that grows and shrinks.
- New items keep arriving at one end and old items keep leaving from the other. Sometimes the newest items must also be removed.
- A graph has edge weights of only **0 and 1** and asks for shortest paths.
- A DP formula takes the best value from the last k states. A monotonic deque gives that best value in O(1).
- You compare or process items from both ends of a sequence.

![Decision tree. Without both ends a stack or queue is enough. A moving window max or min needs a monotonic deque. Edge weights of only 0 or 1 need 0 1 BFS. Anything else uses a plain deque](images/deque-deque-applications/15-when-to-use-5713a5dd.png)

*First ask if both ends matter. Then pick the deque pattern.*

### Classic Problems

- Sliding Window Maximum, LeetCode 239 (monotonic deque, the example above)
- Shortest Subarray with Sum at Least K, LeetCode 862 (monotonic deque on prefix sums)
- Constrained Subsequence Sum, LeetCode 1425 (DP with a monotonic deque)
- Minimum Cost to Make at Least One Valid Path in a Grid, LeetCode 1368 (0 1 BFS)
- Longest Continuous Subarray With Absolute Diff Less Than or Equal to Limit, LeetCode 1438 (two monotonic deques)

## 11. Key Takeaways

- A deque adds and removes at both ends in O(1). Use it when a problem needs the oldest and the newest item at the same time.
- In a window maximum, a newer bigger value makes every older smaller value useless. Pop those from the back.
- A monotonic deque stores indices whose values decrease from front to back. The front is always the maximum of the current window.
- Pop the front when its index is ≤ i − k. Record an answer once i ≥ k − 1.
- Each index is pushed once and popped at most once, so the window maximum runs in O(n) instead of O(n × k).
- 0 1 BFS pushes weight 0 edges to the front and weight 1 edges to the back. It finds shortest paths in O(V + E) without a priority queue.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Sliding Window Maximum](https://leetcode.com/problems/sliding-window-maximum/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Arrays/sliding-window-maximum.md) |
| 2 | [Shortest Subarray with Sum at Least K](https://leetcode.com/problems/shortest-subarray-with-sum-at-least-k/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Deque/shortest-subarray-with-sum-at-least-k.md) |
| 3 | [Constrained Subsequence Sum](https://leetcode.com/problems/constrained-subsequence-sum/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Queues/constrained-subsequence-sum.md) |
| 4 | [Jump Game VI](https://leetcode.com/problems/jump-game-vi/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Queues/jump-game-vi.md) |
