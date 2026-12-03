# Design Circular Queue

Difficulty: **Intermediate** · Level 2 · 8 min read · Tags: queues · Category: Queues

> Brute force to optimized: a plain dynamic array (O(n) dequeue) versus a circular buffer achieving O(1) for every operation.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-circular-queue  
Code editor: https://algorithmxlr8.io/solve-dsa/design-circular-queue

## 1. Problem Statement

Design a circular queue of fixed capacity k, supporting: enQueue(value) (insert an element, returning false if full), deQueue() (remove the front element, returning false if empty), Front() (get the front element, or -1 if empty), Rear() (get the last element, or -1 if empty), isEmpty(), and isFull().

![](../images/design-circular-queue/1785056432538-853372585.png)

*A fixed-size array, reused circularly via modular arithmetic, avoids the wasted space and shifting costs of a naive growing/shrinking array*

| Aspect | Detail |
|---|---|
| Input | A capacity k, and a sequence of enQueue/deQueue/Front/Rear/isEmpty/isFull calls |
| Output | For each call, its corresponding return value |
| Goal | Support all operations in O(1), using a fixed amount of memory (no resizing) |
| Constraints | 1 <= k <= 1000; 0 <= value <= 1000; at most 3000 calls total to enQueue, deQueue, Front, Rear, isEmpty, and isFull |

---

## 2. Pattern Detection

| Signal in the problem | Pattern it points to |
|---|---|
| A FIXED capacity, with elements entering and leaving from opposite ends | A fixed-size array reused CIRCULARLY (wrapping around via modular arithmetic), rather than a growing/shrinking dynamic array |
| Both enQueue and deQueue must remain O(1) | Tracking just a "head" index and a "count" (rather than shifting elements) avoids any O(n) array-shifting cost |

---

## 3. Understand the Problem

Unlike a general-purpose queue that can grow unboundedly, this queue has a FIXED capacity from the start; the key implementation challenge is reusing the same fixed block of memory efficiently as elements are added and removed, without ever needing to shift existing elements or resize the underlying storage.

> **Analogy: A Circular Parking Garage With a Fixed Number of Spots**
> 
> Imagine a circular parking garage with exactly k numbered spots arranged in a ring. Cars enter at whatever spot comes right after the most recently filled one, and when the earliest-arrived car leaves, the "front" simply advances to the next spot in the ring. Since the garage is circular, the "next" spot after the very LAST one wraps back around to spot 0, letting the same fixed set of spots be reused indefinitely without ever needing to expand the garage.

![](../images/design-circular-queue/1785056435065-780130712.png)

*The tail position is always (head + count) % capacity, letting the array wrap around seamlessly without ever shifting existing elements*

---

## 4. Understand with Examples

### Example: capacity = 3; enQueue(1), enQueue(2), enQueue(3), enQueue(4), Rear(), deQueue(), enQueue(4), Rear()

| Call | State (head, count, data) | Result |
|---|---|---|
| enQueue(1) | head=0, count=1, data=[1,_,_] | true |
| enQueue(2) | head=0, count=2, data=[1,2,_] | true |
| enQueue(3) | head=0, count=3, data=[1,2,3] | true |
| enQueue(4) | Already full (count=3=capacity) | false |
| Rear() | data[(0+3-1)%3] = data[2] = 3 | 3 |
| deQueue() | head=1, count=2, data=[1,2,3] (1 is now logically "gone") | true |
| enQueue(4) | tail=(1+2)%3=0: data[0]=4 (wrapping around, overwriting the old 1). head=1, count=3 | true |
| Rear() | data[(1+3-1)%3] = data[0] = 4 | 4 |

---

## 5. How Should We Think?

Before using a plain dynamic array (which either wastes space with a "hole" at the front after dequeues, or requires expensive shifting to close that hole), notice that tracking just a "head" index and a "count," combined with MODULAR ARITHMETIC to wrap positions around, lets the same fixed block of memory be reused indefinitely.

> 💡 **Building the Intuition**
> 
> Observation 1: A fixed-size array is allocated ONCE, of exactly capacity k, and never resized.  
>   
> Observation 2: Tracking a "head" index (where the current front element sits) and a "count" (how many elements are currently present) is enough to fully describe the queue's state, without needing a separate "tail" index at all.  
>   
> Observation 3: The position for a NEW element (on enQueue) is always (head + count) % capacity: this directly computes the correct next free slot, correctly WRAPPING AROUND past the end of the array back to index 0 when needed.  
>   
> Observation 4: Dequeuing simply advances head by one position (also wrapping around via modulo) and decrements count; the "old" data left behind at the previous head position is simply ignored (it will be correctly overwritten by a FUTURE enQueue once the count cycles back around to that slot).  
>   
> Observation 5: isEmpty and isFull are both simple O(1) comparisons against count, with no need to inspect the array's actual contents at all.

This is the classic circular buffer (ring buffer) technique: a fixed-size array, a head index, and a count, with modular arithmetic handling all the wrap-around logic.

---

## 6. Brute Force Solution

Use a plain dynamic array (list), simply appending on enQueue and removing from the front (an O(n) shift) on deQueue, checking size against capacity for the full/empty conditions.

### Step by step algorithm

- enQueue: if the list's current size is already at capacity, return false; otherwise, append the value and return true.
- deQueue: if the list is empty, return false; otherwise, remove the front element (shifting all remaining elements) and return true.

**python**

```python
class MyCircularQueue:
    def __init__(self, k):
        self.capacity = k
        self.data = []                                                     # a plain list, growing/shrinking like a normal queue

    def en_queue(self, value):
        if len(self.data) >= self.capacity:
            return False
        self.data.append(value)
        return True

    def de_queue(self):
        if not self.data:
            return False
        self.data.pop(0)                                                   # O(n) shift to remove from the front
        return True

    def front(self):
        return self.data[0] if self.data else -1

    def rear(self):
        return self.data[-1] if self.data else -1

    def is_empty(self):
        return len(self.data) == 0

    def is_full(self):
        return len(self.data) == self.capacity


if __name__ == "__main__":
    q = MyCircularQueue(3)
    print(q.en_queue(1))
    print(q.en_queue(2))
    print(q.en_queue(3))
    print(q.en_queue(4))
    print(q.rear())
```

**java**

```java
import java.util.*;

public class Main {
    class MyCircularQueue {
        int capacity;
        List<Integer> data = new ArrayList<>();                                     // a plain list, growing/shrinking like a normal queue

        MyCircularQueue(int k) { capacity = k; }

        boolean enQueue(int value) {
            if (data.size() >= capacity) return false;
            data.add(value);
            return true;
        }

        boolean deQueue() {
            if (data.isEmpty()) return false;
            data.remove(0);                                                              // O(n) shift to remove from the front
            return true;
        }

        int Front() { return data.isEmpty() ? -1 : data.get(0); }
        int Rear() { return data.isEmpty() ? -1 : data.get(data.size() - 1); }
        boolean isEmpty() { return data.isEmpty(); }
        boolean isFull() { return data.size() == capacity; }
    }

    public static void main(String[] args) {
        MyCircularQueue q = new MyCircularQueue(3);
        System.out.println(q.enQueue(1));
        System.out.println(q.enQueue(2));
        System.out.println(q.enQueue(3));
        System.out.println(q.enQueue(4));
        System.out.println(q.Rear());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyCircularQueue {
public:
    int capacity;
    vector<int> data;                                                                    // a plain vector, growing/shrinking like a normal queue

    MyCircularQueue(int k) : capacity(k) {}

    bool enQueue(int value) {
        if ((int)data.size() >= capacity) return false;
        data.push_back(value);
        return true;
    }

    bool deQueue() {
        if (data.empty()) return false;
        data.erase(data.begin());                                                            // O(n) shift to remove from the front
        return true;
    }

    int Front() { return data.empty() ? -1 : data.front(); }
    int Rear() { return data.empty() ? -1 : data.back(); }
    bool isEmpty() { return data.empty(); }
    bool isFull() { return (int)data.size() == capacity; }
};

int main() {
    MyCircularQueue q(3);
    cout << boolalpha << q.enQueue(1) << endl;
    cout << boolalpha << q.enQueue(2) << endl;
    cout << boolalpha << q.enQueue(3) << endl;
    cout << boolalpha << q.enQueue(4) << endl;
    cout << q.Rear() << endl;
    return 0;
}
```

### Why the code is written this way

- A plain list naturally supports append (O(1) amortized) and size checks directly.
- Removing from the FRONT is the expensive part: a plain list requires shifting every remaining element down by one position, costing O(n) per deQueue.

---

## 7. Analyze the Brute Force

Correctly implements every operation's semantics, since a plain list directly and simply tracks the queue's current contents.

> **Time and Space Complexity**
> 
> **Time:** O(1) for enQueue, isEmpty, isFull; O(n) for deQueue (the front-removal shift).  
> **Space:** O(capacity).

**Limitation:** deQueue's O(n) shifting cost is unnecessary; a circular buffer (fixed array + head index + count) achieves O(1) for EVERY operation, by reusing array slots via modular arithmetic instead of shifting.

---

## 8. Optimize the Solution

> 💡 **The Optimization Journey**
> 
> The brute force incurs an O(n) shift on every deQueue. Instead, allocate a FIXED-SIZE array once, and track only a head index and a count. enQueue computes the correct free slot as (head + count) % capacity (wrapping around as needed) and simply writes there, no shifting. deQueue simply advances head by one (also wrapping around) and decrements count, again with no shifting: the "removed" element's old array slot is left as-is, to be naturally overwritten by a future enQueue once the circular buffer cycles back around to it.

Allocate a fixed array of size capacity, plus head = 0 and count = 0. enQueue(value): if full, return false; otherwise, write value to (head + count) % capacity, increment count, return true. deQueue(): if empty, return false; otherwise, advance head = (head + 1) % capacity, decrement count, return true. Front/Rear read data[head] / data[(head + count - 1) % capacity] respectively (or -1 if empty). isEmpty/isFull simply compare count against 0/capacity.

---

## 9. Optimized Solution

Use a fixed-size array with a head index and a count, letting modular arithmetic handle all wrap-around logic without ever shifting elements.

### Dry run for capacity = 3: enQueue(1), enQueue(2), enQueue(3), deQueue(), enQueue(4)

| Call | head | count | data array | Explanation |
|---|---|---|---|---|
| enQueue(1) | 0 | 1 | [1,_,_] | tail=(0+0)%3=0: write 1 at index 0 |
| enQueue(2) | 0 | 2 | [1,2,_] | tail=(0+1)%3=1: write 2 at index 1 |
| enQueue(3) | 0 | 3 | [1,2,3] | tail=(0+2)%3=2: write 3 at index 2 (now full) |
| deQueue() | 1 | 2 | [1,2,3] | head advances to 1 (index 0's old value 1 is now logically gone, though still physically present) |
| enQueue(4) | 1 | 3 | [4,2,3] | tail=(1+2)%3=0: write 4 at index 0, WRAPPING AROUND and overwriting the stale value 1 |

> **Final answer**
> 
> Front() now returns data[head]=data[1]=2, and Rear() returns data[(1+3-1)%3]=data[0]=4, correctly reflecting the current queue contents [2,3,4].

**python**

```python
class MyCircularQueue:
    def __init__(self, k):
        self.capacity = k
        self.data = [0] * k                                                 # a FIXED-SIZE array, reused circularly, never resized
        self.head = 0                                                       # index of the current front element
        self.count = 0                                                      # how many slots are currently occupied

    def en_queue(self, value):
        if self.is_full():
            return False
        tail = (self.head + self.count) % self.capacity                   # the next free slot, wrapping around via modulo
        self.data[tail] = value
        self.count += 1
        return True

    def de_queue(self):
        if self.is_empty():
            return False
        self.head = (self.head + 1) % self.capacity                       # advance the front pointer, wrapping around
        self.count -= 1
        return True

    def front(self):
        return -1 if self.is_empty() else self.data[self.head]

    def rear(self):
        return -1 if self.is_empty() else self.data[(self.head + self.count - 1) % self.capacity]

    def is_empty(self):
        return self.count == 0

    def is_full(self):
        return self.count == self.capacity


if __name__ == "__main__":
    q = MyCircularQueue(3)
    print(q.en_queue(1))
    print(q.en_queue(2))
    print(q.en_queue(3))
    print(q.en_queue(4))
    print(q.rear())
```

**java**

```java
import java.util.*;

public class Main {
    class MyCircularQueue {
        int[] data;
        int capacity;
        int head = 0;                                                                  // index of the current front element
        int count = 0;                                                                 // how many slots are currently occupied

        MyCircularQueue(int k) {
            capacity = k;
            data = new int[k];                                                            // a FIXED-SIZE array, reused circularly, never resized
        }

        boolean enQueue(int value) {
            if (isFull()) return false;
            int tail = (head + count) % capacity;                                          // the next free slot, wrapping around via modulo
            data[tail] = value;
            count++;
            return true;
        }

        boolean deQueue() {
            if (isEmpty()) return false;
            head = (head + 1) % capacity;                                                  // advance the front pointer, wrapping around
            count--;
            return true;
        }

        int Front() { return isEmpty() ? -1 : data[head]; }
        int Rear() { return isEmpty() ? -1 : data[(head + count - 1) % capacity]; }
        boolean isEmpty() { return count == 0; }
        boolean isFull() { return count == capacity; }
    }

    public static void main(String[] args) {
        MyCircularQueue q = new MyCircularQueue(3);
        System.out.println(q.enQueue(1));
        System.out.println(q.enQueue(2));
        System.out.println(q.enQueue(3));
        System.out.println(q.enQueue(4));
        System.out.println(q.Rear());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyCircularQueue {
public:
    vector<int> data;
    int capacity;
    int head = 0;                                                                        // index of the current front element
    int count = 0;                                                                        // how many slots are currently occupied

    MyCircularQueue(int k) : capacity(k) {
        data.resize(k);                                                                       // a FIXED-SIZE array, reused circularly, never resized
    }

    bool enQueue(int value) {
        if (isFull()) return false;
        int tail = (head + count) % capacity;                                                 // the next free slot, wrapping around via modulo
        data[tail] = value;
        count++;
        return true;
    }

    bool deQueue() {
        if (isEmpty()) return false;
        head = (head + 1) % capacity;                                                         // advance the front pointer, wrapping around
        count--;
        return true;
    }

    int Front() { return isEmpty() ? -1 : data[head]; }
    int Rear() { return isEmpty() ? -1 : data[(head + count - 1) % capacity]; }
    bool isEmpty() { return count == 0; }
    bool isFull() { return count == capacity; }
};

int main() {
    MyCircularQueue q(3);
    cout << boolalpha << q.enQueue(1) << endl;
    cout << boolalpha << q.enQueue(2) << endl;
    cout << boolalpha << q.enQueue(3) << endl;
    cout << boolalpha << q.enQueue(4) << endl;
    cout << q.Rear() << endl;
    return 0;
}
```

> **Time and Space Complexity**
> 
> **Time:** O(1) for EVERY operation: enQueue, deQueue, Front, Rear, isEmpty, isFull.  
> **Space:** O(capacity), a single fixed-size array allocated once.

### Why This Works

Tracking head and count together fully and unambiguously describes the queue's current logical contents, REGARDLESS of what "stale" data might still physically remain in array slots that are no longer logically part of the queue (those slots simply get overwritten naturally by future enQueues). The modulo operation in (head + count) % capacity is exactly what makes the array "circular": once the computed index would exceed the array's bounds, it correctly wraps back around to the beginning instead.

| Case | What happens |
|---|---|
| enQueue when not full | Writes to (head + count) % capacity, correctly wrapping around if needed; count increments |
| deQueue when not empty | head advances by one position (wrapping around); count decrements |
| isFull / isEmpty | Simple O(1) comparisons of count against capacity / 0, no array inspection needed |

### Code walkthrough

- The array is allocated to EXACTLY capacity size, once, in the constructor, and is NEVER resized throughout the object's lifetime.
- Rear() computes (head + count - 1) % capacity to correctly find the LAST occupied slot, which (due to wrap-around) might have a SMALLER index than head itself.
- No element is ever explicitly "erased" from the array on deQueue; it simply becomes logically inaccessible (outside the [head, head+count) circular range) until eventually overwritten.

---

## 10. Complexity Comparison

| Approach | Time | Space | Notes |
|---|---|---|---|
| Brute force (plain dynamic array) | O(1) enQueue, O(n) deQueue | O(capacity) | Simple, but front-removal requires shifting every remaining element |
| Optimized (circular buffer: fixed array + head + count) | O(1) for every operation | O(capacity) | Reuses array slots via modular arithmetic, no shifting ever needed |

---

## 11. Key Takeaways

A FIXED-CAPACITY queue is the classic use case for a circular buffer: a fixed-size array reused indefinitely via modular arithmetic (tracking just a head index and a count), completely avoiding the O(n) shifting cost that a naive dynamic-array-based queue would incur on every dequeue.

### Common mistakes

- Forgetting the modulo operation when computing the tail position or advancing head, which would cause an out-of-bounds array access once the buffer wraps around.
- Tracking a separate "tail" index instead of deriving it from head and count, introducing an extra piece of state that must always be kept perfectly consistent (an unnecessary source of bugs).
- Attempting to actually CLEAR a dequeued slot's old value, which is unnecessary work, since it is simply overwritten naturally by a future enQueue.

### Edge cases

| Edge case | Expected behavior |
|---|---|
| capacity = 1 | The queue can hold exactly one element; enQueue/deQueue alternate correctly, always wrapping back to index 0 |
| Front() or Rear() called on an empty queue | Both correctly return -1, per the problem's specification |
| Repeatedly enQueue/deQueue past the array's physical length many times | The modulo arithmetic correctly wraps around indefinitely, reusing the same fixed slots forever |

### Interview tips

- Explicitly naming this as "the circular buffer / ring buffer pattern" and explaining why head+count (not a separate tail) is sufficient state demonstrates recognizing this as a well-known, standard technique.

> **If The Interviewer Says This, Think This**
> 
> "Design a FIXED-CAPACITY queue" points directly to a circular buffer: a fixed-size array with a head index and a count, using modular arithmetic for wrap-around.

### Interview Follow-up Questions

- Why track "count" instead of a separate "tail" index? Because count directly and unambiguously distinguishes a full buffer from an empty one (both of which would otherwise have head == tail with a naive two-index scheme), avoiding an extra edge case entirely.
- How would you extend this to support DYNAMIC resizing (growing the capacity when full, instead of rejecting new elements)? Allocate a new, larger array, and copy the existing elements over in their correct LOGICAL order (starting from head, wrapping around), resetting head to 0 in the new array.
- How is this circular buffer pattern used in real systems? It is the standard technique behind many real-world fixed-size buffers, such as audio/video streaming buffers and network packet queues, where a fixed memory footprint and O(1) operations are essential.

### Pattern Connections

- The foundational circular buffer (ring buffer) pattern, a fundamental data structure technique distinct from the general dynamic-queue simulations used in most other problems in this category.

> **Complexity Summary**
> 
> Brute force: O(1) enQueue, O(n) deQueue; O(capacity) space.  
> Optimized (circular buffer): O(1) for every operation; O(capacity) space.

---

## 12. Final Summary

- **Pattern:** Circular buffer (ring buffer): fixed-size array + head index + count
- **Core Idea:** A fixed-size array is reused indefinitely; the next free slot is always (head + count) % capacity, and dequeuing simply advances head (both wrapping around via modulo), with no shifting ever needed
- **Time:** O(1) for every operation
- **Space:** O(capacity)
- **Most Important Observation:** Tracking head and count together (not a separate tail index) unambiguously distinguishes a full buffer from an empty one
- **Interview Difficulty:** Medium
- **One-line memory trick:** tail = (head+count)%capacity for enQueue; head = (head+1)%capacity for deQueue; count tracks fullness

---

# Practice in the code editor

## Problem

Design your implementation of the circular queue. The circular queue is a linear data structure in which the operations are performed based on FIFO (First In First Out) principle, and the last position is connected back to the first position to make a circle. It is also called "Ring Buffer".

One of the benefits of the circular queue is that we can make use of the spaces in front of the queue. In a normal queue, once the queue becomes full, we cannot insert the next element even if there is a space in front of the queue. But using the circular queue, we can use the space to store new values.

Implement the MyCircularQueue class:
- MyCircularQueue(k) Initializes the object with the size of the queue to be k.
- int Front() Gets the front item from the queue. If the queue is empty, return -1.
- int Rear() Gets the last item from the queue. If the queue is empty, return -1.
- boolean enQueue(int value) Inserts an element into the circular queue. Return true if the operation is successful.
- boolean deQueue() Deletes an element from the circular queue. Return true if the operation is successful.
- boolean isEmpty() Checks whether the circular queue is empty or not.
- boolean isFull() Checks whether the circular queue is full or not.

enQueue returns false and changes nothing when the queue already holds k elements, and deQueue returns false when the queue is empty. You must solve the problem without using the built in queue data structure in your programming language.

Input format: the first line contains two integers k and q, the capacity and the number of operations. Each of the next q lines is one operation: enQueue value, deQueue, Front, Rear, isEmpty, or isFull.

Output format: print the result of every operation on its own line, in order: true or false for enQueue, deQueue, isEmpty and isFull, and the integer for Front and Rear.

## Examples

**Example 1**

```
Input:  k = 3, operations = [enQueue(1), enQueue(2), enQueue(3), enQueue(4), Rear(), isFull(), deQueue(), enQueue(4), Rear()]
Output: [true,true,true,false,3,true,true,true,4]
```

enQueue(1), enQueue(2) and enQueue(3) succeed and fill the queue. enQueue(4) returns false because the queue is full. Rear() returns 3 and isFull() returns true. deQueue() removes 1, which frees the first slot. enQueue(4) now succeeds by wrapping around into that slot, and Rear() returns 4.
**Example 2**

```
Input:  k = 2, operations = [isEmpty(), enQueue(5), Front(), deQueue(), isEmpty()]
Output: [true,true,5,true,true]
```

The queue starts empty, so isEmpty() is true. enQueue(5) succeeds and Front() returns 5. deQueue() removes it, and isEmpty() is true again.

## Constraints

- `1 <= k <= 1000`
- `0 <= value <= 1000`
- `At most 3000 calls will be made to enQueue, deQueue, Front, Rear, isEmpty, and isFull.`

## Hints

<details><summary>Hint 1</summary>

Allocate a fixed-size array of exactly 'capacity', once, in the constructor; never resize it.

</details>

<details><summary>Hint 2</summary>

Track only a head index and a count (not a separate tail index).

</details>

<details><summary>Hint 3</summary>

enQueue writes to (head + count) % capacity; deQueue advances head = (head + 1) % capacity. Both wrap around automatically via the modulo.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int capacity, q;
    cin >> capacity >> q;
    cin.ignore();

    // Write your solution here.
    // Read q operation lines, each starting with one of: enQueue <val>,
    // deQueue, Front, Rear, isEmpty, isFull. Implement a fixed-capacity
    // circular queue: a fixed-size array, a head index, and a count,
    // with the next free slot always (head + count) % capacity
    // (wrapping via modulo, no shifting ever needed). Print one line
    // of output for each call (true/false for booleans, the value for
    // Front/Rear).
    for (int i = 0; i < q; i++) {
        string line;
        getline(cin, line);
        // parse "line" into an operation name and its arguments here
    }

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int capacity = sc.nextInt();
        int q = sc.nextInt();
        sc.nextLine();

        // Write your solution here.
        // Read q operation lines, each starting with one of: enQueue <val>,
        // deQueue, Front, Rear, isEmpty, isFull. Implement a fixed-capacity
        // circular queue: a fixed-size array, a head index, and a count,
        // with the next free slot always (head + count) % capacity
        // (wrapping via modulo, no shifting ever needed). Print one line
        // of output for each call (true/false for booleans, the value for
        // Front/Rear).
        for (int i = 0; i < q; i++) {
            String line = sc.nextLine();
            // parse "line" into an operation name and its arguments here
        }
    }
}

```

**python**

```python
def main():
    capacity, q = map(int, input().split())

    # Write your solution here.
    # Read q operation lines, each starting with one of: enQueue <val>,
    # deQueue, Front, Rear, isEmpty, isFull. Implement a fixed-capacity
    # circular queue: a fixed-size array, a head index, and a count,
    # with the next free slot always (head + count) % capacity
    # (wrapping via modulo, no shifting ever needed). Print one line
    # of output for each call (true/false for booleans, the value for
    # Front/Rear).
    for _ in range(q):
        line = input().split()
        # parse "line" into an operation name and its arguments here


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const [capacity, q] = data[0].split(' ').map(Number);

// Write your solution here.
// Read q operation lines, each starting with one of: enQueue <val>,
// deQueue, Front, Rear, isEmpty, isFull. Implement a fixed-capacity
// circular queue: a fixed-size array, a head index, and a count,
// with the next free slot always (head + count) % capacity
// (wrapping via modulo, no shifting ever needed). Print one line
// of output for each call (true/false for booleans, the value for
// Front/Rear).
for (let i = 0; i < q; i++) {
  const parts = data[1 + i].split(' ');
  // parse "parts" into an operation name and its arguments here
}

```

## Sample test cases

**Test 1**

Input:

```
3 9
enQueue 1
enQueue 2
enQueue 3
enQueue 4
Rear
isFull
deQueue
enQueue 4
Rear
```

Expected output:

```
true
true
true
false
3
true
true
true
4
```
**Test 2**

Input:

```
2 5
isEmpty
enQueue 5
Front
deQueue
isEmpty
```

Expected output:

```
true
true
5
true
true
```

