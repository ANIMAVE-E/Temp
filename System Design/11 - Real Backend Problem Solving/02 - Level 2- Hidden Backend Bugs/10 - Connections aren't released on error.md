# Connections Aren't Released On Error

*Level 2: Hidden Backend Bugs* · Tags: Resource Leak, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/connections-arent-released-on-error

**The Connection That Slowly Kills the Server**

🕒 *Friday, 8:15 AM*

*A handful of failed queries this morning. Now nothing can talk to the database at all.*

Overnight, a batch job hit some rows that failed validation, a normal, expected kind of failure. But every request since then has been getting connection errors, even the completely healthy ones. Whatever happened during those failed queries, it didn't clean up after itself.

### Contract

- ConnectionPool is constructed with a fixed size and starts with that many connections available.
- acquire() takes one connection from the pool, or throws POOL_EXHAUSTED if none are available.
- runQuery(pool, shouldFail) acquires a connection, and if shouldFail is true, the query itself fails with QUERY_FAILED.
- Regardless of whether the query succeeds or fails, the connection it acquired must be returned to the pool before runQuery returns or throws.
- A query that fails for an ordinary reason (QUERY_FAILED) must not permanently reduce the pool's capacity.

### Input

First line: "size ops". Next ops lines: "1" (this query should fail) or "0" (this query should succeed), processed in order.

### Output

One line: the outcome of every operation, in order, comma-separated (OK, QUERY_FAILED, or POOL_EXHAUSTED).

### Sample

```json
{
  "stdin": "2 3\n1\n1\n0\n",
  "expected": "QUERY_FAILED,QUERY_FAILED,OK"
}
```

### Sample explanation

Pool size 2. Both queries fail, but since each failed query's connection must still be returned to the pool, the pool still has 2 available connections for the third, successful query.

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
    return { id: this.available };
  }

  release() {
    if (this.available < this.size) this.available++;
  }
}

// BUG: when the query itself fails, the connection is never released back
// to the pool, each failed query permanently shrinks the pool.
function runQuery(pool, shouldFail) {
  const conn = pool.acquire();
  if (shouldFail) {
    throw new Error('QUERY_FAILED');
  }
  pool.release(conn);
  return 'OK';
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [size, ops] = lines[0].split(' ').map(Number);
  const pool = new ConnectionPool(size);
  const out = [];
  for (let i = 0; i < ops; i++) {
    const shouldFail = lines[1 + i].trim() === '1';
    try {
      out.push(runQuery(pool, shouldFail));
    } catch (e) {
      out.push(e.message);
    }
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

    def acquire(self):
        if self.available <= 0:
            raise Exception('POOL_EXHAUSTED')
        self.available -= 1
        return self.available

    def release(self, conn):
        if self.available < self.size:
            self.available += 1


# BUG: when the query itself fails, the connection is never released back
# to the pool, each failed query permanently shrinks the pool.
def run_query(pool, should_fail):
    conn = pool.acquire()
    if should_fail:
        raise Exception('QUERY_FAILED')
    pool.release(conn)
    return 'OK'


def main():
    lines = sys.stdin.read().strip().split('\n')
    size, ops = map(int, lines[0].split(' '))
    pool = ConnectionPool(size)
    out = []
    for i in range(ops):
        should_fail = lines[1 + i].strip() == '1'
        try:
            out.append(run_query(pool, should_fail))
        except Exception as e:
            out.append(str(e))
    print(','.join(out))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class PoolExhaustedException extends RuntimeException { PoolExhaustedException() { super("POOL_EXHAUSTED"); } }
  static class QueryFailedException extends RuntimeException { QueryFailedException() { super("QUERY_FAILED"); } }

  static class ConnectionPool {
    int size, available;
    ConnectionPool(int size) { this.size = size; this.available = size; }

    int acquire() {
      if (available <= 0) throw new PoolExhaustedException();
      available--;
      return available;
    }

    void release(int conn) {
      if (available < size) available++;
    }
  }

  // BUG: when the query itself fails, the connection is never released back
  // to the pool, each failed query permanently shrinks the pool.
  static String runQuery(ConnectionPool pool, boolean shouldFail) {
    int conn = pool.acquire();
    if (shouldFail) {
      throw new QueryFailedException();
    }
    pool.release(conn);
    return "OK";
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] firstLine = br.readLine().trim().split(" ");
    int size = Integer.parseInt(firstLine[0]);
    int ops = Integer.parseInt(firstLine[1]);
    ConnectionPool pool = new ConnectionPool(size);
    List<String> out = new ArrayList<>();
    for (int i = 0; i < ops; i++) {
      boolean shouldFail = br.readLine().trim().equals("1");
      try {
        out.add(runQuery(pool, shouldFail));
      } catch (RuntimeException e) {
        out.add(e.getMessage());
      }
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

// BUG: when the query itself fails, the connection is never released back
// to the pool, each failed query permanently shrinks the pool.
std::string runQuery(ConnectionPool& pool, bool shouldFail) {
    int conn = pool.acquire();
    if (shouldFail) {
        throw std::runtime_error("QUERY_FAILED");
    }
    pool.release(conn);
    return "OK";
}

int main() {
    int size, ops;
    std::cin >> size >> ops;
    ConnectionPool pool(size);
    std::vector<std::string> out;
    for (int i = 0; i < ops; i++) {
        int flag;
        std::cin >> flag;
        bool shouldFail = flag == 1;
        try {
            out.push_back(runQuery(pool, shouldFail));
        } catch (const std::exception& e) {
            out.push_back(e.what());
        }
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
3 7
0
1
0
1
1
0
0

```

Expected:

```
OK,QUERY_FAILED,OK,QUERY_FAILED,QUERY_FAILED,OK,OK
```

**Test 2**

Input:

```
1 4
1
1
1
0

```

Expected:

```
QUERY_FAILED,QUERY_FAILED,QUERY_FAILED,OK
```
