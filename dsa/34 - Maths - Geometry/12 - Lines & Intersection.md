# Lines & Intersection

*Maths / Geometry › Lines & Intersection*

> Represent lines and decide whether and where two segments intersect

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-lines-intersection

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-lines-intersection-4bf553d8fe1e5d679df7.mp4)

[![Video lesson](images/maths-geometry-lines-intersection/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-lines-intersection-4bf553d8fe1e5d679df7.mp4)

## Introduction

A **line segment** is the straight piece of a line between two **endpoints**. This topic answers two questions about a pair of segments. Do they meet? If they do, where?

Think of two roads drawn on a city map. A planner wants to know if the roads cross, because a crossing needs a traffic signal. A road that stops just short of the other road needs no signal at all.

Segment checks sit inside many geometry problems such as polygon checks, line sweeps and collision tests. Interviewers like this question because the easy looking slope method breaks on vertical and parallel lines.

By the end of this doc you will be able to decide if two segments meet using only whole number maths, and find the meeting point when you need it.

![Segment 1 from P1 (1, 1) to P2 (5, 5) and segment 2 from P3 (1, 5) to P4 (5, 1). They meet at the point (3, 3)](images/maths-geometry-lines-intersection/01-overview-aa3517b2.png)

*First decide if the two segments meet. Then find where: here at (3, 3).*

## 1. The Problem It Solves

Here is the example we will use through the whole doc. Segment 1 goes from `P1 (1, 1)` to `P2 (5, 5)`. Segment 2 goes from `P3 (1, 5)` to `P4 (5, 1)`. Do they meet, and where?

### The Naive Way

The school method finds the **slope** of each segment. Slope is rise over run, written m = Δy / Δx. Each line is then written as y = mx + c and the two equations are solved together.

For segment 1 the slope is (5 − 1) / (5 − 1) = 1. So its line is y = x. For segment 2 the slope is (1 − 5) / (5 − 1) = −1. So its line is y = −x + 6.

Setting x = −x + 6 gives x = 3 and then y = 3. You must still check that (3, 3) lies inside both segments and not only on the two endless lines. Here it does, so the answer is (3, 3).

### Why the Naive Way Breaks

![Decision chart: a vertical segment has delta x of 0 and the slope breaks. Equal slopes mean parallel lines and a division by zero. Only otherwise can you solve and check the ranges](images/maths-geometry-lines-intersection/02-naive-slopes-362e83a4.png)

*The slope method has two places where it divides by zero.*

- **Vertical segments.** A segment from (3, 0) to (3, 6) has Δx = 0. Its slope is a division by zero.
- **Parallel segments.** Solving the two equations divides by m1 − m2. For parallel lines that is 0.
- **Rounding errors.** A slope like 1 / 3 is not exact in floating point. A point that lies exactly on a segment can come out a tiny bit off and fail the range check.
- **Many special cases.** Touching ends and overlapping segments each need extra code.

Each step is O(1), so speed is not the problem. Correctness is. We want a test that uses only whole numbers and never divides.

## 2. The Core Idea

Think of segment 2 as part of an endless line that cuts the plane into two sides. If segment 1 crosses segment 2, its two endpoints must sit on **opposite sides** of that line. One end is on the left and the other is on the right.

When the two ends of a segment sit on opposite sides of a line, we say the segment **straddles** that line.

We call the endless line through segment 1 **line 1** and the one through segment 2 **line 2**.

One check is not enough. A segment can straddle the line through the other segment and still miss it, because the crossing happens beyond the other segment's end. So we check both ways.

![Decision chart: if P1 and P2 are not on opposite sides of segment 2 there is no crossing. Otherwise if P3 and P4 are on opposite sides of segment 1 the segments cross](images/maths-geometry-lines-intersection/03-core-idea-3fd37af6.png)

*Two questions decide it. Both answers must be yes.*

> 💡 **Two segments cross when each one straddles the line through the other.**

Why does this work? If P1 and P2 are on opposite sides of line 2, segment 1 must cross line 2 at some point. If P3 and P4 are on opposite sides of line 1, segment 2 must cross line 1.

Two different lines meet at only one point. So both crossings happen at that same point, and it lies on both segments.

To use this rule we need a way to tell which side of a line a point is on. That is the orientation test in section 4. It only multiplies and subtracts, so it never divides.

## 3. Ways to Represent a Line

Before the test, let us see how a line can be stored. There are three common forms.

![One line written three ways: two points (1, 1) and (5, 5), y = mx + c as y = x which fails for x = 3, and ax + by + c = 0 as 4x − 4y = 0](images/maths-geometry-lines-intersection/04-line-forms-a3ebfe25.png)

*The same line in three forms. Only slope and intercept fails for a vertical line.*

| Form | Segment 1 written this way | Good at | Problem |
|---|---|---|---|
| Two points | (1, 1) and (5, 5) | Segments and orientation | None for our tests |
| y = mx + c | y = x | Quick sketches by hand | Cannot store x = 3 |
| ax + by + c = 0 | 4x − 4y = 0 | Every line, even vertical | a, b and c must be computed |

To get the general form from two points (x1, y1) and (x2, y2), use a = y2 − y1 and b = x1 − x2. Then c = −(a × x1 + b × y1).

For (1, 1) and (5, 5) this gives a = 4, b = −4 and c = 0. So the line is 4x − 4y = 0, which is the same as y = x.

The vertical line through (3, 0) and (3, 6) gives a = 6, b = 0 and c = −18. That is 6x − 18 = 0, or x = 3. The general form has no trouble with it.

> **Note:** For segment problems keep the two endpoints. Every test in this doc works directly on them and never needs a slope.

## 4. The Orientation Test

Take a segment from P to Q and a third point R. The **orientation** of the three points tells us where R is. It can be to the left of the direction P → Q, to the right of it, or on the same line.

A **vector** here is just the step from one point to another. For example Q − P = (Qx − Px, Qy − Py), where Qx and Qy are the coordinates of Q. The 2D **cross product** of u = (ux, uy) and v = (vx, vy) is ux × vy − uy × vx.

Orientation takes u = Q − P and v = R − P. Written out in full it is `cross(P, Q, R) = (Qx − Px) × (Ry − Py) − (Qy − Py) × (Rx − Px)`.

![cross(P, Q, R) greater than 0 means R is on the left and the turn is counter clockwise. Less than 0 means right and clockwise. Equal to 0 means P, Q and R are collinear](images/maths-geometry-lines-intersection/05-orientation-a0f8df3f.png)

*Only the sign of the cross product matters.*

- **Positive**: R is on the left. Going P → Q → R is a **counter clockwise** turn. We return 1.
- **Negative**: R is on the right. It is a **clockwise** turn. We return −1.
- **Zero**: all three points lie on one straight line. They are **collinear**. We return 0.

### A Tiny Example

Let P = P3 (1, 5), Q = P4 (5, 1) and R = P1 (1, 1). Then P4 − P3 = (4, −4) and P1 − P3 = (0, −4).

The cross product is 4 × (−4) − (−4) × 0 = −16. It is negative, so P1 is on the right of the direction P3 → P4. We call this result `d1` and it is −1.

![P4 − P3 is (4, −4) and P1 − P3 is (0, −4). The cross product 4 × (−4) − (−4) × 0 is −16, so d1 is −1](images/maths-geometry-lines-intersection/06-cross-calc-8e123c58.png)

*One orientation by hand: −16 is negative, so d1 = −1.*

Why only the sign? The size of the cross product is twice the area of the triangle PQR. The sign says which way that triangle turns. For a side test we only need the turn.

> 💡 **With integer points the orientation test is exact.** It only multiplies and subtracts. There is no rounding and no division by zero.

## 5. Step by Step Example

We need four orientations. `d1` and `d2` give the sides of P1 and P2 against segment 2. `d3` and `d4` give the sides of P3 and P4 against segment 1.

| Value | Call | Cross product | Sign | Meaning |
|---|---|---|---|---|
| d1 | orientation(P3, P4, P1) | 4 × (−4) − (−4) × 0 = −16 | −1 | P1 is right of P3 → P4 |
| d2 | orientation(P3, P4, P2) | 4 × 0 − (−4) × 4 = 16 | 1 | P2 is left of P3 → P4 |
| d3 | orientation(P1, P2, P3) | 4 × 4 − 4 × 0 = 16 | 1 | P3 is left of P1 → P2 |
| d4 | orientation(P1, P2, P4) | 4 × 0 − 4 × 4 = −16 | −1 | P4 is right of P1 → P2 |

### Both Pairs Straddle

d1 = −1 and d2 = 1 are different. So P1 and P2 are on opposite sides of segment 2. d3 = 1 and d4 = −1 are also different. So P3 and P4 are on opposite sides of segment 1.

![Against segment 2: P1 gives −16 (right) and P2 gives 16 (left). Against segment 1: P3 gives 16 (left) and P4 gives −16 (right). d1 ≠ d2 and d3 ≠ d4, so the segments cross](images/maths-geometry-lines-intersection/07-cross-test-26def5f7.png)

*Each segment straddles the other, so they cross.*

Both pairs straddle. So the answer is **yes** and the segments cross. That took four orientation tests.

### One Pair Is Not Enough

Now shorten segment 1 so it runs from P1 (1, 1) to P2 (2, 2). Segment 2 stays the same.

| Value | Cross product | Sign |
|---|---|---|
| d1 | 4 × (−4) − (−4) × 0 = −16 | −1 |
| d2 | 4 × (−3) − (−4) × 1 = −8 | −1 |
| d3 | 1 × 4 − 1 × 0 = 4 | 1 |
| d4 | 1 × 0 − 1 × 4 = −4 | −1 |

Segment 2 still straddles the line through segment 1, because d3 ≠ d4. But d1 = d2 = −1. Both ends of segment 1 are on the right of segment 2.

![Against segment 2: P1 (1, 1) gives −16 and P2 (2, 2) gives −8, both right. Against segment 1: P3 gives 4 (left) and P4 gives −4 (right). d1 = d2, so there is no crossing](images/maths-geometry-lines-intersection/08-short-segment-1f63927a.png)

*P1 and P2 are on the same side of segment 2, so there is no crossing.*

Segment 1 stops at (2, 2) before it reaches segment 2. So there is **no crossing**. This is why we always check both pairs.

## 6. Handling the Tricky Cases

So far every orientation was 1 or −1. A value of 0 means a point lies exactly on the line through the other segment. Two cases need care.

### An End Touches the Other Segment

Keep segment 1 from (1, 1) to (5, 5). Let segment 2 run from P3 (3, 3) to P4 (5, 1). The point (3, 3) sits right on segment 1.

Now d3 = 0, because P3 lies on line 1. The other values are d1 = −1 from −8, d2 = 1 from 8 and d4 = −1 from −16. So d1 ≠ d2 and d3 ≠ d4 still hold, because 0 is not equal to −1.

![Against segment 2: P1 gives −8 (right) and P2 gives 8 (left). Against segment 1: P3 (3, 3) gives 0 (on the line) and P4 gives −16 (right). The test still passes and the segments touch at (3, 3)](images/maths-geometry-lines-intersection/09-touch-3e06c7ea.png)

*One orientation is 0, yet the general test still finds the touch at (3, 3).*

The general test says they meet, which is right. They touch at (3, 3). Why is this safe? P3 lies on both lines, so it is the one point where the lines meet. d1 ≠ d2 says segment 1 reaches line 2, and it can only do that at this same point.

### Both Segments on One Line

Now take segment 1 from (1, 1) to (2, 2) and segment 2 from (4, 4) to (5, 5). All four points lie on the line y = x.

All four orientations are 0. So d1 = d2 and the general test says no. That is correct here, but it would also say no for two overlapping pieces. For example (1, 1) to (3, 3) and (2, 2) to (4, 4) share the part from (2, 2) to (3, 3).

![Points (1, 1), (2, 2), (3, 3), (4, 4) and (5, 5) on one line. Segment 1 covers (1, 1) and (2, 2), segment 2 covers (4, 4) and (5, 5), with a gap at (3, 3). All four orientations are 0 and no endpoint lies inside the other box](images/maths-geometry-lines-intersection/10-collinear-59b8c000.png)

*Collinear segments with a gap between them do not meet.*

The fix is a **bounding box** check. The bounding box of a segment is the smallest rectangle with sides parallel to the axes that holds it. For (4, 4) to (5, 5) it is x from 4 to 5 and y from 4 to 5.

If an orientation is 0, the point is already on the other line. Then it lies on the other segment exactly when it is inside that segment's box.

In our example (1, 1) and (2, 2) are not inside the box of segment 2. (4, 4) and (5, 5) are not inside the box of segment 1. So there is **no intersection**. In the overlapping example (3, 3) is inside the box from (2, 2) to (4, 4), so those two segments do meet.

### The Full Check

![Decision chart: if d1 ≠ d2 and d3 ≠ d4 the segments intersect. Otherwise if some d is 0 and that point is inside the other box they intersect as a collinear overlap. Otherwise there is no intersection](images/maths-geometry-lines-intersection/11-full-check-3885f895.png)

*Run the general test first. Then the box checks.*

First run the general test. If it says no, check every orientation that is 0 with the box test. In practice this second step only matters when the segments lie on one line.

> **Note:** Decide early whether touching counts for your problem. Some problems want only a **proper crossing**, where the segments cross at a point inside both of them. For that use `d1 × d2 < 0` and `d3 × d4 < 0`. Any 0 then means no.

## 7. Finding the Intersection Point

Sometimes we also need the exact meeting point. Write every point of segment 1 as P1 + t × r, where r = P2 − P1. As t goes from 0 to 1 the point moves from P1 to P2.

Do the same for segment 2 with s = P4 − P3 and a second number u. The meeting point satisfies P1 + t × r = P3 + u × s.

Take the cross product of both sides with s. The cross product of s with itself is 0, so the u term disappears. What is left gives `t = cross(P3 − P1, s) / cross(r, s)`.

Here cross of two vectors is the same ux × vy − uy × vx from section 4.

### Work It Out

r = (5, 5) − (1, 1) = (4, 4) and s = (5, 1) − (1, 5) = (4, −4). So cross(r, s) = 4 × (−4) − 4 × 4 = −32.

P3 − P1 = (0, 4). Its cross with s is 0 × (−4) − 4 × 4 = −16. So t = −16 / −32 = 0.5.

![r = (4, 4) and s = (4, −4). cross(r, s) is −32 and cross(P3 − P1, s) is −16. t = 0.5 and the point is (1, 1) + 0.5 × (4, 4) = (3, 3)](images/maths-geometry-lines-intersection/12-intersection-point-ece1ed9b.png)

*t = 0.5 puts the meeting point halfway along segment 1, at (3, 3).*

The point is (1, 1) + 0.5 × (4, 4) = **(3, 3)**. It matches the slope method from section 1.

If cross(r, s) = 0 the two segments are parallel or collinear. There is no single meeting point, so the function reports that instead of dividing by zero.

The same formula can also test the segments. Compute u = cross(P3 − P1, r) / cross(r, s) as well. The segments meet when 0 ≤ t ≤ 1 and 0 ≤ u ≤ 1. Here u = (0 × 4 − 4 × 4) / −32 = 0.5.

> **Note:** Integer endpoints can meet at a fraction. Segments (0, 0) to (2, 1) and (0, 1) to (1, 0) meet at (2/3, 1/3). Use a double for the answer, or keep it as a fraction of two integers when exact values matter.

## 8. Code Implementation

`segmentsIntersect` returns true when two segments meet, and touching counts. It uses `orientation` for the sides and `onSegment` for the box check. `intersectionPoint` returns the meeting point of the two lines, or reports that they are parallel.

`main` runs the four examples from this doc and then prints the meeting point. C# uses PascalCase names. Python stores a point as a tuple `(x, y)` and uses snake_case names. Coordinates are 64 bit integers so the products cannot overflow.

**cpp**

```cpp
#include <iostream>
#include <algorithm>
#include <cstdio>
using namespace std;

struct Point {
    long long x, y;
};

long long cross(Point a, Point b, Point c) {
    return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x);
}

int orientation(Point a, Point b, Point c) {
    long long v = cross(a, b, c);
    if (v > 0) return 1;
    if (v < 0) return -1;
    return 0;
}

bool onSegment(Point a, Point b, Point p) {
    return min(a.x, b.x) <= p.x && p.x <= max(a.x, b.x) &&
           min(a.y, b.y) <= p.y && p.y <= max(a.y, b.y);
}

bool segmentsIntersect(Point p1, Point p2, Point p3, Point p4) {
    int d1 = orientation(p3, p4, p1);
    int d2 = orientation(p3, p4, p2);
    int d3 = orientation(p1, p2, p3);
    int d4 = orientation(p1, p2, p4);
    if (d1 != d2 && d3 != d4) return true;
    if (d1 == 0 && onSegment(p3, p4, p1)) return true;
    if (d2 == 0 && onSegment(p3, p4, p2)) return true;
    if (d3 == 0 && onSegment(p1, p2, p3)) return true;
    if (d4 == 0 && onSegment(p1, p2, p4)) return true;
    return false;
}

bool intersectionPoint(Point p1, Point p2, Point p3, Point p4, double& ix, double& iy) {
    long long rx = p2.x - p1.x, ry = p2.y - p1.y;
    long long sx = p4.x - p3.x, sy = p4.y - p3.y;
    long long den = rx * sy - ry * sx;
    if (den == 0) return false;
    long long num = (p3.x - p1.x) * sy - (p3.y - p1.y) * sx;
    double t = (double)num / den;
    ix = p1.x + t * rx;
    iy = p1.y + t * ry;
    return true;
}

int main() {
    Point p1 = {1, 1}, p2 = {5, 5}, p3 = {1, 5}, p4 = {5, 1};
    cout << boolalpha;
    cout << "cross: " << segmentsIntersect(p1, p2, p3, p4) << "\n";
    cout << "short: " << segmentsIntersect({1, 1}, {2, 2}, p3, p4) << "\n";
    cout << "touch: " << segmentsIntersect(p1, p2, {3, 3}, {5, 1}) << "\n";
    cout << "collinear: " << segmentsIntersect({1, 1}, {2, 2}, {4, 4}, {5, 5}) << "\n";
    double ix, iy;
    if (intersectionPoint(p1, p2, p3, p4, ix, iy)) {
        printf("point: (%.1f, %.1f)\n", ix, iy);
    }
    return 0;
}
```

**java**

```java
public class Main {
    static class Point {
        long x, y;

        Point(long x, long y) {
            this.x = x;
            this.y = y;
        }
    }

    static long cross(Point a, Point b, Point c) {
        return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x);
    }

    static int orientation(Point a, Point b, Point c) {
        long v = cross(a, b, c);
        if (v > 0) return 1;
        if (v < 0) return -1;
        return 0;
    }

    static boolean onSegment(Point a, Point b, Point p) {
        return Math.min(a.x, b.x) <= p.x && p.x <= Math.max(a.x, b.x)
                && Math.min(a.y, b.y) <= p.y && p.y <= Math.max(a.y, b.y);
    }

    static boolean segmentsIntersect(Point p1, Point p2, Point p3, Point p4) {
        int d1 = orientation(p3, p4, p1);
        int d2 = orientation(p3, p4, p2);
        int d3 = orientation(p1, p2, p3);
        int d4 = orientation(p1, p2, p4);
        if (d1 != d2 && d3 != d4) return true;
        if (d1 == 0 && onSegment(p3, p4, p1)) return true;
        if (d2 == 0 && onSegment(p3, p4, p2)) return true;
        if (d3 == 0 && onSegment(p1, p2, p3)) return true;
        if (d4 == 0 && onSegment(p1, p2, p4)) return true;
        return false;
    }

    static double[] intersectionPoint(Point p1, Point p2, Point p3, Point p4) {
        long rx = p2.x - p1.x, ry = p2.y - p1.y;
        long sx = p4.x - p3.x, sy = p4.y - p3.y;
        long den = rx * sy - ry * sx;
        if (den == 0) return null;
        long num = (p3.x - p1.x) * sy - (p3.y - p1.y) * sx;
        double t = (double) num / den;
        return new double[] {p1.x + t * rx, p1.y + t * ry};
    }

    public static void main(String[] args) {
        Point p1 = new Point(1, 1), p2 = new Point(5, 5);
        Point p3 = new Point(1, 5), p4 = new Point(5, 1);
        System.out.println("cross: " + segmentsIntersect(p1, p2, p3, p4));
        System.out.println("short: " + segmentsIntersect(new Point(1, 1), new Point(2, 2), p3, p4));
        System.out.println("touch: " + segmentsIntersect(p1, p2, new Point(3, 3), new Point(5, 1)));
        System.out.println("collinear: " + segmentsIntersect(new Point(1, 1), new Point(2, 2), new Point(4, 4), new Point(5, 5)));
        double[] p = intersectionPoint(p1, p2, p3, p4);
        if (p != null) {
            System.out.printf("point: (%.1f, %.1f)%n", p[0], p[1]);
        }
    }
}
```

**python**

```python
def cross(a, b, c):
    return (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])


def orientation(a, b, c):
    v = cross(a, b, c)
    if v > 0:
        return 1
    if v < 0:
        return -1
    return 0


def on_segment(a, b, p):
    return (min(a[0], b[0]) <= p[0] <= max(a[0], b[0])
            and min(a[1], b[1]) <= p[1] <= max(a[1], b[1]))


def segments_intersect(p1, p2, p3, p4):
    d1 = orientation(p3, p4, p1)
    d2 = orientation(p3, p4, p2)
    d3 = orientation(p1, p2, p3)
    d4 = orientation(p1, p2, p4)
    if d1 != d2 and d3 != d4:
        return True
    if d1 == 0 and on_segment(p3, p4, p1):
        return True
    if d2 == 0 and on_segment(p3, p4, p2):
        return True
    if d3 == 0 and on_segment(p1, p2, p3):
        return True
    if d4 == 0 and on_segment(p1, p2, p4):
        return True
    return False


def intersection_point(p1, p2, p3, p4):
    rx, ry = p2[0] - p1[0], p2[1] - p1[1]
    sx, sy = p4[0] - p3[0], p4[1] - p3[1]
    den = rx * sy - ry * sx
    if den == 0:
        return None
    num = (p3[0] - p1[0]) * sy - (p3[1] - p1[1]) * sx
    t = num / den
    return (p1[0] + t * rx, p1[1] + t * ry)


if __name__ == "__main__":
    p1, p2, p3, p4 = (1, 1), (5, 5), (1, 5), (5, 1)
    print("cross:", str(segments_intersect(p1, p2, p3, p4)).lower())
    print("short:", str(segments_intersect((1, 1), (2, 2), p3, p4)).lower())
    print("touch:", str(segments_intersect(p1, p2, (3, 3), (5, 1))).lower())
    print("collinear:", str(segments_intersect((1, 1), (2, 2), (4, 4), (5, 5))).lower())
    p = intersection_point(p1, p2, p3, p4)
    if p is not None:
        print(f"point: ({p[0]:.1f}, {p[1]:.1f})")
```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    struct Point
    {
        public long X;
        public long Y;

        public Point(long x, long y)
        {
            X = x;
            Y = y;
        }
    }

    static long Cross(Point a, Point b, Point c)
    {
        return (b.X - a.X) * (c.Y - a.Y) - (b.Y - a.Y) * (c.X - a.X);
    }

    static int Orientation(Point a, Point b, Point c)
    {
        long v = Cross(a, b, c);
        if (v > 0) return 1;
        if (v < 0) return -1;
        return 0;
    }

    static bool OnSegment(Point a, Point b, Point p)
    {
        return Math.Min(a.X, b.X) <= p.X && p.X <= Math.Max(a.X, b.X)
            && Math.Min(a.Y, b.Y) <= p.Y && p.Y <= Math.Max(a.Y, b.Y);
    }

    static bool SegmentsIntersect(Point p1, Point p2, Point p3, Point p4)
    {
        int d1 = Orientation(p3, p4, p1);
        int d2 = Orientation(p3, p4, p2);
        int d3 = Orientation(p1, p2, p3);
        int d4 = Orientation(p1, p2, p4);
        if (d1 != d2 && d3 != d4) return true;
        if (d1 == 0 && OnSegment(p3, p4, p1)) return true;
        if (d2 == 0 && OnSegment(p3, p4, p2)) return true;
        if (d3 == 0 && OnSegment(p1, p2, p3)) return true;
        if (d4 == 0 && OnSegment(p1, p2, p4)) return true;
        return false;
    }

    static bool IntersectionPoint(Point p1, Point p2, Point p3, Point p4, out double ix, out double iy)
    {
        long rx = p2.X - p1.X, ry = p2.Y - p1.Y;
        long sx = p4.X - p3.X, sy = p4.Y - p3.Y;
        long den = rx * sy - ry * sx;
        ix = 0;
        iy = 0;
        if (den == 0) return false;
        long num = (p3.X - p1.X) * sy - (p3.Y - p1.Y) * sx;
        double t = (double)num / den;
        ix = p1.X + t * rx;
        iy = p1.Y + t * ry;
        return true;
    }

    static string Show(bool value)
    {
        return value ? "true" : "false";
    }

    static void Main()
    {
        Point p1 = new Point(1, 1), p2 = new Point(5, 5);
        Point p3 = new Point(1, 5), p4 = new Point(5, 1);
        Console.WriteLine("cross: " + Show(SegmentsIntersect(p1, p2, p3, p4)));
        Console.WriteLine("short: " + Show(SegmentsIntersect(new Point(1, 1), new Point(2, 2), p3, p4)));
        Console.WriteLine("touch: " + Show(SegmentsIntersect(p1, p2, new Point(3, 3), new Point(5, 1))));
        Console.WriteLine("collinear: " + Show(SegmentsIntersect(new Point(1, 1), new Point(2, 2), new Point(4, 4), new Point(5, 5))));
        if (IntersectionPoint(p1, p2, p3, p4, out double ix, out double iy))
        {
            Console.WriteLine("point: (" + ix.ToString("F1", CultureInfo.InvariantCulture) + ", " + iy.ToString("F1", CultureInfo.InvariantCulture) + ")");
        }
    }
}
```

**go**

```go
package main

import "fmt"

type Point struct {
	X, Y int64
}

func cross(a, b, c Point) int64 {
	return (b.X-a.X)*(c.Y-a.Y) - (b.Y-a.Y)*(c.X-a.X)
}

func orientation(a, b, c Point) int {
	v := cross(a, b, c)
	if v > 0 {
		return 1
	}
	if v < 0 {
		return -1
	}
	return 0
}

func minOf(a, b int64) int64 {
	if a < b {
		return a
	}
	return b
}

func maxOf(a, b int64) int64 {
	if a > b {
		return a
	}
	return b
}

func onSegment(a, b, p Point) bool {
	return minOf(a.X, b.X) <= p.X && p.X <= maxOf(a.X, b.X) &&
		minOf(a.Y, b.Y) <= p.Y && p.Y <= maxOf(a.Y, b.Y)
}

func segmentsIntersect(p1, p2, p3, p4 Point) bool {
	d1 := orientation(p3, p4, p1)
	d2 := orientation(p3, p4, p2)
	d3 := orientation(p1, p2, p3)
	d4 := orientation(p1, p2, p4)
	if d1 != d2 && d3 != d4 {
		return true
	}
	if d1 == 0 && onSegment(p3, p4, p1) {
		return true
	}
	if d2 == 0 && onSegment(p3, p4, p2) {
		return true
	}
	if d3 == 0 && onSegment(p1, p2, p3) {
		return true
	}
	if d4 == 0 && onSegment(p1, p2, p4) {
		return true
	}
	return false
}

func intersectionPoint(p1, p2, p3, p4 Point) (float64, float64, bool) {
	rx, ry := p2.X-p1.X, p2.Y-p1.Y
	sx, sy := p4.X-p3.X, p4.Y-p3.Y
	den := rx*sy - ry*sx
	if den == 0 {
		return 0, 0, false
	}
	num := (p3.X-p1.X)*sy - (p3.Y-p1.Y)*sx
	t := float64(num) / float64(den)
	return float64(p1.X) + t*float64(rx), float64(p1.Y) + t*float64(ry), true
}

func main() {
	p1, p2, p3, p4 := Point{1, 1}, Point{5, 5}, Point{1, 5}, Point{5, 1}
	fmt.Println("cross:", segmentsIntersect(p1, p2, p3, p4))
	fmt.Println("short:", segmentsIntersect(Point{1, 1}, Point{2, 2}, p3, p4))
	fmt.Println("touch:", segmentsIntersect(p1, p2, Point{3, 3}, Point{5, 1}))
	fmt.Println("collinear:", segmentsIntersect(Point{1, 1}, Point{2, 2}, Point{4, 4}, Point{5, 5}))
	if x, y, ok := intersectionPoint(p1, p2, p3, p4); ok {
		fmt.Printf("point: (%.1f, %.1f)\n", x, y)
	}
}
```

- `cross(a, b, c)` is the formula from section 4. `orientation` turns its sign into 1, −1 or 0.
- `onSegment(a, b, p)` only checks the bounding box. It is correct only when p is already on the line through a and b. That is why each call sits behind an orientation of 0.
- `d1 != d2 && d3 != d4` is the general test. It covers proper crossings and the touching case with one 0.
- The four `if` lines after it handle the collinear case from section 6.
- `intersectionPoint` computes `den = cross(r, s)`. If it is 0 the lines are parallel and there is no single point. Otherwise `t = num / den` and the point is P1 + t × r.
- The program prints true, false, true and false for the four examples. Then it prints point: (3.0, 3.0). These match sections 5, 6 and 7.

## 9. Time and Space Complexity

Every function does a fixed number of multiplications and comparisons. Nothing depends on the size of the input.

| Operation | Time | Space | Why |
|---|---|---|---|
| orientation | O(1) | O(1) | Two multiplications and one subtraction |
| segmentsIntersect | O(1) | O(1) | Four orientations and at most four box checks |
| intersectionPoint | O(1) | O(1) | Two cross products and one division |
| Every pair of n segments | O(n²) | O(1) | n(n − 1) / 2 pairs, each O(1) |

For one pair the work is constant. The cost only grows when you test many segments. Checking every pair of n segments is O(n²). A line sweep can find out whether any two of them cross in O(n log n).

Space is O(1) because we keep only a few numbers. With coordinates between −10⁹ and 10⁹ a product can reach about 4 × 10¹⁸. That fits in a 64 bit integer but not in a 32 bit one.

## 10. Common Mistakes

These are the bugs beginners hit most often with segment checks.

- **Using slopes.** y = mx + c breaks for vertical and parallel segments. Fix: work with the endpoints and the orientation test.
- **Checking only one pair.** P1 and P2 on opposite sides of line 2 is not enough. The short segment in section 5 shows why. Fix: check both pairs.
- **Forgetting the collinear case.** When all four orientations are 0 the general test says no, even for overlapping segments. Fix: add the bounding box checks.
- **Box check without the orientation guard.** A point can be inside a segment's box and still be off its line. For example (1, 5) is inside the box of (1, 1) to (5, 5) but not on that segment. Fix: call `onSegment` only when the orientation is 0.
- **Overflow.** With large coordinates the products pass the 32 bit range. Fix: use `long long`, `long` or `int64`.
- **Comparing decimals with ==.** With floating point coordinates a cross product that should be 0 may come out as 1e−15. Fix: treat any value smaller than a tiny epsilon such as 1e−9 as 0.

## 11. When To Use It

Look for these signals in the problem statement.

- Roads, walls, wires or paths are given as **line segments** by their endpoints.
- The question asks if any of them **cross**, **touch** or **overlap**.
- A polygon must be **simple**. That means no two of its edges cross.
- A moving object must not pass through a wall, as in collision detection.
- You need the exact **meeting point** of two lines.

![Decision: if segments or paths need to meet, use four orientation tests for a yes or no answer and the cross product formula for t when you need the exact point](images/maths-geometry-lines-intersection/13-when-to-use-c787af06.png)

*Use orientation for yes or no. Use the formula for t when you need the point.*

### Classic Problems

- Line Segment Intersection, CSES 2190 (the exact check in this doc)
- Point in Polygon, CSES 2192 (uses orientation and the on segment check)
- Self Crossing, LeetCode 335 (does a path cross itself)
- Check whether a polygon is simple (no two edges cross)
- Find if any two of n segments intersect with a line sweep

## 12. Key Takeaways

- Store a segment by its two endpoints. Slopes break on vertical and parallel lines, so avoid them.
- The orientation test is the sign of cross(P, Q, R). It is positive for left, negative for right and 0 for collinear.
- Two segments meet when d1 ≠ d2 and d3 ≠ d4. In words, each segment straddles the line through the other.
- When all four orientations are 0 the segments are collinear. Then check if any endpoint lies inside the other segment's bounding box.
- The meeting point is P1 + t × r with t = cross(P3 − P1, s) / cross(r, s). If cross(r, s) = 0 the lines are parallel.
- Every check takes O(1) time and O(1) space. Use 64 bit integers to keep it exact.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Rectangle Overlap](https://leetcode.com/problems/rectangle-overlap/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/rectangle-overlap.md) |
| 2 | [Minimum Lines to Represent a Line Chart](https://leetcode.com/problems/minimum-lines-to-represent-a-line-chart/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/minimum-lines-to-represent-a-line-chart.md) |
| 3 | [Line Reflection](https://leetcode.com/problems/line-reflection/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/line-reflection.md) |
