# Composition

*Master Low Level Design › Class Relationships*

Source: https://algorithmxlr8.io/lld/composition

Favour composition over inheritance" is one of the most repeated principles in software design straight from the Gang of Four. But what does it actually mean, **when do you use it, and why is it often better than inheritance?** This topic answers all of that with clear examples.

---

## 1. What is Composition?

Composition means building a class by **containing instances of other classes** instead of inheriting from them. Rather than saying "A is a B," you say "A has a B."

The object being composed delegates specific behaviour to the objects it contains. If `Car` needs an engine, instead of extending `Engine`, it *holds* an `Engine`.

> **Note**
> 
> **ANALOGY: A COMPUTER**
> 
> A computer is not a CPU, not a keyboard, not a screen. A computer *has* a CPU, *has* a keyboard, *has* a screen. Each component is its own thing, interchangeable, and independently upgradeable. You can swap the keyboard without touching the CPU. That's composition building something powerful by assembling capable parts.

---

![image.png](../images/composition/1781076236886-181653683.png)

This diagram represents a **Car** and the components it is built from. The `Car` class contains an `Engine`, a `Transmission`, and `Brakes`.

**Instead of implementing all functionality itself, the car relies on these specialized components to perform different tasks.**

When the car needs to start, it uses the `Engine`. When the driver changes gears, the car delegates that operation to the `Transmission`.

Similarly, when the car needs to slow down or stop, it uses the `Brakes`. In other words, the car is composed of smaller objects that work together to provide the complete functionality of a vehicle.

The filled diamond symbol below the `Car` class represents **Composition**, which is a strong "has-a" relationship.

It means that the Engine, Transmission, and Brakes belong to the Car and are part of its lifecycle. If the Car is destroyed, these components are destroyed as well because they cannot meaningfully exist independently of the Car.

In simple terms, this diagram shows that a **Car has an Engine, a Transmission, and Brakes**, and it uses these internal components to perform actions such as starting, stopping, and shifting gears.

This is a classic example of **Composition in Object-Oriented Design**.

**javascript**

```javascript
public class Car {

    private final Engine      engine;       // HAS-A Engine
    private final Transmission transmission;
    private final Brakes      brakes;

    public Car(Engine engine, Transmission transmission, Brakes brakes) {
        this.engine       = engine;
        this.transmission = transmission;
        this.brakes       = brakes;
    }

    // Car delegates to its parts
    public void start()     { engine.start(); }
    public void stop()      { engine.stop(); brakes.apply(); }
    public void shiftGear(int gear) { transmission.shiftGear(gear); }
}
```

**python**

```python
class Engine:
    def start(self):
        print("Engine started")

    def stop(self):
        print("Engine stopped")


class Transmission:
    def shift_gear(self, gear):
        print(f"Shifted to gear {gear}")


class Brakes:
    def apply(self):
        print("Brakes applied")


class Car:
    def __init__(self, engine, transmission, brakes):
        self.engine = engine              # HAS-A Engine
        self.transmission = transmission
        self.brakes = brakes

    # Car delegates to its parts
    def start(self):
        self.engine.start()

    def stop(self):
        self.engine.stop()
        self.brakes.apply()

    def shift_gear(self, gear):
        self.transmission.shift_gear(gear)


if __name__ == "__main__":
    car = Car(Engine(), Transmission(), Brakes())
    car.start()
    car.shift_gear(3)
    car.stop()
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Car car = new Car(new Engine(), new Transmission(), new Brakes());
        car.start();
        car.shiftGear(3);
        car.stop();
    }
}

class Engine {
    public void start() { System.out.println("Engine started"); }
    public void stop() { System.out.println("Engine stopped"); }
}

class Transmission {
    public void shiftGear(int gear) { System.out.println("Shifted to gear " + gear); }
}

class Brakes {
    public void apply() { System.out.println("Brakes applied"); }
}

class Car {

    private final Engine      engine;       // HAS-A Engine
    private final Transmission transmission;
    private final Brakes      brakes;

    public Car(Engine engine, Transmission transmission, Brakes brakes) {
        this.engine       = engine;
        this.transmission = transmission;
        this.brakes       = brakes;
    }

    // Car delegates to its parts
    public void start()     { engine.start(); }
    public void stop()      { engine.stop(); brakes.apply(); }
    public void shiftGear(int gear) { transmission.shiftGear(gear); }
}
```

**cpp**

```cpp
#include <iostream>

class Engine {
public:
    void start() { std::cout << "Engine started" << std::endl; }
    void stop() { std::cout << "Engine stopped" << std::endl; }
};

class Transmission {
public:
    void shiftGear(int gear) { std::cout << "Shifted to gear " << gear << std::endl; }
};

class Brakes {
public:
    void apply() { std::cout << "Brakes applied" << std::endl; }
};

class Car {
private:
    Engine engine;             // HAS-A Engine
    Transmission transmission;
    Brakes brakes;

public:
    Car(Engine engine, Transmission transmission, Brakes brakes)
        : engine(engine), transmission(transmission), brakes(brakes) {}

    // Car delegates to its parts
    void start() { engine.start(); }
    void stop() { engine.stop(); brakes.apply(); }
    void shiftGear(int gear) { transmission.shiftGear(gear); }
};

int main() {
    Car car{Engine(), Transmission(), Brakes()};
    car.start();
    car.shiftGear(3);
    car.stop();
    return 0;
}
```

**csharp**

```csharp
using System;

class Engine
{
    public void Start() { Console.WriteLine("Engine started"); }
    public void Stop() { Console.WriteLine("Engine stopped"); }
}

class Transmission
{
    public void ShiftGear(int gear) { Console.WriteLine("Shifted to gear " + gear); }
}

class Brakes
{
    public void Apply() { Console.WriteLine("Brakes applied"); }
}

class Car
{
    private readonly Engine engine;
    private readonly Transmission transmission;
    private readonly Brakes brakes;

    public Car(Engine engine, Transmission transmission, Brakes brakes)
    {
        this.engine = engine;
        this.transmission = transmission;
        this.brakes = brakes;
    }

    public void Start() { engine.Start(); }
    public void Stop() { engine.Stop(); brakes.Apply(); }
    public void ShiftGear(int gear) { transmission.ShiftGear(gear); }
}

class Program
{
    static void Main(string[] args)
    {
        Car car = new Car(new Engine(), new Transmission(), new Brakes());
        car.Start();
        car.ShiftGear(3);
        car.Stop();
    }
}
```

**go**

```go
package main

import "fmt"

type Engine struct{}

func (e *Engine) Start() { fmt.Println("Engine started") }
func (e *Engine) Stop()  { fmt.Println("Engine stopped") }

type Transmission struct{}

func (t *Transmission) ShiftGear(gear int) { fmt.Println("Shifted to gear", gear) }

type Brakes struct{}

func (b *Brakes) Apply() { fmt.Println("Brakes applied") }

type Car struct {
	engine       *Engine
	transmission *Transmission
	brakes       *Brakes
}

func NewCar(engine *Engine, transmission *Transmission, brakes *Brakes) *Car {
	return &Car{engine: engine, transmission: transmission, brakes: brakes}
}

func (c *Car) Start() { c.engine.Start() }
func (c *Car) Stop() {
	c.engine.Stop()
	c.brakes.Apply()
}
func (c *Car) ShiftGear(gear int) { c.transmission.ShiftGear(gear) }

func main() {
	car := NewCar(&Engine{}, &Transmission{}, &Brakes{})
	car.Start()
	car.ShiftGear(3)
	car.Stop()
}
```

---

## 2. Composition vs Inheritance

Both are ways to reuse code. The difference is *how* the relationship is expressed and what it costs you.

---

## 3. Why "Has-A" is Often Better Than "Is-A"

The "**is-a**" test for inheritance sounds logical: a Dog *is* an Animal, so `Dog extends Animal` makes sense. But "is-a" relationships in code are much more restrictive than in natural language.

When you say "Dog is-a Animal" in Java, you're saying Dog can be used anywhere Animal is expected, forever, with all of Animal's behaviour**. That's a permanent, deep coupling that's hard to escape later.

> **Note**
> 
> **ANALOGY: A SWISS ARMY KNIFE VS A TOOLBOX**
> 
> A Swiss Army knife inherits every blade you can't remove the corkscrew if you never need it. You're stuck with the full package. 
> 
> A toolbox composes tools you pick exactly what you need for each job, swap tools in and out, and your hammer doesn't know anything about your screwdriver. Composition gives you the toolbox model.

The classic **example** from the Gang of Four book:

`Stack`extending`Vector`. A Stack is not really a Vector a Stack shouldn't expose`insertElementAt()`or`get(index)`.

But by inheriting Vector, Java's original Stack class exposed all of those methods, making it easy to break the stack contract. Composition would have been correct:

Stack*has*a Vector internally, but only exposes`push()`,`pop()`, and`peek()`.

## 1. Inheritance: Exposes Everything From Parent, Even What Should Not Be Accessible

****

> In the first example, `Stack` inherits from `Vector`. Because of inheritance, `Stack` automatically gets all methods of `Vector`, including operations like `add(index, element)` and `get(index)`.

This is a problem because users can insert elements anywhere in the stack, breaking the LIFO (Last In, First Out) behavior that a stack should enforce.

**javascript**

```javascript
class Stack extends Vector<Integer> {

    // inherits add(index, element), remove(index), get(index)...
    // now callers can bypass the stack contract entirely
}
stack.add(0, 42);   // inserts at bottom — not how a stack should work!

```

**python**

```python
class Stack(list):
    # inherits insert(index, value), pop(index), __getitem__(index)...
    # now callers can bypass the stack contract entirely
    pass


if __name__ == "__main__":
    stack = Stack()
    stack.append(0)
    stack.append(1)
    stack.append(2)
    stack.insert(0, 42)   # inserts at the bottom, not how a stack should work!
    print(stack)
```

**java**

```java
import java.util.Vector;

public class Main {
    public static void main(String[] args) {
        Stack stack = new Stack();
        stack.add(0);
        stack.add(1);
        stack.add(2);
        stack.add(0, 42);   // inserts at bottom — not how a stack should work!
        System.out.println(stack);
    }
}

class Stack extends Vector<Integer> {

    // inherits add(index, element), remove(index), get(index)...
    // now callers can bypass the stack contract entirely
}
```

**cpp**

```cpp
#include <iostream>
#include <vector>

class Stack : public std::vector<int> {
    // inherits insert(iterator, value), erase(iterator), operator[](index)...
    // now callers can bypass the stack contract entirely
};

int main() {
    Stack stack;
    stack.push_back(0);
    stack.push_back(1);
    stack.push_back(2);
    stack.insert(stack.begin(), 42);   // inserts at the bottom, not how a stack should work!
    std::cout << "[";
    for (size_t i = 0; i < stack.size(); i++) {
        if (i > 0) std::cout << ", ";
        std::cout << stack[i];
    }
    std::cout << "]" << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Stack : List<int>
{
}

class Program
{
    static void Main(string[] args)
    {
        Stack stack = new Stack();
        stack.Add(0);
        stack.Add(1);
        stack.Add(2);
        stack.Insert(0, 42);
        Console.WriteLine("[" + string.Join(", ", stack) + "]");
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

type Vector struct {
	items []int
}

func (v *Vector) Add(item int) { v.items = append(v.items, item) }

func (v *Vector) AddAt(index int, item int) {
	v.items = append(v.items, 0)
	copy(v.items[index+1:], v.items[index:])
	v.items[index] = item
}

func (v *Vector) Get(index int) int { return v.items[index] }

func (v *Vector) String() string {
	parts := make([]string, len(v.items))
	for i, item := range v.items {
		parts[i] = fmt.Sprint(item)
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

type Stack struct {
	Vector
}

func main() {
	stack := &Stack{}
	stack.Add(0)
	stack.Add(1)
	stack.Add(2)
	stack.AddAt(0, 42)
	fmt.Println(stack.String())
}
```

## 2. Composition: Exposes Only What Makes Sense for a Stack

****

In the second example, `Stack` contains a `Deque` internally instead of inheriting from it. The stack only exposes methods that make sense, such as `push()`, `pop()`, and `peek()`. Users cannot access low-level operations that would break the stack's behavior, so the stack remains safe and easier to maintain.

> **Key Idea:** Inheritance exposes everything from the parent class, while Composition exposes only what is needed. That's why composition is often preferred over inheritance.

**javascript**

```javascript
class Stack<T> {

    private final Deque<T> storage = new ArrayDeque<>();

    public void push(T item)  { storage.push(item); }
    public T    pop()          { return storage.pop(); }
    public T    peek()         { return storage.peek(); }
    public boolean isEmpty()  { return storage.isEmpty(); }
    // No add(index), no get(index) — callers can't break the invariant
}
```

**python**

```python
from collections import deque


class Stack:
    def __init__(self):
        self._storage = deque()

    def push(self, item):
        self._storage.append(item)

    def pop(self):
        return self._storage.pop()

    def peek(self):
        return self._storage[-1]

    def is_empty(self):
        return len(self._storage) == 0
    # No insert(index), no getitem(index), callers can't break the invariant


if __name__ == "__main__":
    stack = Stack()
    stack.push(1)
    stack.push(2)
    stack.push(3)
    print(f"Top: {stack.peek()}")
    print(f"Popped: {stack.pop()}")
    print(f"Is empty: {str(stack.is_empty()).lower()}")
```

**java**

```java
import java.util.ArrayDeque;
import java.util.Deque;

public class Main {
    public static void main(String[] args) {
        Stack<Integer> stack = new Stack<>();
        stack.push(1);
        stack.push(2);
        stack.push(3);
        System.out.println("Top: " + stack.peek());
        System.out.println("Popped: " + stack.pop());
        System.out.println("Is empty: " + stack.isEmpty());
    }
}

class Stack<T> {

    private final Deque<T> storage = new ArrayDeque<>();

    public void push(T item)  { storage.push(item); }
    public T    pop()          { return storage.pop(); }
    public T    peek()         { return storage.peek(); }
    public boolean isEmpty()  { return storage.isEmpty(); }
    // No add(index), no get(index) — callers can't break the invariant
}
```

**cpp**

```cpp
#include <iostream>
#include <deque>

template <typename T>
class Stack {
private:
    std::deque<T> storage;

public:
    void push(T item) { storage.push_back(item); }
    T pop() { T v = storage.back(); storage.pop_back(); return v; }
    T peek() { return storage.back(); }
    bool isEmpty() { return storage.empty(); }
    // No insert(index), no operator[](index), callers can't break the invariant
};

int main() {
    Stack<int> stack;
    stack.push(1);
    stack.push(2);
    stack.push(3);
    std::cout << "Top: " << stack.peek() << std::endl;
    std::cout << "Popped: " << stack.pop() << std::endl;
    std::cout << "Is empty: " << (stack.isEmpty() ? "true" : "false") << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Stack<T>
{
    private readonly LinkedList<T> storage = new LinkedList<T>();

    public void Push(T item) { storage.AddFirst(item); }

    public T Pop()
    {
        T item = storage.First.Value;
        storage.RemoveFirst();
        return item;
    }

    public T Peek() { return storage.First.Value; }
    public bool IsEmpty() { return storage.Count == 0; }
}

class Program
{
    static void Main(string[] args)
    {
        Stack<int> stack = new Stack<int>();
        stack.Push(1);
        stack.Push(2);
        stack.Push(3);
        Console.WriteLine("Top: " + stack.Peek());
        Console.WriteLine("Popped: " + stack.Pop());
        Console.WriteLine("Is empty: " + (stack.IsEmpty() ? "true" : "false"));
    }
}
```

**go**

```go
package main

import "fmt"

type Stack struct {
	storage []interface{}
}

func (s *Stack) Push(item interface{}) { s.storage = append(s.storage, item) }

func (s *Stack) Pop() interface{} {
	item := s.storage[len(s.storage)-1]
	s.storage = s.storage[:len(s.storage)-1]
	return item
}

func (s *Stack) Peek() interface{} { return s.storage[len(s.storage)-1] }
func (s *Stack) IsEmpty() bool     { return len(s.storage) == 0 }

func main() {
	stack := &Stack{}
	stack.Push(1)
	stack.Push(2)
	stack.Push(3)
	fmt.Println("Top:", stack.Peek())
	fmt.Println("Popped:", stack.Pop())
	fmt.Println("Is empty:", stack.IsEmpty())
}
```

---

## 4. Problems with Deep Inheritance

Inheritance seems like a great idea for reuse until the hierarchy grows. Then the problems compound.

- Problem 1: The fragile base class problem**

When you change a parent class, you potentially break every child class even ones you didn't know about. The parent and all its descendants are coupled together. A "**safe**" change to the parent can silently break a grandchild class in a way that only shows up at runtime.

- Problem 2: The gorilla-banana problem**

The problem with object-oriented languages is they've got all this implicit environment that they carry around with them. **You wanted a banana but what you got was a gorilla holding the banana and the entire jungle**." When you inherit from a class to get one method, you get everything else that class carries whether you want it or not.

- Problem 3: Inflexibility at runtime**

Inheritance is decided at compile time. You can't change what a `Dog` inherits while the program is running. Composition lets you swap behaviours dynamically.

**javascript**

```javascript
// Composition — behaviour can change at runtime

public class Duck {

    private FlyBehaviour flyBehaviour;   // can be changed

    public void setFlyBehaviour(FlyBehaviour fb) {

        this.flyBehaviour = fb;
    }

    public void fly() { flyBehaviour.fly(); }
}

Duck mallard = new Duck(new FlapWings());

mallard.fly();                          // flaps wings

mallard.setFlyBehaviour(new NoFly()); // now it's injured and can't fly

mallard.fly();                          // does nothing — changed at runtime
```

**python**

```python
class FlyBehaviour:
    def fly(self):
        raise NotImplementedError


class FlapWings(FlyBehaviour):
    def fly(self):
        print("Flaps wings and flies")


class NoFly(FlyBehaviour):
    def fly(self):
        print("Can't fly")


class Duck:
    def __init__(self, fly_behaviour):
        self.fly_behaviour = fly_behaviour   # can be changed

    def set_fly_behaviour(self, fb):
        self.fly_behaviour = fb

    def fly(self):
        self.fly_behaviour.fly()


if __name__ == "__main__":
    mallard = Duck(FlapWings())
    mallard.fly()                        # flaps wings

    mallard.set_fly_behaviour(NoFly())   # now it's injured and can't fly
    mallard.fly()                        # does nothing useful, changed at runtime
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Duck mallard = new Duck(new FlapWings());

        mallard.fly();                          // flaps wings

        mallard.setFlyBehaviour(new NoFly()); // now it's injured and can't fly

        mallard.fly();                          // does nothing useful — changed at runtime
    }
}

// Composition — behaviour can change at runtime

interface FlyBehaviour {
    void fly();
}

class FlapWings implements FlyBehaviour {
    @Override public void fly() { System.out.println("Flaps wings and flies"); }
}

class NoFly implements FlyBehaviour {
    @Override public void fly() { System.out.println("Can't fly"); }
}

class Duck {

    private FlyBehaviour flyBehaviour;   // can be changed

    public Duck(FlyBehaviour flyBehaviour) {
        this.flyBehaviour = flyBehaviour;
    }

    public void setFlyBehaviour(FlyBehaviour fb) {

        this.flyBehaviour = fb;
    }

    public void fly() { flyBehaviour.fly(); }
}
```

**cpp**

```cpp
#include <iostream>
#include <memory>

class FlyBehaviour {
public:
    virtual void fly() = 0;
    virtual ~FlyBehaviour() = default;
};

class FlapWings : public FlyBehaviour {
public:
    void fly() override { std::cout << "Flaps wings and flies" << std::endl; }
};

class NoFly : public FlyBehaviour {
public:
    void fly() override { std::cout << "Can't fly" << std::endl; }
};

class Duck {
private:
    std::shared_ptr<FlyBehaviour> flyBehaviour;   // can be changed

public:
    Duck(std::shared_ptr<FlyBehaviour> flyBehaviour) : flyBehaviour(flyBehaviour) {}

    void setFlyBehaviour(std::shared_ptr<FlyBehaviour> fb) {
        flyBehaviour = fb;
    }

    void fly() { flyBehaviour->fly(); }
};

int main() {
    Duck mallard(std::make_shared<FlapWings>());
    mallard.fly();                                        // flaps wings

    mallard.setFlyBehaviour(std::make_shared<NoFly>());   // now it's injured and can't fly
    mallard.fly();                                        // does nothing useful, changed at runtime
    return 0;
}
```

**csharp**

```csharp
using System;

interface IFlyBehaviour
{
    void Fly();
}

class FlapWings : IFlyBehaviour
{
    public void Fly() { Console.WriteLine("Flaps wings and flies"); }
}

class NoFly : IFlyBehaviour
{
    public void Fly() { Console.WriteLine("Can't fly"); }
}

class Duck
{
    private IFlyBehaviour flyBehaviour;

    public Duck(IFlyBehaviour flyBehaviour)
    {
        this.flyBehaviour = flyBehaviour;
    }

    public void SetFlyBehaviour(IFlyBehaviour fb)
    {
        this.flyBehaviour = fb;
    }

    public void Fly() { flyBehaviour.Fly(); }
}

class Program
{
    static void Main(string[] args)
    {
        Duck mallard = new Duck(new FlapWings());
        mallard.Fly();

        mallard.SetFlyBehaviour(new NoFly());
        mallard.Fly();
    }
}
```

**go**

```go
package main

import "fmt"

type FlyBehaviour interface {
	Fly()
}

type FlapWings struct{}

func (f FlapWings) Fly() { fmt.Println("Flaps wings and flies") }

type NoFly struct{}

func (n NoFly) Fly() { fmt.Println("Can't fly") }

type Duck struct {
	flyBehaviour FlyBehaviour
}

func NewDuck(flyBehaviour FlyBehaviour) *Duck {
	return &Duck{flyBehaviour: flyBehaviour}
}

func (d *Duck) SetFlyBehaviour(fb FlyBehaviour) {
	d.flyBehaviour = fb
}

func (d *Duck) Fly() { d.flyBehaviour.Fly() }

func main() {
	mallard := NewDuck(FlapWings{})
	mallard.Fly()

	mallard.SetFlyBehaviour(NoFly{})
	mallard.Fly()
}
```

- Problem 4: Broken "is-a" in practice**

**SOUNDS LIKE "IS-A" BUT BREAKS LISKOV SUBSTITUTION**

**javascript**

```javascript
class Rectangle {

    protected int width, height;
    public void setWidth(int w)  { this.width  = w; }
    public void setHeight(int h) { this.height = h; }
}

class Square extends Rectangle {  // "Square is-a Rectangle" — sounds right!
    @Override public void setWidth(int w)  { width = height = w; } // must stay equal
    @Override public void setHeight(int h) { width = height = h; }
}

// Code that works for Rectangle breaks for Square:
Rectangle r = new Square();
r.setWidth(5);
r.setHeight(10);
assert r.getWidth() * r.getHeight() == 50; // FAILS — area is 100
```

**python**

```python
class Rectangle:
    def __init__(self):
        self.width = 0
        self.height = 0

    def set_width(self, w):
        self.width = w

    def set_height(self, h):
        self.height = h


class Square(Rectangle):   # "Square is-a Rectangle", sounds right!
    def set_width(self, w):
        self.width = self.height = w    # must stay equal

    def set_height(self, h):
        self.width = self.height = h


if __name__ == "__main__":
    # Code that works for Rectangle breaks for Square:
    r = Square()
    r.set_width(5)
    r.set_height(10)
    area = r.width * r.height
    print(f"Expected area: 50, Actual area: {area}")
    print(f"LSP violated: {str(area != 50).lower()}")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        // Code that works for Rectangle breaks for Square:
        Rectangle r = new Square();
        r.setWidth(5);
        r.setHeight(10);
        int area = r.getWidth() * r.getHeight();
        System.out.println("Expected area: 50, Actual area: " + area);
        System.out.println("LSP violated: " + (area != 50));
    }
}

class Rectangle {

    protected int width, height;
    public void setWidth(int w)  { this.width  = w; }
    public void setHeight(int h) { this.height = h; }
    public int getWidth()  { return width; }
    public int getHeight() { return height; }
}

class Square extends Rectangle {  // "Square is-a Rectangle" — sounds right!
    @Override public void setWidth(int w)  { width = height = w; } // must stay equal
    @Override public void setHeight(int h) { width = height = h; }
}
```

**cpp**

```cpp
#include <iostream>

class Rectangle {
protected:
    int width = 0, height = 0;

public:
    virtual void setWidth(int w)  { width  = w; }
    virtual void setHeight(int h) { height = h; }
    int getWidth() const  { return width; }
    int getHeight() const { return height; }
    virtual ~Rectangle() = default;
};

class Square : public Rectangle {  // "Square is-a Rectangle", sounds right!
public:
    void setWidth(int w) override  { width = height = w; }   // must stay equal
    void setHeight(int h) override { width = height = h; }
};

int main() {
    // Code that works for Rectangle breaks for Square:
    Rectangle* r = new Square();
    r->setWidth(5);
    r->setHeight(10);
    int area = r->getWidth() * r->getHeight();
    std::cout << "Expected area: 50, Actual area: " << area << std::endl;
    std::cout << "LSP violated: " << (area != 50 ? "true" : "false") << std::endl;
    delete r;
    return 0;
}
```

**csharp**

```csharp
using System;

class Rectangle
{
    protected int width, height;
    public virtual void SetWidth(int w) { this.width = w; }
    public virtual void SetHeight(int h) { this.height = h; }
    public int GetWidth() { return width; }
    public int GetHeight() { return height; }
}

class Square : Rectangle
{
    public override void SetWidth(int w) { width = height = w; }
    public override void SetHeight(int h) { width = height = h; }
}

class Program
{
    static void Main(string[] args)
    {
        Rectangle r = new Square();
        r.SetWidth(5);
        r.SetHeight(10);
        int area = r.GetWidth() * r.GetHeight();
        Console.WriteLine("Expected area: 50, Actual area: " + area);
        Console.WriteLine("LSP violated: " + (area != 50 ? "true" : "false"));
    }
}
```

**go**

```go
package main

import "fmt"

type Shape interface {
	SetWidth(w int)
	SetHeight(h int)
	GetWidth() int
	GetHeight() int
}

type Rectangle struct {
	width, height int
}

func (r *Rectangle) SetWidth(w int)  { r.width = w }
func (r *Rectangle) SetHeight(h int) { r.height = h }
func (r *Rectangle) GetWidth() int   { return r.width }
func (r *Rectangle) GetHeight() int  { return r.height }

type Square struct {
	Rectangle
}

func (s *Square) SetWidth(w int) {
	s.width = w
	s.height = w
}

func (s *Square) SetHeight(h int) {
	s.width = h
	s.height = h
}

func main() {
	var r Shape = &Square{}
	r.SetWidth(5)
	r.SetHeight(10)
	area := r.GetWidth() * r.GetHeight()
	fmt.Printf("Expected area: 50, Actual area: %d\n", area)
	fmt.Printf("LSP violated: %t\n", area != 50)
}
```

A Square geometrically is a Rectangle. But in code,`Square extends Rectangle`violates Liskov Substitution a`Square`cannot be safely used everywhere a`Rectangle`is expected.

Composition would be cleaner: both`Square`and`Rectangle`implement a`Shape`interface separately.

---

## 5. Composition in Practice

Let's see composition replace inheritance with a real example a notification system that can send emails, SMS, and push notifications.

#### 1. With inheritance ( rigid and limiting )

## 

**javascript**

```javascript
class Notifier { public void send(String msg) {} }

class EmailNotifier  extends Notifier { ... }
class SmsNotifier    extends Notifier { ... }
class PushNotifier   extends Notifier { ... }

// What if a user wants email + SMS? Can't extend two classes!
class EmailAndSmsNotifier extends ??? {}  // impossible in Java
```

**python**

```python
class Notifier:
    def send(self, msg):
        print(f"Notifying: {msg}")


class EmailNotifier(Notifier):
    def send(self, msg):
        print(f"Email: {msg}")


class SmsNotifier(Notifier):
    def send(self, msg):
        print(f"SMS: {msg}")


class PushNotifier(Notifier):
    def send(self, msg):
        print(f"Push: {msg}")


# What if a user wants email + SMS?
# Python allows multiple inheritance (class EmailAndSmsNotifier(EmailNotifier, SmsNotifier))
# but that quickly creates fragile method resolution order problems,
# which is exactly why composition is preferred over inheritance here.

if __name__ == "__main__":
    email = EmailNotifier()
    sms = SmsNotifier()
    email.send("Order shipped")
    sms.send("Order shipped")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Notifier email = new EmailNotifier();
        Notifier sms = new SmsNotifier();
        email.send("Order shipped");
        sms.send("Order shipped");
        // No single class can extend both EmailNotifier and SmsNotifier at once
    }
}

class Notifier { public void send(String msg) { System.out.println("Notifying: " + msg); } }

class EmailNotifier extends Notifier {
    @Override public void send(String msg) { System.out.println("Email: " + msg); }
}
class SmsNotifier extends Notifier {
    @Override public void send(String msg) { System.out.println("SMS: " + msg); }
}
class PushNotifier extends Notifier {
    @Override public void send(String msg) { System.out.println("Push: " + msg); }
}

// What if a user wants email + SMS? Can't extend two classes!
// class EmailAndSmsNotifier extends EmailNotifier, SmsNotifier {}  // impossible in Java
```

**cpp**

```cpp
#include <iostream>
#include <string>

class Notifier {
public:
    virtual void send(const std::string& msg) { std::cout << "Notifying: " << msg << std::endl; }
    virtual ~Notifier() = default;
};

class EmailNotifier : public Notifier {
public:
    void send(const std::string& msg) override { std::cout << "Email: " << msg << std::endl; }
};

class SmsNotifier : public Notifier {
public:
    void send(const std::string& msg) override { std::cout << "SMS: " << msg << std::endl; }
};

class PushNotifier : public Notifier {
public:
    void send(const std::string& msg) override { std::cout << "Push: " << msg << std::endl; }
};

// What if a user wants email + SMS?
// C++ technically allows multiple inheritance, but combining two concrete
// classes this way leads straight to diamond-problem style ambiguity,
// which is exactly why composition is preferred here.

int main() {
    Notifier* email = new EmailNotifier();
    Notifier* sms = new SmsNotifier();
    email->send("Order shipped");
    sms->send("Order shipped");
    delete email;
    delete sms;
    return 0;
}
```

**csharp**

```csharp
using System;

class Notifier
{
    public virtual void Send(string msg) { Console.WriteLine("Notifying: " + msg); }
}

class EmailNotifier : Notifier
{
    public override void Send(string msg) { Console.WriteLine("Email: " + msg); }
}

class SmsNotifier : Notifier
{
    public override void Send(string msg) { Console.WriteLine("SMS: " + msg); }
}

class PushNotifier : Notifier
{
    public override void Send(string msg) { Console.WriteLine("Push: " + msg); }
}

class Program
{
    static void Main(string[] args)
    {
        Notifier email = new EmailNotifier();
        Notifier sms = new SmsNotifier();
        email.Send("Order shipped");
        sms.Send("Order shipped");
    }
}
```

**go**

```go
package main

import "fmt"

type Notifier interface {
	Send(msg string)
}

type BaseNotifier struct{}

func (b BaseNotifier) Send(msg string) { fmt.Println("Notifying:", msg) }

type EmailNotifier struct{}

func (e EmailNotifier) Send(msg string) { fmt.Println("Email:", msg) }

type SmsNotifier struct{}

func (s SmsNotifier) Send(msg string) { fmt.Println("SMS:", msg) }

type PushNotifier struct{}

func (p PushNotifier) Send(msg string) { fmt.Println("Push:", msg) }

func main() {
	var email Notifier = EmailNotifier{}
	var sms Notifier = SmsNotifier{}
	email.Send("Order shipped")
	sms.Send("Order shipped")
}
```

In the inheritance approach, each notification type becomes a separate class such as`EmailNotifier`,`SmsNotifier`, and`PushNotifier`. This works fine until a user wants multiple notification methods, like **Email + SMS**. Now you need a new class such as`EmailAndSmsNotifier`.

If you later want **Email + SMS + Push**, you need another class. The number of classes keeps growing, making the design rigid and hard to maintain.

---

#### 2. With composition (mix any combination freely)

**javascript**

```javascript
public interface NotificationChannel {
    void send(String message);
}

public class EmailChannel implements NotificationChannel {
    @Override public void send(String message) {
        System.out.println("Email: " + message);
    }
}

public class SmsChannel implements NotificationChannel {
    @Override public void send(String message) {
        System.out.println("SMS: " + message);
    }
}

public class PushChannel implements NotificationChannel {
    @Override public void send(String message) {
        System.out.println("Push: " + message);
    }
}

// Notifier composes any number of channels
public class Notifier {
    private final List<NotificationChannel> channels;

    public Notifier(List<NotificationChannel> channels) {
        this.channels = channels;
    }

    public void notify(String message) {
        channels.forEach(c -> c.send(message));
    }
}

// Mix any combination — no class explosion
Notifier emailOnly  = new Notifier(List.of(new EmailChannel()));
Notifier allChannels= new Notifier(List.of(
    new EmailChannel(),
    new SmsChannel(),
    new PushChannel()
));
```

**python**

```python
class NotificationChannel:
    def send(self, message):
        raise NotImplementedError


class EmailChannel(NotificationChannel):
    def send(self, message):
        print(f"Email: {message}")


class SmsChannel(NotificationChannel):
    def send(self, message):
        print(f"SMS: {message}")


class PushChannel(NotificationChannel):
    def send(self, message):
        print(f"Push: {message}")


# Notifier composes any number of channels
class Notifier:
    def __init__(self, channels):
        self.channels = channels

    def notify(self, message):
        for channel in self.channels:
            channel.send(message)


if __name__ == "__main__":
    # Mix any combination, no class explosion
    email_only = Notifier([EmailChannel()])
    all_channels = Notifier([EmailChannel(), SmsChannel(), PushChannel()])

    email_only.notify("Order placed")
    all_channels.notify("Order shipped")
```

**java**

```java
import java.util.List;

public class Main {
    public static void main(String[] args) {
        // Mix any combination — no class explosion
        Notifier emailOnly  = new Notifier(List.of(new EmailChannel()));
        Notifier allChannels= new Notifier(List.of(
            new EmailChannel(),
            new SmsChannel(),
            new PushChannel()
        ));

        emailOnly.notify("Order placed");
        allChannels.notify("Order shipped");
    }
}

interface NotificationChannel {
    void send(String message);
}

class EmailChannel implements NotificationChannel {
    @Override public void send(String message) {
        System.out.println("Email: " + message);
    }
}

class SmsChannel implements NotificationChannel {
    @Override public void send(String message) {
        System.out.println("SMS: " + message);
    }
}

class PushChannel implements NotificationChannel {
    @Override public void send(String message) {
        System.out.println("Push: " + message);
    }
}

// Notifier composes any number of channels
class Notifier {
    private final List<NotificationChannel> channels;

    public Notifier(List<NotificationChannel> channels) {
        this.channels = channels;
    }

    public void notify(String message) {
        channels.forEach(c -> c.send(message));
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <memory>

class NotificationChannel {
public:
    virtual void send(const std::string& message) = 0;
    virtual ~NotificationChannel() = default;
};

class EmailChannel : public NotificationChannel {
public:
    void send(const std::string& message) override {
        std::cout << "Email: " << message << std::endl;
    }
};

class SmsChannel : public NotificationChannel {
public:
    void send(const std::string& message) override {
        std::cout << "SMS: " << message << std::endl;
    }
};

class PushChannel : public NotificationChannel {
public:
    void send(const std::string& message) override {
        std::cout << "Push: " << message << std::endl;
    }
};

// Notifier composes any number of channels
class Notifier {
private:
    std::vector<std::shared_ptr<NotificationChannel>> channels;

public:
    Notifier(std::vector<std::shared_ptr<NotificationChannel>> channels) : channels(channels) {}

    void notify(const std::string& message) {
        for (auto& c : channels) c->send(message);
    }
};

int main() {
    // Mix any combination, no class explosion
    Notifier emailOnly({ std::make_shared<EmailChannel>() });
    Notifier allChannels({
        std::make_shared<EmailChannel>(),
        std::make_shared<SmsChannel>(),
        std::make_shared<PushChannel>()
    });

    emailOnly.notify("Order placed");
    allChannels.notify("Order shipped");
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface INotificationChannel
{
    void Send(string message);
}

class EmailChannel : INotificationChannel
{
    public void Send(string message)
    {
        Console.WriteLine("Email: " + message);
    }
}

class SmsChannel : INotificationChannel
{
    public void Send(string message)
    {
        Console.WriteLine("SMS: " + message);
    }
}

class PushChannel : INotificationChannel
{
    public void Send(string message)
    {
        Console.WriteLine("Push: " + message);
    }
}

class Notifier
{
    private readonly List<INotificationChannel> channels;

    public Notifier(List<INotificationChannel> channels)
    {
        this.channels = channels;
    }

    public void Notify(string message)
    {
        channels.ForEach(c => c.Send(message));
    }
}

class Program
{
    static void Main(string[] args)
    {
        Notifier emailOnly = new Notifier(new List<INotificationChannel> { new EmailChannel() });
        Notifier allChannels = new Notifier(new List<INotificationChannel> {
            new EmailChannel(),
            new SmsChannel(),
            new PushChannel()
        });

        emailOnly.Notify("Order placed");
        allChannels.Notify("Order shipped");
    }
}
```

**go**

```go
package main

import "fmt"

type NotificationChannel interface {
	Send(message string)
}

type EmailChannel struct{}

func (e EmailChannel) Send(message string) {
	fmt.Println("Email: " + message)
}

type SmsChannel struct{}

func (s SmsChannel) Send(message string) {
	fmt.Println("SMS: " + message)
}

type PushChannel struct{}

func (p PushChannel) Send(message string) {
	fmt.Println("Push: " + message)
}

type Notifier struct {
	channels []NotificationChannel
}

func NewNotifier(channels []NotificationChannel) *Notifier {
	return &Notifier{channels: channels}
}

func (n *Notifier) Notify(message string) {
	for _, c := range n.channels {
		c.Send(message)
	}
}

func main() {
	emailOnly := NewNotifier([]NotificationChannel{EmailChannel{}})
	allChannels := NewNotifier([]NotificationChannel{
		EmailChannel{},
		SmsChannel{},
		PushChannel{},
	})

	emailOnly.Notify("Order placed")
	allChannels.Notify("Order shipped")
}
```

In the composition approach, each notification channel (`Email`,`SMS`,`Push`) is a separate component.

The`Notifier`simply contains a list of channels and sends the message through all of them. If a user wants Email only, add the Email channel.

If they want Email + SMS + Push, just combine those channels. No new classes are needed.

---

## 6. Composition with Interfaces ( The Power Move )

Composition becomes most powerful when combined with interfaces. You define *what* something can do (the interface) and then plug in *how* it does it (the implementation) swappable at any time.

This is the Strategy pattern one of the most useful design patterns **and it's pure composition.

**javascript**

```javascript
/ Define the behaviour as an interface

public interface SortStrategy {
    void sort(List<Integer> data);
}

// Multiple implementations — same interface, different behaviour
public class QuickSort implements SortStrategy {
    @Override public void sort(List<Integer> data) { /* quicksort */ }
}
public class MergeSort implements SortStrategy {
    @Override public void sort(List<Integer> data) { /* mergesort */ }
}
public class BubbleSort implements SortStrategy {
    @Override public void sort(List<Integer> data) { /* bubblesort */ }
}

// Sorter composes a strategy — not inherits one
public class DataSorter {
    private SortStrategy strategy;

    public DataSorter(SortStrategy strategy) {
        this.strategy = strategy;
    }

    // Swap strategy at runtime — no class change
    public void setStrategy(SortStrategy strategy) {
        this.strategy = strategy;
    }

    public void sort(List<Integer> data) {
        strategy.sort(data);
    }
}

// Usage — different strategies, same DataSorter

DataSorter sorter = new DataSorter(new QuickSort());
sorter.sort(bigList);

sorter.setStrategy(new BubbleSort());  // swap at runtime
sorter.sort(smallList);
```

**python**

```python
# Define the behaviour as an interface
class SortStrategy:
    def sort(self, data):
        raise NotImplementedError


# Multiple implementations, same interface, different behaviour
class QuickSort(SortStrategy):
    def sort(self, data):
        self._quick_sort(data, 0, len(data) - 1)

    def _quick_sort(self, data, low, high):
        if low < high:
            pivot = data[high]
            i = low - 1
            for j in range(low, high):
                if data[j] < pivot:
                    i += 1
                    data[i], data[j] = data[j], data[i]
            data[i + 1], data[high] = data[high], data[i + 1]
            p = i + 1
            self._quick_sort(data, low, p - 1)
            self._quick_sort(data, p + 1, high)


class MergeSort(SortStrategy):
    def sort(self, data):
        data[:] = self._merge_sort(data)

    def _merge_sort(self, data):
        if len(data) <= 1:
            return data
        mid = len(data) // 2
        left = self._merge_sort(data[:mid])
        right = self._merge_sort(data[mid:])
        return self._merge(left, right)

    def _merge(self, left, right):
        result = []
        i = j = 0
        while i < len(left) and j < len(right):
            if left[i] <= right[j]:
                result.append(left[i])
                i += 1
            else:
                result.append(right[j])
                j += 1
        result.extend(left[i:])
        result.extend(right[j:])
        return result


class BubbleSort(SortStrategy):
    def sort(self, data):
        n = len(data)
        for i in range(n - 1):
            for j in range(n - 1 - i):
                if data[j] > data[j + 1]:
                    data[j], data[j + 1] = data[j + 1], data[j]


# Sorter composes a strategy, not inherits one
class DataSorter:
    def __init__(self, strategy):
        self.strategy = strategy

    # Swap strategy at runtime, no class change
    def set_strategy(self, strategy):
        self.strategy = strategy

    def sort(self, data):
        self.strategy.sort(data)


if __name__ == "__main__":
    big_list = [5, 3, 8, 1, 9]
    small_list = [4, 2, 1]

    # Usage, different strategies, same DataSorter
    sorter = DataSorter(QuickSort())
    sorter.sort(big_list)
    print(f"Sorted big list: {big_list}")

    sorter.set_strategy(BubbleSort())   # swap at runtime
    sorter.sort(small_list)
    print(f"Sorted small list: {small_list}")
```

**java**

```java
import java.util.List;
import java.util.ArrayList;

public class Main {
    public static void main(String[] args) {
        List<Integer> bigList = new ArrayList<>(List.of(5, 3, 8, 1, 9));
        List<Integer> smallList = new ArrayList<>(List.of(4, 2, 1));

        // Usage — different strategies, same DataSorter
        DataSorter sorter = new DataSorter(new QuickSort());
        sorter.sort(bigList);
        System.out.println("Sorted big list: " + bigList);

        sorter.setStrategy(new BubbleSort());  // swap at runtime
        sorter.sort(smallList);
        System.out.println("Sorted small list: " + smallList);
    }
}

// Define the behaviour as an interface
interface SortStrategy {
    void sort(List<Integer> data);
}

// Multiple implementations — same interface, different behaviour
class QuickSort implements SortStrategy {
    @Override public void sort(List<Integer> data) { quickSort(data, 0, data.size() - 1); }

    private void quickSort(List<Integer> data, int low, int high) {
        if (low < high) {
            int pivot = data.get(high);
            int i = low - 1;
            for (int j = low; j < high; j++) {
                if (data.get(j) < pivot) {
                    i++;
                    int tmp = data.get(i); data.set(i, data.get(j)); data.set(j, tmp);
                }
            }
            int tmp = data.get(i + 1); data.set(i + 1, data.get(high)); data.set(high, tmp);
            int p = i + 1;
            quickSort(data, low, p - 1);
            quickSort(data, p + 1, high);
        }
    }
}
class MergeSort implements SortStrategy {
    @Override public void sort(List<Integer> data) {
        List<Integer> sorted = mergeSort(data);
        for (int i = 0; i < data.size(); i++) data.set(i, sorted.get(i));
    }

    private List<Integer> mergeSort(List<Integer> list) {
        if (list.size() <= 1) return list;
        int mid = list.size() / 2;
        List<Integer> left = mergeSort(new ArrayList<>(list.subList(0, mid)));
        List<Integer> right = mergeSort(new ArrayList<>(list.subList(mid, list.size())));
        return merge(left, right);
    }

    private List<Integer> merge(List<Integer> left, List<Integer> right) {
        List<Integer> result = new ArrayList<>();
        int i = 0, j = 0;
        while (i < left.size() && j < right.size()) {
            if (left.get(i) <= right.get(j)) result.add(left.get(i++));
            else result.add(right.get(j++));
        }
        while (i < left.size()) result.add(left.get(i++));
        while (j < right.size()) result.add(right.get(j++));
        return result;
    }
}
class BubbleSort implements SortStrategy {
    @Override public void sort(List<Integer> data) {
        int n = data.size();
        for (int i = 0; i < n - 1; i++) {
            for (int j = 0; j < n - 1 - i; j++) {
                if (data.get(j) > data.get(j + 1)) {
                    int tmp = data.get(j);
                    data.set(j, data.get(j + 1));
                    data.set(j + 1, tmp);
                }
            }
        }
    }
}

// Sorter composes a strategy — not inherits one
class DataSorter {
    private SortStrategy strategy;

    public DataSorter(SortStrategy strategy) {
        this.strategy = strategy;
    }

    // Swap strategy at runtime — no class change
    public void setStrategy(SortStrategy strategy) {
        this.strategy = strategy;
    }

    public void sort(List<Integer> data) {
        strategy.sort(data);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <vector>
#include <memory>
#include <string>

// Define the behaviour as an interface
class SortStrategy {
public:
    virtual void sort(std::vector<int>& data) = 0;
    virtual ~SortStrategy() = default;
};

// Multiple implementations, same interface, different behaviour
class QuickSort : public SortStrategy {
public:
    void sort(std::vector<int>& data) override { quickSort(data, 0, (int)data.size() - 1); }

private:
    void quickSort(std::vector<int>& data, int low, int high) {
        if (low < high) {
            int pivot = data[high];
            int i = low - 1;
            for (int j = low; j < high; j++) {
                if (data[j] < pivot) {
                    i++;
                    std::swap(data[i], data[j]);
                }
            }
            std::swap(data[i + 1], data[high]);
            int p = i + 1;
            quickSort(data, low, p - 1);
            quickSort(data, p + 1, high);
        }
    }
};

class MergeSort : public SortStrategy {
public:
    void sort(std::vector<int>& data) override { data = mergeSort(data); }

private:
    std::vector<int> mergeSort(std::vector<int> data) {
        if (data.size() <= 1) return data;
        size_t mid = data.size() / 2;
        std::vector<int> left = mergeSort(std::vector<int>(data.begin(), data.begin() + mid));
        std::vector<int> right = mergeSort(std::vector<int>(data.begin() + mid, data.end()));
        return merge(left, right);
    }

    std::vector<int> merge(const std::vector<int>& left, const std::vector<int>& right) {
        std::vector<int> result;
        size_t i = 0, j = 0;
        while (i < left.size() && j < right.size()) {
            if (left[i] <= right[j]) result.push_back(left[i++]);
            else result.push_back(right[j++]);
        }
        while (i < left.size()) result.push_back(left[i++]);
        while (j < right.size()) result.push_back(right[j++]);
        return result;
    }
};

class BubbleSort : public SortStrategy {
public:
    void sort(std::vector<int>& data) override {
        size_t n = data.size();
        for (size_t i = 0; i + 1 < n; i++) {
            for (size_t j = 0; j + 1 < n - i; j++) {
                if (data[j] > data[j + 1]) std::swap(data[j], data[j + 1]);
            }
        }
    }
};

// Sorter composes a strategy, not inherits one
class DataSorter {
private:
    std::shared_ptr<SortStrategy> strategy;

public:
    DataSorter(std::shared_ptr<SortStrategy> strategy) : strategy(strategy) {}

    // Swap strategy at runtime, no class change
    void setStrategy(std::shared_ptr<SortStrategy> newStrategy) { strategy = newStrategy; }

    void sort(std::vector<int>& data) { strategy->sort(data); }
};

std::string toString(const std::vector<int>& data) {
    std::string out = "[";
    for (size_t i = 0; i < data.size(); i++) {
        if (i > 0) out += ", ";
        out += std::to_string(data[i]);
    }
    return out + "]";
}

int main() {
    std::vector<int> bigList = {5, 3, 8, 1, 9};
    std::vector<int> smallList = {4, 2, 1};

    // Usage, different strategies, same DataSorter
    DataSorter sorter(std::make_shared<QuickSort>());
    sorter.sort(bigList);
    std::cout << "Sorted big list: " << toString(bigList) << std::endl;

    sorter.setStrategy(std::make_shared<BubbleSort>());  // swap at runtime
    sorter.sort(smallList);
    std::cout << "Sorted small list: " << toString(smallList) << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

interface ISortStrategy
{
    void Sort(List<int> data);
}

class QuickSort : ISortStrategy
{
    public void Sort(List<int> data) { QuickSortRange(data, 0, data.Count - 1); }

    private void QuickSortRange(List<int> data, int low, int high)
    {
        if (low < high)
        {
            int pivot = data[high];
            int i = low - 1;
            for (int j = low; j < high; j++)
            {
                if (data[j] < pivot)
                {
                    i++;
                    int tmp = data[i]; data[i] = data[j]; data[j] = tmp;
                }
            }
            int t = data[i + 1]; data[i + 1] = data[high]; data[high] = t;
            int p = i + 1;
            QuickSortRange(data, low, p - 1);
            QuickSortRange(data, p + 1, high);
        }
    }
}

class MergeSort : ISortStrategy
{
    public void Sort(List<int> data)
    {
        List<int> sorted = MergeSortList(data);
        for (int i = 0; i < data.Count; i++) data[i] = sorted[i];
    }

    private List<int> MergeSortList(List<int> list)
    {
        if (list.Count <= 1) return list;
        int mid = list.Count / 2;
        List<int> left = MergeSortList(list.GetRange(0, mid));
        List<int> right = MergeSortList(list.GetRange(mid, list.Count - mid));
        return Merge(left, right);
    }

    private List<int> Merge(List<int> left, List<int> right)
    {
        List<int> result = new List<int>();
        int i = 0, j = 0;
        while (i < left.Count && j < right.Count)
        {
            if (left[i] <= right[j]) result.Add(left[i++]);
            else result.Add(right[j++]);
        }
        while (i < left.Count) result.Add(left[i++]);
        while (j < right.Count) result.Add(right[j++]);
        return result;
    }
}

class BubbleSort : ISortStrategy
{
    public void Sort(List<int> data)
    {
        int n = data.Count;
        for (int i = 0; i < n - 1; i++)
        {
            for (int j = 0; j < n - 1 - i; j++)
            {
                if (data[j] > data[j + 1])
                {
                    int tmp = data[j];
                    data[j] = data[j + 1];
                    data[j + 1] = tmp;
                }
            }
        }
    }
}

class DataSorter
{
    private ISortStrategy strategy;

    public DataSorter(ISortStrategy strategy)
    {
        this.strategy = strategy;
    }

    public void SetStrategy(ISortStrategy strategy)
    {
        this.strategy = strategy;
    }

    public void Sort(List<int> data)
    {
        strategy.Sort(data);
    }
}

class Program
{
    static string Format(List<int> data)
    {
        return "[" + string.Join(", ", data) + "]";
    }

    static void Main(string[] args)
    {
        List<int> bigList = new List<int> { 5, 3, 8, 1, 9 };
        List<int> smallList = new List<int> { 4, 2, 1 };

        DataSorter sorter = new DataSorter(new QuickSort());
        sorter.Sort(bigList);
        Console.WriteLine("Sorted big list: " + Format(bigList));

        sorter.SetStrategy(new BubbleSort());
        sorter.Sort(smallList);
        Console.WriteLine("Sorted small list: " + Format(smallList));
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

type SortStrategy interface {
	Sort(data []int)
}

type QuickSort struct{}

func (q QuickSort) Sort(data []int) { q.quickSort(data, 0, len(data)-1) }

func (q QuickSort) quickSort(data []int, low, high int) {
	if low < high {
		pivot := data[high]
		i := low - 1
		for j := low; j < high; j++ {
			if data[j] < pivot {
				i++
				data[i], data[j] = data[j], data[i]
			}
		}
		data[i+1], data[high] = data[high], data[i+1]
		p := i + 1
		q.quickSort(data, low, p-1)
		q.quickSort(data, p+1, high)
	}
}

type MergeSort struct{}

func (m MergeSort) Sort(data []int) {
	sorted := m.mergeSort(data)
	copy(data, sorted)
}

func (m MergeSort) mergeSort(list []int) []int {
	if len(list) <= 1 {
		return list
	}
	mid := len(list) / 2
	left := m.mergeSort(append([]int{}, list[:mid]...))
	right := m.mergeSort(append([]int{}, list[mid:]...))
	return m.merge(left, right)
}

func (m MergeSort) merge(left, right []int) []int {
	result := []int{}
	i, j := 0, 0
	for i < len(left) && j < len(right) {
		if left[i] <= right[j] {
			result = append(result, left[i])
			i++
		} else {
			result = append(result, right[j])
			j++
		}
	}
	result = append(result, left[i:]...)
	result = append(result, right[j:]...)
	return result
}

type BubbleSort struct{}

func (b BubbleSort) Sort(data []int) {
	n := len(data)
	for i := 0; i < n-1; i++ {
		for j := 0; j < n-1-i; j++ {
			if data[j] > data[j+1] {
				data[j], data[j+1] = data[j+1], data[j]
			}
		}
	}
}

type DataSorter struct {
	strategy SortStrategy
}

func NewDataSorter(strategy SortStrategy) *DataSorter {
	return &DataSorter{strategy: strategy}
}

func (d *DataSorter) SetStrategy(strategy SortStrategy) {
	d.strategy = strategy
}

func (d *DataSorter) Sort(data []int) {
	d.strategy.Sort(data)
}

func format(data []int) string {
	parts := make([]string, len(data))
	for i, v := range data {
		parts[i] = fmt.Sprint(v)
	}
	return "[" + strings.Join(parts, ", ") + "]"
}

func main() {
	bigList := []int{5, 3, 8, 1, 9}
	smallList := []int{4, 2, 1}

	sorter := NewDataSorter(QuickSort{})
	sorter.Sort(bigList)
	fmt.Println("Sorted big list: " + format(bigList))

	sorter.SetStrategy(BubbleSort{})
	sorter.Sort(smallList)
	fmt.Println("Sorted small list: " + format(smallList))
}
```

**WHY THIS IS SO POWERFUL**

Adding a new sorting algorithm requires zero changes to `DataSorter`. You just write a new class that implements `SortStrategy`.

Open-Closed Principle satisfied open for extension (new strategies), closed for modification (`DataSorter` unchanged). This is the power of composition + interfaces.

---

## 7. Real-World Example::Payment System

A payment system needs to support multiple payment methods: credit card, UPI, wallet, net banking.

![mermaid-diagram-103.png](../images/composition/1781076238298-58094976.png)

New methods get added regularly. Inheritance makes this painful; composition makes it clean.

**javascript**

```javascript
// Interface — what every payment method must do

public interface PaymentMethod {
    PaymentResult pay(Money amount);
    boolean isAvailable();
}

// Each method is its own class
public class CreditCardPayment implements PaymentMethod {
    private final String cardNumber;
    public CreditCardPayment(String cardNumber) { this.cardNumber = cardNumber; }

    @Override public PaymentResult pay(Money amount) {
        // charge the card
        return PaymentResult.success("Charged card ending " + cardNumber.substring(12));
    }
    @Override public boolean isAvailable() { return true; }
}

public class UpiPayment implements PaymentMethod {
    private final String upiId;
    public UpiPayment(String upiId) { this.upiId = upiId; }

    @Override public PaymentResult pay(Money amount) {
        // trigger UPI
        return PaymentResult.success("UPI payment via " + upiId);
    }
    @Override public boolean isAvailable() { return true; }
}

// Order composes a PaymentMethod — doesn't inherit it
public class Order {
    private final OrderId       id;
    private final Money         total;
    private       PaymentMethod paymentMethod;  // HAS-A PaymentMethod

    public PaymentResult checkout() {
        if (!paymentMethod.isAvailable())
            throw new DomainException("Payment method not available");
        return paymentMethod.pay(total);
    }

    public void setPaymentMethod(PaymentMethod method) {
        this.paymentMethod = method;
    }
}
```

**python**

```python
class Money:
    def __init__(self, cents):
        self.cents = cents

    def __str__(self):
        return f"${self.cents / 100}"


class OrderId:
    def __init__(self, value):
        self.value = value

    def __str__(self):
        return self.value


class PaymentResult:
    def __init__(self, success, message):
        self.success = success
        self.message = message

    @staticmethod
    def success(message):
        return PaymentResult(True, message)

    def __str__(self):
        return f"{'SUCCESS' if self.success else 'FAILED'}: {self.message}"


class DomainException(Exception):
    pass


class PaymentMethod:
    def pay(self, amount):
        raise NotImplementedError

    def is_available(self):
        raise NotImplementedError


# Each method is its own class
class CreditCardPayment(PaymentMethod):
    def __init__(self, card_number):
        self.card_number = card_number

    def pay(self, amount):
        # charge the card
        return PaymentResult.success(f"Charged card ending {self.card_number[-4:]}")

    def is_available(self):
        return True


class UpiPayment(PaymentMethod):
    def __init__(self, upi_id):
        self.upi_id = upi_id

    def pay(self, amount):
        # trigger UPI
        return PaymentResult.success(f"UPI payment via {self.upi_id}")

    def is_available(self):
        return True


# Order composes a PaymentMethod, doesn't inherit it
class Order:
    def __init__(self, order_id, total, payment_method):
        self.id = order_id
        self.total = total
        self.payment_method = payment_method   # HAS-A PaymentMethod

    def checkout(self):
        if not self.payment_method.is_available():
            raise DomainException("Payment method not available")
        return self.payment_method.pay(self.total)

    def set_payment_method(self, method):
        self.payment_method = method


if __name__ == "__main__":
    order = Order(OrderId("ORD-1001"), Money(150000), CreditCardPayment("4111111111111111"))
    print(order.checkout())

    order.set_payment_method(UpiPayment("user@bank"))
    print(order.checkout())
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Order order = new Order(new OrderId("ORD-1001"), new Money(150000), new CreditCardPayment("4111111111111111"));
        System.out.println(order.checkout());

        order.setPaymentMethod(new UpiPayment("user@bank"));
        System.out.println(order.checkout());
    }
}

class Money {
    private final long cents;
    public Money(long cents) { this.cents = cents; }
    @Override public String toString() { return "$" + (cents / 100.0); }
}

class OrderId {
    private final String value;
    public OrderId(String value) { this.value = value; }
    @Override public String toString() { return value; }
}

class PaymentResult {
    private final boolean success;
    private final String message;
    private PaymentResult(boolean success, String message) { this.success = success; this.message = message; }
    public static PaymentResult success(String message) { return new PaymentResult(true, message); }
    @Override public String toString() { return (success ? "SUCCESS: " : "FAILED: ") + message; }
}

class DomainException extends RuntimeException {
    public DomainException(String message) { super(message); }
}

// Interface — what every payment method must do
interface PaymentMethod {
    PaymentResult pay(Money amount);
    boolean isAvailable();
}

// Each method is its own class
class CreditCardPayment implements PaymentMethod {
    private final String cardNumber;
    public CreditCardPayment(String cardNumber) { this.cardNumber = cardNumber; }

    @Override public PaymentResult pay(Money amount) {
        // charge the card
        return PaymentResult.success("Charged card ending " + cardNumber.substring(cardNumber.length() - 4));
    }
    @Override public boolean isAvailable() { return true; }
}

class UpiPayment implements PaymentMethod {
    private final String upiId;
    public UpiPayment(String upiId) { this.upiId = upiId; }

    @Override public PaymentResult pay(Money amount) {
        // trigger UPI
        return PaymentResult.success("UPI payment via " + upiId);
    }
    @Override public boolean isAvailable() { return true; }
}

// Order composes a PaymentMethod — doesn't inherit it
class Order {
    private final OrderId       id;
    private final Money         total;
    private       PaymentMethod paymentMethod;  // HAS-A PaymentMethod

    public Order(OrderId id, Money total, PaymentMethod paymentMethod) {
        this.id = id;
        this.total = total;
        this.paymentMethod = paymentMethod;
    }

    public PaymentResult checkout() {
        if (!paymentMethod.isAvailable())
            throw new DomainException("Payment method not available");
        return paymentMethod.pay(total);
    }

    public void setPaymentMethod(PaymentMethod method) {
        this.paymentMethod = method;
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>
#include <stdexcept>

class Money {
private:
    long cents;

public:
    Money(long cents) : cents(cents) {}
    std::string toString() const { return "$" + std::to_string(cents / 100.0); }
};

class OrderId {
private:
    std::string value;

public:
    OrderId(std::string value) : value(value) {}
    std::string toString() const { return value; }
};

class PaymentResult {
private:
    bool succeeded;
    std::string message;
    PaymentResult(bool success, std::string message) : succeeded(success), message(message) {}

public:
    static PaymentResult success(const std::string& message) { return PaymentResult(true, message); }
    std::string toString() const { return (succeeded ? "SUCCESS: " : "FAILED: ") + message; }
};

class DomainException : public std::runtime_error {
public:
    DomainException(const std::string& message) : std::runtime_error(message) {}
};

// Interface, what every payment method must do
class PaymentMethod {
public:
    virtual PaymentResult pay(const Money& amount) = 0;
    virtual bool isAvailable() = 0;
    virtual ~PaymentMethod() = default;
};

// Each method is its own class
class CreditCardPayment : public PaymentMethod {
private:
    std::string cardNumber;

public:
    CreditCardPayment(std::string cardNumber) : cardNumber(cardNumber) {}

    PaymentResult pay(const Money& amount) override {
        // charge the card
        return PaymentResult::success("Charged card ending " + cardNumber.substr(cardNumber.size() - 4));
    }
    bool isAvailable() override { return true; }
};

class UpiPayment : public PaymentMethod {
private:
    std::string upiId;

public:
    UpiPayment(std::string upiId) : upiId(upiId) {}

    PaymentResult pay(const Money& amount) override {
        // trigger UPI
        return PaymentResult::success("UPI payment via " + upiId);
    }
    bool isAvailable() override { return true; }
};

// Order composes a PaymentMethod, doesn't inherit it
class Order {
private:
    OrderId id;
    Money total;
    std::shared_ptr<PaymentMethod> paymentMethod;   // HAS-A PaymentMethod

public:
    Order(OrderId id, Money total, std::shared_ptr<PaymentMethod> paymentMethod)
        : id(id), total(total), paymentMethod(paymentMethod) {}

    PaymentResult checkout() {
        if (!paymentMethod->isAvailable())
            throw DomainException("Payment method not available");
        return paymentMethod->pay(total);
    }

    void setPaymentMethod(std::shared_ptr<PaymentMethod> method) { paymentMethod = method; }
};

int main() {
    Order order(OrderId("ORD-1001"), Money(150000), std::make_shared<CreditCardPayment>("4111111111111111"));
    std::cout << order.checkout().toString() << std::endl;

    order.setPaymentMethod(std::make_shared<UpiPayment>("user@bank"));
    std::cout << order.checkout().toString() << std::endl;

    return 0;
}
```

**csharp**

```csharp
using System;

class Money
{
    private readonly long cents;
    public Money(long cents) { this.cents = cents; }
    public override string ToString() { return "$" + (cents / 100.0); }
}

class OrderId
{
    private readonly string value;
    public OrderId(string value) { this.value = value; }
    public override string ToString() { return value; }
}

class PaymentResult
{
    private readonly bool succeeded;
    private readonly string message;

    private PaymentResult(bool succeeded, string message)
    {
        this.succeeded = succeeded;
        this.message = message;
    }

    public static PaymentResult Success(string message) { return new PaymentResult(true, message); }
    public override string ToString() { return (succeeded ? "SUCCESS: " : "FAILED: ") + message; }
}

class DomainException : Exception
{
    public DomainException(string message) : base(message) { }
}

interface IPaymentMethod
{
    PaymentResult Pay(Money amount);
    bool IsAvailable();
}

class CreditCardPayment : IPaymentMethod
{
    private readonly string cardNumber;
    public CreditCardPayment(string cardNumber) { this.cardNumber = cardNumber; }

    public PaymentResult Pay(Money amount)
    {
        return PaymentResult.Success("Charged card ending " + cardNumber.Substring(cardNumber.Length - 4));
    }

    public bool IsAvailable() { return true; }
}

class UpiPayment : IPaymentMethod
{
    private readonly string upiId;
    public UpiPayment(string upiId) { this.upiId = upiId; }

    public PaymentResult Pay(Money amount)
    {
        return PaymentResult.Success("UPI payment via " + upiId);
    }

    public bool IsAvailable() { return true; }
}

class Order
{
    private readonly OrderId id;
    private readonly Money total;
    private IPaymentMethod paymentMethod;

    public Order(OrderId id, Money total, IPaymentMethod paymentMethod)
    {
        this.id = id;
        this.total = total;
        this.paymentMethod = paymentMethod;
    }

    public PaymentResult Checkout()
    {
        if (!paymentMethod.IsAvailable())
            throw new DomainException("Payment method not available");
        return paymentMethod.Pay(total);
    }

    public void SetPaymentMethod(IPaymentMethod method)
    {
        this.paymentMethod = method;
    }
}

class Program
{
    static void Main(string[] args)
    {
        Order order = new Order(new OrderId("ORD-1001"), new Money(150000), new CreditCardPayment("4111111111111111"));
        Console.WriteLine(order.Checkout());

        order.SetPaymentMethod(new UpiPayment("user@bank"));
        Console.WriteLine(order.Checkout());
    }
}
```

**go**

```go
package main

import (
	"errors"
	"fmt"
)

type Money struct {
	cents int64
}

func NewMoney(cents int64) Money { return Money{cents: cents} }

func (m Money) String() string { return fmt.Sprintf("$%.1f", float64(m.cents)/100.0) }

type OrderId struct {
	value string
}

func NewOrderId(value string) OrderId { return OrderId{value: value} }

func (o OrderId) String() string { return o.value }

type PaymentResult struct {
	success bool
	message string
}

func Success(message string) PaymentResult { return PaymentResult{success: true, message: message} }

func (p PaymentResult) String() string {
	if p.success {
		return "SUCCESS: " + p.message
	}
	return "FAILED: " + p.message
}

var ErrPaymentUnavailable = errors.New("Payment method not available")

type PaymentMethod interface {
	Pay(amount Money) PaymentResult
	IsAvailable() bool
}

type CreditCardPayment struct {
	cardNumber string
}

func (c CreditCardPayment) Pay(amount Money) PaymentResult {
	return Success("Charged card ending " + c.cardNumber[len(c.cardNumber)-4:])
}

func (c CreditCardPayment) IsAvailable() bool { return true }

type UpiPayment struct {
	upiId string
}

func (u UpiPayment) Pay(amount Money) PaymentResult {
	return Success("UPI payment via " + u.upiId)
}

func (u UpiPayment) IsAvailable() bool { return true }

type Order struct {
	id            OrderId
	total         Money
	paymentMethod PaymentMethod
}

func NewOrder(id OrderId, total Money, paymentMethod PaymentMethod) *Order {
	return &Order{id: id, total: total, paymentMethod: paymentMethod}
}

func (o *Order) Checkout() (PaymentResult, error) {
	if !o.paymentMethod.IsAvailable() {
		return PaymentResult{}, ErrPaymentUnavailable
	}
	return o.paymentMethod.Pay(o.total), nil
}

func (o *Order) SetPaymentMethod(method PaymentMethod) {
	o.paymentMethod = method
}

func main() {
	order := NewOrder(NewOrderId("ORD-1001"), NewMoney(150000), CreditCardPayment{cardNumber: "4111111111111111"})
	result, err := order.Checkout()
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Println(result)

	order.SetPaymentMethod(UpiPayment{upiId: "user@bank"})
	result, err = order.Checkout()
	if err != nil {
		fmt.Println(err)
		return
	}
	fmt.Println(result)
}
```

The `Order` class does not directly know how to process a credit card payment or a UPI payment.

Instead, it contains a `PaymentMethod` object. This means the order can work with any payment method that follows the `PaymentMethod` interface.

For example, if the customer chooses a credit card, the order uses `CreditCardPayment`.

If the customer chooses UPI, the order uses `UpiPayment`. The checkout logic inside `Order` remains exactly the same.

The biggest advantage is flexibility. If a new payment method such as Wallet, PayPal, or Net Banking is added later, you simply create a new class that implements `PaymentMethod`.

The `Order` class does not need any modification.

> In simple words, **Order HAS-A PaymentMethod**, and that payment method can be swapped at runtime. This makes the system easy to extend and maintain.

---

## 8. When Inheritance is the Right Choice

Composition is usually better but inheritance has legitimate uses. The key question is: does the "**is-a**" relationship hold up under substitution?

![image.png](../images/composition/1781076238461-404659255.png)

**THE LISKOV TEST**

Before using inheritance, ask: **"Can I replace every use of the parent with an instance of the child without breaking anything?"** If yes inheritance is safe. If no use composition or let both implement a shared interface.

---

## 9. Common Mistakes

- Mistake 1: Inheriting just to reuse one method**

Extending a class just to get one useful method drags in everything else all the fields, all the other methods, all the coupling. Compose instead: extract that one method into an interface and inject it.

**1. INHERITING LOGGER JUST TO GET LOG()**

**javascript**

```javascript
class OrderService extends Logger {  // just wanted log() — now coupled to Logger

    public void placeOrder(...) {
        log("placing order");  // the one thing it needed
    }
}
```

**python**

```python
class Logger:
    def log(self, message):
        print(f"[LOG] {message}")


class OrderService(Logger):   # just wanted log(), now coupled to Logger
    def place_order(self, item):
        self.log("placing order")   # the one thing it needed
        print(f"Order placed: {item}")


if __name__ == "__main__":
    service = OrderService()
    service.place_order("Laptop")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService();
        service.placeOrder("Laptop");
    }
}

class Logger {
    public void log(String message) {
        System.out.println("[LOG] " + message);
    }
}

class OrderService extends Logger {  // just wanted log() — now coupled to Logger

    public void placeOrder(String item) {
        log("placing order");  // the one thing it needed
        System.out.println("Order placed: " + item);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>

class Logger {
public:
    void log(const std::string& message) {
        std::cout << "[LOG] " << message << std::endl;
    }
};

class OrderService : public Logger {   // just wanted log(), now coupled to Logger
public:
    void placeOrder(const std::string& item) {
        log("placing order");   // the one thing it needed
        std::cout << "Order placed: " << item << std::endl;
    }
};

int main() {
    OrderService service;
    service.placeOrder("Laptop");
    return 0;
}
```

**csharp**

```csharp
using System;

class Logger
{
    public void Log(string message)
    {
        Console.WriteLine("[LOG] " + message);
    }
}

class OrderService : Logger
{
    public void PlaceOrder(string item)
    {
        Log("placing order");
        Console.WriteLine("Order placed: " + item);
    }
}

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService();
        service.PlaceOrder("Laptop");
    }
}
```

**go**

```go
package main

import "fmt"

type Logger struct{}

func (l *Logger) Log(message string) {
	fmt.Println("[LOG] " + message)
}

type OrderService struct {
	Logger
}

func (s *OrderService) PlaceOrder(item string) {
	s.Log("placing order")
	fmt.Println("Order placed: " + item)
}

func main() {
	service := &OrderService{}
	service.PlaceOrder("Laptop")
}
```

**2. INJECT THE LOGGER AS A DEPENDENCY**

**javascript**

```javascript
class OrderService {

    private final Logger logger;  // HAS-A Logger — not IS-A Logger

    public OrderService(Logger logger) { this.logger = logger; }

    public void placeOrder(...) {
        logger.log("placing order");
    }
}
```

**python**

```python
class Logger:
    def log(self, message):
        print(f"[LOG] {message}")


class OrderService:
    def __init__(self, logger):
        self.logger = logger   # HAS-A Logger, not IS-A Logger

    def place_order(self, item):
        self.logger.log("placing order")
        print(f"Order placed: {item}")


if __name__ == "__main__":
    service = OrderService(Logger())
    service.place_order("Laptop")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService(new Logger());
        service.placeOrder("Laptop");
    }
}

class Logger {
    public void log(String message) {
        System.out.println("[LOG] " + message);
    }
}

class OrderService {

    private final Logger logger;  // HAS-A Logger — not IS-A Logger

    public OrderService(Logger logger) { this.logger = logger; }

    public void placeOrder(String item) {
        logger.log("placing order");
        System.out.println("Order placed: " + item);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class Logger {
public:
    void log(const std::string& message) {
        std::cout << "[LOG] " << message << std::endl;
    }
};

class OrderService {
private:
    std::shared_ptr<Logger> logger;   // HAS-A Logger, not IS-A Logger

public:
    OrderService(std::shared_ptr<Logger> logger) : logger(logger) {}

    void placeOrder(const std::string& item) {
        logger->log("placing order");
        std::cout << "Order placed: " << item << std::endl;
    }
};

int main() {
    OrderService service(std::make_shared<Logger>());
    service.placeOrder("Laptop");
    return 0;
}
```

**csharp**

```csharp
using System;

class Logger
{
    public void Log(string message)
    {
        Console.WriteLine("[LOG] " + message);
    }
}

class OrderService
{
    private readonly Logger logger;

    public OrderService(Logger logger) { this.logger = logger; }

    public void PlaceOrder(string item)
    {
        logger.Log("placing order");
        Console.WriteLine("Order placed: " + item);
    }
}

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService(new Logger());
        service.PlaceOrder("Laptop");
    }
}
```

**go**

```go
package main

import "fmt"

type Logger struct{}

func (l *Logger) Log(message string) {
	fmt.Println("[LOG] " + message)
}

type OrderService struct {
	logger *Logger
}

func NewOrderService(logger *Logger) *OrderService {
	return &OrderService{logger: logger}
}

func (s *OrderService) PlaceOrder(item string) {
	s.logger.Log("placing order")
	fmt.Println("Order placed: " + item)
}

func main() {
	service := NewOrderService(&Logger{})
	service.PlaceOrder("Laptop")
}
```

- Mistake 2: Deep inheritance chains**

`A → B → C → D → E` any change in A ripples through everything. At 4+ levels deep, no one can reason about what a subclass actually does without reading the entire chain. Flatten the hierarchy. If subclasses share behaviour, extract it into a composed component.

- Mistake 3: Overriding to break parent behaviour**

If a subclass overrides a method to do nothing, or to throw an exception for an operation the parent supports, it's violating Liskov Substitution. The subclass is no longer truly "is-a" the parent. Composition is the fix.

- Mistake 4: Using composition but still coupling tightly**

Composing concrete classes instead of interfaces couples you to the implementation. Always compose against interfaces the actual class injected can change without touching the containing class.

**1. COMPOSED AGAINST A CONCRETE CLASS: TIGHTLY COUPLED**

**javascript**

```javascript
class OrderService {
    private final MySQLOrderRepository repo;  // tied to MySQL
}
```

**python**

```python
class MySQLOrderRepository:
    def save(self, order):
        print(f"Saving order to MySQL: {order}")


class OrderService:
    def __init__(self, repo):
        self.repo = repo   # tied to MySQL

    def place_order(self, order):
        self.repo.save(order)


if __name__ == "__main__":
    service = OrderService(MySQLOrderRepository())
    service.place_order("Laptop")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService(new MySQLOrderRepository());
        service.placeOrder("Laptop");
    }
}

class MySQLOrderRepository {
    public void save(String order) {
        System.out.println("Saving order to MySQL: " + order);
    }
}

class OrderService {
    private final MySQLOrderRepository repo;  // tied to MySQL

    public OrderService(MySQLOrderRepository repo) { this.repo = repo; }

    public void placeOrder(String order) {
        repo.save(order);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class MySQLOrderRepository {
public:
    void save(const std::string& order) {
        std::cout << "Saving order to MySQL: " << order << std::endl;
    }
};

class OrderService {
private:
    std::shared_ptr<MySQLOrderRepository> repo;   // tied to MySQL

public:
    OrderService(std::shared_ptr<MySQLOrderRepository> repo) : repo(repo) {}

    void placeOrder(const std::string& order) {
        repo->save(order);
    }
};

int main() {
    OrderService service(std::make_shared<MySQLOrderRepository>());
    service.placeOrder("Laptop");
    return 0;
}
```

**csharp**

```csharp
using System;

class MySQLOrderRepository
{
    public void Save(string order)
    {
        Console.WriteLine("Saving order to MySQL: " + order);
    }
}

class OrderService
{
    private readonly MySQLOrderRepository repo;

    public OrderService(MySQLOrderRepository repo) { this.repo = repo; }

    public void PlaceOrder(string order)
    {
        repo.Save(order);
    }
}

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService(new MySQLOrderRepository());
        service.PlaceOrder("Laptop");
    }
}
```

**go**

```go
package main

import "fmt"

type MySQLOrderRepository struct{}

func (r *MySQLOrderRepository) Save(order string) {
	fmt.Println("Saving order to MySQL: " + order)
}

type OrderService struct {
	repo *MySQLOrderRepository
}

func NewOrderService(repo *MySQLOrderRepository) *OrderService {
	return &OrderService{repo: repo}
}

func (s *OrderService) PlaceOrder(order string) {
	s.repo.Save(order)
}

func main() {
	service := NewOrderService(&MySQLOrderRepository{})
	service.PlaceOrder("Laptop")
}
```

**2. COMPOSED AGAINST AN INTERFACE: LOOSELY COUPLED**

**javascript**

```javascript
class OrderService {
    private final OrderRepository repo;  // any implementation works
}

```

**python**

```python
class OrderRepository:
    def save(self, order):
        raise NotImplementedError


class MySQLOrderRepository(OrderRepository):
    def save(self, order):
        print(f"Saving order to MySQL: {order}")


class OrderService:
    def __init__(self, repo):
        self.repo = repo   # any implementation works

    def place_order(self, order):
        self.repo.save(order)


if __name__ == "__main__":
    service = OrderService(MySQLOrderRepository())
    service.place_order("Laptop")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        OrderService service = new OrderService(new MySQLOrderRepository());
        service.placeOrder("Laptop");
    }
}

interface OrderRepository {
    void save(String order);
}

class MySQLOrderRepository implements OrderRepository {
    @Override public void save(String order) {
        System.out.println("Saving order to MySQL: " + order);
    }
}

class OrderService {
    private final OrderRepository repo;  // any implementation works

    public OrderService(OrderRepository repo) { this.repo = repo; }

    public void placeOrder(String order) {
        repo.save(order);
    }
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <memory>

class OrderRepository {
public:
    virtual void save(const std::string& order) = 0;
    virtual ~OrderRepository() = default;
};

class MySQLOrderRepository : public OrderRepository {
public:
    void save(const std::string& order) override {
        std::cout << "Saving order to MySQL: " << order << std::endl;
    }
};

class OrderService {
private:
    std::shared_ptr<OrderRepository> repo;   // any implementation works

public:
    OrderService(std::shared_ptr<OrderRepository> repo) : repo(repo) {}

    void placeOrder(const std::string& order) {
        repo->save(order);
    }
};

int main() {
    OrderService service(std::make_shared<MySQLOrderRepository>());
    service.placeOrder("Laptop");
    return 0;
}
```

**csharp**

```csharp
using System;

interface IOrderRepository
{
    void Save(string order);
}

class MySQLOrderRepository : IOrderRepository
{
    public void Save(string order)
    {
        Console.WriteLine("Saving order to MySQL: " + order);
    }
}

class OrderService
{
    private readonly IOrderRepository repo;

    public OrderService(IOrderRepository repo) { this.repo = repo; }

    public void PlaceOrder(string order)
    {
        repo.Save(order);
    }
}

class Program
{
    static void Main(string[] args)
    {
        OrderService service = new OrderService(new MySQLOrderRepository());
        service.PlaceOrder("Laptop");
    }
}
```

**go**

```go
package main

import "fmt"

type OrderRepository interface {
	Save(order string)
}

type MySQLOrderRepository struct{}

func (r *MySQLOrderRepository) Save(order string) {
	fmt.Println("Saving order to MySQL: " + order)
}

type OrderService struct {
	repo OrderRepository
}

func NewOrderService(repo OrderRepository) *OrderService {
	return &OrderService{repo: repo}
}

func (s *OrderService) PlaceOrder(order string) {
	s.repo.Save(order)
}

func main() {
	service := NewOrderService(&MySQLOrderRepository{})
	service.PlaceOrder("Laptop")
}
```

---

## 10. Summary

- ****Composition** = building a class by containing instances of other classes. "A has-a B" rather than "A is-a B".
- **Composition gives you loose coupling, swappable parts, runtime flexibility, and independent testability. Inheritance gives you tight coupling and a rigid hierarchy.
- **Inheritance is permanent and decided at compile time. Composition can change at runtime swap an implementation without changing the containing class.
- **The fragile base class problem: changing a parent breaks all its children. Composition avoids this parts only know about their own interface.
- **Compose against **interfaces**, not concrete classes. This gives you all the flexibility of composition with the ability to swap implementations.
- **The Strategy pattern is composition in its purest form define behaviour as an interface, inject the implementation, swap at will.
- **Inheritance is right when the "is-a" relationship holds under Liskov Substitution every child can substitute its parent without breaking anything.
- **Don't inherit just to reuse one method. Inject the dependency instead. Don't build deep chains (A→B→C→D) flatten with composition.
- **"Favour composition over inheritance" Gang of Four, 1994. Still the most useful single design principle in OOP.
