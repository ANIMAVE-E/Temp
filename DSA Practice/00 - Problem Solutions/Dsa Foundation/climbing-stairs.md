# Climbing Stairs

Difficulty: **Beginner** · Level 1 · 9 min read · Tags: dynamic-programming, recursion · Category: Dsa Foundation

> Brute force to optimized: exponential recursion versus a bottom-up dynamic programming array, then a further constant-space rolling variable version.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/climbing-stairs  
Code editor: https://algorithmxlr8.io/solve-dsa/climbing-stairs

## 1. Problem Statement

**Problem Summary:** Given a staircase with n steps, and the ability to climb either 1 or 2 steps at a time, count how many distinct ways there are to reach the top.

![](../images/climbing-stairs/1784793940265-322843001.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Problem Summary | Given n steps, and moves of exactly 1 or 2 steps at a time, count the distinct sequences of moves that reach exactly step n. |
| Input | n, a positive integer, the number of steps in the staircase. |
| Output | A single integer, the number of distinct ways to reach step n. |
| Constraints | 1 <= n <= 45, small enough that the answer always fits comfortably in a standard integer type. |
| Requirements | This is a counting problem with a single numeric answer, there is no array to mutate and no particular sequence to output, only the total count of distinct move sequences. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Dynamic programming through a recurrence built by splitting on the last decision, structurally identical to the Fibonacci recurrence already solved in the Coding Foundations category. |
| Difficulty | Beginner |
| Tags | Dynamic Programming, Recursion |
| Interview Focus | Recognizing this problem as Fibonacci in a different costume, so the exact same three stage optimization ladder, naive recursion, a stored array, then two rolling variables, transfers over unchanged. |

---

## 3. Understand the Problem

Given a staircase with **n** steps, and the ability to climb either 1 or 2 steps at a time, count how many distinct ways there are to reach the top.

> **Analogy: Every Path Ends With One Final Move**
> 
> Whatever path is taken to reach the top of the staircase, the very last move taken must have been either a single step or a double step. That means the number of ways to reach step n is exactly the number of ways to reach step n minus 1, plus the number of ways to reach step n minus 2, since those are the only two places the final move could have started from.

![](../images/climbing-stairs/1784647846282-485780078.png)

*The last move is either a single step or a double step*

---

## 4. Understand with Examples

### Example: n = 2

| Way | Moves |
|---|---|
| Way 1 | 1 step, then 1 step |
| Way 2 | 1 double step |

There are **2** distinct ways to reach the second step.

### Example: n = 3

| Way | Moves |
|---|---|
| Way 1 | 1, 1, 1 |
| Way 2 | 1, 2 |
| Way 3 | 2, 1 |

There are **3** distinct ways to reach the third step.

### Edge case: n = 1

Only a single move is possible, one step, so there is exactly **1** way.

---

## 5. How Should We Think?

Before writing any code, it is worth checking whether this counting problem matches a recurrence already solved elsewhere in the sheet.

> 💡 **How Should We Think?**
> 
> Observation 1: Whatever path reaches step n, its very last move was either a single step, arriving from step n minus 1, or a double step, arriving from step n minus 2, and those two cases can never overlap.  
>   
> Observation 2: That means the count for step n is exactly the count for step n minus 1 plus the count for step n minus 2, which is precisely the Fibonacci recurrence, just shifted by one position and with different starting values.  
>   
> Observation 3: Testing small cases confirms it, 1 way for step 1, 2 ways for step 2, 3 ways for step 3, 5 ways for step 4, the same growth pattern as the Fibonacci sequence.  
>   
> Observation 4: Since the Fibonacci Number problem in Coding Foundations already worked through exactly this progression, naive recursion, then a stored array, then two rolling variables, the same three techniques apply here directly, with no new derivation needed.

Naming this as Fibonacci in disguise turns what looks like a brand new counting problem into a direct application of a recurrence already fully understood.

---

## 6. Brute Force Solution

For any step n, the last move must have been a single step from step n minus 1, or a double step from step n minus 2. Recursively count the ways to reach each of those two earlier steps, and add the results together.

### Step by step algorithm

- If n is 1 or 2, return n directly, these are the base cases.
- Otherwise, recursively find the number of ways to reach step n minus 1.
- Recursively find the number of ways to reach step n minus 2.
- Add the two results together and return that sum.

![](../images/climbing-stairs/1784647848313-146695959.png)

*Brute force flow: recursively try a final 1 step move and a final 2 step move, then add the results*

**python**

```python
def climb_stairs(n):
    if n <= 2:
        return n                                # 1 step has 1 way, 2 steps has 2 ways
    return climb_stairs(n - 1) + climb_stairs(n - 2)  # the last move was either a 1 step or a 2 step


if __name__ == "__main__":
    n = 5
    print(climb_stairs(n))
```

**java**

```java
import java.util.*;

public class Main {
    int climbStairs(int n) {
        if (n <= 2) {
            return n;                                  // 1 step has 1 way, 2 steps has 2 ways
        }
        return climbStairs(n - 1) + climbStairs(n - 2);  // the last move was either a 1 step or a 2 step
    }

    public static void main(String[] args) {
        int n = 5;
        Main solution = new Main();
        System.out.println(solution.climbStairs(n));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int climbStairs(int n) {
    if (n <= 2) {
        return n;                                  // 1 step has 1 way, 2 steps has 2 ways
    }
    return climbStairs(n - 1) + climbStairs(n - 2);   // the last move was either a 1 step or a 2 step
}

int main() {
    int n = 5;
    cout << climbStairs(n) << endl;
    return 0;
}
```

### Why the code is written this way

- The base cases return n directly rather than a fixed constant, since conveniently, the count for step 1 and step 2 both happen to equal n itself, 1 and 2 respectively.
- Both recursive calls are made unconditionally, since the last move genuinely could have been either a single or a double step, there is no way to rule either one out ahead of time.
- The two recursive results are simply added, mirroring the reasoning directly, the total ways to reach step n is the ways from each of the two possible prior positions combined.

---

## 7. Analyze the Brute Force

This is correct, since every possible path to step n is accounted for exactly once, split by what its final move must have been.

> **Time and Space Complexity**
> 
> **Time:** O(2 to the power n), the same exponential recursion tree shape as naive Fibonacci, since climbStairs(n minus 2) gets recomputed independently many times over.  
> **Space:** O(n), for the depth of the recursion call stack.

**Limitation:** the recursion recomputes the exact same smaller step counts an enormous number of times. Since the number of ways to reach any given step only ever needs to be computed once, storing each result the first time it is computed avoids all of that repeated work.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why the recursion works but is wasteful: the exact same smaller step counts, especially the ones closest to n, get recomputed independently an enormous number of times, exactly the naive Fibonacci problem.  
>   
> What stays the same as Fibonacci: the underlying recurrence itself, each value depends only on the two values immediately before it.  
>   
> What removes the repeated work: computing each step count exactly once, from the bottom up, starting at the two known base cases and storing every result as it is produced.  
>   
> Can the same stored-array technique from Fibonacci be reused unchanged: yes, an array indexed by step number, filled from step 1 up to step n, applies here with no modification beyond the different base case values.  
>   
> The core idea: build the ways array from the bottom up, computing ways[i] as ways[i minus 1] plus ways[i minus 2], reusing every previously computed value instead of recomputing it.

Build the answer from the bottom up instead of top down. Store the number of ways to reach every step from 1 up to n in an array, starting from the two known base cases, and computing each later step directly from the two values already stored just before it.

---

## 9. Optimized Solution

Build an array of step counts from the bottom up, starting at the two known base cases and combining the two previous values at every later step.

### Dry run for n = 5

| Step | Ways to reach it | Why |
|---|---|---|
| 1 | 1 | Base case, a single step is the only way to reach the first step. |
| 2 | 2 | Base case, either two single steps or one double step reaches the second step. |
| 3 | 2 + 1 = 3 | The last move was a single step from step 2, or a double step from step 1. |
| 4 | 3 + 2 = 5 | The last move was a single step from step 3, or a double step from step 2. |
| 5 | 5 + 3 = 8 | The last move was a single step from step 4, or a double step from step 3. |

![](../images/climbing-stairs/1784647850517-538663127.png)

*Optimized flow: build up the ways array from the base cases, one step at a time*

**python**

```python
def climb_stairs(n):
    if n <= 2:
        return n
    ways = [0] * (n + 1)
    ways[1] = 1                                   # exactly 1 way to reach the first step
    ways[2] = 2                                   # exactly 2 ways to reach the second step
    for i in range(3, n + 1):
        ways[i] = ways[i - 1] + ways[i - 2]           # combine the two ways to arrive at this step
    return ways[n]


if __name__ == "__main__":
    n = 5
    print(climb_stairs(n))
```

**java**

```java
import java.util.*;

public class Main {
    int climbStairs(int n) {
        if (n <= 2) {
            return n;
        }
        int[] ways = new int[n + 1];
        ways[1] = 1;                                    // exactly 1 way to reach the first step
        ways[2] = 2;                                    // exactly 2 ways to reach the second step
        for (int i = 3; i <= n; i++) {
            ways[i] = ways[i - 1] + ways[i - 2];            // combine the two ways to arrive at this step
        }
        return ways[n];
    }

    public static void main(String[] args) {
        int n = 5;
        Main solution = new Main();
        System.out.println(solution.climbStairs(n));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int climbStairs(int n) {
    if (n <= 2) {
        return n;
    }
    vector<int> ways(n + 1);
    ways[1] = 1;                                     // exactly 1 way to reach the first step
    ways[2] = 2;                                     // exactly 2 ways to reach the second step
    for (int i = 3; i <= n; i++) {
        ways[i] = ways[i - 1] + ways[i - 2];              // combine the two ways to arrive at this step
    }
    return ways[n];
}

int main() {
    int n = 5;
    cout << climbStairs(n) << endl;
    return 0;
}
```

### Why This Works

This works because ways[i] is defined as exactly ways[i minus 1] plus ways[i minus 2], the same recurrence used in the brute force, but each value is now computed only once, in order from step 1 up to step n, so every value it depends on is already available and correct by the time it is needed.

| Case | What Happens | Result |
|---|---|---|
| i is 1 or 2 | The known base case value is used directly, no computation needed | Correct by definition |
| i is 3 or greater | ways[i] is computed as ways[i minus 1] plus ways[i minus 2], both already stored | Correct, since both dependencies were already computed and finalized in an earlier iteration |

### Code walkthrough

- ways[1] and ways[2] are set directly to the known base case values before the main loop begins.
- The loop starts at i equal to 3, since the first two values are already filled in, and proceeds upward through n.
- Each ways[i] is computed as the sum of the two immediately preceding, already-finalized entries, exactly mirroring the recursive definition but without ever repeating work.

> **Time and Space Complexity**
> 
> **Time:** O(n), a genuine complexity class improvement, every step is computed exactly once.  
> **Space:** O(n), for the array holding every step's result.

---

## 10. Further Optimization: Rolling Two Variables

Computing the number of ways to reach step i only ever needs the two most recently computed values, everything further back is never looked at again. Instead of storing an entire array, just two variables are enough, updated and slid forward on every iteration.

### Dry run for n = 5

| Step | prev2 | prev1 | current |
|---|---|---|---|
| start | 1 | 2 | - |
| i = 3 | 1 | 2 | 3 |
| i = 4 | 2 | 3 | 5 |
| i = 5 | 3 | 5 | 8 |

![](../images/climbing-stairs/1784647852129-605228211.png)

*Further optimization: keep only the two most recent values and slide them forward*

**python**

```python
def climb_stairs(n):
    if n <= 2:
        return n
    prev2, prev1 = 1, 2                          # ways to reach step 1 and step 2
    for i in range(3, n + 1):
        current = prev1 + prev2                     # combine the two most recent step counts
        prev2, prev1 = prev1, current                 # slide both values forward by one step
    return prev1


if __name__ == "__main__":
    n = 5
    print(climb_stairs(n))
```

**java**

```java
import java.util.*;

public class Main {
    int climbStairs(int n) {
        if (n <= 2) {
            return n;
        }
        int prev2 = 1, prev1 = 2;                        // ways to reach step 1 and step 2
        for (int i = 3; i <= n; i++) {
            int current = prev1 + prev2;                    // combine the two most recent step counts
            prev2 = prev1;                                    // slide both values forward by one step
            prev1 = current;
        }
        return prev1;
    }

    public static void main(String[] args) {
        int n = 5;
        Main solution = new Main();
        System.out.println(solution.climbStairs(n));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int climbStairs(int n) {
    if (n <= 2) {
        return n;
    }
    int prev2 = 1, prev1 = 2;                        // ways to reach step 1 and step 2
    for (int i = 3; i <= n; i++) {
        int current = prev1 + prev2;                     // combine the two most recent step counts
        prev2 = prev1;                                     // slide both values forward by one step
        prev1 = current;
    }
    return prev1;
}

int main() {
    int n = 5;
    cout << climbStairs(n) << endl;
    return 0;
}
```

### Code walkthrough

- prev2 and prev1 are initialized to the two base case values, exactly replacing what ways[1] and ways[2] held in the array version.
- Each iteration computes current as the sum of the two rolling variables, the same recurrence as before, just without an array to index into.
- Both variables slide forward by one position at the end of each iteration, prev2 takes prev1's old value and prev1 takes the newly computed current, discarding anything older than that.

> **Time and Space Complexity**
> 
> **Time:** O(n), the same as the array based version.  
> **Space:** O(1) extra space, the real floor for this problem, since only the two most recently computed values are ever needed at once.

---

## 11. Complexity Comparison

| Solution | Time | Space | Stable Order | Interview Recommendation |
|---|---|---|---|---|
| Brute force (naive recursion) | O(2 to the power n) | O(n), call stack depth | Not applicable, a single numeric answer with no ordering requirement | Correct, but far too slow beyond very small n. |
| Optimized (bottom up array) | O(n) | O(n), for the full ways array | Not applicable, a single numeric answer with no ordering requirement | Good default answer, a genuine complexity class improvement. |
| Further optimized (rolling two variables) | O(n) | O(1) extra | Not applicable, a single numeric answer with no ordering requirement | Strongest answer, same time as the array version with no wasted memory. |

---

## 12. Key Takeaways

This problem is the Fibonacci sequence in disguise, the number of ways to climb n stairs is exactly the (n plus 1)th Fibonacci number, and the same progression, naive recursion, then a stored array, then two rolling variables, applies here just as it did there.

### Common Mistakes

- Using plain recursion without any memoization, which recomputes the same step counts an exponential number of times.
- Getting the base cases wrong, there is exactly 1 way to reach step 1 and exactly 2 ways to reach step 2.
- Forgetting that only the two most recent values are ever needed, and storing an entire array when it is not necessary.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n = 1 | Exactly 1 way, a single step. |
| n = 2 | Exactly 2 ways, either two single steps or one double step. |

### Interview Tips

Explicitly naming this as the same recurrence as Fibonacci, and explaining why, the last move splits every path into exactly two cases, is a fast way to justify jumping straight to the dynamic programming solution without deriving it from scratch.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"does this remind you of anything"**, think: this is exactly the Fibonacci recurrence, just with different base case values.  
> If the interviewer says **"can you avoid the exponential recursion"**, think: build the answer bottom up in an array, or reduce further to two rolling variables.  
> If the interviewer says **"can you do this in constant space"**, think: only the two most recent values are ever needed, keep just those.

### Interview Follow-up Questions

- Why does splitting on the last move always produce a recurrence with no double counting between the two cases?
- How would this change if a climber could also move 3 steps at a time, not just 1 or 2?
- Can you compute the answer in O(log n) time using matrix exponentiation, the same technique used for large Fibonacci numbers?
- How would you modify this to also return one example sequence of moves, not just the count?
- What happens to the growth rate of the answer as n gets large, and how does it relate to the golden ratio?

### Pattern Connections

- The Fibonacci Number problem in Coding Foundations, whose exact recurrence and three stage optimization ladder this problem reuses directly.
- Any counting problem solved by splitting on the last decision made, a very common way to derive a dynamic programming recurrence from scratch.
- House Robber and similar problems, which use the same two-rolling-variables technique over a slightly different recurrence.
- Matrix exponentiation techniques for computing large Fibonacci-like recurrences in logarithmic time, relevant once n grows very large.

> **Complexity Summary**
> 
> The brute force recursion runs in O(2 to the power n) time and O(n) space for the call stack. The array based dynamic programming approach runs in O(n) time and O(n) space, a genuine complexity class improvement. The rolling two variable version keeps the same O(n) time while reducing space to O(1), the real floor for this problem.

---

## 13. Final Summary

- **Pattern:** dynamic programming through a recurrence built by splitting on the last decision, structurally identical to the Fibonacci recurrence already solved in the Coding Foundations category.
- **Core Idea:** the number of ways to reach step n is exactly the ways to reach step n minus 1 plus the ways to reach step n minus 2, since the very last move is always either a single or a double step.
- **Time:** O(2 to the power n) for the brute force, O(n) for both the array based and rolling variable optimized versions.
- **Space:** O(n) call stack depth for the brute force, O(n) for the array version, O(1) extra for the rolling variable version.
- **Most Important Observation:** a new counting problem is often an already-solved recurrence wearing a different costume, here Fibonacci with different base cases.
- **Interview Difficulty:** easy to write the brute force recursion; recognizing the Fibonacci connection immediately is what shows real pattern recognition.
- **One line memory trick:** ways[i] equals ways[i minus 1] plus ways[i minus 2], Fibonacci with base cases 1 and 2.

---

# Practice in the code editor

## Problem

You are climbing a staircase. It takes n steps to reach the top.

Each time you can either climb 1 or 2 steps. In how many distinct ways can you climb to the top?

Two ways are different if the sequences of step sizes are different. For example, for n = 3 the sequences 1 + 2 and 2 + 1 are counted as two different ways.

Notes:
- You start at the bottom (step 0) and must land exactly on step n. You may not climb past the top.
- For n = 1 there is exactly one way. The answer for n = 45 still fits in a signed 32 bit integer.

Input format: a single line containing the integer n.

Output format: print a single integer, the number of distinct ways to climb to the top.

## Examples

**Example 1**

```
Input:  n = 2
Output: 2
```

There are two ways to climb to the top. 1. 1 step + 1 step. 2. 2 steps.
**Example 2**

```
Input:  n = 3
Output: 3
```

There are three ways to climb to the top. 1. 1 step + 1 step + 1 step. 2. 1 step + 2 steps. 3. 2 steps + 1 step.
**Example 3**

```
Input:  n = 4
Output: 5
```

The ways are 1+1+1+1, 1+1+2, 1+2+1, 2+1+1 and 2+2, so there are 5 ways. In general the count for n is the count for n - 1 plus the count for n - 2, depending on whether the last move is 1 or 2 steps.

## Constraints

- `1 <= n <= 45`

## Hints

<details><summary>Hint 1</summary>

Think about the very last step you take to reach step n: it was either a 1-step from step n-1, or a 2-step from step n-2.

</details>

<details><summary>Hint 2</summary>

The number of ways to reach step n is therefore the sum of the number of ways to reach step n-1 and the number of ways to reach step n-2.

</details>

<details><summary>Hint 3</summary>

This is exactly the Fibonacci sequence in disguise, so it can be computed with a simple running pair of values instead of any recursion.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;

    // Write your solution here.
    // Print the number of distinct ways to climb n steps, taking 1 or 2
    // steps at a time.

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

        // Write your solution here.
        // Print the number of distinct ways to climb n steps, taking 1 or 2
        // steps at a time.
    }
}

```

**python**

```python
def main():
    n = int(input())

    # Write your solution here.
    # Print the number of distinct ways to climb n steps, taking 1 or 2
    # steps at a time.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);

// Write your solution here.
// Print the number of distinct ways to climb n steps, taking 1 or 2
// steps at a time.

```

## Sample test cases

**Test 1**

Input:

```
2
```

Expected output:

```
2
```
**Test 2**

Input:

```
3
```

Expected output:

```
3
```
**Test 3**

Input:

```
1
```

Expected output:

```
1
```

