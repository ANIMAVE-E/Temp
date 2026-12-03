# Rectangle and Square

Difficulty: **Intermediate** · Level 1 · 8 min read · Tags: brute-force, geometry, math · Category: CF data Structures

> Splitting 8 points into a square group and a rectangle group, using small case brute force and a pairwise distance shape test.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/cf-1002b-rectangle-and-square  
Code editor: https://algorithmxlr8.io/solve-dsa/cf-1002b-rectangle-and-square

## 1. Problem Statement

We are given 8 distinct points on a plane. We need to split them into two groups of exactly 4 points each, so that one group forms the vertices of a square and the other group forms the vertices of a rectangle, both with non-zero area. A square is allowed to count as a valid rectangle for the second group. Neither shape needs to have its sides parallel to the coordinate axes.

![We want to split 8 points into a group forming a square and a group forming a rectangle.](../images/cf-1002b-rectangle-and-square/1786228695819-932883987.png)

*We want to split 8 points into a group forming a square and a group forming a rectangle.*

| Field | Detail |
|---|---|
| Problem Summary | Split 8 given points into two groups of 4, one forming a square, the other forming a rectangle, both with non-zero area. |
| Input | 8 lines, each containing two integers, the coordinates of one point. |
| Output | YES followed by the two groupings of point indices if a valid split exists, otherwise NO. |
| Constraints | Coordinates have absolute value at most 10000, and all 8 points are guaranteed distinct. |
| Requirements | Neither shape needs to be axis aligned, and every point must belong to exactly one of the two groups. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Small case brute force combined with a distance based shape test. |
| Difficulty | Intermediate |
| Tags | Brute Force, Geometry, Math |
| Interview Focus | Recognizing that with only 8 points, trying every way to choose which 4 form the square is entirely feasible, and that pairwise distances give a clean, order independent way to test for a rectangle or square. |

---

## 3. Understand the Problem

With exactly 8 points, there are only 70 different ways to choose 4 of them to be the square, since the remaining 4 automatically become the rectangle group. For each such choice, we need a reliable way to check whether 4 specific points, in some order, actually form a square, and separately whether the other 4 form a rectangle. Instead of trying every possible ordering of the 4 points around the shape and checking angles directly, it is much cleaner to look at all 6 pairwise distances between the 4 points. A true rectangle always produces exactly two equal diagonal distances and two pairs of equal side distances satisfying the Pythagorean relationship, and a square is simply the special case where every side length is identical.

> **A Simple Way to Picture This**
> 
> Picture measuring the distance between every possible pair among 4 candidate points, giving 6 measurements in total. For a genuine rectangle, these measurements always sort into a very specific pattern, two matching shorter measurements, two matching medium measurements, and two matching longer measurements, where the two shorter squared values add up to the longer one. A square is the same pattern, just with the two side lengths happening to match each other too.

---

## 4. Understand with Examples

### Example: points forming a square and a rectangle

Among the 8 given points, checking every way to split them into groups of 4 eventually finds that points 5 through 8 have pairwise distances matching the square pattern, while points 1 through 4 have pairwise distances matching the rectangle pattern. Since this split satisfies both shape conditions, the answer is YES, along with these two groupings.

![Trying different groupings of 4 points and checking the shape conditions eventually finds a valid split.](../images/cf-1002b-rectangle-and-square/1786228704825-734363950.png)

*Trying different groupings of 4 points and checking the shape conditions eventually finds a valid split.*

### Example: 8 points lying on a single straight line

If every point lies along the same line, no group of 4 of them can ever form a genuine square or rectangle, since a proper rectangle needs actual width and height, not just points strung along one direction. Every possible split fails the shape tests, so the final answer is NO.

---

## 5. How Should We Think?

> 💡 **How Should We Think?**
> 
> Observation 1: With only 8 points, there are just 70 ways to choose which 4 form the square, small enough to check every single one directly.  
>   
> Observation 2: Testing whether 4 points form a rectangle or square does not require trying every ordering around the shape, since the multiset of all 6 pairwise distances already reveals the shape's identity.  
>   
> Observation 3: A rectangle's 6 pairwise distances always sort into two matching shorter values, two matching medium values, and two matching longer diagonal values, with the shorter two squared values summing to the diagonal value.  
>   
> Observation 4: A square is exactly this same pattern, with the added condition that the two side lengths are equal to each other as well.

![The sorted pairwise distances of 4 points reveal, in a single clean pattern, whether they form a rectangle or a square.](../images/cf-1002b-rectangle-and-square/1786228713019-535270247.png)

*The sorted pairwise distances of 4 points reveal, in a single clean pattern, whether they form a rectangle or a square.*

This means the whole problem reduces to trying every way to split the 8 points into two groups of 4, and checking each group against a simple, order independent distance pattern.

---

## 6. Brute Force Solution

A more direct but slower way to think about this is to try every possible ordering of the 4 points around each candidate shape, and check the angles and side lengths directly for each ordering, instead of relying on the distance pattern shortcut.

### Step by step algorithm

- Try every way to split the 8 points into a group of 4 for the square and a group of 4 for the rectangle.
- For each group, try every possible ordering of its 4 points around the shape.
- For a given ordering, directly check whether consecutive angles are all right angles and opposite sides match in length.
- Report the first split and ordering found that satisfies both shape conditions.

![Trying every ordering of every candidate group directly checks angles and lengths, but repeats a lot of avoidable work.](../images/cf-1002b-rectangle-and-square/1786228718496-398533349.png)

*Trying every ordering of every candidate group directly checks angles and lengths, but repeats a lot of avoidable work.*

**python**

```python
from itertools import combinations, permutations


def dist2(p, q):
    return (p[0]-q[0])**2 + (p[1]-q[1])**2


def is_right_angle(a, b, c):
    # checks if the angle at point b, between a and c, is a right angle
    v1 = (a[0]-b[0], a[1]-b[1])
    v2 = (c[0]-b[0], c[1]-b[1])
    return v1[0]*v2[0] + v1[1]*v2[1] == 0


def forms_rectangle_ordered(pts):
    # tries every ordering of the 4 points around the shape directly,
    # checking angles and opposite side lengths one order at a time
    for perm in permutations(pts):
        a, b, c, d = perm
        if (is_right_angle(a, b, c) and is_right_angle(b, c, d) and
                is_right_angle(c, d, a) and dist2(a, b) == dist2(c, d) and
                dist2(b, c) == dist2(d, a) and dist2(a, b) > 0):
            return True
    return False


def forms_square_ordered(pts):
    for perm in permutations(pts):
        a, b, c, d = perm
        if (is_right_angle(a, b, c) and is_right_angle(b, c, d) and
                is_right_angle(c, d, a) and dist2(a, b) == dist2(b, c) ==
                dist2(c, d) == dist2(d, a) and dist2(a, b) > 0):
            return True
    return False


def main():
    points = [tuple(map(int, input().split())) for _ in range(8)]
    idx = list(range(8))
    for combo in combinations(idx, 4):
        rest = [i for i in idx if i not in combo]
        sq_pts = [points[i] for i in combo]
        rc_pts = [points[i] for i in rest]
        if forms_square_ordered(sq_pts) and forms_rectangle_ordered(rc_pts):
            print("YES")
            print(*[i+1 for i in combo])
            print(*[i+1 for i in rest])
            return
    print("NO")


if __name__ == "__main__":
    main()
```

**java**

```java
// Trying every ordering of each candidate group of 4 points directly,
// checking angles one permutation at a time, is only shown conceptually
// here, since it repeats a lot of avoidable work.
public class Main {
    public static void main(String[] args) {
        // A real brute force would try every ordering of 4 points around
        // a shape and directly check right angles and side lengths.
        // See the optimized solution for the actual cleaner approach.
    }
}
```

**cpp**

```cpp
// Trying every ordering of each candidate group of 4 points directly,
// checking angles one permutation at a time, is only shown conceptually
// here, since it repeats a lot of avoidable work.
int main() {
    // A real brute force would try every ordering of 4 points around
    // a shape and directly check right angles and side lengths.
    // See the optimized solution for the actual cleaner approach.
    return 0;
}
```

### Why the code is written this way

- Trying every ordering directly matches the geometric definition of a rectangle and square, making correctness intuitive.
- This checks up to 24 orderings for every candidate group of 4 points, repeating work that a cleaner distance based test avoids entirely.
- While still fast enough given the tiny fixed size of 8 points, this approach does noticeably more work than necessary.

---

## 7. Analyze the Brute Force

This method is correct, since it genuinely checks every possible ordering and verifies the geometric shape conditions directly.

> **Time and Space Complexity**
> 
> Time: O(70 times 24), since every one of the 70 candidate splits tries every ordering of both groups.  
> Space: O(1) extra, beyond storing the 8 points themselves.

Given the fixed, tiny size of 8 points, this approach is fast enough in practice, but it does considerably more redundant work than the cleaner distance based test.

---

## 8. Optimize the Solution

Instead of trying every ordering of each candidate group, we compute all 6 pairwise distances for a group of 4 points once, sort them, and check whether they match the expected pattern for a square or a rectangle directly, without needing to consider orderings at all.

- Try every way to split the 8 points into a group of 4 for the square and a group of 4 for the rectangle.
- For the square candidate group, compute and sort its 6 pairwise squared distances, and check that the 4 smallest are equal and the 2 largest are equal to twice that shared value.
- For the rectangle candidate group, compute and sort its 6 pairwise squared distances, and check that they form two matching pairs of side lengths and one matching pair of diagonals, with the two side lengths summing to the diagonal.
- Report the first split found where both groups pass their respective checks.

---

## 9. Optimized Solution

### Dry run for a candidate square group

Computing all 6 pairwise squared distances for a candidate group of 4 points and sorting them might give values like 2, 2, 2, 2, 4, 4. Since the first four values are equal and the last two are equal to exactly twice that shared value, this group passes the square test directly, with no need to check any specific ordering of the points.

### Why This Works

Since a genuine square or rectangle always produces this exact same distance pattern regardless of how its 4 points are ordered or labeled, checking the sorted pairwise distances directly is completely equivalent to checking every possible ordering, but without ever needing to actually try each one, since the pattern itself is order independent by construction.

![Checking the sorted pairwise distance pattern directly replaces trying every possible ordering of the points.](../images/cf-1002b-rectangle-and-square/1786228726317-55869429.png)

*Checking the sorted pairwise distance pattern directly replaces trying every possible ordering of the points.*

### Code walkthrough

**python**

```python
from itertools import combinations


def dist2(p, q):
    return (p[0]-q[0])**2 + (p[1]-q[1])**2


def pairwise_distances(pts):
    return sorted(dist2(pts[i], pts[j]) for i in range(4) for j in range(i+1, 4))


def is_square(pts):
    d = pairwise_distances(pts)
    if d[0] <= 0:
        return False
    return d[0] == d[1] == d[2] == d[3] and d[4] == d[5] == 2 * d[0]


def is_rectangle(pts):
    d = pairwise_distances(pts)
    if d[0] <= 0:
        return False
    side1, side2, diag = d[0], d[2], d[4]
    return d[0] == d[1] and d[2] == d[3] and d[4] == d[5] and side1 + side2 == diag


def main():
    points = [tuple(map(int, input().split())) for _ in range(8)]
    idx = list(range(8))

    for combo in combinations(idx, 4):
        rest = [i for i in idx if i not in combo]
        square_pts = [points[i] for i in combo]
        rect_pts = [points[i] for i in rest]

        if is_square(square_pts) and is_rectangle(rect_pts):
            print("YES")
            print(*[i + 1 for i in combo])
            print(*[i + 1 for i in rest])
            return

    print("NO")


if __name__ == "__main__":
    main()
```

**java**

```java
import java.util.*;

public class Main {
    static long dist2(long[] p, long[] q) {
        long dx = p[0] - q[0], dy = p[1] - q[1];
        return dx * dx + dy * dy;
    }

    static long[] pairwiseDistances(long[][] pts) {
        long[] d = new long[6];
        int idx = 0;
        for (int i = 0; i < 4; i++)
            for (int j = i + 1; j < 4; j++)
                d[idx++] = dist2(pts[i], pts[j]);
        Arrays.sort(d);
        return d;
    }

    static boolean isSquare(long[][] pts) {
        long[] d = pairwiseDistances(pts);
        if (d[0] <= 0) return false;
        return d[0] == d[1] && d[1] == d[2] && d[2] == d[3] && d[4] == d[5] && d[4] == 2 * d[0];
    }

    static boolean isRectangle(long[][] pts) {
        long[] d = pairwiseDistances(pts);
        if (d[0] <= 0) return false;
        long side1 = d[0], side2 = d[2], diag = d[4];
        return d[0] == d[1] && d[2] == d[3] && d[4] == d[5] && side1 + side2 == diag;
    }

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long[][] points = new long[8][2];
        for (int i = 0; i < 8; i++) { points[i][0] = sc.nextLong(); points[i][1] = sc.nextLong(); }

        for (int mask = 0; mask < 256; mask++) {
            if (Integer.bitCount(mask) != 4) continue;
            List<Integer> combo = new ArrayList<>(), rest = new ArrayList<>();
            for (int i = 0; i < 8; i++) {
                if ((mask & (1 << i)) != 0) combo.add(i); else rest.add(i);
            }
            long[][] squarePts = new long[4][2], rectPts = new long[4][2];
            for (int i = 0; i < 4; i++) squarePts[i] = points[combo.get(i)];
            for (int i = 0; i < 4; i++) rectPts[i] = points[rest.get(i)];

            if (isSquare(squarePts) && isRectangle(rectPts)) {
                StringBuilder sb = new StringBuilder("YES\n");
                for (int i : combo) sb.append(i + 1).append(' ');
                sb.append('\n');
                for (int i : rest) sb.append(i + 1).append(' ');
                System.out.println(sb.toString().trim().replace("YES ", "YES\n"));
                return;
            }
        }
        System.out.println("NO");
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long dist2(pair<long long,long long> p, pair<long long,long long> q) {
    long long dx = p.first - q.first, dy = p.second - q.second;
    return dx * dx + dy * dy;
}

array<long long, 6> pairwiseDistances(vector<pair<long long,long long>>& pts) {
    array<long long, 6> d;
    int idx = 0;
    for (int i = 0; i < 4; i++)
        for (int j = i + 1; j < 4; j++)
            d[idx++] = dist2(pts[i], pts[j]);
    sort(d.begin(), d.end());
    return d;
}

bool isSquare(vector<pair<long long,long long>> pts) {
    auto d = pairwiseDistances(pts);
    if (d[0] <= 0) return false;
    return d[0]==d[1] && d[1]==d[2] && d[2]==d[3] && d[4]==d[5] && d[4]==2*d[0];
}

bool isRectangle(vector<pair<long long,long long>> pts) {
    auto d = pairwiseDistances(pts);
    if (d[0] <= 0) return false;
    long long side1 = d[0], side2 = d[2], diag = d[4];
    return d[0]==d[1] && d[2]==d[3] && d[4]==d[5] && side1 + side2 == diag;
}

int main() {
    vector<pair<long long,long long>> points(8);
    for (auto& pt : points) cin >> pt.first >> pt.second;

    for (int mask = 0; mask < 256; mask++) {
        if (__builtin_popcount(mask) != 4) continue;
        vector<int> combo, rest;
        for (int i = 0; i < 8; i++) {
            if (mask & (1 << i)) combo.push_back(i); else rest.push_back(i);
        }
        vector<pair<long long,long long>> squarePts, rectPts;
        for (int i : combo) squarePts.push_back(points[i]);
        for (int i : rest) rectPts.push_back(points[i]);

        if (isSquare(squarePts) && isRectangle(rectPts)) {
            cout << "YES\n";
            for (int i : combo) cout << i + 1 << " ";
            cout << "\n";
            for (int i : rest) cout << i + 1 << " ";
            cout << "\n";
            return 0;
        }
    }
    cout << "NO\n";
    return 0;
}
```

---

## 10. Further Optimization (If Possible)

Given that there are always exactly 8 points, both the number of candidate splits and the work per split are already small, fixed constants, so there is no meaningful asymptotic improvement left to make. The distance based test already avoids the redundant ordering search entirely, which was the main source of unnecessary work.

> **Why There Is Nothing Left to Improve**
> 
> With exactly 8 points always given, the total work is already bounded by small fixed constants, and the distance pattern test already removes the only significant source of redundant computation.

---

## 11. Complexity Comparison

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Brute force (try every ordering directly) | O(70 times 24) | O(1) extra | Correct and fast enough here, but repeats unnecessary ordering checks. |
| Optimized (sorted pairwise distance pattern test) | O(70) with constant work per candidate | O(1) extra | The expected answer, using an order independent shape test. |

---

## 12. Key Takeaways

The core idea is recognizing that with only 8 points, trying every split is entirely feasible, and that the sorted pairwise distances of 4 points give a clean, order independent way to confirm whether they form a rectangle or square.

### Common Mistakes

- Forgetting to check that the smallest distance is strictly positive, which would otherwise allow degenerate, zero area shapes to pass the test incorrectly.
- Mixing up the side and diagonal positions when checking the Pythagorean relationship among the sorted distances.
- Not considering that a square must also satisfy the rectangle test, since a square is explicitly allowed to serve as the rectangle group too.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All 8 points lie on a single straight line | No valid split can ever exist, since no 4 collinear points can form a genuine rectangle or square. |
| The correct split places the square points last among the 8 | Trying every possible combination in order still guarantees finding it eventually. |
| Multiple valid splits exist | Any single valid split found and reported is accepted as correct. |
| The shapes are rotated at an unusual angle | The distance based test works correctly regardless of rotation, since it never assumes axis alignment. |

### Interview Tips

This problem is a great test of translating a geometric shape recognition question into a simple, order independent numeric test. Explaining why checking sorted pairwise distances is equivalent to checking every possible point ordering shows strong geometric and combinatorial insight.

> **If The Interviewer Says This, Think This**
> 
> If the interviewer says can you avoid trying every ordering of the points, think about what numeric property of the 4 points stays the same no matter how they are ordered or labeled.  
> If they say why does the sorted distance pattern work, think about how a rectangle's side and diagonal lengths are fixed properties of the shape itself, not of any particular point ordering.  
> If they say what if there were more than 8 points to split, think about how the number of candidate splits would grow, and whether a smarter search would then become necessary.

### Interview Follow up Questions

- How would the solution change if you needed to find all valid splits, not just one?
- How would you adapt this distance based test to check for other specific quadrilateral shapes, like a rhombus?
- What would you need to change if the number of points were much larger than 8?

### Pattern Connections

- Any problem where a fixed, tiny input size makes trying every possible grouping or combination entirely feasible.
- Distance based geometric shape recognition problems, where a numeric signature replaces checking every point ordering directly.
- Combinatorial search problems where breaking a large question into smaller, independently checkable subproblems, like choosing a subset, simplifies the overall solution.

> **Complexity Summary**
> 
> The optimized method runs in O(70) candidate checks, each doing a constant amount of work, using O(1) extra space beyond the input points.

---

## 13. Final Summary

- Pattern: small case brute force combined with a distance based shape recognition test.
- Core Idea: with only 8 points, try every way to split them into two groups of 4, and check each group using its sorted pairwise distances instead of trying every point ordering.
- Time: O(70) candidate splits with constant work each for the optimized method, O(70 times 24) for the brute force method.
- Space: O(1) extra for both methods.
- Most Important Observation: a rectangle or square's sorted pairwise distances always follow a fixed, order independent pattern, avoiding the need to check point orderings directly.
- Interview Difficulty: intermediate, a strong example of replacing a combinatorial ordering search with a clean numeric test.
- One line memory trick: sort the six pairwise distances, check the two-two-two matching pattern, and confirm the Pythagorean relationship.

---

# Practice in the code editor

## Problem

Little Petya very much likes rectangles and especially squares. Recently he received 8 points on the plane as a gift. The points are pairwise distinct. Petya wants to split them into two sets of 4 points each, so that the points of the first set lie at the vertices of some square and the points of the second set lie at the vertices of a rectangle. Every one of the 8 points must belong to exactly one set. It is acceptable for the rectangle of the second set to also be a square.

Both figures must have non-zero area. The sides of the figures do not have to be parallel to the coordinate axes, though they may be.

The points are numbered from 1 to 8 in the order they are given. In the original problem any valid partition is accepted. This version expects one specific partition: among all valid partitions, choose the one whose square set, written as its four indices in increasing order, is lexicographically smallest. Inside each set the indices are printed in increasing order.

Input format: 8 lines, each containing two integers, the coordinates of one point.

Output format: If no valid partition exists, print NO. Otherwise print YES on the first line, the four indices of the square's points on the second line, and the four indices of the rectangle's points on the third line, each line in increasing order with the numbers separated by spaces.

## Examples

**Example 1**

```
Input:  points = [[0,0],[10,11],[10,0],[0,11],[1,1],[2,2],[2,1],[1,2]]
Output: YES
5 6 7 8
1 2 3 4
```

Points 5, 6, 7, 8 are (1,1), (2,2), (2,1), (1,2), a square with side 1. Points 1, 2, 3, 4 are (0,0), (10,11), (10,0), (0,11), a 10 by 11 rectangle.
**Example 2**

```
Input:  points = [[0,0],[1,1],[2,2],[3,3],[4,4],[5,5],[6,6],[7,7]]
Output: NO
```

All 8 points lie on one line, so no 4 of them can form a figure of non-zero area.
**Example 3**

```
Input:  points = [[0,0],[4,4],[4,0],[0,4],[1,2],[2,3],[3,2],[2,1]]
Output: YES
1 2 3 4
5 6 7 8
```

Points 1, 2, 3, 4 form a 4 by 4 square and points 5, 6, 7, 8 form a tilted square, which is also a rectangle. Both ways of choosing the square set are valid; 1 2 3 4 is lexicographically smaller, so it is printed as the square.

## Constraints

- `Exactly 8 points are given`
- `-10^4 <= x, y <= 10^4`
- `All points are pairwise distinct`

## Hints

<details><summary>Hint 1</summary>

There are only C(8,4) = 70 ways to choose which 4 points form the square.

</details>

<details><summary>Hint 2</summary>

For 4 points, sort all 6 pairwise squared distances. A rectangle shows the pattern [a,a,b,b,c,c] with a+b=c; a square additionally requires a=b.

</details>

<details><summary>Hint 3</summary>

Try every split; the first one where both groups pass their shape test is a valid answer.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    vector<pair<long long,long long>> points(8);
    for (auto& pt : points) cin >> pt.first >> pt.second;

    // Write your solution here.
    // Try every 4-point subset for the square, check the sorted-distance pattern for both groups.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        long[][] points = new long[8][2];
        for (int i = 0; i < 8; i++) { points[i][0] = sc.nextLong(); points[i][1] = sc.nextLong(); }

        // Write your solution here.
        // Try every 4-point subset for the square, check the sorted-distance pattern for both groups.
    }
}

```

**python**

```python
def main():
    points = [tuple(map(int, input().split())) for _ in range(8)]

    # Write your solution here.
    # Try every 4-point subset for the square, check the sorted-distance pattern for both groups.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const lines = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const points = lines.map(l => l.trim().split(' ').map(Number));

// Write your solution here.
// Try every 4-point subset for the square, check the sorted-distance pattern for both groups.

```

## Sample test cases

**Test 1**

Input:

```
0 0
10 11
10 0
0 11
1 1
2 2
2 1
1 2
```

Expected output:

```
YES
5 6 7 8
1 2 3 4
```
**Test 2**

Input:

```
0 0
1 1
2 2
3 3
4 4
5 5
6 6
7 7
```

Expected output:

```
NO
```
**Test 3**

Input:

```
0 0
4 4
4 0
0 4
1 2
2 3
3 2
2 1
```

Expected output:

```
YES
1 2 3 4
5 6 7 8
```

