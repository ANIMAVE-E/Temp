# Open the Lock

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: queues · Category: Queues

> Brute force to optimized: a list-based level-by-level BFS versus the standard true-queue BFS pattern, checking the target immediately upon discovery.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/open-the-lock  
Code editor: https://algorithmxlr8.io/solve-dsa/open-the-lock

## 1. Problem Statement

A lock has 4 circular wheels, each with digits 0-9 (wrapping: 9 turns to 0, 0 turns to 9). Each move turns ONE wheel by ONE slot. The lock starts at "0000". Given a list of deadends (if the lock ever displays one of these, it becomes permanently stuck), return the MINIMUM number of moves to reach target, or -1 if impossible.

![](../images/open-the-lock/1785056616146-878849132.png)

*Each 4-digit state is a node in an implicit graph; a BFS explores states level by level, guaranteeing the first time target is reached uses the minimum number of moves*

| Aspect | Detail |
|---|---|
| Input | An array of deadend states, and a target state |
| Output | The minimum number of moves to reach target from "0000", avoiding deadends, or -1 if impossible |
| Goal | Find the shortest path in an implicit graph where each 4-digit combination is a node |
| Constraints | 1 <= deadends.length <= 500; deadends[i].length == 4; target.length == 4; target is not in deadends; target != "0000" |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "MINIMUM number of moves/turns" to reach a target state | Breadth-first search (BFS), which explores states in order of increasing distance, guaranteeing the FIRST time a target is reached uses the fewest moves |
| Each state has a FIXED, small set of possible next states (8 neighbors per state) | The graph is entirely IMPLICIT: states and edges (neighbors) are generated on the fly, rather than being given explicitly |

---

## 3. Understand the Problem

Every possible 4-digit combination ("0000" through "9999") can be thought of as a NODE in a graph, with an EDGE between two states if they differ by exactly one wheel turned one position (accounting for wrap-around); finding the minimum number of moves is exactly finding the SHORTEST PATH from "0000" to target in this implicit graph, avoiding deadend nodes entirely.

> **Analogy: The Shortest Sequence of Single Dial-Turns on a Combination Lock**
> 
> Imagine a physical combination lock with 4 dials, and wanting the fewest possible single-dial-turns to go from the starting combination to a target combination, while never landing on any of several "trap" combinations along the way (which would jam the lock). Since every single turn is an equally-weighted, equally-costed step, exploring outward from the start ONE TURN AT A TIME, level by level, guarantees the target (once first reached) was reached using the fewest possible turns.

![](../images/open-the-lock/1785056617827-915462675.png)

*Each state has exactly 8 neighbors (each of 4 wheels turned +1 or -1); BFS explores these level by level, so the level at which target is found is the minimum number of turns*

---

## 4. Understand with Examples

### Example: deadends = ["8888"], target = "0009"

| Step | Result | Why |
|---|---|---|
| From "0000", turn the last wheel from 0 to 9 (a single -1 turn, wrapping around) | "0009" reached in 1 move | Directly adjacent to the start, and not a deadend |
| Answer | 1 | The minimum possible number of moves |

### Example: deadends = many combinations surrounding "8888", target = "8888"

| Step | Result | Why |
|---|---|---|
| Every single-move neighbor of "8888" is itself a deadend | Impossible to reach "8888" without first passing through (or landing on) a deadend | BFS explores every reachable state and never finds a valid path |
| Answer | -1 | No sequence of moves can reach the target |

---

## 5. How Should We Think?

Before exploring randomly or using depth-first search (which does not guarantee finding the SHORTEST path first), notice that breadth-first search, exploring states in order of increasing distance from the start, guarantees the first time the target is reached, it is via the minimum number of moves.

> 💡 **Building the Intuition**
> 
> Observation 1: Since every single move costs EXACTLY one turn (no move is "cheaper" than another), the problem is precisely an UNWEIGHTED shortest-path problem, for which BFS is the standard, provably-correct technique.  
>   
> Observation 2: Each state (a 4-digit string) has EXACTLY 8 possible next states: each of the 4 wheels, turned either +1 or -1 (with wrap-around at 9/0).  
>   
> Observation 3: BFS explores states in "waves" (levels): all states reachable in 1 move, then all states reachable in 2 moves, and so on; the FIRST wave in which the target appears directly gives the minimum number of moves.  
>   
> Observation 4: A visited set prevents revisiting the SAME state multiple times (which would be wasteful and could even cause infinite loops), and deadend states are simply treated as ALREADY visited from the very start (never explored at all).  
>   
> Observation 5: The graph itself is never explicitly built; each state's neighbors are generated ON THE FLY as needed, which is both simpler and more memory-efficient than precomputing the entire graph.

This is a standard BFS on an implicit graph, where each 4-digit combination is a node, and single-wheel-turns are the edges; BFS guarantees the shortest path (minimum number of moves) is found.

---

## 6. Brute Force Solution

Perform BFS level by level, but using a plain LIST as the frontier (rebuilt fresh each level) rather than a true queue; still correct, but less idiomatic and slightly less efficient than a proper queue-based implementation.

### Step by step algorithm

- Maintain a "frontier" list of states reachable in the current number of moves, starting with just "0000".
- At each level, check if target is in the current frontier (return the current step count if so); otherwise, build the NEXT frontier from all unvisited, non-deadend neighbors of the current frontier's states.

**python**

```python
def open_lock(deadends, target):
    dead = set(deadends)
    if '0000' in dead:
        return -1

    def neighbors(state):
        result = []
        for i in range(4):
            digit = int(state[i])
            for delta in (1, -1):
                new_digit = (digit + delta) % 10                          # wrap around: 9+1=0, 0-1=9
                result.append(state[:i] + str(new_digit) + state[i + 1:])
        return result

    # a naive (but still correct) BFS, exploring level by level, using a LIST as the frontier
    visited = {'0000'}
    frontier = ['0000']
    steps = 0
    while frontier:
        if target in frontier:
            return steps
        next_frontier = []
        for state in frontier:
            for nxt in neighbors(state):
                if nxt not in dead and nxt not in visited:
                    visited.add(nxt)
                    next_frontier.append(nxt)
        frontier = next_frontier                                           # rebuilding a new list every level: works, but not using a true queue
        steps += 1
    return -1


if __name__ == "__main__":
    print(open_lock(["8888"], "0009"))
```

**java**

```java
import java.util.*;

public class Main {
    int openLock(String[] deadends, String target) {
        Set<String> dead = new HashSet<>(Arrays.asList(deadends));
        if (dead.contains("0000")) return -1;

        Set<String> visited = new HashSet<>();
        visited.add("0000");
        List<String> frontier = new ArrayList<>();                                  // a naive (but still correct) BFS using a LIST as the frontier
        frontier.add("0000");
        int steps = 0;
        while (!frontier.isEmpty()) {
            if (frontier.contains(target)) return steps;
            List<String> nextFrontier = new ArrayList<>();
            for (String state : frontier) {
                for (String next : neighbors(state)) {
                    if (!dead.contains(next) && !visited.contains(next)) {
                        visited.add(next);
                        nextFrontier.add(next);
                    }
                }
            }
            frontier = nextFrontier;                                                  // rebuilding a new list every level: works, but not using a true queue
            steps++;
        }
        return -1;
    }

    List<String> neighbors(String state) {
        List<String> result = new ArrayList<>();
        for (int i = 0; i < 4; i++) {
            int digit = state.charAt(i) - '0';
            for (int delta : new int[]{1, -1}) {
                int newDigit = ((digit + delta) % 10 + 10) % 10;                            // wrap around: 9+1=0, 0-1=9
                result.add(state.substring(0, i) + newDigit + state.substring(i + 1));
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        String[] deadends = {"8888"};
        System.out.println(solution.openLock(deadends, "0009"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> neighbors(const string& state) {
    vector<string> result;
    for (int i = 0; i < 4; i++) {
        int digit = state[i] - '0';
        for (int delta : {1, -1}) {
            int newDigit = ((digit + delta) % 10 + 10) % 10;                                // wrap around: 9+1=0, 0-1=9
            string next = state;
            next[i] = '0' + newDigit;
            result.push_back(next);
        }
    }
    return result;
}

int openLock(vector<string>& deadends, string target) {
    unordered_set<string> dead(deadends.begin(), deadends.end());
    if (dead.count("0000")) return -1;

    unordered_set<string> visited = {"0000"};
    vector<string> frontier = {"0000"};                                                        // a naive (but still correct) BFS using a LIST as the frontier
    int steps = 0;
    while (!frontier.empty()) {
        if (find(frontier.begin(), frontier.end(), target) != frontier.end()) return steps;
        vector<string> nextFrontier;
        for (const string& state : frontier) {
            for (const string& next : neighbors(state)) {
                if (!dead.count(next) && !visited.count(next)) {
                    visited.insert(next);
                    nextFrontier.push_back(next);
                }
            }
        }
        frontier = nextFrontier;                                                                  // rebuilding a new list every level: works, but not using a true queue
        steps++;
    }
    return -1;
}

int main() {
    vector<string> deadends = {"8888"};
    cout << openLock(deadends, "0009") << endl;
    return 0;
}
```

### Why the code is written this way

- Processing states level by level (rebuilding a fresh "next frontier" list) directly implements the core BFS idea of exploring by increasing distance.
- Checking "is target in the current frontier" (an O(n) list scan) works, but is less efficient than the standard queue-based BFS pattern, which checks each state as it is dequeued.

---

## 7. Analyze the Brute Force

Correctly finds the minimum number of moves, since it explores states in the correct level-by-level order.

> **Time and Space Complexity**
> 
> **Time:** O(10^4) states, each with 8 neighbors, so O(10^4 * 8) overall; the "is target in frontier" list scan adds some inefficiency but does not change the overall complexity class.  
> **Space:** O(10^4), for the visited set and frontier lists.

**Limitation:** using a plain list as the frontier (with an O(n) "contains" check) is less idiomatic and slightly less efficient than a true queue-based BFS, which checks the target condition as each state is individually dequeued.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force uses a plain list for the frontier. Instead, use a TRUE queue (with O(1) enqueue/dequeue), processing one full BFS level at a time (tracked by the queue's size at the start of each level). Check whether a newly-discovered neighbor IS the target immediately upon generating it, returning the current step count right away, rather than scanning the whole frontier afterward.

Handle the "0000" is a deadend" and "target is 0000" edge cases directly. Otherwise, initialize a queue with "0000" and a visited set. While the queue is non-empty: record the current queue size (this level's node count), increment steps, then process exactly that many nodes: for each, generate its 8 neighbors, skipping deadends and already-visited states; if a neighbor equals target, return steps immediately; otherwise, mark it visited and enqueue it.

---

## 9. Optimized Solution

Use a true queue-based BFS, processing one level at a time, checking for the target as each neighbor is generated.

### Dry run for deadends = ["8888"], target = "0009"

| Level (steps) | Queue at start | Action |
|---|---|---|
| 1 | ["0000"] | Generate 8 neighbors of "0000": "1000","9000","0100","0900","0010","0090","0001","0009". "0009" matches target: return 1 immediately |

> **Final answer**
> 
> 1, matching the expected result: the target is found on the very first level explored.

**python**

```python
from collections import deque

def open_lock(deadends, target):
    dead = set(deadends)
    if '0000' in dead:
        return -1
    if target == '0000':
        return 0

    def neighbors(state):
        for i in range(4):
            digit = int(state[i])
            for delta in (1, -1):
                new_digit = (digit + delta) % 10
                yield state[:i] + str(new_digit) + state[i + 1:]

    visited = {'0000'}
    queue = deque([('0000', 0)])                                           # (state, number of turns to reach it)
    while queue:
        state, steps = queue.popleft()
        for nxt in neighbors(state):
            if nxt in dead or nxt in visited:
                continue
            if nxt == target:
                return steps + 1
            visited.add(nxt)
            queue.append((nxt, steps + 1))
    return -1


if __name__ == "__main__":
    print(open_lock(["8888"], "0009"))
```

**java**

```java
import java.util.*;

public class Main {
    int openLock(String[] deadends, String target) {
        Set<String> dead = new HashSet<>(Arrays.asList(deadends));
        if (dead.contains("0000")) return -1;
        if (target.equals("0000")) return 0;

        Set<String> visited = new HashSet<>();
        visited.add("0000");
        Queue<String> queue = new ArrayDeque<>();                                       // a TRUE queue: O(1) enqueue/dequeue
        queue.offer("0000");
        int steps = 0;
        while (!queue.isEmpty()) {
            int size = queue.size();                                                       // process one full BFS LEVEL at a time
            steps++;
            for (int i = 0; i < size; i++) {
                String state = queue.poll();
                for (String next : neighbors(state)) {
                    if (dead.contains(next) || visited.contains(next)) continue;
                    if (next.equals(target)) return steps;
                    visited.add(next);
                    queue.offer(next);
                }
            }
        }
        return -1;
    }

    List<String> neighbors(String state) {
        List<String> result = new ArrayList<>();
        for (int i = 0; i < 4; i++) {
            int digit = state.charAt(i) - '0';
            for (int delta : new int[]{1, -1}) {
                int newDigit = ((digit + delta) % 10 + 10) % 10;
                result.add(state.substring(0, i) + newDigit + state.substring(i + 1));
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        String[] deadends = {"8888"};
        System.out.println(solution.openLock(deadends, "0009"));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> neighbors(const string& state) {
    vector<string> result;
    for (int i = 0; i < 4; i++) {
        int digit = state[i] - '0';
        for (int delta : {1, -1}) {
            int newDigit = ((digit + delta) % 10 + 10) % 10;
            string next = state;
            next[i] = '0' + newDigit;
            result.push_back(next);
        }
    }
    return result;
}

int openLock(vector<string>& deadends, string target) {
    unordered_set<string> dead(deadends.begin(), deadends.end());
    if (dead.count("0000")) return -1;
    if (target == "0000") return 0;

    unordered_set<string> visited = {"0000"};
    queue<string> q;                                                                              // a TRUE queue: O(1) enqueue/dequeue
    q.push("0000");
    int steps = 0;
    while (!q.empty()) {
        int size = q.size();                                                                          // process one full BFS LEVEL at a time
        steps++;
        for (int i = 0; i < size; i++) {
            string state = q.front(); q.pop();
            for (const string& next : neighbors(state)) {
                if (dead.count(next) || visited.count(next)) continue;
                if (next == target) return steps;
                visited.insert(next);
                q.push(next);
            }
        }
    }
    return -1;
}

int main() {
    vector<string> deadends = {"8888"};
    cout << openLock(deadends, "0009") << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(10^4 * 8) = O(1) (bounded by a small constant, since there are only 10^4 possible 4-digit states total).  
> **Space:** O(10^4), for the visited set and queue.

### Why This Works

BFS explores states in STRICTLY increasing order of distance from the start: every state at "distance k" (reachable in exactly k moves) is fully processed before any state at "distance k+1" is even considered. This guarantees that the FIRST time target is encountered (as a neighbor being generated), it is via the SHORTEST possible path, since a shorter path would have already caused it to be discovered at an earlier level.

| Case | What happens |
|---|---|
| "0000" itself is a deadend | Immediately impossible: return -1 without any search |
| target equals "0000" | Trivially reachable in 0 moves: return 0 immediately |
| A generated neighbor equals target | Return the CURRENT level's step count immediately, which is guaranteed to be the minimum |

### Code walkthrough

- Processing "one full level at a time" (using the queue's SIZE at the start of each level as a loop bound) is the key mechanism that correctly tracks HOW MANY moves have been made so far.
- Checking "is this newly generated neighbor the target" immediately (before even enqueueing it) allows returning as soon as possible, without needing a separate final scan.
- The visited set (seeded with "0000" from the start) prevents ever revisiting the same state, which would otherwise cause redundant work or even infinite loops.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (list-based frontier, O(n) target check) | O(10^4 * 8) | O(10^4) | Correct, but a less idiomatic and slightly less efficient BFS structure |
| Optimized (true queue, level-by-level processing) | O(10^4 * 8) | O(10^4) | Standard, efficient BFS pattern, checking for the target immediately upon discovery |

---

## 11. Key Takeaways

"Minimum number of moves/steps" to reach a target state, where each move has EQUAL cost, is the defining signal for BFS on an implicit graph, where states are nodes generated on the fly and BFS's level-by-level exploration guarantees the shortest path is found first.

### Common mistakes

- Forgetting the wrap-around rule (9 turns to 0, 0 turns to 9) when generating neighbors.
- Not checking whether the STARTING state ("0000") is itself a deadend, which should immediately make the problem unsolvable.
- Using DFS instead of BFS, which does not guarantee finding the shortest path first (it might find a much longer path to the target before a shorter one).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| target = "0000" | Trivially 0 moves needed (though the problem's constraints guarantee this specific case does not occur) |
| "0000" is itself listed as a deadend | Immediately impossible: return -1 |
| Every path to target is blocked by deadends | BFS exhausts all reachable states without finding target, correctly returning -1 |

### Interview tips

- Explicitly stating "this is BFS on an IMPLICIT graph, since states and edges are generated on the fly rather than given explicitly" demonstrates recognizing the underlying graph structure clearly.

> **If The Interviewer Says This, Think This**
> 
> "Minimum number of moves/turns/steps to reach a target state" (with equal-cost moves) points directly to BFS, typically on an implicit graph of states.

### Interview Follow-up Questions

- How would you optimize this further using BIDIRECTIONAL BFS (searching from both "0000" and target simultaneously)? Meeting in the middle can significantly reduce the number of states explored, especially when the search space is large, though it adds implementation complexity.
- How would this change if some wheel turns had different COSTS (not all equal to 1)? BFS would no longer directly apply; a weighted shortest-path algorithm like Dijkstra's would be needed instead.
- What is the theoretical maximum number of states that could ever be explored? Exactly 10^4 (all four-digit combinations from "0000" to "9999"), bounding the entire search regardless of the specific deadends or target.

### Pattern Connections

- A classic "BFS on an implicit state graph" problem, structurally similar to Shortest Path in Binary Matrix elsewhere in this category, both using BFS to find a shortest path where states/positions and their neighbors are generated on the fly.

> **Complexity Summary**
> 
> Brute force: O(10^4 * 8) time, O(10^4) space.  
> Optimized (true queue, level-by-level BFS): O(10^4 * 8) time, O(10^4) space (same complexity class, cleaner implementation).

---

## 12. Final Summary

- **Pattern:** Breadth-first search (BFS) on an implicit state graph
- **Core Idea:** Each 4-digit combination is a node; BFS explores states level by level (one queue-size's worth of nodes per level), guaranteeing the first time target is found, it is via the minimum number of moves
- **Time:** O(10^4 * 8), bounded by the total number of possible states
- **Space:** O(10^4)
- **Most Important Observation:** Every move has EQUAL cost, making this an unweighted shortest-path problem, for which BFS is the standard, provably-correct technique
- **Interview Difficulty:** Medium
- **One-line memory trick:** BFS from "0000"; each state has 8 neighbors (each wheel +1/-1, wrapping); return the level where target is first found

---

# Practice in the code editor

## Problem

You have a lock in front of you with 4 circular wheels. Each wheel has 10 slots: '0', '1', '2', '3', '4', '5', '6', '7', '8', '9'. The wheels can rotate freely and wrap around: for example we can turn '9' to be '0', or '0' to be '9'. Each move consists of turning one wheel one slot.

The lock initially starts at '0000', a string representing the state of the 4 wheels.

You are given a list of deadends dead ends, meaning if the lock displays any of these codes, the wheels of the lock will stop turning and you will be unable to open it. In particular, if '0000' itself is a dead end, the lock can never be turned and the answer is -1.

Given a target representing the value of the wheels that will unlock the lock, return the minimum total number of turns required to open the lock, or -1 if it is impossible.

Input format: The first line contains an integer n, the number of dead ends. Each of the next n lines contains one dead end, a string of 4 digits. The last line contains target, a string of 4 digits.

Output format: Print a single integer, the minimum number of turns needed to reach target, or -1 if it cannot be reached.

## Examples

**Example 1**

```
Input:  deadends = ["0201","0101","0102","1212","2002"], target = "0202"
Output: 6
```

A sequence of valid moves would be "0000" -> "1000" -> "1100" -> "1200" -> "1201" -> "1202" -> "0202". Note that a sequence like "0000" -> "0001" -> "0002" -> "0102" -> "0202" would be invalid, because the wheels of the lock become stuck after the display becomes the dead end "0102".
**Example 2**

```
Input:  deadends = ["8888"], target = "0009"
Output: 1
```

We can turn the last wheel in reverse to move from "0000" -> "0009".

## Constraints

- `1 <= deadends.length <= 500`
- `deadends[i].length == 4`
- `target.length == 4`
- `target will not be in the list deadends`
- `target and deadends[i] consist of digits only`

## Hints

<details><summary>Hint 1</summary>

Since every move has equal cost, this is BFS on an implicit graph: each 4-digit state is a node.

</details>

<details><summary>Hint 2</summary>

Each state has 8 neighbors: each of the 4 wheels, turned +1 or -1 (wrapping 90).

</details>

<details><summary>Hint 3</summary>

BFS level by level from "0000", skipping deadends and already-visited states; the level where target is first found is the answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<string> deadends(n);
    for (int i = 0; i < n; i++) cin >> deadends[i];
    string target;
    cin >> target;

    // Write your solution here.
    // Find the minimum number of single-wheel turns to go from "0000"
    // to target, avoiding deadends (wheels wrap: 9<->0). Use BFS: each
    // 4-digit state is a node with 8 neighbors (each of 4 wheels,
    // +1/-1). Print the minimum number of turns, or -1 if impossible.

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
        String[] deadends = new String[n];
        for (int i = 0; i < n; i++) deadends[i] = sc.next();
        String target = sc.next();

        // Write your solution here.
        // Find the minimum number of single-wheel turns to go from "0000"
        // to target, avoiding deadends (wheels wrap: 9<->0). Use BFS: each
        // 4-digit state is a node with 8 neighbors (each of 4 wheels,
        // +1/-1). Print the minimum number of turns, or -1 if impossible.
    }
}

```

**python**

```python
def main():
    n = int(input())
    deadends = [input().strip() for _ in range(n)]
    target = input().strip()

    # Write your solution here.
    # Find the minimum number of single-wheel turns to go from "0000"
    # to target, avoiding deadends (wheels wrap: 9<->0). Use BFS: each
    # 4-digit state is a node with 8 neighbors (each of 4 wheels,
    # +1/-1). Print the minimum number of turns, or -1 if impossible.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const deadends = data.slice(1, 1 + n);
const target = data[1 + n];

// Write your solution here.
// Find the minimum number of single-wheel turns to go from "0000"
// to target, avoiding deadends (wheels wrap: 9<->0). Use BFS: each
// 4-digit state is a node with 8 neighbors (each of 4 wheels,
// +1/-1). Print the minimum number of turns, or -1 if impossible.

```

## Sample test cases

**Test 1**

Input:

```
5
0201
0101
0102
1212
2002
0202
```

Expected output:

```
6
```
**Test 2**

Input:

```
1
8888
0009
```

Expected output:

```
1
```

