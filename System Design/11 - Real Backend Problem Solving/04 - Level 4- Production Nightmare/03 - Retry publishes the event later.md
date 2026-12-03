# Retry Publishes The Event Later

*Level 4: Production Nightmare* · Tags: Data Integrity, Distributed Systems · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/retry-publishes-the-event-later

**The Event That Was Never Lost**

🕒 *Tuesday, 10:40 AM*

*The outbox retry never stops. Customers are getting the same shipping notification three, four times.*

The poller that retries failed outbox publishes runs on a fixed schedule, every few seconds, picking up whatever's still in the outbox. Support noticed customers getting duplicate shipping confirmations, sometimes three or four of the exact same notification. The events that already went out successfully are apparently still sitting in the outbox, waiting to go out again.

### Contract

- pollAndPublish(outbox, eventBus, cycles, willSucceedOnCycle) runs `cycles` poll cycles, each attempting to publish every entry still in the outbox.
- An entry whose publish attempt succeeds in a given cycle must be removed from the outbox immediately, before the next cycle runs.
- An entry must never be published to the event bus more than once across all cycles.
- An entry that hasn't succeeded yet must remain in the outbox and be retried on the next cycle.

### Input

First line: outbox entries (space-separated). Second line: number of poll cycles. Next lines, one per outbox entry: "entryId willSucceedOnCycle" (the 0-indexed cycle on which that entry's publish attempt first succeeds).

### Output

One line: every entry published, across all cycles, in the order it happened, comma-separated.

### Sample

```json
{
  "stdin": "e1 e2\n2\ne1 0\ne2 1\n",
  "expected": "e1,e2"
}
```

### Sample explanation

e1 succeeds on cycle 0 and must not be attempted again on cycle 1. e2 only succeeds on cycle 1.

### Starter code: javascript

```javascript
// A background poller retries publishing outbox entries periodically.
// BUG: never removes an entry from the outbox once it's been published
// successfully, so on a later poll cycle it's still sitting there
// "pending" and gets published to the bus again.
function pollAndPublish(outbox, eventBus, cycles, willSucceedOnCycle) {
  for (let c = 0; c < cycles; c++) {
    for (const eventId of outbox) {
      if (willSucceedOnCycle[eventId] <= c) {
        eventBus.push(eventId);
      }
    }
  }
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const outbox = lines[0].split(' ');
  const cycles = parseInt(lines[1], 10);
  const willSucceedOnCycle = {};
  const n = outbox.length;
  for (let i = 0; i < n; i++) {
    const [id, val] = lines[2 + i].split(' ');
    willSucceedOnCycle[id] = Number(val);
  }
  const eventBus = [];
  pollAndPublish(outbox, eventBus, cycles, willSucceedOnCycle);
  console.log(eventBus.join(','));
}
main();

```

### Starter code: python

```python
import sys


def poll_and_publish(outbox, event_bus, cycles, will_succeed_on_cycle):
    for c in range(cycles):
        for event_id in outbox:
            if will_succeed_on_cycle[event_id] <= c:
                event_bus.append(event_id)


def main():
    lines = sys.stdin.read().strip().split('\n')
    outbox = lines[0].split(' ')
    cycles = int(lines[1])
    will_succeed_on_cycle = {}
    n = len(outbox)
    for i in range(n):
        eid, val = lines[2 + i].split(' ')
        will_succeed_on_cycle[eid] = int(val)
    event_bus = []
    poll_and_publish(outbox, event_bus, cycles, will_succeed_on_cycle)
    print(','.join(event_bus))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    List<String> outbox = new ArrayList<>(Arrays.asList(br.readLine().trim().split(" ")));
    int cycles = Integer.parseInt(br.readLine().trim());
    Map<String, Integer> willSucceedOnCycle = new HashMap<>();
    for (int i = 0; i < outbox.size(); i++) {
      String[] parts = br.readLine().trim().split(" ");
      willSucceedOnCycle.put(parts[0], Integer.parseInt(parts[1]));
    }
    List<String> eventBus = new ArrayList<>();
    for (int c = 0; c < cycles; c++) {
      for (String eventId : outbox) {
        if (willSucceedOnCycle.get(eventId) <= c) eventBus.add(eventId);
      }
    }
    System.out.println(String.join(",", eventBus));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>
#include <sstream>

int main() {
    std::string line;
    std::getline(std::cin, line);
    std::vector<std::string> outbox;
    std::istringstream iss(line);
    std::string tok;
    while (iss >> tok) outbox.push_back(tok);

    int cycles;
    std::cin >> cycles;
    std::map<std::string, int> willSucceedOnCycle;
    for (size_t i = 0; i < outbox.size(); i++) {
        std::string id; int val;
        std::cin >> id >> val;
        willSucceedOnCycle[id] = val;
    }

    std::vector<std::string> eventBus;
    for (int c = 0; c < cycles; c++) {
        for (auto& eventId : outbox) {
            if (willSucceedOnCycle[eventId] <= c) eventBus.push_back(eventId);
        }
    }
    for (size_t i = 0; i < eventBus.size(); i++) {
        std::cout << eventBus[i];
        if (i + 1 < eventBus.size()) std::cout << ",";
    }
    std::cout << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
a b c
3
a 0
b 2
c 1

```

Expected:

```
a,c,b
```

**Test 2**

Input:

```
x
3
x 0

```

Expected:

```
x
```
