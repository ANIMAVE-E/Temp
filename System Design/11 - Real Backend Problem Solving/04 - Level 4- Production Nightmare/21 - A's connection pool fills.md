# As Connection Pool Fills

*Level 4: Production Nightmare* · Tags: Observability, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/as-connection-pool-fills

**The Failure That Spreads**

🕒 *Friday, 9:25 AM*

*The pool ran out with zero warning. The alert is configured to fire at 80% utilization.*

A's connection pool filled up completely and nobody got paged until it was already exhausted, even though there's supposed to be an early warning at 80% utilization. Pulling up the alerting code, the check is comparing the pool's raw available-connection count directly against the percentage threshold, as if they were the same kind of number.

### Contract

- checkPoolHealth(poolSize, available, warningThresholdPercent) must compute the pool's utilization as a percentage: (poolSize - available) / poolSize * 100.
- It must return WARNING only when that computed percentage is at or above warningThresholdPercent, and OK otherwise.
- The raw available connection count must never be compared directly against a percentage value, they are different units.

### Input

One line: "poolSize available warningThresholdPercent".

### Output

One line: OK or WARNING.

### Sample

```json
{
  "stdin": "10 8 80\n",
  "expected": "OK"
}
```

### Sample explanation

8 of 10 connections are available, only 20% utilization, well under the 80% warning threshold, this should report OK.

### Starter code: javascript

```javascript
// BUG: compares a raw connection COUNT against a PERCENTAGE threshold,
// mixing units entirely, so the warning doesn't reflect actual pool
// utilization at all, it's meaningless for any pool whose total size
// happens to be smaller than the percentage number itself.
function checkPoolHealth(poolSize, available, warningThresholdPercent) {
  if (available < warningThresholdPercent) {
    return 'WARNING';
  }
  return 'OK';
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [poolSize, available, threshold] = lines[0].split(' ').map(Number);
  console.log(checkPoolHealth(poolSize, available, threshold));
}
main();

```

### Starter code: python

```python
import sys


def check_pool_health(pool_size, available, warning_threshold_percent):
    if available < warning_threshold_percent:
        return 'WARNING'
    return 'OK'


def main():
    line = sys.stdin.read().strip().split('\n')[0]
    pool_size, available, threshold = map(int, line.split(' '))
    print(check_pool_health(pool_size, available, threshold))


main()

```

### Starter code: java

```java
import java.io.*;

public class Main {
  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    int poolSize = Integer.parseInt(parts[0]);
    int available = Integer.parseInt(parts[1]);
    int threshold = Integer.parseInt(parts[2]);
    System.out.println(available < threshold ? "WARNING" : "OK");
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>

int main() {
    int poolSize, available, threshold;
    std::cin >> poolSize >> available >> threshold;
    std::cout << (available < threshold ? "WARNING" : "OK") << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
20 15 80

```

Expected:

```
OK
```

**Test 2**

Input:

```
100 15 80

```

Expected:

```
WARNING
```
