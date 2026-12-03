# Points & Vectors

*Maths / Geometry › Points & Vectors*

> Represent points and vectors, and use the dot and cross products that power geometry

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-points-vectors

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-points-vectors-4766c221d6e189026970.mp4)

[![Video lesson](images/maths-geometry-points-vectors/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-points-vectors-4766c221d6e189026970.mp4)

## Introduction

A **point** is a place on a flat grid, written as (x, y). A **vector** is an arrow that says how far to move along x and how far to move along y.

Think of giving directions in a city laid out in blocks. "The tea stall is at the corner of 4th Street and 2nd Avenue" is a point. "Walk 3 blocks east and 1 block north" is a vector. The same directions work from any corner you start at.

Almost every geometry question in interviews and contests is built on two small formulas. They are the **dot product** and the **cross product**. They answer questions like "is this a left turn?" and "is this a right angle?" with whole numbers only.

By the end of this doc you will be able to turn any two points into a vector and answer such questions without a single division.

![Points A at (1, 1) and B at (4, 2) give the vector AB = B − A = (3, 1). From it come the dot product and the cross product](images/maths-geometry-points-vectors/01-overview-ed532771.png)

*Two points give a vector. Two vectors give a dot product and a cross product.*

## 1. The Problem It Solves

Here is the question we will use through the whole doc. The points are A = (1, 1), B = (4, 2) and C = (2, 4). Picture a road that starts at A and goes towards B.

**Is C on the left side of this road, on the right side or on the road itself?** This one test sits inside convex hulls, polygon checks and segment crossing problems.

### The Naive Way

The school method finds the line through A and B. Its **slope** is the rise divided by the run: (2 − 1) ÷ (4 − 1) = 1/3.

So the line is y = 1 + (x − 1) ÷ 3. At x = 2 the line is at y ≈ 1.33. C has y = 4. That is above the line, so C looks to be on the left.

### Why the Naive Way Is Awkward

- A vertical road has a run of 0. The slope needs a division by zero and the code crashes or gives infinity.
- 1/3 is not exact in floating point. A point very close to the line can land on the wrong side.
- Above is not always left. If the road goes from B back to A, a point above the line is on its right. You need extra cases for the direction.
- Each special case adds another if statement. The code gets long and easy to break.

![The slope method for the left or right question runs into division by zero, rounding errors and wrong answers for roads going left](images/maths-geometry-points-vectors/02-naive-slope-e18eb8bc.png)

*The slope method needs division and special cases.*

## 2. The Core Idea

Stop thinking about lines and slopes. Subtract the points instead. B − A = (3, 1) is the arrow along the road. C − A = (1, 3) is the arrow from the start of the road to C.

Now one formula on these two arrows gives the answer. The cross product is 3 × 3 − 1 × 1 = 8. It is positive, so C is on the left. There is no division and no decimal. A vertical road needs no special case either.

![Two points A and B are subtracted to get the vector B − A. Multiplying and adding gives the dot and cross products as whole numbers](images/maths-geometry-points-vectors/03-core-idea-2cb76772.png)

*Subtract to get vectors, then multiply and add.*

> 💡 **Subtract points to get vectors.** Then the dot product asks "same direction?" and the cross product asks "left or right?"

Why does this work? A vector only remembers the move and not the place. Subtracting A from both B and C slides the whole picture so that the road starts at (0, 0). Sliding a picture does not change which side C is on.

After the slide both products use only multiplication, addition and subtraction. With whole number inputs the result is an exact whole number. Its sign carries the answer.

## 3. Points and Vectors

A **point** is a fixed place written as (x, y). Here x is how far it is to the right of the origin and y is how far it is up. The **origin** is the point (0, 0).

A **vector** is a move. It is also written as (x, y). Here x means "move x to the right" and y means "move y up". A vector has a **direction** and a **length** but no fixed place.

### From Two Points to a Vector

The vector from A to B is **B − A**. Subtract each coordinate on its own: (4 − 1, 2 − 1) = (3, 1). We call it AB.

![The move 3 right and 1 up takes A at (1, 1) to B at (4, 2) and also takes O at (0, 0) to P at (3, 1). Both are the vector (3, 1)](images/maths-geometry-points-vectors/04-point-vs-vector-fc631cdc.png)

*The move (3, 1) is the same vector whether it starts at A or at O.*

The order matters. A − B = (−3, −1) is the opposite arrow from B back to A. Always write the end point first and the start point second.

### Length of a Vector

The **length** of v = (x, y) comes from Pythagoras: √(x² + y²). For AB that is √(3² + 1²) = √10 ≈ 3.16. It is written |v|.

In code we often keep the **squared length** x² + y² instead. For AB it is 10, a whole number. Comparing squared lengths gives the same order as comparing lengths, so we can skip the square root.

### Scaling a Vector

Multiplying a vector by a number k multiplies both parts. So 2 × (3, 1) = (6, 2). The arrow keeps its direction and gets twice as long. A negative k flips it to point the other way.

## 4. Adding and Subtracting Vectors

Vectors add and subtract part by part. Let u = AB = (3, 1) and v = AC = (1, 3).

| Operation | Rule | With u and v | Result |
|---|---|---|---|
| u + v | (u.x + v.x, u.y + v.y) | (3 + 1, 1 + 3) | (4, 4) |
| u − v | (u.x − v.x, u.y − v.y) | (3 − 1, 1 − 3) | (2, −2) |
| 2 × u | (2 × u.x, 2 × u.y) | (2 × 3, 2 × 1) | (6, 2) |

### Adding Tip to Tail

Adding means doing one move after the other. Start at (1, 1) and move by u to reach (4, 2). Then move by v to reach (5, 5).

The single move from the start to the end is u + v = (4, 4). This way of placing the second arrow at the tip of the first is called **tip to tail**.

![From (1, 1) the move u = (3, 1) reaches (4, 2) and then v = (1, 3) reaches (5, 5). The direct move is u + v = (4, 4)](images/maths-geometry-points-vectors/05-add-tip-to-tail-7d1225ad.png)

*Two moves one after the other equal one move by u + v.*

### Subtracting Gives the Arrow Between Tips

Draw u and v from the same start A. The tip of u is B and the tip of v is C. The arrow from the tip of v to the tip of u is u − v = (2, −2).

![From A at (1, 1) the vector u reaches B at (4, 2) and v reaches C at (2, 4). The arrow from C to B is u − v = (2, −2)](images/maths-geometry-points-vectors/06-subtract-962b64bc.png)

*u − v is the arrow from the tip of v to the tip of u.*

Check it with the points: B − C = (4 − 2, 2 − 4) = (2, −2). It is the same rule as before. Point minus point gives a vector, and point plus vector gives a point.

## 5. The Dot Product

The **dot product** of a and b multiplies matching parts and adds them. In symbols dot(a, b) = a.x × b.x + a.y × b.y. The result is one number and not a vector.

For a = (3, 1) and b = (1, 3) it is 3 × 1 + 1 × 3 = 6.

### Why the Sign Tells the Angle

The same number also equals |a| × |b| × cos θ. Here θ is the angle between the two arrows. Lengths are never negative, so the sign of the dot product is the sign of cos θ.

- **Positive:** θ is less than 90°. The arrows point roughly the same way.
- **Zero:** θ is exactly 90°. The arrows are **perpendicular**, which means they meet at a right angle.
- **Negative:** θ is more than 90°. The arrows point roughly opposite ways.

![With a = (3, 1) the dot product is 6 for b = (1, 3), 0 for b = (−1, 3) and −10 for b = (−3, −1)](images/maths-geometry-points-vectors/07-dot-signs-c1078f6e.png)

*Positive means under 90°, zero means a right angle and negative means over 90°.*

### Angle and Projection

To get the angle itself, divide by both lengths: cos θ = dot ÷ (|a| × |b|). Here cos θ = 6 ÷ (√10 × √10) = 6 ÷ 10 = 0.6. So θ ≈ 53.13°.

The **projection** of b on a is the length of the shadow b throws on the line of a. It is dot(a, b) ÷ |a| = 6 ÷ √10 ≈ 1.90.

> **Note:** dot(a, a) = a.x² + a.y², which is the squared length of a. That is why the code computes the squared length as `dot(a, a)`.

## 6. The Cross Product in 2D

The **cross product** in 2D is cross(a, b) = a.x × b.y − a.y × b.x. It is also a single number. Each x is paired with the other vector's y.

For a = (3, 1) and b = (1, 3) it is 3 × 3 − 1 × 1 = 9 − 1 = 8.

### Why the Sign Tells Left or Right

This number equals |a| × |b| × sin θ. Here θ is the turn from a to b measured **counter clockwise**. Counter clockwise is the opposite way to a clock's hands.

If b is to the left of a, the turn is between 0° and 180° and sin θ is positive. If b is to the right, the turn is negative and so is sin θ. If b lies on the same line, sin θ is 0.

- **Positive:** b is to the left of a. Going from a to b is a counter clockwise turn.
- **Zero:** a and b lie on the same line. Such points are called **collinear**.
- **Negative:** b is to the right of a. Going from a to b is a clockwise turn.

![With a = (3, 1) the cross product is 8 for b = (1, 3), 0 for b = (6, 2) and −6 for b = (3, −1)](images/maths-geometry-points-vectors/08-cross-signs-a7f81d66.png)

*Positive means left, zero means the same line and negative means right.*

### Cross Product as Area

Put a and b at the same start. Complete the four sided shape whose opposite sides are parallel. This shape is a **parallelogram** and its area is exactly |cross(a, b)|.

A triangle with sides a and b is half of that parallelogram. So triangle ABC has area |cross(AB, AC)| ÷ 2 = 8 ÷ 2 = 4.

> 💡 **cross(a, b) > 0 means b is to the left of a. Less than 0 means right and 0 means the same line.** Its absolute value is twice the triangle area.

Swapping the order flips the sign. cross(b, a) = 1 × 1 − 3 × 3 = −8. Seen from b, the vector a is to the right.

## 7. Step by Step Example

Let us answer the full question by hand. The road goes from A = (1, 1) to B = (4, 2). We test three points: C = (2, 4), D = (3, 0) and E = (7, 3).

### Build the Vectors

AB = B − A = (4 − 1, 2 − 1) = (3, 1). AC = C − A = (2 − 1, 4 − 1) = (1, 3).

### Dot Product of AB and AC

Multiply the x parts: 3 × 1 = 3. Multiply the y parts: 1 × 3 = 3. Add them to get 6. It is positive, so the angle at A is less than 90°.

![The x parts give 3 × 1 = 3 and the y parts give 1 × 3 = 3. Their sum is the dot product 6](images/maths-geometry-points-vectors/09-dot-calc-6882f8c3.png)

*dot(AB, AC) = 3 + 3 = 6.*

### Cross Product of AB and AC

Multiply AB.x by AC.y: 3 × 3 = 9. Multiply AB.y by AC.x: 1 × 1 = 1. Subtract to get 8.

It is positive, so C is on the left of the road. Triangle ABC has area 8 ÷ 2 = 4.

![AB.x × AC.y = 9 minus AB.y × AC.x = 1 gives the cross product 8 and a triangle area of 4](images/maths-geometry-points-vectors/10-cross-calc-2ff51cc0.png)

*cross(AB, AC) = 9 − 1 = 8 and the triangle area is 4.*

### Test More Points

Use the same road for D and E. Subtract A from each point first. Then take the cross product of AB with that vector.

| Point | Vector from A | cross(AB, vector) | Side |
|---|---|---|---|
| C (2, 4) | (1, 3) | 3 × 3 − 1 × 1 = 8 | left |
| D (3, 0) | (2, −1) | 3 × (−1) − 1 × 2 = −5 | right |
| E (7, 3) | (6, 2) | 3 × 2 − 1 × 6 = 0 | on the line |

![For the road A to B with AB = (3, 1) the point C gives cross 8 and is left. E gives 0 and is on the line. D gives −5 and is right](images/maths-geometry-points-vectors/11-orientation-87a01d5b.png)

*One cross product per point tells its side of the road.*

E gives 0 because AE = (6, 2) is exactly 2 × AB. It points the same way, so E sits on the road.

### Check the Answers

The slope method agrees. At x = 3 the line is at y = 1 + 2 ÷ 3 ≈ 1.67 and D has y = 0. D is below the line and the road goes to the right, so D is on the right. At x = 7 the line is at y = 3, which is exactly E.

Here is every value from the dry run in one place. The code below prints the same values.

| Step | Work | Result |
|---|---|---|
| 1 | AB = B − A | (3, 1) |
| 2 | AC = C − A | (1, 3) |
| 3 | AB + AC and AB − AC | (4, 4) and (2, −2) |
| 4 | dot(AB, AC) = 3 + 3 | 6 |
| 5 | cross(AB, AC) = 9 − 1 | 8 |
| 6 | squared length of AB = 9 + 1 | 10 |
| 7 | triangle area = 8 ÷ 2 | 4 |
| 8 | angle = atan2(8, 6) | 53.13° |
| 9 | sides of C, D and E | left, right, on the line |

## 8. Code Implementation

The code stores a point or a vector as a `Point` with two whole number parts. `add` and `sub` work part by part. `dot`, `cross` and `norm2` each return one number.

`orientation(a, b, p)` returns the cross product that tells which side of the road from a to b the point p is on. `main` runs the dry run and prints every value from it.

C# uses PascalCase names. Python keeps a point as a plain tuple (x, y) and names the angle function `angle_degrees`.

**cpp**

```cpp
#include <iostream>
#include <cmath>
#include <iomanip>
#include <string>
using namespace std;

struct Point {
    long long x, y;
};

Point add(Point a, Point b) { return {a.x + b.x, a.y + b.y}; }
Point sub(Point a, Point b) { return {a.x - b.x, a.y - b.y}; }
long long dot(Point a, Point b) { return a.x * b.x + a.y * b.y; }
long long cross(Point a, Point b) { return a.x * b.y - a.y * b.x; }
long long norm2(Point a) { return dot(a, a); }

long long orientation(Point a, Point b, Point p) {
    return cross(sub(b, a), sub(p, a));
}

string side(long long o) {
    if (o > 0) return "left";
    if (o < 0) return "right";
    return "on the line";
}

double angleDegrees(Point a, Point b) {
    return atan2((double)cross(a, b), (double)dot(a, b)) * 180.0 / acos(-1.0);
}

string show(Point p) {
    return "(" + to_string(p.x) + ", " + to_string(p.y) + ")";
}

int main() {
    Point A = {1, 1}, B = {4, 2}, C = {2, 4}, D = {3, 0}, E = {7, 3};
    Point ab = sub(B, A);
    Point ac = sub(C, A);
    cout << "AB = " << show(ab) << endl;
    cout << "AC = " << show(ac) << endl;
    cout << "AB + AC = " << show(add(ab, ac)) << endl;
    cout << "AB - AC = " << show(sub(ab, ac)) << endl;
    cout << "dot = " << dot(ab, ac) << endl;
    cout << "cross = " << cross(ab, ac) << endl;
    cout << "squared length of AB = " << norm2(ab) << endl;
    cout << "triangle area = " << fixed << setprecision(1) << abs(cross(ab, ac)) / 2.0 << endl;
    cout << "angle = " << fixed << setprecision(2) << angleDegrees(ab, ac) << endl;
    cout << "C is " << side(orientation(A, B, C)) << endl;
    cout << "D is " << side(orientation(A, B, D)) << endl;
    cout << "E is " << side(orientation(A, B, E)) << endl;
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

    static Point add(Point a, Point b) { return new Point(a.x + b.x, a.y + b.y); }
    static Point sub(Point a, Point b) { return new Point(a.x - b.x, a.y - b.y); }
    static long dot(Point a, Point b) { return a.x * b.x + a.y * b.y; }
    static long cross(Point a, Point b) { return a.x * b.y - a.y * b.x; }
    static long norm2(Point a) { return dot(a, a); }

    static long orientation(Point a, Point b, Point p) {
        return cross(sub(b, a), sub(p, a));
    }

    static String side(long o) {
        if (o > 0) return "left";
        if (o < 0) return "right";
        return "on the line";
    }

    static double angleDegrees(Point a, Point b) {
        return Math.toDegrees(Math.atan2(cross(a, b), dot(a, b)));
    }

    static String show(Point p) {
        return "(" + p.x + ", " + p.y + ")";
    }

    public static void main(String[] args) {
        Point A = new Point(1, 1), B = new Point(4, 2), C = new Point(2, 4);
        Point D = new Point(3, 0), E = new Point(7, 3);
        Point ab = sub(B, A);
        Point ac = sub(C, A);
        System.out.println("AB = " + show(ab));
        System.out.println("AC = " + show(ac));
        System.out.println("AB + AC = " + show(add(ab, ac)));
        System.out.println("AB - AC = " + show(sub(ab, ac)));
        System.out.println("dot = " + dot(ab, ac));
        System.out.println("cross = " + cross(ab, ac));
        System.out.println("squared length of AB = " + norm2(ab));
        System.out.println("triangle area = " + Math.abs(cross(ab, ac)) / 2.0);
        System.out.println("angle = " + String.format("%.2f", angleDegrees(ab, ac)));
        System.out.println("C is " + side(orientation(A, B, C)));
        System.out.println("D is " + side(orientation(A, B, D)));
        System.out.println("E is " + side(orientation(A, B, E)));
    }
}

```

**python**

```python
import math


def add(a, b):
    return (a[0] + b[0], a[1] + b[1])


def sub(a, b):
    return (a[0] - b[0], a[1] - b[1])


def dot(a, b):
    return a[0] * b[0] + a[1] * b[1]


def cross(a, b):
    return a[0] * b[1] - a[1] * b[0]


def norm2(a):
    return dot(a, a)


def orientation(a, b, p):
    return cross(sub(b, a), sub(p, a))


def side(o):
    if o > 0:
        return "left"
    if o < 0:
        return "right"
    return "on the line"


def angle_degrees(a, b):
    return math.degrees(math.atan2(cross(a, b), dot(a, b)))


def show(p):
    return f"({p[0]}, {p[1]})"


if __name__ == "__main__":
    A, B, C, D, E = (1, 1), (4, 2), (2, 4), (3, 0), (7, 3)
    ab = sub(B, A)
    ac = sub(C, A)
    print("AB =", show(ab))
    print("AC =", show(ac))
    print("AB + AC =", show(add(ab, ac)))
    print("AB - AC =", show(sub(ab, ac)))
    print("dot =", dot(ab, ac))
    print("cross =", cross(ab, ac))
    print("squared length of AB =", norm2(ab))
    print("triangle area =", abs(cross(ab, ac)) / 2)
    print(f"angle = {angle_degrees(ab, ac):.2f}")
    print("C is", side(orientation(A, B, C)))
    print("D is", side(orientation(A, B, D)))
    print("E is", side(orientation(A, B, E)))

```

**csharp**

```csharp
using System;
using System.Globalization;

public struct Point
{
    public long X;
    public long Y;

    public Point(long x, long y)
    {
        X = x;
        Y = y;
    }
}

public class Program
{
    static Point Add(Point a, Point b) { return new Point(a.X + b.X, a.Y + b.Y); }
    static Point Sub(Point a, Point b) { return new Point(a.X - b.X, a.Y - b.Y); }
    static long Dot(Point a, Point b) { return a.X * b.X + a.Y * b.Y; }
    static long Cross(Point a, Point b) { return a.X * b.Y - a.Y * b.X; }
    static long Norm2(Point a) { return Dot(a, a); }

    static long Orientation(Point a, Point b, Point p)
    {
        return Cross(Sub(b, a), Sub(p, a));
    }

    static string Side(long o)
    {
        if (o > 0) return "left";
        if (o < 0) return "right";
        return "on the line";
    }

    static double AngleDegrees(Point a, Point b)
    {
        return Math.Atan2(Cross(a, b), Dot(a, b)) * 180.0 / Math.PI;
    }

    static string Show(Point p)
    {
        return "(" + p.X + ", " + p.Y + ")";
    }

    static void Main()
    {
        Point A = new Point(1, 1), B = new Point(4, 2), C = new Point(2, 4);
        Point D = new Point(3, 0), E = new Point(7, 3);
        Point ab = Sub(B, A);
        Point ac = Sub(C, A);
        Console.WriteLine("AB = " + Show(ab));
        Console.WriteLine("AC = " + Show(ac));
        Console.WriteLine("AB + AC = " + Show(Add(ab, ac)));
        Console.WriteLine("AB - AC = " + Show(Sub(ab, ac)));
        Console.WriteLine("dot = " + Dot(ab, ac));
        Console.WriteLine("cross = " + Cross(ab, ac));
        Console.WriteLine("squared length of AB = " + Norm2(ab));
        double area = Math.Abs(Cross(ab, ac)) / 2.0;
        Console.WriteLine("triangle area = " + area.ToString("F1", CultureInfo.InvariantCulture));
        Console.WriteLine("angle = " + AngleDegrees(ab, ac).ToString("F2", CultureInfo.InvariantCulture));
        Console.WriteLine("C is " + Side(Orientation(A, B, C)));
        Console.WriteLine("D is " + Side(Orientation(A, B, D)));
        Console.WriteLine("E is " + Side(Orientation(A, B, E)));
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

func add(a, b Point) Point   { return Point{a.x + b.x, a.y + b.y} }
func sub(a, b Point) Point   { return Point{a.x - b.x, a.y - b.y} }
func dot(a, b Point) int64   { return a.x*b.x + a.y*b.y }
func cross(a, b Point) int64 { return a.x*b.y - a.y*b.x }
func norm2(a Point) int64    { return dot(a, a) }

func orientation(a, b, p Point) int64 {
	return cross(sub(b, a), sub(p, a))
}

func side(o int64) string {
	if o > 0 {
		return "left"
	}
	if o < 0 {
		return "right"
	}
	return "on the line"
}

func angleDegrees(a, b Point) float64 {
	return math.Atan2(float64(cross(a, b)), float64(dot(a, b))) * 180 / math.Pi
}

func show(p Point) string {
	return fmt.Sprintf("(%d, %d)", p.x, p.y)
}

func main() {
	A, B, C, D, E := Point{1, 1}, Point{4, 2}, Point{2, 4}, Point{3, 0}, Point{7, 3}
	ab := sub(B, A)
	ac := sub(C, A)
	fmt.Println("AB =", show(ab))
	fmt.Println("AC =", show(ac))
	fmt.Println("AB + AC =", show(add(ab, ac)))
	fmt.Println("AB - AC =", show(sub(ab, ac)))
	fmt.Println("dot =", dot(ab, ac))
	fmt.Println("cross =", cross(ab, ac))
	fmt.Println("squared length of AB =", norm2(ab))
	area := cross(ab, ac)
	if area < 0 {
		area = -area
	}
	fmt.Printf("triangle area = %.1f\n", float64(area)/2)
	fmt.Printf("angle = %.2f\n", angleDegrees(ab, ac))
	fmt.Println("C is", side(orientation(A, B, C)))
	fmt.Println("D is", side(orientation(A, B, D)))
	fmt.Println("E is", side(orientation(A, B, E)))
}

```

- `sub(b, a)` is b − a. The order matters, so `sub(B, A)` is the arrow from A to B.
- `cross` is `a.x * b.y - a.y * b.x`. It uses only whole numbers, so the result is exact.
- `norm2(a)` is `dot(a, a)`, the squared length. For AB it prints 10.
- `orientation(a, b, p)` slides b and p so that a sits at the origin. Then it takes their cross product. Positive means left, negative means right and 0 means on the line.
- `angleDegrees` uses `atan2(cross, dot)`. Cross is |a| × |b| × sin θ and dot is |a| × |b| × cos θ, so atan2 gives θ directly. It avoids the acos error that rounding can cause.
- Coordinates are 64 bit integers. With coordinates up to 10⁹ a difference is at most 2 × 10⁹. The cross product then stays below 8 × 10¹⁸ and fits.
- Every printed line matches the summary table of the dry run. The area prints as 4.0 because it is a whole number divided by 2.

## 9. Time and Space Complexity

Every operation here touches a fixed number of coordinates. None of them depends on the size of any input.

| Operation | Time | Space | Why |
|---|---|---|---|
| add, sub | O(1) | O(1) | Two additions or subtractions |
| dot | O(1) | O(1) | Two multiplications and one addition |
| cross | O(1) | O(1) | Two multiplications and one subtraction |
| orientation | O(1) | O(1) | Two vector subtractions and one cross |
| Slope test | O(1) | O(1) | Also constant but needs division and special cases |

So vectors do not make one test faster. The gain is an exact answer with no special cases.

Space is O(1) because each call keeps only a few numbers. Algorithms built on these, like a convex hull over n points, call them O(n) or O(n log n) times. That is where a small exact building block pays off.

## 10. Common Mistakes

These are the bugs beginners hit most often with points and vectors.

- **Subtracting in the wrong order.** A − B points from B to A and flips every sign. Fix: write end minus start. The vector from A to B is B − A.
- **Mixing up the cross formula.** Writing a.x × b.x − a.y × b.y is wrong. Fix: pair each x with the other vector's y and use a.x × b.y − a.y × b.x.
- **Using floating point when integers would do.** Doubles can turn an exact 0 into a tiny value like 1e-16. Then a collinear point is called left. Fix: keep integer coordinates. With doubles, treat any value smaller than about 1e-9 in size as 0.
- **Overflow in 32 bit integers.** With coordinates up to 10⁹ the products reach about 10¹⁸. Fix: use `long long`, `long` or `int64`.
- **Taking a square root too early.** Comparing √10 with √13 adds rounding for no gain. Fix: compare squared lengths 10 and 13.
- **Forgetting the sign convention.** Positive cross means left only when y grows upward. On a screen where y grows downward the sides swap. Fix: test one known point by hand first.

## 11. When To Use It

Look for these signals in the problem statement.

- The input is points given as (x, y) coordinates.
- It asks if a turn is left or right, or if points go clockwise.
- It asks if three points lie on one line or if two segments cross.
- It asks for an angle, a right angle check or the distance from a point to a line.
- It asks for the area of a triangle or a polygon.

![Decision chart for points on a plane. A turn, side or area question uses the cross product. An angle or projection question uses the dot product](images/maths-geometry-points-vectors/12-when-to-use-e8494b2a.png)

*Turn, side or area needs cross. Angle or projection needs dot.*

### Classic Problems

- Valid Boomerang, LeetCode 1037 (cross product is not zero)
- Check If It Is a Straight Line, LeetCode 1232 (every cross product is zero)
- Largest Triangle Area, LeetCode 812 (half the absolute cross product)
- Valid Square, LeetCode 593 (squared lengths and dot products)
- Erect the Fence, LeetCode 587 (convex hull built on orientation)

## 12. Key Takeaways

- A point is a place and a vector is a move. The vector from A to B is B − A.
- Vectors add and subtract part by part. Adding puts the moves tip to tail.
- dot(a, b) = a.x × b.x + a.y × b.y. Its sign tells if the angle is under 90°, exactly 90° or over 90°.
- cross(a, b) = a.x × b.y − a.y × b.x. Positive means b is to the left of a, negative means right and 0 means the same line.
- |cross(a, b)| is the parallelogram area. Half of it is the triangle area.
- Every operation is O(1) and exact with integers. Use 64 bit types and avoid square roots and division.
- Orientation tests, polygon area, segment crossing and convex hulls are all built from these two products.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Valid Boomerang](https://leetcode.com/problems/valid-boomerang/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/valid-boomerang.md) |
| 2 | [Check If It Is a Straight Line](https://leetcode.com/problems/check-if-it-is-a-straight-line/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/check-if-it-is-a-straight-line.md) |
| 3 | [Max Points on a Line](https://leetcode.com/problems/max-points-on-a-line/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Coding%20Foundations/max-points-on-a-line.md) |
