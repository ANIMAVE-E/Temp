# Grasshopper on a Line

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: constructive algorithms, math · Category: Constructive Algorithms

> Find the minimum number of jumps for a grasshopper to reach x from 0, where every jump distance must avoid being divisible by k, using a direct divisibility check and a guaranteed valid split.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1837a-grasshopper-on-a-line  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1837a-grasshopper-on-a-line

## Problem Statement

A grasshopper starts at point 0 on a number line. In one move, it can jump any integer distance that is not divisible by k, either to the left or to the right. Find the smallest number of moves needed to reach point x, along with a valid sequence of jump distances that achieves it.

![Every jump distance must avoid being a multiple of k, while the total displacement must equal exactly x.](../images/cf-1837a-grasshopper-on-a-line/1786265472054-559836297.png)

*Every jump distance must avoid being a multiple of k, while the total displacement must equal exactly x.*

| Field | Detail |
|---|---|
| Problem Summary | Reach point x from 0 using the fewest possible jumps, where every jump distance must not be divisible by k. |
| Input | Multiple test cases, each giving two integers x and k. |
| Output | For each test case, the minimum number of jumps and a valid sequence of jump distances summing to x. |
| Constraints | x is between 1 and 100, and k is between 2 and 100. |
| Requirements | No individual jump distance may be divisible by k, and the total of all jumps must equal exactly x. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct constructive case split based on a single divisibility check. |
| Difficulty | Beginner |
| Tags | Constructive Algorithms, Math |
| Interview Focus | Recognizing that a single jump of exactly x works whenever x itself is not divisible by k, and that splitting into two specific jumps handles the only remaining case cleanly. |

---

## Understand the Problem

The absolute smallest number of jumps possible is 1, achieved by jumping the full distance x in one move, but this only works if x itself is not divisible by k. Whenever x is divisible by k, a single jump is impossible, so the smallest number of jumps becomes 2, and a simple split into two carefully chosen distances, neither divisible by k, that sum exactly to x, resolves this case directly.

> **A Simple Way to Picture This**
> 
> Picture trying to cover the whole distance in one leap first, since that is always the fastest option if it is allowed. Only when that single leap happens to be exactly a multiple of k, and therefore forbidden, does the grasshopper need to split the trip into two smaller leaps instead.

---

## Understand with Examples

### Example: x = 10, k = 3

Since 10 is not divisible by 3, remainder 1, a single jump of exactly 10 is allowed and reaches the target directly, giving a minimum of 1 move, matching the expected output.

![Whenever the target distance itself avoids being a multiple of k, a single jump is both possible and optimal.](../images/cf-1837a-grasshopper-on-a-line/1786265475216-910361577.png)

*Whenever the target distance itself avoids being a multiple of k, a single jump is both possible and optimal.*

### Example: x = 10, k = 2

Since 10 is divisible by 2, a single jump of 10 is forbidden. Splitting into two jumps, 9 and 1, both avoid being divisible by 2, since 9 is odd and 1 is odd, and they sum to exactly 10, giving a minimum of 2 moves. The official example instead used 7 and 3, another valid split, confirming that multiple correct answers exist.

### Example: x = 3, k = 4

Since 3 is not divisible by 4, a single jump of exactly 3 is allowed, giving a minimum of 1 move, matching the expected output.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: no answer can ever require zero moves, since the grasshopper starts at 0 and x is guaranteed to be at least 1, meaning it must actually move somewhere.  
>   
> Observation 2: a single move directly to x is the best possible outcome whenever it is legal, meaning x itself must not be divisible by k.  
>   
> Observation 3: whenever x is divisible by k, no single jump can ever work, since the only way to cover the full distance in one move is to jump exactly x, which is forbidden in this case, forcing at least 2 moves.  
>   
> Observation 4: splitting into the two jumps x minus 1 and 1 always works when x is divisible by k, since subtracting 1 from a multiple of k can never itself be a multiple of k, given that k is at least 2, and the value 1 is never divisible by k either, since k is at least 2.

![Checking whether x itself avoids being a multiple of k directly determines whether one or two jumps are needed.](../images/cf-1837a-grasshopper-on-a-line/1786265477482-837232140.png)

*Checking whether x itself avoids being a multiple of k directly determines whether one or two jumps are needed.*

This turns the whole problem into a single divisibility check, jumping directly to x in one move when possible, and splitting into x minus 1 followed by 1 whenever that direct jump is forbidden.

---

## Brute Force Solution

A more roundabout way to solve this is to search over all possible pairs of jump distances that sum to x, checking each pair for validity, rather than directly reasoning out the specific split that is guaranteed to work.

### Step by step algorithm

- First check whether a single jump of exactly x is allowed, meaning x is not divisible by k.
- If not allowed, search through every possible way to split x into two jump distances that sum to x.
- For each candidate split, check whether both distances avoid being divisible by k.
- Report the first valid split found, along with a total of 2 moves.

![Searching through every possible split of x into two parts works, but is unnecessary once a specific guaranteed-valid split is known directly.](../images/cf-1837a-grasshopper-on-a-line/1786265480057-683157702.png)

*Searching through every possible split of x into two parts works, but is unnecessary once a specific guaranteed-valid split is known directly.*

**python**

```python
def brute_force(x, k):
    if x % k != 0:
        return [x]
    for a in range(1, x):
        b = x - a
        if a % k != 0 and b % k != 0:
            return [a, b]
    return []
```

**java**

```java
static int[] bruteForce(int x, int k) {
    if (x % k != 0) return new int[]{x};
    for (int a = 1; a < x; a++) {
        int b = x - a;
        if (a % k != 0 && b % k != 0) {
            return new int[]{a, b};
        }
    }
    return new int[]{};
}
```

**cpp**

```cpp
vector<int> bruteForce(int x, int k) {
    if (x % k != 0) return {x};
    for (int a = 1; a < x; a++) {
        int b = x - a;
        if (a % k != 0 && b % k != 0) {
            return {a, b};
        }
    }
    return {};
}
```

### Why the code is written this way

- The single jump case is checked first, since it is always optimal whenever it is legal.
- Every possible split of x into two positive parts is tried in order, checking both parts against the divisibility condition.
- The first valid split encountered is returned immediately.

---

## Analyze the Brute Force

This method is correct, since it directly searches for and verifies a valid split, but it does unnecessary extra work checking many candidate splits one at a time when a specific split is already guaranteed to work by simple mathematical reasoning.

> **Time and Space Complexity**
> 
> Time: O(x) in the worst case, searching through every possible split.  
> Space: O(1).

Given that x is capped at just 100, this brute force search is never actually slow in practice, but it is still more code and more conceptual overhead than directly using the guaranteed split of x minus 1 and 1.

---

## Optimize the Solution

Replace the search with a direct check, using the guaranteed valid split whenever the single jump is not allowed.

- Check whether x is not divisible by k.
- If it is not divisible, report a single move of exactly x.
- If it is divisible, report two moves, x minus 1 followed by 1, which is guaranteed to satisfy both the divisibility requirement and the total distance requirement.

---

## Optimized Solution

### Dry run for x = 10, k = 2

Checking 10 modulo 2 gives 0, meaning 10 is divisible by 2, so a single jump is forbidden. Using the guaranteed split, the two jumps become 10 minus 1, which is 9, and 1. Checking 9 modulo 2 gives 1, not divisible, and 1 modulo 2 also gives 1, not divisible. Both jumps sum to exactly 10, matching the target, and the minimum number of moves is 2, consistent with the expected output, though using a different specific pair of numbers than the official example.

### Why This Works

Since k is guaranteed to be at least 2, the value 1 can never be divisible by k, and subtracting 1 from any multiple of k always produces a result exactly 1 less than a multiple of k, which itself can never be a multiple of k. This guarantees that whenever x is divisible by k, the split into x minus 1 and 1 always satisfies both required conditions without needing any search at all.

![Subtracting 1 from a multiple of k always produces a non multiple, guaranteeing the split works in every divisible case.](../images/cf-1837a-grasshopper-on-a-line/1786265482932-843369652.png)

*Subtracting 1 from a multiple of k always produces a non multiple, guaranteeing the split works in every divisible case.*

### Code walkthrough

**python**

```python
def solve(x, k):
    if x % k != 0:
        return [x]
    return [x - 1, 1]
```

**java**

```java
static int[] solve(int x, int k) {
    if (x % k != 0) {
        return new int[]{x};
    }
    return new int[]{x - 1, 1};
}
```

**cpp**

```cpp
vector<int> solve(int x, int k) {
    if (x % k != 0) {
        return {x};
    }
    return {x - 1, 1};
}
```

---

## Further Optimization (If Possible)

Since this check and split already run in constant time, there is no meaningful further optimization to pursue. The answer is always either 1 or 2 moves, and both cases are resolved with a single divisibility check.

> **Why There Is Only One Real Rule Here**
> 
> The problem only ever has two possible outcomes, a single direct jump or a specific guaranteed split into two, and the divisibility check already distinguishes between them completely.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search over splits) | O(x) | O(1) | Correct but unnecessarily verbose given the tiny constraints and the guaranteed valid split. |
| Optimized (direct case split) | O(1) | O(1) | The expected answer, immediate and provably correct. |

---

## Key Takeaways

The core idea is that a single jump of exactly x is always optimal when legal, and whenever it is not, splitting into x minus 1 and 1 is guaranteed to work because subtracting 1 from any multiple of k can never itself be a multiple of k.

### Common Mistakes

- Forgetting to check the single jump case first, always defaulting to 2 moves even when 1 move would suffice.
- Using an arbitrary split instead of the specifically guaranteed x minus 1 and 1 split, risking an invalid pair.
- Not realizing that 1 is never divisible by k, since k is always at least 2.

### Edge Cases

| Case | Detail |
|---|---|
| x equals 1 | Never divisible by any k of at least 2, so a single jump of 1 always works. |
| x exactly equals k | Divisible by k, requiring the 2 move split of x minus 1 and 1. |
| k much larger than x | x can never be divisible by a larger k, so a single jump always suffices. |
| x divisible by k with x minus 1 equal to 0 | Cannot occur here since x is at least 1 and k is at least 2, so x minus 1 is always a valid positive jump distance. |

### Interview Tips

This problem rewards recognizing the simple but non obvious guarantee that x minus 1 can never be divisible by k whenever x itself is. Explaining this divisibility argument clearly, rather than resorting to a search, demonstrates confident mathematical reasoning under a tight constraint.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if jump distances also had to be positive only, think about how this affects nothing here, since both x minus 1 and 1 are already always positive given the constraints.  
>   
> If they say can you generalize this to needing exactly m moves instead of the minimum, think about how many different valid splits into m parts would need to be constructed.  
>   
> If they say what if multiple values of k needed to be avoided simultaneously, think about how the guaranteed split would need to satisfy divisibility conditions against every one of them at once.

### Interview Follow up Questions

- How would you construct a valid sequence of exactly m jumps instead of the minimum possible number?
- What changes if jump distances needed to avoid being divisible by two different numbers simultaneously?
- Can you prove rigorously why x minus 1 is never divisible by k whenever x itself is?
- How would this problem change if negative jump distances were not allowed at all?

### Pattern Connections

- Direct constructive case split problems, where checking a single condition immediately determines the entire answer.
- Divisibility based reasoning problems, where a simple modular arithmetic fact avoids the need for any search.
- Minimum move counting problems generally, where the best case is always checked first before falling back to a guaranteed alternative.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time and O(1) space, using only a single divisibility check.

---

## Final Summary

- Pattern: direct constructive case split based on a single divisibility check.
- Core Idea: jump directly to x in one move whenever legal, otherwise split into x minus 1 and 1, which always satisfies the divisibility requirement.
- Time: O(1) for the optimized method.
- Space: O(1).
- Most Important Observation: subtracting 1 from a multiple of k can never itself be a multiple of k, given k is at least 2.
- Interview Difficulty: easy, a clean example of a guaranteed constructive split replacing an unnecessary search.
- One line memory trick: jump directly if allowed, otherwise split off exactly 1 and jump the rest.

---

# Practice in the code editor

## Problem

You are given two integers x and k. A grasshopper starts at point 0 on an OX axis. In one move, it can jump some integer distance that is not divisible by k, to the left or to the right.

What is the smallest number of moves it takes the grasshopper to reach point x? What are these moves?

A move is written as a non-zero integer: a positive number p means a jump of p to the right, and a negative number -p means a jump of p to the left. Every move must have an absolute value not divisible by k, and the moves must add up to x.

The original problem accepts any optimal sequence of moves. This judge compares your output with one fixed answer, so print it as follows:
- if x is not divisible by k, the answer is a single jump: 1 move, x;
- otherwise one jump is impossible and two jumps always suffice: 2 moves, x - 1 followed by 1. Neither is divisible by k because k >= 2.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains two integers x and k.

Output format: For each test case print two lines. The first line contains n, the minimum number of moves. The second line contains the n moves separated by spaces, exactly in the form described above.

## Examples

**Example 1**

```
Input:  t = 3
x = 10, k = 2
x = 10, k = 3
x = 3, k = 4
Output: 2
9 1
1
10
1
3
```

Test 1: 10 is divisible by 2, so a single jump is impossible. Jumping 9 and then 1 reaches 10, and neither 9 nor 1 is divisible by 2.
Test 2: 10 is not divisible by 3, so one jump of 10 is enough.
Test 3: 3 is not divisible by 4, so one jump of 3 is enough.

## Constraints

- `1 <= t <= 1000`
- `1 <= x <= 100`
- `2 <= k <= 100`

## Hints

<details><summary>Hint 1</summary>

A single jump of exactly x is optimal whenever x is not divisible by k.

</details>

<details><summary>Hint 2</summary>

When x is divisible by k, a single jump is impossible.

</details>

<details><summary>Hint 3</summary>

Splitting into x minus 1 and 1 always works, since neither can ever be divisible by k in that case.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    while (t--) {
        int x, k;
        cin >> x >> k;

        // Write your solution here.

    }
    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        while (t-- > 0) {
            int x = sc.nextInt(), k = sc.nextInt();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    t = int(input())
    for _ in range(t):
        x, k = map(int, input().split())

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const t = parseInt(lines[idx++]);
for (let tc = 0; tc < t; tc++) {
  const [x, k] = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
3
10 2
10 3
3 4
```

Expected output:

```
2
9 1
1
10
1
3
```

