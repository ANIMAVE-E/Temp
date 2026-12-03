# Design Parking System

Difficulty: **Beginner** · Level 4 · 8 min read · Tags: design, array, simulation · Category: Data Structure Design

> Brute force to optimized: tracking individual parked cars in lists versus three simple integer counters.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-parking-system  
Code editor: https://algorithmxlr8.io/solve-dsa/design-parking-system

## 1. Problem Statement

**Problem Summary:** Design a parking system for a parking lot with three sizes of spots: big, medium, and small, each with a fixed number of slots. Implement addCar(carType), which returns true and parks the car if a slot of the matching type is available, or false if not, given carType 1 for big, 2 for medium, 3 for small.

![](../images/design-parking-system/1785417639378-591683492.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | Constructor: big, medium, small slot counts. Then a sequence of addCar(carType) calls |
| Output | true if the car is parked, false if that type is full |
| Goal | Track available slots per car type with O(1) operations |
| Constraints | 0 <= big, medium, small <= 1000, at most 1000 calls to addCar |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| Three independent, fixed-capacity categories being tracked | A simple counter per category, decremented on use |
| "Is there room, and if so, take it" repeated queries | O(1) check-and-decrement, no need for any complex structure |

---

## 3. Understand the Problem

Each car type has its own independent slot pool. Parking a car of a given type only affects that type's remaining slot count, and the only thing that matters is whether at least one slot of the matching type remains, not which specific slot it is.

> **Analogy: Three Separate Ticket Counters with Limited Seats**
> 
> Picture three separate ticket counters (one each for big, medium, and small vehicles), each starting with a fixed number of seats. Selling a ticket at one counter has no effect on the other two, and the counter simply refuses once its own seats run out.

![](../images/design-parking-system/1785417641132-922763127.png)

*Three independent counters, one per car type, is all that is needed*

---

## 4. Understand with Examples

### Example: big=1, medium=1, small=0, addCar calls = [1, 2, 3, 1]

| Call | Result | Explanation |
|---|---|---|
| addCar(1) | true | Big slot available, parked, 0 big slots remain |
| addCar(2) | true | Medium slot available, parked, 0 medium slots remain |
| addCar(3) | false | No small slots exist (small=0), rejected |
| addCar(1) | false | No big slots remain, rejected |

---

## 5. How Should We Think?

Before considering any list or set to track individual parked cars, notice the ONLY thing that ever matters is how many slots of each type remain, which is fully captured by three simple integer counters.

> 💡 **Building the Intuition**
> 
> Observation 1: The specific identity of a parked car is never asked about, only whether a slot of a given type is available right now.  
>   
> Observation 2: This means the exact count of remaining slots per type is a complete and sufficient representation of the system's state.  
>   
> Observation 3: addCar(carType) becomes simply: check if the counter for that type is greater than zero; if so, decrement it and return true; otherwise return false.  
>   
> Observation 4: No slot needs to ever be "freed" in this version of the problem (no removeCar operation), so the counters only ever decrease.

This leads to maintaining three simple integer counters, one per car type, checked and decremented directly in O(1) per addCar call.

---

## 6. Brute Force Solution

Maintain a list of parked cars for each type, and check the list's length against the type's capacity before adding a new entry.

### Step by step algorithm

- Maintain three lists, one per car type, each recording every car parked there.
- On addCar(carType), check whether the corresponding list's length is less than its capacity.
- If there is room, append a new entry to that list and return true; otherwise return false.

**python**

```python
class ParkingSystemBrute:
    def __init__(self, big, medium, small):
        self.capacity = {1: big, 2: medium, 3: small}
        self.parked = {1: [], 2: [], 3: []}          # list per type, tracking individual cars

    def add_car(self, car_type):
        if len(self.parked[car_type]) < self.capacity[car_type]:
            self.parked[car_type].append(True)        # just a placeholder entry
            return True
        return False
```

**java**

```java
import java.util.*;

class ParkingSystemBrute {
    Map<Integer, Integer> capacity = new HashMap<>();
    Map<Integer, List<Boolean>> parked = new HashMap<>();

    ParkingSystemBrute(int big, int medium, int small) {
        capacity.put(1, big); capacity.put(2, medium); capacity.put(3, small);
        parked.put(1, new ArrayList<>()); parked.put(2, new ArrayList<>()); parked.put(3, new ArrayList<>());
    }

    boolean addCar(int carType) {
        if (parked.get(carType).size() < capacity.get(carType)) {
            parked.get(carType).add(true);               // just a placeholder entry
            return true;
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class ParkingSystemBrute {
public:
    int capacity[4];
    vector<int> parked[4];

    ParkingSystemBrute(int big, int medium, int small) {
        capacity[1] = big; capacity[2] = medium; capacity[3] = small;
    }

    bool addCar(int carType) {
        if ((int)parked[carType].size() < capacity[carType]) {
            parked[carType].push_back(1);                // just a placeholder entry
            return true;
        }
        return false;
    }
};
```

### Why the code is written this way

- Tracking individual parked cars in a list directly mirrors a literal mental model of "cars in a lot."
- This uses O(total cars parked) space and O(1) amortized time per call, but the list itself is unnecessary since car identities are never queried.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(1) per addCar call (list append and length check).  
> **Space:** O(total cars parked over the system's lifetime).

**Limitation:** storing individual car entries wastes memory, since only the COUNT of remaining slots per type is ever needed; three simple counters achieve the same correctness in O(1) space per type.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why storing individual entries is unnecessary: addCar never needs to know WHICH cars are parked, only whether room remains for a given type.  
>   
> The direct simplification: replace each type's list with a single integer counter, initialized to that type's capacity, and decrement it whenever a car of that type is successfully parked.  
>   
> The check-and-decrement logic: addCar(carType) simply checks if the counter is greater than zero; if so, decrement and return true, otherwise return false.  
>   
> The core idea: three plain integer counters fully capture everything the problem ever asks about.

Maintain three integers (one per car type), each initialized to that type's slot count. addCar checks if the matching counter is positive; if so, decrement it and return true, otherwise return false.

---

## 9. Optimized Solution

### Dry run for big=1, medium=1, small=0

| Call | Counters before (big,medium,small) | Result | Counters after |
|---|---|---|---|
| addCar(1) | (1,1,0) | true | (0,1,0) |
| addCar(2) | (0,1,0) | true | (0,0,0) |
| addCar(3) | (0,0,0) | false (small=0) | (0,0,0) |

![](../images/design-parking-system/1785417644136-453700441.png)

*Three plain integer counters, checked and decremented in O(1) per call*

**python**

```python
class ParkingSystem:
    def __init__(self, big, medium, small):
        self.slots = [0, big, medium, small]           # index by carType directly

    def add_car(self, car_type):
        if self.slots[car_type] > 0:
            self.slots[car_type] -= 1                    # O(1) check-and-decrement
            return True
        return False
```

**java**

```java
class ParkingSystem {
    int[] slots;

    ParkingSystem(int big, int medium, int small) {
        slots = new int[]{0, big, medium, small};        // index by carType directly
    }

    boolean addCar(int carType) {
        if (slots[carType] > 0) {
            slots[carType]--;                              // O(1) check-and-decrement
            return true;
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class ParkingSystem {
public:
    int slots[4];

    ParkingSystem(int big, int medium, int small) {
        slots[1] = big; slots[2] = medium; slots[3] = small;   // index by carType directly
    }

    bool addCar(int carType) {
        if (slots[carType] > 0) {
            slots[carType]--;                                    // O(1) check-and-decrement
            return true;
        }
        return false;
    }
};
```

### Why This Works

Since the only question ever asked is "is a slot of this type available," and the only action ever taken is "occupy one such slot," a plain integer count per type fully and correctly captures the system's entire state, with no need to track individual car identities at all.

> **Time and Space Complexity**
> 
> **Time:** O(1) per addCar call.  
> **Space:** O(1), just three integers.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| List per car type, tracking individual entries | O(1) per call | O(total cars parked) | Correct, but wastes memory unnecessarily. |
| Three integer counters | O(1) per call | O(1) | The expected, minimal, and most efficient solution. |

---

## 11. Key Takeaways

Design Parking System is a clean example of recognizing that a problem only cares about AGGREGATE counts, not individual entity identities, letting a much simpler counter-based design replace a naive list-based one.

### Common Mistakes

- Using a 0-indexed array without accounting for carType values starting at 1, causing an off-by-one indexing error.
- Overcomplicating the design with unnecessary tracking structures when simple counters fully suffice.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| A car type initialized with 0 slots | Every addCar call for that type immediately returns false. |
| Many consecutive addCar calls for the same type | Each succeeds until the counter reaches zero, then all subsequent calls for that type fail. |

### Interview Tips

Recognizing quickly that "only counts matter here, not identities" and proposing the minimal counter-based design upfront demonstrates good judgment about appropriate solution complexity.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"track availability across a few fixed categories"**, think: simple integer counters, one per category, checked and decremented in O(1).

### Interview Follow-up Questions

- How would you add a removeCar operation to free up a slot?
- How would this design change if there were many more categories, or categories added dynamically?

### Pattern Connections

- Any "track remaining capacity across a small, fixed set of categories" design problem.
- Design HashSet and similar minimal-state design problems that reward recognizing the simplest sufficient representation.

> **Complexity Summary**
> 
> Both approaches run in O(1) time per call; the counter-based approach uses O(1) space versus O(total cars parked) for the list-based approach, making it strictly better here.

---

## 12. Final Summary

- **Pattern:** represent state with the minimal sufficient aggregate (counters), not individual entity tracking.
- **Core Idea:** maintain one integer counter per car type; addCar checks and decrements it directly in O(1).
- **Time:** O(1) per call for both approaches.
- **Space:** O(total cars parked) for the list-based approach, O(1) for the counter-based approach.
- **Most Important Observation:** since car identities are never queried, only counts matter, making simple counters the correct minimal design.
- **Interview Difficulty:** an accessible, beginner-friendly design problem about choosing the right level of abstraction.
- **One line memory trick:** three counters, check and decrement.

---

# Practice in the code editor

## Problem

Design a parking system for a parking lot. The parking lot has three kinds of parking spaces: big, medium, and small, with a fixed number of slots for each size.

Implement the ParkingSystem class:
- ParkingSystem(int big, int medium, int small) Initializes object of the ParkingSystem class. The number of slots for each parking space are given as part of the constructor.
- bool addCar(int carType) Checks whether there is a parking space of carType for the car that wants to get into the parking lot. carType can be of three kinds: big, medium, or small, which are represented by 1, 2, and 3 respectively. A car can only park in a parking space of its carType. If there is no space available, return false, else park the car in that size space and return true.

Cars never leave once parked, so every successful addCar uses up one slot of that size for good. A car never takes a slot of a different size, even if that slot is free.

Input format: the first line contains three integers big, medium and small. The second line contains q, the number of addCar calls. The third line contains the q car types (1, 2 or 3) separated by spaces, in call order.

Output format: print the result of every addCar call (true or false) on its own line, in order.

## Examples

**Example 1**

```
Input:  big = 1, medium = 1, small = 0, carTypes = [1,2,3,1]
Output: [true,true,false,false]
```

addCar(1) returns true because there is 1 available slot for a big car. addCar(2) returns true because there is 1 available slot for a medium car. addCar(3) returns false because there is no available slot for a small car. addCar(1) returns false because there is no available slot for a big car. It is already occupied.

## Constraints

- `0 <= big, medium, small <= 1000`
- `carType is 1, 2, or 3`
- `At most 1000 calls will be made to addCar`

## Hints

<details><summary>Hint 1</summary>

Use one integer counter per car type.

</details>

<details><summary>Hint 2</summary>

addCar checks if the matching counter is positive.

</details>

<details><summary>Hint 3</summary>

If so, decrement it and return true; otherwise return false.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int big, medium, small;
    cin >> big >> medium >> small;
    int q;
    cin >> q;
    vector<int> cars(q);
    for (int i = 0; i < q; i++) cin >> cars[i];

    // Write your solution here.
    // Print the result of each addCar call on its own line.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int big = sc.nextInt(), medium = sc.nextInt(), small = sc.nextInt();
        int q = sc.nextInt();
        int[] cars = new int[q];
        for (int i = 0; i < q; i++) cars[i] = sc.nextInt();

        // Write your solution here.
        // Print the result of each addCar call on its own line.
    }
}

```

**python**

```python
def main():
    big, medium, small = map(int, input().split())
    q = int(input())
    cars = list(map(int, input().split())) if q > 0 else []

    # Write your solution here.
    # Print the result of each addCar call on its own line.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [big, medium, small] = data[0].split(' ').map(Number);
const q = parseInt(data[1]);
const cars = q > 0 ? data[2].split(/\s+/).map(Number) : [];

// Write your solution here.
// Print the result of each addCar call on its own line.

```

## Sample test cases

**Test 1**

Input:

```
1 1 0
4
1 2 3 1
```

Expected output:

```
true
true
false
false
```

