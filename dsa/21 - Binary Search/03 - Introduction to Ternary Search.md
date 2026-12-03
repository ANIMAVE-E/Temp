# Introduction to Ternary Search

*Binary Search › Ternary Search*

> Learn how ternary search finds the peak or valley of a unimodal function by eliminating one third of the range each iteration

Source: https://algorithmxlr8.io/dsa-topic/binary-search-ternary-search

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/binary-search-ternary-search-d5bcbe53da26460bf912.mp4)

[![Video lesson](images/binary-search-ternary-search/video-poster.webp)](https://media.algorithmxlr8.io/dsa/binary-search-ternary-search-d5bcbe53da26460bf912.mp4)

## Introduction

**Ternary search** finds the highest point or the lowest point of a function that turns around only once. It throws away one third of the search range in every round until only the answer is left.

Think of walking on a hill in thick fog. You cannot see the top. You can only measure the height at two spots. If the second spot is higher, the top cannot be behind the first spot. So you never walk back there.

Plain binary search needs a sorted array and a target to compare with. A question like "where is the maximum?" has no target. Ternary search fills that gap. It shows up in competitive programming and in optimisation problems where a cost first gets better and then gets worse.

By the end of this doc you will be able to find the peak or valley of such a function by hand and in code.

![Sample points of f(x) = −(x − 5)² + 10: x = 2 and 4 on the rising side, x = 5 with f = 10 at the peak, x = 6 and 8 on the falling side](images/binary-search-ternary-search/01-overview-6687aeec.png)

*f(x) rises up to one peak at x = 5 and then falls. Ternary search finds that peak.*

## 1. The Problem It Solves

Here is the example for the whole doc. Take `f(x) = −(x − 5)² + 10` on the range 0 to 10. Find the **x where f(x) is largest**.

The graph is an upside down U. The squared part is 0 at x = 5 and positive everywhere else. So f(5) = 10 is the maximum and every other x gives less.

### The Naive Way

If x can only be a whole number, we can try every x from 0 to 10 and keep the best. Here are all 11 values. We will use this table again in the dry run.

| x | f(x) | Side |
|---|---|---|
| 0 | −15 | rising |
| 1 | −6 | rising |
| 2 | 1 | rising |
| 3 | 6 | rising |
| 4 | 9 | rising |
| 5 | **10** | **peak** |
| 6 | 9 | falling |
| 7 | 6 | falling |
| 8 | 1 | falling |
| 9 | −6 | falling |
| 10 | −15 | falling |

The scan finds 10 at x = 5. It took 11 evaluations. For n possible values it takes n evaluations, which is **O(n)**.

![The naive way tries every x. For whole numbers 0 to 10 that is 11 evaluations and O(n) in general. For real x there are endless points](images/binary-search-ternary-search/02-naive-13dac571.png)

*A scan works for 11 whole numbers but can never finish on real numbers.*

### Why the Naive Way Is Not Enough

A scan reads every value even though the shape already tells us where to look. And if x can be any real number such as 4.73, there are endless points to try. The scan cannot even finish.

Plain binary search does not help directly either. It compares the middle value with a target. Here we do not know the value 10 in advance. We only know the shape.

## 2. The Core Idea

Pick two points inside the range called `m1` and `m2`, with `m1 < m2`. They cut the range into three parts called **thirds**. Now compare f(m1) with f(m2).

Say f(m1) < f(m2). Then the peak cannot sit to the left of m1. So we drop the first third and keep searching in the other two.

![The range is split into a first third from lo to m1, a middle third from m1 to m2 and a last third from m2 to hi. When f(m1) < f(m2) the first third is dropped](images/binary-search-ternary-search/03-core-idea-a1b2f490.png)

*When f(m1) < f(m2) the first third cannot hold the peak, so it is dropped.*

Why is this safe? Suppose the peak were to the left of m1. Then m1 and m2 would both be on the falling side of the hill. On the falling side a point further right is always lower. So f(m1) would be bigger than f(m2), which is the opposite of what we saw.

![Proof chain: if the peak were left of m1, both probes would be on the falling side, so f(m1) > f(m2). That contradicts f(m1) < f(m2), so the peak is right of m1](images/binary-search-ternary-search/04-why-7c7cfe7e.png)

*A peak left of m1 would force f(m1) > f(m2). We saw the opposite.*

> 💡 **For a maximum, the lower probe loses its outer third.** If f(m1) < f(m2) drop the part left of m1. Otherwise drop the part right of m2.

The same argument works the other way. If f(m1) > f(m2), the peak cannot be right of m2. Either way about two thirds of the range survive each round, so the range shrinks fast.

## 3. Unimodal Functions

Ternary search only works on one kind of function. A function is **unimodal** on a range if it strictly rises up to one point and then strictly falls. The reverse also counts: strictly falls and then strictly rises. That one turning point is the **peak** or the **valley**.

**Strictly** rises means every step to the right goes up and never stays flat. Our f(x) = −(x − 5)² + 10 is unimodal on 0 to 10 with its peak at x = 5.

This is a different rule from plain binary search. Binary search needs a **monotonic** array, one that only goes one way, like a sorted array. A unimodal function turns around once, so it is not monotonic.

![A function that rises then falls with one peak works with ternary search. Two peaks such as 1, 2, 6, 3, 5, 4 and a flat run such as 1, 2, 3, 3, 3, 6, 2 can make it fail](images/binary-search-ternary-search/05-unimodal-621508e9.png)

*One peak is safe. Two peaks or a flat run on a slope can give a wrong answer.*

### Shapes That Break It

- **Two peaks.** In 1, 2, 6, 3, 5, 4 the code first compares 2 with 5 and then 3 with 5. Both times it drops the left part. The 6 at index 2 is thrown away in the second round. The code returns the 5 at index 4.
- **A flat run on a slope.** In 1, 2, 3, 3, 3, 6, 2 the probes land on index 2 and index 4. Both hold 3, so the comparison cannot tell which side the peak is on. The code drops the right part and loses the 6.

> **Note:** A flat part at the very top is harmless, because any point on it is a correct answer. A **convex** function (a bowl shape) can only be flat at its bottom. So ternary search for the minimum of a convex function is always safe.

## 4. How It Works

Each round works on the range from `lo` to `hi`. The two probes are placed one third in from each end.

- `m1 = lo + (hi − lo) / 3` is one third in from the left.
- `m2 = hi − (hi − lo) / 3` is one third in from the right.

For whole numbers with lo = 0 and hi = 10, integer division gives (10 − 0) / 3 = 3. So m1 = 0 + 3 = 3 and m2 = 10 − 3 = 7.

### Three Cases

Compare the two values and act. Here is the rule for a maximum.

| Comparison | Where the peak is | Action |
|---|---|---|
| f(m1) < f(m2) | right of m1 | drop lo to m1 |
| f(m1) > f(m2) | left of m2 | drop m2 to hi |
| f(m1) = f(m2) | between m1 and m2 | drop either outer part |

The equal case needs one more thought. In a strictly unimodal f two equal values must sit on opposite sides of the peak. So the peak lies between them and dropping either outer part is safe. Our code sends ties to the second branch and drops the right part.

![Decision: if f(m1) < f(m2) the peak is right of m1, so drop the first third and move lo past m1. Otherwise the peak is left of m2, so drop the last third and move hi before m2](images/binary-search-ternary-search/06-decision-bac8300a.png)

*One comparison decides which outer third to drop.*

### Whole Numbers and Real Numbers

With whole numbers, f(m1) < f(m2) also tells us that m1 itself is not the peak. So we can set `lo = m1 + 1`. In the other branch m2 is not the peak, so `hi = m2 − 1`. The range then shrinks in every round.

With real numbers there is no next number after m1. So we set `lo = m1` or `hi = m2`. The range never becomes one exact point, so we stop after a fixed number of rounds such as 100.

### Finding a Valley

For a minimum flip the comparison. If f(m1) > f(m2), the valley is right of m1 and we move `lo`. Otherwise we move `hi`.

## 5. Step by Step Example

Let us run the whole number version on our f for x from 0 to 10. So `lo = 0` and `hi = 10`, and the values come from the table in section 1.

The loop runs while `hi − lo > 2`, which means while at least 4 values are left. Then a short scan finishes the job.

### First Round

(10 − 0) / 3 = 3, so m1 = 0 + 3 = 3 and m2 = 10 − 3 = 7. f(3) = 6 and f(7) = 6.

6 < 6 is false, so we take the second branch. The peak is left of 7, and we set hi = 7 − 1 = 6. The values from 7 to 10 are gone.

![Range 0 to 10 with m1 at x = 3 and m2 at x = 7, both f = 6. x = 0 to 6 are kept and x = 7 to 10 are dropped, so hi becomes 6](images/binary-search-ternary-search/07-round-1-b9ed4905.png)

*Round 1: a tie, so the last third goes and hi becomes 6.*

### Second Round

Now lo = 0 and hi = 6. (6 − 0) / 3 = 2, so m1 = 2 and m2 = 6 − 2 = 4. f(2) = 1 and f(4) = 9.

1 < 9 is true. The peak is right of 2, so lo = 2 + 1 = 3.

![Range 0 to 6 with m1 at x = 2 (f = 1) and m2 at x = 4 (f = 9). x = 0 to 2 are dropped and x = 3 to 6 are kept, so lo becomes 3](images/binary-search-ternary-search/08-round-2-5ae7b88c.png)

*Round 2: f(2) is lower, so the first third goes and lo becomes 3.*

### Third Round

Now lo = 3 and hi = 6. (6 − 3) / 3 = 1, so m1 = 4 and m2 = 5. f(4) = 9 and f(5) = 10.

9 < 10 is true, so lo = 4 + 1 = 5.

![Range 3 to 6 with m1 at x = 4 (f = 9) and m2 at x = 5 (f = 10). x = 3 and 4 are dropped and x = 5 and 6 are kept, so lo becomes 5](images/binary-search-ternary-search/09-round-3-f7e045f2.png)

*Round 3: f(4) is lower, so lo moves to 5.*

### The Final Scan

Now lo = 5 and hi = 6. hi − lo = 1 is not more than 2, so the loop stops. A simple scan compares f(5) = 10 with f(6) = 9 and picks x = 5.

![Only x = 5 with f = 10 and x = 6 with f = 9 are left. The scan picks best = 5 with value 10](images/binary-search-ternary-search/10-final-scan-280049eb.png)

*The scan over the last two values picks x = 5.*

| Round | lo | hi | m1 | m2 | Compare | Action |
|---|---|---|---|---|---|---|
| 1 | 0 | 10 | 3 | 7 | 6 < 6 no | hi = 7 − 1 = 6 |
| 2 | 0 | 6 | 2 | 4 | 1 < 9 yes | lo = 2 + 1 = 3 |
| 3 | 3 | 6 | 4 | 5 | 9 < 10 yes | lo = 4 + 1 = 5 |
| scan | 5 | 6 | none | none | 10 vs 9 | best = 5 |

The answer is **x = 5 with f(5) = 10**. It took 3 rounds of 2 checks and one tiny scan. For 11 values the saving is small. For a million values it is about 34 rounds instead of a million checks.

> **Note:** Why scan the last few values? With 3 values left (hi − lo) / 3 is 0, so m1 = lo and m2 = hi. The thirds stop meaning anything. A scan of 3 or fewer values is simple and clearly correct.

## 6. The Continuous Version

Now let x be any real number from 0 to 10. We divide with real division and move `lo = m1` or `hi = m2`. Values below are rounded to 3 places.

| Round | lo to hi | m1 | m2 | f(m1) | f(m2) | Move |
|---|---|---|---|---|---|---|
| 1 | 0 to 10 | 3.333 | 6.667 | 7.222 | 7.222 | lo = 3.333 |
| 2 | 3.333 to 10 | 5.556 | 7.778 | 9.691 | 2.284 | hi = 7.778 |
| 3 | 3.333 to 7.778 | 4.815 | 6.296 | 9.966 | 8.320 | hi = 6.296 |
| 4 | 3.333 to 6.296 | 4.321 | 5.309 | 9.539 | 9.905 | lo = 4.321 |

Look at round 1. In exact maths f(3.333...) and f(6.666...) are both 7.222... and equal. On a computer the two results differ in the last digit. The code sees f(m1) as a tiny bit smaller and moves lo. That is fine, because with a tie the peak is between m1 and m2.

The width goes 10 → 6.667 → 4.444 → 2.963 → 1.975. Each round multiplies it by 2/3. After 100 rounds it would be 10 × (2/3)¹⁰⁰, about 2.5 × 10⁻¹⁷. The code returns the middle of that tiny range and prints 5.0000.

> **Note:** You can stop when `hi − lo` drops below a small limit instead. Reaching 10⁻⁹ from a width of 10 takes about 57 rounds. A fixed 100 rounds is simpler and always enough for doubles.

## 7. Code Implementation

`ternarySearchContinuous` takes a function f and a real range lo to hi. It returns the x where f is largest. `ternarySearchDiscrete` takes an array f of whole numbers and returns the index of the largest value between lo and hi. Both need f to be strictly unimodal.

The `main` function runs both on f(x) = −(x − 5)² + 10. C# uses PascalCase method names and Python uses snake_case names.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <functional>
#include <cstdio>
using namespace std;

double ternarySearchContinuous(function<double(double)> f, double lo, double hi) {
    for (int iter = 0; iter < 100; iter++) {
        double m1 = lo + (hi - lo) / 3.0;
        double m2 = hi - (hi - lo) / 3.0;
        if (f(m1) < f(m2)) {
            lo = m1;
        } else {
            hi = m2;
        }
    }
    return (lo + hi) / 2.0;
}

int ternarySearchDiscrete(const vector<int>& f, int lo, int hi) {
    while (hi - lo > 2) {
        int m1 = lo + (hi - lo) / 3;
        int m2 = hi - (hi - lo) / 3;
        if (f[m1] < f[m2]) {
            lo = m1 + 1;
        } else {
            hi = m2 - 1;
        }
    }
    int best = lo;
    for (int i = lo + 1; i <= hi; i++) {
        if (f[i] > f[best]) {
            best = i;
        }
    }
    return best;
}

int main() {
    auto g = [](double x) { return -(x - 5) * (x - 5) + 10; };
    printf("x = %.4f\n", ternarySearchContinuous(g, 0, 10));
    vector<int> f;
    for (int x = 0; x <= 10; x++) {
        f.push_back(-(x - 5) * (x - 5) + 10);
    }
    int best = ternarySearchDiscrete(f, 0, 10);
    cout << "index = " << best << ", value = " << f[best] << endl;
    return 0;
}

```

**java**

```java
import java.util.function.Function;

public class Main {
    static double ternarySearchContinuous(Function<Double, Double> f, double lo, double hi) {
        for (int iter = 0; iter < 100; iter++) {
            double m1 = lo + (hi - lo) / 3.0;
            double m2 = hi - (hi - lo) / 3.0;
            if (f.apply(m1) < f.apply(m2)) {
                lo = m1;
            } else {
                hi = m2;
            }
        }
        return (lo + hi) / 2.0;
    }

    static int ternarySearchDiscrete(int[] f, int lo, int hi) {
        while (hi - lo > 2) {
            int m1 = lo + (hi - lo) / 3;
            int m2 = hi - (hi - lo) / 3;
            if (f[m1] < f[m2]) {
                lo = m1 + 1;
            } else {
                hi = m2 - 1;
            }
        }
        int best = lo;
        for (int i = lo + 1; i <= hi; i++) {
            if (f[i] > f[best]) {
                best = i;
            }
        }
        return best;
    }

    public static void main(String[] args) {
        Function<Double, Double> g = x -> -(x - 5) * (x - 5) + 10;
        System.out.println(String.format("x = %.4f", ternarySearchContinuous(g, 0, 10)));
        int[] f = new int[11];
        for (int x = 0; x <= 10; x++) {
            f[x] = -(x - 5) * (x - 5) + 10;
        }
        int best = ternarySearchDiscrete(f, 0, 10);
        System.out.println("index = " + best + ", value = " + f[best]);
    }
}

```

**python**

```python
def ternary_search_continuous(f, lo, hi):
    for _ in range(100):
        m1 = lo + (hi - lo) / 3.0
        m2 = hi - (hi - lo) / 3.0
        if f(m1) < f(m2):
            lo = m1
        else:
            hi = m2
    return (lo + hi) / 2.0


def ternary_search_discrete(f, lo, hi):
    while hi - lo > 2:
        m1 = lo + (hi - lo) // 3
        m2 = hi - (hi - lo) // 3
        if f[m1] < f[m2]:
            lo = m1 + 1
        else:
            hi = m2 - 1
    best = lo
    for i in range(lo + 1, hi + 1):
        if f[i] > f[best]:
            best = i
    return best


if __name__ == "__main__":
    g = lambda x: -(x - 5) * (x - 5) + 10
    print(f"x = {ternary_search_continuous(g, 0, 10):.4f}")
    f = [-(x - 5) * (x - 5) + 10 for x in range(11)]
    best = ternary_search_discrete(f, 0, 10)
    print(f"index = {best}, value = {f[best]}")

```

**csharp**

```csharp
using System;
using System.Globalization;

class Program
{
    static double TernarySearchContinuous(Func<double, double> f, double lo, double hi)
    {
        for (int iter = 0; iter < 100; iter++)
        {
            double m1 = lo + (hi - lo) / 3.0;
            double m2 = hi - (hi - lo) / 3.0;
            if (f(m1) < f(m2))
            {
                lo = m1;
            }
            else
            {
                hi = m2;
            }
        }
        return (lo + hi) / 2.0;
    }

    static int TernarySearchDiscrete(int[] f, int lo, int hi)
    {
        while (hi - lo > 2)
        {
            int m1 = lo + (hi - lo) / 3;
            int m2 = hi - (hi - lo) / 3;
            if (f[m1] < f[m2])
            {
                lo = m1 + 1;
            }
            else
            {
                hi = m2 - 1;
            }
        }
        int best = lo;
        for (int i = lo + 1; i <= hi; i++)
        {
            if (f[i] > f[best])
            {
                best = i;
            }
        }
        return best;
    }

    static void Main()
    {
        Func<double, double> g = x => -(x - 5) * (x - 5) + 10;
        double peak = TernarySearchContinuous(g, 0, 10);
        Console.WriteLine("x = " + peak.ToString("F4", CultureInfo.InvariantCulture));
        int[] f = new int[11];
        for (int x = 0; x <= 10; x++)
        {
            f[x] = -(x - 5) * (x - 5) + 10;
        }
        int best = TernarySearchDiscrete(f, 0, 10);
        Console.WriteLine("index = " + best + ", value = " + f[best]);
    }
}

```

**go**

```go
package main

import "fmt"

func ternarySearchContinuous(f func(float64) float64, lo, hi float64) float64 {
	for iter := 0; iter < 100; iter++ {
		m1 := lo + (hi-lo)/3.0
		m2 := hi - (hi-lo)/3.0
		if f(m1) < f(m2) {
			lo = m1
		} else {
			hi = m2
		}
	}
	return (lo + hi) / 2.0
}

func ternarySearchDiscrete(f []int, lo, hi int) int {
	for hi-lo > 2 {
		m1 := lo + (hi-lo)/3
		m2 := hi - (hi-lo)/3
		if f[m1] < f[m2] {
			lo = m1 + 1
		} else {
			hi = m2 - 1
		}
	}
	best := lo
	for i := lo + 1; i <= hi; i++ {
		if f[i] > f[best] {
			best = i
		}
	}
	return best
}

func main() {
	g := func(x float64) float64 { return -(x-5)*(x-5) + 10 }
	fmt.Printf("x = %.4f\n", ternarySearchContinuous(g, 0, 10))
	f := make([]int, 11)
	for x := 0; x <= 10; x++ {
		f[x] = -(x-5)*(x-5) + 10
	}
	best := ternarySearchDiscrete(f, 0, 10)
	fmt.Printf("index = %d, value = %d\n", best, f[best])
}

```

- `m1 = lo + (hi − lo) / 3` and `m2 = hi − (hi − lo) / 3` place the probes one third in from each end.
- In the real version `lo = m1` and `hi = m2` keep the probe points. The loop runs exactly 100 times and returns the middle of the final range.
- In the array version `lo = m1 + 1` and `hi = m2 − 1` skip a probe that cannot be the peak. So the range shrinks in every round.
- The loop `while (hi − lo > 2)` stops when 3 or fewer values remain. The last loop scans them and keeps the index of the largest in `best`.
- Ties go to the second branch. For a strictly unimodal f that is safe, as round 1 of the dry run showed.
- In `main` the array is built from the same formula, so it holds −15, −6, 1, 6, 9, 10, 9, 6, 1, −6, −15. The program prints x = 5.0000 and then index = 5, value = 10. These match the two dry runs.

## 8. Time and Space Complexity

Each round keeps about two thirds of the range. Starting from n values, about n × (2/3)ᵏ remain after k rounds. That reaches a handful of values after about log base 1.5 of n rounds, which is **O(log n)**.

| Approach | Time | Space | Why |
|---|---|---|---|
| Linear scan | O(n) | O(1) | Checks every value once |
| Ternary search on n values | O(log n) | O(1) | Keeps 2/3 of the range per round |
| Ternary search on real x | O(k) for k rounds | O(1) | 100 rounds means 200 calls of f |
| Binary search on the slope | O(log n) | O(1) | Keeps 1/2 of the range per round |

Ternary search is not faster than binary search. For n = 1,000,000 it needs about 34 rounds with 2 checks each, so about 68 checks. Binary search on the slope compares `f[mid]` with `f[mid + 1]` and keeps the half that goes uphill. It needs about 20 rounds and 40 checks.

Space is O(1) in both versions. We only keep a few numbers such as `lo` and `hi`.

> 💡 Use ternary search because the function is unimodal and not monotonic, not because it is faster. If you can compare neighbours easily, binary search on the slope does the same job with fewer checks.

## 9. Common Mistakes

These are the bugs beginners hit most often with ternary search.

- **Using it on a shape with two peaks or a flat slope.** The code gives a wrong answer with no error. On 1, 2, 6, 3, 5, 4 it returns 5 instead of 6. Fix: check that f strictly rises and then strictly falls before you use it.
- **Writing lo = m1 in the whole number version.** With a loop like `while (lo < hi)` and 3 values left, (hi − lo) / 3 is 0. Then m1 = lo and the range never shrinks, so the loop runs forever. Fix: use `lo = m1 + 1` and `hi = m2 − 1`. Finish small ranges with a scan.
- **Returning lo without the final scan.** When the loop stops, up to 3 values are left and the peak can be any of them. Fix: scan from lo to hi and return the best index.
- **Keeping the maximum rule for a minimum.** For a valley the lower value wins, so the comparison flips. Fix: for a minimum move lo when f(m1) > f(m2) and move hi otherwise.
- **Stopping on a tiny limit with real numbers.** Near x = 1,000,000 neighbouring doubles are about 10⁻¹⁰ apart. A loop like `while (hi − lo > 1e-15)` can then never end. Fix: run a fixed number of rounds such as 100.
- **Forcing ternary search on an integer array.** It works, but comparing `f[mid]` with `f[mid + 1]` is simpler and needs fewer checks. Fix: use binary search on the slope when neighbours are easy to compare.

## 10. When To Use It

Look for these signals in the problem statement.

- It asks for the **maximum** or **minimum** of some value, not whether a target exists.
- The value first gets better and then gets worse as one input grows. A cost that falls and then rises is a common example.
- You can work out f for one input quickly, but there are too many inputs to try them all.
- The input is a **real number**, so comparing neighbours is not possible.

![Decision: if the problem looks for a peak or valley and f has only one, use ternary search. Otherwise use plain binary search, a scan or another method](images/binary-search-ternary-search/11-when-to-use-ed0050be.png)

*First check for a peak or valley, then check that there is only one.*

### Classic Problems

- Maximum of f(x) = −(x − 5)² + 10 on real numbers (the example above)
- Peak Index in a Mountain Array, LeetCode 852 (ternary search works and binary search on the slope is simpler)
- Weakness and Poorness, Codeforces 578C (ternary search on a real number)
- Devu and his Brother, Codeforces 439D (ternary search on a whole number target)

## 11. Key Takeaways

- Ternary search finds the peak or valley of a **unimodal** function, one that strictly rises and then strictly falls.
- Two probes m1 and m2 split the range into thirds. For a maximum, if f(m1) < f(m2) drop the part left of m1. Otherwise drop the part right of m2.
- It is safe because a peak left of m1 would force f(m1) > f(m2).
- Whole numbers use lo = m1 + 1 and hi = m2 − 1 and finish with a short scan. Real numbers use lo = m1 and hi = m2 for a fixed 100 rounds.
- It runs in O(log n) time and O(1) space. Binary search on the slope needs fewer checks when neighbours are easy to compare.
- Two peaks or a flat slope break it without any error, so check the shape first.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Find Peak Element](https://leetcode.com/problems/find-peak-element/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Search/find-peak-element.md) |
| 2 | [Peak Index in a Mountain Array](https://leetcode.com/problems/peak-index-in-a-mountain-array/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Divide%20And%20Conquer/peak-index-in-a-mountain-array.md) |
