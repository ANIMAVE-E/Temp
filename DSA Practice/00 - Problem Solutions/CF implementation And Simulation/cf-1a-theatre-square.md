# Theatre Square

Difficulty: **Beginner** · Level 1 · 7 min read · Tags: math, implementation, simulation · Category: CF implementation And Simulation

> Replacing a flagstone-counting loop with ceiling division, and watching out for 64 bit overflow.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1a-theatre-square  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1a-theatre-square

## 1. Problem Statement

A theatre square is n meters long and m meters wide. We need to cover it completely using square flagstones. Each flagstone is a by a meters. A flagstone cannot be broken or cut. A flagstone can hang over the edge of the square, but the square must still end up fully covered. We need to find the smallest number of flagstones that does the job.

![The whole n by m square must be covered by whole a by a flagstones, overhang is allowed.](../images/cf-1a-theatre-square/1786228741061-388974666.png)

*The whole n by m square must be covered by whole a by a flagstones, overhang is allowed.*

| Field | Detail |
|---|---|
| Problem Summary | Given the square's length n, its width m, and the flagstone size a, find the minimum number of flagstones needed to cover the whole square. |
| Input | Three integers n, m, and a, all on one line. |
| Output | One integer, the minimum number of flagstones. |
| Constraints | n, m, and a are each between 1 and 1000000000. |
| Requirements | Flagstones cannot be broken or rotated to a different size. They may stick out past the edge of the square. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Ceiling division. The classic covering problem, applied along two directions and multiplied together. |
| Difficulty | Beginner |
| Tags | Math, Implementation, Simulation |
| Interview Focus | Rounding division up correctly, and remembering that the final answer can be too large for a 32 bit integer. |

---

## 3. Understand the Problem

Picture the square laid out on the floor. We place flagstones in rows and columns, lining up their edges. Since a flagstone cannot be cut, the last flagstone in each row and each column often sticks out past the edge of the square a little. That overhang is allowed. Because the flagstones line up in a grid, the total count is simply the number of flagstones needed along the length, multiplied by the number needed along the width.

> **A Simple Way to Picture This**
> 
> Imagine tiling a bathroom floor with square tiles that are bigger than what is left at the edge. You still use a whole tile even if most of it hangs off the wall. You never cut a tile to make it fit exactly. This problem asks exactly that question, just for two directions at once.

---

## 4. Understand with Examples

### Example: n = 6, m = 6, a = 4

Along the width, one flagstone covers 4 meters, which is not enough for 6 meters. Two flagstones cover 8 meters, which is enough, with 2 meters of overhang. The same is true along the height. So we need 2 flagstones along each direction, giving 2 times 2, which is 4 flagstones in total.

![For a 6 by 6 square with 4 by 4 flagstones, 2 flagstones per side gives 4 flagstones total.](../images/cf-1a-theatre-square/1786228744740-291588928.png)

*For a 6 by 6 square with 4 by 4 flagstones, 2 flagstones per side gives 4 flagstones total.*

### Example: n = 1, m = 1, a = 1000000000

Even though the flagstone is huge compared to the square, we still need exactly one flagstone along each direction, since one flagstone already covers more than enough length. The answer is 1.

### Example: n = 1000000000, m = 1000000000, a = 1

Here the flagstones are tiny compared to the square. We need exactly 1000000000 flagstones along each direction. The total is 1000000000 multiplied by 1000000000, which is a huge number, 10 to the power of 18.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: Covering the square is really two separate one dimensional problems, one along the length, one along the width, and the answers multiply.  
>   
> Observation 2: For a single direction, if the length divides evenly by the flagstone size, we need exactly length divided by size flagstones.  
>   
> Observation 3: If it does not divide evenly, we still need one extra flagstone to cover the small leftover piece, since a flagstone cannot be cut smaller.  
>   
> Observation 4: This rounding up behavior has a name, ceiling division, and it can be computed directly with a small formula instead of a loop.

![One flagstone is not enough for a length of 6 with size 4, so a second flagstone is needed even though it overhangs.](../images/cf-1a-theatre-square/1786228752419-782407443.png)

*One flagstone is not enough for a length of 6 with size 4, so a second flagstone is needed even though it overhangs.*

![If the length divides evenly by the flagstone size, no extra flagstone is needed. Otherwise, one more flagstone covers the leftover.](../images/cf-1a-theatre-square/1786228759183-209784882.png)

*If the length divides evenly by the flagstone size, no extra flagstone is needed. Otherwise, one more flagstone covers the leftover.*

This means the whole problem comes down to computing a ceiling division twice, once for each direction, and multiplying the two results.

---

## 6. Brute Force Solution

The direct way to find how many flagstones are needed along one direction is to place them one at a time and count, stopping once the covered length reaches or passes the target length.

### Step by step algorithm

- Start with covered length at 0 and a count of 0.
- While the covered length is still less than the target length, add one flagstone size to covered, and add 1 to the count.
- Once covered reaches or passes the target, the count is the number of flagstones needed for that direction.
- Do this once for n and once for m, then multiply the two counts together.

![The brute force method adds one flagstone at a time until the length is fully covered.](../images/cf-1a-theatre-square/1786228767301-196736995.png)

*The brute force method adds one flagstone at a time until the length is fully covered.*

**python**

```python
def flagstones_for_side(length, size):
    # count one flagstone at a time until the whole side is covered
    covered = 0
    count = 0
    while covered < length:
        covered += size
        count += 1
    return count


def main():
    n, m, a = map(int, input().split())
    print(flagstones_for_side(n, a) * flagstones_for_side(m, a))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static long flagstonesForSide(long length, long size) {
        long covered = 0;
        long count = 0;
        while (covered < length) {
            covered += size;
            count++;
        }
        return count;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong();
        long m = sc.nextLong();
        long a = sc.nextLong();
        System.out.println(flagstonesForSide(n, a) * flagstonesForSide(m, a));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long flagstonesForSide(long long length, long long size) {
    long long covered = 0;
    long long count = 0;
    while (covered < length) {
        covered += size;
        count++;
    }
    return count;
}

int main() {
    long long n, m, a;
    cin >> n >> m >> a;
    cout << flagstonesForSide(n, a) * flagstonesForSide(m, a) << "\n";
    return 0;
}
```

### Why the code is written this way

- The loop condition checks covered less than length, so it stops exactly when the length is fully covered, including any overhang on the final flagstone.
- Everything uses a wide integer type, since the count for one direction can already be as large as 1000000000.
- The same helper function is reused for both directions, since the logic is identical, only the numbers differ.

---

## 7. Analyze the Brute Force

This method is correct, since it directly simulates placing flagstones one at a time until the length is covered.

> **Time and Space Complexity**
> 
> Time: O(length divided by size) for one direction. In the worst case, with a length of 1000000000 and a flagstone size of 1, that loop runs 1000000000 times, and we need to do this twice.  
> Space: O(1), only a couple of counters are used.

![With n = m = 1000000000 and a = 1, the answer reaches 10 to the power of 18, far too slow for a counting loop and too large for a 32 bit integer.](../images/cf-1a-theatre-square/1786228774349-657107926.png)

*With n = m = 1000000000 and a = 1, the answer reaches 10 to the power of 18, far too slow for a counting loop and too large for a 32 bit integer.*

This is where the brute force method becomes a real problem, not just a slow one. A loop of up to 1000000000 steps, run twice, is already too slow to finish quickly. We need a method that answers each direction in a single step.

---

## 8. Optimize the Solution

Counting one flagstone at a time is the same as dividing the length by the flagstone size and rounding up. Rounding up a division, without using floating point numbers, can be done with one small formula.

- Take the length and the flagstone size for one direction.
- Add the flagstone size minus 1 to the length, then divide by the flagstone size using integer division.
- This gives the same answer as counting one at a time, but in a single step.
- Do this once for n and once for m, then multiply the two results.

---

## 9. Optimized Solution

### Dry run for n = 6, a = 4

Add 4 minus 1, which is 3, to 6, giving 9. Divide 9 by 4 using integer division, which drops any remainder, giving 2. This matches the 2 flagstones we counted by hand earlier.

### Why This Works

Integer division on its own always rounds down. Adding size minus 1 before dividing pushes any leftover amount just far enough that it rounds up to the next whole flagstone, without ever changing the answer when the division was already exact.

![The optimized method computes ceiling division for each direction directly, then multiplies the two results.](../images/cf-1a-theatre-square/1786228785346-651522002.png)

*The optimized method computes ceiling division for each direction directly, then multiplies the two results.*

### Code walkthrough

**python**

```python
def ceil_div(x, a):
    # rounds a division up, without using floating point
    return (x + a - 1) // a


def main():
    n, m, a = map(int, input().split())
    print(ceil_div(n, a) * ceil_div(m, a))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static long ceilDiv(long x, long a) {
        return (x + a - 1) / a;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong();
        long m = sc.nextLong();
        long a = sc.nextLong();
        System.out.println(ceilDiv(n, a) * ceilDiv(m, a));
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long ceilDiv(long long x, long long a) {
    return (x + a - 1) / a;
}

int main() {
    long long n, m, a;
    cin >> n >> m >> a;
    cout << ceilDiv(n, a) * ceilDiv(m, a) << "\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already answers each direction in a single step, so there is no more algorithm work to remove. The one thing that still needs care is the data type used to store the answer.

### Why the data type matters here

The final answer can be as large as 1000000000 multiplied by 1000000000, which is 10 to the power of 18. A regular 32 bit integer can only hold values up to about 2 times 10 to the power of 9, so it would overflow and give a wrong, often negative, answer. A 64 bit integer type must be used for every value involved in the calculation, not just the final answer.

> **Why There Is Only One Real Rule Here**
> 
> This problem has exactly one formula, ceiling division, applied twice and multiplied. There is nothing left to combine or simplify further. The only thing further optimization can offer here is making sure the arithmetic does not silently overflow.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (count flagstones with a loop) | O(n/a + m/a) | O(1) | Correct for small inputs, but far too slow once n or m is large and a is small. |
| Optimized (ceiling division formula) | O(1) | O(1) | The expected answer. Always fast, regardless of how large n, m, and a are. |

---

## 12. Key Takeaways

The core idea is ceiling division, computing how many whole units are needed to cover a length, including a partial leftover piece, without using a loop or floating point numbers.

### Common Mistakes

- Using a 32 bit integer type for n, m, a, or the final answer. The answer can reach 10 to the power of 18, which needs a 64 bit type in every language.
- Using floating point division and rounding, for example dividing then rounding up with a decimal function. This can give the wrong answer due to tiny rounding errors at very large values, where the safer integer formula never has this problem.
- Forgetting that overhang is allowed, and trying to find a flagstone size that divides evenly, which this problem never asks for.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| n, m, and a all equal to 1 | Exactly 1 flagstone is needed. |
| a much larger than n and m | Still exactly 1 flagstone needed along each direction, since one flagstone already covers more than enough. |
| a equal to 1, n and m at their largest, 1000000000 | The answer reaches 10 to the power of 18, the classic case that needs 64 bit integers. |
| n or m exactly divisible by a | No overhang needed along that direction, the ceiling division formula still gives the exact right count. |

### Interview Tips

This problem is a good test of whether you reach for a loop by habit or recognize a covering problem as ceiling division right away. Mentioning the overflow risk before being asked about it is a strong signal, since it shows you are thinking about the actual size of the numbers, not just the logic.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid using a loop, think about the ceiling division formula directly.  
> If they say what if the square could be covered by rectangular tiles instead of square ones, think about applying the same ceiling division separately to each side, with two different tile dimensions.  
> If they say why did your answer come out negative, think about integer overflow, and switch every value to a 64 bit type.

### Interview Follow up Questions

- What would change if the flagstones were rectangles instead of squares?
- How would you find the minimum number of flagstones if some overhang was not allowed on one particular side?
- Can you compute the total wasted area covered by overhang, using only the values n, m, and a?
- What is the largest possible answer for this problem, given the stated constraints?

### Pattern Connections

- Any covering or packing problem where whole units must fully cover a length, allowing the last unit to overhang.
- Pagination style problems, such as finding how many pages of a fixed size are needed to hold a given number of items.
- Any problem where the answer must be checked for overflow because it comes from multiplying two large bounds together.

> **Complexity Summary**
> 
> The optimized method runs in O(1) time and O(1) space, computing both directions with two ceiling divisions and one multiplication, regardless of how large n, m, and a are.

---

## 13. Final Summary

- Pattern: ceiling division, applied once per direction, then multiplied.
- Core Idea: the number of flagstones needed along one direction is the length divided by the flagstone size, rounded up, computed as (length plus size minus 1) divided by size using integer division.
- Time: O(1) for the optimized method. O(n/a + m/a) for the brute force count.
- Space: O(1) for both methods.
- Most Important Observation: the final answer can reach 10 to the power of 18, so every value used in the calculation must be a 64 bit integer type.
- Interview Difficulty: easy in concept, but a great small example of both ceiling division and overflow awareness.
- One line memory trick: round each side up, then multiply, and always use 64 bit numbers.

---

# Practice in the code editor

## Problem

Theatre Square in the capital city of Berland has a rectangular shape of size n by m meters. On the occasion of the city's anniversary, it was decided to pave the Square with square granite flagstones. Each flagstone has size a by a meters.

What is the least number of flagstones needed to pave the Square?

Rules:
- It is allowed to cover an area larger than the Theatre Square, but the whole Square has to be covered.
- Flagstones cannot be broken or cut.
- The sides of the flagstones must be parallel to the sides of the Square.

The answer can be as large as 10^18, so it needs a 64 bit integer.

Input format: A single line contains three positive integers n, m and a.

Output format: Print a single integer, the minimum number of flagstones needed.

## Examples

**Example 1**

```
Input:  n = 6, m = 6, a = 4
Output: 4
```

Along the side of length 6 we need ceil(6 / 4) = 2 flagstones, and along the other side of length 6 also 2. In total 2 * 2 = 4 flagstones, which hang over the edges of the Square.
**Example 2**

```
Input:  n = 7, m = 5, a = 3
Output: 6
```

We need ceil(7 / 3) = 3 flagstones along one side and ceil(5 / 3) = 2 along the other, so 3 * 2 = 6 flagstones.
**Example 3**

```
Input:  n = 10, m = 10, a = 3
Output: 16
```

Each side needs ceil(10 / 3) = 4 flagstones, so 4 * 4 = 16 flagstones are needed.

## Constraints

- `1 <= n, m, a <= 10^9`

## Hints

<details><summary>Hint 1</summary>

Think of covering the length and covering the width as two separate problems, then multiply the results.

</details>

<details><summary>Hint 2</summary>

For one direction, the number of flagstones is the length divided by the flagstone size, rounded up.

</details>

<details><summary>Hint 3</summary>

Rounding a division up without floating point can be done as (length + size - 1) divided by size, using integer division. Use a 64 bit integer type for every value, since the final answer can be very large.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    long long n, m, a;
    cin >> n >> m >> a;

    // Write your solution here.
    // Find how many a x a flagstones are needed to cover an n x m square.
    // Careful: the answer can be larger than what a 32-bit int can hold.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long n = sc.nextLong();
        long m = sc.nextLong();
        long a = sc.nextLong();

        // Write your solution here.
        // Find how many a x a flagstones are needed to cover an n x m square.
        // Careful: the answer can be larger than what a 32-bit int can hold.
    }
}

```

**python**

```python
def main():
    n, m, a = map(int, input().split())

    # Write your solution here.
    # Find how many a x a flagstones are needed to cover an n x m square.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const [n, m, a] = require('fs').readFileSync(0, 'utf-8').trim().split(/\s+/).map(BigInt);

// Write your solution here.
// Find how many a x a flagstones are needed to cover an n x m square.
// Careful: use BigInt, since the answer can exceed Number.MAX_SAFE_INTEGER.

```

## Sample test cases

**Test 1**

Input:

```
6 6 4
```

Expected output:

```
4
```
**Test 2**

Input:

```
1 1 1000000000
```

Expected output:

```
1
```

