# Water and Jug Problem

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: math, number theory, breadth first search · Category: Maths Geometry

> Brute force to optimized: a breadth first search over jug states versus Bezout's identity with a GCD.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/water-and-jug-problem  
Code editor: https://algorithmxlr8.io/solve-dsa/water-and-jug-problem

## 1. Problem Statement

**Problem Summary:** Two jugs hold up to x and y liters. Using fill, empty and pour operations, decide whether the total water in both jugs can be exactly target liters.

| Aspect | Detail |
|---|---|
| Input | Jug capacities x and y and the goal target, all between 1 and 1000 |
| Output | true if the total can be exactly target |
| Key Insight | Reachable totals are exactly the multiples of gcd(x, y) from 0 to x + y |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Fill, empty, pour" with fixed capacities | A state space search over (a, b) |
| Amounts built from two capacities | Bezout's identity and the GCD |
| Small limits but a clean math answer exists | Start with BFS, then derive the formula |

---

## 3. Understand the Problem

A state is the pair (a, b): the water in the first and second jug. From any state there are six moves: fill jug 1, fill jug 2, empty jug 1, empty jug 2, pour 1 into 2, pour 2 into 1. We start at (0, 0) and win if we ever reach a state with a + b == target. Since the jugs can hold at most x + y liters together, a larger target is impossible right away.

> **Analogy: Measuring With Two Rulers**
> 
> Imagine you only have a 3 cm stick and a 5 cm stick and no markings. By laying them forward and backward you can measure 5 - 3 = 2, 3 - 2 = 1 and then any whole number of centimeters. With a 2 cm and a 6 cm stick you can only ever measure even lengths. The gcd of the two lengths is the smallest unit you can measure.

---

## 4. Understand with Examples

### Example: x = 3, y = 5, target = 4

gcd(3, 5) = 1, so every total from 0 to 8 is reachable. 4 <= 8, so the answer is true. The Die Hard sequence above reaches (0, 4).

### Example: x = 2, y = 6, target = 5

gcd(2, 6) = 2. Every reachable total is even, and 5 is odd, so the answer is false.

---

## 5. How Should We Think?

> 💡 **Building the Intuition**
> 
> Observation 1: Every operation changes the amounts by adding or removing whole multiples of x and y, so both jugs always hold multiples of g = gcd(x, y).  
>   
> Observation 2: The total can never be more than x + y.  
>   
> Observation 3: Bezout's identity says g = a * x + b * y for some integers a and b, and repeatedly filling one jug and pouring it into the other realizes every multiple of g up to x + y.

So the answer is target <= x + y and target % gcd(x, y) == 0.

---

## 6. Brute Force Solution

Run a breadth first search from (0, 0) over states (a, b) with 0 <= a <= x and 0 <= b <= y. From each state try the six operations, push states not seen before, and return true as soon as a state with a + b == target appears.

**python**

```python
from collections import deque


def can_measure_water(x, y, target):
    if target > x + y:
        return False
    seen = {(0, 0)}
    queue = deque([(0, 0)])
    while queue:
        a, b = queue.popleft()
        if a + b == target:
            return True
        pour_ab = min(a, y - b)
        pour_ba = min(b, x - a)
        for state in ((x, b), (a, y), (0, b), (a, 0), (a - pour_ab, b + pour_ab), (a + pour_ba, b - pour_ba)):
            if state not in seen:
                seen.add(state)
                queue.append(state)
    return False
```

**java**

```java
import java.util.ArrayDeque;

class Solution {
    public boolean canMeasureWater(int x, int y, int target) {
        if (target > x + y) return false;
        boolean[][] seen = new boolean[x + 1][y + 1];
        ArrayDeque<int[]> queue = new ArrayDeque<>();
        seen[0][0] = true;
        queue.add(new int[]{0, 0});
        while (!queue.isEmpty()) {
            int[] cur = queue.poll();
            int a = cur[0], b = cur[1];
            if (a + b == target) return true;
            int pourAB = Math.min(a, y - b);
            int pourBA = Math.min(b, x - a);
            int[][] next = {{x, b}, {a, y}, {0, b}, {a, 0}, {a - pourAB, b + pourAB}, {a + pourBA, b - pourBA}};
            for (int[] s : next) {
                if (!seen[s[0]][s[1]]) {
                    seen[s[0]][s[1]] = true;
                    queue.add(s);
                }
            }
        }
        return false;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool canMeasureWater(int x, int y, int target) {
        if (target > x + y) return false;
        vector<vector<bool>> seen(x + 1, vector<bool>(y + 1, false));
        queue<pair<int, int>> q;
        seen[0][0] = true;
        q.push({0, 0});
        while (!q.empty()) {
            auto [a, b] = q.front();
            q.pop();
            if (a + b == target) return true;
            int pourAB = min(a, y - b);
            int pourBA = min(b, x - a);
            pair<int, int> next[6] = {{x, b}, {a, y}, {0, b}, {a, 0}, {a - pourAB, b + pourAB}, {a + pourBA, b - pourBA}};
            for (auto& s : next) {
                if (!seen[s.first][s.second]) {
                    seen[s.first][s.second] = true;
                    q.push(s);
                }
            }
        }
        return false;
    }
};
```

### Why the code is written this way

- A pour moves min(source amount, free space in the receiver) liters, which covers both stopping rules.
- The seen table makes every state enter the queue at most once.
- BFS explores every reachable state, so if target is reachable it will be found.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(x * y), one visit per state.  
> **Space:** O(x * y) for the seen table and the queue.

**Limitation:** it touches up to a million states for x = y = 1000 and grows with the product of the capacities, while a single GCD decides the answer.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Look at what the operations do to the amounts. Filling and emptying add or remove a whole x or y. Pouring moves water between jugs without changing the total, and the amounts left are differences of multiples of x and y. So both jugs, and the total, always stay multiples of g = gcd(x, y), and the total never exceeds x + y. Bezout's identity gives the other direction: g is an integer combination of x and y, and the fill and pour cycle reaches every multiple of g between 0 and x + y.

Two checks replace the search: target <= x + y and target is a multiple of gcd(x, y).

---

## 9. Optimized Solution

### Dry run for x = 3, y = 5, target = 4

| Step | Work | Result |
|---|---|---|
| Capacity check | 4 <= 3 + 5 = 8 | ok |
| gcd(5, 3) | 5 % 3 = 2 | pair (3, 2) |
| gcd(3, 2) | 3 % 2 = 1 | pair (2, 1) |
| gcd(2, 1) | 2 % 1 = 0 | g = 1 |
| Multiple check | 4 % 1 = 0 | true |

**python**

```python
from math import gcd


def can_measure_water(x, y, target):
    if target > x + y:
        return False
    return target % gcd(x, y) == 0
```

**java**

```java
class Solution {
    private int gcd(int a, int b) {
        return b == 0 ? a : gcd(b, a % b);
    }

    public boolean canMeasureWater(int x, int y, int target) {
        if (target > x + y) return false;
        return target % gcd(x, y) == 0;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class Solution {
public:
    bool canMeasureWater(int x, int y, int target) {
        if (target > x + y) return false;
        return target % gcd(x, y) == 0;
    }
};
```

### Why This Works

Necessity: every operation either adds or removes a full jug or moves water between jugs, so each jug always holds an integer combination of x and y, which is a multiple of g = gcd(x, y), and together they can never hold more than x + y. Sufficiency: Bezout's identity says g = a * x + b * y for some integers a and b. Repeatedly filling the x jug, pouring it into the y jug and emptying the y jug when full produces the amounts x, 2x, ... reduced modulo y, which cover every multiple of g below y; adding a full jug when needed covers every multiple of g up to x + y. So target is reachable exactly when both checks pass.

> **Time and Space Complexity**
> 
> **Time:** O(log(min(x, y))) for the GCD.  
> **Space:** O(1).

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| BFS over jug states | O(x * y) | O(x * y) | Good to explain the model first. |
| DFS over jug states | O(x * y) | O(x * y) | Same idea, recursion depth can be large. |
| Bezout's identity with a GCD | O(log(min(x, y))) | O(1) | Recommended. |

---

## 11. Key Takeaways

When a process can only add, subtract or transfer fixed amounts x and y, the reachable values are the multiples of gcd(x, y) within the physical limits. A BFS proves the model, and Bezout's identity turns it into one GCD.

### Common Mistakes

- Forgetting the target <= x + y check, so a target of 12 with jugs 1 and 1 wrongly returns true.
- Checking target % x == 0 or target % y == 0 instead of using the GCD.
- Writing a pour that moves the whole source jug even when the receiver overflows.
- Running DFS recursively over a million states and overflowing the stack.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| target == x + y | true, fill both jugs. |
| target equals x or y | true, fill one jug. |
| target > x + y | false, there is not enough room. |
| gcd(x, y) does not divide target | false, as in x = 2, y = 6, target = 5. |

### Interview Tips

Start with the state space model and BFS, because it is easy to justify. Then point out the invariant that everything stays a multiple of gcd(x, y) and finish with Bezout's identity. Interviewers like seeing both views.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"return the sequence of moves"**, think: keep the BFS and store a parent pointer for each state, then walk back from the first state whose total is target.

### Interview Follow-up Questions

- How would you return the shortest sequence of operations?
- What if the target had to be in one jug, not the total?
- How does the answer change with three or more jugs?

### Pattern Connections

- Find Greatest Common Divisor of Array (Euclid's algorithm).
- Open the Lock (BFS over a state space).
- X of a Kind in a Deck of Cards (GCD of several values).

> **Complexity Summary**
> 
> BFS over states is O(x * y) time and space; the GCD test is O(log(min(x, y))) time and O(1) space.

---

## 12. Final Summary

- **Pattern:** number theory, Bezout's identity.
- **Check 1:** target <= x + y.
- **Check 2:** target % gcd(x, y) == 0.
- **Time:** O(log(min(x, y))); **Space:** O(1).

---

# Practice in the code editor

## Problem

You are given two jugs with capacities x liters and y liters. You have an infinite water supply. Return whether the total amount of water in both jugs may reach target using the following operations:
- Fill either jug completely with water.
- Completely empty either jug.
- Pour water from one jug into another until the receiving jug is full, or the transferring jug is empty.

Input format: one line with three integers x, y and target.

Output format: print true if the total amount of water in both jugs can be exactly target, otherwise false.

## Examples

**Example 1**

```
Input:  x = 3, y = 5, target = 4
Output: true
```

Follow these steps to reach a total of 4 liters:
1. Fill the 5 liter jug (0, 5).
2. Pour from the 5 liter jug into the 3 liter jug, leaving 2 liters (3, 2).
3. Empty the 3 liter jug (0, 2).
4. Transfer the 2 liters from the 5 liter jug to the 3 liter jug (2, 0).
5. Fill the 5 liter jug again (2, 5).
6. Pour from the 5 liter jug into the 3 liter jug until the 3 liter jug is full. This leaves 4 liters in the 5 liter jug (3, 4).
7. Empty the 3 liter jug. Now, you have exactly 4 liters in the 5 liter jug (0, 4).
Reference: The Die Hard example.
**Example 2**

```
Input:  x = 2, y = 6, target = 5
Output: false
```

Both capacities are even, so every reachable amount in each jug is even and a total of 5 liters is impossible.
**Example 3**

```
Input:  x = 1, y = 2, target = 3
Output: true
```

Fill both jugs. The total amount of water in both jugs is equal to 3 now.

## Constraints

- `1 <= x, y, target <= 10^3`

## Hints

<details><summary>Hint 1</summary>

Model the contents of the two jugs as a state (a, b) and explore all states reachable with the six operations.

</details>

<details><summary>Hint 2</summary>

Every operation keeps both amounts multiples of gcd(x, y), and the total can never exceed x + y.

</details>

<details><summary>Hint 3</summary>

By Bezout's identity every multiple of gcd(x, y) from 0 to x + y is reachable, so check target <= x + y and target % gcd(x, y) == 0.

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
3 5 4
```

Expected output:

```
true
```
**Test 2**

Input:

```
2 6 5
```

Expected output:

```
false
```
**Test 3**

Input:

```
1 2 3
```

Expected output:

```
true
```

