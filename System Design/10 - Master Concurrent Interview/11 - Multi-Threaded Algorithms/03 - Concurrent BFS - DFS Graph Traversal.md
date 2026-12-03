# Concurrent BFS / DFS Graph Traversal

*Master Concurrent Interview › Multi-Threaded Algorithms*

Source: https://algorithmxlr8.io/concurrency/concurrent-bfs-dfs-graph-traversal

*Graph traversal algorithms like breadth first search and depth first search already explore independent branches that share no direct dependency on each other. This makes them natural candidates for parallelization using the exact atomic visited set technique already proven correct in the web crawler design earlier in this course.*

---

## 1. The Core Duplicate Visit Problem

A node reachable from two different branches of the graph can be picked up by two separate threads at nearly the same moment if each thread checks a shared visited set sees the node missing and only then marks it visited as two separate non atomic steps.

![The same node reachable from two different branches at once causing two separate threads to both check the visited set and see it missing. This results in both threads redundantly processing that exact same node](../images/concurrent-bfs-dfs-graph-traversal/1788730245929-584120811.png)

> 💡 **Definition**
> 
> Graph traversal algorithms like BFS and DFS can be parallelized by exploring independent branches of the graph on separate threads. The core challenge is the exact same atomic visited tracking problem covered in the web crawler design earlier in this course.

---

## 2. The Atomic Fix Using putIfAbsent

A concurrent set's atomic putIfAbsent operation combines the check and the mark into one indivisible step so exactly one thread ever successfully claims a given node. This exactly mirrors the fix applied to the web crawler's duplicate URL problem earlier in this course.

![An atomic putIfAbsent operation on a concurrent visited set guaranteeing exactly one thread ever successfully claims a given node regardless of how many threads discover it simultaneously through different branches](../images/concurrent-bfs-dfs-graph-traversal/1788730560624-548804662.png)

**java**

```java
Set<Node> visited = ConcurrentHashMap.newKeySet();

void explore(Node node) {
    if (!visited.add(node)) return; // atomic, only one caller ever gets true for a given node
    process(node);
    for (Node neighbor : node.neighbors()) {
        pool.submit(() -> explore(neighbor));
    }
}
```

*The exact same atomic visited set pattern from the web crawler design applied directly to graph nodes guaranteeing no two threads ever redundantly process the exact same node*

---

## 3. Parallelizing BFS Level By Level

A parallel breadth first search commonly processes one entire level of the graph at a time submitting every node at the current level as an independent task and using a barrier to ensure every thread finishes the current level before any thread begins the next one.

![Every thread finishing its work on the current BFS level held by a barrier until every other thread has also finished. The next level only begins once that barrier releases them all together](../images/concurrent-bfs-dfs-graph-traversal/1788730561224-648618593.png)

**java**

```java
List<Node> currentLevel = List.of(root);
while (!currentLevel.isEmpty()) {
    List<Node> nextLevel = Collections.synchronizedList(new ArrayList<>());
    CountDownLatch latch = new CountDownLatch(currentLevel.size());
    for (Node node : currentLevel) {
        pool.submit(() -> {
            for (Node neighbor : node.neighbors()) {
                if (visited.add(neighbor)) nextLevel.add(neighbor);
            }
            latch.countDown();
        });
    }
    latch.await(); // barrier, wait for the entire current level to finish
    currentLevel = nextLevel;
}
```

*A CountDownLatch acting as a barrier ensuring every node at the current BFS level finishes processing before the next level begins. This keeps the level by level structure correct under parallelism*

---

## 4. Why Level Synchronization Matters For Correctness

Without that barrier a fast thread could begin processing a deeper level before a slower thread finishes discovering all the neighbors at the current level. This would break any algorithm relying on BFS's guarantee that all nodes at distance k are fully discovered before any node at distance k plus one.

> **Interview Tip**
> 
> Explicitly connecting the barrier's role here back to the CyclicBarrier and CountDownLatch primitives covered in the synchronization primitives section earlier in this course demonstrates you can apply foundational tools to a genuinely new algorithmic scenario.

---

## 5. Parallelizing DFS With Fork Join

Depth first search naturally maps onto the fork join pattern covered earlier in this course. It forks a new task for each child subtree and joins once every forked subtree has finished exploring exactly like the recursive divide and conquer shape covered in that earlier topic.

![The current node being explored forking a separate task for each child subtree and a join step waiting for both subtrees to finish exploring before this node's own exploration is considered complete](../images/concurrent-bfs-dfs-graph-traversal/1788730561857-55892484.png)

---

## 6. Why DFS Parallelization Has Diminishing Returns Deeper In

The available parallelism in a fork join DFS is naturally highest near the root where many independent subtrees exist and naturally shrinks as recursion goes deeper into narrower branches. This is why a size or depth threshold similar to the fork join topic's threshold discussion matters here too.

---

## 7. Common Mistakes Engineers Make On This Problem

- Using a plain check then mark sequence for the visited set instead of an atomic putIfAbsent style operation
- Forgetting the level barrier in a parallel BFS which breaks the algorithm's level by level correctness guarantee
- Forking DFS tasks all the way down to leaf nodes without any depth or size threshold for switching to sequential
- Assuming DFS parallelizes as cleanly as BFS despite its narrower and deeper access pattern near the leaves

---

## 8. Why Interviewers Ask This Specific Problem

This problem checks whether a candidate can transfer the atomic visited set technique from an earlier design problem to a new algorithmic context and whether they understand why BFS specifically needs level synchronization that DFS does not.

---

## 9. How To Explain Your Solution Cleanly In An Interview

1. Describe the atomic visited set as the direct reuse of the web crawler's duplicate detection technique
2. Explain why parallel BFS needs a barrier between levels while parallel DFS does not need the same structure
3. Connect parallel DFS explicitly back to the fork join pattern covered earlier in this course
4. Mention that DFS parallelism naturally shrinks deeper into the recursion unlike BFS's more uniform level structure

---

## 10. Common Misconceptions

- BFS and DFS do not parallelize using the exact same structural technique despite sharing the same visited set fix
- A barrier between BFS levels is not optional overhead since it enforces the algorithm's core correctness guarantee
- DFS forking all the way to leaf nodes is not automatically efficient since it can create excessive forking overhead
- The atomic visited set fix here is not a new technique but a direct reuse of the web crawler design covered earlier

---

## 11. Quick Practice Questions

Try answering each of these before moving on to the next topic in this course.

1. Why does the atomic visited set fix from the web crawler design apply directly here as well
2. Why does parallel BFS need a barrier between levels while parallel DFS does not need the same structure
3. How does parallel DFS map onto the fork join pattern covered earlier in this course
4. Why does DFS parallelism naturally shrink deeper into the recursion compared against BFS

> 💡 **Self Check**
> 
> If you can explain exactly why BFS needs a level barrier while DFS does not you have genuinely internalized this topic.

---

## 12. Key Takeaway

1. The atomic visited set technique from the web crawler design transfers directly to parallel graph traversal
2. Parallel BFS requires a barrier between levels to preserve its core level by level correctness guarantee
3. Parallel DFS maps naturally onto the fork join pattern but sees diminishing parallelism deeper into the recursion
4. The next topic applies everything covered across this entire multi threaded algorithms section together in hands on exercises
