# Entire Service Becomes Unhealthy

*Level 4: Production Nightmare* · Tags: Observability, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/entire-service-becomes-unhealthy

**The Cache Stampede**

🕒 *Wednesday, 3:10 PM*

*The load balancer just pulled every healthy instance out of rotation because of a debug endpoint nobody uses.*

The cache stampede is contained, database load is back to normal, and yet the whole service just got marked unhealthy and the load balancer stopped routing traffic to any instance. The only thing actually struggling is a rarely-hit internal debug endpoint that's had a handful of errors, out of a handful of total requests, while everything customer-facing is running clean.

### Contract

- isServiceHealthy(endpoints, errorThreshold) must judge overall health from the TOTAL error rate across all endpoints combined (total errors divided by total requests), not any single endpoint's own rate in isolation.
- A low-traffic endpoint having a bad time must not, by itself, mark the whole service unhealthy if its absolute contribution to overall traffic and errors is negligible.
- The service must be reported UNHEALTHY only when the aggregate, traffic-weighted error rate actually exceeds errorThreshold.

### Input

First line: number of endpoints, n. Second line: error rate threshold (a decimal like 0.05). Next n lines: "requests errors" for that endpoint.

### Output

One line: HEALTHY or UNHEALTHY.

### Sample

```json
{
  "stdin": "2\n0.05\n10000 50\n5 4\n",
  "expected": "HEALTHY"
}
```

### Sample explanation

The first endpoint handles 10000 requests at a healthy 0.5% error rate. The second handles just 5 requests with 4 errors, an alarming 80% rate in isolation, but negligible against total traffic, the aggregate rate stays well under the 5% threshold.

### Starter code: javascript

```javascript
// BUG: checks each endpoint's OWN error rate independently, if ANY
// single endpoint exceeds the threshold, the whole service reports
// unhealthy, regardless of how little traffic that endpoint actually
// carries relative to everything else.
function isServiceHealthy(endpoints, errorThreshold) {
  for (const ep of endpoints) {
    const rate = ep.errors / ep.requests;
    if (rate > errorThreshold) return false;
  }
  return true;
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(lines[0], 10);
  const threshold = parseFloat(lines[1]);
  const endpoints = [];
  for (let i = 0; i < n; i++) {
    const [requests, errors] = lines[2 + i].split(' ').map(Number);
    endpoints.push({ requests, errors });
  }
  console.log(isServiceHealthy(endpoints, threshold) ? 'HEALTHY' : 'UNHEALTHY');
}
main();

```

### Starter code: python

```python
import sys


def is_service_healthy(endpoints, error_threshold):
    for requests, errors in endpoints:
        rate = errors / requests
        if rate > error_threshold:
            return False
    return True


def main():
    lines = sys.stdin.read().strip().split('\n')
    n = int(lines[0])
    threshold = float(lines[1])
    endpoints = []
    for i in range(n):
        requests, errors = map(int, lines[2 + i].split(' '))
        endpoints.append((requests, errors))
    print('HEALTHY' if is_service_healthy(endpoints, threshold) else 'UNHEALTHY')


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    double threshold = Double.parseDouble(br.readLine().trim());
    boolean healthy = true;
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      int requests = Integer.parseInt(parts[0]);
      int errors = Integer.parseInt(parts[1]);
      double rate = (double) errors / requests;
      if (rate > threshold) healthy = false;
    }
    System.out.println(healthy ? "HEALTHY" : "UNHEALTHY");
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>

int main() {
    int n;
    std::cin >> n;
    double threshold;
    std::cin >> threshold;
    bool healthy = true;
    for (int i = 0; i < n; i++) {
        int requests, errors;
        std::cin >> requests >> errors;
        double rate = (double)errors / requests;
        if (rate > threshold) healthy = false;
    }
    std::cout << (healthy ? "HEALTHY" : "UNHEALTHY") << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
3
0.1
1000 200
1000 200
1000 200

```

Expected:

```
UNHEALTHY
```

**Test 2**

Input:

```
1
0.02
50000 100

```

Expected:

```
HEALTHY
```
