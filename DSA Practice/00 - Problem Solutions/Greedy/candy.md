# Candy

Difficulty: **Advanced** · Level 2 · 9 min read · Tags: greedy, array · Category: Greedy

> Brute force to optimized: repeatedly rescanning to fix violations versus two fixed single-direction passes combined by max.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/candy  
Code editor: https://algorithmxlr8.io/solve-dsa/candy

## 1. Problem Statement

**Problem Summary:** There are n children standing in a line, each with a rating value ratings[i]. Each child must receive at least one candy, and any child with a HIGHER rating than an adjacent neighbor must receive MORE candies than that neighbor. Return the MINIMUM total candies needed.

![](../images/candy/1785426522269-450398549.png)

*What goes in, what comes out*

| Aspect | Detail |
|---|---|
| Input | ratings, an array of children's rating values |
| Output | The minimum total candies satisfying both neighbor constraints for every child |
| Goal | Satisfy both left and right neighbor constraints using two linear passes |
| Constraints | 1 <= n <= 2*10^4 |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| "Each child's candy count depends on BOTH left and right neighbors" | Two separate passes, one enforcing each direction's constraint, combined via a max |
| A local comparative constraint (higher rating needs more candy than a specific neighbor) | A greedy left-to-right pass handles the left-neighbor constraint; a right-to-left pass handles the right-neighbor constraint |

---

## 3. Understand the Problem

Each child's minimum candy count is driven by TWO separate constraints (relative to their left neighbor, and relative to their right neighbor), which can each be satisfied independently with a single directional pass, and then combined by taking the maximum requirement from each pass for every child.

> **Analogy: Awarding Bonus Points Based on Being Better Than Both Neighbors**
> 
> Picture awarding a minimum bonus to people in a line, where anyone rated higher than the person to their LEFT needs more bonus than them, and independently, anyone rated higher than the person to their RIGHT also needs more bonus than THEM. Handling each direction separately, then taking whichever requirement is stricter for each person, satisfies both simultaneously.

![](../images/candy/1785426524302-979404270.png)

*A left-to-right pass enforces the left-neighbor rule; a right-to-left pass enforces the right-neighbor rule, combined by max*

---

## 4. Understand with Examples

### Example: ratings = [1, 0, 2]

Result: 5. Candy counts [2,1,2]: child 0 (rating 1) gets more than child 1 (rating 0); child 2 (rating 2) gets more than child 1.

---

## 5. How Should We Think?

Before repeatedly rescanning to fix constraint violations, notice that the left-neighbor constraint and right-neighbor constraint can each be handled with a SINGLE dedicated pass, and combining both results (taking the max needed for each child) simultaneously satisfies both requirements.

> 💡 **Building the Intuition**
> 
> Observation 1: A left-to-right pass, giving each child one more candy than their LEFT neighbor whenever their rating is higher, correctly satisfies the "higher rating than left neighbor needs more candy" constraint in isolation.  
>   
> Observation 2: A separate right-to-left pass, giving each child one more candy than their RIGHT neighbor whenever their rating is higher, correctly satisfies the "higher rating than right neighbor needs more candy" constraint in isolation, taking the MAXIMUM with whatever the left-to-right pass already assigned (since a child might need to satisfy BOTH constraints simultaneously).  
>   
> Observation 3: Every child starts with a baseline of 1 candy (the minimum guarantee), before either pass potentially increases it.  
>   
> Observation 4: Combining both passes' results via max ensures every child's final candy count satisfies both their left AND right neighbor constraints simultaneously, and the sum of all these final counts is the true minimum total.

This leads to two passes: left-to-right, incrementing from the left neighbor when rating increases; right-to-left, taking the max with incrementing from the right neighbor when rating increases (relative to the right neighbor). Sum the final array.

---

## 6. Brute Force Solution

Start everyone with 1 candy, then repeatedly scan the array, giving any child violating a neighbor constraint one more candy than that neighbor, looping until no more violations exist.

### Step by step algorithm

- Initialize every child's candy count to 1.
- Repeatedly scan the array for any child whose rating is higher than a neighbor but whose candy count is not yet higher than that neighbor's.
- Fix any such violation by increasing that child's candy count, and repeat until a full scan finds no violations.

**python**

```python
def candy_brute(ratings):
    n = len(ratings)
    c = [1] * n
    changed = True
    while changed:                                    # repeat until no violations remain
        changed = False
        for i in range(n):
            if i > 0 and ratings[i] > ratings[i - 1] and c[i] <= c[i - 1]:
                c[i] = c[i - 1] + 1
                changed = True
            if i < n - 1 and ratings[i] > ratings[i + 1] and c[i] <= c[i + 1]:
                c[i] = c[i + 1] + 1
                changed = True
    return sum(c)
```

**java**

```java
// Conceptually: initialize every candy count to 1, then repeatedly scan
// for and fix any neighbor-constraint violation, looping until a full
// pass finds none. Correct, but could require many passes to fully
// converge in the worst case, costing more than a fixed two-pass approach.
```

### Why the code is written this way

- Repeatedly scanning and fixing violations directly implements the constraint-satisfaction definition.
- This could require O(n) full passes to fully converge in the worst case (e.g., a long strictly ascending or descending run), costing O(n squared) overall.

---

## 7. Analyze the Brute Force

> **Time and Space Complexity**
> 
> **Time:** O(n squared) in the worst case, due to repeated full rescans.  
> **Space:** O(n) for the candy array.

**Limitation:** two FIXED, single-direction passes (left-to-right, then right-to-left), each handling one constraint direction completely, replace the repeated rescanning with a guaranteed O(n) total solution.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> Why repeated rescanning is unnecessary: the left-neighbor constraint can be FULLY satisfied in a single left-to-right pass (each child only ever needs to look at the neighbor already finalized to their left), and the right-neighbor constraint similarly in a single right-to-left pass.  
>   
> The two-pass combination: after the left-to-right pass assigns each child at least enough candy relative to their left neighbor, the right-to-left pass revisits each child, taking the MAXIMUM of their current count and (right neighbor's count + 1) whenever their rating exceeds the right neighbor's.  
>   
> Why taking the max is essential: a child might need MORE candy to satisfy the right-neighbor constraint than what the left-to-right pass already gave them (or vice versa), so combining via max ensures BOTH constraints hold simultaneously.  
>   
> The core idea: two fixed, single-direction passes, combined by max, fully resolve both constraints in guaranteed O(n) total time.

Left-to-right pass: for each child, if rating exceeds the left neighbor's, set candy to left neighbor's candy + 1. Right-to-left pass: for each child, if rating exceeds the right neighbor's, set candy to the MAX of its current value and (right neighbor's candy + 1). Sum the final array.

---

## 9. Optimized Solution

### Dry run for ratings = [1, 0, 2]

| Pass | Result |
|---|---|
| Initial (all 1s) | [1, 1, 1] |
| Left-to-right (rating[1]=0 not > rating[0]=1, no change; rating[2]=2 > rating[1]=0, c[2]=c[1]+1=2) | [1, 1, 2] |
| Right-to-left (rating[1]=0 not > rating[2]=2; rating[0]=1 > rating[1]=0, c[0]=max(1, c[1]+1)=2) | [2, 1, 2] |

Total = 2+1+2 = 5.

![](../images/candy/1785426527593-265065928.png)

*Two fixed passes, combined by max, satisfy both left and right neighbor constraints*

**python**

```python
def candy(ratings):
    n = len(ratings)
    c = [1] * n
    for i in range(1, n):                                  # left-to-right: left-neighbor constraint
        if ratings[i] > ratings[i - 1]:
            c[i] = c[i - 1] + 1
    for i in range(n - 2, -1, -1):                            # right-to-left: right-neighbor constraint
        if ratings[i] > ratings[i + 1]:
            c[i] = max(c[i], c[i + 1] + 1)
    return sum(c)
```

**java**

```java
public class Main {
    static int candy(int[] ratings) {
        int n = ratings.length;
        int[] c = new int[n];
        java.util.Arrays.fill(c, 1);
        for (int i = 1; i < n; i++) {                            // left-to-right: left-neighbor constraint
            if (ratings[i] > ratings[i - 1]) c[i] = c[i - 1] + 1;
        }
        for (int i = n - 2; i >= 0; i--) {                          // right-to-left: right-neighbor constraint
            if (ratings[i] > ratings[i + 1]) c[i] = Math.max(c[i], c[i + 1] + 1);
        }
        int total = 0;
        for (int x : c) total += x;
        return total;
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int candy(vector<int>& ratings) {
    int n = ratings.size();
    vector<int> c(n, 1);
    for (int i = 1; i < n; i++) {                                // left-to-right: left-neighbor constraint
        if (ratings[i] > ratings[i - 1]) c[i] = c[i - 1] + 1;
    }
    for (int i = n - 2; i >= 0; i--) {                              // right-to-left: right-neighbor constraint
        if (ratings[i] > ratings[i + 1]) c[i] = max(c[i], c[i + 1] + 1);
    }
    int total = 0;
    for (int x : c) total += x;
    return total;
}
```

### Why This Works

The left-to-right pass fully and correctly satisfies the left-neighbor constraint alone, since each child only ever depends on their (already finalized) left neighbor. The right-to-left pass then does the same for the right-neighbor constraint, and taking the MAX with the already-assigned value ensures neither pass's requirement is ever violated by the other, since a higher requirement from either direction always wins. This two-pass combination therefore satisfies BOTH constraints for every child simultaneously, achieving the true minimum total.

> **Time and Space Complexity**
> 
> **Time:** O(n), two linear passes.  
> **Space:** O(n) for the candy array.

---

## 10. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Repeated rescan-and-fix | O(n squared) worst case | O(n) | Correct, but could require many passes to converge. |
| Two fixed passes, combined by max | O(n) | O(n) | The expected, efficient, standard solution. |

---

## 11. Key Takeaways

Candy is a classic example of decomposing a bidirectional constraint into two independent, single-direction passes, then combining the results via max, a technique reused across many "satisfy constraints from both sides" problems.

### Common Mistakes

- Using assignment instead of max in the right-to-left pass, potentially undoing progress already made by the left-to-right pass.
- Forgetting the baseline of 1 candy per child before either pass runs.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All ratings equal | Every child gets exactly 1 candy, since no strict inequality ever triggers an increase. |
| Strictly increasing ratings throughout | Candy counts form 1,2,3,...,n, satisfying the left-neighbor constraint at every step. |

### Interview Tips

Explicitly stating "two separate single-direction passes, combined by max" clarifies why this is NOT simply two independent answers being added, but rather each child's TRUE requirement being the stricter of the two.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says **"a constraint that depends on BOTH left and right neighbors"**, think: two separate single-direction passes, combined by taking the maximum.

### Interview Follow-up Questions

- How would you handle ties in ratings requiring EQUAL candy (rather than the strict inequality given here)?
- How would you adapt this if the line were circular instead of linear?

### Pattern Connections

- Trapping Rain Water, sharing the same "two single-direction passes, combine by max/min" technique for a different constraint.
- Any "satisfy a constraint depending on both directions" problem, solvable via this two-pass-and-combine pattern.

> **Complexity Summary**
> 
> Repeated rescan-and-fix costs up to O(n squared) time in the worst case; two fixed passes combined by max cost O(n) time, both using O(n) space.

---

## 12. Final Summary

- **Pattern:** two single-direction passes (left-to-right, then right-to-left), combined by taking the maximum for each element.
- **Core Idea:** the left-to-right pass satisfies the left-neighbor constraint; the right-to-left pass satisfies the right-neighbor constraint, taking the max with the already-assigned value.
- **Time:** O(n squared) worst case for repeated rescanning, O(n) for the two-pass approach.
- **Space:** O(n) for both.
- **Most Important Observation:** a bidirectional constraint can be decomposed into two independent single-direction passes, combined via max.
- **Interview Difficulty:** a well-known, moderately hard greedy problem prized for this two-pass decomposition technique.
- **One line memory trick:** left-to-right for the left-neighbor rule, right-to-left (taking the max) for the right-neighbor rule.

---

# Practice in the code editor

## Problem

There are n children standing in a line. Each child is assigned a rating value given in the integer array ratings.

You are giving candies to these children subjected to the following requirements:

- Each child must have at least one candy.
- Children with a higher rating get more candies than their neighbors.

Return the minimum number of candies you need to have to distribute the candies to the children.

The second rule only applies between neighbors whose ratings differ. When two neighbors have the same rating there is no requirement between them, so either of them may get fewer candies than the other. A common approach is two passes: one from left to right that satisfies every left neighbor, and one from right to left that satisfies every right neighbor while keeping the larger value.

Input format: the first line contains an integer n, the number of children. The second line contains the n ratings separated by spaces.

Output format: print a single integer, the minimum total number of candies.

## Examples

**Example 1**

```
Input:  ratings = [1,0,2]
Output: 5
```

You can allocate to the first, second and third child with 2, 1, 2 candies respectively.
**Example 2**

```
Input:  ratings = [1,2,2]
Output: 4
```

You can allocate to the first, second and third child with 1, 2, 1 candies respectively. The third child gets 1 candy because it satisfies the above two conditions: its rating equals the second child's rating, so it does not need more.

## Constraints

- `n == ratings.length`
- `1 <= n <= 2 * 10^4`
- `0 <= ratings[i] <= 2 * 10^4`

## Hints

<details><summary>Hint 1</summary>

Initialize every child to 1 candy.

</details>

<details><summary>Hint 2</summary>

Left-to-right pass: if rating > left neighbor's, set candy = left neighbor's candy + 1.

</details>

<details><summary>Hint 3</summary>

Right-to-left pass: if rating > right neighbor's, set candy = max(current, right neighbor's candy + 1).

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int n;
    cin >> n;
    vector<int> ratings(n);
    for (int i = 0; i < n; i++) cin >> ratings[i];

    // Write your solution here.
    // Print the minimum total candies.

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
        int[] ratings = new int[n];
        for (int i = 0; i < n; i++) ratings[i] = sc.nextInt();

        // Write your solution here.
        // Print the minimum total candies.
    }
}

```

**python**

```python
def main():
    n = int(input())
    ratings = list(map(int, input().split()))

    # Write your solution here.
    # Print the minimum total candies.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const n = parseInt(data[0]);
const ratings = data[1].split(/\s+/).map(Number);

// Write your solution here.
// Print the minimum total candies.

```

## Sample test cases

**Test 1**

Input:

```
3
1 0 2
```

Expected output:

```
5
```

