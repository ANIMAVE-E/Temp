# Object Pool

*Master Low Level Design › Creational Design Patterns*

Source: https://algorithmxlr8.io/lld/object-pool

Some objects are expensive to build. A database connection has to open a socket, authenticate, and negotiate a session. A thread needs the operating system to allocate a stack and register it with the scheduler. Creating one of these on every request is wasteful, and destroying it right after is worse.

Object Pool is the pattern that says: build a handful of these expensive objects up front, hand them out when someone needs one, and take them back when they are done. Nobody creates or destroys anything mid request.

The pool becomes the single place that owns the lifecycle of these objects. Everyone else just borrows and returns.

This lesson walks through why pooling matters, how a pool tracks what is free and what is busy, how acquire and release actually work, how to size a pool, and where you will meet this pattern in real systems.

> Object Pool reuses a fixed set of expensive objects by handing them out on acquire and taking them back on release, instead of constructing and discarding them on every use.

It sounds almost too simple to be a named pattern. The value is entirely in the discipline it enforces: a clear boundary between "who owns this object" and "who is currently using it".

---

## 1. The problem: objects that are expensive to create

Not every object is cheap. A plain data holder costs almost nothing to allocate. A database connection, a thread, a large in memory buffer, or a network socket costs real time and real system resources.

If your code creates one of these per request and throws it away when the request finishes, you pay that setup cost again and again. Under light load this is invisible. Under heavy load it becomes the bottleneck.

#### Symptoms of the missing pool

- Latency spikes that track request volume, not actual work done
- A database or connection limit gets hit even though traffic looks modest
- Garbage collection pauses grow because short lived heavyweight objects churn constantly
- Thread creation shows up high in a profiler even though the real work is elsewhere

Each of these traces back to the same root cause: construction and teardown cost is being paid on the hot path, over and over, for objects that could have been reused.

> **Not every expensive object should be pooled**
> 
> Pooling adds bookkeeping and shared state. It pays off when creation cost is high and the object can be safely reset between uses. For cheap objects, just create a new one.

## 2. Anatomy of a pool: available versus in use

A pool is really just two collections plus some rules for moving items between them.

#### The two sets

- Available: objects that are idle and ready to be handed out
- In use: objects currently checked out by some caller

When a client asks for an object, the pool moves one entry from available to in use and returns it. When the client is done, the pool moves it back.

The diagram below shows this movement. Objects flow from available into in use when acquired, and flow back when released. A brand new object only gets created if available is empty and the pool still has room to grow.

![Objects flowing between the available pool and the in use set as they are acquired and released](../images/object-pool/1783494415215-627802773.png)

That is the entire mental model. Everything else in this lesson is refinement on top of these two moves: acquire and release.

## 3. Acquire and release: the core lifecycle

Acquire and release are the only two operations a caller ever touches. Everything about creation, validation, and reset happens behind them.

![State transitions between available and in use, showing acquire, release, and what happens when the pool is full](../images/object-pool/1783499560515-679386238.png)

#### Acquire

1. Check the available set for an idle object
2. If one exists, move it to in use and return it
3. If none exists and the pool has not hit its maximum size, create a new one and mark it in use
4. If none exists and the pool is already at maximum size, either wait or fail, depending on policy

#### Release

1. Caller signals it is done with the object
2. The pool resets the object to a clean state, for example clearing a buffer or rolling back an open transaction
3. The object moves from in use back to available
4. If a caller is waiting on acquire, it gets woken up and handed this object directly

> **Reset before reuse, not before handoff**
> 
> Reset the object when it is released, not when it is acquired next. That way a crashed or forgotten release leaves an obviously stale object in the pool instead of silently handing dirty state to the next caller.

A pool that forgets to reset state is worse than no pool at all, because bugs from leftover state are intermittent and hard to reproduce.

## 4. Sizing the pool: too small, too big, and just right

The pool size is the one knob that decides whether pooling helps or hurts. Get it wrong in either direction and you lose the benefit.

![Three sizing outcomes for a pool: too small causes queueing, sized to peak gives smooth latency, too big wastes idle resources](../images/object-pool/1783499563087-671138830.png)

#### Too small

If the pool has fewer objects than concurrent demand, callers queue up waiting for one to free. Latency rises even though the underlying resource, say the database, is not actually overloaded. This is contention caused purely by the pool being undersized.

#### Too big

If the pool holds far more objects than are ever used concurrently, you are paying the memory and resource cost of all of them sitting idle. A connection pool sized at one thousand against a database that can handle a hundred concurrent connections can crash the database.

#### Just right

- Measure actual peak concurrent usage, not average usage
- Add a small margin above peak, not a large multiple
- Respect the hard limit of the backing resource, such as a database connection cap
- Prefer a pool that can grow a little under burst and shrink back down when idle

| Sizing choice | What happens | When it is right |
|---|---|---|
| Too small | Callers wait, latency spikes under load | Never intentionally |
| Too big | Wasted memory, may overload the backing resource | Rarely, only if resource is nearly free |
| Matched to peak concurrency plus margin | Smooth latency, resource stays within its own limits | Almost always the target |

Sizing is not a one time decision. Traffic patterns shift, so a pool that was correctly sized at launch can become undersized or oversized months later.

> 🧪 **A quick sizing sanity check**
> 
> If a typical request holds a connection for 20 milliseconds and your service handles 500 requests per second, expected concurrent usage is roughly 500 times 0.02, which is 10 connections. A pool of 15 to 20 gives headroom without wildly over provisioning.

## 5. Choosing an acquire policy: block, fail fast, or grow

Sizing decides how many objects exist. Policy decides what happens the moment every single one of them is already checked out.

![Acquire policy decision when the pool is at capacity: block until one frees, fail fast, or grow beyond normal size](../images/object-pool/1783499565366-125626463.png)

#### Block until one frees up

The caller waits, usually with a timeout, until another caller releases an object. This is the most common default for connection pools, since a short wait is usually cheaper than a failed request.

#### Fail fast

The pool immediately rejects the request when it is at capacity. This suits latency sensitive paths where waiting even briefly is worse than failing and letting the caller retry elsewhere or shed load.

#### Grow beyond the normal size

The pool allows a small number of extra objects beyond its normal size during a burst, then shrinks back down once demand falls. This trades a temporary resource spike for smoother latency during short bursts.

| Policy | Behaviour at capacity | Best fit |
|---|---|---|
| Block with timeout | Caller waits briefly, then gets an object or a timeout error | Steady traffic with occasional short bursts |
| Fail fast | Caller is rejected immediately | Latency sensitive paths, systems with their own retry logic |
| Grow with a cap | Pool briefly exceeds its normal size, then shrinks | Bursty traffic against a resource with some spare headroom |

> **Pick one policy on purpose**
> 
> The default in most off the shelf pool libraries is block with a timeout. That is a reasonable default, but confirm it matches your traffic shape rather than inheriting it silently.

## 6. Worked example: a simple object pool

Here is a minimal pool that manages a fixed set of reusable objects. It exposes just two operations to callers: acquire and release.

#### Step 1: the pooled object

We will pool a stand in for a database connection. In a real system this would wrap an actual socket and protocol handshake; here it is simplified to keep the pool logic visible.

**javascript**

```javascript
class PooledConnection {
  constructor(id) {
    this.id = id;
    this.inUse = false;
  }

  reset() {
    // clear any leftover query state before returning to the pool
    this.lastQuery = null;
  }

  query(sql) {
    this.lastQuery = sql;
    return `result for [${sql}] on connection ${this.id}`;
  }
}

module.exports = PooledConnection;
```

**python**

```python
class PooledConnection:
    def __init__(self, conn_id):
        self.id = conn_id
        self.in_use = False
        self.last_query = None

    def reset(self):
        # clear any leftover query state before returning to the pool
        self.last_query = None

    def query(self, sql):
        self.last_query = sql
        return f"result for [{sql}] on connection {self.id}"


if __name__ == "__main__":
    conn = PooledConnection(1)
    print(conn.query("SELECT * FROM orders WHERE id = 42"))
    conn.reset()
    print(f"connection {conn.id} reset and ready for reuse")
```

**java**

```java
public class Main {
    public static void main(String[] args) {
        PooledConnection conn = new PooledConnection(1);
        System.out.println(conn.query("SELECT * FROM orders WHERE id = 42"));
        conn.reset();
        System.out.println("connection " + conn.getId() + " reset and ready for reuse");
    }
}

class PooledConnection {
    private final int id;
    private boolean inUse;
    private String lastQuery;

    public PooledConnection(int id) {
        this.id = id;
    }

    public void reset() {
        // clear any leftover query state before returning to the pool
        this.lastQuery = null;
    }

    public String query(String sql) {
        this.lastQuery = sql;
        return "result for [" + sql + "] on connection " + id;
    }

    public int getId() {
        return id;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>

class PooledConnection {
public:
    explicit PooledConnection(int id) : id_(id), inUse_(false) {}

    void reset() {
        // clear any leftover query state before returning to the pool
        lastQuery_.clear();
    }

    std::string query(const std::string& sql) {
        lastQuery_ = sql;
        return "result for [" + sql + "] on connection " + std::to_string(id_);
    }

    int getId() const { return id_; }

private:
    int id_;
    bool inUse_;
    std::string lastQuery_;
};

int main() {
    PooledConnection conn(1);
    std::cout << conn.query("SELECT * FROM orders WHERE id = 42") << std::endl;
    conn.reset();
    std::cout << "connection " << conn.getId() << " reset and ready for reuse" << std::endl;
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
        PooledConnection conn = new PooledConnection(1);
        Console.WriteLine(conn.Query("SELECT * FROM orders WHERE id = 42"));
        conn.Reset();
        Console.WriteLine("connection " + conn.GetId() + " reset and ready for reuse");
    }
}

class PooledConnection
{
    private readonly int id;
    private bool inUse;
    private string lastQuery;

    public PooledConnection(int id)
    {
        this.id = id;
    }

    public void Reset()
    {
        this.lastQuery = null;
    }

    public string Query(string sql)
    {
        this.lastQuery = sql;
        return "result for [" + sql + "] on connection " + id;
    }

    public int GetId()
    {
        return id;
    }
}

```

**go**

```go
package main

import "fmt"

type PooledConnection struct {
	id        int
	inUse     bool
	lastQuery string
}

func NewPooledConnection(id int) *PooledConnection {
	return &PooledConnection{id: id}
}

func (c *PooledConnection) Reset() {
	c.lastQuery = ""
}

func (c *PooledConnection) Query(sql string) string {
	c.lastQuery = sql
	return fmt.Sprintf("result for [%s] on connection %d", sql, c.id)
}

func (c *PooledConnection) GetID() int {
	return c.id
}

func main() {
	conn := NewPooledConnection(1)
	fmt.Println(conn.Query("SELECT * FROM orders WHERE id = 42"))
	conn.Reset()
	fmt.Printf("connection %d reset and ready for reuse\n", conn.GetID())
}

```

#### Step 2: the pool itself

The pool owns two lists, available and in use, plus a maximum size. Acquire moves an object across the boundary, release moves it back after resetting it.

**javascript**

```javascript
class ConnectionPool {
  constructor(maxSize) {
    this.maxSize = maxSize;
    this.available = [];
    this.inUse = new Set();
    this.nextId = 1;
  }

  acquire() {
    let conn;
    if (this.available.length > 0) {
      conn = this.available.pop();
    } else if (this.inUse.size < this.maxSize) {
      conn = new PooledConnection(this.nextId++);
    } else {
      throw new Error('pool exhausted: all connections in use');
    }
    conn.inUse = true;
    this.inUse.add(conn);
    return conn;
  }

  release(conn) {
    if (!this.inUse.has(conn)) return;
    conn.reset();
    conn.inUse = false;
    this.inUse.delete(conn);
    this.available.push(conn);
  }

  stats() {
    return { available: this.available.length, inUse: this.inUse.size };
  }
}

module.exports = ConnectionPool;
```

**python**

```python
class PooledConnection:
    def __init__(self, conn_id):
        self.id = conn_id
        self.in_use = False
        self.last_query = None

    def reset(self):
        self.last_query = None

    def query(self, sql):
        self.last_query = sql
        return f"result for [{sql}] on connection {self.id}"


class ConnectionPool:
    def __init__(self, max_size):
        self.max_size = max_size
        self.available = []
        self.in_use = set()
        self.next_id = 1

    def acquire(self):
        if self.available:
            conn = self.available.pop()
        elif len(self.in_use) < self.max_size:
            conn = PooledConnection(self.next_id)
            self.next_id += 1
        else:
            raise RuntimeError("pool exhausted: all connections in use")
        self.in_use.add(conn)
        return conn

    def release(self, conn):
        if conn not in self.in_use:
            return
        self.in_use.discard(conn)
        conn.reset()
        self.available.append(conn)

    def stats(self):
        return {"available": len(self.available), "inUse": len(self.in_use)}


def format_stats(stats):
    return "{" + ", ".join(f"{k}={v}" for k, v in stats.items()) + "}"


if __name__ == "__main__":
    pool = ConnectionPool(max_size=2)
    first = pool.acquire()
    second = pool.acquire()
    print("acquired two:", format_stats(pool.stats()))
    pool.release(first)
    print("released one:", format_stats(pool.stats()))
    third = pool.acquire()
    print("acquired again:", format_stats(pool.stats()))
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        ConnectionPool pool = new ConnectionPool(2);
        PooledConnection first = pool.acquire();
        PooledConnection second = pool.acquire();
        System.out.println("acquired two: " + pool.stats());
        pool.release(first);
        System.out.println("released one: " + pool.stats());
        PooledConnection third = pool.acquire();
        System.out.println("acquired again: " + pool.stats());
    }
}

class PooledConnection {
    private final int id;
    private boolean inUse;
    private String lastQuery;

    public PooledConnection(int id) {
        this.id = id;
    }

    public void reset() {
        this.lastQuery = null;
    }

    public String query(String sql) {
        this.lastQuery = sql;
        return "result for [" + sql + "] on connection " + id;
    }

    public int getId() {
        return id;
    }
}

class ConnectionPool {
    private final int maxSize;
    private final Deque<PooledConnection> available = new ArrayDeque<>();
    private final Set<PooledConnection> inUse = new HashSet<>();
    private int nextId = 1;

    public ConnectionPool(int maxSize) {
        this.maxSize = maxSize;
    }

    public synchronized PooledConnection acquire() {
        PooledConnection conn;
        if (!available.isEmpty()) {
            conn = available.pop();
        } else if (inUse.size() < maxSize) {
            conn = new PooledConnection(nextId++);
        } else {
            throw new IllegalStateException("pool exhausted: all connections in use");
        }
        inUse.add(conn);
        return conn;
    }

    public synchronized void release(PooledConnection conn) {
        if (!inUse.remove(conn)) return;
        conn.reset();
        available.push(conn);
    }

    public synchronized Map<String, Integer> stats() {
        Map<String, Integer> s = new LinkedHashMap<>();
        s.put("available", available.size());
        s.put("inUse", inUse.size());
        return s;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <deque>
#include <unordered_set>
#include <stdexcept>
#include <memory>

class PooledConnection {
public:
    explicit PooledConnection(int id) : id_(id), inUse_(false) {}

    void reset() {
        lastQuery_.clear();
    }

    std::string query(const std::string& sql) {
        lastQuery_ = sql;
        return "result for [" + sql + "] on connection " + std::to_string(id_);
    }

    int getId() const { return id_; }

private:
    int id_;
    bool inUse_;
    std::string lastQuery_;
};

class ConnectionPool {
public:
    explicit ConnectionPool(int maxSize) : maxSize_(maxSize), nextId_(1) {}

    std::shared_ptr<PooledConnection> acquire() {
        std::shared_ptr<PooledConnection> conn;
        if (!available_.empty()) {
            conn = available_.back();
            available_.pop_back();
        } else if (static_cast<int>(inUse_.size()) < maxSize_) {
            conn = std::make_shared<PooledConnection>(nextId_++);
        } else {
            throw std::runtime_error("pool exhausted: all connections in use");
        }
        inUse_.insert(conn);
        return conn;
    }

    void release(const std::shared_ptr<PooledConnection>& conn) {
        if (inUse_.erase(conn) == 0) return;
        conn->reset();
        available_.push_back(conn);
    }

    void printStats() const {
        std::cout << "{available=" << available_.size() << ", inUse=" << inUse_.size() << "}";
    }

private:
    int maxSize_;
    int nextId_;
    std::deque<std::shared_ptr<PooledConnection>> available_;
    std::unordered_set<std::shared_ptr<PooledConnection>> inUse_;
};

int main() {
    ConnectionPool pool(2);
    auto first = pool.acquire();
    auto second = pool.acquire();
    std::cout << "acquired two: ";
    pool.printStats();
    std::cout << std::endl;

    pool.release(first);
    std::cout << "released one: ";
    pool.printStats();
    std::cout << std::endl;

    auto third = pool.acquire();
    std::cout << "acquired again: ";
    pool.printStats();
    std::cout << std::endl;
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

public class Program
{
    public static void Main(string[] args)
    {
        ConnectionPool pool = new ConnectionPool(2);
        PooledConnection first = pool.Acquire();
        PooledConnection second = pool.Acquire();
        Console.WriteLine("acquired two: " + ConnectionPool.Format(pool.Stats()));
        pool.Release(first);
        Console.WriteLine("released one: " + ConnectionPool.Format(pool.Stats()));
        PooledConnection third = pool.Acquire();
        Console.WriteLine("acquired again: " + ConnectionPool.Format(pool.Stats()));
    }
}

class PooledConnection
{
    private readonly int id;
    private bool inUse;
    private string lastQuery;

    public PooledConnection(int id)
    {
        this.id = id;
    }

    public void Reset()
    {
        this.lastQuery = null;
    }

    public string Query(string sql)
    {
        this.lastQuery = sql;
        return "result for [" + sql + "] on connection " + id;
    }

    public int GetId()
    {
        return id;
    }
}

class ConnectionPool
{
    private readonly int maxSize;
    private readonly Stack<PooledConnection> available = new Stack<PooledConnection>();
    private readonly HashSet<PooledConnection> inUse = new HashSet<PooledConnection>();
    private int nextId = 1;
    private readonly object sync = new object();

    public ConnectionPool(int maxSize)
    {
        this.maxSize = maxSize;
    }

    public PooledConnection Acquire()
    {
        lock (sync)
        {
            PooledConnection conn;
            if (available.Count > 0)
            {
                conn = available.Pop();
            }
            else if (inUse.Count < maxSize)
            {
                conn = new PooledConnection(nextId++);
            }
            else
            {
                throw new InvalidOperationException("pool exhausted: all connections in use");
            }
            inUse.Add(conn);
            return conn;
        }
    }

    public void Release(PooledConnection conn)
    {
        lock (sync)
        {
            if (!inUse.Remove(conn)) return;
            conn.Reset();
            available.Push(conn);
        }
    }

    public Dictionary<string, int> Stats()
    {
        lock (sync)
        {
            Dictionary<string, int> s = new Dictionary<string, int>();
            s["available"] = available.Count;
            s["inUse"] = inUse.Count;
            return s;
        }
    }

    public static string Format(Dictionary<string, int> stats)
    {
        return "{" + string.Join(", ", stats.Select(kv => kv.Key + "=" + kv.Value)) + "}";
    }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"sync"
)

type PooledConnection struct {
	id        int
	inUse     bool
	lastQuery string
}

func NewPooledConnection(id int) *PooledConnection {
	return &PooledConnection{id: id}
}

func (c *PooledConnection) Reset() {
	c.lastQuery = ""
}

func (c *PooledConnection) Query(sql string) string {
	c.lastQuery = sql
	return fmt.Sprintf("result for [%s] on connection %d", sql, c.id)
}

func (c *PooledConnection) GetID() int {
	return c.id
}

type ConnectionPool struct {
	mu        sync.Mutex
	maxSize   int
	available []*PooledConnection
	inUse     map[*PooledConnection]bool
	nextID    int
}

func NewConnectionPool(maxSize int) *ConnectionPool {
	return &ConnectionPool{maxSize: maxSize, inUse: make(map[*PooledConnection]bool), nextID: 1}
}

func (p *ConnectionPool) Acquire() (*PooledConnection, error) {
	p.mu.Lock()
	defer p.mu.Unlock()
	var conn *PooledConnection
	if len(p.available) > 0 {
		conn = p.available[len(p.available)-1]
		p.available = p.available[:len(p.available)-1]
	} else if len(p.inUse) < p.maxSize {
		conn = NewPooledConnection(p.nextID)
		p.nextID++
	} else {
		return nil, errors.New("pool exhausted: all connections in use")
	}
	p.inUse[conn] = true
	return conn, nil
}

func (p *ConnectionPool) Release(conn *PooledConnection) {
	p.mu.Lock()
	defer p.mu.Unlock()
	if !p.inUse[conn] {
		return
	}
	delete(p.inUse, conn)
	conn.Reset()
	p.available = append(p.available, conn)
}

func (p *ConnectionPool) Stats() string {
	p.mu.Lock()
	defer p.mu.Unlock()
	return fmt.Sprintf("{available=%d, inUse=%d}", len(p.available), len(p.inUse))
}

func main() {
	pool := NewConnectionPool(2)
	first, _ := pool.Acquire()
	second, _ := pool.Acquire()
	_ = second
	fmt.Println("acquired two: " + pool.Stats())
	pool.Release(first)
	fmt.Println("released one: " + pool.Stats())
	third, _ := pool.Acquire()
	_ = third
	fmt.Println("acquired again: " + pool.Stats())
}

```

Notice that acquire only ever does one of three things: reuse an idle object, create a new one within the cap, or refuse the request. There is no fourth path.

> 🧪 **Reading the acquire logic**
> 
> available.pop reuses the most recently returned object rather than the oldest. This tends to keep a warm subset of objects actively cycling, which plays nicely with connections that get closed by the server after being idle too long.

## 7. Demonstration: managing a fixed number of objects under load

A pool only proves itself under concurrency. Here is a small simulation that fires more work than the pool has capacity for and shows callers waiting instead of the pool over creating connections.

![Five tasks competing for a pool of two connections, with two running and three waiting until a connection is released](../images/object-pool/1783499567611-575437915.png)

#### Simulating concurrent demand

**javascript**

```javascript
const pool = new ConnectionPool(2); // only 2 connections allowed

function runTask(taskId) {
  let conn;
  try {
    conn = pool.acquire();
    console.log(`task ${taskId} got connection ${conn.id}`, pool.stats());
    console.log(conn.query(`SELECT * FROM orders WHERE id = ${taskId}`));
  } finally {
    if (conn) pool.release(conn);
    console.log(`task ${taskId} released`, pool.stats());
  }
}

// 5 tasks compete for only 2 connections
for (let i = 1; i <= 5; i++) {
  runTask(i);
}
```

**python**

```python
class PooledConnection:
    def __init__(self, conn_id):
        self.id = conn_id
        self.in_use = False
        self.last_query = None

    def reset(self):
        self.last_query = None

    def query(self, sql):
        self.last_query = sql
        return f"result for [{sql}] on connection {self.id}"


class ConnectionPool:
    def __init__(self, max_size):
        self.max_size = max_size
        self.available = []
        self.in_use = set()
        self.next_id = 1

    def acquire(self):
        if self.available:
            conn = self.available.pop()
        elif len(self.in_use) < self.max_size:
            conn = PooledConnection(self.next_id)
            self.next_id += 1
        else:
            raise RuntimeError("pool exhausted: all connections in use")
        self.in_use.add(conn)
        return conn

    def release(self, conn):
        if conn not in self.in_use:
            return
        self.in_use.discard(conn)
        conn.reset()
        self.available.append(conn)

    def stats(self):
        return {"available": len(self.available), "inUse": len(self.in_use)}


def format_stats(stats):
    return "{" + ", ".join(f"{k}={v}" for k, v in stats.items()) + "}"


def run_task(pool, task_id):
    conn = pool.acquire()
    try:
        print(f"task {task_id} got connection {conn.id}", format_stats(pool.stats()))
        print(conn.query(f"SELECT * FROM orders WHERE id = {task_id}"))
    finally:
        pool.release(conn)
        print(f"task {task_id} released", format_stats(pool.stats()))


if __name__ == "__main__":
    pool = ConnectionPool(max_size=2)  # only 2 connections allowed
    # 5 tasks compete for only 2 connections
    for i in range(1, 6):
        run_task(pool, i)
```

**java**

```java
import java.util.*;

public class Main {
    public static void main(String[] args) {
        ConnectionPool pool = new ConnectionPool(2); // only 2 connections allowed

        for (int taskId = 1; taskId <= 5; taskId++) {
            PooledConnection conn = pool.acquire();
            try {
                System.out.println("task " + taskId + " got connection " + conn.getId() + " " + pool.stats());
                System.out.println(conn.query("SELECT * FROM orders WHERE id = " + taskId));
            } finally {
                pool.release(conn);
                System.out.println("task " + taskId + " released " + pool.stats());
            }
        }
    }
}

class PooledConnection {
    private final int id;
    private boolean inUse;
    private String lastQuery;

    public PooledConnection(int id) {
        this.id = id;
    }

    public void reset() {
        this.lastQuery = null;
    }

    public String query(String sql) {
        this.lastQuery = sql;
        return "result for [" + sql + "] on connection " + id;
    }

    public int getId() {
        return id;
    }
}

class ConnectionPool {
    private final int maxSize;
    private final Deque<PooledConnection> available = new ArrayDeque<>();
    private final Set<PooledConnection> inUse = new HashSet<>();
    private int nextId = 1;

    public ConnectionPool(int maxSize) {
        this.maxSize = maxSize;
    }

    public synchronized PooledConnection acquire() {
        PooledConnection conn;
        if (!available.isEmpty()) {
            conn = available.pop();
        } else if (inUse.size() < maxSize) {
            conn = new PooledConnection(nextId++);
        } else {
            throw new IllegalStateException("pool exhausted: all connections in use");
        }
        inUse.add(conn);
        return conn;
    }

    public synchronized void release(PooledConnection conn) {
        if (!inUse.remove(conn)) return;
        conn.reset();
        available.push(conn);
    }

    public synchronized Map<String, Integer> stats() {
        Map<String, Integer> s = new LinkedHashMap<>();
        s.put("available", available.size());
        s.put("inUse", inUse.size());
        return s;
    }
}

```

**cpp**

```cpp
#include <iostream>
#include <string>
#include <deque>
#include <unordered_set>
#include <stdexcept>
#include <memory>

class PooledConnection {
public:
    explicit PooledConnection(int id) : id_(id), inUse_(false) {}

    void reset() {
        lastQuery_.clear();
    }

    std::string query(const std::string& sql) {
        lastQuery_ = sql;
        return "result for [" + sql + "] on connection " + std::to_string(id_);
    }

    int getId() const { return id_; }

private:
    int id_;
    bool inUse_;
    std::string lastQuery_;
};

class ConnectionPool {
public:
    explicit ConnectionPool(int maxSize) : maxSize_(maxSize), nextId_(1) {}

    std::shared_ptr<PooledConnection> acquire() {
        std::shared_ptr<PooledConnection> conn;
        if (!available_.empty()) {
            conn = available_.back();
            available_.pop_back();
        } else if (static_cast<int>(inUse_.size()) < maxSize_) {
            conn = std::make_shared<PooledConnection>(nextId_++);
        } else {
            throw std::runtime_error("pool exhausted: all connections in use");
        }
        inUse_.insert(conn);
        return conn;
    }

    void release(const std::shared_ptr<PooledConnection>& conn) {
        if (inUse_.erase(conn) == 0) return;
        conn->reset();
        available_.push_back(conn);
    }

    void printStats() const {
        std::cout << "{available=" << available_.size() << ", inUse=" << inUse_.size() << "}";
    }

private:
    int maxSize_;
    int nextId_;
    std::deque<std::shared_ptr<PooledConnection>> available_;
    std::unordered_set<std::shared_ptr<PooledConnection>> inUse_;
};

void runTask(ConnectionPool& pool, int taskId) {
    auto conn = pool.acquire();
    std::cout << "task " << taskId << " got connection " << conn->getId() << " ";
    pool.printStats();
    std::cout << std::endl;
    std::cout << conn->query("SELECT * FROM orders WHERE id = " + std::to_string(taskId)) << std::endl;
    pool.release(conn);
    std::cout << "task " << taskId << " released ";
    pool.printStats();
    std::cout << std::endl;
}

int main() {
    ConnectionPool pool(2); // only 2 connections allowed
    // 5 tasks compete for only 2 connections
    for (int i = 1; i <= 5; ++i) {
        runTask(pool, i);
    }
    return 0;
}
```

**csharp**

```csharp
using System;
using System.Collections.Generic;
using System.Linq;

public class Program
{
    public static void Main(string[] args)
    {
        ConnectionPool pool = new ConnectionPool(2);

        for (int taskId = 1; taskId <= 5; taskId++)
        {
            PooledConnection conn = pool.Acquire();
            try
            {
                Console.WriteLine("task " + taskId + " got connection " + conn.GetId() + " " + ConnectionPool.Format(pool.Stats()));
                Console.WriteLine(conn.Query("SELECT * FROM orders WHERE id = " + taskId));
            }
            finally
            {
                pool.Release(conn);
                Console.WriteLine("task " + taskId + " released " + ConnectionPool.Format(pool.Stats()));
            }
        }
    }
}

class PooledConnection
{
    private readonly int id;
    private bool inUse;
    private string lastQuery;

    public PooledConnection(int id)
    {
        this.id = id;
    }

    public void Reset()
    {
        this.lastQuery = null;
    }

    public string Query(string sql)
    {
        this.lastQuery = sql;
        return "result for [" + sql + "] on connection " + id;
    }

    public int GetId()
    {
        return id;
    }
}

class ConnectionPool
{
    private readonly int maxSize;
    private readonly Stack<PooledConnection> available = new Stack<PooledConnection>();
    private readonly HashSet<PooledConnection> inUse = new HashSet<PooledConnection>();
    private int nextId = 1;
    private readonly object sync = new object();

    public ConnectionPool(int maxSize)
    {
        this.maxSize = maxSize;
    }

    public PooledConnection Acquire()
    {
        lock (sync)
        {
            PooledConnection conn;
            if (available.Count > 0)
            {
                conn = available.Pop();
            }
            else if (inUse.Count < maxSize)
            {
                conn = new PooledConnection(nextId++);
            }
            else
            {
                throw new InvalidOperationException("pool exhausted: all connections in use");
            }
            inUse.Add(conn);
            return conn;
        }
    }

    public void Release(PooledConnection conn)
    {
        lock (sync)
        {
            if (!inUse.Remove(conn)) return;
            conn.Reset();
            available.Push(conn);
        }
    }

    public Dictionary<string, int> Stats()
    {
        lock (sync)
        {
            Dictionary<string, int> s = new Dictionary<string, int>();
            s["available"] = available.Count;
            s["inUse"] = inUse.Count;
            return s;
        }
    }

    public static string Format(Dictionary<string, int> stats)
    {
        return "{" + string.Join(", ", stats.Select(kv => kv.Key + "=" + kv.Value)) + "}";
    }
}

```

**go**

```go
package main

import (
	"errors"
	"fmt"
	"sync"
)

type PooledConnection struct {
	id        int
	inUse     bool
	lastQuery string
}

func NewPooledConnection(id int) *PooledConnection {
	return &PooledConnection{id: id}
}

func (c *PooledConnection) Reset() {
	c.lastQuery = ""
}

func (c *PooledConnection) Query(sql string) string {
	c.lastQuery = sql
	return fmt.Sprintf("result for [%s] on connection %d", sql, c.id)
}

func (c *PooledConnection) GetID() int {
	return c.id
}

type ConnectionPool struct {
	mu        sync.Mutex
	maxSize   int
	available []*PooledConnection
	inUse     map[*PooledConnection]bool
	nextID    int
}

func NewConnectionPool(maxSize int) *ConnectionPool {
	return &ConnectionPool{maxSize: maxSize, inUse: make(map[*PooledConnection]bool), nextID: 1}
}

func (p *ConnectionPool) Acquire() (*PooledConnection, error) {
	p.mu.Lock()
	defer p.mu.Unlock()
	var conn *PooledConnection
	if len(p.available) > 0 {
		conn = p.available[len(p.available)-1]
		p.available = p.available[:len(p.available)-1]
	} else if len(p.inUse) < p.maxSize {
		conn = NewPooledConnection(p.nextID)
		p.nextID++
	} else {
		return nil, errors.New("pool exhausted: all connections in use")
	}
	p.inUse[conn] = true
	return conn, nil
}

func (p *ConnectionPool) Release(conn *PooledConnection) {
	p.mu.Lock()
	defer p.mu.Unlock()
	if !p.inUse[conn] {
		return
	}
	delete(p.inUse, conn)
	conn.Reset()
	p.available = append(p.available, conn)
}

func (p *ConnectionPool) Stats() string {
	p.mu.Lock()
	defer p.mu.Unlock()
	return fmt.Sprintf("{available=%d, inUse=%d}", len(p.available), len(p.inUse))
}

func runTask(pool *ConnectionPool, taskID int) {
	conn, err := pool.Acquire()
	if err != nil {
		fmt.Println(err)
		return
	}
	defer func() {
		pool.Release(conn)
		fmt.Printf("task %d released %s\n", taskID, pool.Stats())
	}()
	fmt.Printf("task %d got connection %d %s\n", taskID, conn.GetID(), pool.Stats())
	fmt.Println(conn.Query(fmt.Sprintf("SELECT * FROM orders WHERE id = %d", taskID)))
}

func main() {
	pool := NewConnectionPool(2)
	for taskID := 1; taskID <= 5; taskID++ {
		runTask(pool, taskID)
	}
}

```

Because each task releases its connection before the next one starts, this sequential run only ever needs one connection at a time, and the pool happily creates one and keeps reusing it.

Run the same tasks concurrently instead, five at once against a pool of two, and the third, fourth, and fifth tasks either block until one frees up or fail fast, depending on the acquire policy you chose. That behaviour, not the code shape, is the actual value of the pool: it caps concurrent resource usage at exactly the number you decided was safe.

> **Always release in a finally block**
> 
> If acquire succeeds but the work after it throws, a missing release leaks that object out of the pool forever. Wrap the borrowed usage in a try or finally, or the language equivalent, every single time.

## 8. Real world uses

Object Pool is not a theoretical pattern. It is running under most production systems you have used today.

#### Database connection pools

Every serious database client library, from JDBC connection pools to modern async drivers, ships a connection pool. Opening a raw TCP connection and authenticating on every query would make databases the bottleneck of every application.

#### Thread pools

Operating system threads are expensive to create and destroy. A thread pool pre spawns a fixed number of worker threads and hands them tasks to execute, reusing the same threads for the lifetime of the application.

#### Other places you will meet it

- HTTP client connection pools that reuse TCP sockets across requests to the same host
- Game engines pooling bullets, particles, and enemy objects that spawn and despawn constantly
- Memory buffer pools in high throughput networking and serialization code
- Object pools for large parser or regex engine instances that are costly to initialize

The common thread across every one of these is the same: a fixed, expensive resource, reused under a clear acquire and release contract.

## 9. Object Pool versus just creating new objects

It is worth being honest about the tradeoff, because pooling is not free.

**✅ Pros**

- Avoids repeated expensive construction and teardown cost
- Caps concurrent usage of a limited backing resource
- Smooths out latency by removing setup cost from the hot path
- Gives one place to monitor how heavily a resource is used

**❌ Cons**

- Adds shared, mutable state that must be synchronized correctly under concurrency
- A missing release leaks an object out of circulation for good
- Stale or improperly reset objects can leak state between unrelated callers
- Wrong sizing can hurt more than plain construction would have

For cheap objects, this tradeoff is not worth taking. A plain constructor call is simpler, has no shared state, and cannot leak across the pool boundary.

The pattern earns its keep specifically when construction cost is high and the underlying resource is genuinely limited.

## 10. Common pitfalls

#### Forgetting to reset state

If release does not clear whatever the previous caller left behind, the next caller silently inherits it. This shows up as bugs that only happen under load, when reuse is actually occurring.

#### Sizing from average load instead of peak load

A pool sized for the average case will starve every time traffic spikes above average, which for most systems is a normal daily occurrence, not an edge case.

#### No timeout on acquire

If every object is checked out and a caller blocks on acquire forever, one slow consumer can cascade into the entire system stalling. A bounded wait with a clear failure is safer than an unbounded one.

#### Treating the pool as a cache

A pool hands out objects for exclusive use and takes them back. A cache hands out shared, read only data. Mixing the two models leads to confusing ownership bugs.

#### No health check before handing an object out

A connection that has silently died while sitting idle in the available set will fail the moment a caller tries to use it. A lightweight validity check on acquire, or a background sweep that discards dead objects, avoids handing out something broken.

![Health check flow on acquire: an idle object is validated, a dead one is discarded and replaced, a healthy one is handed to the caller](../images/object-pool/1783499569643-813332962.png)

> **Prefer idle validation over per acquire validation when possible**
> 
> Checking every object on every acquire adds latency to the hot path. Many pools instead validate objects on a periodic background timer while they sit idle, which keeps acquire itself fast.

## 11. When Object Pool earns its complexity

Reach for Object Pool when three things are all true at once: the object is genuinely expensive to create, the underlying resource has a real limit worth protecting, and the object can be safely reset between uses.

If any one of those is false, plain construction is simpler and safer. A pool around a cheap object is pure overhead. A pool around an object that cannot be cleanly reset is a bug generator.

When all three hold, though, the pattern pays for itself quickly. A well sized pool turns an unpredictable, spiky cost into a flat, bounded one, and that predictability is often worth more than the raw savings.

Start with a small, honestly measured pool size, watch it under real traffic, and adjust. The two operations, acquire and release, are simple by design. Keep the discipline around them just as simple.

Get those two operations right, size the pool from real measurements instead of guesses, and Object Pool quietly becomes one of the least glamorous but most load bearing patterns in the whole system.
