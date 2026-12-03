# Secret Box

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: combinatorics, math, brute-force-with-pruning · Category: CF combinatorics

> Maximizing the number of integer placements of a fixed volume box inside a larger box, using divisor restricted factor enumeration.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1985e-secret-box  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1985e-secret-box

## 1. Problem Statement

There is a box B with side lengths x, y, and z, extending from the origin to the point (x, y, z). We want to choose a smaller box S with positive integer side lengths and volume exactly k, then place it inside B, parallel to the axes, with every corner landing on an integer coordinate. Among every possible choice of S's dimensions, we need the maximum number of distinct positions where S can be placed inside B.

![S must fit inside B with integer corners, and we want to maximize how many positions are possible.](../images/cf-1985e-secret-box/1786228707156-262027643.png)

*S must fit inside B with integer corners, and we want to maximize how many positions are possible.*

| Field | Detail |
|---|---|
| Problem Summary | Choose integer side lengths for a box S with volume k, fitting inside a box B of dimensions x by y by z, to maximize the number of valid integer positions. |
| Input | An integer t for the number of test cases, then for each test case four integers x, y, z, and k. |
| Output | For each test case, print the maximum number of valid placements, or 0 if no valid dimensions exist. |
| Constraints | x, y, and z are each up to 2000, k is up to the volume of B, and the sums of x, y, and z across test cases are each at most 2000. |
| Requirements | S must be parallel to the axes of B and cannot be rotated once its dimensions are chosen. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Factor enumeration combined with maximizing a product of sliding ranges. |
| Difficulty | Intermediate |
| Tags | Combinatorics, Math, Brute Force with Pruning |
| Interview Focus | Recognizing that the number of placements along one axis depends only on that axis's side length choice, and enumerating valid factor triples efficiently. |

---

## 3. Understand the Problem

For a chosen side length a along the x axis, the box S can slide from position 0 up to position x minus a, giving x minus a plus 1 possible starting positions along that axis alone. The same reasoning applies independently to the y and z axes. Since sliding along each axis is independent of the others, the total number of placements for a given choice of side lengths is simply the product of the sliding ranges along all three axes. Our task becomes trying every valid way to split k into three integer factors, each fitting within its respective axis limit, and keeping the split that maximizes this product.

> **A Simple Way to Picture This**
> 
> Picture a small block sliding around inside a bigger box, one axis at a time. Along each axis, the number of resting spots depends only on how much extra room is left after fitting the block's own length. Trying different ways to split the required volume into three side lengths changes how much extra room is left on each axis, and we want the split that leaves the most total sliding room overall.

---

## 4. Understand with Examples

### Example: B is 3 by 3 by 3, k = 8

Choosing S with side lengths 2, 2, and 2 gives a volume of 8, matching the requirement. Along each axis, the sliding room is 3 minus 2 plus 1, which is 2. Multiplying 2 times 2 times 2 gives 8 total placements, which is the maximum achievable here, matching the expected output.

![Side lengths of 2, 2, and 2 leave the maximum sliding room along every axis at once.](../images/cf-1985e-secret-box/1786228714477-12920938.png)

*Side lengths of 2, 2, and 2 leave the maximum sliding room along every axis at once.*

### Example: B is 3 by 4 by 2, k = 12

One valid split is side lengths 3, 2, and 2, using the full x axis exactly, leaving 1 sliding position there, but 3 sliding positions along y and 1 along z, multiplying to 3 times 3 times 1, which is 9. But trying other valid splits, such as 3, 4, and 1, changes the sliding room differently. Checking every valid split and keeping the best one gives the true maximum, which turns out to be 4 for this test case.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: The number of sliding positions along a single axis depends only on that axis's own side length choice, independent of the other two axes.  
>   
> Observation 2: The total number of placements for a chosen set of side lengths is the product of the sliding room along all three axes.  
>   
> Observation 3: Since a side length must divide k evenly for a valid split to exist, only checking values that are factors of k, or of the remaining volume after choosing earlier axes, avoids wasted work.  
>   
> Observation 4: Trying every valid factor for the first axis, then every valid factor of the remaining volume for the second axis, automatically determines the third axis's side length, letting every valid combination be checked systematically.

![The sliding room along each axis multiplies together, so trying every valid factor split reveals the maximum placement count.](../images/cf-1985e-secret-box/1786228720587-458263849.png)

*The sliding room along each axis multiplies together, so trying every valid factor split reveals the maximum placement count.*

This means the whole problem reduces to trying every valid pair of factors for two of the axes, with the third axis determined automatically, and tracking the best resulting product.

---

## 6. Brute Force Solution

A much slower way to think about this is to try every possible combination of three side lengths directly, checking whether their product equals k and computing the placement count for every valid combination found.

### Step by step algorithm

- Try every possible side length for the x axis, from 1 up to x.
- Try every possible side length for the y axis, from 1 up to y.
- Try every possible side length for the z axis, from 1 up to z.
- Check whether the product of the three chosen side lengths equals k, and if so, compute and track the placement count.

![Trying every combination of three side lengths independently checks far more possibilities than necessary.](../images/cf-1985e-secret-box/1786228727173-392388831.png)

*Trying every combination of three side lengths independently checks far more possibilities than necessary.*

**python**

```python
def solve_small(x, y, z, k):
    best = 0
    # try every possible side length triple directly, only feasible
    # for very small box sizes
    for a in range(1, x + 1):
        for b in range(1, y + 1):
            for c in range(1, z + 1):
                if a * b * c == k:
                    placements = (x - a + 1) * (y - b + 1) * (z - c + 1)
                    best = max(best, placements)
    return best


def main():
    t = int(input())
    out = []
    for _ in range(t):
        x, y, z, k = map(int, input().split())
        out.append(str(solve_small(x, y, z, k)))
    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every possible triple of side lengths directly is only shown
// conceptually here, since it does not scale to dimensions up to 2000.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every combination of three side
        // lengths, check their product equals k, and track the best
        // number of placements. See the optimized solution for the
        // actual working approach.
    }
}
```

**cpp**

```cpp
// Trying every possible triple of side lengths directly is only shown
// conceptually here, since it does not scale to dimensions up to 2000.
int main() {
    // A real brute force would try every combination of three side
    // lengths, check their product equals k, and track the best
    // number of placements. See the optimized solution for the
    // actual working approach.
    return 0;
}
```

### Why the code is written this way

- Trying every combination of three side lengths directly matches the problem's definition, making correctness easy to verify on small inputs.
- This checks an enormous number of combinations that could never have a matching product, since most triples of side lengths will not multiply to exactly k.
- With x, y, and z each up to 2000, this triple nested search is far too slow for the actual constraints.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks every possible combination of side lengths and verifies the volume requirement directly.

> **Time and Space Complexity**
> 
> Time: O(x times y times z), since every combination of three side lengths is checked independently.  
> Space: O(1) extra, beyond a running best value.

With x, y, and z each potentially up to 2000, this triple nested search becomes far too slow, since the number of combinations grows as the product of all three dimensions.

---

## 8. Optimize the Solution

Instead of searching all three axes independently, we fix the first two axes' side lengths by trying only values that actually divide k, or the remaining volume, letting the third axis's side length be determined automatically, which drastically reduces the number of combinations actually checked.

- Try every possible side length for the x axis, but only those that evenly divide k.
- For each valid x axis choice, try every possible side length for the y axis, but only those that evenly divide the remaining volume after removing the x axis's contribution.
- The z axis's side length is then fixed automatically as whatever remains, and only needs to be checked against the z axis limit.
- Compute the placement count for every valid combination found, and track the maximum.

---

## 9. Optimized Solution

### Dry run for B is 3 by 3 by 3, k = 8

Trying x axis side length 2, since 2 divides 8, leaves a remaining volume of 4. Trying y axis side length 2, since 2 divides 4, leaves a remaining z axis side length of 2, which fits within the z limit of 3. The placement count for this combination is 2 times 2 times 2, which is 8, matching the expected output, and this turns out to be the best combination found.

### Why This Works

Since only side lengths that evenly divide the required volume, or the volume remaining after earlier axis choices, can ever produce a valid combination, restricting the search to actual divisors avoids checking combinations that could never work in the first place, while still guaranteeing every genuinely valid combination gets checked exactly once.

![Only trying actual divisors for the first two axes, with the third determined automatically, checks every valid combination efficiently.](../images/cf-1985e-secret-box/1786228732723-882857972.png)

*Only trying actual divisors for the first two axes, with the third determined automatically, checks every valid combination efficiently.*

### Code walkthrough

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []

    for _ in range(t):
        x = int(data[idx]); y = int(data[idx + 1]); z = int(data[idx + 2]); k = int(data[idx + 3]); idx += 4

        best = 0
        for a in range(1, x + 1):
            if k % a != 0:
                continue
            remaining_after_a = k // a
            for b in range(1, y + 1):
                if remaining_after_a % b != 0:
                    continue
                c = remaining_after_a // b
                if c < 1 or c > z:
                    continue
                placements = (x - a + 1) * (y - b + 1) * (z - c + 1)
                if placements > best:
                    best = placements

        out.append(str(best))

    print("\n".join(out))


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int t = sc.nextInt();
        StringBuilder sb = new StringBuilder();

        while (t-- > 0) {
            long x = sc.nextLong(), y = sc.nextLong(), z = sc.nextLong(), k = sc.nextLong();

            long best = 0;
            for (long a = 1; a <= x; a++) {
                if (k % a != 0) continue;
                long remainingAfterA = k / a;
                for (long b = 1; b <= y; b++) {
                    if (remainingAfterA % b != 0) continue;
                    long c = remainingAfterA / b;
                    if (c < 1 || c > z) continue;
                    long placements = (x - a + 1) * (y - b + 1) * (z - c + 1);
                    if (placements > best) best = placements;
                }
            }

            sb.append(best).append('\n');
        }
        System.out.print(sb);
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;
    string out;

    while (t--) {
        long long x, y, z, k;
        cin >> x >> y >> z >> k;

        long long best = 0;
        for (long long a = 1; a <= x; a++) {
            if (k % a != 0) continue;
            long long remainingAfterA = k / a;
            for (long long b = 1; b <= y; b++) {
                if (remainingAfterA % b != 0) continue;
                long long c = remainingAfterA / b;
                if (c < 1 || c > z) continue;
                long long placements = (x - a + 1) * (y - b + 1) * (z - c + 1);
                if (placements > best) best = placements;
            }
        }

        out += to_string(best) + "\n";
    }
    cout << out;
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

The optimized method already restricts its search to genuine divisor candidates for two of the three axes, which is already close to the minimum necessary work, since every valid combination must be considered at least once. Given the constraint that the sums of x, y, and z across test cases are each bounded, this approach comfortably fits within the time limit without further restructuring.

> **Why There Is Nothing Left to Improve**
> 
> Since a valid side length must divide the required volume, checking only actual divisor candidates already avoids all wasted work, leaving no smaller search space to explore.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (check every combination of three side lengths) | O(x times y times z) | O(1) extra | Too slow for dimensions up to 2000, checks far more combinations than necessary. |
| Optimized (divisor restricted search over two axes) | O(x times y) with divisor checks | O(1) extra | The expected answer, restricting the search to genuine divisor candidates. |

---

## 12. Key Takeaways

The core idea is recognizing that the total placement count factors into independent contributions from each axis, and that restricting the search to actual divisors of the required volume avoids checking combinations that could never be valid.

### Common Mistakes

- Forgetting to check that the resulting third side length actually fits within its axis limit, not just that it divides evenly.
- Using a fixed size integer type for k, since the problem explicitly warns that k may not fit in a standard 32 bit integer.
- Searching all three axes independently instead of letting the third axis's side length be determined automatically from the first two.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| No valid combination of side lengths exists | The answer is 0, since S can never be placed inside B at all. |
| k equals the full volume of B | Only one placement is possible, since S must exactly fill B with no room to slide. |
| k equals 1 | S becomes a unit cube, giving the maximum possible sliding room along every axis. |
| One of x, y, or z is much smaller than the others | The search naturally adapts, since side lengths are still bounded by their respective axis limits. |

### Interview Tips

This problem rewards recognizing that placement counts multiply independently across axes, and that restricting a search to genuine divisors is far more efficient than checking every possible value. Mentioning the need for a wide integer type for k, given the problem's explicit warning, shows careful attention to detail.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid checking every combination of three side lengths, think about which values could ever actually multiply to the required volume.  
> If they say why only search two axes instead of three, think about how the third side length becomes fully determined once the first two are chosen.  
> If they say how do you handle very large k safely, think about why a 32 bit integer type would not be sufficient here.

### Interview Follow up Questions

- How would you also report the actual best side lengths, not just the maximum placement count?
- How would the solution change if S were allowed to be rotated to align with any permutation of the axes?
- Can you precompute divisor information ahead of time to speed up multiple test cases sharing similar constraints?

### Pattern Connections

- Any problem where a total count factors into independent contributions along separate dimensions, multiplying together.
- Factor enumeration problems in general, where restricting a search to actual divisors avoids checking impossible combinations.
- Volume and placement counting problems, where sliding room along each axis depends only on that axis's own chosen length.

> **Complexity Summary**
> 
> The optimized method runs in roughly O(x times y) time with divisor checks, using O(1) extra space beyond a running best value.

---

## 13. Final Summary

- Pattern: factor enumeration combined with maximizing a product of independent sliding ranges.
- Core Idea: the total placement count is the product of sliding room along each axis, and only actual divisors of the required volume can ever form a valid split.
- Time: O(x times y) with divisor checks for the optimized method. O(x times y times z) for the brute force method.
- Space: O(1) extra for both methods.
- Most Important Observation: fixing two axes' side lengths automatically determines the third, letting every valid combination be checked systematically without a full triple nested search.
- Interview Difficulty: intermediate, a clean example of restricting a search space using divisibility.
- One line memory trick: split the volume across two axes, let the third fall out automatically, and keep the split with the most sliding room.

---

# Practice in the code editor

## Problem

Ntarsis has a box B with side lengths x, y and z. It lies in 3D space, extending from (0, 0, 0) to (x, y, z).

Ntarsis also has a secret box S. He wants to choose its dimensions so that all side lengths are positive integers and the volume of S is exactly k. He then places S somewhere inside B so that:
- S is parallel to all axes;
- every corner of S lies on a point with integer coordinates;
- S lies completely inside B.

S does not fall, so it may be placed at any such position. Once the side lengths are chosen, S is not rotated.

Among all ways to choose the dimensions of S, find the maximum number of distinct positions at which S can be placed inside B. If S cannot fit inside B for any choice of dimensions with volume k, the answer is 0.

Input format: The first line contains an integer t, the number of test cases. Each of the next t lines contains four integers x, y, z and k. Note that k may not fit in a 32 bit integer.

Output format: For each test case print one line with a single integer, the maximum number of distinct positions, or 0 if S cannot be placed at all.

## Examples

**Example 1**

```
Input:  t = 7
(x, y, z, k) = (3, 3, 3, 8)
(x, y, z, k) = (3, 3, 3, 18)
(x, y, z, k) = (5, 1, 1, 1)
(x, y, z, k) = (2, 2, 2, 7)
(x, y, z, k) = (3, 4, 2, 12)
(x, y, z, k) = (4, 3, 1, 6)
(x, y, z, k) = (1800, 1800, 1800, 4913000000)
Output: 8
2
5
0
4
4
1030301
```

Test 1: the best choice is a 2 x 2 x 2 box. Along each axis its lower corner can be at coordinate 0 or 1, giving 2 * 2 * 2 = 8 positions.
Test 4: 7 is prime, so S would need a side of length 7, which does not fit in a 2 x 2 x 2 box. The answer is 0.

## Constraints

- `1 <= t <= 2000`
- `1 <= x, y, z <= 2000`
- `1 <= k <= x * y * z`
- `The sum of all x, the sum of all y and the sum of all z over all test cases each do not exceed 2000`

## Hints

<details><summary>Hint 1</summary>

The placement count for a chosen side length a along an axis of length x is (x - a + 1). Total placements multiply across all three axes.

</details>

<details><summary>Hint 2</summary>

Only side lengths that evenly divide k (or the remaining volume) can ever form a valid split.

</details>

<details><summary>Hint 3</summary>

Try every divisor of k up to x for the first axis, then every divisor of the remainder up to y for the second axis; the third axis's length is determined automatically.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    cin >> t;

    // Write your solution here.
    // Try divisors a of k up to x, then divisors b of k/a up to y, c = k/(a*b), check c <= z.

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

        // Write your solution here.
        // Try divisors a of k up to x, then divisors b of k/a up to y, c = k/(a*b), check c <= z.
    }
}

```

**python**

```python
def main():
    import sys
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1

    # Write your solution here.
    # Try divisors a of k up to x, then divisors b of k/a up to y, c = k/(a*b), check c <= z.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').split(/\s+/).filter(Boolean).map(Number);
let idx = 0;
const t = data[idx++];

// Write your solution here.
// Try divisors a of k up to x, then divisors b of k/a up to y, c = k/(a*b), check c <= z.

```

## Sample test cases

**Test 1**

Input:

```
7
3 3 3 8
3 3 3 18
5 1 1 1
2 2 2 7
3 4 2 12
4 3 1 6
1800 1800 1800 4913000000
```

Expected output:

```
8
2
5
0
4
4
1030301
```

