# Design Circular Deque

Difficulty: **Intermediate** · Level 2 · 10 min read · Tags: Deque, Design, Array · Category: Deque

> Design a fixed-capacity deque supporting O(1) insertion and removal at both ends, using a circular array with a head index and count.

Solution page: https://algorithmxlr8.io/dsa-topic/problem/design-circular-deque  
Code editor: https://algorithmxlr8.io/solve-dsa/design-circular-deque

## 1. Problem Statement

Design a MyCircularDeque class with a fixed capacity k, supporting insertFront(value), insertLast(value), deleteFront(), deleteLast() (each returning true on success, false if the deque is full or empty respectively), getFront(), getRear() (both returning -1 if empty), isEmpty(), and isFull().

![](../images/design-circular-deque/1785060923297-223909859.png)

*A fixed array with a moving head index and a count supports insertion and removal from both ends.*

| Field | Details |
|---|---|
| Constructor | k (fixed maximum capacity) |
| insertFront / insertLast | Insert at the front / rear; false if already full |
| deleteFront / deleteLast | Remove from the front / rear; false if already empty |
| getFront / getRear | Return the front / rear value, or -1 if empty |

---

## 2. Pattern Detection

A fixed-capacity structure supporting O(1) insertion and removal at BOTH ends is the circular buffer pattern extended in two directions: a "head" index moves backward for front insertions and forward for front deletions, while the "tail" position is always computed from head and count, needing no separate tracked variable.

> 💡 **Connection**
> 
> Directly extends Design Circular Queue (front-only removal, rear-only insertion) by allowing insertion and removal at BOTH ends, which is exactly the queue-versus-deque distinction.

---

## 3. Understand the Problem

Picture a circular row of k parking spots. Cars can park or leave from either end of the occupied stretch, and the row wraps around, so a car "beyond" the last spot actually wraps back to spot 0. A head pointer marks where the front car currently is, and the count of occupied spots (rather than a separate tail pointer) determines where the rear car is.

![](../images/design-circular-deque/1785060925236-998214598.png)

*Both ends of the deque can grow or shrink, wrapping around the fixed-size ring.*

- insertFront moves head one step BACKWARD (wrapping with modulo) before writing the new value there.
- insertLast writes at position (head + count) mod capacity, since that is exactly one past the current rear.
- deleteFront moves head one step FORWARD; deleteLast simply decrements count, since the old rear slot does not need to be cleared, only excluded from the logical range.

---

## 4. Understand with Examples

MyCircularDeque(3), then insertLast(1), insertLast(2), insertFront(3), insertFront(4), getRear(), isFull(), deleteLast(), insertFront(4), getFront().

| Call | head | count | data array | Result |
|---|---|---|---|---|
| insertLast(1) | 0 | 1 | [1, _, _] | true |
| insertLast(2) | 0 | 2 | [1, 2, _] | true |
| insertFront(3) | 2 | 3 | [1, 2, 3] | true |
| insertFront(4) | 2 | 3 (unchanged, full) | [1, 2, 3] | false |
| getRear() | - | - | tail = (2+3-1)%3 = 1, data[1] = 2 | 2 |
| isFull() | - | - | count == capacity | true |
| deleteLast() | 2 | 2 | [1, 2, 3] (2 no longer counted) | true |
| insertFront(4) | 1 | 3 | [1, 4, 3] | true |
| getFront() | - | - | data[head] = data[1] = 4 | 4 |

> **Answer**
> 
> Every result matches the official LeetCode example exactly: true, true, true, false, 2, true, true, true, 4.

---

## 5. How Should We Think?

A simple approach uses a built-in doubly linked list or deque data structure, which already supports O(1) insertion and removal at both ends. This is correct and simple but relies on a general-purpose structure rather than demonstrating the underlying circular-buffer mechanics.

Implementing it directly with a fixed array, a head index, and a count demonstrates the same O(1) guarantees without any dynamic allocation: front operations move the head pointer (with modulo wraparound), rear operations use the derived tail position (head + count) mod capacity, and capacity/emptiness checks are simple comparisons against count.

---

## 6. Brute Force Solution

Use a built-in doubly-linked-list-backed deque, checking capacity before each insertion.

**python**

```python
class MyCircularDeque:
    def __init__(self, k):
        self.capacity = k
        self.data = []

    def insert_front(self, value):
        if len(self.data) >= self.capacity:
            return False
        self.data.insert(0, value)
        return True

    def insert_last(self, value):
        if len(self.data) >= self.capacity:
            return False
        self.data.append(value)
        return True

    def delete_front(self):
        if not self.data:
            return False
        self.data.pop(0)
        return True

    def delete_last(self):
        if not self.data:
            return False
        self.data.pop()
        return True

    def get_front(self):
        return self.data[0] if self.data else -1

    def get_rear(self):
        return self.data[-1] if self.data else -1

    def is_empty(self):
        return len(self.data) == 0

    def is_full(self):
        return len(self.data) == self.capacity


if __name__ == "__main__":
    dq = MyCircularDeque(3)
    print(dq.insert_last(1))
    print(dq.insert_last(2))
    print(dq.insert_front(3))
    print(dq.insert_front(4))
    print(dq.get_rear())
    print(dq.is_full())
    print(dq.delete_last())
    print(dq.insert_front(4))
    print(dq.get_front())
```

**java**

```java
import java.util.*;

public class Main {
    static class MyCircularDeque {
        int capacity;
        LinkedList<Integer> data = new LinkedList<>();

        MyCircularDeque(int k) { capacity = k; }

        boolean insertFront(int value) {
            if (data.size() >= capacity) return false;
            data.addFirst(value);
            return true;
        }

        boolean insertLast(int value) {
            if (data.size() >= capacity) return false;
            data.addLast(value);
            return true;
        }

        boolean deleteFront() {
            if (data.isEmpty()) return false;
            data.removeFirst();
            return true;
        }

        boolean deleteLast() {
            if (data.isEmpty()) return false;
            data.removeLast();
            return true;
        }

        int getFront() { return data.isEmpty() ? -1 : data.getFirst(); }
        int getRear() { return data.isEmpty() ? -1 : data.getLast(); }
        boolean isEmpty() { return data.isEmpty(); }
        boolean isFull() { return data.size() == capacity; }
    }

    public static void main(String[] args) {
        MyCircularDeque dq = new MyCircularDeque(3);
        System.out.println(dq.insertLast(1));
        System.out.println(dq.insertLast(2));
        System.out.println(dq.insertFront(3));
        System.out.println(dq.insertFront(4));
        System.out.println(dq.getRear());
        System.out.println(dq.isFull());
        System.out.println(dq.deleteLast());
        System.out.println(dq.insertFront(4));
        System.out.println(dq.getFront());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyCircularDeque {
public:
    int capacity;
    deque<int> data;

    MyCircularDeque(int k) : capacity(k) {}

    bool insertFront(int value) {
        if ((int)data.size() >= capacity) return false;
        data.push_front(value);
        return true;
    }

    bool insertLast(int value) {
        if ((int)data.size() >= capacity) return false;
        data.push_back(value);
        return true;
    }

    bool deleteFront() {
        if (data.empty()) return false;
        data.pop_front();
        return true;
    }

    bool deleteLast() {
        if (data.empty()) return false;
        data.pop_back();
        return true;
    }

    int getFront() { return data.empty() ? -1 : data.front(); }
    int getRear() { return data.empty() ? -1 : data.back(); }
    bool isEmpty() { return data.empty(); }
    bool isFull() { return (int)data.size() == capacity; }
};

int main() {
    MyCircularDeque dq(3);
    cout << boolalpha << dq.insertLast(1) << endl;
    cout << boolalpha << dq.insertLast(2) << endl;
    cout << boolalpha << dq.insertFront(3) << endl;
    cout << boolalpha << dq.insertFront(4) << endl;
    cout << dq.getRear() << endl;
    cout << boolalpha << dq.isFull() << endl;
    cout << boolalpha << dq.deleteLast() << endl;
    cout << boolalpha << dq.insertFront(4) << endl;
    cout << dq.getFront() << endl;
    return 0;
}
```

---

## 7. Analyze the Brute Force

| Metric | Value | Why |
|---|---|---|
| All operations | O(1) | Built-in deque supports O(1) at both ends |
| Space | O(k) | At most k elements stored |

> **Note**
> 
> This is already asymptotically optimal; the value of the array-based version below is demonstrating the circular-buffer mechanics explicitly, useful for interview settings where built-in deques may not be allowed.

---

## 8. Optimize the Solution

Implement the deque directly with a fixed-size array, a head index, and a count. insertFront decrements head (with modulo wraparound) before writing; insertLast writes at the derived tail position; deleteFront increments head; deleteLast simply decrements count. getFront reads data[head], and getRear reads the derived tail position.

- insertFront: head = (head - 1 + capacity) % capacity, then write data[head].
- insertLast: tail = (head + count) % capacity, then write data[tail].
- deleteFront: head = (head + 1) % capacity. deleteLast: just count--, no write needed.

---

## 9. Optimized Solution

**python**

```python
class MyCircularDeque:
    def __init__(self, k):
        self.capacity = k
        self.data = [0] * k
        self.head = 0
        self.count = 0

    def insert_front(self, value):
        if self.count == self.capacity:
            return False
        self.head = (self.head - 1) % self.capacity
        self.data[self.head] = value
        self.count += 1
        return True

    def insert_last(self, value):
        if self.count == self.capacity:
            return False
        tail = (self.head + self.count) % self.capacity
        self.data[tail] = value
        self.count += 1
        return True

    def delete_front(self):
        if self.count == 0:
            return False
        self.head = (self.head + 1) % self.capacity
        self.count -= 1
        return True

    def delete_last(self):
        if self.count == 0:
            return False
        self.count -= 1
        return True

    def get_front(self):
        return self.data[self.head] if self.count else -1

    def get_rear(self):
        if self.count == 0:
            return -1
        tail = (self.head + self.count - 1) % self.capacity
        return self.data[tail]

    def is_empty(self):
        return self.count == 0

    def is_full(self):
        return self.count == self.capacity


if __name__ == "__main__":
    dq = MyCircularDeque(3)
    print(dq.insert_last(1))
    print(dq.insert_last(2))
    print(dq.insert_front(3))
    print(dq.insert_front(4))
    print(dq.get_rear())
    print(dq.is_full())
    print(dq.delete_last())
    print(dq.insert_front(4))
    print(dq.get_front())
```

**java**

```java
import java.util.*;

public class Main {
    static class MyCircularDeque {
        int capacity, head = 0, count = 0;
        int[] data;

        MyCircularDeque(int k) {
            capacity = k;
            data = new int[k];
        }

        boolean insertFront(int value) {
            if (count == capacity) return false;
            head = (head - 1 + capacity) % capacity;
            data[head] = value;
            count++;
            return true;
        }

        boolean insertLast(int value) {
            if (count == capacity) return false;
            int tail = (head + count) % capacity;
            data[tail] = value;
            count++;
            return true;
        }

        boolean deleteFront() {
            if (count == 0) return false;
            head = (head + 1) % capacity;
            count--;
            return true;
        }

        boolean deleteLast() {
            if (count == 0) return false;
            count--;
            return true;
        }

        int getFront() { return count == 0 ? -1 : data[head]; }
        int getRear() {
            if (count == 0) return -1;
            int tail = (head + count - 1) % capacity;
            return data[tail];
        }
        boolean isEmpty() { return count == 0; }
        boolean isFull() { return count == capacity; }
    }

    public static void main(String[] args) {
        MyCircularDeque dq = new MyCircularDeque(3);
        System.out.println(dq.insertLast(1));
        System.out.println(dq.insertLast(2));
        System.out.println(dq.insertFront(3));
        System.out.println(dq.insertFront(4));
        System.out.println(dq.getRear());
        System.out.println(dq.isFull());
        System.out.println(dq.deleteLast());
        System.out.println(dq.insertFront(4));
        System.out.println(dq.getFront());
    }
}
```

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

class MyCircularDeque {
public:
    int capacity, head = 0, count = 0;
    vector<int> data;

    MyCircularDeque(int k) : capacity(k), data(k, 0) {}

    bool insertFront(int value) {
        if (count == capacity) return false;
        head = (head - 1 + capacity) % capacity;
        data[head] = value;
        count++;
        return true;
    }

    bool insertLast(int value) {
        if (count == capacity) return false;
        int tail = (head + count) % capacity;
        data[tail] = value;
        count++;
        return true;
    }

    bool deleteFront() {
        if (count == 0) return false;
        head = (head + 1) % capacity;
        count--;
        return true;
    }

    bool deleteLast() {
        if (count == 0) return false;
        count--;
        return true;
    }

    int getFront() { return count == 0 ? -1 : data[head]; }
    int getRear() {
        if (count == 0) return -1;
        int tail = (head + count - 1) % capacity;
        return data[tail];
    }
    bool isEmpty() { return count == 0; }
    bool isFull() { return count == capacity; }
};

int main() {
    MyCircularDeque dq(3);
    cout << boolalpha << dq.insertLast(1) << endl;
    cout << boolalpha << dq.insertLast(2) << endl;
    cout << boolalpha << dq.insertFront(3) << endl;
    cout << boolalpha << dq.insertFront(4) << endl;
    cout << dq.getRear() << endl;
    cout << boolalpha << dq.isFull() << endl;
    cout << boolalpha << dq.deleteLast() << endl;
    cout << boolalpha << dq.insertFront(4) << endl;
    cout << dq.getFront() << endl;
    return 0;
}
```

---

## 10. Complexity Comparison

| Approach | All operations | Space |
|---|---|---|
| Brute Force, built-in deque | O(1) | O(k) |
| Optimized, fixed array with head/count | O(1) | O(k) |

---

## 11. Key Takeaways

- A circular buffer supports O(1) insertion and removal at BOTH ends by tracking just a head index and a count, deriving the tail position from them.
- Front insertion moves the head BACKWARD (with modulo wraparound); rear deletion needs no index movement at all, just a count decrement.
- This exact pattern generalizes Design Circular Queue to full deque functionality with only a few additional lines.

---

## 12. Final Summary

Design Circular Deque is solved with a fixed-size array, a head index, and a count, deriving the tail position as (head + count) mod capacity. Front operations move the head index with modulo wraparound, while rear operations only need the derived tail position, giving O(1) time for every operation with no dynamic memory allocation.

---

# Practice in the code editor

## Problem

Design your implementation of the circular double ended queue (deque).

Implement the MyCircularDeque class:
- MyCircularDeque(int k) Initializes the deque with a maximum size of k.
- boolean insertFront(int value) Adds an item at the front of Deque. Returns true if the operation is successful, or false otherwise.
- boolean insertLast(int value) Adds an item at the rear of Deque. Returns true if the operation is successful, or false otherwise.
- boolean deleteFront() Deletes an item from the front of Deque. Returns true if the operation is successful, or false otherwise.
- boolean deleteLast() Deletes an item from the rear of Deque. Returns true if the operation is successful, or false otherwise.
- int getFront() Returns the front item from the Deque. Returns -1 if the deque is empty.
- int getRear() Returns the last item from Deque. Returns -1 if the deque is empty.
- boolean isEmpty() Returns true if the deque is empty, or false otherwise.
- boolean isFull() Returns true if the deque is full, or false otherwise.

An insert fails (returns false and changes nothing) when the deque already holds k items, and a delete fails when the deque is empty.

Input format: the first line contains k, the capacity. The second line contains q, the number of operations. Each of the next q lines is one operation: insertFront value, insertLast value, deleteFront, deleteLast, getFront, getRear, isEmpty, or isFull.

Output format: print the result of every operation on its own line, in order: true or false for the boolean operations, and the integer for getFront and getRear.

## Examples

**Example 1**

```
Input:  k = 3, operations = [insertLast(1), insertLast(2), insertFront(3), insertFront(4), getRear(), isFull(), deleteLast(), insertFront(4), getFront()]
Output: [true,true,true,false,2,true,true,true,4]
```

insertLast(1) gives [1], insertLast(2) gives [1, 2], insertFront(3) gives [3, 1, 2]. insertFront(4) returns false because the deque is full. getRear() returns 2 and isFull() returns true. deleteLast() removes 2, leaving [3, 1]. insertFront(4) now succeeds: [4, 3, 1], and getFront() returns 4.
**Example 2**

```
Input:  k = 1, operations = [isEmpty(), deleteFront(), insertFront(9), isEmpty(), getFront(), getRear()]
Output: [true,false,true,false,9,9]
```

The deque starts empty, so isEmpty() is true and deleteFront() fails. insertFront(9) succeeds, isEmpty() becomes false, and the single item 9 is both the front and the rear.

## Constraints

- `1 <= k <= 1000`
- `0 <= value <= 1000`
- `At most 2000 calls will be made to insertFront, insertLast, deleteFront, deleteLast, getFront, getRear, isEmpty, isFull.`

## Hints

<details><summary>Hint 1</summary>

Use a fixed array of size k, a head index, and a count (no separate tail index needed).

</details>

<details><summary>Hint 2</summary>

insertFront decrements head with modulo wraparound before writing; insertLast writes at (head + count) % k.

</details>

<details><summary>Hint 3</summary>

deleteFront increments head with modulo wraparound; deleteLast only needs to decrement count.

</details>


## Starter code

**cpp**

```cpp
#include <bits/stdc++.h>
using namespace std;

int main() {
    int k;
    cin >> k;
    int q;
    cin >> q;

    // Write your solution here.
    // Read q operations: insertFront/insertLast take a value arg;
    // deleteFront/deleteLast/getFront/getRear/isEmpty/isFull take none.
    // Implement with a fixed array of size k, a head index, and a
    // count. Print one line per operation's result (true/false or the
    // returned int).

    return 0;
}

```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int k = sc.nextInt();
        int q = sc.nextInt();

        // Write your solution here.
        // Read q operations: insertFront/insertLast take a value arg;
        // deleteFront/deleteLast/getFront/getRear/isEmpty/isFull take none.
        // Implement with a fixed array of size k, a head index, and a
        // count. Print one line per operation's result (true/false or the
        // returned int).
    }
}

```

**python**

```python
def main():
    k = int(input())
    q = int(input())

    # Write your solution here.
    # Read q operations: insertFront/insertLast take a value arg;
    # deleteFront/deleteLast/getFront/getRear/isEmpty/isFull take none.
    # Implement with a fixed array of size k, a head index, and a
    # count. Print one line per operation's result (true/false or the
    # returned int).


if __name__ == "__main__":
    main()

```

**javascript**

```javascript
const data = require('fs').readFileSync(0, 'utf-8').trim().split('\n');
const k = parseInt(data[0]);
const q = parseInt(data[1]);

// Write your solution here.
// Read q operations: insertFront/insertLast take a value arg;
// deleteFront/deleteLast/getFront/getRear/isEmpty/isFull take none.
// Implement with a fixed array of size k, a head index, and a
// count. Print one line per operation's result (true/false or the
// returned int).

```

## Sample test cases

**Test 1**

Input:

```
3
9
insertLast 1
insertLast 2
insertFront 3
insertFront 4
getRear
isFull
deleteLast
insertFront 4
getFront
```

Expected output:

```
true
true
true
false
2
true
true
true
4
```
**Test 2**

Input:

```
1
6
isEmpty
deleteFront
insertFront 9
isEmpty
getFront
getRear
```

Expected output:

```
true
false
true
false
9
9
```

