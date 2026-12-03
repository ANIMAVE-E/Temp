# B Becomes Slow

*Level 4: Production Nightmare* · Tags: Resilience, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/b-becomes-slow

**The Failure That Spreads**

🕒 *Friday, 8:45 AM*

*The circuit breaker tripped, right on schedule. Every request after it still waited out the full timeout anyway.*

The timeout fix helped, individual calls stop waiting forever. But there's a circuit breaker too, meant to notice when B is unhealthy and start failing fast instead of hammering it with doomed requests. It's tracking failures correctly, flipping to OPEN exactly when it should. Nothing downstream is checking whether it's open before making the call.

### Contract

- callB(breaker, latencyMs, timeoutMs) must check the circuit breaker's state before attempting the call.
- If the breaker is OPEN, the call must fail fast (FAST_FAIL, zero wait) without attempting to reach B at all.
- A call that times out must trip the breaker to OPEN, so every subsequent call is fast-failed instead of waiting out the timeout again.
- Total time spent waiting across a sequence of calls after the breaker trips must stay bounded, not grow with every additional call.

### Input

First line: "timeoutMs n". Next n lines: the latency of that call to B.

### Output

Two lines: total time waited across all calls, then every call's result, comma-separated.

### Sample

```json
{
  "stdin": "100 3\n500\n500\n500\n",
  "expected": "100\nTIMEOUT,FAST_FAIL,FAST_FAIL"
}
```

### Sample explanation

The first call times out and trips the breaker. The next two calls must fail fast without waiting, since the breaker is already known to be open.

### Starter code: javascript

```javascript
// BUG: the circuit breaker tracks failures and trips OPEN, but callB
// never actually checks the breaker's state before attempting the call,
// so once B is known to be unhealthy, every subsequent request still
// tries the full call and waits out the timeout anyway, instead of
// failing fast.
function callB(breaker, latencyMs, timeoutMs) {
  const waited = Math.min(latencyMs, timeoutMs);
  const result = latencyMs > timeoutMs ? 'TIMEOUT' : 'SUCCESS';
  if (result === 'TIMEOUT') breaker.state = 'OPEN';
  return { waited, result };
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [timeoutMs, n] = lines[0].split(' ').map(Number);
  const breaker = { state: 'CLOSED' };
  let totalWaited = 0;
  const results = [];
  for (let i = 0; i < n; i++) {
    const latencyMs = Number(lines[1 + i]);
    const { waited, result } = callB(breaker, latencyMs, timeoutMs);
    totalWaited += waited;
    results.push(result);
  }
  console.log(totalWaited);
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import sys


def call_b(breaker, latency_ms, timeout_ms):
    waited = min(latency_ms, timeout_ms)
    result = 'TIMEOUT' if latency_ms > timeout_ms else 'SUCCESS'
    if result == 'TIMEOUT':
        breaker['state'] = 'OPEN'
    return waited, result


def main():
    lines = sys.stdin.read().strip().split('\n')
    timeout_ms, n = map(int, lines[0].split(' '))
    breaker = {'state': 'CLOSED'}
    total_waited = 0
    results = []
    for i in range(n):
        latency_ms = int(lines[1 + i])
        waited, result = call_b(breaker, latency_ms, timeout_ms)
        total_waited += waited
        results.append(result)
    print(total_waited)
    print(','.join(results))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static String breakerState = "CLOSED";

  static int[] callB(int latencyMs, int timeoutMs, List<String> results) {
    int waited = Math.min(latencyMs, timeoutMs);
    String result = latencyMs > timeoutMs ? "TIMEOUT" : "SUCCESS";
    if (result.equals("TIMEOUT")) breakerState = "OPEN";
    results.add(result);
    return new int[]{waited};
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    int timeoutMs = Integer.parseInt(parts[0]);
    int n = Integer.parseInt(parts[1]);
    int totalWaited = 0;
    List<String> results = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      int latencyMs = Integer.parseInt(br.readLine().trim());
      int[] r = callB(latencyMs, timeoutMs, results);
      totalWaited += r[0];
    }
    System.out.println(totalWaited);
    System.out.println(String.join(",", results));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>

int main() {
    int timeoutMs, n;
    std::cin >> timeoutMs >> n;
    std::string breakerState = "CLOSED";
    int totalWaited = 0;
    std::vector<std::string> results;
    for (int i = 0; i < n; i++) {
        int latencyMs;
        std::cin >> latencyMs;
        int waited = std::min(latencyMs, timeoutMs);
        std::string result = latencyMs > timeoutMs ? "TIMEOUT" : "SUCCESS";
        if (result == "TIMEOUT") breakerState = "OPEN";
        totalWaited += waited;
        results.push_back(result);
    }
    std::cout << totalWaited << std::endl;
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
50 4
30
200
200
30

```

Expected:

```
80
SUCCESS,TIMEOUT,FAST_FAIL,FAST_FAIL
```

**Test 2**

Input:

```
100 2
50
60

```

Expected:

```
110
SUCCESS,SUCCESS
```
