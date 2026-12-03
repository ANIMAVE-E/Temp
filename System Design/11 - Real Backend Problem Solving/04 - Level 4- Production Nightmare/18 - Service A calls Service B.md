# Service A Calls Service B

*Level 4: Production Nightmare* · Tags: Resilience, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/service-a-calls-service-b

**The Failure That Spreads**

🕒 *Friday, 8:30 AM*

*Service B took five seconds to respond. Service A waited all five, no complaints, no timeout.*

A downstream dependency had a rough morning, response times spiking well past anything reasonable. Nothing in Service A's code noticed. It has a configured timeout sitting right there, a number everyone assumes is being enforced, and it just isn't wired up to anything.

### Contract

- callB(latencyMs, timeoutMs) must never wait longer than timeoutMs for a response.
- If B's actual latency exceeds timeoutMs, the call must return TIMEOUT and the caller must not be blocked any longer than timeoutMs.
- If B responds within timeoutMs, the call must return SUCCESS with the actual wait time.

### Input

One line: "latencyMs timeoutMs".

### Output

Two lines: the actual time waited, then the result (SUCCESS or TIMEOUT).

### Sample

```json
{
  "stdin": "5000 100\n",
  "expected": "100\nTIMEOUT"
}
```

### Sample explanation

B takes 5000ms to respond, far past the 100ms timeout, the call must give up at 100ms rather than waiting the full 5000ms.

### Starter code: javascript

```javascript
// BUG: calls B with no timeout enforced at all, so however long B takes
// to respond, A just waits, unbounded, no matter how large that latency
// gets.
function callB(latencyMs, timeoutMs) {
  return { waited: latencyMs, result: 'SUCCESS' };
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [latencyMs, timeoutMs] = lines[0].split(' ').map(Number);
  const { waited, result } = callB(latencyMs, timeoutMs);
  console.log(waited);
  console.log(result);
}
main();

```

### Starter code: python

```python
import sys


def call_b(latency_ms, timeout_ms):
    return latency_ms, 'SUCCESS'


def main():
    line = sys.stdin.read().strip().split('\n')[0]
    latency_ms, timeout_ms = map(int, line.split(' '))
    waited, result = call_b(latency_ms, timeout_ms)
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
    int latencyMs = Integer.parseInt(parts[0]);
    int timeoutMs = Integer.parseInt(parts[1]);
    System.out.println(latencyMs);
    System.out.println("SUCCESS");
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>

int main() {
    int latencyMs, timeoutMs;
    std::cin >> latencyMs >> timeoutMs;
    std::cout << latencyMs << std::endl;
    std::cout << "SUCCESS" << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
300 200

```

Expected:

```
200
TIMEOUT
```

**Test 2**

Input:

```
50 100

```

Expected:

```
50
SUCCESS
```
