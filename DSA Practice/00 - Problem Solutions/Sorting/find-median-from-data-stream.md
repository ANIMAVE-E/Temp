# Find Median from Data Stream

Difficulty: **Advanced** · Level 3 · 9 min read · Tags: Sorting, Heap, Design · Category: Sorting

> Maintain a running median over a growing stream of numbers, using two balanced heaps split at the median.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/find-median-from-data-stream  
Code editor: https://algorithmxlr8.io/solve-dsa/find-median-from-data-stream

## 1. Problem Statement

Design a MedianFinder class supporting addNum(num), which adds a number from a data stream, and findMedian(), which returns the median of all numbers added so far.

![](../images/find-median-from-data-stream/1785095282964-353534277.png)

*Two balanced heaps split the stream into a lower half and an upper half, meeting exactly at the median.*

| Field | Details |
|---|---|
| addNum(num) | Adds a number to the running data stream |
| findMedian() | Returns the median of all numbers added so far |
| Goal | Both operations should be efficient, since the stream can be very long |

---

## 2. Pattern Detection

Maintaining a running median of a growing stream is the classic two-heap pattern: a max-heap holds the smaller half of the numbers, a min-heap holds the larger half, and keeping their sizes within one of each other guarantees the median sits exactly at the boundary between them, readable in O(1).

> 💡 **Connection**
> 
> This two-heap "balanced halves" idea is the same one behind Design Front Middle Back Queue's two-deque split, just using heaps (for value-based ordering) instead of deques (for position-based ordering).

---

## 3. Understand the Problem

Picture a seesaw with two piles: the lower half of all numbers seen so far on one side, the upper half on the other, kept balanced in size (differing by at most one). The median is always readable directly from the boundary: either the top of the larger pile (odd total count) or the average of both piles' tops (even total count).

![](../images/find-median-from-data-stream/1785095284933-709269191.png)

*A balanced split keeps the median exactly at the boundary between the two piles.*

- small (a max-heap) holds the lower half of numbers; large (a min-heap) holds the upper half.
- On adding a number, push it to the appropriate half based on comparison with small's top, then rebalance if one heap grows more than one larger than the other.
- findMedian reads directly from the heap top(s): if small is larger, its top is the median; otherwise, average both tops.

---

## 4. Understand with Examples

addNum(1), addNum(2), findMedian(), addNum(3), findMedian().

| Call | small (max-heap, negated shown as values) | large (min-heap) | Median |
|---|---|---|---|
| addNum(1) | [1] | [] | - |
| addNum(2) | [1] | [2] | - |
| findMedian() | [1] | [2] | 1.5 |
| addNum(3) | [2, 1] | [3] | - |
| findMedian() | [2, 1] | [3] | 2.0 |

> **Answer**
> 
> The medians returned are 1.5 then 2.0, matching the expected output exactly. After adding 3, small holds {1,2} and large holds {3}; since small has one more element, its top (2) is the median.

---

## 5. How Should We Think?

A direct approach stores every number in a list and sorts it fresh every time findMedian is called. This is correct and simple but re-sorts the entire growing list on every single query.

Maintaining two balanced heaps keeps the data always "half-sorted enough" to read the median instantly: addNum only needs O(log n) to insert and possibly rebalance, and findMedian is O(1), since the boundary between the two heaps is always exactly where the median sits.

---

## 6. Brute Force Solution

Store every number in a list. On findMedian, sort a copy of the list and read the middle value(s) directly.

**python**

```python
class MedianFinder:
    def __init__(self):
        self.data = []

    def add_num(self, num):
        self.data.append(num)

    def find_median(self):
        sorted_data = sorted(self.data)
        n = len(sorted_data)
        mid = n // 2
        if n % 2 == 1:
            return float(sorted_data[mid])
        return (sorted_data[mid - 1] + sorted_data[mid]) / 2.0


if __name__ == "__main__":
    mf = MedianFinder()
    mf.add_num(1)
    mf.add_num(2)
    print(mf.find_median())
    mf.add_num(3)
    print(mf.find_median())
```

**java**

```java
import java.util.*;

public class Main {
    static class MedianFinder {
        List<Integer> data = new ArrayList<>();

        void addNum(int num) {
            data.add(num);
        }

        double findMedian() {
            List<Integer> sorted = new ArrayList<>(data);
            Collections.sort(sorted);
            int n = sorted.size();
            int mid = n / 2;
            if (n % 2 == 1) return sorted.get(mid);
            return (sorted.get(mid - 1) + sorted.get(mid)) / 2.0;
        }
    }

    public static void main(String[] args) {
        MedianFinder mf = new MedianFinder();
        mf.addNum(1);
        mf.addNum(2);
        System.out.println(mf.findMedian());
        mf.addNum(3);
        System.out.println(mf.findMedian());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MedianFinder {
public:
    vector<int> data;

    void addNum(int num) {
        data.push_back(num);
    }

    double findMedian() {
        vector<int> sorted = data;
        sort(sorted.begin(), sorted.end());
        int n = sorted.size();
        int mid = n / 2;
        if (n % 2 == 1) return sorted[mid];
        return (sorted[mid - 1] + sorted[mid]) / 2.0;
    }
};

int main() {
    MedianFinder mf;
    mf.addNum(1);
    mf.addNum(2);
    cout << mf.findMedian() << endl;
    mf.addNum(3);
    cout << mf.findMedian() << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| addNum | O(1) | Just appends to the list |
| findMedian | O(n log n) | Sorts the entire stream from scratch every call |
| Space | O(n) | The full list of numbers |

> **Bottleneck**
> 
> Re-sorting the entire stream on every findMedian call is wasteful, especially with many interleaved queries on a long stream.

---

## 8. Optimize the Solution

Maintain two heaps: small (a max-heap) for the lower half, large (a min-heap) for the upper half, kept within one element of each other in size. On addNum, insert into the correct half based on comparison with small's current top, then rebalance if needed by moving one element between heaps. findMedian reads directly from the heap top(s) in O(1).

- addNum: push to small if empty or num <= small's top, else push to large; then rebalance if sizes differ by more than 1.
- Rebalancing moves at most one element between heaps, O(log n).
- findMedian: O(1), reading small's top alone (odd total) or averaging both tops (even total).

---

## 9. Optimized Solution

**python**

```python
import heapq


class MedianFinder:
    def __init__(self):
        self.small = []
        self.large = []

    def add_num(self, num):
        if not self.small or num <= -self.small[0]:
            heapq.heappush(self.small, -num)
        else:
            heapq.heappush(self.large, num)

        if len(self.small) > len(self.large) + 1:
            heapq.heappush(self.large, -heapq.heappop(self.small))
        elif len(self.large) > len(self.small):
            heapq.heappush(self.small, -heapq.heappop(self.large))

    def find_median(self):
        if len(self.small) > len(self.large):
            return float(-self.small[0])
        return (-self.small[0] + self.large[0]) / 2.0


if __name__ == "__main__":
    mf = MedianFinder()
    mf.add_num(1)
    mf.add_num(2)
    print(mf.find_median())
    mf.add_num(3)
    print(mf.find_median())
```

**java**

```java
import java.util.*;

public class Main {
    static class MedianFinder {
        PriorityQueue<Integer> small = new PriorityQueue<>(Collections.reverseOrder());
        PriorityQueue<Integer> large = new PriorityQueue<>();

        void addNum(int num) {
            if (small.isEmpty() || num <= small.peek()) {
                small.add(num);
            } else {
                large.add(num);
            }

            if (small.size() > large.size() + 1) {
                large.add(small.poll());
            } else if (large.size() > small.size()) {
                small.add(large.poll());
            }
        }

        double findMedian() {
            if (small.size() > large.size()) return small.peek();
            return (small.peek() + large.peek()) / 2.0;
        }
    }

    public static void main(String[] args) {
        MedianFinder mf = new MedianFinder();
        mf.addNum(1);
        mf.addNum(2);
        System.out.println(mf.findMedian());
        mf.addNum(3);
        System.out.println(mf.findMedian());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MedianFinder {
public:
    priority_queue<int> small;
    priority_queue<int, vector<int>, greater<int>> large;

    void addNum(int num) {
        if (small.empty() || num <= small.top()) {
            small.push(num);
        } else {
            large.push(num);
        }

        if (small.size() > large.size() + 1) {
            large.push(small.top());
            small.pop();
        } else if (large.size() > small.size()) {
            small.push(large.top());
            large.pop();
        }
    }

    double findMedian() {
        if (small.size() > large.size()) return small.top();
        return (small.top() + large.top()) / 2.0;
    }
};

int main() {
    MedianFinder mf;
    mf.addNum(1);
    mf.addNum(2);
    cout << mf.findMedian() << endl;
    mf.addNum(3);
    cout << mf.findMedian() << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | addNum | findMedian | Space |
|---|---|---|---|
| Brute Force, sort on every query | O(1) | O(n log n) | O(n) |
| Optimized, two balanced heaps | O(log n) | O(1) | O(n) |

---

## 11. Key Takeaways

- A running median over a growing stream is the classic two-balanced-heaps pattern: a max-heap for the lower half, a min-heap for the upper half.
- Keeping heap sizes within one of each other guarantees the median is always readable directly from the heap tops, no scanning needed.
- This structure supports insertion in O(log n) and median queries in O(1), a strong improvement over re-sorting on every query.

---

## 12. Final Summary

Find Median from Data Stream is solved with two balanced heaps, a max-heap for the lower half and a min-heap for the upper half, kept within one element of each other in size. This lets addNum run in O(log n) and findMedian in O(1), since the median always sits exactly at the boundary between the two heaps.

---

# Practice in the code editor

## Problem

The median is the middle value in an ordered integer list. If the size of the list is even, there is no middle value, and the median is the mean of the two middle values.
- For example, for arr = [2,3,4], the median is 3.
- For example, for arr = [2,3], the median is (2 + 3) / 2 = 2.5.

Implement the MedianFinder class:
- addNum(num) adds the integer num from the data stream to the data structure.
- findMedian() returns the median of all elements so far.

Numbers may repeat, and each added copy counts. Since all numbers are integers, the median is always either an integer or an integer plus one half.

Follow up: if all integer numbers from the stream are in the range [0, 100], how would you optimize your solution? If 99% of all integer numbers from the stream are in the range [0, 100], how would you optimize your solution?

Input format: the first line is q, the number of calls. Each of the next q lines is "addNum value" or "findMedian". There is no line for the constructor.

Output format: print one line for each findMedian call and nothing for addNum. Print the median with exactly one digit after the decimal point, for example 2.0 or 1.5.

## Examples

**Example 1**

```
Input:  ["addNum","addNum","findMedian","addNum","findMedian"] with [[1],[2],[],[3],[]]
Output: 1.5
2.0
```

After adding 1 and 2 the list is [1,2] and the median is (1 + 2) / 2 = 1.5. After adding 3 the list is [1,2,3] and the median is 2, printed as 2.0.
**Example 2**

```
Input:  ["addNum","findMedian","addNum","addNum","findMedian"] with [[6],[],[10],[2],[]]
Output: 6.0
6.0
```

With only 6 added the median is 6.0. After adding 10 and 2 the sorted list is [2,6,10], whose middle value is still 6.

## Constraints

- `-10^5 <= num <= 10^5`
- `There will be at least one element in the data structure before calling findMedian`
- `At most 5 * 10^4 calls will be made to addNum and findMedian`

## Hints

<details><summary>Hint 1</summary>

Maintain two heaps: a max-heap for the lower half of numbers, a min-heap for the upper half.

</details>

<details><summary>Hint 2</summary>

Keep the two heaps balanced in size, differing by at most one element.

</details>

<details><summary>Hint 3</summary>

The median is always readable directly from the top of the larger heap, or the average of both tops if they are equal in size.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int q;
    cin >> q;

    // Write your solution here.
    // Read q operations, each "addNum value" or "findMedian". Maintain
    // two heaps: small (max-heap, lower half) and large (min-heap,
    // upper half), kept within 1 element of each other in size. Print
    // one line per findMedian call (as a decimal), nothing for addNum.

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int q = sc.nextInt();

        // Write your solution here.
        // Read q operations, each "addNum value" or "findMedian". Maintain
        // two heaps: small (max-heap, lower half) and large (min-heap,
        // upper half), kept within 1 element of each other in size. Print
        // one line per findMedian call (as a decimal), nothing for addNum.
    }
}

```

**python**

```python
def main():
    q = int(input())

    # Write your solution here.
    # Read q operations, each "addNum value" or "findMedian". Maintain
    # two heaps: small (max-heap, lower half) and large (min-heap,
    # upper half), kept within 1 element of each other in size. Print
    # one line per findMedian call (as a decimal), nothing for addNum.


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const q = parseInt(data[0]);

// Write your solution here.
// Read q operations, each "addNum value" or "findMedian". Maintain
// two heaps: small (max-heap, lower half) and large (min-heap,
// upper half), kept within 1 element of each other in size. Print
// one line per findMedian call (as a decimal), nothing for addNum.

```

## Sample test cases

**Test 1**

Input:

```
5
addNum 1
addNum 2
findMedian
addNum 3
findMedian
```

Expected output:

```
1.5
2.0
```
**Test 2**

Input:

```
5
addNum 6
findMedian
addNum 10
addNum 2
findMedian
```

Expected output:

```
6.0
6.0
```

