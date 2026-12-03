# Asteroid Collision

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: stacks · Category: Stacks

> Brute force to optimized: repeatedly rescanning and resolving collisions versus a single stack-based pass with cascading resolution.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/asteroid-collision  
Code editor: https://algorithmxlr8.io/solve-dsa/asteroid-collision

## 1. Problem Statement

We are given an array asteroids of integers representing asteroids in a row. For each asteroid, the ABSOLUTE VALUE represents its size, and the SIGN represents its direction (positive means moving right, negative means moving left). Each asteroid moves at the same speed. Find out the state of the asteroids after all collisions: two asteroids moving in the same direction never meet; when two meet, the smaller one explodes (if both are the same size, both explode).

![](../images/asteroid-collision/1785051944864-642606567.png)

*A stack of surviving right-moving asteroids naturally models collisions: a new left-mover only ever collides with whatever is currently on top*

| Aspect | Detail |
|---|---|
| Input | An array of non-zero integers, each representing an asteroid's size (absolute value) and direction (sign) |
| Output | The array of surviving asteroids after all collisions have resolved |
| Goal | Correctly simulate every collision (including chains of multiple collisions) in a single linear pass |
| Constraints | 2 <= asteroids.length <= 10^4; -1000 <= asteroids[i] <= 1000; asteroids[i] != 0 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A NEW element can only collide with the MOST RECENTLY surviving element (moving toward it) | A stack naturally represents "the most recently surviving right-mover," which is exactly what a new left-mover needs to check against |
| A single collision can trigger a CHAIN of further collisions (destroying multiple stack entries) | A while loop (not a single if) that keeps resolving collisions against the stack's top as long as the current asteroid survives |

---

## 3. Understand the Problem

Only a RIGHT-moving asteroid followed (later in the array) by a LEFT-moving asteroid can ever collide, since same-direction asteroids never catch up to each other, and a left-mover followed by a right-mover are moving AWAY from each other. Whenever a collision happens, the smaller asteroid is destroyed (or both, if equal size), and this can cascade if the surviving asteroid then collides with yet another one behind it.

> **Analogy: Bumper Cars Only Ever Colliding Head-On**
> 
> Imagine bumper cars in a single row, where cars moving RIGHT can only ever be hit from behind by a car moving LEFT that catches up to them (or rather, moves toward them from the right side). Whenever a car heading left encounters a car (or several, in sequence) still heading right, they collide, and the smaller car is knocked out, exactly like an elimination bracket, potentially eliminating several right-moving cars in a row if the left-moving car is big enough to survive each collision.

![](../images/asteroid-collision/1785051947128-587656913.png)

*A new left-moving asteroid repeatedly collides with the stack's top (a surviving right-mover) until either it explodes, ties, or survives past everything smaller*

---

## 4. Understand with Examples

### Example: asteroids = [5,10,-5]

| Step | Stack after | Why |
|---|---|---|
| 5 (right-moving): push | [5] | No collision possible yet (nothing to its left is moving right toward it) |
| 10 (right-moving): push | [5,10] | Same direction as 5, no collision |
| -5 (left-moving): collides with top (10) | [5,10] | 10 > 5 (the left-mover's size), so 10 survives and -5 explodes |
| Answer | [5,10] | The surviving asteroids, in order |

### Example: asteroids = [10,2,-5]

| Step | Stack after | Why |
|---|---|---|
| 10, then 2 (both right-moving): push both | [10,2] | Same direction, no collisions yet |
| -5 (left-moving): collides with top (2) | [10] | 2 < 5, so 2 explodes; continue checking against the NEW top |
| Still -5: collides with the new top (10) | [10] | 10 > 5, so 10 survives and -5 explodes; the chain stops here |
| Answer | [10] | Only the largest right-mover survives the chain of collisions |

---

## 5. How Should We Think?

Before simulating collisions by repeatedly scanning the array for adjacent colliding pairs (awkward and inefficient), notice that a stack of surviving right-movers naturally represents exactly "what a new left-mover could collide with," resolving even chains of collisions in a single forward pass.

> 💡 **Building the Intuition**
> 
> Observation 1: Only a right-moving asteroid can ever be "caught up to" by a later left-moving one; same-direction pairs and left-then-right pairs never collide at all.  
>   
> Observation 2: Walking through the asteroids left to right, maintaining a stack of surviving right-movers: a new RIGHT-mover simply gets pushed (nothing to collide with yet).  
>   
> Observation 3: A new LEFT-mover must be checked against the stack's CURRENT TOP (the most recently surviving right-mover): if the top is smaller, it explodes and the check REPEATS against whatever is now exposed as the new top (a potential CHAIN of collisions); if equal, both explode; if the top is bigger, the new left-mover explodes and nothing further happens.  
>   
> Observation 4: This repeating collision check (a while loop, not a single comparison) is exactly what correctly resolves chains of multiple collisions triggered by one incoming left-mover.

This is a direct stack-based simulation: a stack of surviving right-movers, with each new left-mover repeatedly resolving collisions against the stack's top until either it explodes, ties, or survives.

---

## 6. Brute Force Solution

Repeatedly scan the array for the first adjacent pair where a right-mover is immediately followed by a left-mover, resolve that single collision, and restart scanning (since a resolved collision can create a new adjacent colliding pair).

### Step by step algorithm

- Scan for the first position where a positive value is immediately followed by a negative value.
- Resolve that collision (removing the smaller, or both if equal), then step back one position (since the newly adjacent pair might ALSO collide) and continue scanning from there.

**python**

```python
def asteroid_collision(asteroids):
    asteroids = list(asteroids)
    i = 0
    while i < len(asteroids) - 1:
        a, b = asteroids[i], asteroids[i + 1]
        if a > 0 and b < 0:                                                 # ONLY a right-mover immediately followed by a left-mover can collide
            if a < -b:
                del asteroids[i]                                           # the right-mover explodes
                i = max(i - 1, 0)                                          # step back: the newly adjacent pair might ALSO collide
            elif a == -b:
                del asteroids[i:i + 2]                                     # both explode
                i = max(i - 1, 0)
            else:
                del asteroids[i + 1]                                       # the left-mover explodes
                i = max(i - 1, 0)
        else:
            i += 1
    return asteroids


if __name__ == "__main__":
    print(asteroid_collision([10, 2, -5]))
```

**java**

```java
import java.util.*;

public class Main {
    List<Integer> asteroidCollision(List<Integer> asteroids) {
        List<Integer> result = new ArrayList<>(asteroids);
        int i = 0;
        while (i < result.size() - 1) {
            int a = result.get(i), b = result.get(i + 1);
            if (a > 0 && b < 0) {                                                   // ONLY a right-mover immediately followed by a left-mover can collide
                if (a < -b) {
                    result.remove(i);                                                  // the right-mover explodes
                    i = Math.max(i - 1, 0);                                            // step back: the newly adjacent pair might ALSO collide
                } else if (a == -b) {
                    result.remove(i + 1);
                    result.remove(i);                                                  // both explode
                    i = Math.max(i - 1, 0);
                } else {
                    result.remove(i + 1);                                              // the left-mover explodes
                    i = Math.max(i - 1, 0);
                }
            } else {
                i++;
            }
        }
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        List<Integer> asteroids = new ArrayList<>(Arrays.asList(10, 2, -5));
        System.out.println(solution.asteroidCollision(asteroids));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> asteroidCollision(vector<int> asteroids) {
    int i = 0;
    while (i < (int)asteroids.size() - 1) {
        int a = asteroids[i], b = asteroids[i + 1];
        if (a > 0 && b < 0) {                                                       // ONLY a right-mover immediately followed by a left-mover can collide
            if (a < -b) {
                asteroids.erase(asteroids.begin() + i);                                // the right-mover explodes
                i = max(i - 1, 0);                                                     // step back: the newly adjacent pair might ALSO collide
            } else if (a == -b) {
                asteroids.erase(asteroids.begin() + i, asteroids.begin() + i + 2);          // both explode
                i = max(i - 1, 0);
            } else {
                asteroids.erase(asteroids.begin() + i + 1);                                // the left-mover explodes
                i = max(i - 1, 0);
            }
        } else {
            i++;
        }
    }
    return asteroids;
}

int main() {
    vector<int> asteroids = {10, 2, -5};
    vector<int> result = asteroidCollision(asteroids);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

### Why the code is written this way

- Restarting the check one position back after each resolved collision correctly handles chains, since a newly exposed pair might also collide.
- This directly mirrors the collision rules, but requires potentially many rescans and expensive list modifications (removals from the middle of the array).

---

## 7. Analyze the Brute Force

Correctly resolves every collision, including cascading chains, since it always re-checks the newly adjacent pair after each resolution.

> **Time and Space Complexity**
> 
> **Time:** O(n^2) in the worst case, due to repeated array modifications and rescanning.  
> **Space:** O(n), for the working array.

**Limitation:** repeatedly modifying and rescanning the array is inefficient; a stack-based single forward pass resolves the identical collision logic in O(n) total.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force repeatedly rescans and modifies the array. Instead, maintain a stack of surviving right-moving asteroids. Walk through the array once: a right-mover is simply pushed; a left-mover repeatedly collides with the stack's top (in a while loop) as long as it keeps winning, correctly resolving chains of collisions without ever needing to rescan.

Walk through asteroids with a stack. For each value a: while a is negative, the stack is non-empty, and its top is positive, resolve one collision (pop if the top is smaller, pop and stop if equal, or just stop if the top is bigger, in which case a is destroyed). If a survives this process, push it.

---

## 9. Optimized Solution

Use a stack of surviving right-moving asteroids, resolving each new left-mover's collisions in a while loop to correctly handle chains.

### Dry run for asteroids = [10,2,-5]

| Asteroid | Action | Stack after |
|---|---|---|
| 10 | Right-mover: push | [10] |
| 2 | Right-mover: push | [10,2] |
| -5 | Left-mover: top is 2 (positive); 2 < 5: pop 2 (explodes), continue | [10] |
| -5 (still checking) | Top is now 10 (positive); 10 > 5: -5 explodes, stop | [10] |

> **Final answer**
> 
> The surviving stack is [10], matching the expected result.

**python**

```python
def asteroid_collision(asteroids):
    stack = []                                                              # surviving asteroids so far, left to right
    for a in asteroids:
        alive = True
        while alive and a < 0 and stack and stack[-1] > 0:                 # only a LEFT-mover meeting a RIGHT-mover on top can collide
            top = stack[-1]
            if top < -a:
                stack.pop()                                                # the right-mover (smaller) explodes; keep checking further down
            elif top == -a:
                stack.pop()                                                # equal size: BOTH explode
                alive = False
            else:
                alive = False                                              # the right-mover (bigger) survives; this left-mover explodes
        if alive:
            stack.append(a)
    return stack


if __name__ == "__main__":
    print(asteroid_collision([10, 2, -5]))
```

**java**

```java
import java.util.*;

public class Main {
    int[] asteroidCollision(int[] asteroids) {
        Deque<Integer> stack = new ArrayDeque<>();                                   // surviving asteroids so far, left to right
        for (int a : asteroids) {
            boolean alive = true;
            while (alive && a < 0 && !stack.isEmpty() && stack.peek() > 0) {            // only a LEFT-mover meeting a RIGHT-mover on top can collide
                int top = stack.peek();
                if (top < -a) {
                    stack.pop();                                                            // the right-mover (smaller) explodes; keep checking further down
                } else if (top == -a) {
                    stack.pop();                                                            // equal size: BOTH explode
                    alive = false;
                } else {
                    alive = false;                                                          // the right-mover (bigger) survives; this left-mover explodes
                }
            }
            if (alive) stack.push(a);
        }
        int[] result = new int[stack.size()];
        for (int i = result.length - 1; i >= 0; i--) result[i] = stack.pop();
        return result;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        int[] asteroids = {10, 2, -5};
        int[] result = solution.asteroidCollision(asteroids);
        for (int v : result) System.out.print(v + " ");
        System.out.println();
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

vector<int> asteroidCollision(vector<int>& asteroids) {
    vector<int> stack;                                                                     // surviving asteroids so far, left to right
    for (int a : asteroids) {
        bool alive = true;
        while (alive && a < 0 && !stack.empty() && stack.back() > 0) {                        // only a LEFT-mover meeting a RIGHT-mover on top can collide
            int top = stack.back();
            if (top < -a) {
                stack.pop_back();                                                                 // the right-mover (smaller) explodes; keep checking further down
            } else if (top == -a) {
                stack.pop_back();                                                                 // equal size: BOTH explode
                alive = false;
            } else {
                alive = false;                                                                    // the right-mover (bigger) survives; this left-mover explodes
            }
        }
        if (alive) stack.push_back(a);
    }
    return stack;
}

int main() {
    vector<int> asteroids = {10, 2, -5};
    vector<int> result = asteroidCollision(asteroids);
    for (int v : result) cout << v << " ";
    cout << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(n): each asteroid is pushed at most once and popped at most once across the entire simulation.  
> **Space:** O(n), for the stack in the worst case.

### Why This Works

The stack always represents exactly the CURRENT set of surviving asteroids, in left-to-right order; since only a right-mover can ever be threatened by a LATER left-mover, and the most recently added right-mover is always the FIRST one any new left-mover would reach, checking against the stack's top (repeatedly, as it changes) correctly and completely resolves every collision, including chains, without ever needing to look further back than necessary.

| Case | What happens |
|---|---|
| A right-mover (positive value) | Always simply pushed; nothing behind it can threaten it yet |
| A left-mover meets a smaller right-mover on top | That right-mover explodes (popped); the left-mover continues checking against the new top |
| A left-mover meets an equal-size right-mover | Both explode; the left-mover does not survive to check further |
| A left-mover meets a bigger right-mover | The left-mover explodes; the right-mover survives unchanged |

### Code walkthrough

- The while loop's three conditions (still alive, negative direction, a positive top exists) together correctly identify exactly when a collision check should occur.
- The three-way comparison (top smaller, equal, or bigger) directly maps onto the three possible collision outcomes described in the problem.
- Only pushing when "alive" remains true at the end correctly excludes any left-mover that was destroyed during its collision chain.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (repeatedly rescan and resolve) | O(n^2) | O(n) | Correct, but requires repeated array modifications and rescans |
| Optimized (stack of surviving right-movers) | O(n) | O(n) | Resolves every collision, including chains, in a single forward pass |

---

## 11. Key Takeaways

When new elements can only "attack" the most recently surviving element (and that attack can cascade further back if it keeps winning), a stack combined with a while loop (not a single comparison) correctly and efficiently resolves the entire simulation, including chains, in a single forward pass.

### Common mistakes

- Using a single if instead of a while loop for the collision check, which would fail to correctly resolve chains of multiple collisions.
- Forgetting that a right-mover following a LEFT-mover (in that order) can never collide, since they move apart from each other.
- Mishandling the "equal size" case, forgetting that BOTH asteroids explode (not just one).

### Edge cases

| Edge case | Expected behavior |
|---|---|
| All asteroids moving in the same direction | No collisions ever occur; every asteroid survives |
| A single very large left-mover meeting many small right-movers in sequence | It survives, destroying all of them in a chain, since it is bigger than each one it meets |
| Two equal-size asteroids moving toward each other | Both explode, leaving neither behind |

### Interview tips

- Explicitly stating "only a right-mover immediately followed (later) by a left-mover can ever collide" up front clarifies the core rule before diving into the stack-based simulation details.

> **If The Interviewer Says This, Think This**
> 
> "Simulate collisions where a new element can chain-eliminate multiple previous survivors" points toward a stack combined with a while loop (not a single check) for the collision resolution.

### Interview Follow-up Questions

- How would you count the TOTAL number of collisions that occurred, not just the final surviving state? Add a counter, incrementing it once for each pop (and once more for a tie, since both asteroids are destroyed).
- What is the maximum possible stack size during the simulation? Up to n, if every asteroid moves in the same direction (right), since no collisions ever occur.
- How would this change if asteroids could have EQUAL speeds but different STARTING positions, not just uniform speed? The core collision-order logic would remain similar, though determining WHICH pairs actually meet would require additional timing calculations beyond simple left-to-right order.

### Pattern Connections

- A direct application of the "stack resolves cascading interactions with the most recent survivor" pattern, conceptually similar to Remove All Adjacent Duplicates in String elsewhere in this category, both using a while loop against the stack's top to correctly handle chains.

> **Complexity Summary**
> 
> Brute force: O(n^2) time, O(n) space.  
> Optimized (stack of surviving right-movers): O(n) time, O(n) space.

---

## 12. Final Summary

- **Pattern:** Stack-based collision simulation with cascading resolution
- **Core Idea:** A stack of surviving right-movers lets each new left-mover repeatedly collide with the current top (in a while loop) until it explodes, ties, or survives, correctly handling chains of collisions
- **Time:** O(n)
- **Space:** O(n)
- **Most Important Observation:** Only a right-mover followed later by a left-mover can ever collide; a while loop (not a single if) is essential for correctly resolving collision chains
- **Interview Difficulty:** Medium
- **One-line memory trick:** Push right-movers; a left-mover repeatedly fights the stack's top (smaller pops, equal both pop, bigger survives)

---

# Practice in the code editor

## Problem

We are given an array asteroids of integers representing asteroids in a row. The indices of the asteroids in the array represent their relative position in space.

For each asteroid, the absolute value represents its size, and the sign represents its direction (positive meaning right, negative meaning left). Each asteroid moves at the same speed.

Find out the state of the asteroids after all collisions. If two asteroids meet, the smaller one will explode. If both are the same size, both will explode. Two asteroids moving in the same direction will never meet.

Only a right moving asteroid with a left moving asteroid somewhere to its right can collide. A left moving asteroid with nothing moving right before it, or a right moving asteroid with nothing moving left after it, simply flies away. A large left moving asteroid can destroy several right moving asteroids one after another before it explodes or flies away.

Input format: the first line contains an integer n, the number of asteroids. The second line contains n space separated non-zero integers, the asteroids from left to right.

Output format: print the surviving asteroids from left to right on one line, separated by spaces. If no asteroid survives, print (empty).

## Examples

**Example 1**

```
Input:  asteroids = [5,10,-5]
Output: [5,10]
```

The 10 and -5 collide resulting in 10. The 5 and 10 never collide.
**Example 2**

```
Input:  asteroids = [8,-8]
Output: (empty)
```

The 8 and -8 collide exploding each other. No asteroid survives, so (empty) is printed.
**Example 3**

```
Input:  asteroids = [10,2,-5]
Output: [10]
```

The 2 and -5 collide resulting in -5. The 10 and -5 collide resulting in 10.

## Constraints

- `2 <= asteroids.length <= 10^4`
- `-1000 <= asteroids[i] <= 1000`
- `asteroids[i] != 0`

## Hints

<details><summary>Hint 1</summary>

Only a right-mover (positive) followed later by a left-mover (negative) can ever collide.

</details>

<details><summary>Hint 2</summary>

Use a stack of surviving right-movers; a new left-mover repeatedly collides with the stack's top.

</details>

<details><summary>Hint 3</summary>

Use a while loop (not a single check) to correctly resolve chains: pop smaller tops, stop and pop on a tie (both explode), or stop without popping if the top is bigger.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> asteroids(n);
    for (int i = 0; i < n; i++) cin >> asteroids[i];

    // Write your solution here.
    // Simulate collisions: a stack of surviving right-movers (positive
    // values); a left-mover (negative) repeatedly collides with the
    // stack's top until it explodes, ties (both explode), or survives.
    // Print the resulting surviving asteroids space-separated (or
    // "(empty)" if none survive).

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
        int[] asteroids = new int[n];
        for (int i = 0; i < n; i++) asteroids[i] = sc.nextInt();

        // Write your solution here.
        // Simulate collisions: a stack of surviving right-movers (positive
        // values); a left-mover (negative) repeatedly collides with the
        // stack's top until it explodes, ties (both explode), or survives.
        // Print the resulting surviving asteroids space-separated (or
        // "(empty)" if none survive).
    }
}

```

**python**

```python
def main():
    n = int(input())
    asteroids = list(map(int, input().split()))

    # Write your solution here.
    # Simulate collisions: a stack of surviving right-movers (positive
    # values); a left-mover (negative) repeatedly collides with the
    # stack's top until it explodes, ties (both explode), or survives.
    # Print the resulting surviving asteroids space-separated (or
    # "(empty)" if none survive).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const asteroids = data[1].split(' ').map(Number);

// Write your solution here.
// Simulate collisions: a stack of surviving right-movers (positive
// values); a left-mover (negative) repeatedly collides with the
// stack's top until it explodes, ties (both explode), or survives.
// Print the resulting surviving asteroids space-separated (or
// "(empty)" if none survive).

```

## Sample test cases

**Test 1**

Input:

```
3
5 10 -5
```

Expected output:

```
5 10
```
**Test 2**

Input:

```
2
8 -8
```

Expected output:

```
(empty)
```
**Test 3**

Input:

```
3
10 2 -5
```

Expected output:

```
10
```

