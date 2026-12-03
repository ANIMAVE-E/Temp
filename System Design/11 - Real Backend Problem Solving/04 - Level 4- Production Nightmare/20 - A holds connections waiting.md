# A Holds Connections Waiting

*Level 4: Production Nightmare* · Tags: Resilience, Resource Leak · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/a-holds-connections-waiting

**The Failure That Spreads**

🕒 *Friday, 9:10 AM*

*Every timed-out call to B leaves one of A's own connections gone for good.*

The timeout on calls to B works now, and the circuit breaker trips correctly too. But A itself has a fixed pool of worker connections it uses to handle its own incoming requests, and every single call to B that times out seems to permanently remove one connection from that pool.

### Contract

- callBWithConnection(pool, latencyMs, timeoutMs) must acquire a connection from A's pool before calling B.
- The connection must be released back to A's pool when the call finishes, whether it succeeds OR times out.
- A timed-out call to B must never permanently reduce the size of A's own connection pool.

### Input

First line: "poolSize timeoutMs n". Next n lines: the latency of that call to B.

### Output

One line: every call's result (SUCCESS, TIMEOUT, or POOL_EXHAUSTED), comma-separated.

### Sample

```json
{
  "stdin": "2 100 3\n500\n500\n500\n",
  "expected": "TIMEOUT,TIMEOUT,TIMEOUT"
}
```

### Sample explanation

A's pool has 2 connections. All 3 calls to B time out, but since each connection must be released back to the pool regardless of outcome, none of the 3 calls should ever see POOL_EXHAUSTED.

### Starter code: javascript

```javascript
class ConnectionPool {
  constructor(size) { this.size = size; this.available = size; }
  acquire() {
    if (this.available <= 0) throw new Error('POOL_EXHAUSTED');
    this.available--;
    return this.available;
  }
  release(conn) {
    if (this.available < this.size) this.available++;
  }
}

// BUG: only releases the connection back to the pool when the call to B
// succeeds, so a call that times out leaks its connection permanently,
// A's own pool slowly drains every time B is slow.
function callBWithConnection(pool, latencyMs, timeoutMs) {
  const conn = pool.acquire();
  const result = latencyMs > timeoutMs ? 'TIMEOUT' : 'SUCCESS';
  if (result === 'SUCCESS') {
    pool.release(conn);
  }
  return result;
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [poolSize, timeoutMs, n] = lines[0].split(' ').map(Number);
  const pool = new ConnectionPool(poolSize);
  const results = [];
  for (let i = 0; i < n; i++) {
    const latencyMs = Number(lines[1 + i]);
    try {
      results.push(callBWithConnection(pool, latencyMs, timeoutMs));
    } catch (e) {
      results.push(e.message);
    }
  }
  console.log(results.join(','));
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


def call_b_with_connection(pool, latency_ms, timeout_ms):
    conn = pool.acquire()
    result = 'TIMEOUT' if latency_ms > timeout_ms else 'SUCCESS'
    if result == 'SUCCESS':
        pool.release(conn)
    return result


def main():
    lines = sys.stdin.read().strip().split('\n')
    pool_size, timeout_ms, n = map(int, lines[0].split(' '))
    pool = ConnectionPool(pool_size)
    results = []
    for i in range(n):
        latency_ms = int(lines[1 + i])
        try:
            results.append(call_b_with_connection(pool, latency_ms, timeout_ms))
        except Exception as e:
            results.append(str(e))
    print(','.join(results))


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
    void release(int conn) { if (available < size) available++; }
  }

  static String callBWithConnection(ConnectionPool pool, int latencyMs, int timeoutMs) {
    int conn = pool.acquire();
    String result = latencyMs > timeoutMs ? "TIMEOUT" : "SUCCESS";
    if (result.equals("SUCCESS")) pool.release(conn);
    return result;
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    int poolSize = Integer.parseInt(parts[0]);
    int timeoutMs = Integer.parseInt(parts[1]);
    int n = Integer.parseInt(parts[2]);
    ConnectionPool pool = new ConnectionPool(poolSize);
    List<String> results = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      int latencyMs = Integer.parseInt(br.readLine().trim());
      try {
        results.add(callBWithConnection(pool, latencyMs, timeoutMs));
      } catch (RuntimeException e) {
        results.add(e.getMessage());
      }
    }
    System.out.println(String.join(",", results));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <stdexcept>

class ConnectionPool {
public:
    int size, available;
    ConnectionPool(int s) : size(s), available(s) {}
    int acquire() {
        if (available <= 0) throw std::runtime_error("POOL_EXHAUSTED");
        available--;
        return available;
    }
    void release(int conn) { if (available < size) available++; }
};

std::string callBWithConnection(ConnectionPool& pool, int latencyMs, int timeoutMs) {
    int conn = pool.acquire();
    std::string result = latencyMs > timeoutMs ? "TIMEOUT" : "SUCCESS";
    if (result == "SUCCESS") pool.release(conn);
    return result;
}

int main() {
    int poolSize, timeoutMs, n;
    std::cin >> poolSize >> timeoutMs >> n;
    ConnectionPool pool(poolSize);
    std::vector<std::string> results;
    for (int i = 0; i < n; i++) {
        int latencyMs;
        std::cin >> latencyMs;
        try {
            results.push_back(callBWithConnection(pool, latencyMs, timeoutMs));
        } catch (const std::exception& e) {
            results.push_back(e.what());
        }
    }
    for (size_t i = 0; i < results.size(); i++) {
        std::cout << results[i];
        if (i + 1 < results.size()) std::cout << ",";
    }
    std::cout << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
1 50 3
30
100
30

```

Expected:

```
SUCCESS,TIMEOUT,SUCCESS
```

**Test 2**

Input:

```
3 100 2
50
50

```

Expected:

```
SUCCESS,SUCCESS
```
