# Distance & Slope

*Maths / Geometry › Distance & Slope*

> Measure how far apart points are and how steep a line is, with the common pitfalls

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-distance-slope

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-distance-slope-4f4893179671f606becb.mp4)

[![Video lesson](images/maths-geometry-distance-slope/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-distance-slope-4f4893179671f606becb.mp4)

## Introduction

**Distance** tells you how far apart two points are. **Slope** tells you how steep the straight line through them is.

Think of a map of your town. Distance is how far the chai shop is from your home. Slope is how steeply the road to it climbs.

Many geometry questions in interviews are built on these two ideas. Finding the closest point and checking if points lie on one line are two common ones. Both have a trap with square roots and division that quietly breaks beginner code.

By the end of this doc you will be able to compute both exactly with whole numbers and avoid those traps.

![Points A at 1, 2 and B at 4, 6 give a distance of 5 and a slope of 4/3](images/maths-geometry-distance-slope/01-overview-4556b2f2.png)

*Two points give a distance and a slope.*

## 1. The Problem It Solves

A **point** is written as (x, y). x tells how far right the point is and y tells how far up it is. Here are the points we will use through the whole doc.

| Point | x | y |
|---|---|---|
| A | 1 | 2 |
| B | 4 | 6 |
| C | 7 | 10 |
| D | 7 | 9 |
| E | −2 | 5 |

Typical questions look like this. Which of B, C and E is closest to A? Do A, B and C lie on one straight line? Is D on that line or to one side of it?

### The Naive Way

The first idea is to use the school formulas as they are. Distance is √(dx² + dy²) and slope is dy / dx. Here **dx** is the change in x and **dy** is the change in y between the two points.

| Question | Naive way | What goes wrong |
|---|---|---|
| Which point is closest? | Take √ for every point | Slower, and every result is rounded |
| Same line? | Compare dy / dx as decimals | Divides by zero when dx = 0 |
| Same slope? | Compare two decimals with == | Rounding can make different slopes equal |

![The naive way takes a square root for each distance and divides dy by dx for each slope. Roots are slow and rounded. Division breaks when dx is 0](images/maths-geometry-distance-slope/02-naive-way-0eb49813.png)

*The naive way uses a square root and a division. Both cause trouble.*

### Why the Naive Way Breaks

A computer stores a decimal like √18 = 4.2426... in a fixed number of bits. It keeps about 16 digits and rounds off the rest. This rounded type is called a **floating point** number, or a `double` in most languages.

Rounding can merge two different values into one. Take the slopes 999999999/1000000000 and 999999998/999999999. They are different fractions. Stored as doubles they become exactly the same number, so a check with == says they are equal.

Division has a second problem. For the points (2, 1) and (2, 5) the change in x is 0. So dy / dx is 4 / 0. Integer code crashes here and decimal code gets infinity.

## 2. The Core Idea

Each formula has one part that causes the trouble. For distance it is the square root. For slope it is the division. The core idea is to remove both and work only with whole numbers.

A distance is never negative. For numbers that are not negative, a bigger number always has a bigger square. So the point with the smaller squared distance is also the closer point. We compare 25 and 18 instead of √25 and √18.

For slopes we **cross multiply**. Two fractions dy1/dx1 and dy2/dx2 are equal exactly when dy1 × dx2 = dy2 × dx1. Checking 4/3 against 8/6 becomes 4 × 6 = 24 against 8 × 3 = 24. They match with no division at all.

![Comparing root 25 with root 18 becomes comparing 25 with 18. Checking 4/3 against 8/6 becomes 4 times 6 against 8 times 3, both 24](images/maths-geometry-distance-slope/03-core-idea-a7aad005.png)

*Squares replace roots and products replace division.*

> 💡 **Compare squared distances instead of distances. Cross multiply instead of dividing.** With whole number points every step then stays an exact whole number.

Why is this always correct? Squaring keeps the order of numbers that are not negative. Cross multiplying is the same equation with both sides multiplied by dx1 × dx2.

It even works when a dx is 0. If dx1 = 0 the check becomes dy1 × dx2 = 0. For two different points dy1 is not 0, so this is true only when dx2 is also 0. So a vertical direction matches only another vertical direction, which is exactly right.

Sums and products of whole numbers are exact. So the answer can never be off by a rounding error.

## 3. Distance Between Two Points

To go from A = (1, 2) to B = (4, 6) you can walk right and then up. The sideways part is dx = 4 − 1 = 3. It is also called the **run**. The upward part is dy = 6 − 2 = 4. It is also called the **rise**.

The run and the rise meet at a right angle at the corner (4, 2). The straight path from A to B is the longest side of that right triangle. The **Pythagorean theorem** says this side squared equals the sum of the squares of the other two sides.

![From A at 1, 2 the run of 3 reaches the corner at 4, 2. The rise of 4 reaches B at 4, 6. The straight path from A to B is 5](images/maths-geometry-distance-slope/04-distance-triangle-95747a2f.png)

*Run 3 and rise 4 form a right triangle. The straight path is 5.*

So **distance = √(dx² + dy²)**. For A and B this is √(3² + 4²) = √(9 + 16) = √25 = 5.

The order of the points does not matter. From B to A we get dx = −3 and dy = −4. Squaring removes the minus signs, so the distance is still 5.

### Other Distances on a Grid

Some problems measure distance in a different way. On a grid where you may only move along rows and columns, the distance is the **Manhattan distance** |dx| + |dy|. When a diagonal move also costs 1, it is the **Chebyshev distance** max(|dx|, |dy|).

| Name | Formula | A to B | Used when |
|---|---|---|---|
| Euclidean | √(dx² + dy²) | 5 | Straight line path |
| Manhattan | \|dx\| + \|dy\| | 3 + 4 = 7 | Moves only along rows and columns |
| Chebyshev | max(\|dx\|, \|dy\|) | 4 | Diagonal moves also cost 1 |

Read the problem to see which one it wants. In this doc distance means the straight line Euclidean distance.

## 4. Squared Distance

The **squared distance** is dx² + dy² without the square root. The code calls it `dist2`. For A and B it is 9 + 16 = 25.

Use it whenever you only need to compare distances. The closest point is the one with the smallest `dist2`. A point lies inside or on a circle of radius r when `dist2 ≤ r × r`.

Is B within radius 6 of A? Here `dist2` = 25 and r × r = 36. 25 ≤ 36, so the answer is yes. No square root was needed.

> **Note:** Take the square root only when the question asks for the actual distance value. Even then take it once at the end, not inside a loop.

### Watch the Size of the Numbers

Squares grow fast. If coordinates lie between −10⁹ and 10⁹ then dx can reach 2 × 10⁹. Its square can reach 4 × 10¹⁸ and dx² + dy² can reach 8 × 10¹⁸.

A 32 bit `int` holds only about 2.1 × 10⁹. A 64 bit integer holds about 9.2 × 10¹⁸, so the sum just fits. Use `long long` in C++, `long` in Java and C#, and `int64` in Go. Python integers never overflow.

## 5. Slope of a Line

The **slope** tells how steep a line is. It is the rise divided by the run, so slope = dy / dx. It says how far the line goes up for every one step it goes right.

From A = (1, 2) to B = (4, 6) the slope is 4 / 3. The line goes up 4 for every 3 steps to the right. That is about 1.33 up per step.

Any two points on the same straight line give the same slope. From A to C = (7, 10) we get 8 / 6, which is also 4/3. That is why C lies on the line through A and B.

![Four kinds of slope. Positive 4/3 climbs. Negative minus 1 falls. Zero is flat. A vertical line has dx 0 so its slope is undefined](images/maths-geometry-distance-slope/05-slope-types-15df32b4.png)

*The sign of the slope tells the direction. A vertical line has no slope.*

A positive slope climbs from left to right. A negative slope falls. A slope of 0 is a flat horizontal line.

### The Vertical Line Problem

A **vertical line** goes straight up, like the line from (2, 1) to (2, 5). Here dx = 0, so the slope would be 4 / 0. Nothing can be divided by zero, so the slope is **undefined**.

In code, integer division by zero crashes the program. Decimal division gives infinity. Going from (2, 5) to (2, 1) gives −4 / 0, which is minus infinity for the very same line. So a decimal slope cannot be trusted for vertical lines.

### Slope as an Exact Fraction

Some problems need the slope as a key, for example to group points by their direction from one point. We store it as a pair (dy, dx) of whole numbers instead of a decimal. We call this pair the **slope key**.

One slope can be written in many ways. 4/3, 8/6 and −4/−3 are all the same slope. So we bring every pair to one standard form with two rules.

- Divide both numbers by their **greatest common divisor** or **gcd**. It is the biggest number that divides both. gcd(8, 6) = 2, so 8/6 becomes 4/3.
- Fix the sign. If dx is negative, flip the sign of both numbers. If dx is 0 and dy is negative, flip both too. So −4/−3 becomes 4/3.

With these rules every vertical line gets the key 1/0 and every flat line gets 0/1. The key is only stored as a pair and never divided, so 1/0 causes no error.

![A to C has dy 8 and dx 6, divided by gcd 2 gives key 4/3. B to A has dy minus 4 and dx minus 3, flipping signs gives 4/3. A vertical pair 4 and 0 divided by gcd 4 gives 1/0](images/maths-geometry-distance-slope/06-slope-key-43545ad3.png)

*Divide by the gcd and fix the sign. Equal slopes get equal keys.*

> 💡 **Store a slope as a reduced pair (dy, dx) with a fixed sign, never as a decimal.** Equal slopes then always get equal keys.

## 6. Collinearity With the Cross Product

Points are **collinear** when they all lie on one straight line. To test three points A, B and C we look at two arrows that both start at A.

An arrow with an x part and a y part is called a **vector**. The arrow from A to B is AB = B − A = (3, 4). The arrow from A to C is AC = C − A = (6, 8).

The **cross product** of two vectors (x1, y1) and (x2, y2) is x1 × y2 − y1 × x2. For three points it is written like this.

`cross(A, B, C) = (B.x − A.x) × (C.y − A.y) − (B.y − A.y) × (C.x − A.x)`

This is the cross multiplied slope check from the core idea. AB has slope 4/3 and AC has slope 8/6. The cross product is the difference of the two products: 3 × 8 − 4 × 6 = 24 − 24 = 0.

![From A the vectors AB equals 3, 4 and AC equals 6, 8. Cross is 3 times 8 minus 4 times 6, which is 0, so A, B and C lie on one line](images/maths-geometry-distance-slope/07-cross-zero-81c316a8.png)

*The cross product of AB and AC is 0, so A, B and C are collinear.*

When the cross product is 0, both arrows point along the same line. So A, B and C are collinear.

> 💡 **Three points are collinear exactly when cross(A, B, C) = 0.** There is no division and no special case for vertical lines.

### What the Sign Tells You

The cross product also tells which side of the line a point is on. Stand at A and face B. Then look at a third point P.

- cross greater than 0: P is to your left. The path A → B → P turns **anticlockwise**.
- cross equal to 0: P is on the line.
- cross less than 0: P is to your right. The path A → B → P turns **clockwise**.

For D = (7, 9) the vector AD is (6, 7). The cross product is 3 × 7 − 4 × 6 = 21 − 24 = −3. So D is to the right of the line. It sits one unit below C = (7, 10), which is on the line.

For E = (−2, 5) the vector AE is (−3, 3). The cross product is 3 × 3 − 4 × (−3) = 9 + 12 = 21. So E is to the left.

![Cross greater than 0 means the point is left of A to B, as for E with 21. Equal to 0 means on the line, as for C. Less than 0 means right, as for D with minus 3](images/maths-geometry-distance-slope/08-cross-sign-77016778.png)

*The sign of the cross product tells the side of the line.*

### Vertical Lines Need No Special Case

Take the points (2, 1), (2, 5) and (2, 9). The two vectors are (0, 4) and (0, 8). The cross product is 0 × 8 − 4 × 0 = 0, so the points are collinear. A slope check would have divided by zero here. The cross product only multiplies.

> **Note:** Each product inside the cross product can be as large as a squared distance. Use 64 bit integers here too.

## 7. Step by Step Example

Let us find the point closest to A = (1, 2) in the list `pts = [(4, 6), (7, 10), (−2, 5)]`. These are B, C and E from our table. The variable `best` holds the index of the closest point seen so far.

We start with `best = 0`. Then we compare each later point with the current best using `dist2`.

### Start With the First Point

For (4, 6) we get dx = 4 − 1 = 3 and dy = 6 − 2 = 4. So `dist2` = 9 + 16 = 25. It is the only point seen so far, so `best = 0`.

![Index 0 holding 4, 6 is current. dx is 3, dy is 4 and dist2 is 25, so best is index 0](images/maths-geometry-distance-slope/09-closest-1-d8b27e9f.png)

*The first point gives dist2 = 25 and becomes the best.*

### Check the Second Point

For (7, 10) we get dx = 6 and dy = 8. So `dist2` = 36 + 64 = 100. 100 is not smaller than 25, so `best` stays 0.

![Index 1 holding 7, 10 is current. dx is 6, dy is 8 and dist2 is 100. That is more than 25, so best stays index 0](images/maths-geometry-distance-slope/10-closest-2-a6ce8949.png)

*The second point is farther, so the best does not change.*

### Check the Third Point

For (−2, 5) we get dx = −2 − 1 = −3 and dy = 5 − 2 = 3. So `dist2` = 9 + 9 = 18. 18 is smaller than 25, so `best` becomes 2.

![Index 2 holding minus 2, 5 is the closest. dx is minus 3, dy is 3 and dist2 is 18. That is less than 25, so best becomes index 2](images/maths-geometry-distance-slope/11-closest-3-3cc3d061.png)

*The third point has dist2 = 18 and is the closest.*

| Step | i | Point | dx | dy | dist2 | best |
|---|---|---|---|---|---|---|
| 1 | 0 | (4, 6) | 3 | 4 | 25 | 0 (25) |
| 2 | 1 | (7, 10) | 6 | 8 | 100 | 0 (25) |
| 3 | 2 | (−2, 5) | −3 | 3 | 18 | **2 (18)** |

The closest point is **(−2, 5)** with squared distance 18. If the question wants the real distance, take one square root at the end: √18 ≈ 4.24.

### Check Points Against Line AB

Now test C, D and E against the line through A and B. The vector AB = (3, 4) is the same in every row.

| Point | Vector from A | cross | Result |
|---|---|---|---|
| C = (7, 10) | (6, 8) | 3 × 8 − 4 × 6 = 0 | **Collinear** |
| D = (7, 9) | (6, 7) | 3 × 7 − 4 × 6 = −3 | Right of A → B |
| E = (−2, 5) | (−3, 3) | 3 × 3 − 4 × (−3) = 21 | Left of A → B |

So only C lies on line AB. Every number here matches what the code prints in the next section.

## 8. Code Implementation

`dist2` returns the squared distance between two points. `slopeKey` returns the reduced slope pair (dy, dx). `cross` returns the cross product and `collinear` checks it against 0. `closestIndex` returns the index of the point nearest to `a`.

C# uses PascalCase names and Python uses snake_case names. Python stores a point as a tuple `(x, y)`. The other languages use a small `Point` type with 64 bit fields.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <cmath>
#include <cstdio>
#include <utility>
using namespace std;

struct Point {
    long long x, y;
};

long long dist2(Point a, Point b) {
    long long dx = b.x - a.x;
    long long dy = b.y - a.y;
    return dx * dx + dy * dy;
}

long long gcdOf(long long a, long long b) {
    while (b != 0) {
        long long t = a % b;
        a = b;
        b = t;
    }
    return a;
}

pair<long long, long long> slopeKey(Point a, Point b) {
    long long dy = b.y - a.y;
    long long dx = b.x - a.x;
    long long g = gcdOf(llabs(dy), llabs(dx));
    dy /= g;
    dx /= g;
    if (dx < 0 || (dx == 0 && dy < 0)) {
        dy = -dy;
        dx = -dx;
    }
    return {dy, dx};
}

long long cross(Point a, Point b, Point c) {
    return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x);
}

bool collinear(Point a, Point b, Point c) {
    return cross(a, b, c) == 0;
}

int closestIndex(Point a, const vector<Point>& pts) {
    int best = 0;
    for (int i = 1; i < (int)pts.size(); i++) {
        if (dist2(a, pts[i]) < dist2(a, pts[best])) {
            best = i;
        }
    }
    return best;
}

int main() {
    Point a = {1, 2}, b = {4, 6}, c = {7, 10}, d = {7, 9};
    cout << "dist2(A, B) = " << dist2(a, b) << endl;
    printf("distance(A, B) = %.2f\n", sqrt((double)dist2(a, b)));
    pair<long long, long long> k1 = slopeKey(a, b);
    pair<long long, long long> k2 = slopeKey(b, a);
    pair<long long, long long> k3 = slopeKey(a, c);
    cout << "slopeKey(A, B) = " << k1.first << "/" << k1.second << endl;
    cout << "slopeKey(B, A) = " << k2.first << "/" << k2.second << endl;
    cout << "slopeKey(A, C) = " << k3.first << "/" << k3.second << endl;
    cout << "cross(A, B, C) = " << cross(a, b, c) << endl;
    cout << "cross(A, B, D) = " << cross(a, b, d) << endl;
    cout << "collinear(A, B, C) = " << (collinear(a, b, c) ? "true" : "false") << endl;
    cout << "collinear(A, B, D) = " << (collinear(a, b, d) ? "true" : "false") << endl;
    vector<Point> pts = {{4, 6}, {7, 10}, {-2, 5}};
    Point p = pts[closestIndex(a, pts)];
    cout << "closest to A = (" << p.x << ", " << p.y << ")" << endl;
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

    static long dist2(Point a, Point b) {
        long dx = b.x - a.x;
        long dy = b.y - a.y;
        return dx * dx + dy * dy;
    }

    static long gcdOf(long a, long b) {
        while (b != 0) {
            long t = a % b;
            a = b;
            b = t;
        }
        return a;
    }

    static long[] slopeKey(Point a, Point b) {
        long dy = b.y - a.y;
        long dx = b.x - a.x;
        long g = gcdOf(Math.abs(dy), Math.abs(dx));
        dy /= g;
        dx /= g;
        if (dx < 0 || (dx == 0 && dy < 0)) {
            dy = -dy;
            dx = -dx;
        }
        return new long[] {dy, dx};
    }

    static long cross(Point a, Point b, Point c) {
        return (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x);
    }

    static boolean collinear(Point a, Point b, Point c) {
        return cross(a, b, c) == 0;
    }

    static int closestIndex(Point a, Point[] pts) {
        int best = 0;
        for (int i = 1; i < pts.length; i++) {
            if (dist2(a, pts[i]) < dist2(a, pts[best])) {
                best = i;
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Point a = new Point(1, 2), b = new Point(4, 6), c = new Point(7, 10), d = new Point(7, 9);
        System.out.println("dist2(A, B) = " + dist2(a, b));
        System.out.printf("distance(A, B) = %.2f%n", Math.sqrt(dist2(a, b)));
        long[] k1 = slopeKey(a, b);
        long[] k2 = slopeKey(b, a);
        long[] k3 = slopeKey(a, c);
        System.out.println("slopeKey(A, B) = " + k1[0] + "/" + k1[1]);
        System.out.println("slopeKey(B, A) = " + k2[0] + "/" + k2[1]);
        System.out.println("slopeKey(A, C) = " + k3[0] + "/" + k3[1]);
        System.out.println("cross(A, B, C) = " + cross(a, b, c));
        System.out.println("cross(A, B, D) = " + cross(a, b, d));
        System.out.println("collinear(A, B, C) = " + collinear(a, b, c));
        System.out.println("collinear(A, B, D) = " + collinear(a, b, d));
        Point[] pts = {new Point(4, 6), new Point(7, 10), new Point(-2, 5)};
        Point p = pts[closestIndex(a, pts)];
        System.out.println("closest to A = (" + p.x + ", " + p.y + ")");
    }
}

```

**python**

```python
import math


def dist2(a, b):
    dx = b[0] - a[0]
    dy = b[1] - a[1]
    return dx * dx + dy * dy


def gcd_of(a, b):
    while b != 0:
        a, b = b, a % b
    return a


def slope_key(a, b):
    dy = b[1] - a[1]
    dx = b[0] - a[0]
    g = gcd_of(abs(dy), abs(dx))
    dy //= g
    dx //= g
    if dx < 0 or (dx == 0 and dy < 0):
        dy = -dy
        dx = -dx
    return (dy, dx)


def cross(a, b, c):
    return (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])


def collinear(a, b, c):
    return cross(a, b, c) == 0


def closest_index(a, pts):
    best = 0
    for i in range(1, len(pts)):
        if dist2(a, pts[i]) < dist2(a, pts[best]):
            best = i
    return best


if __name__ == "__main__":
    a, b, c, d = (1, 2), (4, 6), (7, 10), (7, 9)
    print("dist2(A, B) =", dist2(a, b))
    print("distance(A, B) = %.2f" % math.sqrt(dist2(a, b)))
    for name, key in [("A, B", slope_key(a, b)), ("B, A", slope_key(b, a)), ("A, C", slope_key(a, c))]:
        print("slopeKey(%s) = %d/%d" % (name, key[0], key[1]))
    print("cross(A, B, C) =", cross(a, b, c))
    print("cross(A, B, D) =", cross(a, b, d))
    print("collinear(A, B, C) =", str(collinear(a, b, c)).lower())
    print("collinear(A, B, D) =", str(collinear(a, b, d)).lower())
    pts = [(4, 6), (7, 10), (-2, 5)]
    p = pts[closest_index(a, pts)]
    print("closest to A = (%d, %d)" % (p[0], p[1]))

```

**csharp**

```csharp
using System;
using System.Globalization;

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

class Program
{
    static long Dist2(Point a, Point b)
    {
        long dx = b.X - a.X;
        long dy = b.Y - a.Y;
        return dx * dx + dy * dy;
    }

    static long GcdOf(long a, long b)
    {
        while (b != 0)
        {
            long t = a % b;
            a = b;
            b = t;
        }
        return a;
    }

    static (long dy, long dx) SlopeKey(Point a, Point b)
    {
        long dy = b.Y - a.Y;
        long dx = b.X - a.X;
        long g = GcdOf(Math.Abs(dy), Math.Abs(dx));
        dy /= g;
        dx /= g;
        if (dx < 0 || (dx == 0 && dy < 0))
        {
            dy = -dy;
            dx = -dx;
        }
        return (dy, dx);
    }

    static long Cross(Point a, Point b, Point c)
    {
        return (b.X - a.X) * (c.Y - a.Y) - (b.Y - a.Y) * (c.X - a.X);
    }

    static bool Collinear(Point a, Point b, Point c)
    {
        return Cross(a, b, c) == 0;
    }

    static int ClosestIndex(Point a, Point[] pts)
    {
        int best = 0;
        for (int i = 1; i < pts.Length; i++)
        {
            if (Dist2(a, pts[i]) < Dist2(a, pts[best]))
            {
                best = i;
            }
        }
        return best;
    }

    static void Main()
    {
        Point a = new Point(1, 2), b = new Point(4, 6), c = new Point(7, 10), d = new Point(7, 9);
        Console.WriteLine("dist2(A, B) = " + Dist2(a, b));
        Console.WriteLine("distance(A, B) = " + Math.Sqrt(Dist2(a, b)).ToString("F2", CultureInfo.InvariantCulture));
        var k1 = SlopeKey(a, b);
        var k2 = SlopeKey(b, a);
        var k3 = SlopeKey(a, c);
        Console.WriteLine("slopeKey(A, B) = " + k1.dy + "/" + k1.dx);
        Console.WriteLine("slopeKey(B, A) = " + k2.dy + "/" + k2.dx);
        Console.WriteLine("slopeKey(A, C) = " + k3.dy + "/" + k3.dx);
        Console.WriteLine("cross(A, B, C) = " + Cross(a, b, c));
        Console.WriteLine("cross(A, B, D) = " + Cross(a, b, d));
        Console.WriteLine("collinear(A, B, C) = " + (Collinear(a, b, c) ? "true" : "false"));
        Console.WriteLine("collinear(A, B, D) = " + (Collinear(a, b, d) ? "true" : "false"));
        Point[] pts = { new Point(4, 6), new Point(7, 10), new Point(-2, 5) };
        Point p = pts[ClosestIndex(a, pts)];
        Console.WriteLine("closest to A = (" + p.X + ", " + p.Y + ")");
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
)

type Point struct {
	x, y int64
}

func dist2(a, b Point) int64 {
	dx := b.x - a.x
	dy := b.y - a.y
	return dx*dx + dy*dy
}

func abs64(v int64) int64 {
	if v < 0 {
		return -v
	}
	return v
}

func gcdOf(a, b int64) int64 {
	for b != 0 {
		a, b = b, a%b
	}
	return a
}

func slopeKey(a, b Point) (int64, int64) {
	dy := b.y - a.y
	dx := b.x - a.x
	g := gcdOf(abs64(dy), abs64(dx))
	dy /= g
	dx /= g
	if dx < 0 || (dx == 0 && dy < 0) {
		dy = -dy
		dx = -dx
	}
	return dy, dx
}

func cross(a, b, c Point) int64 {
	return (b.x-a.x)*(c.y-a.y) - (b.y-a.y)*(c.x-a.x)
}

func collinear(a, b, c Point) bool {
	return cross(a, b, c) == 0
}

func closestIndex(a Point, pts []Point) int {
	best := 0
	for i := 1; i < len(pts); i++ {
		if dist2(a, pts[i]) < dist2(a, pts[best]) {
			best = i
		}
	}
	return best
}

func main() {
	a, b, c, d := Point{1, 2}, Point{4, 6}, Point{7, 10}, Point{7, 9}
	fmt.Println("dist2(A, B) =", dist2(a, b))
	fmt.Printf("distance(A, B) = %.2f\n", math.Sqrt(float64(dist2(a, b))))
	dy, dx := slopeKey(a, b)
	fmt.Printf("slopeKey(A, B) = %d/%d\n", dy, dx)
	dy, dx = slopeKey(b, a)
	fmt.Printf("slopeKey(B, A) = %d/%d\n", dy, dx)
	dy, dx = slopeKey(a, c)
	fmt.Printf("slopeKey(A, C) = %d/%d\n", dy, dx)
	fmt.Println("cross(A, B, C) =", cross(a, b, c))
	fmt.Println("cross(A, B, D) =", cross(a, b, d))
	fmt.Println("collinear(A, B, C) =", collinear(a, b, c))
	fmt.Println("collinear(A, B, D) =", collinear(a, b, d))
	pts := []Point{{4, 6}, {7, 10}, {-2, 5}}
	p := pts[closestIndex(a, pts)]
	fmt.Printf("closest to A = (%d, %d)\n", p.x, p.y)
}

```

- `dist2` subtracts the coordinates and returns `dx * dx + dy * dy`. There is no square root anywhere.
- `gcdOf` is Euclid's algorithm. It keeps replacing the pair (a, b) with (b, a % b) until b is 0. gcd(4, 0) is 4, so a vertical pair (4, 0) becomes (1, 0).
- `slopeKey` divides dy and dx by their gcd. Then it flips both signs when dx is negative or when dx is 0 and dy is negative. It assumes the two points are different, because two equal points have no direction.
- `cross` is the formula from section 6. `collinear` only checks whether it is 0.
- `closestIndex` starts with `best = 0` and moves to any point with a smaller `dist2`. On a tie it keeps the earlier point because it uses < and not ≤.
- `main` prints `dist2` 25 and distance 5.00 for A and B. The slope keys for A to B, B to A and A to C are all 4/3. The cross product is 0 for C and −3 for D. The closest point to A is (−2, 5), as in the dry run.

## 9. Time and Space Complexity

Each function works on two or three points and does a fixed amount of arithmetic. Only the gcd and the loop over n points take more than O(1) time.

| Operation | Time | Space | Why |
|---|---|---|---|
| dist2 | O(1) | O(1) | 2 subtractions, 2 multiplications, 1 addition |
| Real distance with √ | O(1) | O(1) | One extra square root, result is rounded |
| slopeKey | O(log V) | O(1) | Euclid's gcd, V = larger of \|dx\| and \|dy\| |
| cross and collinear | O(1) | O(1) | 2 multiplications and a few subtractions |
| closestIndex on n points | O(n) | O(1) | One dist2 per point |

Euclid's algorithm is fast. Every two steps the larger number at least halves, so it needs O(log V) steps. For V up to 10⁹ that is fewer than 50 steps.

Space is O(1) because each function keeps only a few numbers. A problem like Max Points on a Line adds a hash map of slope keys, which needs O(n) extra space.

## 10. Common Mistakes

These are the bugs beginners hit most often with distance and slope.

- **Taking the square root to compare.** It is slower and it rounds the result. Fix: compare `dist2` values and take one root only if the answer needs the real distance.
- **Dividing to get the slope.** A vertical line has dx = 0, so the code crashes or gets infinity. Fix: cross multiply, or use the reduced pair from `slopeKey`.
- **Comparing decimal slopes with ==.** Two different slopes can round to the same double. Fix: compare whole number products with the cross product.
- **Integer overflow.** With coordinates between −10⁹ and 10⁹ one product can reach 4 × 10¹⁸, far beyond a 32 bit `int`. Fix: use 64 bit integers for dx, dy and every product.
- **Slope keys that are not normalised.** 4/3, 8/6 and −4/−3 end up as three different keys in a map. Fix: divide by the gcd and fix the sign before using the pair as a key.
- **Forgetting duplicate points.** Two equal points give dx = 0 and dy = 0, and the gcd is 0. Fix: count duplicates separately before building slope keys.

## 11. When To Use It

Look for these signals in the problem statement.

- The input is a list of points with x and y coordinates.
- It asks for the **closest** or **farthest** points, or for points within a radius.
- It asks whether points lie on **one straight line** or how many points share a line.
- It asks which side of a line a point is on, or whether a path turns left or right.
- The coordinates are whole numbers and the answer must be exact.

![Decision chart. If the problem has points with x and y and compares distances, use squared distance. If it asks about the same line or direction, use the cross product or a slope key](images/maths-geometry-distance-slope/12-when-to-use-ced51b59.png)

*Comparing distances points to squared distance. Lines and directions point to the cross product.*

### Classic Problems

- K Closest Points to Origin, LeetCode 973 (squared distance)
- Check If It Is a Straight Line, LeetCode 1232 (cross product)
- Valid Boomerang, LeetCode 1037 (cross product is not 0)
- Max Points on a Line, LeetCode 149 (slope keys in a hash map)
- Valid Square, LeetCode 593 (squared distances of all pairs)

## 12. Key Takeaways

- Distance is √(dx² + dy²) from the Pythagorean theorem. Slope is dy / dx, the rise over the run.
- To compare distances, compare squared distances. Squaring keeps the order and stays exact.
- Never divide to compare slopes. Cross multiply, or store the slope as a reduced pair (dy, dx) with a fixed sign.
- cross(A, B, C) = 0 means the three points are collinear. Its sign tells whether C is left or right of A → B.
- Use 64 bit integers, because squares and cross products of large coordinates overflow 32 bits.
- Every operation is O(1) except the gcd in the slope key, which is O(log V).

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Largest Triangle Area](https://leetcode.com/problems/largest-triangle-area/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/largest-triangle-area.md) |
| 2 | [K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/k-closest-points-to-origin.md) |
| 3 | [Minimum Time Visiting All Points](https://leetcode.com/problems/minimum-time-visiting-all-points/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/minimum-time-visiting-all-points.md) |
