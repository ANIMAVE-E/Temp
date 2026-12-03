# Bus Routes

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: graph, bfs · Category: Graphs

> Brute force to optimized: plain BFS over stop transitions (incorrect) versus BFS over buses, riding entire routes at once.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/bus-routes  
Code editor: https://algorithmxlr8.io/solve-dsa/bus-routes

## 1. Problem Statement

**Problem Summary:** Given a list of bus routes (each route is a list of stops that a bus cycles through repeatedly), a source stop, and a target stop, return the minimum number of BUSES needed to travel from source to target, or -1 if impossible.

![](../images/bus-routes/1785436217266-970757831.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | routes, source, target |
| Output | Fewest buses needed, or -1 |
| Key Insight | BFS should treat a BUS RIDE (reaching every stop on that bus's route at once) as one "step", not an individual stop |
| Constraints | Up to 500 routes |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Minimum number of a coarse-grained UNIT (buses), not individual small steps (stops)" | BFS where the natural "step" unit is boarding an entire bus (reaching all its stops simultaneously), not moving between adjacent stops one at a time |

---

## 3. Understand the Problem

The key realization is that boarding a SINGLE bus grants access to EVERY stop on that bus's entire route in one "step" (one bus ride), regardless of how many stops that involves. So BFS should operate over BUSES as the unit of movement: from the current set of reachable stops, find every UNVISITED bus passing through any of them, "ride" each such bus (marking every stop on its route as newly reachable), and this constitutes one level of BFS, corresponding to one additional bus ridden.

> **Analogy: Counting Transfers on a Transit System, Not Individual Stops Passed**
> 
> Picture counting the fewest transit LINES you need to ride to get from one station to another, where boarding any single line gives you access to every station on that line's entire route in one "hop" (one boarding). This is fundamentally different from counting individual stations passed, since one bus ride can span many stations at once.

![](../images/bus-routes/1785436219219-998579509.png)

*Map each stop to every bus passing through it; boarding a bus reaches ALL its stops in ONE step*

---

## 4. Understand with Examples

### Example: routes=[[1,2,7],[3,6,7]], source=1, target=6

Result: 2 (board bus 0 from stop 1 reaching stop 7, then bus 1 from stop 7 reaching stop 6).

### Example: routes=[[7,12],[4,5,15],[6],[15,19],[9,12,13]], source=15, target=12

Result: -1 (no combination of buses connects stop 15 to stop 12).

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: If source equals target, 0 buses are needed.  
>   
> Observation 2: Precompute a map from every stop to the list of bus indices passing through it, since this is needed repeatedly during the search.  
>   
> Observation 3: Run BFS where each LEVEL represents riding one additional bus: starting from the source stop, find every bus (not yet ridden) passing through any currently reachable stop, and "ride" each one, marking EVERY stop on its route as newly reachable (all in the SAME level, since boarding one bus reaches all its stops in a single step).  
>   
> Observation 4: If the target stop is ever found among a newly reached bus's stops, the CURRENT level (number of buses ridden so far, including this one) is the answer; if the search exhausts all buses without ever reaching the target, return -1.

This leads to BFS over buses (not individual stops), where riding one bus reaches all of its stops simultaneously in a single level.

---

## 6. Brute Force Solution

Conceptually, run a BFS treating each individual adjacent stop transition as one step, without recognizing that an entire bus route should count as just one step.

**python**

```python
# Conceptually: build a graph where two stops are connected directly if
# they are on the SAME route, then run a plain BFS over stops, counting
# each individual stop-to-stop move as one step. This drastically
# OVERCOUNTS the actual number of buses needed, since traveling between
// many stops on the SAME bus route should only cost ONE bus ride, not
// one step per stop transition.
```

**java**

```java
// Conceptually: run BFS treating each individual stop-to-stop move (if
// they share a route) as one step. This overcounts buses needed, since
// all stops on the same route should be reached in a single bus ride,
// not counted as multiple separate steps.
```

### Why the code is written this way

- Connecting stops on the same route and running plain BFS seems like a natural graph modeling of the problem.
- This fundamentally miscounts the answer, since it treats each stop transition as a separate step, when riding a whole bus route (reaching all its stops) should count as exactly ONE step (one bus).

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(total stops squared) potentially, and produces an INCORRECT answer besides.  
> **Space:** O(total stops) for the stop graph.

**Limitation:** BFS must operate over BUSES as the unit of movement, not individual stops, to correctly count the minimum number of bus rides.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> If source equals target, return 0 immediately. Build a map from every stop to the list of bus indices passing through it. Run BFS: seed the queue with the source stop, track visited buses and visited stops. At each level (representing one additional bus ridden), for every stop in the current queue, find every UNVISITED bus passing through it; for each such bus, mark it visited, and for every stop on that bus's ENTIRE route, if it is the target, return the current bus count; otherwise, if unvisited, mark it visited and add it to the next level's queue. Increment the bus count after each level. If the queue empties without finding the target, return -1.

Use BFS over buses: each level represents riding one additional bus, reaching all its stops simultaneously.

---

## 9. Optimized Solution

### Dry run for routes=[[1,2,7],[3,6,7]], source=1, target=6

| BFS level (buses ridden) | Action |
|---|---|
| 1 | from stop 1, ride bus 0, reaching stops 1,2,7 |
| 2 | from stop 7, ride bus 1, reaching stops 3,6,7; stop 6 is the TARGET, return 2 |

**python**

```python
from collections import deque

def num_buses_to_destination(routes, source, target):
    if source == target:
        return 0
    stop_to_buses = {}
    for bus_idx, route in enumerate(routes):
        for stop in route:
            stop_to_buses.setdefault(stop, []).append(bus_idx)
    visited_buses = set()
    visited_stops = {source}
    queue = deque([source])
    buses = 0
    while queue:
        buses += 1                                              # one MORE bus ride
        for _ in range(len(queue)):
            stop = queue.popleft()
            for bus_idx in stop_to_buses.get(stop, []):
                if bus_idx in visited_buses:
                    continue
                visited_buses.add(bus_idx)
                for next_stop in routes[bus_idx]:                    # reach ALL stops on this bus's route
                    if next_stop == target:
                        return buses
                    if next_stop not in visited_stops:
                        visited_stops.add(next_stop)
                        queue.append(next_stop)
    return -1
```

**java**

```java
import java.util.*;

public class Main {
    static int numBusesToDestination(int[][] routes, int source, int target) {
        if (source == target) return 0;
        Map<Integer, List<Integer>> stopToBuses = new HashMap<>();
        for (int busIdx = 0; busIdx < routes.length; busIdx++) {
            for (int stop : routes[busIdx]) {
                stopToBuses.computeIfAbsent(stop, k -> new ArrayList<>()).add(busIdx);
            }
        }
        Set<Integer> visitedBuses = new HashSet<>();
        Set<Integer> visitedStops = new HashSet<>();
        visitedStops.add(source);
        Queue<Integer> queue = new LinkedList<>();
        queue.add(source);
        int buses = 0;
        while (!queue.isEmpty()) {
            buses++;                                                    // one MORE bus ride
            int size = queue.size();
            for (int i = 0; i < size; i++) {
                int stop = queue.poll();
                for (int busIdx : stopToBuses.getOrDefault(stop, new ArrayList<>())) {
                    if (visitedBuses.contains(busIdx)) continue;
                    visitedBuses.add(busIdx);
                    for (int nextStop : routes[busIdx]) {                    // reach ALL stops on this bus's route
                        if (nextStop == target) return buses;
                        if (!visitedStops.contains(nextStop)) {
                            visitedStops.add(nextStop);
                            queue.add(nextStop);
                        }
                    }
                }
            }
        }
        return -1;
    }
}
```

**cpp**

```cpp
int numBusesToDestination(vector<vector<int>>& routes, int source, int target) {
    if (source == target) return 0;
    unordered_map<int, vector<int>> stopToBuses;
    for (int busIdx = 0; busIdx < (int)routes.size(); busIdx++) {
        for (int stop : routes[busIdx]) stopToBuses[stop].push_back(busIdx);
    }
    unordered_set<int> visitedBuses, visitedStops;
    visitedStops.insert(source);
    queue<int> q;
    q.push(source);
    int buses = 0;
    while (!q.empty()) {
        buses++;                                                          // one MORE bus ride
        int size = q.size();
        for (int i = 0; i < size; i++) {
            int stop = q.front(); q.pop();
            for (int busIdx : stopToBuses[stop]) {
                if (visitedBuses.count(busIdx)) continue;
                visitedBuses.insert(busIdx);
                for (int nextStop : routes[busIdx]) {                           // reach ALL stops on this bus's route
                    if (nextStop == target) return buses;
                    if (!visitedStops.count(nextStop)) {
                        visitedStops.insert(nextStop);
                        q.push(nextStop);
                    }
                }
            }
        }
    }
    return -1;
}
```

### Why This Works

Since boarding any bus grants immediate access to EVERY stop on its route in a single "ride", treating each BFS level as "one more bus ridden" (rather than "one more stop reached") correctly matches the true cost structure of the problem; marking buses (not just stops) as visited prevents wastefully re-riding the same bus, and BFS's natural level-by-level guarantee ensures the target is found at the true minimum number of buses needed.

> **Time and Space Complexity**
> 
> **Time:** O(total stops across all routes), each stop and bus processed a bounded number of times.  
> **Space:** O(total stops) for the stop-to-buses map and visited sets.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Plain BFS over individual stop transitions | O(total stops squared), and INCORRECT | O(total stops) | Miscounts the answer, not a valid solution. |
| BFS over buses, riding entire routes at once | O(total stops) | O(total stops) | The expected, correct and efficient solution. |

---

## 11. Key Takeaways

Bus Routes teaches a subtle but crucial BFS lesson: correctly identifying the true "unit of movement" (a bus ride, not a stop) is essential, since counting the wrong unit produces a genuinely incorrect answer, not just a slower one.

### Common Mistakes

- Modeling the graph as stop-to-stop connections and running plain BFS, which fundamentally miscounts the number of buses (a genuine correctness bug, not just inefficiency).
- Forgetting to mark BUSES visited (only marking stops), potentially re-riding the same bus repeatedly and never terminating correctly.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| source equals target | Returns 0 immediately, no bus needed. |
| No sequence of buses connects source to target | Returns -1. |

### Interview Tips

Explicitly stating "the BFS level represents one bus ridden, not one stop reached" heads off the single most common and serious bug in this problem.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"minimum transfers on a transit system, boarding a line grants access to its ENTIRE route at once"**, think: BFS where each level represents boarding one additional line, not moving one stop.

### Interview Follow-up Questions

- How would you also reconstruct the actual sequence of buses to board, not just the count?

### Pattern Connections

- Word Ladder, another BFS problem where the "unit of movement" (a full letter substitution generating many candidates) must be correctly identified.

> **Complexity Summary**
> 
> Plain BFS over stop transitions is not just slower, it is INCORRECT; BFS over buses costs O(total stops), the standard correct and efficient solution.

---

## 12. Final Summary

- **Pattern:** BFS where the unit of movement is a coarse-grained "bus ride", not an individual stop.
- **Core Idea:** boarding a bus reaches every stop on its route simultaneously, in one BFS level.
- **Time:** plain stop-based BFS is both slower and incorrect; the bus-based BFS costs O(total stops).
- **Space:** O(total stops) for the bus-based approach.
- **Most Important Observation:** counting buses (not stops) is a correctness requirement, not merely an efficiency choice.
- **Interview Difficulty:** a hard, subtly tricky BFS problem.
- **One line memory trick:** BFS over buses; riding one reaches its whole route at once.

---

# Practice in the code editor

## Problem

You are given an array routes representing bus routes where routes[i] is a bus route that the ith bus repeats forever.

- For example, if routes[0] = [1, 5, 7], this means that the 0th bus travels in the sequence 1 -> 5 -> 7 -> 1 -> 5 -> 7 -> 1 -> ... forever.

You will start at the bus stop source (You are not on any bus initially), and you want to go to the bus stop target. You can travel between bus stops by buses only.

Return the least number of buses you must take to travel from source to target. Return -1 if it is not possible.

You can change from one bus to another at any stop that both routes share. Taking the same bus for many stops still counts as one bus. If source equals target, no bus is needed and the answer is 0.

Input format: the first line contains n, the number of routes. Each of the next n lines describes one route as k s1 s2 ... sk: the number of stops k followed by the stops of that route. The last line contains two integers, source and target.

Output format: print a single integer, the least number of buses, or -1 if target cannot be reached.

## Examples

**Example 1**

```
Input:  routes = [[1,2,7],[3,6,7]], source = 1, target = 6
Output: 2
```

The best strategy is take the first bus to the bus stop 7, then take the second bus to the bus stop 6.
**Example 2**

```
Input:  routes = [[7,12],[4,5,15],[6],[15,19],[9,12,13]], source = 15, target = 12
Output: -1
```

From stop 15 you can ride bus 1 (stops 4, 5, 15) or bus 3 (stops 15, 19). None of the stops 4, 5, 15 and 19 is on any other route, so stop 12, which only buses 0 and 4 serve, can never be reached.

## Constraints

- `1 <= routes.length <= 500`
- `1 <= routes[i].length <= 10^5`
- `All the values of routes[i] are unique`
- `sum(routes[i].length) <= 10^5`
- `0 <= routes[i][j] < 10^6`
- `0 <= source, target < 10^6`

## Hints

<details><summary>Hint 1</summary>

Map each stop to every bus passing through it.

</details>

<details><summary>Hint 2</summary>

BFS over BUSES, not individual stops: riding one bus reaches all its stops at once.

</details>

<details><summary>Hint 3</summary>

Mark both visited stops AND visited buses to avoid re-riding the same bus.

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
2
3 1 2 7
3 3 6 7
1 6
```

Expected output:

```
2
```

