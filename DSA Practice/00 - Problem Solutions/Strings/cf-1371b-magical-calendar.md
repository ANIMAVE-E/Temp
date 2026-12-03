# Magical Calendar

Difficulty: **Intermediate** · Level 2 · 15 min read · Tags: Math, Combinatorics, Constructive Algorithms, Codeforces · Category: Strings

> A shape counting problem across a range of grid widths, solved with a triangular number formula once connectivity is proven automatic below a threshold.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1371b-magical-calendar  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1371b-magical-calendar

## Problem Statement

## Problem Statement

A magical calendar lets you choose any week length k between 1 and r. Given that choice, painting n consecutive days fills a grid row by row, wrapping to a new row every time a row reaches column k. You also choose which day of the week the painting starts on.

A painting is valid only if all its painted cells are connected by shared sides. Two paintings count as the same shape if one can be slid, without rotating, to exactly match the other. Count how many distinct valid shapes are reachable across every choice of week length from 1 to r and every valid starting day.

| Constraint | Value |
|---|---|
| Days to paint n | 1 to 10^9 |
| Maximum week length r | 1 to 10^9 |
| Test cases | up to 1000 |

> **Note**
> 
> The answer can be very large, well beyond a 32 bit integer, so a 64 bit integer type is required.

## Pattern Detection

## Pattern Detection

This is a counting problem over two nested choices, a week length and a starting day, where many combinations end up producing identical or invalid results. Whenever a counting problem has this shape, the right first move is to understand exactly one fixed week length in isolation before summing across all of them.

![How the wraparound builds the shape](../images/cf-1371b-magical-calendar/1786229550641-239390153.png)

*Painting wraps to a new row exactly when it runs past the current week's last column.*

- A grid built by wrapping a linear sequence into fixed width rows, with a connectivity requirement, is a strong hint to think about how consecutive rows can fail to touch.
- Since translations of the same shape are considered identical, focus on the sequence of row lengths and their column alignment, not on absolute position.

## Understand the Problem

## Understand the Problem

![When two consecutive rows stay connected](../images/cf-1371b-magical-calendar/1786229552836-207465525.png)

*The first row ends at the week's last column, later rows start at column 1, connectivity depends on whether they share a column.*

For a fixed week length k, choosing a starting day fixes the first row to occupy the rightmost few columns of the week, ending exactly at column k. Every following row, if any, starts fresh at column 1. The very last row only partially fills its columns unless the painting happens to end exactly on the week's last day.

If the whole painting fits inside one row, there is nothing to check, it is automatically connected. If it spans more than one row, connectivity depends on whether consecutive rows share at least one column.

> **Note**
> 
> Full width rows in the middle of a multi row painting always touch both their neighbors, since they cover every column. The only place connectivity can actually fail is when the painting has exactly two rows and neither is full width.

## Understand with Examples

## Understand with Examples

Take week length k = 4 and n = 5 painted days, starting on the third day of the week.

![A connected two row painting](../images/cf-1371b-magical-calendar/1786229554799-600875911.png)

*Row 1 covers columns 3 and 4, row 2 covers columns 1 through 3, sharing column 3.*

- Row 1 takes the last 2 columns of the week, columns 3 and 4.
- The remaining 3 days start a new row at column 1, filling columns 1 through 3.
- Row 1 and row 2 both include column 3, so they touch, and the whole shape is connected.

Now compare starting on day 1 instead, with the same k = 4 and n = 5. Row 1 fills all 4 columns, row 2 has just 1 day at column 1. Since row 1 covers every column, it touches row 2 no matter where row 2's single cell lands, so this is connected too, and it is a different shape from the first, since row 1 is full width here instead of 2 cells.

Every one of the 4 possible starting days for k = 4 turns out to give a connected shape, and all 4 are different from each other, since each gives row 1 a different length.

## How Should We Think?

## How Should We Think?

![The split that unlocks the whole problem](../images/cf-1371b-magical-calendar/1786229556945-704067227.png)

*A week shorter than n always forces a valid, distinct shape for every starting day. A week at least as long as n only ever gives the plain straight line.*

> 💡 **Think about it**
> 
> If the week length k is smaller than n, the painting can never fit in a single row, so it always wraps. Suppose it wraps into exactly two rows. The two row lengths always add up to n, which is bigger than k. Can two row lengths that add up to more than k, one of them ending at column k and the other starting at column 1, ever fail to share a column?

- When k is smaller than n, the two row lengths in a two row painting sum to more than k, which is exactly enough overlap to guarantee they share a column, so every starting day gives a connected shape.
- Each starting day gives row 1 a distinct length, from 1 up to k, so all k shapes for this week length are different from each other too.
- When k is at least n, the whole painting always fits in one row, and every such painting is the exact same straight line shape once you slide it into place.

## Brute Force Solution

## Brute Force Solution

For every week length from 1 to r, and every starting day within that week, actually paint the cells, check connectivity, and record the shape after sliding it to a fixed reference corner.

![Direct simulation and shape collection](../images/cf-1371b-magical-calendar/1786229558781-997945842.png)

*Simulate the painting for every week length and every start, keeping only the connected ones as distinct shapes.*

**python**

```python
def paint_and_check(n, k, start_col):
    cells = []
    col, row, remaining = start_col, 0, n
    while remaining > 0:
        take = min(remaining, k - col + 1)
        for i in range(take):
            cells.append((row, col - 1 + i))
        remaining -= take
        row += 1
        col = 1

    cell_set = set(cells)
    seen = {cells[0]}
    stack = [cells[0]]
    while stack:
        r, c = stack.pop()
        for dr, dc in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            nb = (r + dr, c + dc)
            if nb in cell_set and nb not in seen:
                seen.add(nb)
                stack.append(nb)
    if len(seen) != len(cell_set):
        return None  # disconnected

    min_r = min(r for r, c in cells)
    min_c = min(c for r, c in cells)
    return frozenset((r - min_r, c - min_c) for r, c in cells)

def brute_force(n, r):
    shapes = set()
    for k in range(1, r + 1):
        for start in range(1, k + 1):
            shape = paint_and_check(n, k, start)
            if shape is not None:
                shapes.add(shape)
    return len(shapes)
```

This is exactly what confirmed both key facts above, tested against many small values of n and r before trusting either one.

## Analyze the Brute Force

## Analyze the Brute Force

| Piece of the cost | Size |
|---|---|
| Week lengths tried | up to r |
| Starting days per week length | up to k |
| Cells painted per attempt | up to n |
| Total work | up to O(r times n) or worse |

> **Why this fails at scale**
> 
> With n and r each up to 10^9, this is astronomically too slow. It was only ever meant to validate the two structural facts above on tiny cases before relying on a closed form.

## Optimize the Solution

## Optimize the Solution

Split the range of week lengths from 1 to r at n. Every week length below n contributes exactly that many distinct shapes, and every week length at or above n contributes only the single shared straight line shape, counted once no matter how many such week lengths exist.

- If n is greater than r, every week length from 1 to r is below n, so the total is 1 plus 2 plus up to r, which is r times (r plus 1) divided by 2.
- If n is at most r, week lengths from 1 to n minus 1 each contribute that many shapes, summing to (n minus 1) times n divided by 2, and week lengths from n to r all collapse into 1 extra shared shape.

> **Note**
> 
> Both cases reduce to a single triangular number formula, computed directly with no loop over week lengths at all.

## Optimized Solution

## Optimized Solution

![The final O(1) decision](../images/cf-1371b-magical-calendar/1786229560470-194094567.png)

*One comparison between n and r decides which closed form to apply.*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int t;
    scanf("%d", &t);
    while (t--) {
        long long n, r;
        scanf("%lld %lld", &n, &r);

        long long answer;
        if (n > r) {
            long long m = r;
            answer = m * (m + 1) / 2;
        } else {
            long long m = n - 1;
            answer = m * (m + 1) / 2 + 1;
        }

        printf("%lld\n", answer);
    }
    return 0;
}
```

**java**

```java
import java.util.*;
import java.io.*;

public class Main {
    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        int t = Integer.parseInt(br.readLine().trim());
        StringBuilder out = new StringBuilder();
        while (t-- > 0) {
            StringTokenizer st = new StringTokenizer(br.readLine());
            long n = Long.parseLong(st.nextToken());
            long r = Long.parseLong(st.nextToken());

            long answer;
            if (n > r) {
                long m = r;
                answer = m * (m + 1) / 2;
            } else {
                long m = n - 1;
                answer = m * (m + 1) / 2 + 1;
            }

            out.append(answer).append("\n");
        }
        System.out.print(out);
    }
}
```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []
    for _ in range(t):
        n, r = int(data[idx]), int(data[idx + 1])
        idx += 2

        if n > r:
            m = r
            answer = m * (m + 1) // 2
        else:
            m = n - 1
            answer = m * (m + 1) // 2 + 1

        out.append(str(answer))

    print("\n".join(out))

main()
```

Every test case is answered with a couple of arithmetic operations, no loop over week lengths or starting days anywhere.

## Further Optimization (If Possible)

## Further Optimization (If Possible)

The final formula already runs in constant time per test case, so there is nothing left to speed up asymptotically.

The only implementation detail worth double checking is using a 64 bit integer type throughout, since r times (r plus 1) can reach roughly 5 times 10^17 for the largest inputs, far beyond what a 32 bit integer can hold.

## Complexity Comparison

## Complexity Comparison

| Approach | Time | Space | Works for n, r up to 10^9? |
|---|---|---|---|
| Simulate every week length and starting day | up to O(r times n) | O(n) | No, far too slow |
| Closed form triangular number | O(1) | O(1) | Yes, instantly |

The entire speedup comes from proving that every week length below n contributes a predictable count, and every week length at or above n contributes the same single shape, collapsing a double loop into one formula.

## Key Takeaways

## Key Takeaways

- When a shape is defined only up to translation, focus on the sequence of row or segment lengths rather than absolute coordinates.
- In a wrapped grid, a full width row always connects to both of its neighbors, so connectivity failures can only happen at the specific boundary between two partial rows.
- Splitting a counting range at a natural threshold, here whether the week length is smaller or at least as large as n, is a common way to turn two different behaviors into two separate closed forms.
- Watch for cases where many different parameter choices collapse into the exact same final answer, and make sure to count that shared outcome only once.

## Final Summary

## Final Summary

For any week length smaller than n, the painting always wraps, every starting day produces a connected shape, and all of those shapes are distinct, contributing exactly that week length's value to the count. For any week length at least as large as n, the painting fits in a single row, always the same straight line shape no matter which such week length is used.

Summing week lengths from 1 up to min(n minus 1, r), then adding 1 more if week lengths at or above n are still available within r, gives a direct triangular number formula computable in O(1) per test case.

---

The habit worth keeping is recognizing when many configurations collapse to a shared outcome, and separating a parameter's range at the exact threshold where behavior changes, rather than trying to handle every value uniformly.

---

# Practice in the code editor

## Problem

Alice is scheduling practices on a magical calendar. On this calendar a week does not have to contain 7 days: she can choose any integer k with 1 = n the only connected shape is a straight horizontal strip of n cells, which counts once.
- The answer can exceed the range of a 32 bit integer.

Input format:
The first line contains an integer t, the number of test cases. Each of the next t lines contains two integers n and r.

Output format:
For each test case print a single line with the number of different shapes.

## Examples

**Example 1**

```
Input:  t = 3, cases: (n = 3, r = 4), (n = 5, r = 3), (n = 1, r = 1)
Output: 4
6
1
```

Case 1: week length 1 gives a vertical line (1 shape), week length 2 gives 2 bent shapes, and week lengths 3 and 4 add only the horizontal strip of 3 cells, so 1 + 2 + 1 = 4. Case 2: every week length 1, 2, 3 is less than n, giving 1 + 2 + 3 = 6 shapes. Case 3: a single cell, 1 shape.
**Example 2**

```
Input:  t = 1, cases: (n = 4, r = 4)
Output: 7
```

Week lengths 1, 2 and 3 give 1 + 2 + 3 = 6 shapes, and week length 4 adds the horizontal strip, for 7 in total.
**Example 3**

```
Input:  t = 1, cases: (n = 2, r = 5)
Output: 2
```

Week length 1 gives a vertical pair of cells, and every week length from 2 to 5 gives the same horizontal pair. Total 2.

## Constraints

- `1 <= t <= 1000`
- `1 <= n <= 10^9`
- `1 <= r <= 10^9`

## Hints

<details><summary>Hint 1</summary>

A painting that wraps into more than one row is only ever disconnected when it has exactly two rows and they fail to share a column.

</details>

<details><summary>Hint 2</summary>

Work out whether a week length smaller than n can ever produce a disconnected painting, given that the total painted days already exceed the week length.

</details>

<details><summary>Hint 3</summary>

Every week length from 1 up to n - 1 forces wraparound and gives its own set of distinct shapes. Figure out exactly how many.

</details>

<details><summary>Hint 4</summary>

Every week length from n to r never wraps at all, and always gives the exact same shape once slid into place.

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
        long long n, r;
        cin >> n >> r;
        // TODO: if n > r, sum week lengths 1..r. Otherwise sum week
        // lengths 1..(n-1) and add 1 for the shared straight line shape.
        cout << 0 << "\n";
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
            long n = sc.nextLong(), r = sc.nextLong();
            // TODO: if n > r, sum week lengths 1..r. Otherwise sum week
            // lengths 1..(n-1) and add 1 for the shared straight line shape.
            System.out.println(0);
        }
    }
}

```

**python**

```python
import sys

def main():
    data = sys.stdin.read().split()
    idx = 0
    t = int(data[idx]); idx += 1
    out = []
    for _ in range(t):
        n, r = int(data[idx]), int(data[idx + 1])
        idx += 2
        # TODO: if n > r, sum week lengths 1..r. Otherwise sum week
        # lengths 1..(n-1) and add 1 for the shared straight line shape.
        out.append("0")
    print("\n".join(out))

main()

```

**javascript**

```javascript
const lines = require("fs").readFileSync("/dev/stdin", "utf8").split(/\s+/).map(Number);
let idx = 0;
const t = lines[idx++];
const out = [];
for (let tc = 0; tc < t; tc++) {
  const n = lines[idx++], r = lines[idx++];
  // TODO: if n > r, sum week lengths 1..r. Otherwise sum week lengths
  // 1..(n-1) and add 1 for the shared straight line shape.
  out.push("0");
}
console.log(out.join("\n"));

```

## Sample test cases

**Test 1**

Input:

```
3
3 4
5 3
1 1
```

Expected output:

```
4
6
1
```

