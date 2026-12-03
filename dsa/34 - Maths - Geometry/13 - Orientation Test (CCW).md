# Orientation Test (CCW)

*Maths / Geometry › Orientation Test (CCW)*

> The single primitive that tells you which way three points turn

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-orientation-test

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-orientation-test-fc0fe23f7cf40b2b73d2.mp4)

[![Video lesson](images/maths-geometry-orientation-test/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-orientation-test-fc0fe23f7cf40b2b73d2.mp4)

## Introduction

The **orientation test** tells you which way you turn when you walk through three points in order. You go from A to B and then on to C. At B you either turn left, turn right or keep going straight.

Think of riding a scooter from your house to the main road and then on to the market. At the main road you take a left, take a right or ride straight on. The orientation test answers that same question for any three points on graph paper.

It is the most used building block in computational geometry. Segment intersection, convex hull, polygon area and point in polygon checks all call it inside. Interviewers like it because one line of integer maths replaces messy slope and angle code.

By the end of this doc you will be able to find the turn direction of any three points by hand and in code, with no division and no rounding error.

![Path from A at (1, 1) to B at (4, 2) and then to C. C at (2, 4) is a left turn, C at (5, 0) is a right turn and C at (7, 3) is straight on](images/maths-geometry-orientation-test/01-overview-5779bb65.png)

*The same walk from A to B gives three different turns for three choices of C.*

## 1. The Problem It Solves

Here is the example we will use through the whole doc. We walk from `A = (1, 1)` to `B = (4, 2)`. Then we head to a third point C and want to know which way we turn at B.

We will try three choices for C: `(2, 4)`, `(5, 0)` and `(7, 3)`.

A left turn is called **counter-clockwise** (CCW). A right turn is called **clockwise** (CW). If you go straight, the three points lie on one line and are called **collinear**.

### The Naive Way

The first idea most people have is to compare slopes. The **slope** of a line is how much it rises for each step to the right: (y2 − y1) / (x2 − x1).

The slope of AB is (2 − 1) / (4 − 1) = 1/3. For C = (2, 4) the slope of AC is (4 − 1) / (2 − 1) = 3. AC is steeper than AB, so C is above the line and we turn left.

### Why the Naive Way Breaks

![Comparing slopes runs into three problems: division by zero on a vertical line, rounding error with 1/3 and an answer that flips when walking towards smaller x](images/maths-geometry-orientation-test/02-naive-slopes-153e7738.png)

*The slope method needs a division and special cases.*

- **Division by zero.** A vertical line has x2 − x1 = 0. Its slope does not exist, so you need a special case.
- **Rounding error.** 1/3 is 0.333... in floating point. Two slopes that should be equal can differ in the last digit. Then a straight line looks like a tiny turn.
- **The rule flips.** If B is to the left of A, a steeper AC no longer means a left turn. The rule depends on the direction of travel, which adds even more cases.

Each case is easy to get wrong in an interview. We want one formula that works for every input and uses whole numbers only.

## 2. The Core Idea

Forget slopes. Draw two arrows that both start at A. One goes to B and the other goes to C. Such an arrow is called a **vector**. It is just the change in x and the change in y.

For C = (2, 4) we get AB = (4 − 1, 2 − 1) = (3, 1) and AC = (2 − 1, 4 − 1) = (1, 3).

Now compute one number from them, called the **cross product**. Multiply the x of AB by the y of AC. Then subtract the y of AB times the x of AC. Here that is 3 × 3 − 1 × 1 = 8.

![AB is (3, 1) and AC is (1, 3). Their cross product is 3 × 3 − 1 × 1 = 8. Since 8 is greater than 0 it is a left turn](images/maths-geometry-orientation-test/03-core-idea-692bf0ee.png)

*One cross product and one sign check give the turn.*

> 💡 **cross = (B − A) × (C − A).** Positive means a left turn, negative means a right turn and zero means a straight line. Only the sign matters.

Why does the sign give the turn? The cross product equals |AB| × |AC| × sin θ. Here |AB| is the length of AB and θ is the angle you rotate AB counter-clockwise to reach AC.

Lengths are never negative. So the sign of the cross product is the sign of sin θ. And sin θ is positive exactly when C sits to the left of the line from A through B.

There is no division anywhere. With whole number coordinates the answer is always exact.

## 3. How It Works

The test takes three points in order: A, B and C. The order matters. A is where you start, B is where you turn and C is where you go next.

### Build Two Vectors From A

Subtract A from the other two points. AB = (bx − ax, by − ay) and AC = (cx − ax, cy − ay).

We name the parts of AB `dx1` and `dy1`. The parts of AC are `dx2` and `dy2`.

![A at (1, 1) with an arrow AB of (3, 1) to B at (4, 2) and an arrow AC of (1, 3) to C at (2, 4)](images/maths-geometry-orientation-test/04-vectors-b6dabef8.png)

*Both vectors start at A, so they can be compared directly.*

### Compute the Cross Product

cross = dx1 × dy2 − dy1 × dx2. In code this is `(bx - ax) * (cy - ay) - (by - ay) * (cx - ax)`. That is two multiplications and one subtraction.

For C = (2, 4) this gives 3 × 3 − 1 × 1 = 8.

### Read the Sign

The function does not return the cross value itself. It returns only its sign, as one of three numbers.

| Sign of cross | Turn at B | Name | Returns |
|---|---|---|---|
| greater than 0 | left | counter-clockwise (CCW) | 1 |
| less than 0 | right | clockwise (CW) | −1 |
| equal to 0 | none, straight on | collinear | 0 |

![Decision chart: if cross is greater than 0 return 1 for a left turn. Otherwise if cross is less than 0 return −1 for a right turn. Otherwise return 0 for collinear](images/maths-geometry-orientation-test/05-sign-map-50ab890a.png)

*Two checks turn the cross value into 1, −1 or 0.*

### Why the Sign Is the Turn

Let θ be the angle you rotate AB counter-clockwise until it points along AC. The cross product equals |AB| × |AC| × sin θ.

![cross equals |AB| × |AC| × sin θ. For θ between 0° and 180° sin θ is positive and C is on the left. For θ between 180° and 360° sin θ is negative and C is on the right. For 0° or 180° C is on the line](images/maths-geometry-orientation-test/06-why-sine-b50bbd83.png)

*The sign of sin θ decides the sign of the cross product.*

If θ is between 0° and 180°, sin θ is positive and C is on the left. If θ is between 180° and 360°, sin θ is negative and C is on the right. At 0° or 180° both vectors lie on one line.

Check it on our example. |AB| = |AC| = √10. The angle from AB to AC is about 53.13° and its sine is 0.8. So √10 × √10 × 0.8 = 10 × 0.8 = 8, which matches the cross product.

> **Note:** These signs assume the usual maths axes where y grows upwards. On a computer screen y grows downwards, so every picture is mirrored. A positive value then looks clockwise on the screen. The formula stays the same and only the names swap.

## 4. Step by Step Example

Keep `A = (1, 1)` and `B = (4, 2)`. So AB = (3, 1) in all three cases. That means `dx1 = 3` and `dy1 = 1` every time. Only C changes.

### A Left Turn

AC = (2 − 1, 4 − 1) = (1, 3). cross = 3 × 3 − 1 × 1 = 9 − 1 = 8. The value 8 is positive, so the turn at B is a **left turn** and the function returns 1.

![dx1 = 3 and dy1 = 1 from AB. dx2 = 1 and dy2 = 3 from AC with C at (2, 4). 3 × 3 − 1 × 1 = 8, which is greater than 0, so it is a left turn](images/maths-geometry-orientation-test/07-case-left-6134b998.png)

*C at (2, 4) gives cross 8, a left turn.*

### A Right Turn

AC = (5 − 1, 0 − 1) = (4, −1). cross = 3 × (−1) − 1 × 4 = −3 − 4 = −7. The value is negative, so it is a **right turn** and the function returns −1.

![dx1 = 3 and dy1 = 1 from AB. dx2 = 4 and dy2 = −1 from AC with C at (5, 0). 3 × (−1) − 1 × 4 = −7, which is less than 0, so it is a right turn](images/maths-geometry-orientation-test/08-case-right-89150a29.png)

*C at (5, 0) gives cross −7, a right turn.*

### A Straight Line

AC = (7 − 1, 3 − 1) = (6, 2). cross = 3 × 2 − 1 × 6 = 6 − 6 = 0. The result is zero. So the three points are **collinear** and the function returns 0.

You can see why. AC = (6, 2) is exactly 2 × AB. So C lies on the same line as A and B, twice as far from A as B is.

![dx1 = 3 and dy1 = 1 from AB. dx2 = 6 and dy2 = 2 from AC with C at (7, 3). 3 × 2 − 1 × 6 = 0, so the points are collinear](images/maths-geometry-orientation-test/09-case-straight-737a7166.png)

*C at (7, 3) gives cross 0. The three points are on one line.*

| C | AC = (dx2, dy2) | dx1 × dy2 − dy1 × dx2 | cross | Returns |
|---|---|---|---|---|
| (2, 4) | (1, 3) | 3 × 3 − 1 × 1 | 8 | 1, left turn (CCW) |
| (5, 0) | (4, −1) | 3 × (−1) − 1 × 4 | −7 | −1, right turn (CW) |
| (7, 3) | (6, 2) | 3 × 2 − 1 × 6 | 0 | 0, collinear |

Each case needed four subtractions for the vectors, two multiplications and one last subtraction. No case needed a division or a special rule.

## 5. Code Implementation

`orientation` takes the points A, B and C in order. It returns 1 for a left turn, −1 for a right turn and 0 for collinear points. `describe` turns that number into words, and `main` runs the three cases from the dry run.

C++, Java, C# and Go take the six coordinates as 64 bit integers. Python takes each point as a tuple `(x, y)`. C# uses the PascalCase names `Orientation` and `Describe`.

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

int orientation(long long ax, long long ay, long long bx, long long by, long long cx, long long cy) {
    long long v = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
    if (v > 0) return 1;
    if (v < 0) return -1;
    return 0;
}

string describe(int o) {
    if (o == 1) return "left turn (CCW)";
    if (o == -1) return "right turn (CW)";
    return "straight (collinear)";
}

int main() {
    long long cs[3][2] = {{2, 4}, {5, 0}, {7, 3}};
    for (auto& c : cs) {
        int o = orientation(1, 1, 4, 2, c[0], c[1]);
        cout << "C = (" << c[0] << ", " << c[1] << "): " << o << " " << describe(o) << endl;
    }
    return 0;
}

```

**java**

```java
public class Main {
    static int orientation(long ax, long ay, long bx, long by, long cx, long cy) {
        long v = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
        if (v > 0) return 1;
        if (v < 0) return -1;
        return 0;
    }

    static String describe(int o) {
        if (o == 1) return "left turn (CCW)";
        if (o == -1) return "right turn (CW)";
        return "straight (collinear)";
    }

    public static void main(String[] args) {
        long[][] cs = {{2, 4}, {5, 0}, {7, 3}};
        for (long[] c : cs) {
            int o = orientation(1, 1, 4, 2, c[0], c[1]);
            System.out.println("C = (" + c[0] + ", " + c[1] + "): " + o + " " + describe(o));
        }
    }
}

```

**python**

```python
def orientation(a, b, c):
    v = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
    if v > 0:
        return 1
    if v < 0:
        return -1
    return 0


def describe(o):
    if o == 1:
        return "left turn (CCW)"
    if o == -1:
        return "right turn (CW)"
    return "straight (collinear)"


if __name__ == "__main__":
    a = (1, 1)
    b = (4, 2)
    for c in [(2, 4), (5, 0), (7, 3)]:
        o = orientation(a, b, c)
        print(f"C = ({c[0]}, {c[1]}): {o} {describe(o)}")

```

**csharp**

```csharp
using System;

public class Program
{
    static int Orientation(long ax, long ay, long bx, long by, long cx, long cy)
    {
        long v = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax);
        if (v > 0) return 1;
        if (v < 0) return -1;
        return 0;
    }

    static string Describe(int o)
    {
        if (o == 1) return "left turn (CCW)";
        if (o == -1) return "right turn (CW)";
        return "straight (collinear)";
    }

    static void Main()
    {
        long[,] cs = { { 2, 4 }, { 5, 0 }, { 7, 3 } };
        for (int i = 0; i < 3; i++)
        {
            int o = Orientation(1, 1, 4, 2, cs[i, 0], cs[i, 1]);
            Console.WriteLine("C = (" + cs[i, 0] + ", " + cs[i, 1] + "): " + o + " " + Describe(o));
        }
    }
}

```

**go**

```go
package main

import "fmt"

func orientation(ax, ay, bx, by, cx, cy int64) int {
	v := (bx-ax)*(cy-ay) - (by-ay)*(cx-ax)
	if v > 0 {
		return 1
	}
	if v < 0 {
		return -1
	}
	return 0
}

func describe(o int) string {
	if o == 1 {
		return "left turn (CCW)"
	}
	if o == -1 {
		return "right turn (CW)"
	}
	return "straight (collinear)"
}

func main() {
	cs := [][2]int64{{2, 4}, {5, 0}, {7, 3}}
	for _, c := range cs {
		o := orientation(1, 1, 4, 2, c[0], c[1])
		fmt.Printf("C = (%d, %d): %d %s\n", c[0], c[1], o, describe(o))
	}
}

```

- `v = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)` is the cross product of AB and AC. It is exactly dx1 × dy2 − dy1 × dx2 from the dry run.
- The two `if` checks turn v into its sign. We return 1, −1 or 0 instead of v because callers only care about the direction.
- No floating point is used anywhere. So the answer is exact and a straight line always gives exactly 0.
- Coordinates between −10⁹ and 10⁹ give differences up to 2 × 10⁹. Each product is then at most 4 × 10¹⁸ and v at most 8 × 10¹⁸. That still fits in a signed 64 bit integer, whose limit is about 9.2 × 10¹⁸.
- `main` keeps A = (1, 1) and B = (4, 2). It prints 1 for C = (2, 4) and −1 for C = (5, 0). It prints 0 for C = (7, 3). These match the dry run.

## 6. Where Orientation Shows Up

Almost every geometry algorithm calls the orientation test somewhere inside. Below we write o(P, Q, R) for `orientation(P, Q, R)`.

### Do Two Segments Cross

Take segment AB from (1, 1) to (4, 2) and segment CD from (2, 4) to (5, 0). They cross when C and D lie on opposite sides of AB and A and B lie on opposite sides of CD.

From the dry run o(A, B, C) = 1 and o(A, B, D) = −1. The signs differ, so C and D are on opposite sides of AB. For the other pair o(C, D, A) = −1 and o(C, D, B) = 1. Those signs differ too.

![Segment AB from (1, 1) to (4, 2) and segment CD from (2, 4) to (5, 0). o(A, B, C) = 1 and o(A, B, D) = −1. o(C, D, A) = −1 and o(C, D, B) = 1. Both pairs differ, so the segments cross near (3.6, 1.87)](images/maths-geometry-orientation-test/10-segments-cross-b8548ea0.png)

*Four orientation calls show that the two segments cross.*

Both pairs differ, so the segments cross. They meet near (3.6, 1.87). This is the general case. If any orientation is 0, an end point lies on the line through the other segment. Then you also check that it lies inside that segment's x and y range.

### Convex Hull

A **convex hull** is the smallest convex shape that wraps all the points, like a rubber band around nails. Andrew's monotone chain walks the points in sorted order. It removes the last kept point while the last three points do not make a left turn.

### Triangle and Polygon Area

The cross value is more than a sign. Its absolute value is twice the area of triangle ABC. For C = (2, 4) the cross is 8, so the triangle has area 8 / 2 = 4. The shoelace formula for polygon area adds up such cross products.

### Point Inside a Convex Polygon

List the corners of a convex polygon in counter-clockwise order. A point is strictly inside when every edge gives an orientation of 1. It is on the border when some edges give 0 and none give −1.

## 7. Time and Space Complexity

The test does a fixed amount of work. It does not depend on how big the coordinates are, as long as they fit in 64 bits.

| Approach | Time | Space | Why |
|---|---|---|---|
| Slope comparison | O(1) | O(1) | Constant work but needs division and special cases |
| Orientation test | O(1) | O(1) | 4 subtractions, 2 multiplications and 1 more subtraction |
| Segment intersection | O(1) | O(1) | Four orientation calls |
| Convex hull (monotone chain) | O(n log n) | O(n) | Sorting costs the most. Each point is pushed and popped at most once |

The slope method is also O(1) on paper. The gain is not speed. The gain is an exact answer with no special cases.

Space is O(1) because we keep only a few integers. These are the four differences and the result.

## 8. Common Mistakes

These are the bugs beginners hit most often with the orientation test.

- **Mixing up the point order.** o(A, B, C) and o(A, C, B) have opposite signs unless the points are collinear. Fix: pass the start point first, then the turning point, then the next point.
- **Swapping the two products.** Writing dy1 × dx2 − dx1 × dy2 flips every answer. Fix: test on A = (0, 0), B = (1, 0) and C = (0, 1). That is a left turn, so it must return 1.
- **Using floating point for integer inputs.** Doubles can turn an exact 0 into a tiny value like 1e-15. Then collinear points look like a turn. Fix: keep integer types. For real number inputs treat |v| < 1e-9 as 0.
- **Integer overflow.** With coordinates up to 10⁹ the products reach about 4 × 10¹⁸ and a 32 bit int overflows. Fix: use `long long` in C++, `long` in Java and C# and `int64` in Go.
- **Forgetting the collinear case.** Code that only checks `v > 0` treats a straight line as a right turn. Fix: handle 0 on its own. It matters when segments only touch or points lie on a hull edge.
- **Mixing screen and maths axes.** On a screen y grows downwards. A left turn on paper then looks like a right turn on screen. Fix: decide the axis direction first and name the results to match.

## 9. When To Use It

Look for these signals in the problem statement.

- The input is a set of points given as (x, y) coordinates.
- It asks whether a point is to the **left** or **right** of a line, or whether three points are **collinear**.
- It asks whether two segments **intersect** or whether a polygon is **convex**.
- It asks for a **convex hull**, a polygon **area** or a point in polygon check.

![Decision: if the input has points with x and y and you need left, right or on the line, use the orientation test. Otherwise use distance, dot product or another formula](images/maths-geometry-orientation-test/11-when-to-use-d9837996.png)

*First check for points, then check whether a side or turn is asked.*

### Classic Problems

- Valid Boomerang, LeetCode 1037 (three points that are not collinear)
- Erect the Fence, LeetCode 587 (convex hull built with orientation)
- Convex Polygon, LeetCode 469 (every turn must have the same sign)
- Max Points on a Line, LeetCode 149 (collinear checks)
- Segment intersection check (four orientation calls)

## 10. Key Takeaways

- The orientation test tells whether the path A → B → C turns left, turns right or goes straight.
- Compute cross = (bx − ax) × (cy − ay) − (by − ay) × (cx − ax). Positive means left (CCW), negative means right (CW) and zero means collinear.
- It works because cross = |AB| × |AC| × sin θ and lengths are never negative. So only sin θ decides the sign.
- It uses no division. With integer coordinates the answer is exact and needs no special cases.
- Use 64 bit integers and keep the point order fixed. Swapping B and C flips the sign.
- Half of |cross| is the area of triangle ABC. Segment intersection, convex hull and polygon checks are all built on this one test.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Check If It Is a Straight Line](https://leetcode.com/problems/check-if-it-is-a-straight-line/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/check-if-it-is-a-straight-line.md) |
| 2 | [Valid Boomerang](https://leetcode.com/problems/valid-boomerang/) | Easy | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Maths%20Geometry/valid-boomerang.md) |
