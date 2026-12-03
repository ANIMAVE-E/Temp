# Car Fleet

Difficulty: **Intermediate** · Level 2 · 9 min read · Tags: stack, sorting, arrays · Category: Stacks

> Simulating motion over time steps versus sorting and directly comparing each car's own arrival time.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/car-fleet  
Code editor: https://algorithmxlr8.io/solve-dsa/car-fleet

## 1. Problem Statement

**Problem Summary:** There are n cars heading to the same destination along a one lane road, each with a starting position and a constant speed. A car can never pass another car ahead of it, only catch up and then travel at that car's speed, forming a fleet. Return the number of distinct car fleets that will arrive at the destination.

![](../images/car-fleet/1786177432315-664358684.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | target, the destination position, and position and speed arrays for each car. |
| Output | An integer, the number of distinct fleets that arrive at the destination. |
| Constraint | Cars cannot pass each other, a faster car behind a slower one will catch up and then move at the slower car's speed. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Sorting by position combined with a monotonic comparison, processing cars from closest to the target backward, comparing arrival times. |
| Difficulty | Intermediate |
| Tags | Stack, Sorting, Arrays |
| Interview Focus | Realising that comparing the time each car alone would take to reach the target, processed from the front backward, directly determines fleet formation without needing to simulate motion. |

---

## 3. Understand the Problem

Since cars cannot pass each other, a faster car behind a slower one will eventually catch up and be forced to slow down to match it, merging into the same fleet. The question is how many separate groups of cars end up travelling together by the time they reach the destination.

> **Imagine several cars travelling toward the same destination on a road with no overtaking allowed. A faster car catches up to a slower car ahead of it and is forced to slow down, and from that point onward they travel together as one group. Counting how many separate groups exist by the time everyone reaches the destination is exactly this problem.**
> 
> Analogy: Cars Bunching Up Behind Slower Traffic On A Single Lane Road

![](../images/car-fleet/1786177433465-316563375.png)

*A faster car behind a slower one catches up and merges into one fleet moving at the slower speed*

---

## 4. Understand with Examples

### Example: target 12, cars at positions 10, 8, 0, 5, 3 with speeds 2, 4, 1, 1, 3

| Step | Result |
|---|---|
| Cars merge into separate fleets based on catching up before the target | 3 distinct fleets form |
| Answer | 3 |

### Example: a single car

| Step | Result |
|---|---|
| Only one car exists, trivially its own fleet | 1 fleet |

### Edge case: every car has the exact same speed

Since no car can ever catch up to another, every car forms its own separate fleet, so the answer equals the total number of cars.

---

## 5. How Should We Think?

Simulating the actual continuous motion of every car is possible but unnecessarily complex. Comparing how long each car alone would take to reach the target, processed in the right order, directly reveals fleet formation.

> 💡 **How Should We Think?**
> 
> Observation 1: A car's own time to reach the target, if travelling alone at its own speed, is simply the remaining distance divided by its speed.  
>   
> Observation 2: Sorting cars by their starting position, processing from the one closest to the target backward toward the one furthest away, means each car being considered can only ever catch up to cars already processed, never the other way around.  
>   
> Observation 3: A car forms a new, separate fleet only if its own time to reach the target is strictly greater than the time of the fleet directly ahead of it, since a longer time means it can never actually catch up to that fleet before the target.  
>   
> Observation 4: If a car's own time is less than or equal to the fleet ahead of it, it will catch up and merge into that same fleet, adopting that fleet's slower arrival time instead of its own.

![](../images/car-fleet/1786177434382-16067028.png)

*Processing from closest to target backward, a car joins the fleet ahead unless it would arrive later on its own*

Comparing each car's own standalone arrival time against the most recently formed fleet's time, processed from front to back, directly determines fleet formation without simulating any actual motion.

---

## 6. Brute Force Solution

Simulate the actual position of every car over small time steps, detecting whenever two cars' positions coincide, meaning they have merged into the same fleet.

### Step by step algorithm

- Advance time in small steps, updating every car's position based on its current speed.
- Whenever a faster car's position would pass a slower car ahead of it, cap it at the slower car's position and match its speed from that point onward.
- Continue until every car reaches the target, and count how many distinct speed groups exist at that point.

![](../images/car-fleet/1786177435182-335302711.png)

*Brute force, simulate the actual movement of every car step by step over time*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

// Conceptual brute force: simulate positions over small time steps, capping
// a car's position at the car ahead of it once it would otherwise pass. Slow
// and imprecise due to the choice of time step size.
int carFleetSimulation(int target, vector<int>& position, vector<int>& speed) {
    // ... step by step simulation over time omitted, imprecise and slow ...
    return -1;
}
```

**java**

```java
public class Main {
    // Conceptual brute force: simulate positions over small time steps, capping
    // a car's position at the car ahead of it once it would otherwise pass. Slow
    // and imprecise due to the choice of time step size.
    int carFleetSimulation(int target, int[] position, int[] speed) {
        // ... step by step simulation over time omitted, imprecise and slow ...
        return -1;
    }
}
```

**python**

```python
# Conceptual brute force: simulate positions over small time steps, capping
# a car's position at the car ahead of it once it would otherwise pass. Slow
# and imprecise due to the choice of time step size.
def car_fleet_simulation(target, position, speed):
    # ... step by step simulation over time omitted, imprecise and slow ...
    return -1
```

### Why the code is written this way

- Simulating actual positions directly mirrors the physical description of the problem, making the logic intuitive to state.
- Capping a car's position whenever it would pass the car ahead directly models the no passing rule.

---

## 7. Analyze the Brute Force

This can eventually detect every merge, if the time step used is fine enough and the simulation runs long enough for every car to reach the target.

> **Note**
> 
> **Time:** depends entirely on the chosen time step size and how far the target is, potentially very slow for precise results.  
> **Space:** O(n), for tracking every car's current position and speed.

**Limitation:** this approach is imprecise by nature, since a coarse time step could miss the exact moment of a merge, and a fine time step makes the simulation very slow.

---

## 8. Optimize the Solution

> 💡 **Why Comparing Arrival Times Directly Is Exact And Fast**
> 
> Why simulating continuous motion is unnecessary: whether a car merges into the fleet ahead of it can be determined directly by comparing its own standalone time to reach the target against that fleet's time, without ever tracking its exact position moment by moment.  
>   
> What changes: sort cars by position, process them from closest to the target backward, and directly compare each car's own arrival time against the most recently confirmed fleet's arrival time, forming a new fleet only when the current car's time is strictly greater.

Sort the cars by starting position in decreasing order, closest to the target first. Compute each car's own time to reach the target, distance divided by speed. Walk through the cars in this order, keeping track of the current fleet's time. A car with a time greater than the current fleet's time starts a new fleet and becomes the new current fleet time, otherwise it merges into the current fleet without changing that time.

---

## 9. Optimized Solution

Processing from the car closest to the target backward means every comparison only ever needs to look at the single most recently confirmed fleet, never the whole history of cars.

### Dry run for target 12, cars at positions 10, 8, 0, 5, 3, speeds 2, 4, 1, 1, 3, sorted by position descending

| Car Position | Own Time To Target | Action |
|---|---|---|
| 10 | 1 second | starts the first fleet, fleet time 1 |
| 8 | 1 second | not greater than fleet time 1, merges into that fleet |
| 5 | 7 seconds | greater than fleet time 1, starts a new fleet, fleet time 7 |
| 3 | 3 seconds | not greater than fleet time 7, merges into that fleet |
| 0 | 12 seconds | greater than fleet time 7, starts a new fleet |

![](../images/car-fleet/1786177435849-351088408.png)

*Comparing each car's own arrival time against the fleet ahead decides merging or a new fleet*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int carFleet(int target, vector<int>& position, vector<int>& speed) {
    int n = (int)position.size();
    vector<int> indices(n);
    iota(indices.begin(), indices.end(), 0);
    sort(indices.begin(), indices.end(), [&](int a, int b) { return position[a] > position[b]; });

    int fleets = 0;
    double currentFleetTime = 0;
    for (int idx : indices) {
        double timeToTarget = (double)(target - position[idx]) / speed[idx];
        if (timeToTarget > currentFleetTime) {
            fleets++;                          // this car cannot catch up, it starts a new fleet
            currentFleetTime = timeToTarget;
        }
    }
    return fleets;
}
```

**java**

```java
import java.util.*;

public class Main {
    int carFleet(int target, int[] position, int[] speed) {
        int n = position.length;
        Integer[] indices = new Integer[n];
        for (int i = 0; i < n; i++) indices[i] = i;
        Arrays.sort(indices, (a, b) -> position[b] - position[a]);

        int fleets = 0;
        double currentFleetTime = 0;
        for (int idx : indices) {
            double timeToTarget = (double) (target - position[idx]) / speed[idx];
            if (timeToTarget > currentFleetTime) {
                fleets++;                          // this car cannot catch up, it starts a new fleet
                currentFleetTime = timeToTarget;
            }
        }
        return fleets;
    }
}
```

**python**

```python
def car_fleet(target, position, speed):
    n = len(position)
    cars = sorted(range(n), key=lambda i: position[i], reverse=True)

    fleets = 0
    current_fleet_time = 0
    for idx in cars:
        time_to_target = (target - position[idx]) / speed[idx]
        if time_to_target > current_fleet_time:
            fleets += 1                       # this car cannot catch up, it starts a new fleet
            current_fleet_time = time_to_target

    return fleets
```

### Why This Works

Since cars cannot pass each other, a car further from the target can only ever merge with the fleet directly ahead of it, never skip past it to merge with something further along. Processing from the target backward and comparing each car's own standalone time against the current fleet's time exactly captures whether that car would catch up before reaching the target, since a smaller or equal time means it arrives at or before the fleet ahead, forcing a merge, while a strictly larger time means it genuinely cannot catch up in time, and forms its own new fleet.

> **Note**
> 
> **Time:** O of n log n, dominated by sorting the cars by position.  
> **Space:** O(n), for the sorted order of indices.

---

## 10. Complexity Comparison

![](../images/car-fleet/1786177436815-268199239.png)

*Comparing arrival times directly avoids simulating continuous motion over time entirely*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Simulate motion over time steps | imprecise, depends on step size | O(n) | Not recommended, both slow and potentially inaccurate. |
| Sort and compare arrival times | O of n log n | O(n) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a clean example of replacing a physical simulation with a direct mathematical comparison, using sorting and a single running value to represent the state of the most recent fleet.

### Common Mistakes

- Sorting by position in increasing order instead of decreasing order, which processes cars in the wrong direction for this specific comparison to work correctly.
- Using a strictly less than comparison instead of strictly greater than, inverting the logic for when a new fleet should form.
- Forgetting that a car merging into a fleet does not change that fleet's time, since the fleet always travels at the pace of whichever car is currently leading it.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Single car | Always exactly one fleet. |
| All cars already at the same position | They would need to be treated carefully, though this scenario is generally excluded by the problem's constraints on distinct positions. |
| Every car with a distinct, increasing speed as distance from target increases | Could result in every car forming its own separate fleet, or fewer, depending on exact values. |

### Interview Tips

Explain clearly why processing from the target backward is essential, since interviewers want to see the reasoning for why comparing against only the most recent fleet, not every earlier car, is sufficient.

> **Note**
> 
> If the interviewer asks **"why can a car only ever merge with the fleet directly ahead, never one further ahead"**, think: cars cannot pass each other, so a car catching up to the fleet directly ahead of it would be blocked there, never able to reach a fleet beyond that one.

### Interview Follow-up Questions

- How would you also return the actual grouping of cars into each fleet, not just the count?
- How would this change if cars could also decelerate or change speed over time?
- Can you solve this using an explicit stack instead of a single running fleet time variable?

### Pattern Connections

- Car Fleet II, a more advanced variant tracking collision times between every pair of adjacent cars over time.
- Any problem involving merging based on a monotonic comparison after sorting, a pattern also seen in interval merging and stock span style problems.

> **Note**
> 
> Brute force: imprecise time depending on simulation step size, O(n) space. Optimized: O of n log n time, O(n) space.

---

## 12. Final Summary

- **Pattern:** sort by position, then compare each car's own arrival time against the most recently formed fleet's time.
- **Core Idea:** a car merges into the fleet ahead of it if its own arrival time would not be later, otherwise it forms its own new fleet.
- **Time:** imprecise, simulation dependent for the brute force, O of n log n for the optimized version.
- **Space:** O(n) for both solutions.
- **Most Important Observation:** processing from the target backward means each comparison only ever needs the single most recent fleet's time, not the full history.
- **Interview Difficulty:** medium, the key insight is replacing simulation with a direct time comparison after sorting.
- **One line memory trick:** sort by position from the target backward, a strictly later own time means a brand new fleet.

---

# Practice in the code editor

## Problem

There are n cars at given miles away from the starting mile 0, traveling to reach the mile target.

You are given two integer arrays position and speed, both of length n, where position[i] is the starting mile of the i-th car and speed[i] is the speed of the i-th car in miles per hour.

A car cannot pass another car, but it can catch up and then travel next to it at the speed of the slower car.

A car fleet is a single car or a group of cars driving next to each other. The speed of the car fleet is the minimum speed of any car in the fleet.

If a car catches up to a car fleet exactly at the mile target, it will still be considered as part of the car fleet.

Return the number of car fleets that will arrive at the destination.

Notes:
- All starting positions are distinct and every car starts strictly before target.
- A car that would reach target sooner than the car directly ahead of it gets blocked and joins that car's fleet. A car that would arrive later than the fleet ahead of it forms a new fleet.

Input format: the first line contains target. The second line contains n. The third line contains the n positions separated by spaces, and the fourth line contains the n speeds separated by spaces, where the i-th speed belongs to the i-th position.

Output format: print a single integer, the number of car fleets that arrive at target.

## Examples

**Example 1**

```
Input:  target = 12, position = [10,8,0,5,3], speed = [2,4,1,1,3]
Output: 3
```

The cars starting at 10 (speed 2) and 8 (speed 4) become a fleet, meeting each other at 12, which is still counted as one fleet. The car starting at 0 (speed 1) does not catch up to any other car, so it is a fleet by itself. The cars starting at 5 (speed 1) and 3 (speed 3) become a fleet, meeting each other at mile 6. This fleet moves at speed 1 until it reaches target. In total 3 fleets arrive.
**Example 2**

```
Input:  target = 100, position = [0,2,4], speed = [4,2,1]
Output: 1
```

The cars starting at 0 (speed 4) and 2 (speed 2) become a fleet, meeting each other at mile 4. The fleet moves at speed 2. Then the fleet (speed 2) and the car starting at 4 (speed 1) become one fleet, meeting each other at mile 6. The fleet moves at speed 1 until it reaches target, so only 1 fleet arrives.
**Example 3**

```
Input:  target = 10, position = [3], speed = [3]
Output: 1
```

There is only one car, hence there is only one fleet.

## Constraints

- `n == position.length == speed.length`
- `1 <= n <= 10^5`
- `0 < target <= 10^6`
- `0 <= position[i] < target`
- `All the values of position are unique.`
- `0 < speed[i] <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Sort cars by starting position, closest to the target first.

</details>

<details><summary>Hint 2</summary>

Compute each car's arrival time if it drove alone.

</details>

<details><summary>Hint 3</summary>

A car joins the fleet ahead when its time is not larger than that fleet's time.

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
12
5
10 8 0 5 3
2 4 1 1 3
```

Expected output:

```
3
```

