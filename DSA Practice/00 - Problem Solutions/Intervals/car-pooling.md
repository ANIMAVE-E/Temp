# Car Pooling

Difficulty: **Intermediate** · Level 3 · 9 min read · Tags: prefix-sum, array · Category: Intervals

> Brute force to optimized: touching every location in a trip's range versus a difference array that marks only pickup and drop-off, checked with one sweep.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/car-pooling  
Code editor: https://algorithmxlr8.io/solve-dsa/car-pooling

## 1. Problem Statement

**Problem Summary:** A car has a given capacity, and only travels eastward. Given a list of trips, each [numPassengers, from, to], meaning numPassengers must be picked up at location from and dropped off at location to, return true if it is possible to pick up and drop off all passengers for every trip without the car ever exceeding capacity.

![](../images/car-pooling/1785405042824-891329229.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | trips (a list of [numPassengers, from, to] triples), capacity |
| Output | true if the car never exceeds capacity, false otherwise |
| Goal | Check every trip's effect without touching every location individually |
| Constraints | 1 <= trips.length <= 1000; 0 <= from < to <= 1000; 1 <= numPassengers <= 100 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Each trip adds passengers across a RANGE of locations | A difference array, identical to Range Addition and Corporate Flight Bookings |
| Only whether capacity is ever exceeded matters, not the count at every single point necessarily | One prefix-sum sweep after marking all trips, checking the running total against capacity |

---

## 3. Understand the Problem

This is Range Addition and Corporate Flight Bookings again: apply every trip's passenger count across its pickup-to-drop-off range, and check whether the running passenger count ever exceeds the car's capacity.

> **Analogy: Checking a Shuttle Never Overfills Between Stops**
> 
> Picture a shuttle van picking up and dropping off passengers at various stops along a route, and needing to confirm the van never has more passengers aboard than its seats allow, at any point between stops.

![](../images/car-pooling/1785405044692-17078707.png)

*Mark +passengers at pickup, -passengers at drop-off; a running sum gives the current count*

---

## 4. Understand with Examples

### Example: trips = [[2,1,5],[3,3,7]], capacity = 4

Between locations 3 and 5, both trips overlap, giving 2 + 3 = 5 passengers, exceeding the capacity of 4, so the answer is false.

### Example: trips = [[2,1,5],[3,3,7]], capacity = 5

The same overlap now totals exactly 5, which fits within the capacity of 5, so the answer is true.

---

## 5. How Should We Think?

Before applying every trip by touching each location in its range, notice this is exactly the difference array technique already used for Range Addition and Corporate Flight Bookings.

> 💡 **Building the Intuition**
> 
> Observation 1: Each trip increases the passenger count by numPassengers starting at from, and decreases it back down starting at to (where that trip's passengers have already been dropped off).  
>   
> Observation 2: Marking just those two points per trip, in a difference array, takes O(1) per trip instead of O(range length).  
>   
> Observation 3: A single left-to-right running sum over the difference array reconstructs the exact passenger count at every location.  
>   
> Observation 4: If that running count ever exceeds capacity at any point, the answer is false; otherwise, once every location has been checked, the answer is true.

This leads directly to marking each trip's two endpoints in a difference array, then sweeping once to check whether the running passenger count ever exceeds capacity.

---

## 6. Brute Force Solution

For every trip, add its passenger count directly to every location from pickup to drop-off, then check if any location ever exceeds capacity.

### Step by step algorithm

- Initialize a count array over every possible location.
- For every trip, add numPassengers to every location from "from" to "to minus 1".
- After all trips are applied, check whether any location's count exceeds capacity.

![](../images/car-pooling/1785405046257-179601169.png)

*Brute force flow: touch every location in a trip's range, for every trip*

**python**

```python
def car_pooling(trips, capacity):
    counts = [0] * 1001
    for num, start, end in trips:
        for loc in range(start, end):          # touch every location in the range
            counts[loc] += num
            if counts[loc] > capacity:
                return False
    return True
```

**java**

```java
public class Main {
    static boolean carPooling(int[][] trips, int capacity) {
        int[] counts = new int[1001];
        for (int[] trip : trips) {
            for (int loc = trip[1]; loc < trip[2]; loc++) {   // touch every location in the range
                counts[loc] += trip[0];
                if (counts[loc] > capacity) return false;
            }
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool carPooling(vector<vector<int>>& trips, int capacity) {
    vector<int> counts(1001, 0);
    for (auto& trip : trips) {
        for (int loc = trip[1]; loc < trip[2]; loc++) {       // touch every location in the range
            counts[loc] += trip[0];
            if (counts[loc] > capacity) return false;
        }
    }
    return true;
}
```

### Why the code is written this way

- Every location in a trip's range is updated directly and checked immediately.
- This guarantees correctness, but revisits many locations across overlapping trips, redoing work unnecessarily.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(trips.length times average trip range length), up to O(n times 1000) in the worst case.  
> **Space:** O(1000) for the counts array.

**Limitation:** exactly like Range Addition, touching every location in a trip's range is unnecessary; only the two boundaries actually matter.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why touching every location is wasteful: a trip only changes the passenger count's "rate" at exactly two points, where it starts, and where it ends (passengers dropped off).  
>   
> What can represent that instead: a difference array, where diff[from] += numPassengers marks the pickup, and diff[to] -= numPassengers marks the drop-off.  
>   
> How is the true passenger count recovered: one left-to-right running sum over the difference array, exactly as in Range Addition.  
>   
> The core idea: mark each trip's two boundaries in O(1), then sweep once, checking whether the running total ever exceeds capacity.

For every trip [numPassengers, from, to], add numPassengers to diff[from] and subtract numPassengers from diff[to]. Then sweep left to right, maintaining a running total; if it ever exceeds capacity, return false immediately, otherwise return true once the sweep completes.

---

## 9. Optimized Solution

![](../images/car-pooling/1785405047797-393132961.png)

*Optimized flow: mark trip endpoints in O(1), sweep once to check against capacity*

**python**

```python
def car_pooling(trips, capacity):
    diff = [0] * 1002
    for num, start, end in trips:
        diff[start] += num              # pickup begins here
        diff[end] -= num                 # drop-off ends it

    running = 0
    for change in diff:
        running += change                 # one sweep reconstructs the true passenger count
        if running > capacity:
            return False
    return True
```

**java**

```java
public class Main {
    static boolean carPooling(int[][] trips, int capacity) {
        int[] diff = new int[1002];
        for (int[] trip : trips) {
            diff[trip[1]] += trip[0];          // pickup begins here
            diff[trip[2]] -= trip[0];           // drop-off ends it
        }
        int running = 0;
        for (int change : diff) {
            running += change;                    // one sweep reconstructs the true passenger count
            if (running > capacity) return false;
        }
        return true;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool carPooling(vector<vector<int>>& trips, int capacity) {
    vector<int> diff(1002, 0);
    for (auto& trip : trips) {
        diff[trip[1]] += trip[0];                // pickup begins here
        diff[trip[2]] -= trip[0];                 // drop-off ends it
    }
    int running = 0;
    for (int change : diff) {
        running += change;                          // one sweep reconstructs the true passenger count
        if (running > capacity) return false;
    }
    return true;
}
```

### Why This Works

Marking +numPassengers at from and -numPassengers at to means a running sum swept left to right includes those passengers at every location from "from" up to (but not including) "to", exactly matching when they are aboard. Since every trip's marks add together independently, checking the running total against capacity at every point during one single sweep correctly detects any overflow.

> **Time and Space Complexity**
> 
> **Time:** O(trips.length plus max location), O(1) per trip to mark, plus one linear sweep.  
> **Space:** O(max location) for the difference array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (touch every location per trip) | O(trips.length times range length) | O(max location) | Correct, but slow with many or wide-ranging trips. |
| Optimized (difference array plus one sweep) | O(trips.length plus max location) | O(max location) | The expected answer, identical technique to Range Addition. |

---

## 11. Key Takeaways

Car Pooling is Range Addition wearing yet another name: mark each trip's pickup and drop-off as a difference array update, then sweep once to check whether the running passenger count ever exceeds capacity.

### Common Mistakes

- Placing the drop-off mark at "to" instead of realizing passengers are no longer aboard exactly AT location "to" (the range is pickup-inclusive, drop-off-exclusive).
- Checking capacity only at trip start/end points instead of during the full sweep, which could miss an overflow caused by overlapping trips elsewhere.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No trips at all | Always true, capacity is never exceeded. |
| A single trip exactly at capacity | Still true, since capacity is not EXCEEDED, only met. |

### Interview Tips

Immediately recognizing this as a difference-array range-update problem, the same as Range Addition and Corporate Flight Bookings, is the fastest path to a correct and efficient solution.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"does this remind you of another problem"**, think: this is Range Addition, checking a running total against a capacity threshold instead of just returning the final array.

### Interview Follow-up Questions

- How would you find the exact location where capacity is first exceeded, not just whether it happens?
- How would this change if trips could also be added or removed dynamically, one at a time, needing an answer after each change?

### Pattern Connections

- Range Addition and Corporate Flight Bookings, the same difference array technique.
- My Calendar III, a related sweep-line overlap-counting problem with a running maximum instead of a threshold check.

> **Complexity Summary**
> 
> The brute force runs in O(trips.length times range length) time; the optimized difference array approach runs in O(trips.length plus max location) time. Both use O(max location) space.

---

## 12. Final Summary

- **Pattern:** the difference array technique, identical to Range Addition, checking a running total against a threshold.
- **Core Idea:** mark each trip's pickup and drop-off in O(1), then sweep once, returning false the instant the running passenger count exceeds capacity.
- **Time:** O(trips.length times range length) for the brute force, O(trips.length plus max location) for the optimized approach.
- **Space:** O(max location) for both.
- **Most Important Observation:** this is exactly Range Addition, just checking the running total against a capacity threshold instead of returning the final array.
- **Interview Difficulty:** straightforward once recognized as a difference-array problem.
- **One line memory trick:** mark pickup and drop-off, sweep once, watch for overflow.

---

# Practice in the code editor

## Problem

There is a car with capacity empty seats. The vehicle only drives east (that is, it cannot turn around and drive west).

You are given the integer capacity and an array trips where trips[i] = [numPassengers_i, from_i, to_i] indicates that the i-th trip has numPassengers_i passengers and the locations to pick them up and drop them off are from_i and to_i respectively. The locations are given as the number of kilometers due east from the car's initial location.

Return true if it is possible to pick up and drop off all passengers for all the given trips, or false otherwise.

Notes:
- The passengers of a trip occupy seats from location from_i up to, but not including, location to_i. Passengers who are dropped off at a location free their seats before new passengers are picked up at that same location.
- The answer is false if at any location the number of passengers in the car would be greater than capacity.
- Trips may be given in any order.

Input format: the first line contains two integers, the number of trips t and capacity. Each of the next t lines contains three integers "numPassengers from to" describing one trip.

Output format: print true if every trip can be completed without exceeding capacity, otherwise print false.

## Examples

**Example 1**

```
Input:  trips = [[2,1,5],[3,3,7]], capacity = 4
Output: false
```

Between location 3 and location 5 both trips are in the car at the same time, which is 2 + 3 = 5 passengers. That is more than the capacity of 4, so the answer is false.
**Example 2**

```
Input:  trips = [[2,1,5],[3,3,7]], capacity = 5
Output: true
```

The busiest stretch is again between locations 3 and 5 with 5 passengers, which fits exactly into a capacity of 5. Every other point has fewer passengers, so all trips can be completed.

## Constraints

- `1 <= trips.length <= 1000`
- `trips[i].length == 3`
- `1 <= numPassengers_i <= 100`
- `0 <= from_i < to_i <= 1000`
- `1 <= capacity <= 10^5`

## Hints

<details><summary>Hint 1</summary>

This is Range Addition: mark +numPassengers at "from" and -numPassengers at "to" in a difference array.

</details>

<details><summary>Hint 2</summary>

A single prefix-sum sweep gives the passenger count at every location.

</details>

<details><summary>Hint 3</summary>

Return false the instant that running count exceeds capacity.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, capacity;
    cin >> n >> capacity;
    vector<array<int,3>> trips(n);
    for (auto& t : trips) cin >> t[0] >> t[1] >> t[2];

    // Write your solution here.
    // Print "true" if capacity is never exceeded, otherwise "false".

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), capacity = sc.nextInt();
        int[][] trips = new int[n][3];
        for (int i = 0; i < n; i++) {
            trips[i][0] = sc.nextInt();
            trips[i][1] = sc.nextInt();
            trips[i][2] = sc.nextInt();
        }

        // Write your solution here.
        // Print "true" if capacity is never exceeded, otherwise "false".
    }
}

```

**python**

```python
def main():
    n, capacity = map(int, input().split())
    trips = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print "true" if capacity is never exceeded, otherwise "false".


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, capacity] = data[0].split(/\s+/).map(Number);
const trips = [];
for (let i = 1; i <= n; i++) trips.push(data[i].split(/\s+/).map(Number));

// Write your solution here.
// Print "true" if capacity is never exceeded, otherwise "false".

```

## Sample test cases

**Test 1**

Input:

```
2 4
2 1 5
3 3 7
```

Expected output:

```
false
```
**Test 2**

Input:

```
2 5
2 1 5
3 3 7
```

Expected output:

```
true
```

