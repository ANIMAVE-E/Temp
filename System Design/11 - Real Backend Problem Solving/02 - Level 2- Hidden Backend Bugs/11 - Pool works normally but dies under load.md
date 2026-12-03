# Pool Works Normally But Dies Under Load

*Level 2: Hidden Backend Bugs* · Tags: Resource Leak, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/pool-works-normally-but-dies-under-load

**The Connection That Slowly Kills the Server**

🕒 *Friday, 11:00 AM*

*Staging looked perfectly healthy. Production marked itself unhealthy within the hour.*

The connection leak fix shipped and staging soak-tested clean for hours. Production traffic is heavier though, and within an hour of the deploy the health check started reporting the service as down, then the load balancer started pulling instances out of rotation. Nobody can find an actual connection problem, every acquire and release looks correct one at a time.

### Contract

- ConnectionPool is constructed with a fixed size.
- acquire() must increase the pool's active connection count by exactly one.
- release() must decrease the pool's active connection count by exactly one.
- isHealthy() must return true whenever the number of currently checked-out connections is at or below the pool's size.
- A pool that has done any number of balanced acquire/release cycles, with every acquired connection eventually released, must still report itself healthy.

### Input

One line: "size cycles". The program then performs that many acquire-then-release cycles.

### Output

One line: the health status (UP or DOWN) checked after every cycle, comma-separated.

### Sample

```json
{
  "stdin": "2 5\n",
  "expected": "UP,UP,UP,UP,UP"
}
```

### Sample explanation

Every cycle acquires exactly one connection and releases it before the next cycle starts, the pool should never see more than one connection checked out at a time and should always report healthy.

### Starter code: javascript

```javascript
class ConnectionPool {
  constructor(size) {
    this.size = size;
    this.available = size;
    this.activeCount = 0; // feeds a health check, should track connections
                           // currently checked out (0..size)
  }

  acquire() {
    if (this.available <= 0) throw new Error('POOL_EXHAUSTED');
    this.available--;
    this.activeCount++;
    // BUG: this metric bump is duplicated (e.g. a logging wrapper that
    // also increments), activeCount grows twice as fast as real checkouts.
    this.activeCount++;
    return true;
  }

  release() {
    if (this.available < this.size) this.available++;
    this.activeCount--;
  }

  isHealthy() {
    return this.activeCount <= this.size;
  }
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [size, cycles] = lines[0].split(' ').map(Number);
  const pool = new ConnectionPool(size);
  const out = [];
  for (let i = 0; i < cycles; i++) {
    pool.acquire();
    pool.release();
    out.push(pool.isHealthy() ? 'UP' : 'DOWN');
  }
  console.log(out.join(','));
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
        self.active_count = 0

    def acquire(self):
        if self.available <= 0:
            raise Exception('POOL_EXHAUSTED')
        self.available -= 1
        self.active_count += 1
        # BUG: this metric bump is duplicated (e.g. a logging wrapper that
        # also increments), active_count grows twice as fast as real checkouts.
        self.active_count += 1
        return True

    def release(self):
        if self.available < self.size:
            self.available += 1
        self.active_count -= 1

    def is_healthy(self):
        return self.active_count <= self.size


def main():
    lines = sys.stdin.read().strip().split('\n')
    size, cycles = map(int, lines[0].split(' '))
    pool = ConnectionPool(size)
    out = []
    for _ in range(cycles):
        pool.acquire()
        pool.release()
        out.append('UP' if pool.is_healthy() else 'DOWN')
    print(','.join(out))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class ConnectionPool {
    int size, available, activeCount;
    ConnectionPool(int size) { this.size = size; this.available = size; this.activeCount = 0; }

    void acquire() {
      if (available <= 0) throw new RuntimeException("POOL_EXHAUSTED");
      available--;
      activeCount++;
      // BUG: this metric bump is duplicated (e.g. a logging wrapper that
      // also increments), activeCount grows twice as fast as real checkouts.
      activeCount++;
    }

    void release() {
      if (available < size) available++;
      activeCount--;
    }

    boolean isHealthy() {
      return activeCount <= size;
    }
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] firstLine = br.readLine().trim().split(" ");
    int size = Integer.parseInt(firstLine[0]);
    int cycles = Integer.parseInt(firstLine[1]);
    ConnectionPool pool = new ConnectionPool(size);
    List<String> out = new ArrayList<>();
    for (int i = 0; i < cycles; i++) {
      pool.acquire();
      pool.release();
      out.add(pool.isHealthy() ? "UP" : "DOWN");
    }
    System.out.println(String.join(",", out));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>

class ConnectionPool {
public:
    int size, available, activeCount;
    ConnectionPool(int size) : size(size), available(size), activeCount(0) {}

    void acquire() {
        if (available <= 0) throw std::runtime_error("POOL_EXHAUSTED");
        available--;
        activeCount++;
        // BUG: this metric bump is duplicated (e.g. a logging wrapper that
        // also increments), activeCount grows twice as fast as real checkouts.
        activeCount++;
    }

    void release() {
        if (available < size) available++;
        activeCount--;
    }

    bool isHealthy() {
        return activeCount <= size;
    }
};

int main() {
    int size, cycles;
    std::cin >> size >> cycles;
    ConnectionPool pool(size);
    std::vector<std::string> out;
    for (int i = 0; i < cycles; i++) {
        pool.acquire();
        pool.release();
        out.push_back(pool.isHealthy() ? "UP" : "DOWN");
    }
    for (size_t i = 0; i < out.size(); i++) {
        if (i > 0) std::cout << ",";
        std::cout << out[i];
    }
    std::cout << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
5 10

```

Expected:

```
UP,UP,UP,UP,UP,UP,UP,UP,UP,UP
```

**Test 2**

Input:

```
1 3

```

Expected:

```
UP,UP,UP
```
