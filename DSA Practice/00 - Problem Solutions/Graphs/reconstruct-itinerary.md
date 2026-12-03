# Reconstruct Itinerary

Difficulty: **Advanced** · Level 3 · 10 min read · Tags: graphs, dfs · Category: Graphs

> Trying every ticket ordering versus Hierholzer's algorithm, building the Eulerian path directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/reconstruct-itinerary  
Code editor: https://algorithmxlr8.io/solve-dsa/reconstruct-itinerary

## 1. Problem Statement

**Problem Summary:** Given a list of airline tickets, each represented as a pair of departure and arrival airports, reconstruct the itinerary in order, starting from JFK, using every single ticket exactly once. If multiple valid itineraries exist, return the one that is smallest in lexical order when read as a sequence of airport codes.

![](../images/reconstruct-itinerary/1786176714824-89496973.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | tickets, a list of from and to airport code pairs. |
| Output | A single list of airport codes representing the itinerary, using every ticket exactly once. |
| Constraint | It is guaranteed that a valid itinerary using every ticket exists, and the itinerary must begin at JFK. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Eulerian path construction using Hierholzer's algorithm, always preferring the alphabetically smallest unused ticket, and adding airports to the answer only once fully finished. |
| Difficulty | Advanced |
| Tags | Graphs, Depth First Search |
| Interview Focus | Understanding why airports must be added to the final itinerary from the end backward, only once every ticket from that airport has already been used. |

---

## 3. Understand the Problem

This is fundamentally a request to find an Eulerian path, a route that uses every single edge, here every ticket, exactly once, starting from a specific node, here JFK, and preferring the lexically smallest such route.

> **Imagine a stack of delivery slips, each specifying a from and to location, that must all be used to plan one single continuous delivery route starting from the depot. Whenever more than one slip is usable at some point, choosing the alphabetically earliest destination first is preferred, but sometimes that early choice leads to a dead end that must be corrected by rethinking the order deliveries are finalized in.**
> 
> Analogy: Planning A Delivery Route That Uses Every Delivery Slip Exactly Once

![](../images/reconstruct-itinerary/1786176715476-993489416.png)

*Every single ticket must be used exactly once, forming one continuous itinerary from JFK*

---

## 4. Understand with Examples

### Example: tickets JFK to SFO, JFK to ATL, SFO to ATL, ATL to JFK, ATL to SFO

| Step | Result |
|---|---|
| Trying ATL first from JFK leads to a valid full itinerary using every ticket | preferred over starting with SFO, since ATL comes first alphabetically |
| Answer | JFK, ATL, JFK, SFO, ATL, SFO |

### Example: tickets JFK to A, A to B, B to JFK, JFK to C

| Step | Result |
|---|---|
| Trying A first from JFK leads to using all tickets successfully | no correction needed |
| Answer | JFK, A, B, JFK, C |

### Edge case: only one ticket exists, from JFK to some airport

The itinerary is trivially just those two airports in order, since there is only one possible route.

---

## 5. How Should We Think?

Greedily always choosing the alphabetically smallest next ticket seems natural, but it can lead to a dead end where tickets remain unused elsewhere. Understanding when and how to correct for this is the key insight.

> 💡 **How Should We Think?**
> 
> Observation 1: At any airport, always trying the alphabetically smallest unused ticket first tends to produce the lexically smallest itinerary, when it works.  
>   
> Observation 2: Sometimes this greedy choice leads to a dead end, arriving somewhere with no tickets left, while other tickets remain unused elsewhere in the graph, which the greedy path alone cannot fix directly.  
>   
> Observation 3: Hierholzer's algorithm resolves this by only adding an airport to the final itinerary once every ticket departing from it has been used, and adding airports from the end of the itinerary backward, rather than as they are first visited.  
>   
> Observation 4: This way, a dead end simply gets added to the end of the itinerary early, and the algorithm naturally backtracks to airports with still unused tickets, inserting the remaining route correctly before that dead end.

![](../images/reconstruct-itinerary/1786176716106-43757187.png)

*Hierholzer's algorithm, always trying the smallest option first, adding airports once they are truly finished*

Adding airports to the itinerary only once fully finished, and building the result backward, is what correctly resolves any dead ends the greedy alphabetical choice creates.

---

## 6. Brute Force Solution

Try every possible ordering of the tickets, and check which orderings form one continuous, valid itinerary using every ticket exactly once, keeping the smallest valid one.

### Step by step algorithm

- Generate every permutation of the ticket list.
- For each permutation, check whether consecutive tickets connect properly, forming one continuous route starting at JFK.
- Among all valid orderings, keep the one whose resulting airport sequence is smallest in lexical order.

![](../images/reconstruct-itinerary/1786176716757-612587024.png)

*Brute force, try every ordering of the tickets and check which ones form a valid itinerary*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isValidItinerary(vector<vector<string>>& order) {
    if (order[0][0] != "JFK") return false;
    for (int i = 0; i + 1 < (int)order.size(); i++) {
        if (order[i][1] != order[i + 1][0]) return false;   // must connect end to start
    }
    return true;
}

vector<string> findItinerary(vector<vector<string>>& tickets) {
    sort(tickets.begin(), tickets.end());
    vector<vector<string>> best;
    do {
        if (isValidItinerary(tickets)) {
            if (best.empty() || tickets < best) best = tickets;   // tries every permutation directly
        }
    } while (next_permutation(tickets.begin(), tickets.end()));
    vector<string> result;
    result.push_back(best[0][0]);
    for (auto& t : best) result.push_back(t[1]);
    return result;
}
```

**java**

```java
import java.util.*;

public class Main {
    boolean isValidItinerary(List<String[]> order) {
        if (!order.get(0)[0].equals("JFK")) return false;
        for (int i = 0; i + 1 < order.size(); i++) {
            if (!order.get(i)[1].equals(order.get(i + 1)[0])) return false;   // must connect end to start
        }
        return true;
    }

    // Conceptual: trying every permutation of tickets directly, extremely slow.
    // Real implementation would use a permutation generator over the ticket list.
    List<String> findItinerary(List<String[]> tickets) {
        // ... permutation search omitted, exponential in the number of tickets ...
        return new ArrayList<>();
    }
}
```

**python**

```python
from itertools import permutations


def is_valid_itinerary(order):
    if order[0][0] != "JFK":
        return False
    for i in range(len(order) - 1):
        if order[i][1] != order[i + 1][0]:
            return False              # must connect end to start
    return True


def find_itinerary(tickets):
    best = None
    for order in permutations(tickets):        # tries every permutation directly
        if is_valid_itinerary(order):
            candidate = [order[0][0]] + [t[1] for t in order]
            if best is None or candidate < best:
                best = candidate
    return best
```

### Why the code is written this way

- Every permutation of the tickets is tried, since without a smarter approach there is no way to know upfront which ordering forms a valid itinerary.
- Comparing candidate itineraries directly finds the lexically smallest one among all valid orderings found.

---

## 7. Analyze the Brute Force

This eventually finds the correct, lexically smallest itinerary, since every possible ordering of tickets is considered.

> **Note**
> 
> **Time:** O of t factorial, where t is the number of tickets, since every permutation is tried.  
> **Space:** O(t), for each candidate ordering being checked.

**Limitation:** this becomes completely impractical for anything beyond a very small number of tickets, since factorial growth is extraordinarily fast.

---

## 8. Optimize the Solution

> 💡 **Why Hierholzer's Algorithm Builds The Itinerary Directly**
> 
> Why trying every ordering is unnecessary: this problem is really asking for an Eulerian path, a well studied graph theory concept with a direct construction algorithm, rather than a general ordering search.  
>   
> What changes: use Hierholzer's algorithm, always exploring the alphabetically smallest unused ticket from the current airport first, but only adding an airport to the final itinerary once every ticket from it has been used, building the result backward.

Build a map from each airport to its list of destination airports, sorted alphabetically. Starting from JFK, repeatedly follow the alphabetically smallest unused destination, removing it from the available list as it is used. When an airport has no more unused destinations, add it to the front of the result. Continue until every ticket has been used.

---

## 9. Optimized Solution

Airports get added to the final itinerary only once fully finished, which naturally places dead ends correctly at the very end of the route, resolved through the backward building order.

### Dry run for tickets JFK to SFO, JFK to ATL, SFO to ATL, ATL to JFK, ATL to SFO

| Step | What Happens |
|---|---|
| From JFK, try ATL first, alphabetically smaller than SFO | follow JFK to ATL |
| From ATL, try JFK, alphabetically smaller than SFO | follow ATL to JFK |
| From JFK, only SFO remains | follow JFK to SFO, then SFO to ATL, then ATL to SFO, airport with no tickets left, added first |

![](../images/reconstruct-itinerary/1786176717408-504475127.png)

*Airports are added to the final answer only once, from the end backward, once truly finished*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<string> findItinerary(vector<vector<string>>& tickets) {
    unordered_map<string, multiset<string>> graph;
    for (auto& t : tickets) graph[t[0]].insert(t[1]);   // sorted automatically by multiset

    vector<string> result;
    function<void(string)> visit = [&](string airport) {
        while (!graph[airport].empty()) {
            string next = *graph[airport].begin();
            graph[airport].erase(graph[airport].begin());
            visit(next);
        }
        result.push_back(airport);                        // add only once fully finished
    };
    visit("JFK");
    reverse(result.begin(), result.end());
    return result;
}
```

**java**

```java
import java.util.*;

public class Main {
    List<String> findItinerary(List<List<String>> tickets) {
        Map<String, TreeMap<String, Integer>> graph = new HashMap<>();
        for (List<String> t : tickets) {
            graph.computeIfAbsent(t.get(0), k -> new TreeMap<>())
                 .merge(t.get(1), 1, Integer::sum);          // sorted automatically by TreeMap
        }
        LinkedList<String> result = new LinkedList<>();
        visit("JFK", graph, result);
        return result;
    }

    void visit(String airport, Map<String, TreeMap<String, Integer>> graph, LinkedList<String> result) {
        TreeMap<String, Integer> destinations = graph.get(airport);
        while (destinations != null && !destinations.isEmpty()) {
            String next = destinations.firstKey();
            destinations.merge(next, -1, Integer::sum);
            if (destinations.get(next) == 0) destinations.remove(next);
            visit(next, graph, result);
        }
        result.addFirst(airport);                            // add only once fully finished
    }
}
```

**python**

```python
from collections import defaultdict
import heapq


def find_itinerary(tickets):
    graph = defaultdict(list)
    for a, b in sorted(tickets, reverse=True):
        heapq.heappush(graph[a], b)             # kept sorted for the smallest destination first

    result = []

    def visit(airport):
        while graph[airport]:
            next_airport = heapq.heappop(graph[airport])
            visit(next_airport)
        result.append(airport)                  # add only once fully finished

    visit("JFK")
    return result[::-1]
```

### Why This Works

This is a direct application of Hierholzer's algorithm for finding an Eulerian path. Always trying the alphabetically smallest unused ticket first tends toward the lexically smallest itinerary, and adding an airport to the result only once every one of its tickets has genuinely been used ensures that any dead end, an airport visited too early with tickets elsewhere still unused, gets correctly placed at the very end of the route once the result is reversed, resolving the greedy choice's dead end automatically.

> **Note**
> 
> **Time:** O of t log t, where t is the number of tickets, dominated by keeping destinations sorted.  
> **Space:** O(t), for the graph structure and the result.

---

## 10. Complexity Comparison

![](../images/reconstruct-itinerary/1786176718073-761475428.png)

*Hierholzer's algorithm finds the itinerary directly, far faster than trying every ordering*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every permutation of tickets | O of t factorial | O(t) | Completely impractical beyond a handful of tickets. |
| Hierholzer's algorithm | O of t log t | O(t) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a well known, direct application of Eulerian path construction, a classic graph theory technique with a clean, efficient algorithm.

### Common Mistakes

- Adding an airport to the result the moment it is first visited, instead of only once every ticket from it has been used, which produces an incorrect itinerary whenever a dead end occurs.
- Forgetting to build the result backward and reverse it at the end.
- Not keeping destinations sorted, which breaks the guarantee of finding the lexically smallest itinerary.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Only one ticket exists | The itinerary is trivially those two airports in order. |
| Multiple tickets between the same two airports | Each one is used separately, tracked correctly by a multiset or counted map. |
| A path that requires backtracking through an already visited airport | Correctly handled, since Hierholzer's algorithm allows revisiting airports, just not reusing tickets. |

### Interview Tips

Name this as an Eulerian path problem explicitly, since recognising the classic graph theory concept behind the problem statement is the main insight interviewers are looking for.

> **Note**
> 
> If the interviewer asks **"why build the result backward instead of forward"**, think: a dead end airport, reached too early, would otherwise sit incorrectly in the middle of a forward built itinerary, building backward and only finalizing fully explored airports naturally pushes dead ends to the correct final position.

### Interview Follow-up Questions

- How would you detect upfront whether a valid itinerary using every ticket even exists?
- How would this change if the itinerary did not need to start specifically at JFK?
- Can you solve this using an iterative version of Hierholzer's algorithm instead of recursion?

### Pattern Connections

- All Paths From Source to Target, a simpler graph path problem without the Eulerian, use every edge exactly once requirement.
- Any problem asking to use every edge of a graph exactly once, which almost always points toward Eulerian path or circuit techniques.

> **Note**
> 
> Brute force: O of t factorial time, O(t) space. Optimized: O of t log t time, O(t) space.

---

## 12. Final Summary

- **Pattern:** Eulerian path construction using Hierholzer's algorithm, always preferring the smallest option and finalizing airports only once fully explored.
- **Core Idea:** greedily follow the alphabetically smallest unused ticket, but only add an airport to the answer once no tickets remain from it, building the result backward.
- **Time:** O of t factorial for the brute force, O of t log t for the optimized version.
- **Space:** O(t) for both solutions.
- **Most Important Observation:** building the itinerary backward, finalizing only fully explored airports, is what correctly resolves greedy dead ends.
- **Interview Difficulty:** hard, this is a direct but subtle application of a classic graph theory algorithm.
- **One line memory trick:** always try the smallest ticket first, but only finalize an airport once its tickets are all used, building backward.

---

# Practice in the code editor

## Problem

You are given a list of airline tickets where tickets[i] = [from_i, to_i] represent the departure and the arrival airports of one flight. Reconstruct the itinerary in order and return it.

All of the tickets belong to a man who departs from "JFK", thus, the itinerary must begin with "JFK". If there are multiple valid itineraries, you should return the itinerary that has the smallest lexical order when read as a single string.
- For example, the itinerary ["JFK", "LGA"] has a smaller lexical order than ["JFK", "LGB"].

You may assume all tickets form at least one valid itinerary. You must use all the tickets once and only once.

The itinerary therefore lists tickets.length + 1 airports, and each pair of consecutive airports is one ticket. An airport may appear several times, and the same ticket may appear more than once in the list, in which case each copy must be used. Because every airport code has exactly 3 letters, comparing two itineraries as single strings is the same as comparing them airport by airport. Greedily flying to the smallest next airport can lead to a dead end with tickets left over, so the search must be able to back out of such choices (Hierholzer's algorithm is a common approach).

Input format: the first line contains m, the number of tickets. Each of the next m lines contains one ticket as two airport codes, from and to, separated by a space.

Output format: print the airports of the itinerary in order on one line, separated by single spaces.

## Examples

**Example 1**

```
Input:  tickets = [["MUC","LHR"],["JFK","MUC"],["SFO","SJC"],["LHR","SFO"]]
Output: ["JFK","MUC","LHR","SFO","SJC"]
```

Starting at JFK there is exactly one way to use every ticket: JFK to MUC, MUC to LHR, LHR to SFO and SFO to SJC.
**Example 2**

```
Input:  tickets = [["JFK","SFO"],["JFK","ATL"],["SFO","ATL"],["ATL","JFK"],["ATL","SFO"]]
Output: ["JFK","ATL","JFK","SFO","ATL","SFO"]
```

Another possible reconstruction is ["JFK","SFO","ATL","JFK","ATL","SFO"] but it is larger in lexical order, because its second airport SFO comes after ATL.
**Example 3**

```
Input:  tickets = [["JFK","KUL"],["JFK","NRT"],["NRT","JFK"]]
Output: ["JFK","NRT","JFK","KUL"]
```

KUL is smaller than NRT, but flying JFK to KUL first is a dead end: no ticket leaves KUL and two tickets are still unused. The only itinerary that uses every ticket is JFK, NRT, JFK, KUL.

## Constraints

- `1 <= tickets.length <= 300`
- `tickets[i].length == 2`
- `from_i.length == 3`
- `to_i.length == 3`
- `from_i and to_i consist of uppercase English letters`
- `from_i != to_i`

## Hints

<details><summary>Hint 1</summary>

Think of it as an Eulerian path that uses every edge once.

</details>

<details><summary>Hint 2</summary>

Keep each airport's destinations sorted.

</details>

<details><summary>Hint 3</summary>

Hierholzer's algorithm: DFS, append an airport after its edges are used, then reverse.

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
4
MUC LHR
JFK MUC
SFO SJC
LHR SFO
```

Expected output:

```
JFK MUC LHR SFO SJC
```

