# Rectangle Overlap

Difficulty: **Beginner** · Level 1 · 6 min read · Tags: maths, geometry · Category: Maths Geometry

> Sampling points across the area versus directly checking the four conditions for non overlap.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/rectangle-overlap  
Code editor: https://algorithmxlr8.io/solve-dsa/rectangle-overlap

## 1. Problem Statement

**Problem Summary:** Given two axis aligned rectangles, each described by its bottom left and top right corners, return true if they overlap with a positive area, and false otherwise. Rectangles that only touch along an edge or at a single point do not count as overlapping.

![](../images/rectangle-overlap/1786175596313-959088461.png)

*What goes in, what comes out*

| Field | Detail |
|---|---|
| Input | rec1 and rec2, each an array of four integers, the x and y of the bottom left corner, followed by the x and y of the top right corner. |
| Output | A boolean, true if the two rectangles share a region with positive area, false otherwise. |
| Constraint | Rectangles are always axis aligned, with sides parallel to the x and y axes. |

---

## 2. Pattern Detection

| Field | Detail |
|---|---|
| Pattern | Direct coordinate comparison, checking the specific ways two rectangles cannot overlap rather than trying to directly compute their overlap. |
| Difficulty | Beginner |
| Tags | Maths, Geometry |
| Interview Focus | Recognising that it is much simpler to check the conditions under which two rectangles definitely do not overlap, then negate that result. |

---

## 3. Understand the Problem

Two axis aligned rectangles overlap with positive area only if they overlap along both the x axis and the y axis at the same time. If they are fully separated along even one of those axes, they cannot share any area at all.

> **Imagine two rectangular shadows cast on a wall. For the shadows themselves to actually overlap, their horizontal ranges on the wall must overlap, and separately their vertical ranges must also overlap. If either range is fully separated, the shadows cannot possibly share any area, no matter what the other range looks like.**
> 
> Analogy: Two Shadows Overlapping On A Wall Only If Both Their Horizontal And Vertical Ranges Overlap

![](../images/rectangle-overlap/1786175597213-743430655.png)

*Touching only along an edge or at a single corner does not count as overlapping*

---

## 4. Understand with Examples

### Example: rec1 equal to 0,0,2,2, rec2 equal to 1,1,3,3

| Step | Result |
|---|---|
| Both x ranges and y ranges overlap partially | positive area overlap exists |
| Answer | true |

### Example: rec1 equal to 0,0,1,1, rec2 equal to 1,0,2,2

| Step | Result |
|---|---|
| The rectangles only share the vertical edge at x equal to 1 | no positive area is shared |
| Answer | false |

### Edge case: one rectangle fully inside the other

If one rectangle sits completely within the other, both their x ranges and y ranges overlap fully, so they are correctly considered overlapping.

---

## 5. How Should We Think?

Trying to directly compute the shape or area of the overlap is more work than actually needed, since the problem only asks whether a positive overlap exists at all.

> 💡 **How Should We Think?**
> 
> Observation 1: Two rectangles do not overlap if one is entirely to the left of the other, meaning the right edge of one is at or before the left edge of the other.  
>   
> Observation 2: The same idea applies in the opposite horizontal direction, and separately in both vertical directions, one entirely above or entirely below the other.  
>   
> Observation 3: If none of these four separating conditions hold true, the two rectangles must share some positive area, since neither their horizontal nor their vertical ranges are fully separated.  
>   
> Observation 4: This means the entire problem can be answered by checking these four simple coordinate comparisons directly, without ever needing to compute the actual overlapping region.

![](../images/rectangle-overlap/1786175597879-123845617.png)

*It is easier to directly test the ways two rectangles cannot overlap*

Checking the ways two rectangles definitely cannot overlap, rather than trying to construct their overlap directly, turns this into four simple comparisons.

---

## 6. Brute Force Solution

Sample a fine grid of points covering the area of both rectangles, and check whether any sampled point falls strictly inside both rectangles at once.

### Step by step algorithm

- Generate a grid of sample points spaced closely together across the combined region of both rectangles.
- For each sample point, check whether it lies strictly inside both rec1 and rec2.
- If any such point is found, report that the rectangles overlap.

![](../images/rectangle-overlap/1786175598513-60429058.png)

*Brute force, sample points across the area and check for one lying inside both rectangles*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool insideRect(vector<int>& rect, double x, double y) {
    return x > rect[0] && x < rect[2] && y > rect[1] && y < rect[3];
}

bool isRectangleOverlap(vector<int>& rec1, vector<int>& rec2) {
    double step = 0.1;                            // arbitrary sampling resolution, imprecise by nature
    double minX = max(rec1[0], rec2[0]);
    double maxX = min(rec1[2], rec2[2]);
    double minY = max(rec1[1], rec2[1]);
    double maxY = min(rec1[3], rec2[3]);
    for (double x = minX; x <= maxX; x += step) {
        for (double y = minY; y <= maxY; y += step) {
            if (insideRect(rec1, x, y) && insideRect(rec2, x, y)) return true;
        }
    }
    return false;
}
```

**java**

```java
public class Main {
    boolean insideRect(int[] rect, double x, double y) {
        return x > rect[0] && x < rect[2] && y > rect[1] && y < rect[3];
    }

    boolean isRectangleOverlap(int[] rec1, int[] rec2) {
        double step = 0.1;                             // arbitrary sampling resolution, imprecise by nature
        double minX = Math.max(rec1[0], rec2[0]);
        double maxX = Math.min(rec1[2], rec2[2]);
        double minY = Math.max(rec1[1], rec2[1]);
        double maxY = Math.min(rec1[3], rec2[3]);
        for (double x = minX; x <= maxX; x += step) {
            for (double y = minY; y <= maxY; y += step) {
                if (insideRect(rec1, x, y) && insideRect(rec2, x, y)) return true;
            }
        }
        return false;
    }
}
```

**python**

```python
def inside_rect(rect, x, y):
    return rect[0] < x < rect[2] and rect[1] < y < rect[3]


def is_rectangle_overlap(rec1, rec2):
    step = 0.1                                  # arbitrary sampling resolution, imprecise by nature
    min_x = max(rec1[0], rec2[0])
    max_x = min(rec1[2], rec2[2])
    min_y = max(rec1[1], rec2[1])
    max_y = min(rec1[3], rec2[3])
    x = min_x
    while x <= max_x:
        y = min_y
        while y <= max_y:
            if inside_rect(rec1, x, y) and inside_rect(rec2, x, y):
                return True
            y += step
        x += step
    return False
```

### Why the code is written this way

- Sampling is restricted to the region between the closer pair of edges on each axis, narrowing the search area somewhat.
- Checking strict inequality for containment mirrors the requirement that only positive area overlap should count, not just edge touching.

---

## 7. Analyze the Brute Force

This can find an overlapping point if the sampling is fine enough and the overlap region is large enough to catch a sample point.

> **Note**
> 
> **Time:** depends entirely on the chosen step size, and can be very slow for a fine resolution over a large coordinate range.  
> **Space:** O(1), beyond the loop variables.

**Limitation:** this approach is fundamentally imprecise, a very thin overlap region could be missed entirely if the sampling step happens to skip over it, and it is also far slower than necessary for what is really just a coordinate comparison problem.

---

## 8. Optimize the Solution

> 💡 **Why Direct Coordinate Comparison Is Both Exact And Fast**
> 
> Why sampling is the wrong tool here: rectangle overlap is an exact geometric question with a precise coordinate based answer, sampling introduces both unnecessary slowness and a real risk of missing thin overlaps entirely.  
>   
> What changes: instead of searching for an overlapping point, directly check the four specific conditions under which the rectangles definitely cannot overlap, using only their corner coordinates, and if none of those conditions hold, they must overlap.

Check whether rec1 is entirely to the left of rec2, entirely to the right of rec2, entirely below rec2, or entirely above rec2, using simple comparisons between their edge coordinates. If none of these four conditions are true, the rectangles overlap with positive area.

---

## 9. Optimized Solution

All four separating conditions are checked using only the corner values already given, with no loops or sampling of any kind.

### Dry run for rec1 equal to 0,0,2,2, rec2 equal to 1,1,3,3

| Condition Checked | Result |
|---|---|
| rec1 entirely left of rec2 | false, since rec1's right edge, 2, is past rec2's left edge, 1 |
| rec1 entirely right of rec2 | false |
| rec1 entirely below rec2 | false |
| rec1 entirely above rec2 | false |
| None of the separating conditions hold | the rectangles overlap |

![](../images/rectangle-overlap/1786175599163-738633833.png)

*All four separating conditions are checked directly using only the corner coordinates*

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

bool isRectangleOverlap(vector<int>& rec1, vector<int>& rec2) {
    bool separated = rec1[2] <= rec2[0] ||     // rec1 entirely left of rec2
                      rec1[0] >= rec2[2] ||     // rec1 entirely right of rec2
                      rec1[3] <= rec2[1] ||     // rec1 entirely below rec2
                      rec1[1] >= rec2[3];       // rec1 entirely above rec2
    return !separated;
}

int main() {
    vector<int> rec1 = {0,0,2,2}, rec2 = {1,1,3,3};
    cout << boolalpha << isRectangleOverlap(rec1, rec2) << endl;
    return 0;
}
```

**java**

```java
public class Main {
    boolean isRectangleOverlap(int[] rec1, int[] rec2) {
        boolean separated = rec1[2] <= rec2[0] ||     // rec1 entirely left of rec2
                             rec1[0] >= rec2[2] ||     // rec1 entirely right of rec2
                             rec1[3] <= rec2[1] ||     // rec1 entirely below rec2
                             rec1[1] >= rec2[3];       // rec1 entirely above rec2
        return !separated;
    }

    public static void main(String[] args) {
        Main solution = new Main();
        System.out.println(solution.isRectangleOverlap(new int[]{0,0,2,2}, new int[]{1,1,3,3}));
    }
}
```

**python**

```python
def is_rectangle_overlap(rec1, rec2):
    separated = (
        rec1[2] <= rec2[0] or      # rec1 entirely left of rec2
        rec1[0] >= rec2[2] or      # rec1 entirely right of rec2
        rec1[3] <= rec2[1] or      # rec1 entirely below rec2
        rec1[1] >= rec2[3]         # rec1 entirely above rec2
    )
    return not separated


if __name__ == "__main__":
    print(is_rectangle_overlap([0, 0, 2, 2], [1, 1, 3, 3]))
```

### Why This Works

Two axis aligned rectangles fail to overlap with positive area exactly when they are separated along the x axis or separated along the y axis, and these are the only ways separation can happen. Using less than or equal to, rather than strictly less than, correctly treats rectangles that only touch along an edge as separated, matching the requirement that a positive area overlap is needed, not just contact.

> **Note**
> 
> **Time:** O(1), a fixed small number of comparisons regardless of the coordinate values involved.  
> **Space:** O(1), no extra memory is used at all.

---

## 10. Complexity Comparison

![](../images/rectangle-overlap/1786175599796-984445251.png)

*Direct coordinate comparison is both exact and far faster than any form of sampling*

| Solution | Time | Space | Interview Recommendation |
|---|---|---|---|
| Sample points across the area | Depends on step size, can be slow and imprecise | O(1) | Not recommended, both slow and potentially incorrect on thin overlaps. |
| Direct separating condition check | O(1) | O(1) | This is the expected solution for this problem. |

---

## 11. Key Takeaways

This problem is a clean example of solving a geometry question by checking the negation of what is asked, since the conditions for non overlap are simpler to state precisely than the conditions for overlap directly.

### Common Mistakes

- Using strict inequality instead of less than or equal to in the separating conditions, which would incorrectly treat edge touching rectangles as overlapping.
- Checking only horizontal or only vertical separation, missing that both must be checked together.
- Attempting to compute the actual overlapping rectangle's coordinates when only a true or false answer about its existence is needed.

### Edge Cases

| Case | Expected Behavior |
|---|---|
| Rectangles sharing only an edge | Correctly treated as not overlapping, since there is no positive area shared. |
| Rectangles sharing only a single corner point | Also correctly treated as not overlapping. |
| One rectangle fully containing the other | Correctly treated as overlapping, since neither separating condition holds. |

### Interview Tips

Mention early that checking the ways rectangles cannot overlap is simpler than checking the ways they can, since this framing is the entire key insight behind the clean four condition solution.

> **Note**
> 
> If the interviewer asks **"how would this change for rectangles that are not axis aligned"**, think: a more general geometric technique, such as the separating axis theorem, would be needed, since simple coordinate comparisons only work because these rectangles are guaranteed to be axis aligned.

### Interview Follow-up Questions

- How would you compute the actual area of the overlapping region, not just whether one exists?
- How would this change for circles instead of rectangles?
- What changes if the rectangles were not guaranteed to be axis aligned?

### Pattern Connections

- Meeting Rooms and other interval overlap problems, which use this exact same idea of checking separation conditions in one dimension.
- Any two dimensional overlap problem, where checking overlap independently along each axis often simplifies the solution significantly.

> **Note**
> 
> Brute force: imprecise time depending on sampling resolution, O(1) space. Optimized: O(1) time, O(1) space.

---

## 12. Final Summary

- **Pattern:** direct coordinate comparison, checking the specific conditions under which two rectangles cannot overlap.
- **Core Idea:** two axis aligned rectangles overlap with positive area exactly when neither is fully separated from the other along the x axis or the y axis.
- **Time:** imprecise and resolution dependent for the brute force, O(1) for the optimized version.
- **Space:** O(1) for both solutions.
- **Most Important Observation:** checking the negation, the ways rectangles cannot overlap, is simpler and more precise than trying to construct their overlap directly.
- **Interview Difficulty:** easy, a clean example of coordinate based geometric reasoning.
- **One line memory trick:** not left of, not right of, not below, not above, means they overlap.

---

# Practice in the code editor

## Problem

An axis-aligned rectangle is represented as a list [x1, y1, x2, y2], where (x1, y1) is the coordinate of its bottom-left corner, and (x2, y2) is the coordinate of its top-right corner. Its top and bottom edges are parallel to the X-axis, and its left and right edges are parallel to the Y-axis.

Two rectangles overlap if the area of their intersection is positive. To be clear, two rectangles that only touch at the corner or edges do not overlap.

Given two axis-aligned rectangles rec1 and rec2, return true if they overlap, otherwise return false.

The rectangles overlap exactly when their projections overlap with positive length on both axes: min(rec1[2], rec2[2]) > max(rec1[0], rec2[0]) and min(rec1[3], rec2[3]) > max(rec1[1], rec2[1]). One rectangle lying completely inside the other also counts as overlapping. Coordinates can be as large as 10^9 in absolute value, so avoid computing widths or areas in a way that could overflow a 32-bit integer.

Input format: the first line contains rec1 as four integers x1 y1 x2 y2, and the second line contains rec2 in the same form.

Output format: print true if the rectangles overlap, otherwise print false (lowercase).

## Examples

**Example 1**

```
Input:  rec1 = [0,0,2,2], rec2 = [1,1,3,3]
Output: true
```

The intersection is the square from (1, 1) to (2, 2), which has area 1 > 0.
**Example 2**

```
Input:  rec1 = [0,0,1,1], rec2 = [1,0,2,1]
Output: false
```

The rectangles share only the edge x = 1, so their intersection has area 0.
**Example 3**

```
Input:  rec1 = [0,0,1,1], rec2 = [2,2,3,3]
Output: false
```

The rectangles are completely apart and do not touch at all.

## Constraints

- `rec1.length == 4`
- `rec2.length == 4`
- `-10^9 <= rec1[i], rec2[i] <= 10^9`
- `rec1 and rec2 represent a valid rectangle with a non-zero area`

## Hints

<details><summary>Hint 1</summary>

Check the x and y axes separately.

</details>

<details><summary>Hint 2</summary>

They overlap on x if min(right edges) > max(left edges).

</details>

<details><summary>Hint 3</summary>

Overlap needs both axes to overlap.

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
0 0 2 2
1 1 3 3
```

Expected output:

```
true
```

