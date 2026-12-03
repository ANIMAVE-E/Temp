# Traffic Increases Until The Service Collapses

*Level 3: Very Tricky* · Tags: Retries, Production Bug · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/traffic-increases-until-the-service-collapses

**The Retry That Makes Everything Worse**

🕒 *Monday, 4:00 PM*

*Traffic crept up 20% over an hour. Failed request count went up 500%.*

A gradual, unremarkable traffic increase, the kind that happens every afternoon, turned into a full outage. Once the backend went slightly over capacity, the failure count didn't grow with traffic, it grew far faster than traffic, like every failed request was somehow creating more failed requests behind it.

### Contract

- simulate(rounds, baseTraffic, increment, capacity) models traffic arriving in rounds, with incoming load increasing by increment each round.
- A request that fails because the backend is over capacity for that round must not be retried into a later round's load.
- Each round's failure count must depend only on that round's own incoming traffic and the backend's capacity, not on how many requests failed in previous rounds.
- totalFailed must grow proportionally with how far over capacity traffic gets, never faster.

### Input

One line: "rounds baseTraffic increment capacity".

### Output

One line: the total number of failed requests across all rounds.

### Sample

```json
{
  "stdin": "5 90 10 100\n",
  "expected": "60"
}
```

### Sample explanation

Traffic per round is 90, 100, 110, 120, 130 against a capacity of 100. Failures should be 0, 0, 10, 20, 30 (total 60), each round's failures matching only how far that round's own traffic exceeds capacity.

### Starter code: javascript

```javascript
// Simulates rounds of incoming traffic against a backend with fixed
// capacity. Any request that fails because the backend is over capacity
// gets retried on the next round.
// BUG: retries always carry forward onto the next round's load with no
// circuit breaker, so once the system is even slightly over capacity, the
// retried failures pile onto NEW incoming traffic, pushing the system
// further over capacity, which creates even more retries, snowballing
// until the whole service collapses under its own retry traffic.
function simulate(rounds, baseTraffic, increment, capacity) {
  let carriedOver = 0;
  let totalFailed = 0;
  for (let r = 0; r < rounds; r++) {
    const incoming = baseTraffic + increment * r;
    const load = incoming + carriedOver;
    const failed = Math.max(0, load - capacity);
    totalFailed += failed;
    carriedOver = failed;
  }
  return totalFailed;
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [rounds, baseTraffic, increment, capacity] = lines[0].split(' ').map(Number);
  console.log(simulate(rounds, baseTraffic, increment, capacity));
}
main();

```

### Starter code: python

```python
import sys


def simulate(rounds, base_traffic, increment, capacity):
    carried_over = 0
    total_failed = 0
    for r in range(rounds):
        incoming = base_traffic + increment * r
        load = incoming + carried_over
        failed = max(0, load - capacity)
        total_failed += failed
        carried_over = failed
    return total_failed


def main():
    line = sys.stdin.read().strip().split('\n')[0]
    rounds, base_traffic, increment, capacity = map(int, line.split(' '))
    print(simulate(rounds, base_traffic, increment, capacity))


main()

```

### Starter code: java

```java
import java.io.*;

public class Main {
  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    int rounds = Integer.parseInt(parts[0]);
    int baseTraffic = Integer.parseInt(parts[1]);
    int increment = Integer.parseInt(parts[2]);
    int capacity = Integer.parseInt(parts[3]);

    int carriedOver = 0;
    int totalFailed = 0;
    for (int r = 0; r < rounds; r++) {
      int incoming = baseTraffic + increment * r;
      int load = incoming + carriedOver;
      int failed = Math.max(0, load - capacity);
      totalFailed += failed;
      carriedOver = failed;
    }
    System.out.println(totalFailed);
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <algorithm>

int main() {
    int rounds, baseTraffic, increment, capacity;
    std::cin >> rounds >> baseTraffic >> increment >> capacity;

    int carriedOver = 0;
    int totalFailed = 0;
    for (int r = 0; r < rounds; r++) {
        int incoming = baseTraffic + increment * r;
        int load = incoming + carriedOver;
        int failed = std::max(0, load - capacity);
        totalFailed += failed;
        carriedOver = failed;
    }
    std::cout << totalFailed << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
6 100 20 100

```

Expected:

```
300
```

**Test 2**

Input:

```
4 50 5 100

```

Expected:

```
0
```
