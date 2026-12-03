# Constructors and Destructors

*Master Low Level Design › OOP Fundamentals*

Source: https://algorithmxlr8.io/lld/constructors-destructors

You have used constructors constantly already, super(...) calls in Inheritance, validation in Encapsulation’s constructor. Here, constructors get the full spotlight, alongside their less obvious counterpart: what happens when an object’s life **ends**, and why that question has a genuinely different answer in Java versus C++.

---

## 1. Introduction & Why It Matters

A **constructor** is a special method that runs exactly once, the moment an object is created, guaranteeing it starts in a valid, fully initialized state. A **destructor** is the conceptual opposite, code that runs when an object’s life ends, to release any resources it was holding.

Without a constructor, an object could exist with fields still at their default, meaningless values (0, null), and any code using it before proper setup could crash or behave incorrectly. Without a reliable cleanup mechanism, resources like open files or network connections could stay open long after they are actually needed.

---

## 2. Real-Life Analogy

![A hotel guest arriving and the room being prepared before they can use it](../images/constructors-destructors/1784884697646-765020287.png)

Checking into a hotel room is exactly like a constructor: before you can use the room, the key is issued and the room is prepared, guaranteed setup before use begins.

![A hotel guest leaving and the room being cleaned and freed for the next guest](../images/constructors-destructors/1784884699296-295271143.png)

Checking out is the destructor side: the room gets cleaned and freed for the next guest. Notice that checkout does not happen the instant you decide to leave, it depends on hotel staff getting to it, a detail that maps surprisingly well onto how Java actually handles object cleanup, as you will see below.

---

## 3. Problem It Solves & Definition

![An object with no constructor starting in a blank state, versus a constructor guaranteeing correct setup](../images/constructors-destructors/1784884700783-326092941.png)

Constructors solve the problem of **guaranteeing valid initial state**, no BankAccount can exist with an uninitialized balance, because the constructor runs before anything else can touch the object. Cleanup mechanisms solve the separate problem of **releasing resources reliably** once they are no longer needed.

> **Definition**
> 
> A constructor is a special method, sharing the class’s name and no return type, that initializes a newly created object. A destructor (a true language feature in C++, but not in Java) is special cleanup code invoked automatically when an object’s lifetime ends, typically to release held resources.

---

## 4. Key Terminology

- **Default constructor:** a no-argument constructor the compiler provides automatically if you declare no constructor at all.
- **Parameterized constructor:** a constructor that accepts arguments to initialize fields with specific values.
- **Constructor overloading:** declaring multiple constructors with different parameter lists in the same class.
- **Destructor (C++):** a real, deterministic method that runs automatically when an object goes out of scope or is deleted.
- **finalize() (Java, deprecated):** an old, unreliable attempt at a Java destructor, no longer recommended.
- **AutoCloseable / try-with-resources:** Java’s actual modern answer to deterministic cleanup, an explicit close() guaranteed to run.

---

## 5. Visual Diagram

![An object’s lifecycle: constructed, used, then eventually cleaned up](../images/constructors-destructors/1784884702249-363269122.png)

Every object goes through this same shape: a constructor runs once at the start, the object is used for some time, and eventually cleanup happens, though exactly WHEN and HOW that cleanup happens is where Java and C++ genuinely differ, covered in section 9 below.

---

## 6. Syntax & Code Example

A constructor shares the exact name of its class and has no return type at all, not even void:

**java**

```java
public class Main {
    public static void main(String[] args) {
        Book book = new Book("Clean Code");
        System.out.println(book.title);
    }
}

class Book {
    String title;

    Book(String title) { // this IS the constructor
        this.title = title;
    }
}
```

**python**

```python
class Book:
    def __init__(self, title):  # this IS the constructor
        self.title = title


if __name__ == "__main__":
    book = Book("Clean Code")
    print(book.title)
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class Book {
public:
    string title;

    Book(string title) : title(title) {} // this IS the constructor
};

int main() {
    Book book("Clean Code");
    cout << book.title << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class Book
{
    public string Title;

    public Book(string title)
    {
        Title = title;
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        Book book = new Book("Clean Code");
        Console.WriteLine(book.Title);
    }
}
```

**go**

```go
package main

import "fmt"

type Book struct {
	title string
}

func NewBook(title string) *Book {
	return &Book{title: title}
}

func main() {
	book := NewBook("Clean Code")
	fmt.Println(book.title)
}
```

This example models a database connection, showing a constructor that guarantees setup, and the different ways each language guarantees cleanup:

**java**

```java
public class Main {
    public static void main(String[] args) {
        // try-with-resources guarantees close() runs, even if an exception happens inside
        try (DatabaseConnection conn = new DatabaseConnection("OrdersDB")) {
            conn.query("SELECT * FROM orders");
        }
        System.out.println("Block finished, connection already closed");
    }
}

class DatabaseConnection implements AutoCloseable {
    private String dbName;

    // Constructor: guarantees the connection is "open" the moment the object exists
    public DatabaseConnection(String dbName) {
        this.dbName = dbName;
        System.out.println("Connection to " + dbName + " opened");
    }

    public void query(String sql) {
        System.out.println("Running on " + dbName + ": " + sql);
    }

    @Override
    public void close() { // NOT a real destructor, just a regular method Java calls for you
        System.out.println("Connection to " + dbName + " closed");
    }
}
```

**python**

```python
class DatabaseConnection:
    def __init__(self, db_name):  # constructor: guarantees the connection is "open" immediately
        self.db_name = db_name
        print(f"Connection to {db_name} opened")

    def query(self, sql):
        print(f"Running on {self.db_name}: {sql}")

    def close(self):
        print(f"Connection to {self.db_name} closed")

    def __enter__(self):  # lets this class work with Python's "with" statement
        return self

    def __exit__(self, exc_type, exc_value, traceback):
        self.close()  # guaranteed to run when the with block ends, even on an exception


if __name__ == "__main__":
    with DatabaseConnection("OrdersDB") as conn:
        conn.query("SELECT * FROM orders")

    print("Block finished, connection already closed")
```

**cpp**

```cpp
#include <iostream>
#include <string>
using namespace std;

class DatabaseConnection {
private:
    string dbName;

public:
    // Constructor: guarantees the connection is "open" the moment the object exists
    DatabaseConnection(string dbName) : dbName(dbName) {
        cout << "Connection to " << dbName << " opened" << endl;
    }

    void query(string sql) {
        cout << "Running on " << dbName << ": " << sql << endl;
    }

    // Destructor: runs AUTOMATICALLY and DETERMINISTICALLY when the object goes out of scope
    ~DatabaseConnection() {
        cout << "Connection to " << dbName << " closed" << endl;
    }
};

int main() {
    {
        DatabaseConnection conn("OrdersDB");
        conn.query("SELECT * FROM orders");
    } // conn goes out of scope HERE, its destructor runs automatically, right now

    cout << "Block finished, connection already closed" << endl;
    return 0;
}
```

**csharp**

```csharp
using System;

class DatabaseConnection : IDisposable
{
    private string dbName;

    public DatabaseConnection(string dbName)
    {
        this.dbName = dbName;
        Console.WriteLine("Connection to " + dbName + " opened");
    }

    public void Query(string sql)
    {
        Console.WriteLine("Running on " + dbName + ": " + sql);
    }

    public void Dispose()
    {
        Console.WriteLine("Connection to " + dbName + " closed");
    }
}

public class Program
{
    public static void Main(string[] args)
    {
        using (DatabaseConnection conn = new DatabaseConnection("OrdersDB"))
        {
            conn.Query("SELECT * FROM orders");
        }
        Console.WriteLine("Block finished, connection already closed");
    }
}
```

**go**

```go
package main

import "fmt"

type DatabaseConnection struct {
	dbName string
}

func NewDatabaseConnection(dbName string) *DatabaseConnection {
	fmt.Println("Connection to " + dbName + " opened")
	return &DatabaseConnection{dbName: dbName}
}

func (c *DatabaseConnection) Query(sql string) {
	fmt.Println("Running on " + c.dbName + ": " + sql)
}

func (c *DatabaseConnection) Close() {
	fmt.Println("Connection to " + c.dbName + " closed")
}

func main() {
	func() {
		conn := NewDatabaseConnection("OrdersDB")
		defer conn.Close()
		conn.Query("SELECT * FROM orders")
	}()
	fmt.Println("Block finished, connection already closed")
}
```

---

## 7. Code Breakdown

- **public DatabaseConnection(String dbName)** is the constructor, it runs the moment new DatabaseConnection(...) executes, guaranteeing the connection is already "open" before any other code can touch it.
- **implements AutoCloseable** and the try-with-resources block together are Java’s real answer to deterministic cleanup, close() is **guaranteed** to run when the block ends, even if an exception is thrown inside it.
- **close()** in Java is just a completely ordinary method, the language itself does nothing special to call it automatically outside of try-with-resources, it is not a true destructor.
- **~DatabaseConnection()** in C++ is a real destructor, the language itself guarantees it runs the instant conn goes out of scope, with zero extra syntax needed.

---

## 8. Dry Run & Cleanup Timing

![Constructor running, the connection being used, and cleanup running exactly when the block ends](../images/constructors-destructors/1784884703665-400426794.png)

Here is exactly what happens and when:

| Step | Event | Output |
|---|---|---|
| 1 | new DatabaseConnection("OrdersDB") | prints "Connection to OrdersDB opened" |
| 2 | conn.query(...) | prints "Running on OrdersDB: SELECT * FROM orders" |
| 3 | try-with-resources block ends (or scope ends in C++) | prints "Connection to OrdersDB closed", automatically |
| 4 | next line runs | prints "Block finished, connection already closed" |

---

## 9. Behind the Scenes (Java GC vs C++ Destructors)

![Java relying on unpredictable garbage collection timing, versus C++ running a destructor immediately and deterministically](../images/constructors-destructors/1784884705162-632909131.png)

This is the single most important distinction in this entire topic, and it surprises many developers coming from C++.

---

### 9.1 C++ Destructors Are Deterministic

In C++, ~DatabaseConnection() runs at a precisely predictable moment: the instant the object goes out of scope, or the instant delete is called on a heap-allocated object. You can rely on it running exactly when you expect.

---

### 9.2 Java Has No Real Destructor

Java’s garbage collector reclaims memory whenever it decides to, which could be much later, or in some short-lived programs, arguably never before the process exits. The old finalize() method attempted to run cleanup code before garbage collection, but it was unreliable and unpredictable, and is now deprecated. This is exactly why Java relies on the explicit, guaranteed AutoCloseable/try-with-resources pattern instead, for anything that truly needs deterministic cleanup, like closing a file or a database connection.

---

## 10. Real-World Use Cases & Industry Examples

![Constructors guaranteeing setup and explicit cleanup guaranteeing teardown, across several domains](../images/constructors-destructors/1784884706731-375081854.png)

- **E-commerce:** a ShoppingCart’s constructor starts it empty, checkout() finalizes and effectively closes it out.
- **Banking:** a BankSession’s constructor opens an authenticated session, logout() closes it explicitly.
- **Social Media:** an UploadStream’s constructor opens a file handle, finish() closes it once the upload completes.
- **Gaming:** a GameLevel’s constructor loads all needed assets, unload() frees that memory when the level ends.

Java’s own standard library is built entirely around the explicit-cleanup pattern, not destructors:

![A try-with-resources block guaranteeing close is called on any AutoCloseable resource, even during an exception](../images/constructors-destructors/1784884708112-331907246.png)

Classes like **BufferedReader** and **FileInputStream** all implement AutoCloseable specifically so try-with-resources can guarantee their close() runs, this is the real, practical Java substitute for what a C++ destructor would otherwise handle automatically.

---

## 11. Advantages & Limitations

| Advantages | Limitations |
|---|---|
| Constructors guarantee every object starts in a valid, fully initialized state. | Java offers no deterministic destructor, cleanup for non-memory resources must be handled explicitly. |
| try-with-resources guarantees close() runs even if an exception occurs inside the block. | Forgetting to use try-with-resources (or call close() manually) can leak resources like file handles or connections. |
| C++ destructors give fully predictable, automatic cleanup with zero extra syntax. | C++ requires careful manual resource management discipline (or wrapper classes) to get that reliability. |

---

## 12. Common Mistakes & Best Practices

### 12.1 Common Mistakes

- Expecting Java’s garbage collector to close a file or network connection promptly, it manages memory, not external resources, and on no particular schedule.
- Relying on the deprecated finalize() method for cleanup logic, it was never reliable and is not a substitute for try-with-resources.
- Forgetting to call close() (or use try-with-resources) on a resource, silently leaking file handles or connections over time.
- Assuming Python’s garbage collector deterministically calls __del__ the moment an object becomes unreachable, its timing is just as unreliable as Java’s.

### 12.2 Best Practices

- Use constructors to guarantee every object starts in a valid state, validating arguments where it matters.
- For any resource that needs guaranteed cleanup in Java, implement AutoCloseable and always use try-with-resources.
- In Python, implement __enter__/__exit__ and use a with block for the exact same guarantee.
- In C++, let destructors do the real work, this is the one language here where deterministic cleanup is a first-class guarantee.

---

## 13. Key Takeaways & Cheat Sheet

- A constructor guarantees an object starts in a valid, fully initialized state, and runs exactly once at creation.
- C++ has real, deterministic destructors, tied precisely to scope end or delete.
- Java has no equivalent, garbage collection timing is unpredictable, and finalize() is deprecated and unreliable.
- Java’s real answer to deterministic cleanup is AutoCloseable plus try-with-resources, Python’s equivalent is __enter__/__exit__ plus with.
- Always use the guaranteed-cleanup pattern for any resource (files, connections) that truly needs to be released reliably.

| Language | Deterministic cleanup mechanism |
|---|---|
| C++ | Real destructor (~ClassName), tied to scope end or delete |
| Java | AutoCloseable + try-with-resources (close() guaranteed to run) |
| Python | __enter__/__exit__ + a with block |

> **Interview tip**
> 
> If asked "does Java have destructors," the fastest correct answer is: not really, Java relies on garbage collection for memory (with unpredictable timing) and on the AutoCloseable/try-with-resources pattern for deterministic cleanup of other resources like files or connections, unlike C++, which has true, predictable destructors.
