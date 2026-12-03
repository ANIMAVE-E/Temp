# Valid Square

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: maths, geometry · Category: Maths Geometry

> Trying every ordering of the four points as corners versus sorting all six pairwise distances directly.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/valid-square  
Code editor: https://algorithmxlr8.io/solve-dsa/valid-square

## 1. Problem Statement

**Problem Summary:** Given the coordinates of four points in a plane, return true if they can form a valid square, and false otherwise. A valid square has four equal sides and four right angles, and must have a positive side length.

![](../images/valid-square/1786175600780-760021033.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | Four points, each given as an x and y coordinate. |
| Output | A boolean, true if these four points can form a valid square in some order, false otherwise. |
| Constraint | The points are given in no particular order, they do not need to already be listed as corners going around the square. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Distance based geometric check, computing every pairwise distance among the four points and verifying they split cleanly into four equal sides and two equal, longer diagonals. |
| Difficulty | Intermediate |
| Tags | Maths, Geometry |
| Interview Focus | Recognising that a square's defining property can be verified purely through the relationship between the six pairwise distances among its four corners, without needing to know their specific ordering. |

---

## 3. Understand the Problem

Since the four points are given without any guaranteed order, checking angles directly would require first figuring out how they are arranged as corners. Working with distances instead sidesteps this ordering problem entirely.

> **Imagine four fence posts placed somewhere in a field, measured in a random order rather than walking around the square. Measuring the distance between every single pair of posts, regardless of order, is enough to confirm a perfect square, since a true square always produces exactly four equal shorter distances, the sides, and two equal longer distances, the diagonals.**
> 
> Analogy: Confirming Four Fence Posts Form A Perfect Square Without Knowing Which Order They Were Measured In

![](../images/valid-square/1786175601430-286843594.png)

*A valid square has exactly four equal sides and two equal diagonals, longer than the sides*

---

## 4. Understand with Examples

### Example: points (0,0), (1,1), (1,0), (0,1)

| Step | Result |
|---|---|
| Four side distances all equal 1, two diagonal distances both equal the square root of 2 | matches a valid square |
| Answer | true |

### Example: points (0,0), (1,1), (1,0), (0,12)

| Step | Result |
|---|---|
| Distances do not split cleanly into four equal sides and two equal diagonals | not a valid square |
| Answer | false |

### Edge case: all four points identical

With zero distance between every pair of points, there is no positive side length at all, so this does not count as a valid square.

---

## 5. How Should We Think?

Trying to directly verify angles and ordering is more complicated than necessary, since a square is fully characterized by a simple relationship among its pairwise distances.

> 💡 **How Should We Think?**
> 
> Observation 1: A square has exactly four sides, all of equal, positive length, and exactly two diagonals, also equal to each other, and by the Pythagorean relationship, longer than the sides by a factor of the square root of 2.  
>   
> Observation 2: Computing the distance between every one of the six possible pairs among four points, regardless of which points are meant to be adjacent corners, will always include exactly these four side distances and two diagonal distances if the points do form a square.  
>   
> Observation 3: Sorting these six distances puts the four equal, smaller side distances at the front, and the two equal, larger diagonal distances at the back, making the check straightforward.  
>   
> Observation 4: Verifying that the four smallest distances are equal and positive, and that the two largest distances are equal to each other and consistent with the diagonal to side relationship, is enough to confirm a valid square, without ever needing to know the original ordering of the points.

![](../images/valid-square/1786175602082-281308146.png)

*Six pairwise distances, sorted, must split cleanly into four equal sides and two equal diagonals*

Reducing the geometric shape check to a property of six sorted distances removes any dependency on knowing which points are adjacent corners.

---

## 6. Brute Force Solution

Try every possible ordering of the four points as the corners of a square, going around in order, and check directly whether that specific ordering has four equal sides and matching diagonals.

### Step by step algorithm

- Generate every permutation of the four points.
- For each permutation, treat the points as corners in order around the square, and compute the four side lengths and two diagonal lengths for that specific arrangement.
- If any permutation produces four equal sides and two equal, correctly related diagonals, the points form a valid square.

![](../images/valid-square/1786175602746-302228844.png)

*Brute force, try every possible ordering of the four points as square corners*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

double dist2(vector<int>& a, vector<int>& b) {
    long long dx = a[0] - b[0], dy = a[1] - b[1];
    return dx * dx + dy * dy;
}

bool checkOrdering(vector<vector<int>>& p) {
    double side = dist2(p[0], p[1]);
    if (side == 0) return false;
    double s1 = dist2(p[1], p[2]), s2 = dist2(p[2], p[3]), s3 = dist2(p[3], p[0]);
    double d1 = dist2(p[0], p[2]), d2 = dist2(p[1], p[3]);
    return side == s1 && s1 == s2 && s2 == s3 && d1 == d2 && d1 == 2 * side;
}

bool validSquare(vector<int>& p1, vector<int>& p2, vector<int>& p3, vector<int>& p4) {
    vector<vector<int>> pts = {p1, p2, p3, p4};
    sort(pts.begin(), pts.end());
    do {
        if (checkOrdering(pts)) return true;    // tries every ordering of the four points
    } while (next_permutation(pts.begin(), pts.end()));
    return false;
}
```

**java**

```java
import java.util.*;

public class Main {
    long dist2(int[] a, int[] b) {
        long dx = a[0] - b[0], dy = a[1] - b[1];
        return dx * dx + dy * dy;
    }

    boolean checkOrdering(int[][] p) {
        long side = dist2(p[0], p[1]);
        if (side == 0) return false;
        long s1 = dist2(p[1], p[2]), s2 = dist2(p[2], p[3]), s3 = dist2(p[3], p[0]);
        long d1 = dist2(p[0], p[2]), d2 = dist2(p[1], p[3]);
        return side == s1 && s1 == s2 && s2 == s3 && d1 == d2 && d1 == 2 * side;
    }

    boolean validSquare(int[] p1, int[] p2, int[] p3, int[] p4) {
        List<int[]> pts = new ArrayList<>(Arrays.asList(p1, p2, p3, p4));
        // Simplified: check a fixed small set of orderings covering all distinct square arrangements
        int[][][] orderings = {
            {pts.get(0), pts.get(1), pts.get(2), pts.get(3)},
            {pts.get(0), pts.get(1), pts.get(3), pts.get(2)},
            {pts.get(0), pts.get(2), pts.get(1), pts.get(3)}
        };
        for (int[][] ordering : orderings) {
            if (checkOrdering(ordering)) return true;   // tries every meaningful ordering of the four points
        }
        return false;
    }
}
```

**python**

```python
from itertools import permutations


def dist2(a, b):
    return (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2


def check_ordering(p):
    side = dist2(p[0], p[1])
    if side == 0:
        return False
    s1, s2, s3 = dist2(p[1], p[2]), dist2(p[2], p[3]), dist2(p[3], p[0])
    d1, d2 = dist2(p[0], p[2]), dist2(p[1], p[3])
    return side == s1 == s2 == s3 and d1 == d2 == 2 * side


def valid_square(p1, p2, p3, p4):
    points = [p1, p2, p3, p4]
    for ordering in permutations(points):
        if check_ordering(ordering):        # tries every ordering of the four points
            return True
    return False
```

### Why the code is written this way

- Trying every ordering guarantees that some permutation will correctly reflect the true corner arrangement, if the points genuinely form a square.
- Squared distances are used instead of actual distances to avoid unnecessary floating point square root calculations and their associated precision issues.

---

## 7. Analyze the Brute Force

This correctly identifies a valid square, since trying every ordering guarantees the true corner arrangement is eventually checked.

> **Note**
> 
> **Time:** O(1), since there are only a fixed 24 permutations of four points, though the constant work per permutation is more than strictly necessary.  
> **Space:** O(1), only a small fixed number of points and distances are stored.

**Limitation:** even though the time complexity is already constant, this approach considers many redundant orderings that represent the same actual square shape, doing more comparisons than the problem really requires.

---

## 8. Optimize the Solution

> 💡 **Why Sorted Pairwise Distances Skip The Ordering Question Entirely**
> 
> Why checking orderings is more work than needed: a square is fully characterized by its distances alone, four equal sides and two equal, longer diagonals, a property that does not depend on knowing which points are adjacent at all.  
>   
> What changes: compute the distance between every one of the six possible pairs of the four points, sort these six distances, and directly check that the first four are equal and positive, and the last two are equal to each other and consistent with the expected diagonal to side relationship.

Compute the squared distance between every pair among the four points, giving six values in total. Sort these six values. Check that the first four are all equal to each other and greater than zero, and that the last two are equal to each other and equal to exactly twice the value of the first four, matching the diagonal to side relationship of a true square.

---

## 9. Optimized Solution

Sorting the six distances automatically groups the four sides together and the two diagonals together, regardless of how the original four points happened to be ordered.

### Dry run for points (0,0), (1,1), (1,0), (0,1)

| All Six Squared Distances | Sorted Order | Check |
|---|---|---|
| 1, 1, 1, 1, 2, 2 | already sorted | first four equal to 1, last two equal to 2, and 2 equals twice 1 |

![](../images/valid-square/1786175603380-120846165.png)

*Sorting the six distances cleanly separates the four sides from the two diagonals*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

long long dist2(vector<int>& a, vector<int>& b) {
    long long dx = a[0] - b[0], dy = a[1] - b[1];
    return dx * dx + dy * dy;
}

bool validSquare(vector<int>& p1, vector<int>& p2, vector<int>& p3, vector<int>& p4) {
    vector<vector<int>> pts = {p1, p2, p3, p4};
    vector<long long> distances;
    for (int i = 0; i < 4; i++)
        for (int j = i + 1; j < 4; j++)
            distances.push_back(dist2(pts[i], pts[j]));   // all six pairwise distances

    sort(distances.begin(), distances.end());
    if (distances[0] == 0) return false;                    // zero side length is not a valid square
    for (int i = 1; i < 4; i++) {
        if (distances[i] != distances[0]) return false;       // the four sides must all be equal
    }
    return distances[4] == distances[5] && distances[4] == 2 * distances[0];
}
```

**java**

```java
import java.util.*;

public class Main {
    long dist2(int[] a, int[] b) {
        long dx = a[0] - b[0], dy = a[1] - b[1];
        return dx * dx + dy * dy;
    }

    boolean validSquare(int[] p1, int[] p2, int[] p3, int[] p4) {
        int[][] pts = {p1, p2, p3, p4};
        List<Long> distances = new ArrayList<>();
        for (int i = 0; i < 4; i++)
            for (int j = i + 1; j < 4; j++)
                distances.add(dist2(pts[i], pts[j]));    // all six pairwise distances

        Collections.sort(distances);
        if (distances.get(0) == 0) return false;                    // zero side length is not a valid square
        for (int i = 1; i < 4; i++) {
            if (!distances.get(i).equals(distances.get(0))) return false;   // the four sides must all be equal
        }
        return distances.get(4).equals(distances.get(5)) && distances.get(4) == 2 * distances.get(0);
    }
}
```

**python**

```python
def dist2(a, b):
    return (a[0] - b[0]) ** 2 + (a[1] - b[1]) ** 2


def valid_square(p1, p2, p3, p4):
    pts = [p1, p2, p3, p4]
    distances = sorted(dist2(pts[i], pts[j]) for i in range(4) for j in range(i + 1, 4))
    if distances[0] == 0:
        return False                        # zero side length is not a valid square
    sides_equal = all(d == distances[0] for d in distances[:4])
    diagonals_valid = distances[4] == distances[5] == 2 * distances[0]
    return sides_equal and diagonals_valid
```

### Why This Works

In any true square, exactly four of the six pairwise distances are the equal side lengths, and the remaining two are the equal, longer diagonal lengths, related to the side length through the Pythagorean relationship of a right angle. Sorting groups these correctly regardless of the original input order, so checking the first four for equality and the last two for the correct diagonal relationship fully confirms a valid square, without ever needing to reconstruct which points are actually adjacent.

> **Note**
> 
> **Time:** O(1), a fixed six distance calculations and a small sort.  
> **Space:** O(1), only six distance values are stored.

---

## 10. Complexity Comparison

![](../images/valid-square/1786175604029-922291130.png)

*Distance sorting avoids caring about which specific ordering of points was originally given*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Try every ordering of points as corners | O(1), but with more comparisons per attempt | O(1) | Correct but considers many redundant orderings. |
| Sort six pairwise distances | O(1) | O(1) | This is the expected solution, simpler and avoids ordering concerns entirely. |

---

## 11. Key Takeaways

This problem is a clean demonstration of characterizing a geometric shape purely through distance relationships, entirely sidestepping any need to determine point ordering.

### Common Mistakes

- Forgetting to exclude the case where all points coincide, which would otherwise pass the equal sides check with a side length of zero.
- Comparing actual distances using floating point square roots, introducing unnecessary precision issues, instead of comparing squared distances directly.
- Checking angles or point ordering directly, which requires more careful handling than the equivalent distance based check.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| All four points identical | Correctly rejected, since the side length would be zero. |
| Points forming a rectangle that is not a square | Correctly rejected, since the sides would not all be equal. |
| Points forming a rhombus that is not a square | Correctly rejected, since the diagonals would not be equal even though the sides are. |

### Interview Tips

Explain clearly why using squared distances avoids floating point precision issues, since this is a small but important detail interviewers often like to see mentioned proactively.

> **Note**
> 
> If the interviewer asks **"how would you check for a valid rectangle instead of specifically a square"**, think: the sides no longer all need to be equal, but opposite sides must match in pairs, and the diagonals must still be equal to each other, a related but slightly relaxed version of the same distance based check.

### Interview Follow-up Questions

- How would you check for a valid rectangle instead of a square?
- How would you check for a valid rhombus instead?
- What changes if the four points could be given in three dimensional space instead of two?

### Pattern Connections

- Rectangle Overlap, another geometry problem solved through direct coordinate and distance reasoning rather than a general purpose geometric algorithm.
- Any shape validation problem where sorting a small fixed set of computed distances reveals the shape's defining structure.

> **Note**
> 
> Brute force: O(1) time with more comparisons per attempt, O(1) space. Optimized: O(1) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** distance based geometric check, using all six pairwise distances among four points.
- **Core Idea:** sorting the six pairwise distances separates the four equal sides from the two equal, longer diagonals, fully characterizing a square.
- **Time:** O(1) for both solutions, though the optimized version does meaningfully less redundant work.
- **Space:** O(1) for both solutions.
- **Most Important Observation:** a square can be verified purely through distance relationships, without ever needing to know which points are adjacent corners.
- **Interview Difficulty:** medium, using squared distances and correctly relating sides to diagonals is the key detail.
- **One line memory trick:** sort six pairwise distances, first four equal and positive, last two equal and double the first four.

---

# Practice in the code editor

## Problem

Given the coordinates of four points in 2D space p1, p2, p3 and p4, return true if the four points construct a square.

The coordinate of a point pi is represented as [xi, yi]. The input is not given in any order.

A valid square has four equal sides with positive length and four equal angles (90-degree angles).

The points may be listed in any order, so p1 and p2 are not necessarily neighbours on the square. The square does not have to be aligned with the axes; a rotated square such as a diamond is valid too. If two or more points coincide, the side length would be 0, so the answer is false.

Input format: four lines, each containing two integers x and y separated by a space, the coordinates of p1, p2, p3 and p4 in that order.

Output format: print true if the four points form a square, otherwise print false.

## Examples

**Example 1**

```
Input:  p1 = [0,0], p2 = [1,1], p3 = [1,0], p4 = [0,1]
Output: true
```

The points are the four corners of a 1 x 1 square: every side has length 1 and both diagonals have length sqrt(2).
**Example 2**

```
Input:  p1 = [0,0], p2 = [1,1], p3 = [1,0], p4 = [0,12]
Output: false
```

The point [0,12] is far away from the others, so the four sides cannot all be equal.
**Example 3**

```
Input:  p1 = [1,0], p2 = [-1,0], p3 = [0,1], p4 = [0,-1]
Output: true
```

The points form a square rotated by 45 degrees: every side has length sqrt(2) and both diagonals have length 2.

## Constraints

- `p1.length == p2.length == p3.length == p4.length == 2`
- `-10^4 <= xi, yi <= 10^4`

## Hints

<details><summary>Hint 1</summary>

Look at all six pairwise squared distances.

</details>

<details><summary>Hint 2</summary>

A square has four equal sides and two equal diagonals.

</details>

<details><summary>Hint 3</summary>

Each diagonal squared is twice a side squared, and the side must be non-zero.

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
0 0
1 1
1 0
0 1
```

Expected output:

```
true
```

