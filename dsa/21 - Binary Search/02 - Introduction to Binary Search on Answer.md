# Introduction to Binary Search on Answer

*Binary Search › Binary Search on Answer*

> Learn to binary search over a space of candidate answers using a monotonic feasibility predicate instead of searching a literal sorted array

Source: https://algorithmxlr8.io/dsa-topic/binary-search-binary-search-on-answer

🎬 Video lesson: [watch the animation](https://media.algorithmxlr8.io/dsa/binary-search-binary-search-on-answer-bad5937e9257959ea942.mp4)

[![Video lesson](images/binary-search-binary-search-on-answer/video-poster.webp)](https://media.algorithmxlr8.io/dsa/binary-search-binary-search-on-answer-bad5937e9257959ea942.mp4)

## Introduction

**Binary search on answer** is a way to use binary search when there is no sorted array to search. Instead of searching positions in an array, you search the range of possible answers to the question.

Think of a tailor finding your shirt size. If size 40 fits you, then 42 and 44 fit too. If 38 is tight, 36 is even tighter. So the tailor tries a middle size and moves up or down. In a few tries he finds the smallest size that fits.

Many interview questions ask for the smallest speed, the least capacity or the largest minimum gap. They do not look like search problems at all. Binary search on answer solves them in **O(n log m)** time instead of O(n × m). Here n is the input size and m is the number of possible answers.

By the end of this doc you will be able to spot such a question, write its check and binary search the answer.

![Flow from all possible speeds 1 to 11 to guessing mid. Check whether mid works and drop the wrong half until one speed is left](images/binary-search-binary-search-on-answer/01-overview-b771072a.png)

*Guess the middle answer, check it and throw away the half that cannot hold the answer.*

## 1. The Problem It Solves

We will use one problem through the whole doc. It is called **Koko Eating Bananas** (LeetCode 875).

Koko has piles of bananas: `piles = [3, 6, 7, 11]`. She has `h = 8` hours. She picks an eating speed of `k` bananas per hour. Each hour she eats k bananas from one pile. If that pile has fewer than k left, she finishes it and rests for the rest of that hour.

So a pile of p bananas takes ⌈p / k⌉ hours. That means p divided by k and rounded up. We need the **smallest k** that lets her finish all the piles within 8 hours.

### The Naive Way

The first idea is to try speeds 1, 2, 3 and so on. For each speed we add up the hours for every pile. We stop at the first speed that fits in 8 hours.

| Speed | Hours per pile | Total hours | Fits in 8? |
|---|---|---|---|
| 1 | 3 + 6 + 7 + 11 | 27 | no |
| 2 | 2 + 3 + 4 + 6 | 15 | no |
| 3 | 1 + 2 + 3 + 4 | 10 | no |
| 4 | 1 + 2 + 2 + 3 | 8 | **yes** |

Speed **4** is the first one that fits. So the answer is 4.

![Speeds 1, 2 and 3 need 27, 15 and 10 hours and are too slow. Speed 4 needs 8 hours and fits](images/binary-search-binary-search-on-answer/02-naive-fe0f8617.png)

*The naive way tries every speed in order until one fits.*

### Why the Naive Way Is Slow

Every try costs n steps, one for each pile. The answer can be as big as the largest pile, so we may need that many tries. The total work is **O(n × maxPile)**.

In the real problem there can be 10,000 piles and a pile can hold 1,000,000,000 bananas. Trying speeds one by one could take about 10 trillion steps.

## 2. The Core Idea

Look at the speeds again and ask one yes or no question for each of them. Can Koko finish in 8 hours at this speed?

Speeds 1, 2 and 3 say no. Speed 4 says yes. Every speed above 4 also says yes, because eating faster never needs more hours.

![Speeds 1 to 3 need 27, 15 and 10 hours and are false. Speed 4 needs 8 hours and is the first true. Speeds 5 to 11 are also true](images/binary-search-binary-search-on-answer/03-core-idea-85019726.png)

*All the false answers come first and all the true answers come after. The answer is the first true.*

A yes or no question about one candidate answer is called a **predicate**. We call ours `feasible(k)`. It returns true when speed k finishes in time.

Our predicate never switches back. Once it becomes true it stays true for every bigger speed. A predicate like this is called **monotonic**. So the answers form a row of false values followed by a row of true values, and we want the first true.

> 💡 **If you can check one guess easily and the check is monotonic, binary search the guesses.** Look for the first guess where the answer turns true.

Why does this work? Say we test a speed in the middle and it works. Every faster speed also works, so the first true cannot be to its right. If it fails then every slower speed fails too. So the first true cannot be to its left. Either way one half is thrown away.

Normal binary search does the same thing on a sorted array. The only change is that we ask the predicate instead of comparing with a target.

Each check halves the range. A range of 1,000,000,000 speeds needs only about 30 checks instead of up to 1,000,000,000.

## 3. How It Works

Every binary search on answer is built the same way. Here are its parts in order.

### Pick the Search Space

The **search space** is the range of values the answer can take. We keep it as two numbers. `lo` is the smallest possible answer and `hi` is the largest one we will ever need.

`hi` must be a value that surely works. For Koko `lo = 1` because speed 0 eats nothing. We set `hi = 11`, the biggest pile. At that speed every pile takes exactly one hour, so 4 piles take 4 hours.

The problem promises that `h` is at least the number of piles. So speed 11 always fits.

### Write the Check

`feasible(k)` handles one guess. It walks over all the piles and adds ⌈pile / k⌉ for each one. Then it returns true if the total is at most `h`.

In code we write ⌈pile / k⌉ as `(pile + k - 1) / k` with integer division. For example ⌈7 / 4⌉ = (7 + 3) / 4 = 10 / 4 = 2.

### Shrink the Range

Take `mid = lo + (hi - lo) / 2`, the middle of the range. Then call `feasible(mid)`.

- If it is **true**, mid works. The answer is mid or something smaller. Set `hi = mid` and keep mid inside the range because it may be the answer.
- If it is **false**, mid is too small. The answer is bigger than mid. Set `lo = mid + 1`.
- Repeat while `lo < hi`. When they meet, `lo` is the smallest value that works.

![mid is computed, then feasible of mid is checked. Yes sets hi to mid and no sets lo to mid plus 1. The loop stops when lo equals hi](images/binary-search-binary-search-on-answer/04-decision-c09ae9b9.png)

*A true check keeps mid with hi = mid. A false check moves past it with lo = mid + 1.*

The loop always ends. Integer division rounds down, so `mid` is always less than `hi`. That means both `hi = mid` and `lo = mid + 1` make the range smaller.

> **Note:** Write `lo + (hi - lo) / 2` and not `(lo + hi) / 2`. The sum `lo + hi` can pass the 32 bit limit of about 2.1 billion. The difference `hi - lo` never does.

## 4. Step by Step Example

Let us run the search on `piles = [3, 6, 7, 11]` and `h = 8`. We start with `lo = 1` and `hi = 11`.

### Try Speed 6

mid = 1 + (11 − 1) / 2 = 6. The hours are ⌈3/6⌉ + ⌈6/6⌉ + ⌈7/6⌉ + ⌈11/6⌉ = 1 + 1 + 2 + 2 = 6. That is at most 8, so speed 6 works.

Set `hi = 6`. Speeds 7 to 11 are thrown away. We want the smallest speed and 6 already works.

![Speed 6 is mid and works. Speeds 1 to 5 are kept and speeds 7 to 11 are thrown away. hi becomes 6](images/binary-search-binary-search-on-answer/05-step-1-e9522550.png)

*Round 1: speed 6 needs 6 hours, so hi = 6.*

### Try Speed 3

mid = 1 + (6 − 1) / 2 = 3. The hours are 1 + 2 + 3 + 4 = 10. That is more than 8, so speed 3 is too slow.

Every slower speed is too slow as well. Set `lo = 4`.

![Speed 3 is mid and fails with 10 hours. Speeds 1 and 2 are thrown away and speeds 4 to 6 are kept. lo becomes 4](images/binary-search-binary-search-on-answer/06-step-2-73fa1e37.png)

*Round 2: speed 3 needs 10 hours, so lo = 4.*

### Try Speed 5

mid = 4 + (6 − 4) / 2 = 5. The hours are 1 + 2 + 2 + 3 = 8. That fits exactly, so set `hi = 5`.

![Speed 5 is mid and works with 8 hours. Speed 4 is kept and speeds 6 to 11 are thrown away. hi becomes 5](images/binary-search-binary-search-on-answer/07-step-3-dcbe9224.png)

*Round 3: speed 5 needs 8 hours, so hi = 5.*

### Try Speed 4

mid = 4 + (5 − 4) / 2 = 4. Integer division turns 1 / 2 into 0. The hours are 1 + 2 + 2 + 3 = 8, which still fits. Set `hi = 4`.

![Speeds 1 to 3 and 5 to 11 are gone. Speed 4 is mid, needs 8 hours and works. lo and hi are both 4, so the answer is 4](images/binary-search-binary-search-on-answer/08-step-4-aaca29d2.png)

*Round 4: speed 4 works and lo = hi = 4, so the answer is 4.*

Now `lo = hi = 4` and the loop stops. The answer is **4**, the same as the naive way.

| Round | lo | hi | mid | Hours at mid | Fits? | Change |
|---|---|---|---|---|---|---|
| 1 | 1 | 11 | 6 | 1 + 1 + 2 + 2 = 6 | yes | hi = 6 |
| 2 | 1 | 6 | 3 | 1 + 2 + 3 + 4 = 10 | no | lo = 4 |
| 3 | 4 | 6 | 5 | 1 + 2 + 2 + 3 = 8 | yes | hi = 5 |
| 4 | 4 | 5 | 4 | 1 + 2 + 2 + 3 = 8 | yes | hi = 4 |

Here the naive way also needed 4 tries because the answer was small. If the answer had been 11, the naive way would need 11 tries. Binary search needs at most 4 tries for any answer from 1 to 11.

## 5. Capacity To Ship Packages

The same steps solve many problems. Only the search space and the check change. Here is a second one called **Capacity To Ship Packages Within D Days** (LeetCode 1011).

Packages with `weights = [3, 2, 2, 4, 1, 4]` must be shipped in this order within `days = 3`. Each day the ship takes packages from the front until the next one would go over its **capacity**. That is the most weight it can carry in a day. Find the smallest capacity that ships everything in 3 days.

### Search Space and Check

The capacity can never be less than the heaviest package. A smaller ship could never carry that package. So `lo = 4`.

A capacity equal to the total weight ships everything in one day. So `hi = 3 + 2 + 2 + 4 + 1 + 4 = 16`.

`canShip(capacity)` fills the days one by one. It keeps adding packages to today's load. When the next package would go over the capacity it starts a new day. It returns true if the days used are at most 3.

A bigger ship never needs more days. So the check is monotonic and binary search works.

![Weights 3, 2, 2, 4, 1, 4 split into day 1 with 3 and 2, day 2 with 2 and 4, and day 3 with 1 and 4](images/binary-search-binary-search-on-answer/09-ship-capacity-6-ad880774.png)

*With capacity 6 the loads are 5, 6 and 5. That is 3 days, so 6 works.*

With capacity 5 the 2 at index 2 cannot join the 4 after it because 2 + 4 = 6 > 5. So it rides alone and the packages need 4 days.

![Weights split into day 1 with 3 and 2, day 2 with 2, day 3 with 4 and 1, and day 4 with 4](images/binary-search-binary-search-on-answer/10-ship-capacity-5-af332db7.png)

*With capacity 5 the loads are 5, 2, 5 and 4. That is 4 days, so 5 is too small.*

### The Search

| Round | lo | hi | mid | Days at mid | Fits? | Change |
|---|---|---|---|---|---|---|
| 1 | 4 | 16 | 10 | [3, 2, 2] [4, 1, 4] → 2 | yes | hi = 10 |
| 2 | 4 | 10 | 7 | [3, 2, 2] [4, 1] [4] → 3 | yes | hi = 7 |
| 3 | 4 | 7 | 5 | [3, 2] [2] [4, 1] [4] → 4 | no | lo = 6 |
| 4 | 6 | 7 | 6 | [3, 2] [2, 4] [1, 4] → 3 | yes | hi = 6 |

Now `lo = hi = 6`. The smallest capacity is **6**.

## 6. Minimum and Maximum Versions

So far we wanted the **smallest** value that works. Some questions want the **largest** value that works. Then the predicate faces the other way. It is true for small values and turns false after some point.

![Two versions of binary search on answer. Smallest that works has false then true. Largest that works has true then false. Each has its own update rules](images/binary-search-binary-search-on-answer/11-min-vs-max-8f03e0d1.png)

*The smallest version keeps mid with hi = mid. The largest version keeps mid with lo = mid and rounds mid up.*

Take this example. Find the **largest x with x × x ≤ 20**. This is the whole number part of √20. x = 4 works because 16 ≤ 20. x = 5 fails because 25 > 20.

Now a true mid may be the answer, so we keep it with `lo = mid`. A false mid is too big, so we set `hi = mid - 1`.

### Round Mid Up

With `lo = mid` we must round mid up: `mid = lo + (hi - lo + 1) / 2`. Say lo = 3 and hi = 4. Rounding down gives mid = 3. If 3 works then lo stays 3 and the loop never ends.

Rounding up gives mid = 4 instead. Then every round makes the range smaller.

| Round | lo | hi | mid | mid × mid | ≤ 20? | Change |
|---|---|---|---|---|---|---|
| 1 | 0 | 20 | 10 | 100 | no | hi = 9 |
| 2 | 0 | 9 | 5 | 25 | no | hi = 4 |
| 3 | 0 | 4 | 2 | 4 | yes | lo = 2 |
| 4 | 2 | 4 | 3 | 9 | yes | lo = 3 |
| 5 | 3 | 4 | 4 | 16 | yes | lo = 4 |

Now `lo = hi = 4`. The answer is **4**.

| Goal | Predicate | mid | On true | On false |
|---|---|---|---|---|
| Smallest that works | false, then true | round down | hi = mid | lo = mid + 1 |
| Largest that works | true, then false | round up | lo = mid | hi = mid − 1 |

> 💡 **Smallest that works** uses `hi = mid` and `lo = mid + 1` with mid rounded down. **Largest that works** uses `lo = mid` and `hi = mid - 1` with mid rounded up.

## 7. Code Implementation

`minEatingSpeed` returns the smallest speed that lets Koko finish in `h` hours. It uses `feasible` as its check. `shipWithinDays` returns the smallest ship capacity and uses `canShip` as its check.

`floorSqrt` is the largest version. It returns the largest x with x × x ≤ n. The `main` function runs all three examples and prints 4, 6 and 4.

C# uses PascalCase names and Python uses snake_case names.

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <algorithm>
using namespace std;

bool feasible(const vector<int>& piles, int h, int speed) {
    long long hours = 0;
    for (int pile : piles) {
        hours += (pile + speed - 1) / speed;
    }
    return hours <= h;
}

int minEatingSpeed(const vector<int>& piles, int h) {
    int lo = 1;
    int hi = 0;
    for (int pile : piles) {
        hi = max(hi, pile);
    }
    while (lo < hi) {
        int mid = lo + (hi - lo) / 2;
        if (feasible(piles, h, mid)) {
            hi = mid;
        } else {
            lo = mid + 1;
        }
    }
    return lo;
}

bool canShip(const vector<int>& weights, int days, int capacity) {
    int daysUsed = 1;
    int load = 0;
    for (int w : weights) {
        if (load + w > capacity) {
            daysUsed++;
            load = 0;
        }
        load += w;
    }
    return daysUsed <= days;
}

int shipWithinDays(const vector<int>& weights, int days) {
    int lo = 0;
    int hi = 0;
    for (int w : weights) {
        lo = max(lo, w);
        hi += w;
    }
    while (lo < hi) {
        int mid = lo + (hi - lo) / 2;
        if (canShip(weights, days, mid)) {
            hi = mid;
        } else {
            lo = mid + 1;
        }
    }
    return lo;
}

int floorSqrt(int n) {
    long long lo = 0;
    long long hi = n;
    while (lo < hi) {
        long long mid = lo + (hi - lo + 1) / 2;
        if (mid * mid <= n) {
            lo = mid;
        } else {
            hi = mid - 1;
        }
    }
    return (int)lo;
}

int main() {
    vector<int> piles = {3, 6, 7, 11};
    cout << minEatingSpeed(piles, 8) << endl;
    vector<int> weights = {3, 2, 2, 4, 1, 4};
    cout << shipWithinDays(weights, 3) << endl;
    cout << floorSqrt(20) << endl;
    return 0;
}

```

**java**

```java
public class Main {
    static boolean feasible(int[] piles, int h, int speed) {
        long hours = 0;
        for (int pile : piles) {
            hours += (pile + speed - 1) / speed;
        }
        return hours <= h;
    }

    static int minEatingSpeed(int[] piles, int h) {
        int lo = 1;
        int hi = 0;
        for (int pile : piles) {
            hi = Math.max(hi, pile);
        }
        while (lo < hi) {
            int mid = lo + (hi - lo) / 2;
            if (feasible(piles, h, mid)) {
                hi = mid;
            } else {
                lo = mid + 1;
            }
        }
        return lo;
    }

    static boolean canShip(int[] weights, int days, int capacity) {
        int daysUsed = 1;
        int load = 0;
        for (int w : weights) {
            if (load + w > capacity) {
                daysUsed++;
                load = 0;
            }
            load += w;
        }
        return daysUsed <= days;
    }

    static int shipWithinDays(int[] weights, int days) {
        int lo = 0;
        int hi = 0;
        for (int w : weights) {
            lo = Math.max(lo, w);
            hi += w;
        }
        while (lo < hi) {
            int mid = lo + (hi - lo) / 2;
            if (canShip(weights, days, mid)) {
                hi = mid;
            } else {
                lo = mid + 1;
            }
        }
        return lo;
    }

    static int floorSqrt(int n) {
        long lo = 0;
        long hi = n;
        while (lo < hi) {
            long mid = lo + (hi - lo + 1) / 2;
            if (mid * mid <= n) {
                lo = mid;
            } else {
                hi = mid - 1;
            }
        }
        return (int) lo;
    }

    public static void main(String[] args) {
        int[] piles = {3, 6, 7, 11};
        System.out.println(minEatingSpeed(piles, 8));
        int[] weights = {3, 2, 2, 4, 1, 4};
        System.out.println(shipWithinDays(weights, 3));
        System.out.println(floorSqrt(20));
    }
}

```

**python**

```python
def feasible(piles, h, speed):
    hours = 0
    for pile in piles:
        hours += (pile + speed - 1) // speed
    return hours <= h


def min_eating_speed(piles, h):
    lo = 1
    hi = max(piles)
    while lo < hi:
        mid = lo + (hi - lo) // 2
        if feasible(piles, h, mid):
            hi = mid
        else:
            lo = mid + 1
    return lo


def can_ship(weights, days, capacity):
    days_used = 1
    load = 0
    for w in weights:
        if load + w > capacity:
            days_used += 1
            load = 0
        load += w
    return days_used <= days


def ship_within_days(weights, days):
    lo = max(weights)
    hi = sum(weights)
    while lo < hi:
        mid = lo + (hi - lo) // 2
        if can_ship(weights, days, mid):
            hi = mid
        else:
            lo = mid + 1
    return lo


def floor_sqrt(n):
    lo = 0
    hi = n
    while lo < hi:
        mid = lo + (hi - lo + 1) // 2
        if mid * mid <= n:
            lo = mid
        else:
            hi = mid - 1
    return lo


if __name__ == "__main__":
    piles = [3, 6, 7, 11]
    print(min_eating_speed(piles, 8))
    weights = [3, 2, 2, 4, 1, 4]
    print(ship_within_days(weights, 3))
    print(floor_sqrt(20))

```

**csharp**

```csharp
using System;

public class Program
{
    static bool Feasible(int[] piles, int h, int speed)
    {
        long hours = 0;
        foreach (int pile in piles)
        {
            hours += (pile + speed - 1) / speed;
        }
        return hours <= h;
    }

    static int MinEatingSpeed(int[] piles, int h)
    {
        int lo = 1;
        int hi = 0;
        foreach (int pile in piles)
        {
            hi = Math.Max(hi, pile);
        }
        while (lo < hi)
        {
            int mid = lo + (hi - lo) / 2;
            if (Feasible(piles, h, mid))
            {
                hi = mid;
            }
            else
            {
                lo = mid + 1;
            }
        }
        return lo;
    }

    static bool CanShip(int[] weights, int days, int capacity)
    {
        int daysUsed = 1;
        int load = 0;
        foreach (int w in weights)
        {
            if (load + w > capacity)
            {
                daysUsed++;
                load = 0;
            }
            load += w;
        }
        return daysUsed <= days;
    }

    static int ShipWithinDays(int[] weights, int days)
    {
        int lo = 0;
        int hi = 0;
        foreach (int w in weights)
        {
            lo = Math.Max(lo, w);
            hi += w;
        }
        while (lo < hi)
        {
            int mid = lo + (hi - lo) / 2;
            if (CanShip(weights, days, mid))
            {
                hi = mid;
            }
            else
            {
                lo = mid + 1;
            }
        }
        return lo;
    }

    static int FloorSqrt(int n)
    {
        long lo = 0;
        long hi = n;
        while (lo < hi)
        {
            long mid = lo + (hi - lo + 1) / 2;
            if (mid * mid <= n)
            {
                lo = mid;
            }
            else
            {
                hi = mid - 1;
            }
        }
        return (int)lo;
    }

    static void Main()
    {
        int[] piles = { 3, 6, 7, 11 };
        Console.WriteLine(MinEatingSpeed(piles, 8));
        int[] weights = { 3, 2, 2, 4, 1, 4 };
        Console.WriteLine(ShipWithinDays(weights, 3));
        Console.WriteLine(FloorSqrt(20));
    }
}

```

**go**

```go
package main

import "fmt"

func feasible(piles []int, h int, speed int) bool {
	hours := 0
	for _, pile := range piles {
		hours += (pile + speed - 1) / speed
	}
	return hours <= h
}

func minEatingSpeed(piles []int, h int) int {
	lo := 1
	hi := 0
	for _, pile := range piles {
		if pile > hi {
			hi = pile
		}
	}
	for lo < hi {
		mid := lo + (hi-lo)/2
		if feasible(piles, h, mid) {
			hi = mid
		} else {
			lo = mid + 1
		}
	}
	return lo
}

func canShip(weights []int, days int, capacity int) bool {
	daysUsed := 1
	load := 0
	for _, w := range weights {
		if load+w > capacity {
			daysUsed++
			load = 0
		}
		load += w
	}
	return daysUsed <= days
}

func shipWithinDays(weights []int, days int) int {
	lo := 0
	hi := 0
	for _, w := range weights {
		if w > lo {
			lo = w
		}
		hi += w
	}
	for lo < hi {
		mid := lo + (hi-lo)/2
		if canShip(weights, days, mid) {
			hi = mid
		} else {
			lo = mid + 1
		}
	}
	return lo
}

func floorSqrt(n int) int {
	lo := 0
	hi := n
	for lo < hi {
		mid := lo + (hi-lo+1)/2
		if mid*mid <= n {
			lo = mid
		} else {
			hi = mid - 1
		}
	}
	return lo
}

func main() {
	piles := []int{3, 6, 7, 11}
	fmt.Println(minEatingSpeed(piles, 8))
	weights := []int{3, 2, 2, 4, 1, 4}
	fmt.Println(shipWithinDays(weights, 3))
	fmt.Println(floorSqrt(20))
}

```

- `feasible` adds `(pile + speed - 1) / speed` for every pile. That is ⌈pile / speed⌉ with integer division. `hours` is a 64 bit number because the total for 10,000 large piles can pass 2 billion.
- `minEatingSpeed` sets `lo = 1` and finds the biggest pile for `hi` before the loop starts.
- Inside the loop a true check sets `hi = mid` and a false check sets `lo = mid + 1`. When `lo == hi` the loop ends and `lo` is returned.
- `canShip` starts on day 1 with an empty load. When `load + w` would go over the capacity it moves to the next day and resets the load to 0.
- `shipWithinDays` sets `lo` to the heaviest package and `hi` to the total weight in one pass.
- `floorSqrt` rounds mid up and uses `lo = mid` on true. It keeps `mid * mid` in a 64 bit type so the square cannot overflow.

## 8. Time and Space Complexity

Let n be the input size and m the size of the search space. The search runs about log m rounds. Each round calls the check once and the check costs O(n).

| Approach | Time | Space | Why |
|---|---|---|---|
| Naive: try every speed | O(n × maxPile) | O(1) | up to maxPile checks of n steps each |
| Koko with binary search | O(n log maxPile) | O(1) | log maxPile checks of n steps each |
| Ship packages | O(n log(total weight)) | O(1) | the range is heaviest package to total weight |
| floorSqrt(n) | O(log n) | O(1) | each check is one multiplication |

The two parts multiply because the O(n) check runs once in every round of the search. For Koko with 10,000 piles of up to 1,000,000,000 bananas that is about 10,000 × 30 = 300,000 steps.

Space is O(1). We keep only `lo`, `hi`, `mid` and a counter inside the check.

## 9. Common Mistakes

These are the bugs beginners hit most often with binary search on answer.

- **Using a check that is not monotonic.** If true and false values are mixed, binary search can throw away the real answer without any error. Fix: before coding, prove that if x works then every bigger x works too.
- **An upper bound that does not work.** If `hi` itself fails, the loop still ends at `hi` and returns a value that does not work. Fix: pick a `hi` that surely works, such as the biggest pile or the total weight.
- **A lower bound that is too small.** Starting Koko at speed 0 divides by zero. Starting the ship at capacity 1 can let a ship that cannot lift the heaviest package pass a careless check. Fix: `lo` must be the smallest value that makes sense.
- **Mixing up the two versions.** Writing `lo = mid` with mid rounded down loops forever when `hi = lo + 1`. Fix: the smallest version rounds down and uses `hi = mid`. The largest version rounds up and uses `lo = mid`.
- **Plain division instead of rounding up.** 7 / 4 gives 1 in integer division, but that pile needs 2 hours. Fix: use `(pile + k - 1) / k`.
- **Overflow.** `(lo + hi) / 2` and the total of hours can pass the 32 bit limit. Fix: use `lo + (hi - lo) / 2` and a 64 bit type for sums and squares.

## 10. When To Use It

Look for these signals in the problem statement.

- It asks for the **minimum** or **maximum** value that meets a condition. Examples are the least speed, the smallest capacity or the largest minimum gap.
- The answer is a whole number in a known range. The range is often huge, like 1 to 1,000,000,000.
- Given one candidate value, you can check it quickly. Often one greedy pass in O(n) is enough.
- Phrases like **within h hours**, **in D days**, **at most k parts** or **minimise the largest** appear.

![Decision chart with three yes or no questions. If all three are yes, use binary search on answer](images/binary-search-binary-search-on-answer/12-when-to-use-e8c51148.png)

*Check three things in order. If all are yes, binary search the answer.*

### Classic Problems

- Koko Eating Bananas, LeetCode 875 (the example above)
- Capacity To Ship Packages Within D Days, LeetCode 1011 (the second example)
- Sqrt(x), LeetCode 69 (the largest that works)
- Split Array Largest Sum, LeetCode 410 (smallest possible largest sum)
- Minimum Number of Days to Make m Bouquets, LeetCode 1482

## 11. Key Takeaways

- Binary search on answer searches the range of possible answers, not the positions of an array.
- It needs a check `feasible(x)` that is monotonic. Once it turns true it stays true.
- Set `lo` to the smallest sensible answer and `hi` to a value that surely works.
- For the smallest that works use `hi = mid` and `lo = mid + 1`. For the largest that works use `lo = mid` and `hi = mid - 1` with mid rounded up.
- The cost is O(n log m). There are log m rounds and each runs an O(n) check.
- Spot it when a question asks for a minimum or maximum value and checking one guess is easy.

## Related Problems

| # | Problem | Difficulty | Solution |
|---|---|---|---|
| 1 | [Koko Eating Bananas](https://leetcode.com/problems/koko-eating-bananas/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Search/koko-eating-bananas.md) |
| 2 | [Capacity To Ship Packages Within D Days](https://leetcode.com/problems/capacity-to-ship-packages-within-d-days/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Search/capacity-to-ship-packages-within-d-days.md) |
| 3 | [Split Array Largest Sum](https://leetcode.com/problems/split-array-largest-sum/) | Hard | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Search/split-array-largest-sum.md) |
| 4 | [Minimum Number of Days to Make m Bouquets](https://leetcode.com/problems/minimum-number-of-days-to-make-m-bouquets/) | Medium | [Solution](../../DSA%20Practice/00%20-%20Problem%20Solutions/Binary%20Search/minimum-number-of-days-to-make-m-bouquets.md) |
