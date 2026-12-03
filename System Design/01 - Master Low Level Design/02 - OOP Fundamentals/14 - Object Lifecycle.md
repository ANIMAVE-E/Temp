# Object Lifecycle

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/object-lifecycle

An object's life has four stages. Everything else in this topic is a detail of one of these four.

![image.png](../images/object-lifecycle/b18093ad-5f9f-43a5-8110-9a184b7742bb.png)

> **Note**
> 
> **ANALOGY: A HOTEL GUEST**
> 
> A guest **checks in** (creation) → **uses the room** (in use) → **checks out** (unreachable  no more key) → hotel **cleans and reassigns the room** (garbage collection). 
> 
> The room (memory) is available for the next guest only after housekeeping is done.

---

## 1. Phase 1: Creation

An object's life starts the moment you write `new`. Under the hood, three things happen in order:

![image.png](../images/object-lifecycle/fae6d6fc-1fa7-4438-b7e7-20ca40ded73f.png)

1. Memory is allocated:** The JVM creates space for the new object in the heap.
2. Default initialization happens:** All instance variables get default values (`0`,`false`,`null`, etc.).
3. Constructor executes:** The constructor runs and assigns the actual values defined by your program.

**javascript**

```javascript
public class Car {
    String brand;
    int    speed;

    public Car(String brand, int speed) {
        this.brand = brand;   // step ③ — your values replace defaults
        this.speed = speed;
    }
}

Car myCar = new Car("Toyota", 180);
// Step ①: JVM allocates memory on the heap for a Car object
// Step ②: brand = null, speed = 0  (defaults)
// Step ③: brand = "Toyota", speed = 180  (constructor runs)
```

**python**

```python
class Car:
    def __init__(self, brand, speed):
        self.brand = brand   # step 3, your values replace defaults
        self.speed = speed


if __name__ == "__main__":
    my_car = Car("Toyota", 180)
    # Step 1: Python allocates memory on the heap for a Car object
    # Step 2: there is no separate default-init step, __init__ runs immediately
    # Step 3: brand = "Toyota", speed = 180 (constructor runs)
    print(my_car.brand, my_car.speed)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Car myCar = new Car("Toyota", 180);
        // Step 1: JVM allocates memory on the heap for a Car object
        // Step 2: brand = null, speed = 0 (defaults)
        // Step 3: brand = "Toyota", speed = 180 (constructor runs)
        System.out.println(myCar.brand + " " + myCar.speed);
    }
}

class Car {
    String brand;
    int    speed;

    public Car(String brand, int speed) {
        this.brand = brand;   // step 3, your values replace defaults
        this.speed = speed;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Car {
public:
    string brand;
    int speed;

    Car(string brand, int speed) {
        this->brand = brand;   // step 2, constructor runs right after allocation
        this->speed = speed;
    }
};

int main() {
    Car* myCar = new Car("Toyota", 180);
    // Step 1: heap memory allocated for a Car object
    // Step 2: constructor runs, brand = "Toyota", speed = 180
    cout << myCar->brand << " " << myCar->speed << endl;
    delete myCar;
    return 0;
}
```

**csharp**

```csharp
using System;

class Car
{
    public string Brand;
    public int Speed;

    public Car(string brand, int speed)
    {
        Brand = brand;
        Speed = speed;
    }
}

class Program
{
    static void Main(string[] args)
    {
        Car myCar = new Car("Toyota", 180);
        Console.WriteLine(myCar.Brand + " " + myCar.Speed);
    }
}

```

**go**

```go
package main

import "fmt"

type Car struct {
	brand string
	speed int
}

func newCar(brand string, speed int) *Car {
	return &Car{brand: brand, speed: speed}
}

func main() {
	myCar := newCar("Toyota", 180)
	fmt.Println(myCar.brand, myCar.speed)
}

```

**WHAT MYCAR ACTUALLY HOLDS**

`myCar` is a variable on the stack. It doesn't hold the object it holds a **reference** (address) to the object sitting on the heap. The object and the variable are two separate things.

![image.png](../images/object-lifecycle/9972bd71-7d90-484d-ae8f-1a93c574e059.png)

---

## 2. Phase 2: In Use

Once created, an object lives as long as something holds a reference to it. During this phase you call methods, read fields, and change state.

**javascript**

```javascript
myCar.speed = 200;                 // changing state
String info = myCar.brand;        // reading state
myCar.accelerate();               // calling a method
```

**python**

```python
class Car:
    def __init__(self, brand, speed):
        self.brand = brand
        self.speed = speed

    def accelerate(self):
        self.speed += 10


if __name__ == "__main__":
    my_car = Car("Toyota", 180)
    my_car.speed = 200                  # changing state
    info = my_car.brand                 # reading state
    my_car.accelerate()                 # calling a method
    print(my_car.speed)
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Car myCar = new Car("Toyota", 180);
        myCar.speed = 200;                 // changing state
        String info = myCar.brand;        // reading state
        myCar.accelerate();               // calling a method
        System.out.println(myCar.speed);
    }
}

class Car {
    String brand;
    int speed;

    Car(String brand, int speed) {
        this.brand = brand;
        this.speed = speed;
    }

    void accelerate() {
        speed += 10;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Car {
public:
    string brand;
    int speed;

    Car(string brand, int speed) : brand(brand), speed(speed) {}

    void accelerate() {
        speed += 10;
    }
};

int main() {
    Car myCar("Toyota", 180);
    myCar.speed = 200;                 // changing state
    string info = myCar.brand;        // reading state
    myCar.accelerate();               // calling a method
    cout << myCar.speed << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Car
{
    public string Brand;
    public int Speed;

    public Car(string brand, int speed)
    {
        Brand = brand;
        Speed = speed;
    }

    public void Accelerate()
    {
        Speed += 10;
    }
}

class Program
{
    static void Main(string[] args)
    {
        Car myCar = new Car("Toyota", 180);
        myCar.Speed = 200;
        string info = myCar.Brand;
        myCar.Accelerate();
        Console.WriteLine(myCar.Speed);
    }
}

```

**go**

```go
package main

import "fmt"

type Car struct {
	brand string
	speed int
}

func newCar(brand string, speed int) *Car {
	return &Car{brand: brand, speed: speed}
}

func (c *Car) accelerate() {
	c.speed += 10
}

func main() {
	myCar := newCar("Toyota", 180)
	myCar.speed = 200
	info := myCar.brand
	_ = info
	myCar.accelerate()
	fmt.Println(myCar.speed)
}

```

An object can be referenced by many variables at once. All of them see the same object.

**javascript**

```javascript
Car myCar  = new Car("Toyota", 180);
Car alsoMyCar = myCar;            // both point to the SAME object
alsoMyCar.speed = 250;
System.out.println(myCar.speed);  // prints 250 — it's the same object
```

**python**

```python
class Car:
    def __init__(self, brand, speed):
        self.brand = brand
        self.speed = speed


if __name__ == "__main__":
    my_car = Car("Toyota", 180)
    also_my_car = my_car             # both point to the SAME object
    also_my_car.speed = 250
    print(my_car.speed)               # prints 250, it is the same object
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        Car myCar  = new Car("Toyota", 180);
        Car alsoMyCar = myCar;            // both point to the SAME object
        alsoMyCar.speed = 250;
        System.out.println(myCar.speed);  // prints 250, it is the same object
    }
}

class Car {
    String brand;
    int speed;

    Car(String brand, int speed) {
        this.brand = brand;
        this.speed = speed;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Car {
public:
    string brand;
    int speed;

    Car(string brand, int speed) : brand(brand), speed(speed) {}
};

int main() {
    Car* myCar = new Car("Toyota", 180);
    Car* alsoMyCar = myCar;            // both point to the SAME object
    alsoMyCar->speed = 250;
    cout << myCar->speed << endl;      // prints 250, it is the same object
    delete myCar;
    return 0;
}
```

**csharp**

```csharp
using System;

class Car
{
    public string Brand;
    public int Speed;

    public Car(string brand, int speed)
    {
        Brand = brand;
        Speed = speed;
    }
}

class Program
{
    static void Main(string[] args)
    {
        Car myCar = new Car("Toyota", 180);
        Car alsoMyCar = myCar;
        alsoMyCar.Speed = 250;
        Console.WriteLine(myCar.Speed);
    }
}

```

**go**

```go
package main

import "fmt"

type Car struct {
	brand string
	speed int
}

func newCar(brand string, speed int) *Car {
	return &Car{brand: brand, speed: speed}
}

func main() {
	myCar := newCar("Toyota", 180)
	alsoMyCar := myCar
	alsoMyCar.speed = 250
	fmt.Println(myCar.speed)
}

```

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-content-images/13e5d2ff-8064-4c5d-9d0d-467a65d08d8c.png

---

## 3. Phase 3: Becoming Unreachable

An object becomes **unreachable** when no variable in the program holds a reference to it anymore. At this point the object is useless but the memory is not yet freed. It is now *eligible for garbage collection*.

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-content-images/dcc1f288-ca87-484b-8193-4b46a3311adf.png

Three common ways an object loses all its references:

**javascript**

```javascript
// 1. Variable goes out of scope
void placeOrder() {
    Car deliveryCar = new Car("Ford", 120);
}  // ← deliveryCar goes out of scope here. Object is unreachable.

// 2. Variable reassigned to a different object
Car car = new Car("Honda", 100);
car = new Car("BMW", 200);  // Honda Car is now unreachable

// 3. Variable explicitly set to null
Car temp = new Car("Kia", 90);
temp = null;  // Kia Car is now unreachable
```

**python**

```python
class Car:
    def __init__(self, brand, speed):
        self.brand = brand
        self.speed = speed


def place_order():
    delivery_car = Car("Ford", 120)
    # delivery_car goes out of scope when the function returns, object becomes unreachable


if __name__ == "__main__":
    place_order()

    car = Car("Honda", 100)
    car = Car("BMW", 200)          # Honda Car is now unreachable

    temp = Car("Kia", 90)
    temp = None                     # Kia Car is now unreachable
    print("done")
```

**java**

```java
public class Main {
    static void placeOrder() {
        Car deliveryCar = new Car("Ford", 120);
    }  // deliveryCar goes out of scope here. Object is unreachable.

    public static void main(String[] args) {
        placeOrder();

        Car car = new Car("Honda", 100);
        car = new Car("BMW", 200);  // Honda Car is now unreachable

        Car temp = new Car("Kia", 90);
        temp = null;  // Kia Car is now unreachable
        System.out.println("done");
    }
}

class Car {
    String brand;
    int speed;

    Car(String brand, int speed) {
        this.brand = brand;
        this.speed = speed;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
using namespace std;

class Car {
public:
    string brand;
    int speed;

    Car(string brand, int speed) : brand(brand), speed(speed) {}
};

void placeOrder() {
    auto deliveryCar = make_shared<Car>("Ford", 120);
}  // deliveryCar goes out of scope here, reference count drops to 0

int main() {
    placeOrder();

    auto car = make_shared<Car>("Honda", 100);
    car = make_shared<Car>("BMW", 200);  // Honda Car's reference count drops to 0

    auto temp = make_shared<Car>("Kia", 90);
    temp = nullptr;  // Kia Car's reference count drops to 0
    cout << "done" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Car
{
    public string Brand;
    public int Speed;

    public Car(string brand, int speed)
    {
        Brand = brand;
        Speed = speed;
    }
}

class Program
{
    static void PlaceOrder()
    {
        Car deliveryCar = new Car("Ford", 120);
    }

    static void Main(string[] args)
    {
        PlaceOrder();

        Car car = new Car("Honda", 100);
        car = new Car("BMW", 200);

        Car temp = new Car("Kia", 90);
        temp = null;
        Console.WriteLine("done");
    }
}

```

**go**

```go
package main

import "fmt"

type Car struct {
	brand string
	speed int
}

func newCar(brand string, speed int) *Car {
	return &Car{brand: brand, speed: speed}
}

func placeOrder() {
	deliveryCar := newCar("Ford", 120)
	_ = deliveryCar
}

func main() {
	placeOrder()

	car := newCar("Honda", 100)
	car = newCar("BMW", 200)
	_ = car

	temp := newCar("Kia", 90)
	temp = nil
	_ = temp
	fmt.Println("done")
}

```

---

## 4. Phase 4: Garbage Collection

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-content-images/57fc493f-520d-42b1-8b4a-d2a1e4d4c96f.png

Java manages memory automatically through a Garbage Collector (GC)**. You never call `free()` like in C. The GC runs in the background, finds objects with no references, and reclaims their memory.

> **Note**
> 
> **ANALOGY: HOTEL HOUSEKEEPING**Once a guest checks out (no more reference), the room doesn't magically clean itself the moment they leave. 
> 
> Housekeeping (the GC) comes around on its own schedule, checks which rooms are empty, and cleans them for the next guest. 
> 
> You don't control when you just guarantee the room will eventually be cleaned.

Key things to understand about GC:

![ChatGPT Image Jun 2, 2026 at 03_46_39 PM.png](../images/object-lifecycle/4e878b08-a1d2-4b2d-8589-7878a6a97db4.png)

You cansuggest *GC with`System.gc()`but the JVM is free to ignore it. Don't rely on it. Design your code so objects become unreachable naturally the GC handles the rest.

---

## 5. Stack vs Heap

This trips up a lot of beginners. The short version:

https://algorithmxlr8-assets-images.s3.ap-south-1.amazonaws.com/lld-content-images/e8dea6d6-b236-4df8-b856-affd94116d48.png

ANALOGY: WHITEBOARD VS WAREHOUSE**

The stack is a whiteboard you write on it while working, erase it when done, fast and temporary. The heap is a warehouse objects are stored there for as long as needed, removed only when nobody wants them anymore.

**javascript**

```javascript
void checkout() {
    int count = 3;                    // primitive → lives on the stack
    Car car = new Car("BMW", 200);  // car (ref) → stack; Car object → heap
}  // count and car ref erased; Car object on heap now eligible for GC
```

**python**

```python
class Car:
    def __init__(self, brand, speed):
        self.brand = brand
        self.speed = speed


def checkout():
    count = 3                          # a local name, unbound when the function returns
    car = Car("BMW", 200)              # the name car goes away too, the object becomes unreachable


if __name__ == "__main__":
    checkout()
    print("done")
```

**java**

```java
public class Main {
    static void checkout() {
        int count = 3;                    // primitive, lives on the stack
        Car car = new Car("BMW", 200);  // car (ref) on the stack; Car object on the heap
    }  // count and car ref erased; Car object on heap now eligible for GC

    public static void main(String[] args) {
        checkout();
        System.out.println("done");
    }
}

class Car {
    String brand;
    int speed;

    Car(String brand, int speed) {
        this.brand = brand;
        this.speed = speed;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Car {
public:
    string brand;
    int speed;

    Car(string brand, int speed) : brand(brand), speed(speed) {}
};

void checkout() {
    int count = 3;              // primitive, lives on the stack
    Car car("BMW", 200);        // in C++ the whole object lives on the stack here, not the heap
}  // count and car are both destroyed automatically here, deterministically

int main() {
    checkout();
    cout << "done" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Car
{
    public string Brand;
    public int Speed;

    public Car(string brand, int speed)
    {
        Brand = brand;
        Speed = speed;
    }
}

class Program
{
    static void Checkout()
    {
        int count = 3;
        Car car = new Car("BMW", 200);
    }

    static void Main(string[] args)
    {
        Checkout();
        Console.WriteLine("done");
    }
}

```

**go**

```go
package main

import "fmt"

type Car struct {
	brand string
	speed int
}

func newCar(brand string, speed int) *Car {
	return &Car{brand: brand, speed: speed}
}

func checkout() {
	count := 3
	car := newCar("BMW", 200)
	_, _ = count, car
}

func main() {
	checkout()
	fmt.Println("done")
}

```

---

## 6. finalize(): The Old Cleanup Hook

Java used to provide a method called `finalize()` that the GC would call just before destroying an object. The idea: you could do last-minute cleanup there (close a file, release a resource).

![Timeline showing finalize only runs if the GC happens to run before JVM exit, otherwise it never executes](../images/object-lifecycle/1783512784783-321470876.png)

**javascript**

```javascript
// Old pattern — DO NOT use in new code
@Override
protected void finalize() throws Throwable {
    // cleanup code here
}
```

**python**

```python
import gc


class LegacyResource:
    def __del__(self):
        pass  # old pattern, timing not guaranteed, avoid relying on this for cleanup


if __name__ == "__main__":
    r = LegacyResource()
    r = None
    gc.collect()
    print("finalize() timing cannot be guaranteed")

```

**java**

```java
public class Main {
    public static void main(String[] args) {
        LegacyResource r = new LegacyResource();
        r = null;
        System.gc();
        System.out.println("finalize() timing cannot be guaranteed");
    }
}

class LegacyResource {
    // Old pattern, DO NOT use in new code
    @Override
    protected void finalize() throws Throwable {
        // cleanup code here
    }
}

```

**cpp**

```cpp
#include <iostream>
using namespace std;

class LegacyResource {
public:
    ~LegacyResource() {
        // unlike Java's finalize() or Python's __del__, a C++ destructor
        // runs deterministically the instant the object goes out of scope
    }
};

int main() {
    {
        LegacyResource r;
    }  // destructor runs right here, guaranteed
    cout << "finalize() timing cannot be guaranteed" << endl;
    return 0;
}

```

**csharp**

```csharp
using System;

class LegacyResource
{
    ~LegacyResource()
    {
    }
}

class Program
{
    static void Main(string[] args)
    {
        LegacyResource r = new LegacyResource();
        r = null;
        GC.Collect();
        Console.WriteLine("finalize() timing cannot be guaranteed");
    }
}

```

**go**

```go
package main

import (
	"fmt"
	"runtime"
)

type LegacyResource struct {
	name string
}

func main() {
	r := &LegacyResource{name: "legacy"}
	runtime.SetFinalizer(r, func(lr *LegacyResource) {})
	r = nil
	runtime.GC()
	fmt.Println("finalize() timing cannot be guaranteed")
}

```

> `finalize() `is **deprecated since Java 9**and removed in Java 18. It's unpredictable (you don't know when it runs), slow (delays GC), and dangerous (can accidentally resurrect objects). Never use it in new code.

### What to use instead

Use `try-with-resources` for anything that needs cleanup (files, connections, streams). It's guaranteed, immediate, and clean.

**javascript**

```javascript
// Modern approach — guaranteed cleanup
try (BufferedReader reader = new BufferedReader(new FileReader("data.txt"))) {
    // use reader
}  // reader.close() called automatically here, even if an exception occurs
```

**python**

```python
import io


if __name__ == "__main__":
    with io.StringIO("hello") as reader:
        print(reader.readline())
    # reader.close() called automatically here, even if an exception occurs

```

**java**

```java
import java.io.*;

public class Main {
    public static void main(String[] args) throws IOException {
        try (BufferedReader reader = new BufferedReader(new StringReader("hello"))) {
            System.out.println(reader.readLine());
        }  // reader.close() called automatically here, even if an exception occurs
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

int main() {
    {
        istringstream reader("hello");
        string line;
        getline(reader, line);
        cout << line << endl;
    }  // reader's destructor releases it automatically here
    return 0;
}

```

**csharp**

```csharp
using System;
using System.IO;

class Program
{
    static void Main(string[] args)
    {
        using (StringReader reader = new StringReader("hello"))
        {
            Console.WriteLine(reader.ReadLine());
        }
    }
}

```

**go**

```go
package main

import (
	"bufio"
	"fmt"
	"io"
	"strings"
)

func main() {
	reader := io.NopCloser(strings.NewReader("hello"))
	defer reader.Close()
	scanner := bufio.NewScanner(reader)
	if scanner.Scan() {
		fmt.Println(scanner.Text())
	}
}

```

## 7. Manual vs Automatic Memory Management

Java and Python are garbage collected languages, the runtime decides when memory is reclaimed. Languages like C and C++ are manually managed, the programmer is responsible for freeing every byte that was allocated. Both approaches solve the same problem, deciding when an object’s memory can be reused, but they place the responsibility in different hands.

#### Garbage collected languages: Java and Python

Java’s JVM uses a tracing garbage collector. Periodically it walks the object graph starting from root references, local variables, static fields, active threads, and marks everything reachable. Anything left unmarked is garbage and its memory is reclaimed. Python’s CPython interpreter uses a different primary mechanism, reference counting. Every object carries a count of how many references point to it, and when that count hits zero the object is freed immediately. Because reference counting alone cannot detect reference cycles, two objects that only reference each other, CPython also runs a periodic cyclic garbage collector to catch those cases.

#### Manually managed languages: C and C++

In C, the programmer calls malloc to request memory and free to release it. In C++, new and delete play the same role, and modern C++ leans heavily on RAII, Resource Acquisition Is Initialization, where an object’s destructor automatically releases its resources the moment the object goes out of scope. There is no runtime deciding when memory is reclaimed, the programmer’s code is the only thing that decides.

**java**

```java
public class Main {
    public static void main(String[] args) {
        Car car = new Car("BMW", 200);   // the JVM allocates and tracks this object
        car.accelerate();
        car = null;                      // drops this reference, not a manual free

        // there is no dangling pointer here, 'car' simply points at nothing now.
        // the next line is commented out because it would throw NullPointerException,
        // not undefined behavior, this is shown for illustration only
        // car.accelerate();             // NullPointerException

        System.out.println("reference dropped; the commented line would throw NPE, not corrupt memory");
    }
}

class Car {
    private final String brand;
    private int speed;

    Car(String brand, int speed) {
        this.brand = brand;
        this.speed = speed;
    }

    void accelerate() {
        speed += 10;
    }
}

```

**python**

```python
class Car:
    def __init__(self, brand, speed):
        self.brand = brand
        self.speed = speed

    def accelerate(self):
        self.speed += 10


if __name__ == "__main__":
    car = Car("BMW", 200)   # reference counting keeps the object alive
    car.accelerate()
    del car                  # removes this reference, not a manual free

    # there is no dangling pointer here, 'car' is simply unbound now.
    # the next line is commented out because it would raise NameError,
    # not undefined behavior, this is shown for illustration only
    # car.accelerate()        # NameError: name 'car' is not defined

    print("reference removed; the commented line would raise NameError, not corrupt memory")

```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Car {
public:
    string brand;
    int speed;

    Car(string brand, int speed) : brand(brand), speed(speed) {}

    void accelerate() { speed += 10; }
};

int main() {
    Car* car = new Car("BMW", 200);   // programmer allocates on the heap
    car->accelerate();
    delete car;                        // programmer must free it explicitly

    // car now points to freed memory. Using it again is undefined behavior.
    // the next line is commented out because it would actually crash or
    // silently corrupt memory if executed, this is shown for illustration only
    // car->accelerate();               // DANGLING POINTER: use after free

    cout << "allocation and deletion demonstrated; the commented line shows the bug" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Car
{
    private readonly string brand;
    private int speed;

    public Car(string brand, int speed)
    {
        this.brand = brand;
        this.speed = speed;
    }

    public void Accelerate()
    {
        speed += 10;
    }
}

class Program
{
    static void Main(string[] args)
    {
        Car car = new Car("BMW", 200);
        car.Accelerate();
        car = null;
        Console.WriteLine("reference dropped; the commented line would throw NPE, not corrupt memory");
    }
}

```

**go**

```go
package main

import "fmt"

type Car struct {
	brand string
	speed int
}

func newCar(brand string, speed int) *Car {
	return &Car{brand: brand, speed: speed}
}

func (c *Car) accelerate() {
	c.speed += 10
}

func main() {
	car := newCar("BMW", 200)
	car.accelerate()
	car = nil
	_ = car
	fmt.Println("reference dropped; the commented line would throw NPE, not corrupt memory")
}

```

| Aspect | Garbage collected (Java, Python) | Manually managed (C, C++) |
|---|---|---|
| Who decides when memory is freed | The runtime, GC or reference counting | The programmer, explicitly |
| When it happens | Non deterministic, whenever the collector runs | Deterministic, the instant free or delete is called |
| Common bug class | Memory leaks from objects still referenced but not needed | Dangling pointers and use after free |
| Performance cost | Collector pauses or background cycles | None at runtime, but manual bookkeeping cost during development |

> **Note**
> 
> **ANALOGY: VALET VS SELF PARK**
> 
> Garbage collection is valet parking, you hand over the car (object) and staff decide when to bring it back around for the next customer. You never touch the keys again.
> 
> Manual memory management is self park, you personally have to walk back and move your own car out. Forget, and the spot stays blocked forever, that is a leak. Move a car that has already been given to someone else, and you crash into things that are not yours anymore, that is a dangling pointer.

---

## 8. Common Lifecycle Bugs

Garbage collection removes an entire category of bugs, but lifecycle bugs still show up in every language. They just take a different shape.

#### Dangling references and use after close

In C and C++, using a pointer after its memory has been freed is called use after free, and it is undefined behavior, the program might crash, or worse, silently corrupt data. Java and Python cannot have that exact bug, because an object cannot be collected while a live reference to it still exists. But an equivalent mistake shows up whenever a resource is used after it has been explicitly closed, for example reading from a file handle or a database connection after calling close on it.

**java**

```java
import java.io.*;

public class Main {
    public static void main(String[] args) throws IOException {
        BufferedReader reader = new BufferedReader(new StringReader("line"));
        reader.close();

        try {
            String line = reader.readLine();  // IOException: Stream closed
        } catch (IOException e) {
            System.out.println("read failed: stream was already closed");
            // the object itself is still reachable and still allocated,
            // but the resource behind it has already been released
        }
    }
}

```

**python**

```python
import io


if __name__ == "__main__":
    reader = io.StringIO("line")
    reader.close()

    try:
        reader.readline()          # ValueError: I/O operation on closed file
    except ValueError:
        print("read failed: stream was already closed")
        # the object itself still exists, but the resource behind it has already been released

```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <sstream>
#include <string>
using namespace std;

int main() {
    auto reader = make_unique<istringstream>("line");
    reader.reset();

    string line;
    if (!reader || !getline(*reader, line)) {
        cout << "read failed: stream was already closed" << endl;
    }
    return 0;
}

```

**csharp**

```csharp
using System;
using System.IO;

class Program
{
    static void Main(string[] args)
    {
        StringReader reader = new StringReader("line");
        reader.Close();

        try
        {
            string line = reader.ReadLine();
        }
        catch (ObjectDisposedException)
        {
            Console.WriteLine("read failed: stream was already closed");
        }
    }
}

```

**go**

```go
package main

import (
	"bufio"
	"fmt"
	"io"
)

func main() {
	pipeReader, _ := io.Pipe()
	reader := bufio.NewReader(pipeReader)
	pipeReader.Close()

	_, err := reader.ReadString('\n')
	if err != nil {
		fmt.Println("read failed: stream was already closed")
	}
}

```

#### Memory leaks in garbage collected languages

A garbage collector only frees objects that are unreachable. It has no idea whether a reachable object is still logically useful. A memory leak in Java or Python happens when something keeps a reference to an object that the program will never actually use again, so the collector correctly, but unhelpfully, keeps it alive forever.

![A screen stays registered on an event bus after navigating away, so the bus still references it and the garbage collector can never reclaim it](../images/object-lifecycle/1783512786778-312367557.png)

- Static fields or static collections that keep accumulating objects and are never cleared
- Listeners or callbacks registered on a long lived object, such as an event bus or a singleton, and never unregistered
- Caches with no eviction policy or size limit, so every entry ever added stays in memory
- Non-static inner classes in Java, which silently hold a reference to their enclosing instance
- ThreadLocal values that are set on a pooled thread but never removed, so they outlive the task that created them

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        SessionCache.addSession(new Session("user-1"));
        SessionCache.addSession(new Session("user-2"));
        System.out.println("sessions added, none can ever be collected");
    }
}

class Session {
    String name;
    Session(String name) { this.name = name; }
}

class SessionCache {
    private static final List<Session> sessions = new ArrayList<>();

    public static void addSession(Session s) {
        sessions.add(s);   // never removed anywhere
    }
}
// every Session ever created stays reachable through the static list,
// so the collector can never reclaim any of them

```

**python**

```python
class Session:
    def __init__(self, name):
        self.name = name


class SessionCache:
    sessions = []                       # class level list, never cleared

    @staticmethod
    def add_session(s):
        SessionCache.sessions.append(s)  # never removed anywhere


if __name__ == "__main__":
    SessionCache.add_session(Session("user-1"))
    SessionCache.add_session(Session("user-2"))
    print("sessions added, none can ever be collected")
    # every Session ever created stays reachable through the class level list,
    # so it can never be garbage collected
```

**cpp**

```cpp
#include <iostream>
#include <memory>
#include <string>
#include <vector>
using namespace std;

class Session {
public:
    string name;
    Session(string name) : name(name) {}
};

class SessionCache {
public:
    static vector<shared_ptr<Session>> sessions;   // never cleared

    static void addSession(shared_ptr<Session> s) {
        sessions.push_back(s);   // never removed anywhere
    }
};
vector<shared_ptr<Session>> SessionCache::sessions;
// every Session ever created stays reachable through the static vector,
// so its memory is never reclaimed until the program itself ends

int main() {
    SessionCache::addSession(make_shared<Session>("user-1"));
    SessionCache::addSession(make_shared<Session>("user-2"));
    cout << "sessions added, none can ever be collected" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;

class Session
{
    public string Name;

    public Session(string name)
    {
        Name = name;
    }
}

class SessionCache
{
    private static readonly List<Session> sessions = new List<Session>();

    public static void AddSession(Session s)
    {
        sessions.Add(s);
    }
}

class Program
{
    static void Main(string[] args)
    {
        SessionCache.AddSession(new Session("user-1"));
        SessionCache.AddSession(new Session("user-2"));
        Console.WriteLine("sessions added, none can ever be collected");
    }
}

```

**go**

```go
package main

import "fmt"

type Session struct {
	name string
}

type SessionCache struct {
	sessions []*Session
}

var cache = &SessionCache{}

func (c *SessionCache) addSession(s *Session) {
	c.sessions = append(c.sessions, s)
}

func main() {
	cache.addSession(&Session{name: "user-1"})
	cache.addSession(&Session{name: "user-2"})
	fmt.Println("sessions added, none can ever be collected")
}

```

> 🧪 **A leak that looks harmless**
> 
> A screen registers itself as a listener on a global event bus when it opens, but never unregisters when the user navigates away. The screen object is still referenced by the event bus, so it stays in memory. Do this across a long running application and old screens pile up until the app runs out of memory, even though every individual screen was, technically, garbage collectible.

---

## 9. Deterministic Cleanup: try-with-resources and Context Managers

Garbage collection guarantees that memory is eventually reclaimed, but it makes no promises about when. That is fine for memory, but it is not fine for things like open files, network sockets, and database connections, which need to be released the moment you are done with them, not whenever the collector happens to run.

#### Java: AutoCloseable and try-with-resources

Any class that implements the AutoCloseable interface can be used in a try-with-resources block. The JVM guarantees that close is called at the end of the block, even if an exception is thrown inside it.

**java**

```java
public class Main {
    public static void main(String[] args) {
        try (Connection conn = new Connection()) {
            conn.query("SELECT 1");
        }  // conn.close() runs automatically here, guaranteed
    }
}

class Connection implements AutoCloseable {
    void query(String sql) { /* ... */ }

    @Override
    public void close() {
        System.out.println("connection closed");
    }
}

```

**python**

```python
class Connection:
    def query(self, sql):
        pass

    def __enter__(self):
        return self

    def __exit__(self, exc_type, exc_value, traceback):
        print("connection closed")


if __name__ == "__main__":
    with Connection() as conn:
        conn.query("SELECT 1")
    # __exit__ runs automatically here, guaranteed, even on exception
```

**javascript**

```javascript
class Connection {
  query(sql) { /* ... */ }
  close() { console.log("connection closed"); }
}

const conn = new Connection();
try {
  conn.query("SELECT 1");
} finally {
  conn.close();   // JavaScript has no built in equivalent, so this is done by hand
}
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Connection {
public:
    void query(const string& sql) { /* ... */ }

    ~Connection() {
        cout << "connection closed" << endl;
    }
};

int main() {
    {
        Connection conn;
        conn.query("SELECT 1");
    }  // conn's destructor runs automatically here, guaranteed
    return 0;
}
```

**csharp**

```csharp
using System;

class Connection : IDisposable
{
    public void Query(string sql)
    {
    }

    public void Dispose()
    {
        Console.WriteLine("connection closed");
    }
}

class Program
{
    static void Main(string[] args)
    {
        using (Connection conn = new Connection())
        {
            conn.Query("SELECT 1");
        }
    }
}

```

**go**

```go
package main

import "fmt"

type Connection struct{}

func (c *Connection) query(sql string) {
}

func (c *Connection) Close() error {
	fmt.Println("connection closed")
	return nil
}

func main() {
	conn := &Connection{}
	defer conn.Close()
	conn.query("SELECT 1")
}

```

#### Python: context managers in more depth

The with statement calls __enter__ when entering the block and __exit__ when leaving it, whether the block finished normally or raised an exception. This is why Python code almost always opens files with with open(path) as f, instead of calling open and close by hand.

**java**

```java
import java.io.*;

public class Main {
    static BufferedReader managedFile(String content) {
        return new BufferedReader(new StringReader(content));
    }

    public static void main(String[] args) throws IOException {
        try (BufferedReader reader = managedFile("hello from managed file")) {
            System.out.println(reader.readLine());
        }  // reader.close() runs even if the block raises an exception
    }
}

```

**python**

```python
import io
from contextlib import contextmanager


@contextmanager
def managed_file(content):
    f = io.StringIO(content)
    try:
        yield f
    finally:
        f.close()


if __name__ == "__main__":
    with managed_file("hello from managed file") as f:
        print(f.read())
    # f.close() runs even if the block raises an exception

```

**cpp**

```cpp
#include <iostream>
#include <sstream>
#include <string>
using namespace std;

istringstream managedFile(const string& content) {
    return istringstream(content);
}

int main() {
    {
        istringstream reader = managedFile("hello from managed file");
        string line;
        getline(reader, line);
        cout << line << endl;
    }  // reader's destructor closes it automatically here, even on exception
    return 0;
}

```

**csharp**

```csharp
using System;
using System.IO;

class Program
{
    static StringReader ManagedFile(string content)
    {
        return new StringReader(content);
    }

    static void Main(string[] args)
    {
        using (StringReader reader = ManagedFile("hello from managed file"))
        {
            Console.WriteLine(reader.ReadLine());
        }
    }
}

```

**go**

```go
package main

import (
	"bufio"
	"fmt"
	"io"
	"strings"
)

func managedFile(content string) io.ReadCloser {
	return io.NopCloser(strings.NewReader(content))
}

func main() {
	reader := managedFile("hello from managed file")
	defer reader.Close()
	scanner := bufio.NewScanner(reader)
	if scanner.Scan() {
		fmt.Println(scanner.Text())
	}
}

```

#### Why finalizers and destructors are not the answer

Java’s old finalize method and Python’s __del__ both run only when the garbage collector decides to collect the object, and that timing is not guaranteed. An exception raised inside one of these methods can be silently swallowed. In CPython, an object caught in a reference cycle may not have __del__ called promptly, or at all, until the cyclic collector runs. Deterministic constructs, try-with-resources, the with statement, and RAII destructors in C++, tie cleanup to a scope in your code, not to memory pressure, so they run exactly when you expect.

> If cleanup has to happen at a specific moment, it does not belong in a finalizer or a destructor callback triggered by the collector, it belongs in an explicit close tied to a scope.

---

---

## 10. Summary

- **Every object goes through 4 stages: **Creation → In Use → Unreachable → Garbage Collected**.
- ****Creation happens in 3 steps:** heap memory allocated → default values set → constructor runs.
- **The variable holds a **reference** (address), not the object itself. The object lives on the heap.
- **Multiple variables can point to the same object changing the object through one variable is visible through all others.
- **An object becomes unreachable when all references to it are gone (out of scope, reassigned, or set to null).
- ****Garbage** Collection is automatic and non-deterministic you can't predict exactly when it runs.
- ****Stack** = fast, temporary, per-method. Heap = larger, managed by GC, object lifetime.
- **`finalize()` is deprecated. Use `try-with-resources` for resource cleanup.
- **Garbage collected languages like Java and Python let the runtime decide when memory is freed. Manually managed languages like C and C++ make the programmer call free or delete explicitly.
- **A memory leak in a garbage collected language happens when something keeps referencing an object the program no longer needs, common causes are static collections, unregistered listeners, and caches with no eviction.
- **Using a resource after it has been closed, such as reading from a closed file or connection, is the garbage collected world’s version of use after free.
- **`try-with-resources` in Java and the `with` statement in Python give deterministic cleanup, tied to a scope, not to whenever the collector happens to run.
