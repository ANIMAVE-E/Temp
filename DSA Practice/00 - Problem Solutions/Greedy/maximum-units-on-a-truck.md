# Maximum Units on a Truck

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: greedy, sorting, array · Category: Greedy

> Brute force to optimized: trying every count combination versus sorting box types by units-per-box and greedily filling truck capacity.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/maximum-units-on-a-truck  
Code editor: https://algorithmxlr8.io/solve-dsa/maximum-units-on-a-truck

## 1. Problem Statement

**Problem Summary:** You have boxTypes, where boxTypes[i] = [numberOfBoxesi, numberOfUnitsPerBoxi]. You must put boxes on a truck with a maximum capacity of truckSize boxes (of any types combined). Return the MAXIMUM total number of units that can be put on the truck.

![](../images/maximum-units-on-a-truck/1785425931251-96664462.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | boxTypes (each [count, unitsPerBox]), truckSize (max number of boxes total) |
| Output | Maximum total units loadable |
| Goal | Maximize units by prioritizing the highest-value box types first |
| Constraints | 1 <= boxTypes.length <= 1000, 1 <= truckSize <= 10^6 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Maximize total value given a fixed CAPACITY (count of items), unlimited fractional flexibility" | A classic fractional-knapsack-style greedy: always take the highest-value-per-item type first |
| Every box of a given type has the same value (units per box) | Sorting by units-per-box descending and greedily filling is optimal |

---

## 3. Understand the Problem

Since the truck has a fixed capacity in NUMBER OF BOXES (not weight or volume), and every box counts the same toward this capacity regardless of type, the best strategy is to fill the truck with boxes from the type offering the MOST units per box first, then the next best, and so on, until the truck is full or all boxes are loaded.

> **Analogy: Filling a Limited Number of Shopping Bags with the Most Valuable Items**
> 
> Picture having room for only a fixed NUMBER of shopping bags (not a weight limit), and wanting to maximize total value, with each type of item worth a different fixed amount per bag. Filling your limited bag slots with the highest-value item type first, then the next best, and so on, clearly maximizes total value.

![](../images/maximum-units-on-a-truck/1785425932988-419529231.png)

*Sort box types by units per box descending, then greedily fill truck capacity starting with the best type*

---

## 4. Understand with Examples

### Example: boxTypes = [[1,3],[2,2],[3,1]], truckSize = 4

Result: 8. Prioritizing the 3-units-per-box type: take 1 box (3 units), then the 2-units-per-box type: take 2 boxes (4 units), reaching truckSize=3 boxes used, wait recompute: sorted by units desc: [1,3],[2,2],[3,1]; take 1 box of 3units=3, take 2 boxes of 2units=4, total 3 boxes used, 1 remaining capacity, take 1 box of 1unit=1; total=3+4+1=8.

---

## 5. How Should We Think?

Before trying every possible combination of box counts summing to truckSize, notice that since every box occupies exactly ONE unit of truck capacity regardless of type, always preferring the highest units-per-box type available is unambiguously optimal, no trade-off analysis needed beyond sorting.

> 💡 **Building the Intuition**
> 
> Observation 1: Truck capacity is measured strictly in NUMBER of boxes, so a box from any type "costs" exactly the same amount of capacity (1 slot).  
>   
> Observation 2: Given this, filling the truck with as many of the HIGHEST units-per-box type as possible, before moving to the next-best type, can never be beaten by any other allocation, since swapping a lower-value box for a higher-value one (when both cost the same capacity) always helps or ties.  
>   
> Observation 3: Sorting box types by units-per-box descending, then greedily taking min(available count, remaining truck capacity) from each type in order, directly implements this strategy.  
>   
> Observation 4: Stopping once truck capacity is exhausted (or all box types have been considered) correctly computes the maximum achievable total units.

This leads to sorting box types by units-per-box descending, then greedily filling truck capacity by taking as many boxes as possible from each type in that order, until the truck is full.

---

## 6. Brute Force Solution

Try every possible combination of box counts (one count per type, each between 0 and its available count) summing to at most truckSize, tracking the maximum total units.

### Step by step algorithm

- Recursively decide, for each box type, how many boxes of it to take (from 0 up to its available count).
- Track the running truck capacity used and total units accumulated.
- Once all types are decided, if capacity was not exceeded, compare the total units to the best found so far.

**python**

```python
def maximum_units_brute(box_types, truck_size):
    n = len(box_types)
    best = [0]

    def helper(i, remaining_capacity, total):
        if i == n or remaining_capacity == 0:
            best[0] = max(best[0], total)
            return
        count, units = box_types[i]
        for take in range(min(count, remaining_capacity) + 1):     # try every possible count
            helper(i + 1, remaining_capacity - take, total + take * units)

    helper(0, truck_size, 0)
    return best[0]
```

**java**

```java
// Conceptually: recursively try every possible count of boxes to take
// from each type (0 up to its available count, capped by remaining truck
// capacity), tracking the maximum total units across all valid choices.
// Correct, but explores an enormous number of combinations unnecessarily.
```

### Why the code is written this way

- Trying every possible count combination directly explores every valid loading, guaranteed correct.
- This costs an enormous number of combinations (product of possible counts per type), completely infeasible beyond tiny inputs.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** exponential (product of per-type choice counts).  
> **Space:** O(n) recursion depth.

**Limitation:** since every box costs the same capacity regardless of type, a simple greedy sort-and-fill strategy is provably optimal, achieving O(n log n) instead of exponential exploration.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why exploring every combination is unnecessary: because every box occupies exactly one truck slot regardless of its type, the problem reduces to "fill fixed slots with the highest-value items available," a textbook greedy scenario.  
>   
> The exchange argument: if any allocation uses a lower units-per-box type while a higher units-per-box type still has boxes available and truck capacity was used elsewhere on the lower type, swapping preserves or improves the total, since both boxes cost the same capacity.  
>   
> The greedy algorithm: sort box types by units-per-box descending; for each type in order, load min(available count, remaining truck capacity) boxes, accumulating their total units, until the truck is full.  
>   
> The core idea: sort once, then greedily fill in O(n log n) total.

Sort box types by units-per-box descending. For each type in order, take min(count, remaining truck capacity) boxes, adding their units to the total and reducing remaining capacity; stop once capacity reaches 0.

---

## 9. Optimized Solution

### Dry run for boxTypes = [[1,3],[2,2],[3,1]], truckSize = 4 (sorted by units desc: [1,3],[2,2],[3,1])

| Type | Take | Units added | Remaining capacity |
|---|---|---|---|
| [1,3] (1 box, 3 units each) | min(1,4)=1 | 3 | 3 |
| [2,2] (2 boxes, 2 units each) | min(2,3)=2 | 4 | 1 |
| [3,1] (3 boxes, 1 unit each) | min(3,1)=1 | 1 | 0 |

Total = 3+4+1 = 8.

![](../images/maximum-units-on-a-truck/1785425936022-750499252.png)

*Sort by units per box descending, then greedily fill remaining truck capacity*

**python**

```python
def maximum_units(box_types, truck_size):
    box_types.sort(key=lambda x: -x[1])                 # sort by units per box, descending
    total = 0
    for count, units in box_types:
        take = min(count, truck_size)
        total += take * units
        truck_size -= take
        if truck_size <= 0:
            break
    return total
```

**java**

```java
import java.util.*;

public class Main {
    static int maximumUnits(int[][] boxTypes, int truckSize) {
        Arrays.sort(boxTypes, (a, b) -> b[1] - a[1]);            // sort by units per box, descending
        int total = 0;
        for (int[] bt : boxTypes) {
            int take = Math.min(bt[0], truckSize);
            total += take * bt[1];
            truckSize -= take;
            if (truckSize <= 0) break;
        }
        return total;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int maximumUnits(vector<vector<int>>& boxTypes, int truckSize) {
    sort(boxTypes.begin(), boxTypes.end(), [](vector<int>& a, vector<int>& b) {
        return a[1] > b[1];                                        // sort by units per box, descending
    });
    int total = 0;
    for (auto& bt : boxTypes) {
        int take = min(bt[0], truckSize);
        total += take * bt[1];
        truckSize -= take;
        if (truckSize <= 0) break;
    }
    return total;
}
```

### Why This Works

Since every box, regardless of type, occupies exactly one unit of truck capacity, maximizing total units is equivalent to filling the fixed capacity with the highest "value per slot" items first. Any allocation that used a lower-value box while a higher-value box was still available and unused elsewhere could be improved by swapping them (both cost the same capacity), so the greedy sort-and-fill strategy is provably optimal.

> **Time and Space Complexity**
> 
> **Time:** O(n log n), dominated by the sort.  
> **Space:** O(1) extra (or O(n) if the sort is not in-place).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every count combination | exponential | O(n) recursion depth | Correct, but infeasible beyond tiny inputs. |
| Sort descending, greedy fill | O(n log n) | O(1) extra | The expected, efficient solution. |

---

## 11. Key Takeaways

Maximum Units on a Truck is a clean example of the fractional-knapsack-style greedy: when every item "costs" the same capacity regardless of type, always take the highest-value type first.

### Common Mistakes

- Sorting by total units (count times unitsPerBox) instead of units PER box, which would incorrectly prioritize types with many low-value boxes over fewer high-value ones.
- Forgetting to cap the take amount at the remaining truck capacity, potentially overloading the truck.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| truckSize exceeds the total number of boxes available across all types | Every single box is loaded, and the total is simply the sum of all units. |
| A single box type | Trivially loads min(count, truckSize) boxes of that type. |

### Interview Tips

Explicitly stating "since every box costs the same capacity, this is a fractional-knapsack-style greedy: sort by value per slot, fill greedily" ties this problem to a well-known broader technique.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"maximize value given a fixed COUNT capacity, where each item costs the same"**, think: sort by value per item descending, greedily fill.

### Interview Follow-up Questions

- How would this change if boxes had varying capacity costs (a true knapsack, not just a count limit)?
- How would you adapt this if you needed to report WHICH specific boxes were loaded, not just the total?

### Pattern Connections

- The Fractional Knapsack Problem, the general technique this problem is a clean special case of.
- Any "fill a fixed-count capacity with the highest-value items first" greedy problem.

> **Complexity Summary**
> 
> Trying every count combination costs exponential time; sorting descending and greedily filling costs O(n log n) time, both O(1) extra space, the standard efficient solution.

---

## 12. Final Summary

- **Pattern:** fractional-knapsack-style greedy, sorting by value per unit of capacity and filling greedily.
- **Core Idea:** sort box types by units per box descending; take as many boxes as possible from each type in order until truck capacity is exhausted.
- **Time:** exponential for trying every combination, O(n log n) for the optimized sort-and-fill.
- **Space:** O(n) recursion depth versus O(1) extra.
- **Most Important Observation:** since every box costs the same truck capacity, always preferring the highest-value type is unambiguously optimal.
- **Interview Difficulty:** an accessible fractional-knapsack-style greedy problem.
- **One line memory trick:** sort by units per box descending, greedily fill remaining capacity.

---

# Practice in the code editor

## Problem

You are assigned to put some amount of boxes onto one truck. You are given a 2D array boxTypes, where boxTypes[i] = [numberOfBoxes_i, numberOfUnitsPerBox_i]:
- numberOfBoxes_i is the number of boxes of type i.
- numberOfUnitsPerBox_i is the number of units in each box of the type i.

You are also given an integer truckSize, which is the maximum number of boxes that can be put on the truck. You can choose any boxes to put on the truck as long as the number of boxes does not exceed truckSize. You may take only some of the boxes of a type, and you do not have to fill the truck if there are not enough boxes.

Return the maximum total number of units that can be put on the truck.

Input format: the first line contains two integers n and truckSize, where n is the number of box types. Each of the next n lines contains two integers numberOfBoxes_i and numberOfUnitsPerBox_i.

Output format: print a single integer, the maximum total number of units that fit on the truck.

## Examples

**Example 1**

```
Input:  boxTypes = [[1,3],[2,2],[3,1]], truckSize = 4
Output: 8
```

There are:
- 1 box of the first type that contains 3 units.
- 2 boxes of the second type that contain 2 units each.
- 3 boxes of the third type that contain 1 unit each.
You can take all the boxes of the first and second types, and one box of the third type. The total number of units will be (1 * 3) + (2 * 2) + (1 * 1) = 8.
**Example 2**

```
Input:  boxTypes = [[5,10],[2,5],[4,7],[3,9]], truckSize = 10
Output: 91
```

Take the boxes with the most units first: all 5 boxes with 10 units (50), all 3 boxes with 9 units (27), and then 2 of the boxes with 7 units (14). That is 10 boxes and 50 + 27 + 14 = 91 units.

## Constraints

- `1 <= boxTypes.length <= 1000`
- `1 <= numberOfBoxes_i, numberOfUnitsPerBox_i <= 1000`
- `1 <= truckSize <= 10^6`

## Hints

<details><summary>Hint 1</summary>

Sort box types by units per box, descending.

</details>

<details><summary>Hint 2</summary>

Greedily take min(count, remaining capacity) boxes from each type in order.

</details>

<details><summary>Hint 3</summary>

Stop once truck capacity is exhausted.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n, truckSize;
    cin >> n >> truckSize;
    vector<vector<int>> boxTypes(n, vector<int>(2));
    for (int i = 0; i < n; i++) cin >> boxTypes[i][0] >> boxTypes[i][1];

    // Write your solution here.
    // Print the maximum total units.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int n = sc.nextInt(), truckSize = sc.nextInt();
        int[][] boxTypes = new int[n][2];
        for (int i = 0; i < n; i++) { boxTypes[i][0] = sc.nextInt(); boxTypes[i][1] = sc.nextInt(); }

        // Write your solution here.
        // Print the maximum total units.
    }
}

```

**python**

```python
def main():
    n, truck_size = map(int, input().split())
    box_types = [list(map(int, input().split())) for _ in range(n)]

    # Write your solution here.
    # Print the maximum total units.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [n, truckSize] = data[0].split(' ').map(Number);
const boxTypes = [];
for (let i = 0; i < n; i++) boxTypes.push(data[1 + i].split(/\s+/).map(Number));

// Write your solution here.
// Print the maximum total units.

```

## Sample test cases

**Test 1**

Input:

```
3 4
1 3
2 2
3 1
```

Expected output:

```
8
```

