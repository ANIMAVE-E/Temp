# Area of a Polygon (Shoelace)

*Maths / Geometry › Area of a Polygon (Shoelace)*

> Compute the area of any simple polygon from its vertices with the shoelace formula

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-area-of-polygon

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-area-of-polygon-c722073b65ca9c26c4c2.mp4)

[![Video lesson](images/maths-geometry-area-of-polygon/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-area-of-polygon-c722073b65ca9c26c4c2.mp4)

## Introduction

The **shoelace formula** finds the area of a polygon straight from the coordinates of its corners. A **polygon** is a flat closed shape made of straight edges, like a triangle, a rectangle or the outline of a plot of land.

Think of a surveyor in a village. She walks around a field and notes the position of every corner. Back in the office she needs the area. She does not cut the field into neat pieces on paper. She puts the corner list into one formula and reads off the answer.

Geometry questions in contests and interviews often give a shape as a list of points. The shoelace formula handles any number of corners in one pass and **O(n)** time. Its sign also tells you whether the corners go clockwise or counter-clockwise.

By the end of this doc you will be able to find the area and the direction of any simple polygon by hand and in code.

![Five corners of a house shape listed in order from (0, 0) to (0, 3). They give a shoelace sum of 32 and an area of 16](images/maths-geometry-area-of-polygon/01-overview-82b80d16.png)

*List the corners in order and the formula turns them into the area 16.*

## 1. The Problem It Solves

Here is the shape we will use through the whole doc. A house shape has five corners listed in order: `P0 = (0, 0)`, `P1 = (4, 0)`, `P2 = (4, 3)`, `P3 = (2, 5)` and `P4 = (0, 3)`. Find its area.

A corner of a polygon is called a **vertex** (plural **vertices**). The straight line between two neighbouring vertices is an **edge**.

### The Naive Way

By hand you would cut the shape into pieces you already know. The bottom part is a rectangle 4 wide and 3 tall. The top part is a roof triangle with base 4 and height 2.

![The house is split into a rectangle of area 12 and a roof triangle of area 4 for a total of 16](images/maths-geometry-area-of-polygon/02-naive-split-cc298aa9.png)

*Splitting by hand works here because the house has easy pieces.*

| Piece | Formula | Area |
|---|---|---|
| Rectangle | 4 × 3 | 12 |
| Roof triangle | 4 × 2 ÷ 2 | 4 |
| Total | 12 + 4 | **16** |

### Why the Naive Way Breaks

This only worked because we spotted the pieces with our eyes. A program cannot see the shape. With 1,000 corners at odd angles there is no easy rectangle to find.

Another idea is to lay a grid over the shape and count the unit squares inside. The work then grows with the size of the shape, not with the number of corners. It also gives only an estimate when an edge cuts a square in half.

We want one rule that works on the corner list directly. It should handle any shape and run in O(n) time.

## 2. The Core Idea

Pick one fixed point, the **origin** O = (0, 0). Join O to both ends of every edge. Each edge now forms a thin triangle with O.

Take an edge from A = (x1, y1) to B = (x2, y2). The triangle made by O, A and B has area |x1 × y2 − x2 × y1| ÷ 2. The value x1 × y2 − x2 × y1 is the **cross product** of A and B. We call it the **term** of that edge.

In our house the origin is also the corner P0. So the triangles from O cut the house into three pieces with no overlap.

![From the origin P0 the house splits into triangle O P1 P2 with term 12 and area 6. Triangle O P2 P3 has term 14 and area 7. Triangle O P3 P4 has term 6 and area 3](images/maths-geometry-area-of-polygon/03-core-fan-9238452e.png)

*The three triangles from O add up to 6 + 7 + 3 = 16, the area of the house.*

Each term is twice the area of its triangle. So we add all the terms and halve the total: (0 + 12 + 14 + 6 + 0) ÷ 2 = 16. The edges P0 → P1 and P4 → P0 give 0. One end of each is O itself, so their triangles are flat.

### When O Is Outside the Shape

Now take a square with corners (1, 1), (3, 1), (3, 3) and (1, 3). The origin sits outside it. Its four triangles from O cover more than the square.

This is where the sign of the term helps. The term is **positive** when the walk from A to B turns counter-clockwise around O. It is **negative** when it turns clockwise.

![Square edges in order. Bottom gives −2. Right gives +6. Top gives +6. Left gives −2. The sum is 8 and the area is 4](images/maths-geometry-area-of-polygon/04-cancel-25fec113.png)

*The two negative terms cut away the extra region between O and the square.*

The right and top edges give +6 each. Their triangles cover the square plus an extra region near O. The bottom and left edges face O and give −2 each. They remove exactly that extra region.

The total is 6 + 6 − 2 − 2 = 8. So the area is 8 ÷ 2 = 4. That is correct for a 2 × 2 square.

> 💡 **Area = |sum of (xᵢ × yᵢ₊₁ − xᵢ₊₁ × yᵢ)| ÷ 2**, where the last vertex pairs with the first. Parts outside the shape are added and then taken away. Only the inside is left.

Why does this always work? Every point outside the polygon is covered by as many positive triangles as negative ones. So it adds up to zero. Every point inside is covered one more time positively than negatively. So it is counted exactly once.

## 3. How It Works

Number the vertices P0, P1 up to P(n − 1) in order around the boundary. For every i we use the edge from Pi to the next vertex.

The next vertex of Pi is P((i + 1) mod n). Here **mod** means the remainder after dividing by n. It makes the last vertex pair with the first one and closes the shape. This is called the **wrap around**.

- List the vertices in order around the boundary. They must go all clockwise or all counter-clockwise.
- For each i compute the term `x[i] × y[i + 1] − x[i + 1] × y[i]`. The index i + 1 wraps to 0 after the last vertex.
- Add all n terms. This total is the **signed sum**. It equals twice the signed area.
- Take the absolute value of the signed sum and divide it by 2. That is the area.

### Why It Is Called Shoelace

Write the x and y values in two columns. Copy the first vertex again at the bottom. Then multiply across each pair of neighbouring rows in both diagonal directions.

| Row | x | y | Down right x[i] × y[i + 1] | Down left x[i + 1] × y[i] |
|---|---|---|---|---|
| P0 | 0 | 0 | 0 × 0 = 0 | 4 × 0 = 0 |
| P1 | 4 | 0 | 4 × 3 = 12 | 4 × 0 = 0 |
| P2 | 4 | 3 | 4 × 5 = 20 | 2 × 3 = 6 |
| P3 | 2 | 5 | 2 × 3 = 6 | 0 × 5 = 0 |
| P4 | 0 | 3 | 0 × 0 = 0 | 0 × 3 = 0 |
| P0 again | 0 | 0 | none | none |

The down right products add to 0 + 12 + 20 + 6 + 0 = 38. The down left products add to 0 + 0 + 6 + 0 + 0 = 6. The signed sum is 38 − 6 = 32 and the area is 16.

If you draw a line for every product you multiply, the lines cross back and forth like the laces of a shoe. That is where the name comes from.

> **Note:** Keep the sum as an integer. With integer coordinates every term is an integer, so the signed sum is exact. Divide by 2 only at the very end. The area is then always a whole number or a whole number plus 0.5.

## 4. Step by Step Example

Let us run the formula on the house. We keep one variable. `sum` is the running total of the terms and it starts at 0. For each step `a` is the current vertex and `b` is the next one.

### Edge P0 to P1

a = (0, 0) and b = (4, 0). The term is 0 × 0 − 4 × 0 = 0. `sum` stays 0. An edge that touches the origin always gives 0.

### Edge P1 to P2

a = (4, 0) and b = (4, 3). The term is 4 × 3 − 4 × 0 = 12. `sum` becomes 0 + 12 = 12.

![P0 is done. The current pair is P1 (4, 0) and P2 (4, 3). The term is 12 and sum becomes 12](images/maths-geometry-area-of-polygon/05-dry-i1-6812f3b9.png)

*Edge P1 to P2 adds 12.*

### Edge P2 to P3

a = (4, 3) and b = (2, 5). The term is 4 × 5 − 2 × 3 = 20 − 6 = 14. `sum` becomes 12 + 14 = 26.

![P0 and P1 are done. The current pair is P2 (4, 3) and P3 (2, 5). The term is 14 and sum becomes 26](images/maths-geometry-area-of-polygon/06-dry-i2-c6daf4cf.png)

*Edge P2 to P3 adds 14.*

### Edge P3 to P4

a = (2, 5) and b = (0, 3). The term is 2 × 3 − 0 × 5 = 6. `sum` becomes 26 + 6 = 32.

![P0 to P2 are done. The current pair is P3 (2, 5) and P4 (0, 3). The term is 6 and sum becomes 32](images/maths-geometry-area-of-polygon/07-dry-i3-ff5e66c8.png)

*Edge P3 to P4 adds 6.*

### The Wrap Around Edge

The last vertex is P4. Its next index is (4 + 1) mod 5 = 0, so b is P0 again. a = (0, 3) and b = (0, 0). The term is 0 × 0 − 0 × 3 = 0 and `sum` stays 32.

![The current vertex is P4 (0, 3) and the next index wraps to P0 (0, 0). The term is 0, sum stays 32 and the area is 16](images/maths-geometry-area-of-polygon/08-dry-wrap-3942700c.png)

*The last edge closes the shape back at P0. The area is 32 ÷ 2 = 16.*

| Step i | a = Pi | b = next | Term | sum |
|---|---|---|---|---|
| 0 | (0, 0) | (4, 0) | 0 × 0 − 4 × 0 = 0 | 0 |
| 1 | (4, 0) | (4, 3) | 4 × 3 − 4 × 0 = 12 | 12 |
| 2 | (4, 3) | (2, 5) | 4 × 5 − 2 × 3 = 14 | 26 |
| 3 | (2, 5) | (0, 3) | 2 × 3 − 0 × 5 = 6 | 32 |
| 4 | (0, 3) | (0, 0) | 0 × 0 − 0 × 3 = 0 | 32 |

The signed sum is 32. It is positive, so the vertices go counter-clockwise. The area is |32| ÷ 2 = **16**. That matches the rectangle plus roof from section 1.

## 5. Signed Area and Orientation

If you skip the absolute value, the sum keeps its sign. Half of it is called the **signed area**. Its sign gives the **orientation**. That is the direction in which you walk around the shape.

List the house the other way round: (0, 0), (0, 3), (2, 5), (4, 3), (4, 0). Each edge is now walked backwards, so its term flips sign. The new terms add up to 0 − 6 − 14 − 12 + 0 = −32. The area is still |−32| ÷ 2 = 16.

![If the signed sum is above 0 the order is counter-clockwise. If it is below 0 the order is clockwise. If it is 0 the points lie on one line](images/maths-geometry-area-of-polygon/09-orientation-6d45ff45.png)

*The sign of the sum gives the orientation for free.*

- Signed sum above 0 means the vertices go counter-clockwise.
- Signed sum below 0 means the vertices go clockwise.
- Signed sum equal to 0 means the shape has no area. For example all the points lie on one line.

### Three Points on One Line

With three points the formula gives the area of a triangle. If that area is 0 the three points are **collinear**. That means they lie on one straight line.

Take (1, 1), (2, 2) and (3, 3). The terms are 1 × 2 − 2 × 1 = 0, 2 × 3 − 3 × 2 = 0 and 3 × 1 − 1 × 3 = 0. The sum is 0, so the points are on one line.

> **Note:** These signs assume the usual maths axes where y grows upwards. On a computer screen y often grows downwards. There the signs swap and a positive sum means clockwise.

## 6. Concave and Crossing Shapes

A polygon is **simple** when its edges meet only at shared corners and never cross each other. The shoelace formula works for every simple polygon.

A **convex** polygon has no dents, like the house. A **concave** polygon has at least one corner that points inward. The formula needs no special case for it.

### A Concave Example

Take (0, 0), (4, 0), (4, 4), (2, 2) and (0, 4). It is a 4 × 4 square with a triangle cut out of the top. The corner P3 = (2, 2) dents inward.

![Concave shape with five corners where P3 (2, 2) dents inward. Its terms 0, 16, 0, 8, 0 add to 24 and the area is 12](images/maths-geometry-area-of-polygon/10-concave-747c4407.png)

*Each box shows the term of the edge that starts at that corner.*

The terms add up to 0 + 16 + 0 + 8 + 0 = 24. So the area is 24 ÷ 2 = 12. Check it by hand. The square is 4 × 4 = 16. The cut out triangle has base 4 and height 2, so its area is 4. And 16 − 4 = 12.

### When Edges Cross

If two edges cross, the shape is not simple and the formula breaks. Take (0, 0), (2, 2), (2, 0) and (0, 2). The edge P0 → P1 crosses the edge P2 → P3 at (1, 1). The shape looks like a bow tie made of two triangles of area 1 each.

![Bow tie with corners (0, 0), (2, 2), (2, 0) and (0, 2). Its terms add to 0 but the real area is 2](images/maths-geometry-area-of-polygon/11-bowtie-da2c2e54.png)

*The two halves are walked in opposite directions, so they cancel.*

The terms add up to 0 − 4 + 4 + 0 = 0. One half of the bow tie is walked clockwise and the other half counter-clockwise. Their signed areas cancel and the formula reports 0 instead of 2.

> 💡 The formula needs two things: vertices in boundary order and edges that never cross. Convex or concave does not matter.

## 7. Code Implementation

`twiceSignedArea` walks the vertices once and returns the signed sum as an integer. `polygonArea` takes its absolute value and halves it. The `main` function runs the house in both orders, the concave shape and a small triangle.

C# uses PascalCase names. Python uses snake_case names and calls the running total `total`, because `sum` is a built-in function there.

**cpp**

```cpp
#include <cstdio>
#include <cstdlib>
#include <iostream>
#include <vector>
using namespace std;

struct Point {
    long long x, y;
};

long long twiceSignedArea(const vector<Point>& p) {
    int n = p.size();
    long long sum = 0;
    for (int i = 0; i < n; i++) {
        Point a = p[i];
        Point b = p[(i + 1) % n];
        sum += a.x * b.y - b.x * a.y;
    }
    return sum;
}

double polygonArea(const vector<Point>& p) {
    return llabs(twiceSignedArea(p)) / 2.0;
}

int main() {
    vector<Point> house = {{0, 0}, {4, 0}, {4, 3}, {2, 5}, {0, 3}};
    vector<Point> clockwise = {{0, 0}, {0, 3}, {2, 5}, {4, 3}, {4, 0}};
    vector<Point> concave = {{0, 0}, {4, 0}, {4, 4}, {2, 2}, {0, 4}};
    vector<Point> triangle = {{0, 0}, {3, 0}, {0, 1}};
    cout << "house sum = " << twiceSignedArea(house) << "\n";
    printf("house area = %.1f\n", polygonArea(house));
    cout << "clockwise sum = " << twiceSignedArea(clockwise) << "\n";
    printf("clockwise area = %.1f\n", polygonArea(clockwise));
    printf("concave area = %.1f\n", polygonArea(concave));
    printf("triangle area = %.1f\n", polygonArea(triangle));
    return 0;
}
```

**java**

```java
public class Main {
    static long twiceSignedArea(long[][] p) {
        int n = p.length;
        long sum = 0;
        for (int i = 0; i < n; i++) {
            long[] a = p[i];
            long[] b = p[(i + 1) % n];
            sum += a[0] * b[1] - b[0] * a[1];
        }
        return sum;
    }

    static double polygonArea(long[][] p) {
        return Math.abs(twiceSignedArea(p)) / 2.0;
    }

    public static void main(String[] args) {
        long[][] house = {{0, 0}, {4, 0}, {4, 3}, {2, 5}, {0, 3}};
        long[][] clockwise = {{0, 0}, {0, 3}, {2, 5}, {4, 3}, {4, 0}};
        long[][] concave = {{0, 0}, {4, 0}, {4, 4}, {2, 2}, {0, 4}};
        long[][] triangle = {{0, 0}, {3, 0}, {0, 1}};
        System.out.println("house sum = " + twiceSignedArea(house));
        System.out.printf("house area = %.1f%n", polygonArea(house));
        System.out.println("clockwise sum = " + twiceSignedArea(clockwise));
        System.out.printf("clockwise area = %.1f%n", polygonArea(clockwise));
        System.out.printf("concave area = %.1f%n", polygonArea(concave));
        System.out.printf("triangle area = %.1f%n", polygonArea(triangle));
    }
}
```

**python**

```python
def twice_signed_area(p):
    n = len(p)
    total = 0
    for i in range(n):
        ax, ay = p[i]
        bx, by = p[(i + 1) % n]
        total += ax * by - bx * ay
    return total


def polygon_area(p):
    return abs(twice_signed_area(p)) / 2.0


if __name__ == "__main__":
    house = [(0, 0), (4, 0), (4, 3), (2, 5), (0, 3)]
    clockwise = [(0, 0), (0, 3), (2, 5), (4, 3), (4, 0)]
    concave = [(0, 0), (4, 0), (4, 4), (2, 2), (0, 4)]
    triangle = [(0, 0), (3, 0), (0, 1)]
    print("house sum =", twice_signed_area(house))
    print(f"house area = {polygon_area(house):.1f}")
    print("clockwise sum =", twice_signed_area(clockwise))
    print(f"clockwise area = {polygon_area(clockwise):.1f}")
    print(f"concave area = {polygon_area(concave):.1f}")
    print(f"triangle area = {polygon_area(triangle):.1f}")
```

**csharp**

```csharp
using System;
using System.Globalization;

public class Program
{
    static long TwiceSignedArea(long[][] p)
    {
        int n = p.Length;
        long sum = 0;
        for (int i = 0; i < n; i++)
        {
            long[] a = p[i];
            long[] b = p[(i + 1) % n];
            sum += a[0] * b[1] - b[0] * a[1];
        }
        return sum;
    }

    static double PolygonArea(long[][] p)
    {
        return Math.Abs(TwiceSignedArea(p)) / 2.0;
    }

    static string F1(double v)
    {
        return v.ToString("F1", CultureInfo.InvariantCulture);
    }

    static void Main()
    {
        long[][] house = { new long[] { 0, 0 }, new long[] { 4, 0 }, new long[] { 4, 3 }, new long[] { 2, 5 }, new long[] { 0, 3 } };
        long[][] clockwise = { new long[] { 0, 0 }, new long[] { 0, 3 }, new long[] { 2, 5 }, new long[] { 4, 3 }, new long[] { 4, 0 } };
        long[][] concave = { new long[] { 0, 0 }, new long[] { 4, 0 }, new long[] { 4, 4 }, new long[] { 2, 2 }, new long[] { 0, 4 } };
        long[][] triangle = { new long[] { 0, 0 }, new long[] { 3, 0 }, new long[] { 0, 1 } };
        Console.WriteLine("house sum = " + TwiceSignedArea(house));
        Console.WriteLine("house area = " + F1(PolygonArea(house)));
        Console.WriteLine("clockwise sum = " + TwiceSignedArea(clockwise));
        Console.WriteLine("clockwise area = " + F1(PolygonArea(clockwise)));
        Console.WriteLine("concave area = " + F1(PolygonArea(concave)));
        Console.WriteLine("triangle area = " + F1(PolygonArea(triangle)));
    }
}
```

**go**

```go
package main

import "fmt"

type Point struct {
	x, y int64
}

func twiceSignedArea(p []Point) int64 {
	n := len(p)
	var sum int64
	for i := 0; i < n; i++ {
		a := p[i]
		b := p[(i+1)%n]
		sum += a.x*b.y - b.x*a.y
	}
	return sum
}

func polygonArea(p []Point) float64 {
	s := twiceSignedArea(p)
	if s < 0 {
		s = -s
	}
	return float64(s) / 2.0
}

func main() {
	house := []Point{{0, 0}, {4, 0}, {4, 3}, {2, 5}, {0, 3}}
	clockwise := []Point{{0, 0}, {0, 3}, {2, 5}, {4, 3}, {4, 0}}
	concave := []Point{{0, 0}, {4, 0}, {4, 4}, {2, 2}, {0, 4}}
	triangle := []Point{{0, 0}, {3, 0}, {0, 1}}
	fmt.Println("house sum =", twiceSignedArea(house))
	fmt.Printf("house area = %.1f\n", polygonArea(house))
	fmt.Println("clockwise sum =", twiceSignedArea(clockwise))
	fmt.Printf("clockwise area = %.1f\n", polygonArea(clockwise))
	fmt.Printf("concave area = %.1f\n", polygonArea(concave))
	fmt.Printf("triangle area = %.1f\n", polygonArea(triangle))
}
```

- `(i + 1) % n` is the index of the next vertex. For the last vertex it gives 0. That is the wrap around that closes the shape.
- Each step adds `a.x * b.y - b.x * a.y`, the term of the edge from a to b.
- The sum and the coordinates are 64 bit integers (`long long`, `long`, `int64`). With coordinates up to 10⁹ a product reaches 10¹⁸. That overflows a 32 bit int but fits in 64 bits.
- The division by 2 happens once at the end as `/ 2.0`. Before that every value is an exact integer.
- For the house the program prints the sum 32 and the area 16.0. The clockwise house prints −32 and 16.0. The concave shape prints 12.0 and the triangle (0, 0), (3, 0), (0, 1) prints 1.5.

## 8. Time and Space Complexity

The loop visits each of the n vertices once. It does a fixed amount of work for each one.

| Approach | Time | Space | Why |
|---|---|---|---|
| Shoelace formula | O(n) | O(1) | One term per edge and one running sum |
| Cut into triangles first | O(n²) | O(n) | Simple ear clipping finds and removes one triangle at a time |
| Count grid squares | O(W × H × n) | O(1) | Tests every unit square of a W by H box against all n edges |

The shoelace loop has no inner loop. Each of the n edges costs two multiplications, one subtraction and one addition. So the total is O(n).

Space is O(1) beyond the input. We only keep `sum` and the loop index.

Grid counting depends on the size of the shape, not on n. A square field 10,000 units wide needs 10⁸ unit squares even though it has only 4 corners.

## 9. Common Mistakes

These are the bugs beginners hit most often with the shoelace formula.

- **Forgetting the wrap around.** Stopping the loop before the last vertex drops the edge from P(n − 1) back to P0. Fix: use `(i + 1) % n` for the next index and loop over all n vertices.
- **Vertices out of order.** Points given in random order trace a crossing shape and give a wrong area. Fix: make sure they follow the boundary. For a convex shape you can sort them by angle around a point inside it.
- **Overflow in the products.** In C++ an `int` times an `int` overflows before it is stored in a `long long`. Fix: keep the coordinates as 64 bit values or cast before you multiply.
- **Dividing too early.** Halving each term or keeping the sum as a floating point number adds rounding errors. Fix: keep the integer sum and divide by 2 once at the end.
- **Forgetting the absolute value.** Clockwise input gives a negative sum. Fix: use the absolute value for the area and keep the sign only when you need the orientation.
- **Using it on a crossing shape.** The bow tie gives 0 instead of 2. Fix: split a self crossing shape at its crossing points into simple pieces first.

## 10. When To Use It

Look for these signals in the problem statement.

- The shape is given as a list of corner coordinates in order.
- It asks for the **area** of a polygon, a plot or a region.
- It asks whether points are listed **clockwise or counter-clockwise**.
- It asks whether three points are **collinear** or how big a triangle is.
- It asks how many grid points lie inside a polygon. **Pick's theorem** answers that with the shoelace area.

![Decision. If the shape is given by corner coordinates in order with no crossing edges use the shoelace formula. Otherwise fix the order or split the shape first](images/maths-geometry-area-of-polygon/12-when-to-use-df4f5e3f.png)

*First check for a corner list, then check the order and crossings.*

### Classic Problems

- Polygon Area, CSES 2191 (the formula exactly as above)
- Largest Triangle Area, LeetCode 812 (the formula with three points)
- Valid Boomerang, LeetCode 1037 (zero area means collinear)
- Polygon Lattice Points, CSES 2193 (shoelace area with Pick's theorem)
- Convex Polygon, LeetCode 469 (the sign of each cross product gives the turn direction)

## 11. Key Takeaways

- The shoelace formula gives a polygon's area from its corners: |sum of xᵢ × yᵢ₊₁ − xᵢ₊₁ × yᵢ| ÷ 2.
- Each term is twice the signed area of the triangle made by the origin and one edge. Parts outside the shape cancel out.
- The vertices must follow the boundary in order. The last vertex pairs with the first.
- A positive sum means counter-clockwise and a negative sum means clockwise. Zero means no area.
- It works for convex and concave simple polygons but not for shapes whose edges cross.
- Keep the sum as a 64 bit integer and divide by 2 only at the end. It runs in O(n) time and O(1) space.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Minimum Area Rectangle](https://leetcode.com/problems/minimum-area-rectangle/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/minimum-area-rectangle.md) |
| 2 | [Minimum Area Rectangle II](https://leetcode.com/problems/minimum-area-rectangle-ii/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/minimum-area-rectangle-ii.md) |
