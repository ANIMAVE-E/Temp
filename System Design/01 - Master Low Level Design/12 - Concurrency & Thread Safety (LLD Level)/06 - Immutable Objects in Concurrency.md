# Immutable Objects in Concurrency

*Master Low Level Design › Concurrency & Thread Safety (LLD Level)*

Source: https://algorithmxlr8.io/lld/immutable-objects-concurrency

Most concurrency bugs are not caused by threads doing something wrong in isolation. They are caused by two or more threads sharing one piece of mutable state and stepping on each other while updating it.

There is a class of object that sidesteps this entire problem by construction. An object that can never change after it is built simply has nothing for two threads to race over. No matter how many threads read it, at the same instant, from different cores, they all see the exact same value forever.

This lesson is about that idea in a very practical sense, not as a theoretical curiosity. We will look at why shared mutable state is the actual root cause behind most race conditions, how to build a class that is genuinely immutable rather than just accidentally hard to modify, and where this strategy is worth its performance cost and where it is not.

By the end, you should be able to look at a class and tell, with confidence, whether it is thread safe simply by checking whether it can ever change after construction.

> An immutable object cannot have a race condition, because a race condition requires two threads to disagree about a value that is changing, and an immutable object never changes.

---

## 1. Shared Mutable State Is the Root of Almost Every Concurrency Bug

When people describe concurrency bugs, they use words like race condition, data race, or lost update. Underneath all of those names is the same shape of problem.

![Three ingredients, shared state, mutable state, and no synchronization, combining into a race condition that produces an unpredictable result](../images/immutable-objects-concurrency/1783499610440-387117834.png)

#### The three ingredients of a race condition

- State that is shared, meaning more than one thread can see and touch it
- State that is mutable, meaning its value can change after it was created
- No coordination, meaning nothing forces the threads to take turns safely

Remove any one of those three ingredients and the bug disappears. Locks and synchronized blocks attack the third ingredient, coordination. Immutability attacks the second ingredient directly, mutability, and it removes the problem instead of managing it.

#### A concrete way to see the difference

A bank balance that two threads can both read and write is shared and mutable, so it needs coordination. A tax rate constant loaded once at startup is shared but never mutable, so it never needs any coordination at all, no matter how many threads read it.

This is the entire insight behind reaching for immutability first. If the second ingredient is missing, the third one becomes unnecessary, and an entire class of bug simply cannot occur.

> **Why this angle matters**
> 
> Locks are a way to make mutation safe. Immutability is a way to make mutation unnecessary. The second option is strictly simpler when it is available, because there is no coordination logic left to get wrong.

---

## 2. What Actually Makes a Class Immutable

A class is not immutable just because you feel like you will not change it. It is immutable only if the compiler and the runtime make change impossible, for every thread, in every situation.

![Four rules feeding into a genuinely immutable class, all fields final, no setter methods, fully built inside the constructor, and no leaked reference to a mutable field](../images/immutable-objects-concurrency/1783499612380-912926322.png)

#### The four rules

1. Every field is declared final, and assigned exactly once, inside the constructor
2. No method exists that sets a field after construction, no setters of any kind
3. The class itself is final, or otherwise cannot be subtly subclassed into a mutable variant
4. Any field that is itself a mutable type, like a list, a date, or an array, is defensively copied on the way in and on the way out

The first three rules are usually easy to remember. The fourth one is where most so called immutable classes quietly fail, and it deserves its own section next.

---

## 3. The Defensive Copy Problem

Marking a field final only stops you from reassigning the reference. It does not stop anyone from reaching through that reference and mutating the object it points to.

![Two separate leaks, a constructor that stores the caller list directly and a getter that returns the internal field directly, both ending in broken immutability](../images/immutable-objects-concurrency/1783499613864-521406062.png)

#### Where a leak sneaks in

If your constructor stores a reference to a caller supplied list without copying it, the caller still holds their own reference to that same list. They can mutate it after construction, and your supposedly immutable object changes along with it.

#### Where a second leak sneaks in

If a getter returns your internal mutable field directly, any caller of that getter can mutate the object through the returned reference, from any thread, at any time.

| Leak point | What goes wrong | The fix |
|---|---|---|
| Constructor stores caller reference directly | Caller mutates their original object after construction | Copy the mutable input inside the constructor |
| Getter returns internal field directly | Caller mutates the internal state through the returned reference | Return a copy, or an unmodifiable view, from the getter |
| Field is an array | Arrays are always mutable in place, even if final | Clone the array on the way in and on the way out |

> **A useful test**
> 
> Ask yourself, after this object is constructed, is there any reference anywhere in the program, held by anyone, that can be used to change a field. If the answer is yes, the class is not actually immutable, no matter how it looks.

---

## 4. A Mutable Class With a Real Race Condition

The clearest way to see why this matters is to watch a mutable class fail under concurrent access, then fix it by making it immutable instead of by adding locks.

#### The mutable version

Here is an ordinary looking coordinate class with setters. Nothing about it looks dangerous when you read it top to bottom on its own.

**java**

```java
public class Main {
    public static void main(String[] args) {
        MutablePoint point = new MutablePoint(1, 2);
        System.out.println("Start: " + point.describe());
        point.setX(5);
        System.out.println("After setX: " + point.describe());
        point.setY(7);
        System.out.println("After setY: " + point.describe());
        System.out.println("x = " + point.getX() + ", y = " + point.getY());
    }
}

class MutablePoint {
    private int x;
    private int y;

    public MutablePoint(int x, int y) {
        this.x = x;
        this.y = y;
    }

    public int getX() { return x; }
    public int getY() { return y; }

    public void setX(int x) { this.x = x; }
    public void setY(int y) { this.y = y; }

    // A thread reading both fields has no guarantee it sees a
    // consistent pair, another thread may be halfway through an update.
    public String describe() {
        return "(" + x + ", " + y + ")";
    }
}
```

**python**

```python
class MutablePoint:
    def __init__(self, x, y):
        self.x = x
        self.y = y

    def get_x(self):
        return self.x

    def get_y(self):
        return self.y

    def set_x(self, x):
        self.x = x

    def set_y(self, y):
        self.y = y

    def describe(self):
        # A second thread updating x and y between these two reads
        # can hand back a pair that never actually existed together.
        return f"({self.x}, {self.y})"


def main():
    point = MutablePoint(1, 2)
    print("Start: " + point.describe())
    point.set_x(5)
    print("After setX: " + point.describe())
    point.set_y(7)
    print("After setY: " + point.describe())
    print(f"x = {point.get_x()}, y = {point.get_y()}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class MutablePoint {
private:
    int x;
    int y;

public:
    MutablePoint(int x, int y) : x(x), y(y) {}

    int getX() { return x; }
    int getY() { return y; }

    void setX(int newX) { x = newX; }
    void setY(int newY) { y = newY; }

    // A thread reading both fields has no guarantee it sees a
    // consistent pair, another thread may be halfway through an update.
    string describe() {
        return "(" + to_string(x) + ", " + to_string(y) + ")";
    }
};

int main() {
    MutablePoint point(1, 2);
    cout << "Start: " << point.describe() << endl;
    point.setX(5);
    cout << "After setX: " << point.describe() << endl;
    point.setY(7);
    cout << "After setY: " << point.describe() << endl;
    cout << "x = " << point.getX() << ", y = " << point.getY() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        MutablePoint point = new MutablePoint(1, 2);
        Console.WriteLine("Start: " + point.Describe());
        point.SetX(5);
        Console.WriteLine("After setX: " + point.Describe());
        point.SetY(7);
        Console.WriteLine("After setY: " + point.Describe());
        Console.WriteLine("x = " + point.GetX() + ", y = " + point.GetY());
    }
}

class MutablePoint
{
    private int x;
    private int y;

    public MutablePoint(int x, int y)
    {
        this.x = x;
        this.y = y;
    }

    public int GetX() { return x; }
    public int GetY() { return y; }

    public void SetX(int x) { this.x = x; }
    public void SetY(int y) { this.y = y; }

    public string Describe()
    {
        return "(" + x + ", " + y + ")";
    }
}
```

**go**

```go
package main

import "fmt"

type MutablePoint struct {
	x int
	y int
}

func NewMutablePoint(x, y int) *MutablePoint {
	return &MutablePoint{x: x, y: y}
}

func (p *MutablePoint) GetX() int { return p.x }
func (p *MutablePoint) GetY() int { return p.y }

func (p *MutablePoint) SetX(x int) { p.x = x }
func (p *MutablePoint) SetY(y int) { p.y = y }

func (p *MutablePoint) Describe() string {
	return fmt.Sprintf("(%d, %d)", p.x, p.y)
}

func main() {
	point := NewMutablePoint(1, 2)
	fmt.Println("Start: " + point.Describe())
	point.SetX(5)
	fmt.Println("After setX: " + point.Describe())
	point.SetY(7)
	fmt.Println("After setY: " + point.Describe())
	fmt.Printf("x = %d, y = %d\n", point.GetX(), point.GetY())
}
```

#### The bug in action

Now put this object where two threads can reach it at the same time. One thread repeatedly moves the point along a diagonal, another thread repeatedly reads and prints it.

**java**

```java
public class Main {
    static MutablePoint shared = new MutablePoint(0, 0);
    static int inconsistentReads = 0;

    static boolean isOnDiagonal(String snapshot) {
        String[] parts = snapshot.substring(1, snapshot.length() - 1).split(", ");
        return parts[0].equals(parts[1]);
    }

    public static void main(String[] args) throws InterruptedException {
        Runnable mover = () -> {
            for (int i = 0; i < 100_000; i++) {
                shared.setX(i);
                shared.setY(i);
            }
        };

        Runnable reader = () -> {
            for (int i = 0; i < 100_000; i++) {
                String snapshot = shared.describe();
                // Occasionally sees something like (48213, 48200),
                // a pair that never actually existed together on the diagonal.
                if (!isOnDiagonal(snapshot)) {
                    inconsistentReads++;
                }
            }
        };

        Thread moverThread = new Thread(mover);
        Thread readerThread = new Thread(reader);
        moverThread.start();
        readerThread.start();
        moverThread.join();
        readerThread.join();
        System.out.println("Final point: " + shared.describe());

        System.out.println("Replaying one unlucky interleaving:");
        shared = new MutablePoint(0, 0);
        shared.setX(5);
        String snapshot = shared.describe();
        shared.setY(5);
        if (!isOnDiagonal(snapshot)) {
            System.out.println("Inconsistent read: " + snapshot);
        }
        System.out.println("Point after both writes: " + shared.describe());
    }
}

class MutablePoint {
    private int x;
    private int y;

    public MutablePoint(int x, int y) {
        this.x = x;
        this.y = y;
    }

    public int getX() { return x; }
    public int getY() { return y; }

    public void setX(int x) { this.x = x; }
    public void setY(int y) { this.y = y; }

    public String describe() {
        return "(" + x + ", " + y + ")";
    }
}
```

**python**

```python
import threading


class MutablePoint:
    def __init__(self, x, y):
        self.x = x
        self.y = y

    def set_x(self, x):
        self.x = x

    def set_y(self, y):
        self.y = y

    def describe(self):
        return f"({self.x}, {self.y})"


shared = MutablePoint(0, 0)
inconsistent_reads = 0


def is_on_diagonal(snapshot):
    parts = snapshot[1:-1].split(", ")
    return parts[0] == parts[1]


def mover():
    for i in range(100_000):
        shared.set_x(i)
        shared.set_y(i)


def reader():
    global inconsistent_reads
    for i in range(100_000):
        snapshot = shared.describe()
        # Even with the GIL, this interleaving can see an x and y
        # that were never set together, since set_x and set_y are
        # two separate operations with a gap between them.
        if not is_on_diagonal(snapshot):
            inconsistent_reads += 1


def main():
    global shared
    mover_thread = threading.Thread(target=mover)
    reader_thread = threading.Thread(target=reader)
    mover_thread.start()
    reader_thread.start()
    mover_thread.join()
    reader_thread.join()
    print("Final point: " + shared.describe())

    print("Replaying one unlucky interleaving:")
    shared = MutablePoint(0, 0)
    shared.set_x(5)
    snapshot = shared.describe()
    shared.set_y(5)
    if not is_on_diagonal(snapshot):
        print("Inconsistent read: " + snapshot)
    print("Point after both writes: " + shared.describe())


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <thread>
using namespace std;

class MutablePoint {
private:
    int x;
    int y;

public:
    MutablePoint(int x, int y) : x(x), y(y) {}

    int getX() { return x; }
    int getY() { return y; }

    void setX(int newX) { x = newX; }
    void setY(int newY) { y = newY; }

    string describe() {
        return "(" + to_string(x) + ", " + to_string(y) + ")";
    }
};

MutablePoint shared(0, 0);
int inconsistentReads = 0;

bool isOnDiagonal(const string& snapshot) {
    string inner = snapshot.substr(1, snapshot.size() - 2);
    size_t comma = inner.find(", ");
    return inner.substr(0, comma) == inner.substr(comma + 2);
}

void mover() {
    for (int i = 0; i < 100000; i++) {
        shared.setX(i);
        shared.setY(i);
    }
}

void reader() {
    for (int i = 0; i < 100000; i++) {
        string snapshot = shared.describe();
        // Occasionally sees something like (48213, 48200),
        // a pair that never actually existed together on the diagonal.
        if (!isOnDiagonal(snapshot)) {
            inconsistentReads++;
        }
    }
}

int main() {
    thread moverThread(mover);
    thread readerThread(reader);
    moverThread.join();
    readerThread.join();
    cout << "Final point: " << shared.describe() << endl;

    cout << "Replaying one unlucky interleaving:" << endl;
    shared = MutablePoint(0, 0);
    shared.setX(5);
    string snapshot = shared.describe();
    shared.setY(5);
    if (!isOnDiagonal(snapshot)) {
        cout << "Inconsistent read: " << snapshot << endl;
    }
    cout << "Point after both writes: " << shared.describe() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Threading;

public class Program
{
    static MutablePoint shared = new MutablePoint(0, 0);
    static int inconsistentReads = 0;

    static bool IsOnDiagonal(string snapshot)
    {
        string[] parts = snapshot.Substring(1, snapshot.Length - 2).Split(new string[] { ", " }, StringSplitOptions.None);
        return parts[0] == parts[1];
    }

    public static void Main(string[] args)
    {
        ThreadStart mover = () =>
        {
            for (int i = 0; i < 100000; i++)
            {
                shared.SetX(i);
                shared.SetY(i);
            }
        };

        ThreadStart reader = () =>
        {
            for (int i = 0; i < 100000; i++)
            {
                string snapshot = shared.Describe();
                if (!IsOnDiagonal(snapshot))
                {
                    inconsistentReads++;
                }
            }
        };

        Thread moverThread = new Thread(mover);
        Thread readerThread = new Thread(reader);
        moverThread.Start();
        readerThread.Start();
        moverThread.Join();
        readerThread.Join();
        Console.WriteLine("Final point: " + shared.Describe());

        Console.WriteLine("Replaying one unlucky interleaving:");
        shared = new MutablePoint(0, 0);
        shared.SetX(5);
        string replay = shared.Describe();
        shared.SetY(5);
        if (!IsOnDiagonal(replay))
        {
            Console.WriteLine("Inconsistent read: " + replay);
        }
        Console.WriteLine("Point after both writes: " + shared.Describe());
    }
}

class MutablePoint
{
    private int x;
    private int y;

    public MutablePoint(int x, int y)
    {
        this.x = x;
        this.y = y;
    }

    public int GetX() { return x; }
    public int GetY() { return y; }

    public void SetX(int x) { this.x = x; }
    public void SetY(int y) { this.y = y; }

    public string Describe()
    {
        return "(" + x + ", " + y + ")";
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
	"sync"
)

type MutablePoint struct {
	x int
	y int
}

func NewMutablePoint(x, y int) *MutablePoint {
	return &MutablePoint{x: x, y: y}
}

func (p *MutablePoint) GetX() int { return p.x }
func (p *MutablePoint) GetY() int { return p.y }

func (p *MutablePoint) SetX(x int) { p.x = x }
func (p *MutablePoint) SetY(y int) { p.y = y }

func (p *MutablePoint) Describe() string {
	return fmt.Sprintf("(%d, %d)", p.x, p.y)
}

var shared = NewMutablePoint(0, 0)
var inconsistentReads = 0

func isOnDiagonal(snapshot string) bool {
	inner := strings.TrimSuffix(strings.TrimPrefix(snapshot, "("), ")")
	parts := strings.Split(inner, ", ")
	return parts[0] == parts[1]
}

func main() {
	mover := func() {
		for i := 0; i < 100000; i++ {
			shared.SetX(i)
			shared.SetY(i)
		}
	}

	reader := func() {
		for i := 0; i < 100000; i++ {
			snapshot := shared.Describe()
			if !isOnDiagonal(snapshot) {
				inconsistentReads++
			}
		}
	}

	var wg sync.WaitGroup
	wg.Add(2)
	go func() {
		defer wg.Done()
		mover()
	}()
	go func() {
		defer wg.Done()
		reader()
	}()
	wg.Wait()
	fmt.Println("Final point: " + shared.Describe())

	fmt.Println("Replaying one unlucky interleaving:")
	shared = NewMutablePoint(0, 0)
	shared.SetX(5)
	snapshot := shared.Describe()
	shared.SetY(5)
	if !isOnDiagonal(snapshot) {
		fmt.Println("Inconsistent read: " + snapshot)
	}
	fmt.Println("Point after both writes: " + shared.Describe())
}
```

> 🧪 **What actually happens**
> 
> The reader thread can call describe partway through the mover thread updating x and setting y. It reads a fresh x and a stale y, or vice versa, and hands back a coordinate pair that was never a real position the point ever held. No exception is thrown. No error is logged. The bug just quietly corrupts data.

---

## 5. The Same Class Made Properly Immutable

Now build the same idea again, but this time with every field final, no setters at all, and a method that returns a new object instead of mutating the existing one.

**java**

```java
public class Main {
    public static void main(String[] args) {
        ImmutablePoint start = new ImmutablePoint(0, 0);
        ImmutablePoint moved = start.moveTo(3, 3);
        System.out.println("Start: " + start.describe());
        System.out.println("Moved: " + moved.describe());
        System.out.println("Start after move: " + start.describe());
        System.out.println("Same object: " + (start == moved));
    }
}

final class ImmutablePoint {
    private final int x;
    private final int y;

    public ImmutablePoint(int x, int y) {
        this.x = x;
        this.y = y;
    }

    public int getX() { return x; }
    public int getY() { return y; }

    // Instead of mutating this object, hand back a brand new one.
    public ImmutablePoint moveTo(int newX, int newY) {
        return new ImmutablePoint(newX, newY);
    }

    public String describe() {
        // x and y can never disagree with each other, they were
        // fixed together at construction and can never change again.
        return "(" + x + ", " + y + ")";
    }
}
```

**python**

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class ImmutablePoint:
    x: int
    y: int

    def move_to(self, new_x, new_y):
        # Return a new instance, the original is never touched again.
        return ImmutablePoint(new_x, new_y)

    def describe(self):
        return f"({self.x}, {self.y})"


def main():
    start = ImmutablePoint(0, 0)
    moved = start.move_to(3, 3)
    print("Start: " + start.describe())
    print("Moved: " + moved.describe())
    print("Start after move: " + start.describe())
    print("Same object: " + str(start is moved).lower())


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class ImmutablePoint {
private:
    const int x;
    const int y;

public:
    ImmutablePoint(int x, int y) : x(x), y(y) {}

    int getX() const { return x; }
    int getY() const { return y; }

    // Instead of mutating this object, hand back a brand new one.
    ImmutablePoint moveTo(int newX, int newY) const {
        return ImmutablePoint(newX, newY);
    }

    string describe() const {
        // x and y can never disagree with each other, they were
        // fixed together at construction and can never change again.
        return "(" + to_string(x) + ", " + to_string(y) + ")";
    }
};

int main() {
    ImmutablePoint start(0, 0);
    ImmutablePoint moved = start.moveTo(3, 3);
    cout << "Start: " << start.describe() << endl;
    cout << "Moved: " << moved.describe() << endl;
    cout << "Start after move: " << start.describe() << endl;
    cout << "Same object: " << (&start == &moved ? "true" : "false") << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        ImmutablePoint start = new ImmutablePoint(0, 0);
        ImmutablePoint moved = start.MoveTo(3, 3);
        Console.WriteLine("Start: " + start.Describe());
        Console.WriteLine("Moved: " + moved.Describe());
        Console.WriteLine("Start after move: " + start.Describe());
        Console.WriteLine("Same object: " + (ReferenceEquals(start, moved) ? "true" : "false"));
    }
}

sealed class ImmutablePoint
{
    private readonly int x;
    private readonly int y;

    public ImmutablePoint(int x, int y)
    {
        this.x = x;
        this.y = y;
    }

    public int GetX() { return x; }
    public int GetY() { return y; }

    public ImmutablePoint MoveTo(int newX, int newY)
    {
        return new ImmutablePoint(newX, newY);
    }

    public string Describe()
    {
        return "(" + x + ", " + y + ")";
    }
}
```

**go**

```go
package main

import "fmt"

type ImmutablePoint struct {
	x int
	y int
}

func NewImmutablePoint(x, y int) *ImmutablePoint {
	return &ImmutablePoint{x: x, y: y}
}

func (p *ImmutablePoint) GetX() int { return p.x }
func (p *ImmutablePoint) GetY() int { return p.y }

func (p *ImmutablePoint) MoveTo(newX, newY int) *ImmutablePoint {
	return NewImmutablePoint(newX, newY)
}

func (p *ImmutablePoint) Describe() string {
	return fmt.Sprintf("(%d, %d)", p.x, p.y)
}

func main() {
	start := NewImmutablePoint(0, 0)
	moved := start.MoveTo(3, 3)
	fmt.Println("Start: " + start.Describe())
	fmt.Println("Moved: " + moved.Describe())
	fmt.Println("Start after move: " + start.Describe())
	fmt.Printf("Same object: %t\n", start == moved)
}
```

Notice what disappeared compared to the mutable version. There is no setX, no setY, no window between two separate writes for a reader to catch mid update. The object is either the old point or the new point, and there is nothing in between for a reader to observe.

---

## 6. Proving the Immutable Version Cannot Be Corrupted

Run the exact same two threads against the immutable version, one thread repeatedly building new points along the diagonal and swapping a shared reference, another repeatedly reading whatever the current reference points to.

**java**

```java
public class Main {
    static volatile ImmutablePoint shared = new ImmutablePoint(0, 0);

    static boolean isOnDiagonal(String snapshot) {
        String[] parts = snapshot.substring(1, snapshot.length() - 1).split(", ");
        return parts[0].equals(parts[1]);
    }

    public static void main(String[] args) throws InterruptedException {
        Runnable mover = () -> {
            for (int i = 0; i < 100_000; i++) {
                shared = shared.moveTo(i, i);
            }
        };

        Runnable reader = () -> {
            for (int i = 0; i < 100_000; i++) {
                ImmutablePoint snapshot = shared;
                String s = snapshot.describe();
                // Every single read is guaranteed to be a coordinate pair
                // that genuinely existed together, because the object itself
                // never changes after it is built, only the reference swaps.
                if (!isOnDiagonal(s)) {
                    throw new IllegalStateException("impossible: " + s);
                }
            }
        };

        Thread moverThread = new Thread(mover);
        Thread readerThread = new Thread(reader);
        moverThread.start();
        readerThread.start();
        moverThread.join();
        readerThread.join();
        System.out.println("Reader finished, every snapshot was on the diagonal");
        System.out.println("Final point: " + shared.describe());
    }
}

final class ImmutablePoint {
    private final int x;
    private final int y;

    public ImmutablePoint(int x, int y) {
        this.x = x;
        this.y = y;
    }

    public int getX() { return x; }
    public int getY() { return y; }

    public ImmutablePoint moveTo(int newX, int newY) {
        return new ImmutablePoint(newX, newY);
    }

    public String describe() {
        return "(" + x + ", " + y + ")";
    }
}
```

**python**

```python
import threading
from dataclasses import dataclass


@dataclass(frozen=True)
class ImmutablePoint:
    x: int
    y: int

    def move_to(self, new_x, new_y):
        return ImmutablePoint(new_x, new_y)

    def describe(self):
        return f"({self.x}, {self.y})"


shared = ImmutablePoint(0, 0)


def is_on_diagonal(snapshot):
    parts = snapshot[1:-1].split(", ")
    return parts[0] == parts[1]


def mover():
    global shared
    for i in range(100_000):
        shared = shared.move_to(i, i)


def reader():
    for i in range(100_000):
        snapshot = shared
        s = snapshot.describe()
        # snapshot is a fully built, frozen object the instant it is
        # assigned, so describe on it can never see a half updated pair.
        if not is_on_diagonal(s):
            raise RuntimeError("impossible: " + s)


def main():
    mover_thread = threading.Thread(target=mover)
    reader_thread = threading.Thread(target=reader)
    mover_thread.start()
    reader_thread.start()
    mover_thread.join()
    reader_thread.join()
    print("Reader finished, every snapshot was on the diagonal")
    print("Final point: " + shared.describe())


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
#include <thread>
#include <stdexcept>
using namespace std;

class ImmutablePoint {
private:
    const int x;
    const int y;

public:
    ImmutablePoint(int x, int y) : x(x), y(y) {}

    int getX() const { return x; }
    int getY() const { return y; }

    ImmutablePoint moveTo(int newX, int newY) const {
        return ImmutablePoint(newX, newY);
    }

    string describe() const {
        return "(" + to_string(x) + ", " + to_string(y) + ")";
    }
};

shared_ptr<ImmutablePoint> shared = make_shared<ImmutablePoint>(0, 0);

bool isOnDiagonal(const string& snapshot) {
    string inner = snapshot.substr(1, snapshot.size() - 2);
    size_t comma = inner.find(", ");
    return inner.substr(0, comma) == inner.substr(comma + 2);
}

void mover() {
    for (int i = 0; i < 100000; i++) {
        shared_ptr<ImmutablePoint> current = atomic_load(&shared);
        atomic_store(&shared, make_shared<ImmutablePoint>(current->moveTo(i, i)));
    }
}

void reader() {
    for (int i = 0; i < 100000; i++) {
        shared_ptr<ImmutablePoint> snapshot = atomic_load(&shared);
        string s = snapshot->describe();
        // Every single read is guaranteed to be a coordinate pair
        // that genuinely existed together, because the object itself
        // never changes after it is built, only the pointer swaps.
        if (!isOnDiagonal(s)) {
            throw runtime_error("impossible: " + s);
        }
    }
}

int main() {
    thread moverThread(mover);
    thread readerThread(reader);
    moverThread.join();
    readerThread.join();
    cout << "Reader finished, every snapshot was on the diagonal" << endl;
    cout << "Final point: " << atomic_load(&shared)->describe() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Threading;

public class Program
{
    static volatile ImmutablePoint shared = new ImmutablePoint(0, 0);

    static bool IsOnDiagonal(string snapshot)
    {
        string[] parts = snapshot.Substring(1, snapshot.Length - 2).Split(new string[] { ", " }, StringSplitOptions.None);
        return parts[0] == parts[1];
    }

    public static void Main(string[] args)
    {
        ThreadStart mover = () =>
        {
            for (int i = 0; i < 100000; i++)
            {
                shared = shared.MoveTo(i, i);
            }
        };

        ThreadStart reader = () =>
        {
            for (int i = 0; i < 100000; i++)
            {
                ImmutablePoint snapshot = shared;
                string s = snapshot.Describe();
                if (!IsOnDiagonal(s))
                {
                    throw new InvalidOperationException("impossible: " + s);
                }
            }
        };

        Thread moverThread = new Thread(mover);
        Thread readerThread = new Thread(reader);
        moverThread.Start();
        readerThread.Start();
        moverThread.Join();
        readerThread.Join();
        Console.WriteLine("Reader finished, every snapshot was on the diagonal");
        Console.WriteLine("Final point: " + shared.Describe());
    }
}

sealed class ImmutablePoint
{
    private readonly int x;
    private readonly int y;

    public ImmutablePoint(int x, int y)
    {
        this.x = x;
        this.y = y;
    }

    public int GetX() { return x; }
    public int GetY() { return y; }

    public ImmutablePoint MoveTo(int newX, int newY)
    {
        return new ImmutablePoint(newX, newY);
    }

    public string Describe()
    {
        return "(" + x + ", " + y + ")";
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
	"sync"
	"sync/atomic"
)

type ImmutablePoint struct {
	x int
	y int
}

func NewImmutablePoint(x, y int) *ImmutablePoint {
	return &ImmutablePoint{x: x, y: y}
}

func (p *ImmutablePoint) GetX() int { return p.x }
func (p *ImmutablePoint) GetY() int { return p.y }

func (p *ImmutablePoint) MoveTo(newX, newY int) *ImmutablePoint {
	return NewImmutablePoint(newX, newY)
}

func (p *ImmutablePoint) Describe() string {
	return fmt.Sprintf("(%d, %d)", p.x, p.y)
}

var shared atomic.Value

func isOnDiagonal(snapshot string) bool {
	inner := strings.TrimSuffix(strings.TrimPrefix(snapshot, "("), ")")
	parts := strings.Split(inner, ", ")
	return parts[0] == parts[1]
}

func main() {
	shared.Store(NewImmutablePoint(0, 0))

	mover := func() {
		for i := 0; i < 100000; i++ {
			current := shared.Load().(*ImmutablePoint)
			shared.Store(current.MoveTo(i, i))
		}
	}

	reader := func() {
		for i := 0; i < 100000; i++ {
			snapshot := shared.Load().(*ImmutablePoint)
			s := snapshot.Describe()
			if !isOnDiagonal(s) {
				panic("impossible: " + s)
			}
		}
	}

	var wg sync.WaitGroup
	wg.Add(2)
	go func() {
		defer wg.Done()
		mover()
	}()
	go func() {
		defer wg.Done()
		reader()
	}()
	wg.Wait()
	fmt.Println("Reader finished, every snapshot was on the diagonal")
	fmt.Println("Final point: " + shared.Load().(*ImmutablePoint).Describe())
}
```

The reference itself can still be swapped out from under the reader, that part is unavoidable whenever state changes over time. But the object each swap points to is always a complete, internally consistent point. There is no in between state for any thread to ever observe, because the object was fully built before any other thread could see it at all.

> **What changed and what did not**
> 
> Both versions still have state that changes over time, the position genuinely moves in both examples. The difference is that the mutable version changes an existing object in place, exposing a half updated state to other threads, while the immutable version always swaps in a brand new, fully formed object.

---

## 7. Defensive Copies for Fields That Are Themselves Mutable

Coordinates are simple because ints cannot be mutated in place. Most real classes are not that lucky, they hold lists, maps, dates, or other objects that are mutable by nature.

![Constructor copies the caller supplied list in, stores it as a private internal list, and the getter copies it back out so the caller only ever holds an independent list](../images/immutable-objects-concurrency/1783499615645-695626601.png)

#### An immutable class wrapping a mutable field

**java**

```java
import java.util.Collections;
import java.util.List;
import java.util.ArrayList;

public class Main {
    public static void main(String[] args) {
        List<String> callerItems = new ArrayList<>();
        callerItems.add("book");
        callerItems.add("pen");

        ImmutableOrder order = new ImmutableOrder("A1", callerItems);
        System.out.println("Order " + order.getOrderId() + " items: " + order.getItems());

        callerItems.add("lamp");
        System.out.println("Caller list now: " + callerItems);
        System.out.println("Order " + order.getOrderId() + " items: " + order.getItems());
    }
}

final class ImmutableOrder {
    private final String orderId;
    private final List<String> items;

    public ImmutableOrder(String orderId, List<String> items) {
        this.orderId = orderId;
        // Defensive copy on the way in, the caller's list can now
        // change freely without affecting this object.
        this.items = Collections.unmodifiableList(new ArrayList<>(items));
    }

    public String getOrderId() { return orderId; }

    public List<String> getItems() {
        // Already unmodifiable, safe to hand out directly.
        return items;
    }
}
```

**python**

```python
class ImmutableOrder:
    def __init__(self, order_id, items):
        self._order_id = order_id
        # Defensive copy on the way in, stored as an immutable tuple.
        self._items = tuple(items)

    @property
    def order_id(self):
        return self._order_id

    @property
    def items(self):
        # A tuple is already immutable, safe to hand out directly.
        return self._items


def show(items):
    return "[" + ", ".join(items) + "]"


def main():
    caller_items = ["book", "pen"]

    order = ImmutableOrder("A1", caller_items)
    print("Order " + order.order_id + " items: " + show(order.items))

    caller_items.append("lamp")
    print("Caller list now: " + show(caller_items))
    print("Order " + order.order_id + " items: " + show(order.items))


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
using namespace std;

class ImmutableOrder {
private:
    const string orderId;
    const vector<string> items;

public:
    ImmutableOrder(const string& orderId, const vector<string>& items)
        // Defensive copy on the way in, the caller's vector can now
        // change freely without affecting this object.
        : orderId(orderId), items(items) {}

    string getOrderId() const { return orderId; }

    vector<string> getItems() const {
        // vector has no built-in immutable wrapper, so a copy is
        // returned here to keep the caller from mutating our internals.
        return items;
    }
};

string show(const vector<string>& items) {
    string result = "[";
    for (size_t i = 0; i < items.size(); i++) {
        if (i > 0) {
            result += ", ";
        }
        result += items[i];
    }
    return result + "]";
}

int main() {
    vector<string> callerItems;
    callerItems.push_back("book");
    callerItems.push_back("pen");

    ImmutableOrder order("A1", callerItems);
    cout << "Order " << order.getOrderId() << " items: " << show(order.getItems()) << endl;

    callerItems.push_back("lamp");
    cout << "Caller list now: " << show(callerItems) << endl;
    cout << "Order " << order.getOrderId() << " items: " << show(order.getItems()) << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;

public class Program
{
    static string Show(IList<string> items)
    {
        return "[" + string.Join(", ", items) + "]";
    }

    public static void Main(string[] args)
    {
        List<string> callerItems = new List<string>();
        callerItems.Add("book");
        callerItems.Add("pen");

        ImmutableOrder order = new ImmutableOrder("A1", callerItems);
        Console.WriteLine("Order " + order.GetOrderId() + " items: " + Show(order.GetItems()));

        callerItems.Add("lamp");
        Console.WriteLine("Caller list now: " + Show(callerItems));
        Console.WriteLine("Order " + order.GetOrderId() + " items: " + Show(order.GetItems()));
    }
}

sealed class ImmutableOrder
{
    private readonly string orderId;
    private readonly ReadOnlyCollection<string> items;

    public ImmutableOrder(string orderId, List<string> items)
    {
        this.orderId = orderId;
        this.items = new List<string>(items).AsReadOnly();
    }

    public string GetOrderId() { return orderId; }

    public IList<string> GetItems()
    {
        return items;
    }
}
```

**go**

```go
package main

import (
	"fmt"
	"strings"
)

type ImmutableOrder struct {
	orderID string
	items   []string
}

func NewImmutableOrder(orderID string, items []string) *ImmutableOrder {
	copied := make([]string, len(items))
	copy(copied, items)
	return &ImmutableOrder{orderID: orderID, items: copied}
}

func (o *ImmutableOrder) GetOrderID() string { return o.orderID }

func (o *ImmutableOrder) GetItems() []string {
	copied := make([]string, len(o.items))
	copy(copied, o.items)
	return copied
}

func show(items []string) string {
	return "[" + strings.Join(items, ", ") + "]"
}

func main() {
	callerItems := []string{"book", "pen"}

	order := NewImmutableOrder("A1", callerItems)
	fmt.Println("Order " + order.GetOrderID() + " items: " + show(order.GetItems()))

	callerItems = append(callerItems, "lamp")
	fmt.Println("Caller list now: " + show(callerItems))
	fmt.Println("Order " + order.GetOrderID() + " items: " + show(order.GetItems()))
}
```

Two copies matter here, not one. The constructor copies the caller supplied list so later changes to their list do not leak in, and the getter either returns an already unmodifiable view or a fresh copy so callers cannot mutate the internal state on the way out.

---

## 8. The Performance Tradeoff of Immutability

Immutability is not free. Every logical change now allocates a brand new object instead of updating a field in place, and that has a real cost in allocation pressure and garbage collection work.

#### Where the cost shows up

- A small object like a point or a money value is cheap to reallocate constantly, the cost is close to negligible
- A large collection rebuilt on every single element change can become genuinely expensive if done naively
- Persistent, structure sharing data structures exist specifically to make large immutable collections cheap to update, by reusing most of the old structure instead of copying it all

**✅ Pros**

- Impossible to have a race condition on the object itself, nothing to synchronize
- Safe to share freely across threads, caches, and callers without any copying
- Easier to reason about, an immutable object is always in whatever state it started in
- No defensive copying needed for callers, since it can never change under them either

**❌ Cons**

- Every change allocates a new object, increasing garbage collector work
- Naive immutable updates to large collections can be slow without structure sharing
- Can feel unnatural for objects that genuinely represent something that changes very often, like a live counter

In practice, the allocation cost of immutability is usually far cheaper than people assume, and it is almost always cheaper than the cost of debugging a race condition that only shows up under production load.

---

## 9. Where Immutability Is Not Practical

Immutability is not a universal answer. Some state genuinely needs to be updated in place, often for performance reasons, and forcing it to be immutable would fight the problem rather than solve it.

| Situation | Why immutability struggles here | What is used instead |
|---|---|---|
| A counter incremented millions of times per second | Allocating a new object per increment is wasteful | Atomic variables or synchronized mutation |
| A large in memory cache updated frequently | Copying the whole structure per update is too slow without sharing | Concurrent hash maps or persistent structures |
| A connection or file handle representing a live resource | The resource itself is inherently stateful, not a value | Careful lifecycle management with explicit synchronization |
| A UI widget tree that must reflect live user input | Immutable replacement of the whole tree per keystroke can be costly | Localized mutable state with clear ownership |

> **The real question to ask**
> 
> Is this thing a value, something that represents a fixed fact like a date or an amount, or is it an identity, something that represents an ongoing, changing process. Values make excellent immutable objects. Identities usually do not.

---

## 10. Immutable References Versus Immutable Objects

It helps to separate two different ideas that get blurred together, whether a variable can be reassigned, and whether the object that variable points to can be internally changed.

#### Two independent axes

- A final or const reference stops reassignment of the variable itself, it says nothing about the object it points to
- An immutable object stops internal changes to the object, regardless of how many variables point to it
- True thread safety through immutability requires the object to be immutable, a final reference to a mutable object is not enough

A final field holding a mutable ArrayList is a common trap. The reference cannot be reassigned, which feels safe, but any thread with access can still call add or remove on that same list, and the underlying race condition is completely untouched.

---

![Two threads safely reading one immutable point on the left, versus two threads corrupting a shared mutable point on the right](../images/immutable-objects-concurrency/1783494926112-48555668.png)

---

## 11. A Second Worked Example, Immutable Money

Coordinates make the bug easy to see, but the same pattern shows up constantly with money, and getting it wrong there is a lot more expensive.

![Mutable money where both threads read the same balance and write their own update so one deposit is silently lost, versus immutable money where each deposit builds a new object and the winning thread swaps the shared reference](../images/immutable-objects-concurrency/1783499617838-800148843.png)

#### A mutable money class with a hidden bug

A mutable balance that supports deposit and withdraw looks completely ordinary, right up until two threads call those methods on the same account at the same time.

**java**

```java
public class Main {
    public static void main(String[] args) {
        MutableBalance balance = new MutableBalance(1000);
        System.out.println("Start: " + balance.getCents());
        balance.deposit(500);
        System.out.println("After deposit of 500: " + balance.getCents());
        balance.withdraw(200);
        System.out.println("After withdraw of 200: " + balance.getCents());
    }
}

class MutableBalance {
    private long cents;

    public MutableBalance(long cents) { this.cents = cents; }

    public void deposit(long amount) {
        // read, add, write, three separate steps another thread can interleave with
        long current = cents;
        cents = current + amount;
    }

    public void withdraw(long amount) {
        long current = cents;
        cents = current - amount;
    }

    public long getCents() { return cents; }
}
```

**python**

```python
class MutableBalance:
    def __init__(self, cents):
        self.cents = cents

    def deposit(self, amount):
        current = self.cents
        self.cents = current + amount

    def withdraw(self, amount):
        current = self.cents
        self.cents = current - amount

    def get_cents(self):
        return self.cents


def main():
    balance = MutableBalance(1000)
    print(f"Start: {balance.get_cents()}")
    balance.deposit(500)
    print(f"After deposit of 500: {balance.get_cents()}")
    balance.withdraw(200)
    print(f"After withdraw of 200: {balance.get_cents()}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
using namespace std;

class MutableBalance {
private:
    long cents;

public:
    MutableBalance(long cents) : cents(cents) {}

    void deposit(long amount) {
        // read, add, write, three separate steps another thread can interleave with
        long current = cents;
        cents = current + amount;
    }

    void withdraw(long amount) {
        long current = cents;
        cents = current - amount;
    }

    long getCents() { return cents; }
};

int main() {
    MutableBalance balance(1000);
    cout << "Start: " << balance.getCents() << endl;
    balance.deposit(500);
    cout << "After deposit of 500: " << balance.getCents() << endl;
    balance.withdraw(200);
    cout << "After withdraw of 200: " << balance.getCents() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        MutableBalance balance = new MutableBalance(1000);
        Console.WriteLine("Start: " + balance.GetCents());
        balance.Deposit(500);
        Console.WriteLine("After deposit of 500: " + balance.GetCents());
        balance.Withdraw(200);
        Console.WriteLine("After withdraw of 200: " + balance.GetCents());
    }
}

class MutableBalance
{
    private long cents;

    public MutableBalance(long cents) { this.cents = cents; }

    public void Deposit(long amount)
    {
        long current = cents;
        cents = current + amount;
    }

    public void Withdraw(long amount)
    {
        long current = cents;
        cents = current - amount;
    }

    public long GetCents() { return cents; }
}
```

**go**

```go
package main

import "fmt"

type MutableBalance struct {
	cents int64
}

func NewMutableBalance(cents int64) *MutableBalance {
	return &MutableBalance{cents: cents}
}

func (b *MutableBalance) Deposit(amount int64) {
	current := b.cents
	b.cents = current + amount
}

func (b *MutableBalance) Withdraw(amount int64) {
	current := b.cents
	b.cents = current - amount
}

func (b *MutableBalance) GetCents() int64 { return b.cents }

func main() {
	balance := NewMutableBalance(1000)
	fmt.Printf("Start: %d\n", balance.GetCents())
	balance.Deposit(500)
	fmt.Printf("After deposit of 500: %d\n", balance.GetCents())
	balance.Withdraw(200)
	fmt.Printf("After withdraw of 200: %d\n", balance.GetCents())
}
```

When two deposits run at nearly the same moment, both threads can read the same starting value before either write lands, and one of the two deposits is silently lost. The account ends up short, with no error anywhere in the logs.

#### The immutable equivalent

An immutable Money object never gets updated in place. Every operation returns a brand new, fully formed Money value, so there is no read, modify, write gap for another thread to land inside.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Money start = new Money(1000);
        Money afterDeposit = start.plus(new Money(500));
        Money afterWithdraw = afterDeposit.minus(new Money(200));
        System.out.println("Start: " + start.getCents());
        System.out.println("After deposit of 500: " + afterDeposit.getCents());
        System.out.println("After withdraw of 200: " + afterWithdraw.getCents());
        System.out.println("Start is still: " + start.getCents());
    }
}

final class Money {
    private final long cents;

    public Money(long cents) { this.cents = cents; }

    public Money plus(Money other) {
        return new Money(this.cents + other.cents);
    }

    public Money minus(Money other) {
        return new Money(this.cents - other.cents);
    }

    public long getCents() { return cents; }
}
```

**python**

```python
from dataclasses import dataclass


@dataclass(frozen=True)
class Money:
    cents: int

    def plus(self, other):
        return Money(self.cents + other.cents)

    def minus(self, other):
        return Money(self.cents - other.cents)

    def get_cents(self):
        return self.cents


def main():
    start = Money(1000)
    after_deposit = start.plus(Money(500))
    after_withdraw = after_deposit.minus(Money(200))
    print(f"Start: {start.get_cents()}")
    print(f"After deposit of 500: {after_deposit.get_cents()}")
    print(f"After withdraw of 200: {after_withdraw.get_cents()}")
    print(f"Start is still: {start.get_cents()}")


if __name__ == "__main__":
    main()

```

**cpp**

```cpp
#include <iostream>
using namespace std;

class Money {
private:
    const long cents;

public:
    Money(long cents) : cents(cents) {}

    Money plus(const Money& other) const {
        return Money(cents + other.cents);
    }

    Money minus(const Money& other) const {
        return Money(cents - other.cents);
    }

    long getCents() const { return cents; }
};

int main() {
    Money start(1000);
    Money afterDeposit = start.plus(Money(500));
    Money afterWithdraw = afterDeposit.minus(Money(200));
    cout << "Start: " << start.getCents() << endl;
    cout << "After deposit of 500: " << afterDeposit.getCents() << endl;
    cout << "After withdraw of 200: " << afterWithdraw.getCents() << endl;
    cout << "Start is still: " << start.getCents() << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

public class Program
{
    public static void Main(string[] args)
    {
        Money start = new Money(1000);
        Money afterDeposit = start.Plus(new Money(500));
        Money afterWithdraw = afterDeposit.Minus(new Money(200));
        Console.WriteLine("Start: " + start.GetCents());
        Console.WriteLine("After deposit of 500: " + afterDeposit.GetCents());
        Console.WriteLine("After withdraw of 200: " + afterWithdraw.GetCents());
        Console.WriteLine("Start is still: " + start.GetCents());
    }
}

sealed class Money
{
    private readonly long cents;

    public Money(long cents) { this.cents = cents; }

    public Money Plus(Money other)
    {
        return new Money(this.cents + other.cents);
    }

    public Money Minus(Money other)
    {
        return new Money(this.cents - other.cents);
    }

    public long GetCents() { return cents; }
}
```

**go**

```go
package main

import "fmt"

type Money struct {
	cents int64
}

func NewMoney(cents int64) Money {
	return Money{cents: cents}
}

func (m Money) Plus(other Money) Money {
	return NewMoney(m.cents + other.cents)
}

func (m Money) Minus(other Money) Money {
	return NewMoney(m.cents - other.cents)
}

func (m Money) GetCents() int64 { return m.cents }

func main() {
	start := NewMoney(1000)
	afterDeposit := start.Plus(NewMoney(500))
	afterWithdraw := afterDeposit.Minus(NewMoney(200))
	fmt.Printf("Start: %d\n", start.GetCents())
	fmt.Printf("After deposit of 500: %d\n", afterDeposit.GetCents())
	fmt.Printf("After withdraw of 200: %d\n", afterWithdraw.GetCents())
	fmt.Printf("Start is still: %d\n", start.GetCents())
}
```

Whichever thread finishes last simply overwrites the shared reference with its own freshly built Money value. Callers must now be careful to apply every update against the latest reference, but each individual Money value is always internally correct, never half written.

---

## 12. Common Mistakes When Building Immutable Classes

Most broken immutable classes fail for one of a small handful of repeated reasons, and it is worth naming them plainly.

- Marking fields final but forgetting to defensively copy a mutable field passed into the constructor
- Returning an internal mutable field directly from a getter instead of a copy or an unmodifiable view
- Leaving the class non final, allowing a subclass to add mutable state or override behavior
- Exposing a mutable builder or helper object as a public field instead of keeping it private during construction
- Assuming a final reference to a list or map means the collection itself cannot change

---

## 13. A Quick Checklist Before Calling a Class Immutable

Before trusting a class to be safe across threads simply because it looks immutable, run it through a short checklist.

1. Are all fields declared final and set only inside the constructor
2. Is there truly no method, public or otherwise, that changes a field after construction
3. Is the class itself final, or otherwise protected from being subclassed into something mutable
4. Is every mutable constructor argument copied before being stored
5. Does every getter return either an immutable value, a copy, or an unmodifiable view

If every answer is yes, the class is genuinely immutable, and it is automatically thread safe with zero synchronization code anywhere.

---

## 14. Immutability as the Simplest Concurrency Strategy

Every other concurrency tool, locks, atomic operations, concurrent collections, is fundamentally a way to manage change safely when change cannot be avoided. Immutability is different, it removes the need for that management entirely, for the specific piece of state that no longer changes.

That is why experienced engineers reach for immutable objects first, before reaching for a lock. A lock has to be acquired correctly, held for the right duration, and released in every code path, including error paths. An immutable object needs none of that, because there is nothing left to protect.

The practical habit worth building from this lesson is simple. Before adding synchronization to a class that is causing concurrency bugs, first ask whether that class actually needs to be mutable at all. Often the honest answer is no, and the fix is not a better lock, it is removing the mutation altogether.

> The cheapest concurrency bug to fix is the one that was never possible in the first place, and immutability is how you buy that guarantee.
