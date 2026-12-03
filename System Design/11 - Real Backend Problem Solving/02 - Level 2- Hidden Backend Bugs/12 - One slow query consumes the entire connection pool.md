# One Slow Query Consumes The Entire Connection Pool

*Level 2: Hidden Backend Bugs* · Tags: Resource Leak, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/one-slow-query-consumes-the-entire-connection-pool

**The Connection That Slowly Kills the Server**

🕒 *Friday, 3:40 PM*

*One report generation job. Every other endpoint stops responding.*

A single background job builds a multi-part report, several steps, each hitting the database. It's not even slow by any individual step's standards. But the moment it starts running, every unrelated request in the system starts failing to get a database connection at all, until the job finishes.

### Contract

- ConnectionPool is constructed with a fixed size and starts with that many connections available.
- runBatchQuery(pool, steps, ...) performs a multi-step operation, each step needs a connection only for that step's own work.
- runBatchQuery must never hold more than one connection at a time, each step's connection must be released before the next step begins.
- While a batch query is running, unrelated requests must still be able to acquire a connection as long as the pool's total capacity isn't otherwise exhausted by genuinely concurrent work.

### Input

One line: "size steps midway". A batch query of `steps` steps runs against a pool of `size` connections. Right after step index `midway` (0-indexed), a separate, unrelated request tries to acquire a connection.

### Output

One line: the outcome of that unrelated request (OK or POOL_EXHAUSTED).

### Sample

```json
{
  "stdin": "3 3 2\n",
  "expected": "OK"
}
```

### Sample explanation

The batch has 3 steps against a pool of size 3. Since each step should release its connection before the next step starts, the pool should never be more than one connection short, leaving room for the unrelated request.

### Starter code: javascript

```javascript
class ConnectionPool {
  constructor(size) {
    this.size = size;
    this.available = size;
  }

  acquire() {
    if (this.available <= 0) throw new Error('POOL_EXHAUSTED');
    this.available--;
    return this.available;
  }

  release(conn) {
    if (this.available < this.size) this.available++;
  }
}

// A multi-step batch query only ever needs ONE connection at a time, one
// per step. BUG: it acquires a fresh connection for every step and holds
// on to all of them until the whole batch finishes, instead of releasing
// each one right after its step, so one slow batch can starve every other
// request of a connection for its entire duration.
function runBatchQuery(pool, steps, midwayAfterStep, onMidway) {
  const held = [];
  for (let i = 0; i < steps; i++) {
    const conn = pool.acquire();
    held.push(conn);
    if (i === midwayAfterStep) onMidway();
  }
  for (const conn of held) pool.release(conn);
}

function main() {
  const [size, steps, midway] = require('fs').readFileSync(0, 'utf8').trim().split(' ').map(Number);
  const pool = new ConnectionPool(size);
  let result;
  runBatchQuery(pool, steps, midway, () => {
    try {
      const c = pool.acquire();
      pool.release(c);
      result = 'OK';
    } catch (e) {
      result = e.message;
    }
  });
  console.log(result);
}
main();

```

### Starter code: python

```python
import sys


class ConnectionPool:
    def __init__(self, size):
        self.size = size
        self.available = size

    def acquire(self):
        if self.available <= 0:
            raise Exception('POOL_EXHAUSTED')
        self.available -= 1
        return self.available

    def release(self, conn):
        if self.available < self.size:
            self.available += 1


# A multi-step batch query only ever needs ONE connection at a time, one
# per step. BUG: it acquires a fresh connection for every step and holds
# on to all of them until the whole batch finishes, instead of releasing
# each one right after its step, so one slow batch can starve every other
# request of a connection for its entire duration.
def run_batch_query(pool, steps, midway_after_step, on_midway):
    held = []
    for i in range(steps):
        conn = pool.acquire()
        held.append(conn)
        if i == midway_after_step:
            on_midway()
    for conn in held:
        pool.release(conn)


def main():
    size, steps, midway = map(int, sys.stdin.read().strip().split(' '))
    pool = ConnectionPool(size)
    result = [None]

    def on_midway():
        try:
            c = pool.acquire()
            pool.release(c)
            result[0] = 'OK'
        except Exception as e:
            result[0] = str(e)

    run_batch_query(pool, steps, midway, on_midway)
    print(result[0])


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class ConnectionPool {
    int size, available;
    ConnectionPool(int size) { this.size = size; this.available = size; }

    int acquire() {
      if (available <= 0) throw new RuntimeException("POOL_EXHAUSTED");
      available--;
      return available;
    }

    void release(int conn) {
      if (available < size) available++;
    }
  }

  interface Callback { void run(); }

  // BUG: acquires a fresh connection for every step and holds all of them
  // until the whole batch finishes, instead of releasing each one right
  // after its step.
  static void runBatchQuery(ConnectionPool pool, int steps, int midwayAfterStep, Callback onMidway) {
    List<Integer> held = new ArrayList<>();
    for (int i = 0; i < steps; i++) {
      int conn = pool.acquire();
      held.add(conn);
      if (i == midwayAfterStep) onMidway.run();
    }
    for (int conn : held) pool.release(conn);
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    int size = Integer.parseInt(parts[0]);
    int steps = Integer.parseInt(parts[1]);
    int midway = Integer.parseInt(parts[2]);
    ConnectionPool pool = new ConnectionPool(size);
    String[] result = new String[1];
    runBatchQuery(pool, steps, midway, () -> {
      try {
        int c = pool.acquire();
        pool.release(c);
        result[0] = "OK";
      } catch (RuntimeException e) {
        result[0] = e.getMessage();
      }
    });
    System.out.println(result[0]);
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <vector>
#include <functional>
#include <stdexcept>

class ConnectionPool {
public:
    int size, available;
    ConnectionPool(int size) : size(size), available(size) {}

    int acquire() {
        if (available <= 0) throw std::runtime_error("POOL_EXHAUSTED");
        available--;
        return available;
    }

    void release(int conn) {
        if (available < size) available++;
    }
};

// BUG: acquires a fresh connection for every step and holds all of them
// until the whole batch finishes, instead of releasing each one right
// after its step.
void runBatchQuery(ConnectionPool& pool, int steps, int midwayAfterStep, const std::function<void()>& onMidway) {
    std::vector<int> held;
    for (int i = 0; i < steps; i++) {
        int conn = pool.acquire();
        held.push_back(conn);
        if (i == midwayAfterStep) onMidway();
    }
    for (int conn : held) pool.release(conn);
}

int main() {
    int size, steps, midway;
    std::cin >> size >> steps >> midway;
    ConnectionPool pool(size);
    std::string result;
    runBatchQuery(pool, steps, midway, [&]() {
        try {
            int c = pool.acquire();
            pool.release(c);
            result = "OK";
        } catch (const std::exception& e) {
            result = e.what();
        }
    });
    std::cout << result << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
5 5 4

```

Expected:

```
OK
```

**Test 2**

Input:

```
2 2 1

```

Expected:

```
OK
```
