# Minimum Number of Refueling Stops

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: greedy, heap, dynamic programming · Category: Greedy

> Brute force to optimized: a dynamic programming table of the farthest reach with k stops versus a greedy max heap that refuels from the best station already passed.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/minimum-number-of-refueling-stops  
Code editor: https://algorithmxlr8.io/solve-dsa/minimum-number-of-refueling-stops

## 1. Problem Statement

**Problem Summary:** A car with startFuel liters drives east to target, using one liter per mile. Stations along the way each offer a fixed amount of fuel. Find the fewest stops that let the car arrive, or -1.

| Aspect | Detail |
|---|---|
| Input | target, startFuel and stations sorted by position |
| Output | The minimum number of stops, or -1 |
| Key Insight | Postpone every choice: when you run short, pretend you stopped at the richest station you already passed |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Minimum number of picks to reach a goal | Greedy choice of the most valuable pick |
| Choices can be made after the fact without losing anything | Remember the options in a heap and take them lazily |
| Up to 500 stations with fuel up to 10^9 | O(n^2) DP works too, but values need 64 bit integers |

---

## 3. Understand the Problem

Measure everything as reach: the farthest position the car can get to with the fuel it has collected. Starting reach is startFuel, and every stop adds that station's fuel. The order of stops does not change the total, so all that matters is which stations we stop at, with one rule: we can only stop at a station whose position is within our reach at that point. We want the smallest set of stops whose total pushes reach to at least target.

> **Analogy: Receipts in Your Pocket**
> 
> Imagine every station you drive past hands you a voucher for its fuel, which you can cash in any time later. You only cash a voucher when you are about to run dry, and you always cash the biggest one in your pocket. Since a voucher works just as well later as it would have at its station, you never regret waiting, and each cash in is the most distance one stop can buy.

---

## 4. Understand with Examples

### Example: target = 100, startFuel = 10, stations = [[10,60],[20,30],[30,30],[60,40]]

Reach is 10, enough for the station at 10, whose 60 goes into the heap. To reach 20 we cash the 60, so reach is 70 after 1 stop. Stations at 20, 30 and 60 are all within 70, so 30, 30 and 40 go into the heap. To reach 100 we cash the largest, 40, giving 110 after 2 stops. Answer 2.

### Example: target = 100, startFuel = 1, stations = [[10,100]]

Reach is 1, which is short of the first station at 10, and the heap is empty. The car cannot even get to a station, so the answer is -1.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Total fuel collected is what matters, not the order of stops, as long as every stop was reachable when we passed it.  
>   
> Observation 2: If we ever stop k times, choosing the k largest reachable stations is never worse than any other k.  
>   
> Observation 3: A station passed earlier can be used later as if we had stopped there, because reach only grows with more fuel.

So we drive as far as the current reach allows, collecting the fuel of every station we pass into a max heap, and only when the next point is out of reach do we take the largest fuel from the heap and count a stop.

---

## 6. Brute Force Solution

Let dp[k] be the farthest position reachable using exactly k stops among the stations processed so far. Start with dp[0] = startFuel. For each station in order, and for each k from high to low, if dp[k] reaches the station, stopping there gives dp[k + 1] = max(dp[k + 1], dp[k] + fuel). At the end, the smallest k with dp[k] >= target is the answer.

**python**

```python
def min_refuel_stops(target, start_fuel, stations):
    n = len(stations)
    dp = [start_fuel] + [0] * n
    for i, (position, fuel) in enumerate(stations):
        for k in range(i, -1, -1):
            if dp[k] >= position:
                dp[k + 1] = max(dp[k + 1], dp[k] + fuel)
    for k in range(n + 1):
        if dp[k] >= target:
            return k
    return -1
```

**java**

```java
class Solution {
    public int minRefuelStops(int target, int startFuel, int[][] stations) {
        int n = stations.length;
        long[] dp = new long[n + 1];
        dp[0] = startFuel;
        for (int i = 0; i < n; i++) {
            for (int k = i; k >= 0; k--) {
                if (dp[k] >= stations[i][0]) dp[k + 1] = Math.max(dp[k + 1], dp[k] + stations[i][1]);
            }
        }
        for (int k = 0; k <= n; k++) {
            if (dp[k] >= target) return k;
        }
        return -1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minRefuelStops(int target, int startFuel, vector<vector<int>>& stations) {
        int n = stations.size();
        vector<long long> dp(n + 1, 0);
        dp[0] = startFuel;
        for (int i = 0; i < n; i++) {
            for (int k = i; k >= 0; k--) {
                if (dp[k] >= stations[i][0]) dp[k + 1] = max(dp[k + 1], dp[k] + stations[i][1]);
            }
        }
        for (int k = 0; k <= n; k++) {
            if (dp[k] >= target) return k;
        }
        return -1;
    }
};
```

### Why the code is written this way

- Iterating k downward, like a 0/1 knapsack, makes sure each station is used at most once.
- dp[k] >= position checks that the station was reachable with k earlier stops.
- Reach can exceed 2^31 (500 stations of almost 10^9 fuel), so Java and C++ use 64 bit values.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n^2), every station updates up to n entries.  
> **Space:** O(n) for the dp array.

**Limitation:** it is fine for 500 stations, but it does quadratic work and hides the simple greedy rule; with 10^5 stations it would need about 5 * 10^9 updates.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The DP keeps a best reach for every possible stop count, but a greedy argument shows we only need one path. Drive with the current reach and put every station we pass into a max heap of fuel, without deciding yet. When the next station, or the target, is beyond reach, we must have stopped somewhere earlier. The best single extra stop is the passed station with the most fuel, because any other choice gives less reach for the same count. So pop the maximum, add it to reach and count one stop, repeating until the next point is reachable. If the heap runs empty first, no set of stops can get us there.

Pass stations into a max heap and refuel lazily from the largest one only when the next point is out of reach.

---

## 9. Optimized Solution

### Dry run for target = 100, startFuel = 10, stations = [[10,60],[20,30],[30,30],[60,40]]

| Next point | Reach before | Popped (stops) | Reach after | Heap after pushing this station |
|---|---|---|---|---|
| station at 10 | 10 | none (0) | 10 | [60] |
| station at 20 | 10 | 60 (1) | 70 | [30] |
| station at 30 | 70 | none (1) | 70 | [30, 30] |
| station at 60 | 70 | none (1) | 70 | [40, 30, 30] |
| target 100 | 70 | 40 (2) | 110 | done, answer 2 |

**python**

```python
import heapq


def min_refuel_stops(target, start_fuel, stations):
    heap = []
    reach = start_fuel
    stops = 0
    for position, fuel in stations + [[target, 0]]:
        while reach < position:
            if not heap:
                return -1
            reach -= heapq.heappop(heap)
            stops += 1
        heapq.heappush(heap, -fuel)
    return stops
```

**java**

```java
import java.util.*;

class Solution {
    public int minRefuelStops(int target, int startFuel, int[][] stations) {
        PriorityQueue<Integer> heap = new PriorityQueue<>(Collections.reverseOrder());
        long reach = startFuel;
        int stops = 0;
        int n = stations.length;
        for (int i = 0; i <= n; i++) {
            int position = i < n ? stations[i][0] : target;
            while (reach < position) {
                if (heap.isEmpty()) return -1;
                reach += heap.poll();
                stops++;
            }
            if (i < n) heap.offer(stations[i][1]);
        }
        return stops;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    int minRefuelStops(int target, int startFuel, vector<vector<int>>& stations) {
        priority_queue<int> heap;
        long long reach = startFuel;
        int stops = 0;
        int n = stations.size();
        for (int i = 0; i <= n; i++) {
            int position = i < n ? stations[i][0] : target;
            while (reach < position) {
                if (heap.empty()) return -1;
                reach += heap.top();
                heap.pop();
                stops++;
            }
            if (i < n) heap.push(stations[i][1]);
        }
        return stops;
    }
};
```

### Why This Works

The heap always holds exactly the stations we have passed but not used. Using one of them later gives the same reach as stopping there, because reach is just startFuel plus the fuel taken. When the next point is out of reach, at least one more stop among the passed stations is needed, and picking the largest one maximises reach for that stop count, so no other set of the same size can get further. By induction, every time we count a stop we have the farthest possible reach for that number of stops, so the count when we reach target is the minimum. If the heap is empty while short, even using every passed station fails, so the answer is -1.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), each station is pushed and popped at most once.  
> **Space:** O(n) for the heap.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every subset of stations | O(2^n * n) | O(1) | Only for tiny inputs. |
| DP of farthest reach with k stops | O(n^2) | O(n) | Accepted for n = 500 and a good stepping stone. |
| Greedy with a max heap | O(n log n) | O(n) | Recommended: short and provably optimal. |

---

## 11. Key Takeaways

When a choice made earlier can be applied later with the same effect, postpone it: collect options into a heap as you pass them and cash in the best one only when you are forced to.

### Common Mistakes

- Stopping at every station greedily as you reach it, which can waste stops on small amounts of fuel.
- Forgetting to treat the target itself as the final checkpoint after the loop.
- Using 32 bit integers for reach, which overflows when several stations have close to 10^9 fuel.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No stations and startFuel >= target | 0 stops. |
| Cannot reach the first station | -1, because the heap is empty when we run short. |
| A station exactly at the current reach | Reachable; the car may refuel with 0 fuel left. |

### Interview Tips

Explain the "vouchers" idea before writing code: passing a station is free and using its fuel later is equivalent to stopping there. Interviewers want to hear why delaying the choice is safe.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"prove the greedy is optimal"**, think: show by induction that after s pops the reach is the maximum possible with s stops, because each pop takes the largest available fuel among reachable stations.

### Interview Follow-up Questions

- How would you also return which stations to stop at?
- What if the tank had a maximum capacity?
- How does the DP solution compare in memory and time when n is small?

### Pattern Connections

- IPO (max heap of affordable projects, take the best k).
- Furthest Building You Can Reach (heap of used ladders, swap for bricks).
- Jump Game II (minimum jumps by farthest reach).

> **Complexity Summary**
> 
> Enumerating subsets is exponential; the reach DP is O(n^2); the max heap greedy is O(n log n) time and O(n) space.

---

## 12. Final Summary

- **Pattern:** greedy with a max heap of postponed choices.
- **Pass a station:** push its fuel.
- **Out of reach:** pop the largest fuel and count a stop; empty heap means -1.
- **Time:** O(n log n); **Space:** O(n).

---

# Practice in the code editor

## Problem

A car travels from a starting position to a destination which is target miles east of the starting position.

There are gas stations along the way. The gas stations are represented as an array stations where stations[i] = [positioni, fueli] indicates that the ith gas station is positioni miles east of the starting position and has fueli liters of gas.

The car starts with an infinite tank of gas, which initially has startFuel liters of fuel in it. It uses one liter of gas per one mile that it drives. When the car reaches a gas station, it may stop and refuel, transferring all the gas from the station into the car.

Return the minimum number of refueling stops the car must make in order to reach its destination. If it cannot reach the destination, return -1.

Note that if the car reaches a gas station with 0 fuel left, the car can still refuel there. If the car reaches the destination with 0 fuel left, it is still considered to have arrived.

Input format: the first line is target. The second line is startFuel. The third line is n, the number of stations. Each of the next n lines has two integers positioni and fueli, in increasing order of position.

Output format: a single integer, the minimum number of refueling stops, or -1 if the destination cannot be reached.

## Examples

**Example 1**

```
Input:  target = 1, startFuel = 1, stations = []
Output: 0
```

We can reach the target without refueling.
**Example 2**

```
Input:  target = 100, startFuel = 1, stations = [[10,100]]
Output: -1
```

We can not reach the target (or even the first gas station).
**Example 3**

```
Input:  target = 100, startFuel = 10, stations = [[10,60],[20,30],[30,30],[60,40]]
Output: 2
```

We start with 10 liters of fuel. We drive to position 10, expending 10 liters of fuel. We refuel from 0 liters to 60 liters of gas. Then, we drive from position 10 to position 60 (expending 50 liters of fuel), and refuel from 10 liters to 50 liters of gas. We then drive to and reach the target. We made 2 refueling stops along the way, so we return 2.

## Constraints

- `1 <= target, startFuel <= 10^9`
- `0 <= stations.length <= 500`
- `1 <= positioni < positioni+1 < target`
- `1 <= fueli < 10^9`

## Hints

<details><summary>Hint 1</summary>

Think of fuel as "how far can I reach". Stopping at a station adds its fuel to that reach.

</details>

<details><summary>Hint 2</summary>

You do not have to decide at a station whether to stop. Drive past it, remember its fuel, and decide later.

</details>

<details><summary>Hint 3</summary>

When you cannot reach the next point, the best stop to have made is the passed station with the most fuel. A max heap gives it to you.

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
1
1
0
```

Expected output:

```
0
```
**Test 2**

Input:

```
100
1
1
10 100
```

Expected output:

```
-1
```
**Test 3**

Input:

```
100
10
4
10 60
20 30
30 30
60 40
```

Expected output:

```
2
```

