# Convex Hull

*Maths / Geometry › Convex Hull*

> Find the smallest convex boundary that encloses a set of points

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-convex-hull

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-convex-hull-ed1a001aa2d0d10a904e.mp4)

[![Video lesson](images/maths-geometry-convex-hull/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-convex-hull-ed1a001aa2d0d10a904e.mp4)

## Introduction

The **convex hull** of a set of points is the smallest convex shape that holds all of them. A shape is **convex** when it has no dents. Its border only ever bends one way as you walk around it.

Picture a wooden board with a nail at each point. Stretch a rubber band around all the nails and let it go. The band snaps tight around the outer nails and skips the inner ones. That tight band is the convex hull.

Convex hull is one of the best known problems in computational geometry. Many harder questions start from it, such as finding the two farthest points or fencing a garden with the least rope. Interviews and contests use it to check whether you can turn a picture into exact integer tests.

By the end of this doc you will be able to build the hull of any set of points in O(n log n) with Andrew's monotone chain algorithm.

![Six points on a 5 by 5 grid. (0,0), (4,0), (4,3), (2,4) and (1,3) are red hull points and (2,1) is inside](images/maths-geometry-convex-hull/01-overview-6e90fa26.png)

*Each box sits at its (x, y) spot. The red points form the hull and (2,1) is inside it.*

## 1. The Problem It Solves

Here is the example we will use in the whole doc. We have six points: `(2,1), (4,3), (0,0), (1,3), (4,0), (2,4)`. We want the points that lie on the hull, listed in order around the border.

The answer is **(0,0), (4,0), (4,3), (2,4), (1,3)**. The point (2,1) is inside the shape, so it is not part of the answer.

### The Naive Way

A segment from point p to point q is a **hull edge** when every other point lies on the same side of it. So the first idea is to try every pair of points and check all the others.

![For each of the 15 pairs p and q, check whether the other 4 points are on one side. If yes the pair is a hull edge. In total 60 side tests](images/maths-geometry-convex-hull/02-brute-force-633bd658.png)

*The naive way tries every pair: 15 pairs × 4 checks = 60 side tests.*

With 6 points there are 15 pairs. Each pair checks the other 4 points. That is 60 side tests for a tiny input.

### Why the Naive Way Is Slow

n points give n × (n − 1) / 2 pairs. Each pair checks n − 2 points. That is about n³ / 2 tests, written **O(n³)**.

For n = 10,000 that is about 500 billion tests. After that we still have to link the edges in the right order. We need a smarter way.

## 2. The Core Idea

Sort the points from left to right. Now trace the **bottom border** of the shape from the leftmost point to the rightmost point.

On this walk you only ever turn **left**. If the path turns right at some point, that point bulges up into the shape. It cannot be on the bottom border.

Take the first three points in sorted order: (0,0), (1,3) and (2,1). Walking from (0,0) to (1,3) and on to (2,1) is a right turn. So (1,3) is a **dent** in the bottom border and we throw it away.

![Walk from (0,0) to (1,3) and then a right turn to (2,1). So (1,3) is a dent and gets popped](images/maths-geometry-convex-hull/03-core-idea-b8c42124.png)

*A right turn at (1,3) means it is a dent in the bottom border.*

We keep the border points in a **stack**. A stack is a list where we only add or remove at the end. When a new point arrives we look at the last two points on the stack. While those two and the new point do not turn left, we pop the last one. Then we push the new point.

> 💡 **Keep only left turns.** If the last two border points and the new point do not make a left turn, pop the middle one.

Why is this safe? A popped point lies on or above the line from the point before it to the new point. So it sits inside the final shape or on its edge. It can never be a corner of the bottom border.

The **top border** works the same way. We walk it from right to left, so again every corner is a left turn. The point (1,3) is not lost. It comes back on that walk.

## 3. The Cross Product Turn Test

A computer cannot look at a picture to see a turn. It needs a number. The **cross product** gives that number with two multiplications on whole numbers.

For three points o, a and b we compute `cross(o, a, b) = (a.x − o.x) × (b.y − o.y) − (a.y − o.y) × (b.x − o.x)`. Here o is where we come from, a is the middle point and b is the new point.

Only the sign of the result matters.

| cross(o, a, b) | Turn at a | What we do |
|---|---|---|
| > 0 | Left turn (counter clockwise) | Keep a |
| = 0 | No turn, all three on one line | Pop a |
| < 0 | Right turn (clockwise) | Pop a |

**Counter clockwise** means the opposite way to the hands of a clock. **Clockwise** means the same way as the hands.

![Decision chart: if cross is greater than 0 it is a left turn and a is kept. If it is 0 the points are on a line and a is popped. Otherwise it is a right turn and a is popped](images/maths-geometry-convex-hull/04-turn-test-0923d08b.png)

*Only a strict left turn keeps the middle point a.*

### Three Small Examples

- o = (0,0), a = (4,0), b = (4,3). The value is 4 × 3 − 0 × 4 = 12. It is positive, so this is a **left turn**.
- o = (0,0), a = (1,3), b = (2,1). The value is 1 × 1 − 3 × 2 = −5. It is negative, so this is a **right turn**.
- o = (0,0), a = (1,1), b = (2,2). The value is 1 × 2 − 1 × 1 = 0. All three points lie on **one line**.

> **Note:** Why does the sign work? The value is twice the signed area of the triangle o, a, b. It is positive when the corners go counter clockwise and negative when they go clockwise. A flat triangle has area 0.

## 4. How Monotone Chain Works

**Andrew's monotone chain** builds the hull in two halves. A **chain** is a path of points joined one after another. It is called **monotone** because each half moves in only one direction along x.

![Four stages. Sort by x then y. Build the lower hull left to right and the upper hull right to left. Then join both chains](images/maths-geometry-convex-hull/06-pipeline-e6cf2bfa.png)

*Sort once, build two chains, then join them.*

- **Sort** the points by x. When two points share the same x, the smaller y comes first. Remove duplicate points.
- **Lower hull**. Go through the points from left to right. Before pushing each point, pop while the last two stack points and the new point do not turn left.
- **Upper hull**. Do exactly the same on a second stack, going from right to left.
- **Join**. Drop the last point of each chain and put the two chains together.

The **lower hull** is the bottom border from the leftmost point to the rightmost point. The **upper hull** is the top border on the way back.

![Grid of the six points. (4,0) is on the lower chain only. (2,4) and (1,3) are on the upper chain only. (0,0) and (4,3) are on both. (2,1) is inside](images/maths-geometry-convex-hull/05-two-chains-d42300c2.png)

*The two end points (0,0) and (4,3) belong to both chains.*

In our example the lower hull is (0,0), (4,0), (4,3). The upper hull is (4,3), (2,4), (1,3), (0,0).

### Why Sort First

After sorting, each new point is the rightmost one seen so far. So when it arrives only the end of the border can change. That is exactly what a stack handles well.

### Why Drop the Last Points

The lower chain ends at the rightmost point and the upper chain starts there. The upper chain ends at the leftmost point, which is where the lower chain starts. Joining the full chains would list both of these points twice.

The joined result goes around the hull in counter clockwise order. It starts at the leftmost point, and at the lowest one if two points share that x.

## 5. Step by Step Example

Let us run the algorithm on `(2,1), (4,3), (0,0), (1,3), (4,0), (2,4)`. We keep two stacks called `lower` and `upper`.

### Sort the Points

Sorting by x and then by y gives this order. We call the position i.

| i | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| point | (0,0) | (1,3) | (2,1) | (2,4) | (4,0) | (4,3) |

(2,1) comes before (2,4) because both have x = 2 and 1 is smaller than 4. For the same reason (4,0) comes before (4,3).

### Build the Lower Hull

Push (0,0). Push (1,3) as well, because we need two points on the stack before we can test a turn.

Now (2,1) arrives. `cross((0,0), (1,3), (2,1))` = −5, which is a right turn. Pop (1,3) and push (2,1). The stack is (0,0), (2,1).

![Sorted points i=0 to 5. (0,0) is on the stack, (1,3) is popped and (2,1) is added. The cross value is minus 5 and lower becomes (0,0) (2,1)](images/maths-geometry-convex-hull/07-lower-first-pop-684e4c81.png)

*(2,1) arrives and pops (1,3) because the turn is to the right.*

Next (2,4) arrives. `cross((0,0), (2,1), (2,4))` = 2 × 4 − 1 × 2 = 6. That is a left turn. Keep (2,1) and push (2,4).

### One Point Pops Two

Now (4,0) arrives. `cross((2,1), (2,4), (4,0))` = 0 × (−1) − 3 × 2 = −6. It is a right turn, so pop (2,4).

The loop tests again with the new top. `cross((0,0), (2,1), (4,0))` = 2 × 0 − 1 × 4 = −4. Pop (2,1) too. Only (0,0) is left, so we push (4,0).

![(4,0) is added. (2,4) is popped with cross minus 6 and (2,1) is popped with cross minus 4. lower becomes (0,0) (4,0)](images/maths-geometry-convex-hull/08-lower-double-pop-629ccaba.png)

*One new point can pop more than one old point. That is why the test runs in a while loop.*

Last, (4,3) arrives. `cross((0,0), (4,0), (4,3))` = 4 × 3 − 0 × 4 = 12. It is a left turn, so push it.

![Lower hull finished. (0,0), (4,0) and (4,3) are on it. (1,3), (2,1) and (2,4) were removed](images/maths-geometry-convex-hull/09-lower-done-97a6f961.png)

*The lower hull is (0,0), (4,0), (4,3).*

| Step | Point | Turn test | Action | lower after |
|---|---|---|---|---|
| 1 | (0,0) | none | push | (0,0) |
| 2 | (1,3) | none, fewer than 2 | push | (0,0) (1,3) |
| 3 | (2,1) | −5 | pop (1,3), push | (0,0) (2,1) |
| 4 | (2,4) | 6 | push | (0,0) (2,1) (2,4) |
| 5 | (4,0) | −6, then −4 | pop (2,4) and (2,1), push | (0,0) (4,0) |
| 6 | (4,3) | 12 | push | (0,0) (4,0) (4,3) |

The points (1,3) and (2,4) were popped here because they are not on the bottom border. They will return in the upper hull.

### Build the Upper Hull

Now walk the sorted list backwards: (4,3), (4,0), (2,4), (2,1), (1,3), (0,0). The rule is the same. Only the stack is new.

Push (4,3) and (4,0). Then (2,4) arrives. `cross((4,3), (4,0), (2,4))` = 0 × 1 − (−3) × (−2) = −6. Pop (4,0) and push (2,4).

(2,1) arrives. `cross((4,3), (2,4), (2,1))` = (−2) × (−2) − 1 × (−2) = 6. It is a left turn, so push (2,1).

(1,3) arrives. `cross((2,4), (2,1), (1,3))` = 0 × (−1) − (−3) × (−1) = −3. Pop (2,1). Test again: `cross((4,3), (2,4), (1,3))` = (−2) × 0 − 1 × (−3) = 3. It is a left turn, so push (1,3).

![Points in reverse order. (4,3) and (2,4) are on the stack, (4,0) is done, (2,1) is popped and (1,3) is added. upper becomes (4,3) (2,4) (1,3)](images/maths-geometry-convex-hull/10-upper-pop-beac8dd0.png)

*(1,3) pops the inner point (2,1) and then makes a left turn.*

Last, (0,0) arrives. `cross((2,4), (1,3), (0,0))` = (−1) × (−4) − (−1) × (−2) = 2. It is a left turn, so push it.

| Step | Point | Turn test | Action | upper after |
|---|---|---|---|---|
| 1 | (4,3) | none | push | (4,3) |
| 2 | (4,0) | none, fewer than 2 | push | (4,3) (4,0) |
| 3 | (2,4) | −6 | pop (4,0), push | (4,3) (2,4) |
| 4 | (2,1) | 6 | push | (4,3) (2,4) (2,1) |
| 5 | (1,3) | −3, then 3 | pop (2,1), push | (4,3) (2,4) (1,3) |
| 6 | (0,0) | 2 | push | (4,3) (2,4) (1,3) (0,0) |

### Join the Two Chains

Drop (4,3) from the end of `lower` and (0,0) from the end of `upper`. Then put them together.

![lower (0,0) (4,0) (4,3) drops (4,3). upper (4,3) (2,4) (1,3) (0,0) drops (0,0). Together they give the hull (0,0) (4,0) (4,3) (2,4) (1,3)](images/maths-geometry-convex-hull/12-join-a7ed7cee.png)

*Each chain drops its last point, then the two are joined.*

The hull is **(0,0), (4,0), (4,3), (2,4), (1,3)** in counter clockwise order. The point (2,1) was popped in both passes, so it is inside.

![Grid with the hull points numbered in counter clockwise order: 1st (0,0), 2nd (4,0), 3rd (4,3), 4th (2,4), 5th (1,3). (2,1) is inside](images/maths-geometry-convex-hull/11-final-hull-94132251.png)

*The final hull, numbered in counter clockwise order.*

We made 10 cross tests in total, 5 in each pass. The naive way needed 60 side tests for the same six points.

## 6. Code Implementation

`cross` returns the turn value for three points. `convexHull` sorts the points and removes duplicates. Then it builds the lower and upper chains and returns the hull in counter clockwise order. The `main` function runs the example from the dry run.

C# uses PascalCase names. Python uses snake_case and keeps each point as a tuple. Java and C# store a point as a `long[]` of two numbers.

**cpp**

```cpp
#include <algorithm>
#include <iostream>
#include <vector>
using namespace std;

struct Point {
    long long x, y;
};

long long cross(Point o, Point a, Point b) {
    return (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x);
}

vector<Point> convexHull(vector<Point> points) {
    sort(points.begin(), points.end(), [](Point a, Point b) {
        return a.x < b.x || (a.x == b.x && a.y < b.y);
    });
    points.erase(unique(points.begin(), points.end(), [](Point a, Point b) {
        return a.x == b.x && a.y == b.y;
    }), points.end());
    if (points.size() <= 2) return points;
    vector<Point> lower;
    for (Point p : points) {
        while (lower.size() >= 2 && cross(lower[lower.size() - 2], lower.back(), p) <= 0) {
            lower.pop_back();
        }
        lower.push_back(p);
    }
    vector<Point> upper;
    for (int i = (int)points.size() - 1; i >= 0; i--) {
        Point p = points[i];
        while (upper.size() >= 2 && cross(upper[upper.size() - 2], upper.back(), p) <= 0) {
            upper.pop_back();
        }
        upper.push_back(p);
    }
    lower.pop_back();
    upper.pop_back();
    vector<Point> hull = lower;
    hull.insert(hull.end(), upper.begin(), upper.end());
    return hull;
}

int main() {
    vector<Point> points = {{2, 1}, {4, 3}, {0, 0}, {1, 3}, {4, 0}, {2, 4}};
    vector<Point> hull = convexHull(points);
    cout << "Hull:";
    for (Point p : hull) cout << " (" << p.x << ", " << p.y << ")";
    cout << endl;
    return 0;
}
```

**java**

```java
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class Main {
    static long cross(long[] o, long[] a, long[] b) {
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]);
    }

    static List<long[]> convexHull(long[][] input) {
        long[][] sorted = input.clone();
        Arrays.sort(sorted, (a, b) -> a[0] != b[0] ? Long.compare(a[0], b[0]) : Long.compare(a[1], b[1]));
        List<long[]> points = new ArrayList<>();
        for (long[] p : sorted) {
            if (points.isEmpty() || !Arrays.equals(points.get(points.size() - 1), p)) points.add(p);
        }
        if (points.size() <= 2) return points;
        List<long[]> lower = new ArrayList<>();
        for (long[] p : points) {
            while (lower.size() >= 2 && cross(lower.get(lower.size() - 2), lower.get(lower.size() - 1), p) <= 0) {
                lower.remove(lower.size() - 1);
            }
            lower.add(p);
        }
        List<long[]> upper = new ArrayList<>();
        for (int i = points.size() - 1; i >= 0; i--) {
            long[] p = points.get(i);
            while (upper.size() >= 2 && cross(upper.get(upper.size() - 2), upper.get(upper.size() - 1), p) <= 0) {
                upper.remove(upper.size() - 1);
            }
            upper.add(p);
        }
        lower.remove(lower.size() - 1);
        upper.remove(upper.size() - 1);
        List<long[]> hull = new ArrayList<>(lower);
        hull.addAll(upper);
        return hull;
    }

    public static void main(String[] args) {
        long[][] points = {{2, 1}, {4, 3}, {0, 0}, {1, 3}, {4, 0}, {2, 4}};
        List<long[]> hull = convexHull(points);
        StringBuilder sb = new StringBuilder("Hull:");
        for (long[] p : hull) sb.append(" (").append(p[0]).append(", ").append(p[1]).append(")");
        System.out.println(sb);
    }
}
```

**python**

```python
def cross(o, a, b):
    return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])


def convex_hull(points):
    points = sorted(set(points))
    if len(points) <= 2:
        return points
    lower = []
    for p in points:
        while len(lower) >= 2 and cross(lower[-2], lower[-1], p) <= 0:
            lower.pop()
        lower.append(p)
    upper = []
    for p in reversed(points):
        while len(upper) >= 2 and cross(upper[-2], upper[-1], p) <= 0:
            upper.pop()
        upper.append(p)
    return lower[:-1] + upper[:-1]


if __name__ == "__main__":
    points = [(2, 1), (4, 3), (0, 0), (1, 3), (4, 0), (2, 4)]
    hull = convex_hull(points)
    print("Hull:" + "".join(f" ({x}, {y})" for x, y in hull))
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Text;

public class Program
{
    static long Cross(long[] o, long[] a, long[] b)
    {
        return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0]);
    }

    static List<long[]> ConvexHull(long[][] input)
    {
        List<long[]> sorted = new List<long[]>(input);
        sorted.Sort((a, b) => a[0] != b[0] ? a[0].CompareTo(b[0]) : a[1].CompareTo(b[1]));
        List<long[]> points = new List<long[]>();
        foreach (long[] p in sorted)
        {
            if (points.Count == 0 || points[points.Count - 1][0] != p[0] || points[points.Count - 1][1] != p[1])
            {
                points.Add(p);
            }
        }
        if (points.Count <= 2) return points;
        List<long[]> lower = new List<long[]>();
        foreach (long[] p in points)
        {
            while (lower.Count >= 2 && Cross(lower[lower.Count - 2], lower[lower.Count - 1], p) <= 0)
            {
                lower.RemoveAt(lower.Count - 1);
            }
            lower.Add(p);
        }
        List<long[]> upper = new List<long[]>();
        for (int i = points.Count - 1; i >= 0; i--)
        {
            long[] p = points[i];
            while (upper.Count >= 2 && Cross(upper[upper.Count - 2], upper[upper.Count - 1], p) <= 0)
            {
                upper.RemoveAt(upper.Count - 1);
            }
            upper.Add(p);
        }
        lower.RemoveAt(lower.Count - 1);
        upper.RemoveAt(upper.Count - 1);
        List<long[]> hull = new List<long[]>(lower);
        hull.AddRange(upper);
        return hull;
    }

    static void Main()
    {
        long[][] points = { new long[] { 2, 1 }, new long[] { 4, 3 }, new long[] { 0, 0 }, new long[] { 1, 3 }, new long[] { 4, 0 }, new long[] { 2, 4 } };
        List<long[]> hull = ConvexHull(points);
        StringBuilder sb = new StringBuilder("Hull:");
        foreach (long[] p in hull) sb.Append(" (").Append(p[0]).Append(", ").Append(p[1]).Append(")");
        Console.WriteLine(sb.ToString());
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"sort"
)

type Point struct {
	X, Y int64
}

func cross(o, a, b Point) int64 {
	return (a.X-o.X)*(b.Y-o.Y) - (a.Y-o.Y)*(b.X-o.X)
}

func convexHull(input []Point) []Point {
	sorted := append([]Point{}, input...)
	sort.Slice(sorted, func(i, j int) bool {
		return sorted[i].X < sorted[j].X || (sorted[i].X == sorted[j].X && sorted[i].Y < sorted[j].Y)
	})
	points := []Point{}
	for _, p := range sorted {
		if len(points) == 0 || points[len(points)-1] != p {
			points = append(points, p)
		}
	}
	if len(points) <= 2 {
		return points
	}
	lower := []Point{}
	for _, p := range points {
		for len(lower) >= 2 && cross(lower[len(lower)-2], lower[len(lower)-1], p) <= 0 {
			lower = lower[:len(lower)-1]
		}
		lower = append(lower, p)
	}
	upper := []Point{}
	for i := len(points) - 1; i >= 0; i-- {
		p := points[i]
		for len(upper) >= 2 && cross(upper[len(upper)-2], upper[len(upper)-1], p) <= 0 {
			upper = upper[:len(upper)-1]
		}
		upper = append(upper, p)
	}
	hull := append([]Point{}, lower[:len(lower)-1]...)
	hull = append(hull, upper[:len(upper)-1]...)
	return hull
}

func main() {
	points := []Point{{2, 1}, {4, 3}, {0, 0}, {1, 3}, {4, 0}, {2, 4}}
	hull := convexHull(points)
	fmt.Print("Hull:")
	for _, p := range hull {
		fmt.Printf(" (%d, %d)", p.X, p.Y)
	}
	fmt.Println()
}
```

- The sort puts points in order of x and then y. Duplicates are removed right after. Without this step three copies of one point would come back as two copies.
- If 2 or fewer distinct points are left, they are already the answer. A single point or a segment has no inside.
- `cross(...) <= 0` pops on a right turn and also on a straight line. So a point in the middle of an edge is left out.
- The `while` loop, not an `if`, lets one new point pop many old ones. Step 5 of the lower pass needed two pops.
- The upper loop is the same code run on the points from right to left.
- The last point of each chain is removed before joining because it is the first point of the other chain.
- All values are 64 bit integers so the products cannot overflow. For the example every version prints `Hull: (0, 0) (4, 0) (4, 3) (2, 4) (1, 3)`, which matches the dry run.

## 7. Collinear and Duplicate Points

Points are **collinear** when they lie on one straight line. Our test pops on `cross <= 0`. So when three points are collinear the middle one is popped and the hull keeps only its corners.

Take a square with corners (0,0), (2,0), (2,2), (0,2). Add (1,0) on the bottom edge and (1,1) in the middle.

| Pop test | Point (1,0) on the edge | Hull returned |
|---|---|---|
| `cross <= 0` | Popped | (0,0) (2,0) (2,2) (0,2) |
| `cross < 0` | Kept | (0,0) (1,0) (2,0) (2,2) (0,2) |

The point (1,1) is inside, so both versions drop it.

If every point lies on one line, the `<= 0` version returns just the two end points. For (0,0), (1,1), (2,2) it returns (0,0) and (2,2), which is the segment that holds them all.

> **Note:** Some problems, such as LeetCode 587 Erect the Fence, want every point on the border. Switching to `< 0` keeps them, but it fails when all points lie on one line. For (0,0), (1,1), (2,2) it returns (1,1) twice. Handle that case on its own by returning the sorted points when every cross value is 0.

Duplicate points are removed after sorting. One distinct point is its own hull. Two distinct points give a segment.

## 8. Time and Space Complexity

Sorting costs O(n log n). Each pass pushes every point once and pops it at most once, so each pass costs O(n). The sort is the biggest part.

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive (every pair) | O(n³) | O(n) | About n² / 2 pairs and n checks for each |
| Monotone chain | O(n log n) | O(n) | One sort, then two O(n) stack passes |
| Gift wrapping (Jarvis march) | O(n × h) | O(h) | h hull points, each found by checking all n points |
| Graham scan | O(n log n) | O(n) | Sort by angle, then one stack pass |

The stack loop has a `while` inside a `for`, which looks like O(n²). It is not. A point that is popped never comes back in that pass, so there are at most n pops per pass. The total work per pass is O(n + n) = O(n).

Space is O(n) because the sorted copy and the two chains each hold at most n points.

Two other methods are well known. **Gift wrapping**, also called Jarvis march, finds one hull point at a time by checking every point. Here **h** is the number of points on the hull. **Graham scan** sorts the points by angle around the lowest point and then uses one stack. Monotone chain is usually preferred because sorting by x and y is simpler than sorting by angle.

## 9. Common Mistakes

These are the bugs beginners hit most often with convex hull.

- **Forgetting to sort.** The stack only works when points arrive from left to right. Fix: sort by x and then by y before both passes.
- **Flipping the test for the upper hull.** It is tempting to pop on left turns for the top border. But the upper pass walks right to left, so its corners are left turns too. Fix: use the same `cross <= 0` test in both passes.
- **Integer overflow.** With coordinates up to 10⁹ one product can reach about 4 × 10¹⁸. That does not fit in a 32 bit int. Fix: use 64 bit integers and avoid doubles, because rounding can turn a 0 into a tiny wrong value.
- **Not dropping the shared end points.** Joining the full chains lists (0,0) and (4,3) twice. Fix: remove the last point of each chain before joining.
- **Ignoring tiny inputs.** With 0, 1 or 2 distinct points there is no polygon. Fix: remove duplicates and return early when 2 or fewer points are left.
- **Switching to < 0 without care.** It keeps edge points but repeats points when all of them lie on one line. Fix: handle the all collinear case on its own.

## 10. When To Use It

Look for these signals in the problem statement.

- The input is a set of **points in a 2D plane**.
- It asks for the **outer boundary**. Other words for it are the smallest fence, the smallest convex polygon or the shape that encloses everything.
- It asks about **extreme points**, like the two farthest points or the width of the set. These always lie on the hull.
- It needs many quick checks of whether a point is inside a convex shape.

![Decision: if the input is points in a 2D plane and the question needs the outer boundary or extreme points, build the convex hull](images/maths-geometry-convex-hull/13-when-to-use-b3b20f6b.png)

*First check for points in a plane, then check whether the outer boundary matters.*

### Classic Problems

- Erect the Fence, LeetCode 587 (hull that keeps the edge points)
- Convex Hull, CSES Problem Set (build the hull of many points)
- Farthest pair of points (hull plus rotating calipers, a two pointer walk around the hull)
- Smallest width or enclosing rectangle of a point set (hull plus rotating calipers)
- Convex Polygon, LeetCode 469 (the same cross product turn test)

## 11. Key Takeaways

- The convex hull is the smallest convex shape that holds all the points. Think of a rubber band snapped around nails.
- The sign of `cross(o, a, b)` gives the turn. Positive means left and negative means right. Zero means the three points are on one line.
- Monotone chain sorts the points by x and then y. It builds the lower hull left to right and the upper hull right to left.
- In each pass a point that does not make a left turn is popped from the stack. Only the corners survive.
- Drop the last point of each chain before joining. The result is in counter clockwise order.
- It runs in O(n log n) time because of the sort. The stack passes are only O(n).
- Use 64 bit integers and decide early whether edge points belong in the answer.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Erect the Fence](https://leetcode.com/problems/erect-the-fence/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/erect-the-fence.md) |
