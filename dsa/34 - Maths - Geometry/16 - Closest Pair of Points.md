# Closest Pair of Points

*Maths / Geometry › Closest Pair of Points*

> Find the two nearest points among many, faster than checking every pair

Source: https://algorithmxlr8.io/dsa-topic/maths-geometry-closest-pair-of-points

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/maths-geometry-closest-pair-of-points-a9b708a617d04e2a7e6a.mp4)

[![Video lesson](images/maths-geometry-closest-pair-of-points/video-poster.webp)](https://media.algorithmxlr8.io/dsa/maths-geometry-closest-pair-of-points-a9b708a617d04e2a7e6a.mp4)

## Introduction

The **closest pair of points** problem gives you many points on a flat plane. It asks which two of them are nearest to each other.

Think of a city map with many shops marked on it. You want the two shops that stand closest together. You could measure every pair with a ruler, but with thousands of shops that takes forever.

This is a classic textbook and interview example of **divide and conquer**. The simple way checks every pair in O(n²). A clever split brings it down to **O(n log n)**, the same as merge sort.

By the end of this doc you will be able to find the closest pair by hand and code the O(n log n) method.

![Six points (1, 1), (2, 3), (6, 8), (7, 7), (8, 1) and (13, 4) in order of x. The pair (6, 8) and (7, 7) is marked as the closest with distance √2](images/maths-geometry-closest-pair-of-points/01-overview-47d06f49.png)

*Among these six points the closest two are (6, 8) and (7, 7).*

## 1. The Problem It Solves

Here is the example we use through the whole doc. The points are `(2, 3)`, `(13, 4)`, `(6, 8)`, `(1, 1)`, `(8, 1)` and `(7, 7)`. Find the **smallest distance between any two of them**.

The distance between points (x1, y1) and (x2, y2) is √((x1 − x2)² + (y1 − y2)²). This is the normal straight line distance. It is also called the **Euclidean distance**.

### Compare Squared Distances

Square roots are slow and give decimals that can round badly. If one distance is smaller than another, its square is smaller too. So we compare the **squared distance** dx² + dy² and take a square root only once at the end.

For (6, 8) and (7, 7) we get dx = 6 − 7 = −1 and dy = 8 − 7 = 1. The squared distance is 1 + 1 = 2. The real distance is √2 ≈ 1.41.

### The Naive Way

The first idea is to compare every point with every point after it. We keep the smallest squared distance. With 6 points that is 5 + 4 + 3 + 2 + 1 = 15 pairs.

![Each point in input order is compared with the points after it: 5, 4, 3, 2 and 1 comparisons for 15 pairs in total](images/maths-geometry-closest-pair-of-points/02-brute-force-42ff8fb2.png)

*The naive way measures every pair once: 15 pairs for 6 points.*

All 15 pairs give a smallest squared distance of 2, from (6, 8) and (7, 7). So the answer is √2 ≈ 1.41.

### Why the Naive Way Is Slow

For n points there are n × (n − 1) / 2 pairs. That is **O(n²)** work.

For n = 100,000 that is about 5 billion pairs. Most of them are far apart and could never be the answer. We still measure every single one.

## 2. The Core Idea

Draw a vertical line that splits the points into a left half and a right half of equal size. Now the closest pair can only sit in one of three places.

![The closest pair is in the left half or in the right half or has one point on each side of the line. The first two are found by recursion and the third by checking the strip](images/maths-geometry-closest-pair-of-points/03-core-idea-6510af5e.png)

*Two cases are solved by recursion. Only the crossing case needs new work.*

The first two cases are the same problem on half the points. We solve them by calling the same function again. A function that calls itself is called **recursive**.

Let **d** be the smaller of the two answers from the halves. Now think about a pair that crosses the line. If a point is more than d away from the line, it is more than d away from every point on the other side. Such a point can never beat d.

So for the crossing case we only look at points within d of the line. This thin band is called the **strip**. It reaches d to the left and d to the right, so its total width is 2d.

> 💡 **Answer = the smallest of the left answer, the right answer and the best crossing pair inside the strip.** Only points closer than d to the line can form a crossing pair that beats d.

Why is this always correct? Every pair is either on one side or crosses the line. Recursion covers the first kind. The strip covers every crossing pair that could be shorter than d.

## 3. How It Works

Here is one call of the method. Each part is small on its own.

![One call in six steps. Sort by x once and split at the middle point. Solve both halves and merge them in order of y. Check the strip points closer than d to the line and return the best distance](images/maths-geometry-closest-pair-of-points/05-steps-d8c912a5.png)

*The steps of one divide and conquer call.*

### Sort and Split

Sort all points by x once at the start. The middle index is `mid = n / 2`. The dividing line is the vertical line x = `midX`, where `midX` is the x of the point at index `mid`.

Points before `mid` form the left half. The rest form the right half. Both halves are solved by the same function.

### The Base Case

When a part has 3 or fewer points we simply check all of its pairs. Splitting it further would leave a part with one point and no pair at all.

### Merge by y

The strip check needs its points in order of y. Sorting the strip again in every call would cost O(n log n) at every level.

Instead each call hands back its points sorted by y. The parent then merges the two sorted halves just like merge sort. That merge costs only O(n).

Merging changes the order of the range. So we save `midX` before the two recursive calls.

### Build and Scan the Strip

Walk through the merged points in order of y. Keep a point only if (x − `midX`)² < `best`. Here `best` is the smallest squared distance found so far.

Compare each kept point with the strip points before it, going backwards. Stop as soon as dy² ≥ `best`. The earlier points are even lower, so none of them can be closer.

> **Note:** Every check uses squared values. A point enters the strip when (x − midX)² < best and the scan stops when dy² ≥ best. With whole number coordinates all the maths stays in whole numbers.

## 4. Why the Strip Is Small

The strip can still hold many points. The trick is that each strip point needs only a few comparisons.

Take a strip point p. We compare it only with points below p whose y is less than d lower. All such points lie in a box that is d tall and 2d wide. The point p sits on its top edge.

Cut this box into 8 small squares of side d/2. Each square lies on one side of the line. Two points in the same square are at most d/√2 ≈ 0.71 × d apart.

But two points on the same side are at least d apart, because d is the best answer inside each half. So every small square holds at most one point.

![For a strip point p only points less than d below it matter. They fit in a box d tall and 2d wide made of 8 squares of side d/2 with at most one point each, so p has at most 7 other points to check](images/maths-geometry-closest-pair-of-points/09-why-few-833913b4.png)

*A box of 8 small squares can hold at most 8 points.*

So the box holds at most 8 points including p. That means p is compared with **at most 7** other points. The whole strip scan is O(n) for each call.

> 💡 **Each strip point is compared with at most 7 points below it.** This is why the crossing case costs only O(n).

## 5. Step by Step Example

Let us run the method on our 6 points. We write every distance squared and take one square root at the end. `best` is the smallest squared distance found so far.

### Sort by x and Split

Sorted by x the points are (1, 1), (2, 3), (6, 8), (7, 7), (8, 1) and (13, 4). With n = 6 we get `mid = 3`. The point at index 3 is (7, 7), so the dividing line is x = 7.

![Points sorted by x at indices 0 to 5. Indices 0 to 2 hold (1, 1), (2, 3) and (6, 8) in the left half. Indices 3 to 5 hold (7, 7), (8, 1) and (13, 4) in the right half. mid is 3 and the line is x = 7](images/maths-geometry-closest-pair-of-points/04-sort-split-4694fd27.png)

*The left half gets indices 0 to 2 and the right half gets 3 to 5.*

### Solve the Left Half

The left half has 3 points, so it is a base case. We check all 3 pairs. The smallest is (1, 1) and (2, 3) with 1 + 4 = 5.

![Left half pairs: (1, 1) and (2, 3) give 5, (1, 1) and (6, 8) give 74, (2, 3) and (6, 8) give 41. The left best is 5](images/maths-geometry-closest-pair-of-points/06-left-half-b9cbc3e2.png)

*The left half's best squared distance is 5.*

### Solve the Right Half

The right half is also a base case. Its smallest pair is (8, 1) and (13, 4) with 25 + 9 = 34.

![Right half pairs: (7, 7) and (8, 1) give 37, (7, 7) and (13, 4) give 45, (8, 1) and (13, 4) give 34. The right best is 34](images/maths-geometry-closest-pair-of-points/07-right-half-2abda829.png)

*The right half's best squared distance is 34.*

So `best` is the smaller of 5 and 34, which is 5. As a real distance d = √5 ≈ 2.24.

### Build the Strip

Merge both halves by y. The order is (1, 1), (8, 1), (2, 3), (13, 4), (7, 7), (6, 8). Now keep only the points with (x − 7)² < 5.

![Gaps squared from the line x = 7: (1, 1) 36, (2, 3) 25, (6, 8) 1, (7, 7) 0, (8, 1) 1, (13, 4) 36. Only (6, 8), (7, 7) and (8, 1) are inside the strip](images/maths-geometry-closest-pair-of-points/08-strip-filter-45c1b506.png)

*Three points are closer than √5 to the line x = 7.*

(6, 8), (7, 7) and (8, 1) stay. The other three points are at least 5 units from the line, which is more than √5. In order of y the strip is (8, 1), (7, 7), (6, 8).

### Scan the Strip

(8, 1) comes first and has no point before it. It simply joins the strip.

Next comes (7, 7). The point before it is (8, 1). dy = 7 − 1 = 6 and 6² = 36 ≥ 5, so we stop at once.

![Strip in y order (8, 1), (7, 7), (6, 8). The current point (7, 7) is compared with (8, 1). dy is 6 and 36 ≥ 5, so the scan stops](images/maths-geometry-closest-pair-of-points/10-strip-scan-1-6d5aa678.png)

*(7, 7) stops at once because (8, 1) is 6 units lower.*

Last comes (6, 8). The point before it is (7, 7) and dy² = 1 < 5. So we measure them. dx = −1 and dy = 1, which gives 1 + 1 = 2. That beats 5, so `best = 2`.

Then we try (8, 1). Now dy = 7 and 49 ≥ 2, so we stop.

![The current point (6, 8) is compared with (7, 7) and the squared distance is 2, so best becomes 2. Then (8, 1) has dy squared 49 ≥ 2 and the scan stops](images/maths-geometry-closest-pair-of-points/11-strip-scan-2-63d1d4bd.png)

*(6, 8) and (7, 7) give 2, the new best.*

| Step | Part | Check | Result | best |
|---|---|---|---|---|
| 1 | Left half | 3 pairs | 5, 74, 41 | 5 |
| 2 | Right half | 3 pairs | 37, 45, 34 | 5 |
| 3 | Strip filter | (x − 7)² < 5 | 3 points kept | 5 |
| 4 | (7, 7) vs (8, 1) | dy² = 36 ≥ 5 | stop | 5 |
| 5 | (6, 8) vs (7, 7) | dy² = 1 < 5 | 1 + 1 = 2 | 2 |
| 6 | (6, 8) vs (8, 1) | dy² = 49 ≥ 2 | stop | 2 |

![Left best 5 and right best 34 give d squared 5. The strip of 3 points finds 2, so the answer is 2 and the distance is √2](images/maths-geometry-closest-pair-of-points/12-result-02671e3e.png)

*The strip finds the pair that both halves missed.*

The smallest squared distance is **2**. So the closest distance is **√2 ≈ 1.41**, between (6, 8) and (7, 7). The brute force gave the same answer after 15 pairs.

Notice that the winning pair crosses the line. Without the strip check we would have wrongly answered √5.

## 6. Code Implementation

`closestPair` returns the smallest squared distance among all the points. It sorts a copy by x and calls the recursive `solve` on the range from `lo` to `hi`, where `hi` is not included. `closestBrute` is the O(n²) check.

The `main` function runs both on our 6 points. It prints the squared answer 2 from each method and then the distance √2 ≈ 1.414. C# uses PascalCase names and Python uses snake_case names.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
#include <climits>
#include <cmath>
using namespace std;

struct Point {
    long long x, y;
};

long long distSq(const Point& a, const Point& b) {
    long long dx = a.x - b.x;
    long long dy = a.y - b.y;
    return dx * dx + dy * dy;
}

long long closestBrute(const vector<Point>& p) {
    long long best = LLONG_MAX;
    for (int i = 0; i < (int)p.size(); i++) {
        for (int j = i + 1; j < (int)p.size(); j++) {
            best = min(best, distSq(p[i], p[j]));
        }
    }
    return best;
}

bool byY(const Point& a, const Point& b) {
    return a.y < b.y;
}

long long solve(vector<Point>& p, int lo, int hi) {
    if (hi - lo <= 3) {
        long long best = LLONG_MAX;
        for (int i = lo; i < hi; i++) {
            for (int j = i + 1; j < hi; j++) {
                best = min(best, distSq(p[i], p[j]));
            }
        }
        sort(p.begin() + lo, p.begin() + hi, byY);
        return best;
    }
    int mid = (lo + hi) / 2;
    long long midX = p[mid].x;
    long long best = min(solve(p, lo, mid), solve(p, mid, hi));
    inplace_merge(p.begin() + lo, p.begin() + mid, p.begin() + hi, byY);
    vector<Point> strip;
    for (int i = lo; i < hi; i++) {
        long long gap = p[i].x - midX;
        if (gap * gap >= best) {
            continue;
        }
        for (int j = (int)strip.size() - 1; j >= 0; j--) {
            long long dy = p[i].y - strip[j].y;
            if (dy * dy >= best) {
                break;
            }
            best = min(best, distSq(p[i], strip[j]));
        }
        strip.push_back(p[i]);
    }
    return best;
}

long long closestPair(vector<Point> p) {
    sort(p.begin(), p.end(), [](const Point& a, const Point& b) {
        return a.x < b.x || (a.x == b.x && a.y < b.y);
    });
    return solve(p, 0, (int)p.size());
}

int main() {
    vector<Point> points = {{2, 3}, {13, 4}, {6, 8}, {1, 1}, {8, 1}, {7, 7}};
    long long best = closestPair(points);
    cout << "brute force squared: " << closestBrute(points) << endl;
    cout << "divide and conquer squared: " << best << endl;
    cout << "distance: " << sqrt((double)best) << endl;
    return 0;
}

```

**java**

```java
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;

public class Main {
    static long distSq(long[] a, long[] b) {
        long dx = a[0] - b[0];
        long dy = a[1] - b[1];
        return dx * dx + dy * dy;
    }

    static long closestBrute(long[][] p) {
        long best = Long.MAX_VALUE;
        for (int i = 0; i < p.length; i++) {
            for (int j = i + 1; j < p.length; j++) {
                best = Math.min(best, distSq(p[i], p[j]));
            }
        }
        return best;
    }

    static long solve(long[][] p, int lo, int hi) {
        if (hi - lo <= 3) {
            long best = Long.MAX_VALUE;
            for (int i = lo; i < hi; i++) {
                for (int j = i + 1; j < hi; j++) {
                    best = Math.min(best, distSq(p[i], p[j]));
                }
            }
            Arrays.sort(p, lo, hi, (a, b) -> Long.compare(a[1], b[1]));
            return best;
        }
        int mid = (lo + hi) / 2;
        long midX = p[mid][0];
        long best = Math.min(solve(p, lo, mid), solve(p, mid, hi));
        long[][] merged = new long[hi - lo][];
        int i = lo, j = mid, k = 0;
        while (i < mid && j < hi) {
            merged[k++] = p[i][1] <= p[j][1] ? p[i++] : p[j++];
        }
        while (i < mid) {
            merged[k++] = p[i++];
        }
        while (j < hi) {
            merged[k++] = p[j++];
        }
        System.arraycopy(merged, 0, p, lo, hi - lo);
        List<long[]> strip = new ArrayList<>();
        for (int a = lo; a < hi; a++) {
            long gap = p[a][0] - midX;
            if (gap * gap >= best) {
                continue;
            }
            for (int b = strip.size() - 1; b >= 0; b--) {
                long dy = p[a][1] - strip.get(b)[1];
                if (dy * dy >= best) {
                    break;
                }
                best = Math.min(best, distSq(p[a], strip.get(b)));
            }
            strip.add(p[a]);
        }
        return best;
    }

    static long closestPair(long[][] points) {
        long[][] p = points.clone();
        Arrays.sort(p, (a, b) -> a[0] != b[0] ? Long.compare(a[0], b[0]) : Long.compare(a[1], b[1]));
        return solve(p, 0, p.length);
    }

    public static void main(String[] args) {
        long[][] points = {{2, 3}, {13, 4}, {6, 8}, {1, 1}, {8, 1}, {7, 7}};
        long best = closestPair(points);
        System.out.println("brute force squared: " + closestBrute(points));
        System.out.println("divide and conquer squared: " + best);
        System.out.println("distance: " + Math.sqrt(best));
    }
}

```

**python**

```python
import math


def dist_sq(a, b):
    dx = a[0] - b[0]
    dy = a[1] - b[1]
    return dx * dx + dy * dy


def closest_brute(p):
    best = math.inf
    for i in range(len(p)):
        for j in range(i + 1, len(p)):
            best = min(best, dist_sq(p[i], p[j]))
    return best


def solve(p, lo, hi):
    if hi - lo <= 3:
        best = math.inf
        for i in range(lo, hi):
            for j in range(i + 1, hi):
                best = min(best, dist_sq(p[i], p[j]))
        p[lo:hi] = sorted(p[lo:hi], key=lambda q: q[1])
        return best
    mid = (lo + hi) // 2
    mid_x = p[mid][0]
    best = min(solve(p, lo, mid), solve(p, mid, hi))
    merged = []
    i, j = lo, mid
    while i < mid and j < hi:
        if p[i][1] <= p[j][1]:
            merged.append(p[i])
            i += 1
        else:
            merged.append(p[j])
            j += 1
    merged.extend(p[i:mid])
    merged.extend(p[j:hi])
    p[lo:hi] = merged
    strip = []
    for q in p[lo:hi]:
        gap = q[0] - mid_x
        if gap * gap >= best:
            continue
        for s in reversed(strip):
            dy = q[1] - s[1]
            if dy * dy >= best:
                break
            best = min(best, dist_sq(q, s))
        strip.append(q)
    return best


def closest_pair(points):
    p = sorted(points)
    return solve(p, 0, len(p))


if __name__ == "__main__":
    points = [(2, 3), (13, 4), (6, 8), (1, 1), (8, 1), (7, 7)]
    best = closest_pair(points)
    print("brute force squared:", closest_brute(points))
    print("divide and conquer squared:", best)
    print("distance:", math.sqrt(best))

```

**csharp**

```csharp
using System;
using System.Collections.Generic;

public class Program
{
    static long DistSq(long[] a, long[] b)
    {
        long dx = a[0] - b[0];
        long dy = a[1] - b[1];
        return dx * dx + dy * dy;
    }

    static long ClosestBrute(long[][] p)
    {
        long best = long.MaxValue;
        for (int i = 0; i < p.Length; i++)
        {
            for (int j = i + 1; j < p.Length; j++)
            {
                best = Math.Min(best, DistSq(p[i], p[j]));
            }
        }
        return best;
    }

    static long Solve(long[][] p, int lo, int hi)
    {
        if (hi - lo <= 3)
        {
            long small = long.MaxValue;
            for (int i = lo; i < hi; i++)
            {
                for (int j = i + 1; j < hi; j++)
                {
                    small = Math.Min(small, DistSq(p[i], p[j]));
                }
            }
            Array.Sort(p, lo, hi - lo, Comparer<long[]>.Create((a, b) => a[1].CompareTo(b[1])));
            return small;
        }
        int mid = (lo + hi) / 2;
        long midX = p[mid][0];
        long best = Math.Min(Solve(p, lo, mid), Solve(p, mid, hi));
        long[][] merged = new long[hi - lo][];
        int l = lo, r = mid, k = 0;
        while (l < mid && r < hi)
        {
            merged[k++] = p[l][1] <= p[r][1] ? p[l++] : p[r++];
        }
        while (l < mid)
        {
            merged[k++] = p[l++];
        }
        while (r < hi)
        {
            merged[k++] = p[r++];
        }
        Array.Copy(merged, 0, p, lo, hi - lo);
        List<long[]> strip = new List<long[]>();
        for (int a = lo; a < hi; a++)
        {
            long gap = p[a][0] - midX;
            if (gap * gap >= best)
            {
                continue;
            }
            for (int b = strip.Count - 1; b >= 0; b--)
            {
                long dy = p[a][1] - strip[b][1];
                if (dy * dy >= best)
                {
                    break;
                }
                best = Math.Min(best, DistSq(p[a], strip[b]));
            }
            strip.Add(p[a]);
        }
        return best;
    }

    static long ClosestPair(long[][] points)
    {
        long[][] p = (long[][])points.Clone();
        Array.Sort(p, (a, b) => a[0] != b[0] ? a[0].CompareTo(b[0]) : a[1].CompareTo(b[1]));
        return Solve(p, 0, p.Length);
    }

    static void Main()
    {
        long[][] points = { new long[] { 2, 3 }, new long[] { 13, 4 }, new long[] { 6, 8 }, new long[] { 1, 1 }, new long[] { 8, 1 }, new long[] { 7, 7 } };
        long best = ClosestPair(points);
        Console.WriteLine("brute force squared: " + ClosestBrute(points));
        Console.WriteLine("divide and conquer squared: " + best);
        Console.WriteLine("distance: " + Math.Sqrt(best));
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"math"
	"sort"
)

type Point struct {
	x, y int64
}

func distSq(a, b Point) int64 {
	dx := a.x - b.x
	dy := a.y - b.y
	return dx*dx + dy*dy
}

func minOf(a, b int64) int64 {
	if a < b {
		return a
	}
	return b
}

func closestBrute(p []Point) int64 {
	best := int64(math.MaxInt64)
	for i := 0; i < len(p); i++ {
		for j := i + 1; j < len(p); j++ {
			best = minOf(best, distSq(p[i], p[j]))
		}
	}
	return best
}

func solve(p []Point, lo, hi int) int64 {
	if hi-lo <= 3 {
		best := int64(math.MaxInt64)
		for i := lo; i < hi; i++ {
			for j := i + 1; j < hi; j++ {
				best = minOf(best, distSq(p[i], p[j]))
			}
		}
		part := p[lo:hi]
		sort.SliceStable(part, func(a, b int) bool { return part[a].y < part[b].y })
		return best
	}
	mid := (lo + hi) / 2
	midX := p[mid].x
	best := minOf(solve(p, lo, mid), solve(p, mid, hi))
	merged := make([]Point, 0, hi-lo)
	i, j := lo, mid
	for i < mid && j < hi {
		if p[i].y <= p[j].y {
			merged = append(merged, p[i])
			i++
		} else {
			merged = append(merged, p[j])
			j++
		}
	}
	merged = append(merged, p[i:mid]...)
	merged = append(merged, p[j:hi]...)
	copy(p[lo:hi], merged)
	strip := []Point{}
	for a := lo; a < hi; a++ {
		gap := p[a].x - midX
		if gap*gap >= best {
			continue
		}
		for b := len(strip) - 1; b >= 0; b-- {
			dy := p[a].y - strip[b].y
			if dy*dy >= best {
				break
			}
			best = minOf(best, distSq(p[a], strip[b]))
		}
		strip = append(strip, p[a])
	}
	return best
}

func closestPair(points []Point) int64 {
	p := make([]Point, len(points))
	copy(p, points)
	sort.Slice(p, func(a, b int) bool {
		if p[a].x != p[b].x {
			return p[a].x < p[b].x
		}
		return p[a].y < p[b].y
	})
	return solve(p, 0, len(p))
}

func main() {
	points := []Point{{2, 3}, {13, 4}, {6, 8}, {1, 1}, {8, 1}, {7, 7}}
	best := closestPair(points)
	fmt.Println("brute force squared:", closestBrute(points))
	fmt.Println("divide and conquer squared:", best)
	fmt.Println("distance:", math.Sqrt(float64(best)))
}

```

- `distSq` returns dx² + dy² with no square root. Every comparison uses it.
- In `solve` a range of 3 or fewer points is the base case. It checks all pairs and then sorts the range by y. So the caller gets it back in y order.
- `midX` is saved before the two recursive calls. Those calls reorder the range by y, so `p[mid]` is a different point afterwards.
- The merge joins the two y sorted halves in O(n), just like merge sort. C++ uses `inplace_merge` and the other languages use a short loop.
- A point joins `strip` only when `gap * gap = best`.
- Coordinates and squares are 64 bit (`long long`, `long`, `int64`), so large coordinates do not overflow.

## 7. Time and Space Complexity

Outside its two recursive calls each call does O(n) work. It merges the halves, filters the strip and scans it with at most 7 checks per point.

So the time follows T(n) = 2T(n/2) + O(n), the same as merge sort. That solves to **O(n log n)**. The first sort by x is also O(n log n).

| Approach | Time | Space | Why |
|---|---|---|---|
| Brute force | O(n²) | O(1) | n × (n − 1) / 2 pairs |
| Split and sort the strip each call | O(n log² n) | O(n) | An extra sort at each of log n levels |
| Split and merge by y | O(n log n) | O(n) | O(n) per level and log n levels |

The middle row is the version where the strip is sorted by y in every call. It is correct but slower. Merging by y removes that extra log n.

Space is O(n) for the copy of the points, the merge buffer and the strip. The recursion is only O(log n) deep.

## 8. Common Mistakes

These are the bugs beginners hit most often with closest pair.

- **Taking a square root in every comparison.** It is slower and adds rounding errors. Fix: compare squared distances and take one square root at the end.
- **Making the strip only d wide in total.** It reaches d on each side of the line, so it is 2d wide. Fix: keep a point when (x − midX)² < best.
- **Reading `p[mid].x` after the recursive calls.** The calls reorder the range by y, so it is now another point. Fix: save `midX` first.
- **Comparing each strip point with every other strip point.** That can be O(n²) again. Fix: go in y order and break as soon as dy² ≥ best.
- **Sorting the strip by y in every call.** It works but costs O(n log² n). Fix: return each half sorted by y and merge the two halves.
- **Overflow in dx * dx + dy * dy.** With coordinates up to 10⁹ a difference squared can reach 4 × 10¹⁸. Fix: use 64 bit types such as `long long` or `long`.

## 9. When To Use It

Look for these signals in the problem statement.

- You get many points in 2D and need the **minimum distance** between any two of them.
- n is large, such as 10⁵ or more. Checking all pairs would be too slow.
- The question asks for the closest pair itself or whether any two points are closer than some limit.
- A problem hides points inside it. For example pairs (i, prefix sum at i) turn a formula into a distance between points.

![Decision: if you need the nearest two of many points, use brute force for up to a few thousand points and divide and conquer for more](images/maths-geometry-closest-pair-of-points/13-when-to-use-22f064e2.png)

*Small inputs can use brute force. Large inputs need divide and conquer.*

### Classic Problems

- Closest Pair of Points (the classic, the example above)
- SPOJ CLOPPAIR, Closest Point Pair
- UVa 10245, The Closest Pair Problem
- Codeforces 429D, Tricky Function (closest pair on prefix sums)

## 10. Key Takeaways

- Closest pair finds the two nearest points among n points. Brute force checks all n × (n − 1) / 2 pairs in O(n²).
- Compare squared distances. Take the square root once at the end.
- Sort by x and split at the middle. The best pair lies in the left half or the right half or crosses the line.
- Only points closer than d to the line can form a better crossing pair. That strip is 2d wide.
- In y order each strip point needs at most 7 comparisons. Stop as soon as dy² ≥ best.
- Merging the halves by y like merge sort keeps every level O(n). The total is O(n log n) time and O(n) space.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [K Closest Points to Origin](https://leetcode.com/problems/k-closest-points-to-origin/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Heaps/k-closest-points-to-origin.md) |
