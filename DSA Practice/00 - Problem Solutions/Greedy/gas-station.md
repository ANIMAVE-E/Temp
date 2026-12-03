# Gas Station

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: greedy, array · Category: Greedy

> Brute force to optimized: simulating the full circuit from every starting station versus a single pass with a greedy reset rule.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/gas-station  
Code editor: https://algorithmxlr8.io/solve-dsa/gas-station

## 1. Problem Statement

**Problem Summary:** There are n gas stations along a circular route, gas[i] being the gas available at station i, and cost[i] being the gas needed to travel from station i to station i+1. Starting with an empty tank at some station, return the index of the starting station that allows completing the entire circuit (going around once), or -1 if no such starting station exists (the answer is guaranteed unique if one exists).

![](../images/gas-station/1785426231057-668377785.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | gas (gas available per station), cost (gas needed to reach the next station) |
| Output | The valid starting station index, or -1 if none exists |
| Goal | Find the answer in a single pass, using a greedy reset rule |
| Constraints | 1 <= n <= 10^5 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Circular route, find a valid starting point" | Track a running tank; whenever it goes negative, no station up to and including the current one could be a valid start |
| Feasibility overall depends on total gas versus total cost | A single global sum check first determines whether ANY solution exists at all |

---

## 3. Understand the Problem

If the total gas available across all stations is less than the total cost to travel the whole circuit, no starting point can work, since the overall deficit is unavoidable. Otherwise, exactly one starting point works, and it can be found by tracking a running tank: whenever the tank goes negative starting from some candidate, that candidate (and every station up to the point of failure) cannot be the answer, so the search resumes from the very next station.

> **Analogy: Finding Where a Road Trip Can Begin Without Running Out of Fuel**
> 
> Picture a circular road trip with fuel available and fuel needed varying at each stop, and wanting to know where to start so you never run out of fuel along the way. If your fuel tank ever goes negative starting from a candidate stop, that stop (and everywhere before the point of failure) cannot be the answer, so the only hope is to start from right after where you ran out.

![](../images/gas-station/1785426233024-594371528.png)

*A negative running tank means the search must resume from right after the failure point*

---

## 4. Understand with Examples

### Example: gas = [1, 2, 3, 4, 5], cost = [3, 4, 5, 1, 2]

Result: 3. Starting from station 3, the tank never goes negative while completing the full circuit.

---

## 5. How Should We Think?

Before simulating the full circuit from every possible starting station, notice that if the running tank ever goes negative starting from some candidate station, EVERY station between that candidate and the point of failure also cannot be a valid start (since starting from any of them would run out even sooner or at the same point), so the search can jump directly past the failure point.

> 💡 **Building the Intuition**
> 
> Observation 1: If total gas is less than total cost, it is mathematically impossible to complete the circuit from ANY starting point, so the answer is immediately -1.  
>   
> Observation 2: Otherwise, track a running "tank" value, starting a candidate journey from station 0; whenever the tank goes negative at some station i, no station from the current candidate start up through i could have been a valid starting point either, since they would all run out at or before this same point.  
>   
> Observation 3: When the tank goes negative, reset the candidate start to i+1, and reset the tank to 0, continuing the scan from there.  
>   
> Observation 4: Since the overall total gas is guaranteed sufficient (from Observation 1), the LAST candidate start found this way is guaranteed to be the unique valid answer.

This leads to a single pass: track a running tank and total; whenever the tank goes negative, reset the candidate start to the next station and the tank to 0. If the overall total is non-negative, the final candidate start is the answer; otherwise, -1.

---

## 6. Brute Force Solution

Try starting from every possible station, simulating the full circuit from each and checking whether the tank ever goes negative.

### Step by step algorithm

- For each candidate starting station, simulate traveling the full circuit, tracking the tank level.
- If the tank never goes negative throughout the full circuit, this starting station is valid.
- Return the first (and, per the problem's guarantee, only) valid starting station found, or -1 if none work.

**python**

```python
def can_complete_circuit_brute(gas, cost):
    n = len(gas)
    for start in range(n):                              # try every starting station
        tank = 0
        valid = True
        for i in range(n):
            station = (start + i) % n
            tank += gas[station] - cost[station]
            if tank < 0:
                valid = False
                break
        if valid:
            return start
    return -1
```

**java**

```java
public class Main {
    static int canCompleteCircuitBrute(int[] gas, int[] cost) {
        int n = gas.length;
        for (int start = 0; start < n; start++) {               // try every starting station
            int tank = 0;
            boolean valid = true;
            for (int i = 0; i < n; i++) {
                int station = (start + i) % n;
                tank += gas[station] - cost[station];
                if (tank < 0) { valid = false; break; }
            }
            if (valid) return start;
        }
        return -1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int canCompleteCircuitBrute(vector<int>& gas, vector<int>& cost) {
    int n = gas.size();
    for (int start = 0; start < n; start++) {                   // try every starting station
        int tank = 0;
        bool valid = true;
        for (int i = 0; i < n; i++) {
            int station = (start + i) % n;
            tank += gas[station] - cost[station];
            if (tank < 0) { valid = false; break; }
        }
        if (valid) return start;
    }
    return -1;
}
```

### Why the code is written this way

- Simulating the full circuit from every starting station directly checks each candidate, guaranteed correct.
- This costs O(n squared) in the worst case, unnecessary once the "jump past the failure point" insight is applied.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared).  
> **Space:** O(1) extra.

**Limitation:** since a failed candidate start also invalidates every station up to the failure point, a single pass can skip directly past them, achieving O(n) instead of O(n squared).

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why simulating from every station is unnecessary: if starting from station s, the tank goes negative at station f, then starting from ANY station between s and f (inclusive) would ALSO go negative at or before f, since they would begin with less or equal accumulated surplus at that point.  
>   
> The single-pass reset rule: maintain a running tank across a single forward pass; whenever it goes negative, reset the candidate start to the very next station and reset the tank to 0, continuing the scan.  
>   
> Checking overall feasibility: separately track the total gas minus total cost across the whole circuit; if this is negative, no starting point can ever work, regardless of the reset logic's result.  
>   
> The core idea: one pass, resetting the candidate start whenever the tank goes negative, combined with a global feasibility check.

Track a running tank and a running total across a single pass. Whenever tank goes negative, reset the candidate start to the next station and tank to 0. After the pass, return the candidate start if total >= 0, otherwise -1.

---

## 9. Optimized Solution

### Dry run for gas = [1, 2, 3, 4, 5], cost = [3, 4, 5, 1, 2]

| i | diff (gas-cost) | tank after | total after | Action |
|---|---|---|---|---|
| 0 | -2 | -2 | -2 | tank<0, reset start=1, tank=0 |
| 1 | -2 | -2 | -4 | tank<0, reset start=2, tank=0 |
| 2 | -2 | -2 | -6 | tank<0, reset start=3, tank=0 |
| 3 | 3 | 3 | -3 | ok |
| 4 | 3 | 6 | 0 | ok, total=0>=0, answer is start=3 |

![](../images/gas-station/1785426235907-648022336.png)

*A single pass with a reset rule finds the valid starting station directly*

**python**

```python
def can_complete_circuit(gas, cost):
    total = 0
    tank = 0
    start = 0
    for i in range(len(gas)):
        diff = gas[i] - cost[i]
        total += diff
        tank += diff
        if tank < 0:                        # this candidate start (and everything before) fails
            start = i + 1
            tank = 0
    return start if total >= 0 else -1
```

**java**

```java
public class Main {
    static int canCompleteCircuit(int[] gas, int[] cost) {
        int total = 0, tank = 0, start = 0;
        for (int i = 0; i < gas.length; i++) {
            int diff = gas[i] - cost[i];
            total += diff;
            tank += diff;
            if (tank < 0) {                     // this candidate start (and everything before) fails
                start = i + 1;
                tank = 0;
            }
        }
        return total >= 0 ? start : -1;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int canCompleteCircuit(vector<int>& gas, vector<int>& cost) {
    int total = 0, tank = 0, start = 0;
    for (int i = 0; i < (int)gas.size(); i++) {
        int diff = gas[i] - cost[i];
        total += diff;
        tank += diff;
        if (tank < 0) {                         // this candidate start (and everything before) fails
            start = i + 1;
            tank = 0;
        }
    }
    return total >= 0 ? start : -1;
}
```

### Why This Works

If the tank goes negative while starting from candidate station s and reaching station f, every station between s and f (inclusive) also fails as a starting point, since starting later within this range only means LESS accumulated surplus by the time station f is reached, making failure even more certain. Resetting the candidate to f+1 correctly skips all these guaranteed-invalid options in one step. Since the problem guarantees a unique valid answer whenever total gas is sufficient, the last candidate start surviving the full pass is exactly that answer.

> **Time and Space Complexity**
> 
> **Time:** O(n).  
> **Space:** O(1) extra.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Simulate from every starting station | O(n squared) | O(1) | Correct, but slower than necessary. |
| Single pass with reset rule | O(n) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Gas Station is a classic greedy problem demonstrating that a failed candidate invalidates an entire RANGE of other candidates at once, letting a single pass skip directly past them instead of retrying each individually.

### Common Mistakes

- Forgetting the separate global total check, which is what confirms a solution exists at all (the reset logic alone finds A candidate, but only the total check confirms its validity).
- Resetting only the start index without also resetting the tank to 0, corrupting subsequent calculations.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Total gas exactly equals total cost | A valid starting point still exists (the tank can hit exactly 0 without ever going negative). |
| Total gas is less than total cost | Correctly returns -1, since no starting point could ever work. |

### Interview Tips

Explicitly proving WHY a failed start invalidates every station up to the failure point (they would all run out at or before the same point) is the key greedy argument to state clearly before coding.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"circular route, find a feasible starting point"**, think: single pass, reset the candidate start whenever the running total goes negative.

### Interview Follow-up Questions

- How would you prove the uniqueness of the answer when a solution exists?
- How would this change if multiple valid starting points were possible and you needed to find all of them?

### Pattern Connections

- Any "circular feasibility with a reset rule on failure" problem, sharing this exact greedy technique.
- Kadane's Algorithm, sharing a similar "reset on going negative" running-sum mechanic, though applied to a linear (not circular) problem.

> **Complexity Summary**
> 
> Simulating from every starting station costs O(n squared) time; the single-pass reset approach costs O(n) time, both using O(1) space.

---

## 12. Final Summary

- **Pattern:** a single pass with a reset rule, since a failed candidate invalidates an entire contiguous range of other candidates at once.
- **Core Idea:** track a running tank; reset the candidate start to the next station whenever the tank goes negative; the global total confirms a solution exists.
- **Time:** O(n squared) for simulating every start, O(n) for the optimized single pass.
- **Space:** O(1) for both.
- **Most Important Observation:** a failed starting candidate also invalidates every station up to the point of failure, letting the search skip directly past them.
- **Interview Difficulty:** a classic, frequently asked greedy problem with an elegant single-pass solution.
- **One line memory trick:** reset the candidate start whenever the running tank goes negative; check the global total for overall feasibility.

---

# Practice in the code editor

## Problem

There are n gas stations along a circular route, where the amount of gas at the ith station is gas[i].

You have a car with an unlimited gas tank and it costs cost[i] of gas to travel from the ith station to its next (i + 1)th station. You begin the journey with an empty tank at one of the gas stations.

Given two integer arrays gas and cost, return the starting gas station's index if you can travel around the circuit once in the clockwise direction, otherwise return -1. If there exists a solution, it is guaranteed to be unique.

After station n - 1 the route continues to station 0. At each station you first add gas[i] to the tank and then spend cost[i] to drive to the next station; the tank may never become negative during the trip. If the total gas is less than the total cost, no start works.

Input format: the first line contains n. The second line contains the n values of gas separated by spaces. The third line contains the n values of cost separated by spaces.

Output format: print a single integer, the index of the starting station, or -1 if the circuit cannot be completed.

## Examples

**Example 1**

```
Input:  gas = [1,2,3,4,5], cost = [3,4,5,1,2]
Output: 3
```

Start at station 3 (index 3) and fill up with 4 units of gas. Your tank = 0 + 4 = 4. Travel to station 4. Your tank = 4 - 1 + 5 = 8. Travel to station 0. Your tank = 8 - 2 + 1 = 7. Travel to station 1. Your tank = 7 - 3 + 2 = 6. Travel to station 2. Your tank = 6 - 4 + 3 = 5. Travel to station 3. The cost is 5, and your gas is just enough to travel back to station 3. Therefore, return 3 as the starting index.
**Example 2**

```
Input:  gas = [2,3,4], cost = [3,4,3]
Output: -1
```

You cannot start at station 0 or 1, as there is not enough gas to travel to the next station. Start at station 2 and fill up with 4 units: tank = 4. Travel to station 0: tank = 4 - 3 + 2 = 3. Travel to station 1: tank = 3 - 3 + 3 = 3. You cannot travel back to station 2, as it requires 4 units of gas but you only have 3. So the circuit cannot be completed from any start.

## Constraints

- `n == gas.length == cost.length`
- `1 <= n <= 10^5`
- `0 <= gas[i], cost[i] <= 10^4`

## Hints

<details><summary>Hint 1</summary>

If total gas < total cost, no starting point works.

</details>

<details><summary>Hint 2</summary>

Track a running tank; reset the candidate start whenever it goes negative.

</details>

<details><summary>Hint 3</summary>

The final candidate start (if the total is non-negative) is the answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> gas(n), cost(n);
    for (int i = 0; i < n; i++) cin >> gas[i];
    for (int i = 0; i < n; i++) cin >> cost[i];

    // Write your solution here.
    // Print the starting station index, or -1.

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
        int[] gas = new int[n], cost = new int[n];
        for (int i = 0; i < n; i++) gas[i] = sc.nextInt();
        for (int i = 0; i < n; i++) cost[i] = sc.nextInt();

        // Write your solution here.
        // Print the starting station index, or -1.
    }
}

```

**python**

```python
def main():
    n = int(input())
    gas = list(map(int, input().split()))
    cost = list(map(int, input().split()))

    # Write your solution here.
    # Print the starting station index, or -1.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const gas = data[1].split(/\s+/).map(Number);
const cost = data[2].split(/\s+/).map(Number);

// Write your solution here.
// Print the starting station index, or -1.

```

## Sample test cases

**Test 1**

Input:

```
5
1 2 3 4 5
3 4 5 1 2
```

Expected output:

```
3
```

