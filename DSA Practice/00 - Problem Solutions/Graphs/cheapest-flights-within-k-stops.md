# Cheapest Flights Within K Stops

Difficulty: **Intermediate** · Level 3 · 10 min read · Tags: graphs, dynamic-programming, shortest-path · Category: Graphs

> Exploring every route directly versus a bounded number of Bellman-Ford style relaxation rounds.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cheapest-flights-within-k-stops  
Code editor: https://algorithmxlr8.io/solve-dsa/cheapest-flights-within-k-stops

## 1. Problem Statement

**Problem Summary:** There are n cities connected by flights, each with a fixed price. Given a source city, a destination city, and an integer k, find the cheapest price to travel from source to destination using at most k stops along the way. If no such route exists, return minus 1.

![](../images/cheapest-flights-within-k-stops/1786175216148-799927529.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | n, the number of cities, flights, a list of one way flights each with a price, src and dst, the source and destination cities, and k, the maximum number of allowed stops. |
| Output | The cheapest total price using at most k stops, or minus 1 if no such route exists. |
| Constraint | A route using k stops uses exactly k plus one individual flights. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Bellman-Ford style relaxation, limited to a fixed number of rounds matching the allowed number of flights. |
| Difficulty | Intermediate |
| Tags | Graphs, Dynamic Programming, Shortest Path |
| Interview Focus | Recognising that plain Dijkstra's algorithm does not directly respect a maximum stop count, while a bounded number of Bellman-Ford style relaxation rounds does exactly that. |

---

## 3. Understand the Problem

This looks like an ordinary cheapest path problem, but the added twist of a maximum number of stops means the usual shortest path algorithms need to be adapted, since a slightly longer but cheaper route using more stops than allowed must be excluded.

> **Imagine searching for the cheapest flight route where the airline only allows a certain number of layovers. A route that happens to be cheaper but requires one extra layover beyond the allowed limit simply cannot be booked, even though it looks attractive on price alone.**
> 
> Analogy: Cheapest Flight Search With A Limited Number Of Layovers

![](../images/cheapest-flights-within-k-stops/1786175216767-222983773.png)

*A route with one stop uses two flights, and the stop limit restricts how many such hops are allowed*

---

## 4. Understand with Examples

### Example: flights from city 0 to 1 costing 100, city 1 to 2 costing 100, city 0 to 2 costing 500, src 0, dst 2, k equal to 1

| Step | Result |
|---|---|
| Direct route 0 to 2, costing 500, uses 0 stops | within the limit |
| Route 0 to 1 to 2, costing 200, uses 1 stop | within the limit, cheaper |
| Answer | 200 |

### Example: same flights, k equal to 0

| Step | Result |
|---|---|
| Only the direct route 0 to 2 is allowed with 0 stops | costs 500 |
| Answer | 500 |

### Edge case: no route exists at all within k stops

If every possible route from source to destination requires more stops than allowed, or no route exists at all, the answer is minus 1.

---

## 5. How Should We Think?

Exploring every possible route directly can revisit the same partial paths repeatedly. A relaxation based approach, bounded by the stop limit, avoids this by only ever considering a fixed number of flight hops.

> 💡 **How Should We Think?**
> 
> Observation 1: A route using at most k stops uses at most k plus one individual flights, so the whole problem can be reframed as finding the cheapest price reachable using at most k plus one flight hops.  
>   
> Observation 2: Bellman-Ford's relaxation idea, updating the best known price to every city using each edge, naturally extends to this by running it for exactly k plus one rounds, one round per allowed additional flight.  
>   
> Observation 3: The key detail is that each round must only use prices that were already finalized before that round started, not prices updated earlier within the very same round, since using them would incorrectly allow more flights than the current round should represent.  
>   
> Observation 4: After exactly k plus one rounds of this bounded relaxation, the best known price to the destination is the correct answer, since any cheaper route needing more flights than allowed has correctly never been considered.

![](../images/cheapest-flights-within-k-stops/1786175217448-46241879.png)

*Bellman-Ford style relaxation, limited to exactly k plus one rounds to respect the stop limit*

Bounding the number of relaxation rounds to exactly the number of allowed flights is what keeps this both efficient and correctly respectful of the stop limit.

---

## 6. Brute Force Solution

Explore every possible route directly from source, tracking the total price and the number of stops used, and keep the cheapest route that stays within k stops.

### Step by step algorithm

- Starting from source, explore every outgoing flight recursively.
- Track the running total price and the number of stops used so far along each route.
- Whenever destination is reached within the stop limit, compare its price against the best found so far.

![](../images/cheapest-flights-within-k-stops/1786175218484-284138379.png)

*Brute force, explore every possible route directly, tracking stops used along the way*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

void dfs(int city, int dst, int stopsLeft, int currentPrice,
         unordered_map<int, vector<pair<int,int>>>& graph, int& best) {
    if (city == dst) {
        best = min(best, currentPrice);
        return;
    }
    if (stopsLeft < 0) return;
    for (auto& [next, price] : graph[city]) {
        if (currentPrice + price < best) {           // simple pruning, still explores many overlapping routes
            dfs(next, dst, stopsLeft - 1, currentPrice + price, graph, best);
        }
    }
}

int findCheapestPrice(int n, vector<vector<int>>& flights, int src, int dst, int k) {
    unordered_map<int, vector<pair<int,int>>> graph;
    for (auto& f : flights) graph[f[0]].push_back({f[1], f[2]});
    int best = INT_MAX;
    dfs(src, dst, k, 0, graph, best);
    return (best == INT_MAX) ? -1 : best;
}
```

**java**

```java
import java.util.*;

public class Main {
    void dfs(int city, int dst, int stopsLeft, int currentPrice,
             Map<Integer, List<int[]>> graph, int[] best) {
        if (city == dst) {
            best[0] = Math.min(best[0], currentPrice);
            return;
        }
        if (stopsLeft < 0) return;
        for (int[] edge : graph.getOrDefault(city, new ArrayList<>())) {
            if (currentPrice + edge[1] < best[0]) {   // simple pruning, still explores many overlapping routes
                dfs(edge[0], dst, stopsLeft - 1, currentPrice + edge[1], graph, best);
            }
        }
    }

    int findCheapestPrice(int n, int[][] flights, int src, int dst, int k) {
        Map<Integer, List<int[]>> graph = new HashMap<>();
        for (int[] f : flights) graph.computeIfAbsent(f[0], x -> new ArrayList<>()).add(new int[]{f[1], f[2]});
        int[] best = {Integer.MAX_VALUE};
        dfs(src, dst, k, 0, graph, best);
        return best[0] == Integer.MAX_VALUE ? -1 : best[0];
    }
}
```

**python**

```python
def find_cheapest_price(n, flights, src, dst, k):
    graph = {}
    for a, b, price in flights:
        graph.setdefault(a, []).append((b, price))

    best = [float("inf")]

    def dfs(city, stops_left, current_price):
        if city == dst:
            best[0] = min(best[0], current_price)
            return
        if stops_left < 0:
            return
        for next_city, price in graph.get(city, []):
            if current_price + price < best[0]:      # simple pruning, still explores many overlapping routes
                dfs(next_city, stops_left - 1, current_price + price)

    dfs(src, k, 0)
    return -1 if best[0] == float("inf") else best[0]
```

### Why the code is written this way

- The recursion naturally tracks both the running price and the remaining stop budget together, stopping a branch once either destination is reached or stops run out.
- A simple pruning check avoids continuing down a branch that has already become more expensive than the best answer found so far, though many overlapping partial routes are still explored.

---

## 7. Analyze the Brute Force

This correctly explores every route within the stop limit, so the cheapest valid price found is always correct.

> **Note**
> 
> **Time:** O of e to the power k, where e is the number of flights, in the worst case, since many overlapping partial routes can be explored repeatedly.  
> **Space:** O(k), for the recursion depth, matching the maximum number of stops.

**Limitation:** the same cities can be revisited through different routes many times over, redoing essentially the same exploration, which becomes very slow as the graph grows larger.

---

## 8. Optimize the Solution

> 💡 **Why Bounded Bellman-Ford Rounds Are Far More Efficient**
> 
> Why exploring every route directly is wasteful: many different partial routes end up at the same city with different prices, and only the cheapest of those actually matters going forward, yet the brute force keeps exploring all of them separately.  
>   
> What changes: track the best known price to every city, and update these prices in bounded rounds, exactly k plus one of them, where each round represents allowing one more flight to be used. Crucially, each round must only read prices that were finalized in the previous round, not prices updated earlier in the same round.

Initialize the price to source as 0 and every other city as infinity. Repeat exactly k plus one times, for one additional allowed flight each time, using a copy of the prices from before this round started, go through every flight edge, and update the new price to its destination city if going through this edge, using the previous round's price at its source, is cheaper. After all rounds finish, the price at destination is the answer, or minus 1 if it is still infinity.

---

## 9. Optimized Solution

Because each round strictly uses only prices frozen from before that round, the number of flights represented by the current prices increases by exactly one every round, exactly matching the stop limit.

### Dry run for flights 0 to 1 costing 100, 1 to 2 costing 100, 0 to 2 costing 500, src 0, dst 2, k equal to 1

| Round | Prices Updated Using | Price to City 2 |
|---|---|---|
| start | only source known | infinity |
| round 1 | flights directly from source | 500, from the direct flight |
| round 2 | previous round's prices only | 200, through city 1 |

![](../images/cheapest-flights-within-k-stops/1786175219248-566620686.png)

*Each round represents one more allowed flight, using only prices frozen from the round before*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int findCheapestPrice(int n, vector<vector<int>>& flights, int src, int dst, int k) {
    vector<int> prices(n, INT_MAX);
    prices[src] = 0;
    for (int round = 0; round <= k; round++) {
        vector<int> newPrices = prices;               // freeze this round's starting prices
        for (auto& f : flights) {
            int a = f[0], b = f[1], price = f[2];
            if (prices[a] != INT_MAX && prices[a] + price < newPrices[b]) {
                newPrices[b] = prices[a] + price;       // uses only the previous round's price at a
            }
        }
        prices = newPrices;
    }
    return (prices[dst] == INT_MAX) ? -1 : prices[dst];
}
```

**java**

```java
import java.util.*;

public class Main {
    int findCheapestPrice(int n, int[][] flights, int src, int dst, int k) {
        int[] prices = new int[n];
        Arrays.fill(prices, Integer.MAX_VALUE);
        prices[src] = 0;
        for (int round = 0; round <= k; round++) {
            int[] newPrices = prices.clone();          // freeze this round's starting prices
            for (int[] f : flights) {
                int a = f[0], b = f[1], price = f[2];
                if (prices[a] != Integer.MAX_VALUE && prices[a] + price < newPrices[b]) {
                    newPrices[b] = prices[a] + price;    // uses only the previous round's price at a
                }
            }
            prices = newPrices;
        }
        return prices[dst] == Integer.MAX_VALUE ? -1 : prices[dst];
    }
}
```

**python**

```python
def find_cheapest_price(n, flights, src, dst, k):
    prices = [float("inf")] * n
    prices[src] = 0
    for _ in range(k + 1):
        new_prices = prices[:]                # freeze this round's starting prices
        for a, b, price in flights:
            if prices[a] != float("inf") and prices[a] + price < new_prices[b]:
                new_prices[b] = prices[a] + price    # uses only the previous round's price at a
        prices = new_prices
    return -1 if prices[dst] == float("inf") else prices[dst]
```

### Why This Works

Using a separate copy for the prices being updated in each round guarantees that a round only ever uses flight prices that reflect exactly one fewer flight than the round currently being computed. Since the loop runs exactly k plus one times, the final prices reflect the cheapest cost reachable using at most k plus one flights, which is exactly the same as at most k stops, no fewer and no more.

> **Note**
> 
> **Time:** O of k times e, where e is the number of flights, since each of the k plus one rounds processes every flight edge once.  
> **Space:** O(n), for the two price arrays.

---

## 10. Complexity Comparison

![](../images/cheapest-flights-within-k-stops/1786175219914-685600455.png)

*A fixed number of relaxation rounds finds the answer without exploring every possible route*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Explore every route directly | O of e to the power k, worst case | O(k) | Correct but can repeat enormous amounts of overlapping work. |
| Bounded Bellman-Ford relaxation | O of k times e | O(n) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a strong demonstration of adapting Bellman-Ford's relaxation idea to respect an explicit limit on the number of edges used, rather than running it to full convergence.

### Common Mistakes

- Updating prices in place during a round instead of using a frozen copy, which can accidentally allow more flights than the current round should represent.
- Running the relaxation for k rounds instead of k plus one, forgetting that k stops corresponds to k plus one flights.
- Reaching for Dijkstra's algorithm directly, which does not naturally respect a maximum number of edges used along the cheapest path.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No route exists at all between source and destination | The answer is minus 1. |
| source equal to destination | The cheapest price is trivially 0, no flights are needed. |
| k equal to 0 | Only a direct flight, if one exists, can be used. |

### Interview Tips

Explain clearly why plain Dijkstra's algorithm does not directly work here, since it does not track how many edges were used to reach the current best price, then introduce the bounded relaxation idea as the fix.

> **Note**
> 
> If the interviewer asks **"why not just use Dijkstra's algorithm with a state that also tracks stops"**, think: this is possible, but it complicates the standard Dijkstra's implementation, while bounded Bellman-Ford relaxation naturally and simply handles the stop limit through its round structure.

### Interview Follow-up Questions

- How would you also return the actual cheapest route, not just its price?
- How would this change if flights could have negative prices, representing discounts or credits?
- Can you solve this using a modified Dijkstra's algorithm that also tracks the number of stops in its state?

### Pattern Connections

- Network Delay Time, which uses standard Bellman-Ford or Dijkstra's algorithm without any stop limit.
- Any shortest path problem with an added constraint on the number of edges or a specific resource used, where bounding the relaxation rounds is a common technique.

> **Note**
> 
> Brute force: O of e to the power k time, O(k) space. Optimized: O of k times e time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Bellman-Ford style relaxation, bounded to exactly k plus one rounds to respect the stop limit.
- **Core Idea:** each relaxation round represents exactly one more allowed flight, and must only use prices frozen from the previous round.
- **Time:** exponential in the worst case for the brute force, O of k times e for the optimized version.
- **Space:** O(k) for the brute force, O(n) for the optimized version.
- **Most Important Observation:** using a frozen copy of prices for each round is what correctly enforces the exact stop limit, not just an approximate one.
- **Interview Difficulty:** medium, adapting Bellman-Ford to a bounded number of rounds is the key technique being tested.
- **One line memory trick:** relax edges for exactly k plus one rounds, always reading from last round's frozen prices.

---

# Practice in the code editor

## Problem

There are n cities connected by some number of flights. You are given an array flights where flights[i] = [from_i, to_i, price_i] indicates that there is a directed flight from city from_i to city to_i with cost price_i.

You are also given three integers src, dst, and k. Return the cheapest price from src to dst with at most k stops. If there is no such route, return -1.

Notes:
- Cities are numbered from 0 to n - 1.
- A stop is an intermediate city on the route. A route with at most k stops uses at most k + 1 flights. The cities src and dst themselves do not count as stops.
- Flights are one way. The cost of a route is the sum of the prices of its flights.
- A route may be more expensive than a route with more stops. Only routes within the stop limit are allowed.

Input format: the first line contains n. The second line contains m, the number of flights. Each of the next m lines contains three integers "from to price" describing one flight. The last line contains three integers "src dst k".

Output format: print a single integer, the cheapest price from src to dst using at most k stops, or -1 if no such route exists.

## Examples

**Example 1**

```
Input:  n = 4, flights = [[0,1,100],[1,2,100],[2,0,100],[1,3,600],[2,3,200]], src = 0, dst = 3, k = 1
Output: 700
```

The optimal path with at most 1 stop from city 0 to 3 is 0 -> 1 -> 3 with cost 100 + 600 = 700. Note that the path through cities 0 -> 1 -> 2 -> 3 is cheaper (400) but is invalid because it uses 2 stops.
**Example 2**

```
Input:  n = 3, flights = [[0,1,100],[1,2,100],[0,2,500]], src = 0, dst = 2, k = 1
Output: 200
```

The optimal path with at most 1 stop from city 0 to 2 is 0 -> 1 -> 2 with cost 100 + 100 = 200.
**Example 3**

```
Input:  n = 3, flights = [[0,1,100],[1,2,100],[0,2,500]], src = 0, dst = 2, k = 0
Output: 500
```

With no stops allowed, the only valid route is the direct flight 0 -> 2 with cost 500.

## Constraints

- `1 <= n <= 100`
- `0 <= flights.length <= (n * (n - 1) / 2)`
- `flights[i].length == 3`
- `0 <= from_i, to_i < n`
- `from_i != to_i`
- `1 <= price_i <= 10^4`
- `There will not be any multiple flights between two cities.`
- `0 <= src, dst, k < n`
- `src != dst`

## Hints

<details><summary>Hint 1</summary>

At most k stops means at most k + 1 flights.

</details>

<details><summary>Hint 2</summary>

Run Bellman-Ford for k + 1 rounds.

</details>

<details><summary>Hint 3</summary>

Relax from a copy of the previous round so one round uses only one more flight.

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
5
0 1 100
1 2 100
2 0 100
1 3 600
2 3 200
0 3 1
```

Expected output:

```
700
```

