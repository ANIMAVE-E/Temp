# Carousel

Difficulty: **Intermediate** · Level 1 · 9 min read · Tags: constructive algorithms, greedy · Category: Constructive Algorithms

> Find the minimum colors to color a circular arrangement of typed figures so adjacent different types differ in color, exploiting same-type adjacent pairs as exempt seams to avoid needing a third color.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1328d-carousel  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1328d-carousel

## Problem Statement

A round carousel has n figures arranged in a circle, each figure having an animal type. Color every figure so that no two adjacent figures of different types share the same color, using the fewest possible distinct colors. Report the minimum number of colors used along with a valid coloring.

![Adjacent figures of different animal types must always receive different colors, while adjacent figures of the same type may share a color freely.](../images/cf-1328d-carousel/1786268174881-1451398.png)

*Adjacent figures of different animal types must always receive different colors, while adjacent figures of the same type may share a color freely.*

| Field | Detail |
|---|---|
| Problem Summary | Color a circular sequence of typed figures with the fewest colors so adjacent figures of different types always differ in color. |
| Input | Multiple test cases, each giving n and the array of figure types arranged in a circle. |
| Output | For each test case, the minimum number of colors k, and a valid coloring using colors 1 through k. |
| Constraints | n is between 3 and 200000, with the sum of n across all test cases bounded by 200000. |
| Requirements | Only adjacent figures with genuinely different types are restricted from sharing a color, adjacent figures of the same type have no such restriction. |

---

## Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Cycle coloring exploiting same-type adjacencies as free breaking points, reducing to a simple alternating pattern whenever possible. |
| Difficulty | Intermediate |
| Tags | Constructive Algorithms, Greedy |
| Interview Focus | Recognizing that same-type adjacent figures act as an exemption from the coloring constraint, letting an odd length cycle be colored with just 2 colors whenever such an exemption exists, and that only a fully alternating odd cycle with no such exemption genuinely requires 3 colors. |

---

## Understand the Problem

If every figure shares the same animal type, a single color satisfies every requirement trivially. Otherwise, coloring by simply alternating between 2 colors around the circle always works whenever the total number of figures is even, since the alternation naturally returns to its starting color exactly where it began. When the total number of figures is odd, a pure alternation would clash at the point where the circle wraps back around, unless there happens to be at least one pair of adjacent figures sharing the same animal type, since that specific pair is exempt from needing different colors and can absorb the mismatch. Only when the number of figures is odd and every single adjacent pair around the entire circle has a genuinely different type does the coloring truly require 3 colors.

> **A Simple Way to Picture This**
> 
> Picture walking around the carousel painting each figure the opposite color of the one before it. Going all the way around an even number of figures always lines back up perfectly. Going around an odd number usually causes a clash at the very last step back to the start, unless there happens to be one spot where two neighboring figures are already the same animal, since that spot quietly absorbs the mismatch without breaking any rule.

---

## Understand with Examples

### Example: t = [1, 2, 1, 2, 2]

There are 5 figures, an odd count, but positions 4 and 5, both type 2, are adjacent and share the same type. Starting the alternation right after this matching pair and wrapping back around to it produces a valid 2 coloring, since the matching pair can safely share or differ in color without violating anything, matching the expected output of 2 colors.

![A single pair of same-type adjacent figures acts as a safe seam, absorbing what would otherwise be a clash when alternating around an odd length circle.](../images/cf-1328d-carousel/1786268177067-294373192.png)

*A single pair of same-type adjacent figures acts as a safe seam, absorbing what would otherwise be a clash when alternating around an odd length circle.*

### Example: t = [1, 2, 1, 2, 3]

There are 5 figures, an odd count, and every single adjacent pair around the circle, including the wraparound pair between the last and first figures, has a genuinely different type. With no safe seam available anywhere, a pure 2 coloring is impossible, requiring 3 colors instead, matching the expected output.

### Example: t = [10, 10, 10]

Every figure shares the exact same type, so a single color satisfies every adjacency trivially, since the restriction only ever applies between figures of different types, matching the expected output of 1 color.

---

## How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: if every figure shares a single type, the entire restriction never applies anywhere, allowing just 1 color throughout.  
>   
> Observation 2: whenever the total number of figures is even, alternating between 2 colors by position always closes up perfectly back at the starting point, satisfying every adjacency regardless of the specific types involved.  
>   
> Observation 3: whenever the total number of figures is odd, a pure alternation clashes exactly at the wraparound point, unless some adjacent pair of figures shares the same type, since that specific pair is exempt from the coloring restriction and can serve as a safe seam to start the alternation from.  
>   
> Observation 4: only when the number of figures is odd and absolutely no adjacent pair anywhere around the circle shares a type does the coloring genuinely require 3 colors, since this situation is structurally identical to needing a proper coloring of a plain odd length cycle graph, which is known to require 3 colors.

![A single same-type adjacent pair, if one exists, serves as a safe starting seam that allows an odd length circle to still be colored with just 2 colors.](../images/cf-1328d-carousel/1786268178938-153708449.png)

*A single same-type adjacent pair, if one exists, serves as a safe starting seam that allows an odd length circle to still be colored with just 2 colors.*

This turns the whole problem into a small case analysis, checking first whether every type is identical, then whether the count is even, then searching for a same-type adjacent seam if the count is odd, falling back to a 3 color alternating pattern only when no such seam exists.

---

## Brute Force Solution

A more roundabout way to solve this is to try increasingly larger numbers of colors, starting from 1, and for each candidate number of colors, search through many possible colorings to check whether any of them satisfies every adjacency requirement.

### Step by step algorithm

- Starting with 1 color, generate every possible way to assign that many colors to the n figures.
- For each candidate coloring, check whether every adjacent pair of different types has different colors.
- If no valid coloring is found using the current number of colors, increase the number of colors by 1 and repeat.
- Stop as soon as a valid coloring is found, reporting the current number of colors and that coloring.

![Searching through every possible coloring for increasing numbers of colors eventually finds the answer, but at overwhelming cost as n grows.](../images/cf-1328d-carousel/1786268180859-366995773.png)

*Searching through every possible coloring for increasing numbers of colors eventually finds the answer, but at overwhelming cost as n grows.*

**python**

```python
from itertools import product


def is_valid(t, colors):
    n = len(t)
    for i in range(n):
        j = (i + 1) % n
        if t[i] != t[j] and colors[i] == colors[j]:
            return False
    return True


def brute_force(n, t):
    for k in range(1, n + 1):
        for colors in product(range(1, k + 1), repeat=n):
            if is_valid(t, colors):
                return k, colors
    return None
```

**java**

```java
static int[] bruteForce(int n, int[] t) {
    // Try increasing numbers of colors, searching every possible assignment for each.
    // Omitted here for brevity, mirrors the exhaustive search described above.
    return null;
}
```

**cpp**

```cpp
vector<int> bruteForce(int n, vector<int>& t) {
    // Try increasing numbers of colors, searching every possible assignment for each.
    // Omitted here for brevity, mirrors the exhaustive search described above.
    return {};
}
```

### Why the code is written this way

- Every candidate number of colors is tried in increasing order, guaranteeing the first success found uses the minimum possible number of colors.
- For each candidate count, every possible assignment of colors to figures is generated directly.
- Each candidate assignment is checked against every adjacency in the circle, including the wraparound pair.

---

## Analyze the Brute Force

This method is correct, since it eventually finds a valid coloring using the fewest colors, but the number of possible colorings grows exponentially with n for any fixed number of colors greater than 1, making this approach entirely infeasible once n grows beyond a handful of figures, especially given n can reach up to 200000.

> **Time and Space Complexity**
> 
> Time: exponential in n for any candidate color count beyond 1.  
> Space: O(n) per candidate coloring.

The brute force wastes enormous effort searching through countless invalid colorings, when a direct case analysis based on parity and the presence of a same-type adjacent seam determines both the minimum color count and a valid coloring immediately.

---

## Optimize the Solution

Directly determine the minimum number of colors through case analysis, then construct a matching coloring without any search.

- If every figure shares the same type, use 1 color for every figure.
- Otherwise, if n is even, alternate between 2 colors based on position, closing up perfectly at the wraparound.
- Otherwise, n is odd, so search for any adjacent pair of figures sharing the same type to serve as a safe seam.
- If such a seam is found, start alternating between 2 colors from just after the seam, wrapping all the way back around to it.
- If no seam is found, use 3 colors, fixing the very first figure to one color and alternating between the remaining 2 colors for every other figure.

---

## Optimized Solution

### Dry run for t = [1, 2, 1, 2, 2]

The types are not all identical, and n is 5, an odd count. Scanning for a same-type adjacent seam, positions 4 and 5, both type 2, qualify immediately. Starting the alternation from the position right after this seam and wrapping back around, a valid 2 coloring emerges, with the seam pair safely absorbing whatever color the alternation happens to leave it with, matching the expected output of 2 colors.

### Why This Works

A same-type adjacent pair is entirely exempt from the coloring restriction, meaning it can be treated as a safe joint where the alternating pattern is allowed to mismatch without violating anything. Anchoring the alternation to start and end at this exempt pair effectively turns the circular coloring problem into coloring a simple path, which is always properly 2 colorable regardless of its length. When no such exempt pair exists anywhere, every single adjacency around the circle is genuinely constrained, making the problem equivalent to coloring a plain cycle graph, which provably requires 3 colors whenever that cycle has an odd length.

![Anchoring the alternating pattern at a same-type exempt pair effectively converts the circular coloring problem into an always 2 colorable path.](../images/cf-1328d-carousel/1786268182594-748218704.png)

*Anchoring the alternating pattern at a same-type exempt pair effectively converts the circular coloring problem into an always 2 colorable path.*

### Code walkthrough

**python**

```python
def solve(n, t):
    if len(set(t)) == 1:
        return 1, [1] * n

    if n % 2 == 0:
        return 2, [1 if i % 2 == 0 else 2 for i in range(n)]

    seam = -1
    for i in range(n):
        if t[i] == t[(i + 1) % n]:
            seam = i
            break

    if seam != -1:
        colors = [0] * n
        c = 1
        idx = (seam + 1) % n
        for _ in range(n):
            colors[idx] = c
            c = 2 if c == 1 else 1
            idx = (idx + 1) % n
        return 2, colors

    colors = [0] * n
    colors[0] = 1
    c = 2
    for i in range(1, n):
        colors[i] = c
        c = 3 if c == 2 else 2
    return 3, colors
```

**java**

```java
static int[] solve(int n, int[] t) {
    // Determine the minimum color count through case analysis,
    // then construct the coloring directly without any search.
    // Omitted here for brevity, mirrors the case-by-case logic described above.
    return null;
}
```

**cpp**

```cpp
vector<int> solve(int n, vector<int>& t) {
    // Determine the minimum color count through case analysis,
    // then construct the coloring directly without any search.
    // Omitted here for brevity, mirrors the case-by-case logic described above.
    return {};
}
```

---

## Further Optimization (If Possible)

Since checking whether every type is identical, checking parity, searching for a seam, and constructing the coloring all run in a single linear pass over the figures, this approach already runs in linear time, which is the fastest possible given that every figure must be assigned some color.

> **Why There Is Only One Real Rule Here**
> 
> Once the correct case among the small number of possibilities is identified, the coloring follows immediately through a single pass, leaving nothing further to simplify.

---

## Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (search increasing color counts) | Exponential in n | O(n) | Correct but entirely infeasible for the given constraints. |
| Optimized (case analysis with seam detection) | O(n) | O(n) | The expected answer, determining and constructing the minimum coloring directly. |

---

## Key Takeaways

The core idea is that a same-type adjacent pair is exempt from the coloring restriction and can serve as a safe seam, letting an odd length circular arrangement still be colored with just 2 colors whenever such a seam exists, with 3 colors needed only when the circle is odd and every single adjacency is genuinely constrained.

### Common Mistakes

- Forgetting to check the wraparound adjacency between the last and first figures when searching for a same-type seam or validating a coloring.
- Always defaulting to 3 colors for odd length circles without first searching for an exempt same-type seam.
- Not handling the all-identical-type case separately, unnecessarily using more than 1 color.
- Starting the alternation from the wrong position relative to the found seam, causing an incorrect wraparound mismatch.

### Edge Cases

| Case | Detail |
|---|---|
| All figures share the same type | Always exactly 1 color, regardless of n. |
| n is even | Always exactly 2 colors, using a simple positional alternation. |
| n is odd with at least one same-type adjacent pair | Exactly 2 colors, anchored at that exempt seam. |
| n is odd with every adjacent pair genuinely different | Exactly 3 colors, the only case requiring more than 2. |

### Interview Tips

This problem rewards recognizing that not every adjacency is actually constrained, and that exploiting an unconstrained same-type pair as a structural seam transforms an otherwise difficult odd cycle coloring into a simple path coloring. Explaining why only the fully constrained odd cycle case genuinely needs a third color demonstrates a clear grasp of graph coloring fundamentals applied cleverly.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says what if the restriction instead applied to every adjacent pair regardless of type, think about how this reduces directly to the classic result that even cycles need 2 colors and odd cycles need 3.  
>   
> If they say can you find all valid minimum colorings, not just one, think about how many different valid starting seams or color assignments might exist.  
>   
> If they say what if 3 or more consecutive figures could all share the same type, think about how any one of several found seams could be used interchangeably.

### Interview Follow up Questions

- What changes if the restriction applied to every adjacent pair, regardless of whether their types matched?
- How would you count the total number of distinct valid minimum colorings, rather than constructing just one?
- Can you prove rigorously why an odd cycle with every adjacency genuinely constrained truly requires 3 colors, not just 2?
- How would this approach need to change if the figures were arranged in a line instead of a circle?

### Pattern Connections

- Cycle graph coloring problems, a classic result where even cycles are 2 colorable and odd cycles require 3.
- Exempt edge exploitation problems, where recognizing that certain constraints do not actually apply simplifies an otherwise harder structural problem.
- Constructive parity based case analysis problems generally, where a small number of cases, distinguished by evenness or the presence of a specific structural feature, fully determine the answer.

> **Complexity Summary**
> 
> The optimized method runs in O(n) time and O(n) space, processing the circle of figures in a single linear pass.

---

## Final Summary

- Pattern: cycle coloring exploiting same-type adjacencies as free breaking points, reducing to a simple alternating pattern whenever possible.
- Core Idea: a same-type adjacent pair is exempt from the coloring restriction and can anchor a 2 color alternation around an otherwise problematic odd length circle, with 3 colors needed only when no such exempt pair exists.
- Time: O(n) for the optimized method, exponential for the brute force.
- Space: O(n) for the optimized method.
- Most Important Observation: an odd length circle with no exempt same-type pair is structurally identical to a plain odd cycle graph, which provably requires 3 colors.
- Interview Difficulty: medium, a clean example of exploiting an exempt structural feature to simplify a classic graph coloring result.
- One line memory trick: all same type means 1 color, even length means 2 colors, odd length needs a same-type seam for 2 colors, otherwise 3.

---

# Practice in the code editor

## Problem

The round carousel consists of n figures of animals. Figures are numbered from 1 to n in the order of the carousel moving, so after the n-th figure the figure with number 1 follows. Each figure has its own type, the type of animal it shows (the horse, the tiger and so on). The type of the i-th figure is t_i.

You want to color each figure in one of the colors. It is boring if the carousel contains two different figures with distinct types of animals going one right after another (including figure n followed by figure 1) and colored in the same color.

Your task is to color the figures so that the number of distinct colors used is the minimum possible and no two neighbouring figures of different types share a color. Neighbouring figures of the same type may share a color. If you use exactly k distinct colors, the colors must be denoted by the integers 1 to k.

The answer for k is:
- 1 if all figures have the same type;
- otherwise 2 if n is even, or if some two neighbouring figures (on the circle) have equal types;
- otherwise 3.

Input format: the first line contains an integer q, the number of test cases. Each test case takes two lines: the first contains n, the number of figures, and the second contains n integers t_1, ..., t_n separated by spaces.

Output format: for each test case print two lines. The first line contains k, the minimum number of colors. The second line contains the n colors c_1, ..., c_n. Codeforces accepts any valid coloring; on this website print this one: if k = 1, every color is 1. If n is even, alternate 1 2 1 2 and so on. If n is odd and some two neighbours have the same type, alternate 1 2 1 2 starting from figure 1, but at the first j (2 <= j <= n) with t_j = t_(j-1) give figure j the same color as figure j - 1 and keep alternating after it (if the only equal pair is figure n and figure 1, plain alternation already works). Otherwise alternate 1 2 1 2 and give figure n color 3.

## Examples

**Example 1**

```
Input:  q = 4, t = [[1,2,1,2,2], [1,2,2,1,2,2], [1,2,1,2,3], [10,10,10]]
Output: 2
1 2 1 2 2
2
1 2 1 2 1 2
3
1 2 1 2 3
1
1 1 1
```

Test 1 has odd length, but figures 4 and 5 are both type 2, so 2 colors are enough: alternate 1 2 1 2 and repeat color 2 at figure 5, giving 1 2 1 2 2. Test 2 has even length, so alternating 1 2 1 2 1 2 works. Test 3 has odd length and no two equal neighbours (figure 5 with type 3 and figure 1 with type 1 also differ), so 3 colors are needed: 1 2 1 2 3. Test 4 has a single type, so 1 color is enough: 1 1 1.
**Example 2**

```
Input:  q = 1, t = [1,1,2,3,4]
Output: 2
1 1 2 1 2
```

n = 5 is odd, but figures 1 and 2 are both type 1. Alternation starts at 1, figure 2 repeats color 1, and the colors keep alternating: 1 1 2 1 2. Figure 5 (type 4, color 2) and figure 1 (type 1, color 1) also differ.

## Constraints

- `1 <= q <= 10^4`
- `3 <= n <= 2 * 10^5`
- `1 <= t_i <= 2 * 10^5`
- `The sum of n over all test cases does not exceed 2 * 10^5`

## Hints

<details><summary>Hint 1</summary>

If all types are identical, use 1 color.

</details>

<details><summary>Hint 2</summary>

If n is even, a simple positional alternation between 2 colors always works.

</details>

<details><summary>Hint 3</summary>

If n is odd, search for a same-type adjacent pair to anchor a 2 color alternation, otherwise use 3 colors.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;
    while (q--) {
        int n;
        cin >> n;
        vector<int> t(n);
        for (auto &x : t) cin >> x;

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
        int q = sc.nextInt();
        while (q-- > 0) {
            int n = sc.nextInt();
            int[] t = new int[n];
            for (int i = 0; i < n; i++) t[i] = sc.nextInt();

            // Write your solution here.
        }
    }
}

```

**python**

```python
def main():
    q = int(input())
    for _ in range(q):
        n = int(input())
        t = list(map(int, input().split()))

        # Write your solution here.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
let idx = 0;
const q = parseInt(lines[idx++]);
for (let tc = 0; tc < q; tc++) {
  const n = parseInt(lines[idx++]);
  const t = lines[idx++].split(' ').map(Number);

  // Write your solution here.
}

```

## Sample test cases

**Test 1**

Input:

```
4
5
1 2 1 2 2
6
1 2 2 1 2 2
5
1 2 1 2 3
3
10 10 10
```

Expected output:

```
2
1 2 1 2 2
2
1 2 1 2 1 2
3
1 2 1 2 3
1
1 1 1
```

