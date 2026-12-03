# C Calling A Starts Failing

*Level 4: Production Nightmare* · Tags: Resilience, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/c-calling-a-starts-failing

**The Failure That Spreads**

🕒 *Friday, 9:40 AM*

*B's problems were supposed to be contained to A. Now C, which has nothing to do with B, is timing out too.*

A completely unrelated service, C, calls A for something that has nothing to do with B. C's requests started timing out anyway. A's own connection pool to B is exhausted, and instead of failing C's request quickly when it can't get a pool connection, A just sits there waiting for however long it takes for the pool to free up, no matter how long that is.

### Contract

- handleRequestFromC(poolAvailable, requestTimeoutMs, poolWaitMs) must never make C wait longer than requestTimeoutMs total.
- If A's pool is exhausted and won't free up within requestTimeoutMs, A must respond SERVICE_UNAVAILABLE at the timeout, not silently wait for however long the pool actually takes.
- A's own configured request timeout must bound every request A handles, including ones blocked on A's internal resource contention, not only ones blocked on an external call.

### Input

One line: "poolAvailable requestTimeoutMs poolWaitMs" (poolWaitMs is how long it actually takes for a pool connection to free up).

### Output

Two lines: the time actually waited, then the result (SUCCESS or SERVICE_UNAVAILABLE).

### Sample

```json
{
  "stdin": "0 100 5000\n",
  "expected": "100\nSERVICE_UNAVAILABLE"
}
```

### Sample explanation

The pool won't free up for 5000ms, far past A's own 100ms request timeout, A must give up and respond SERVICE_UNAVAILABLE at 100ms rather than waiting the full 5000ms.

### Starter code: javascript

```javascript
// A's pool to B is exhausted. A new request arrives from C.
// BUG: A waits however long it takes for a pool connection to free up,
// with no bound at all, ignoring its own request timeout entirely, so a
// slow-to-recover pool means C's request to A hangs just as badly as A's
// own calls to B did.
function handleRequestFromC(poolAvailable, requestTimeoutMs, poolWaitMs) {
  if (poolAvailable <= 0) {
    return { waited: poolWaitMs, result: 'SUCCESS' };
  }
  return { waited: 0, result: 'SUCCESS' };
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [poolAvailable, requestTimeoutMs, poolWaitMs] = lines[0].split(' ').map(Number);
  const { waited, result } = handleRequestFromC(poolAvailable, requestTimeoutMs, poolWaitMs);
  console.log(waited);
  console.log(result);
}
main();

```

### Starter code: python

```python
import sys


def handle_request_from_c(pool_available, request_timeout_ms, pool_wait_ms):
    if pool_available <= 0:
        return pool_wait_ms, 'SUCCESS'
    return 0, 'SUCCESS'


def main():
    line = sys.stdin.read().strip().split('\n')[0]
    pool_available, request_timeout_ms, pool_wait_ms = map(int, line.split(' '))
    waited, result = handle_request_from_c(pool_available, request_timeout_ms, pool_wait_ms)
    print(waited)
    print(result)


main()

```

### Starter code: java

```java
import java.io.*;

public class Main {
  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    int poolAvailable = Integer.parseInt(parts[0]);
    int requestTimeoutMs = Integer.parseInt(parts[1]);
    int poolWaitMs = Integer.parseInt(parts[2]);
    if (poolAvailable <= 0) {
      System.out.println(poolWaitMs);
      System.out.println("SUCCESS");
    } else {
      System.out.println(0);
      System.out.println("SUCCESS");
    }
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>

int main() {
    int poolAvailable, requestTimeoutMs, poolWaitMs;
    std::cin >> poolAvailable >> requestTimeoutMs >> poolWaitMs;
    if (poolAvailable <= 0) {
        std::cout << poolWaitMs << std::endl;
        std::cout << "SUCCESS" << std::endl;
    } else {
        std::cout << 0 << std::endl;
        std::cout << "SUCCESS" << std::endl;
    }
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
0 50 2000

```

Expected:

```
50
SERVICE_UNAVAILABLE
```

**Test 2**

Input:

```
0 500 200

```

Expected:

```
200
SUCCESS
```
