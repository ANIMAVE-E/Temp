# Database Transaction Succeeds

*Level 4: Production Nightmare* · Tags: Data Integrity, Distributed Systems · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/database-transaction-succeeds

**The Event That Was Never Lost**

🕒 *Tuesday, 10:00 AM*

*Every order in the database. A chunk of them never made it to the shipping queue.*

Support is fielding complaints about orders that were charged and confirmed but never shipped. The database has every one of them, clean and consistent. But the event that's supposed to tell the fulfillment system "go ship this" only goes out at the exact moment the order is created, and if the message bus happened to be having a bad five minutes right then, that event just never existed.

### Contract

- createOrder must save the order durably regardless of whether the event bus is reachable at that moment.
- The fact that an order still needs its event published must be recorded durably in the SAME operation as saving the order, not only attempted opportunistically.
- A later flush, once the event bus is reachable again, must be able to publish every order's event that hasn't been published yet, even ones created while the bus was down.
- No order's event may be permanently lost just because the event bus was briefly unreachable at creation time.

### Input

First line: number of orders, n. Next n lines: "orderId eventBusUpAtCreateTime" (1 or 0). Last line: eventBusUpLater (1 or 0), whether the bus is reachable during a later flush.

### Output

One line: each order's final outcome (PUBLISHED or LOST), in order, comma-separated.

### Sample

```json
{
  "stdin": "1\norder1 0\n1\n",
  "expected": "PUBLISHED"
}
```

### Sample explanation

The event bus was down when order1 was created, but it comes back up before the later flush, the event must not be lost just because it couldn't go out immediately.

### Starter code: javascript

```javascript
// BUG: the DB write and the event publish are coupled into one step, if
// the event bus happens to be unreachable at that exact moment, the
// event is simply gone, there's no record anywhere that it still needs
// to be sent, even though the order itself was saved successfully.
function createOrder(db, eventBus, orderId, eventBusUp) {
  db[orderId] = true;
  if (eventBusUp) {
    eventBus.push(orderId);
    return 'PUBLISHED';
  }
  return 'LOST';
}

function flushLater(db, eventBus, orderIds, eventBusUp) {
  // Nothing to flush, there was never a durable record of which events
  // still needed publishing.
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(lines[0], 10);
  const db = {};
  const eventBus = [];
  const orderIds = [];
  for (let i = 0; i < n; i++) {
    const [orderId, upStr] = lines[1 + i].split(' ');
    orderIds.push(orderId);
    createOrder(db, eventBus, orderId, upStr === '1');
  }
  const laterUpStr = lines[1 + n].trim();
  flushLater(db, eventBus, orderIds, laterUpStr === '1');

  const published = new Set(eventBus);
  const results = orderIds.map((id) => (published.has(id) ? 'PUBLISHED' : 'LOST'));
  console.log(results.join(','));
}
main();

```

### Starter code: python

```python
import sys


def create_order(db, event_bus, order_id, event_bus_up):
    db[order_id] = True
    if event_bus_up:
        event_bus.append(order_id)
        return 'PUBLISHED'
    return 'LOST'


def main():
    lines = sys.stdin.read().strip().split('\n')
    n = int(lines[0])
    db = {}
    event_bus = []
    order_ids = []
    for i in range(n):
        order_id, up_str = lines[1 + i].split(' ')
        order_ids.append(order_id)
        create_order(db, event_bus, order_id, up_str == '1')

    published = set(event_bus)
    results = ['PUBLISHED' if oid in published else 'LOST' for oid in order_ids]
    print(','.join(results))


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
    Set<String> eventBus = new HashSet<>();
    List<String> orderIds = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      String orderId = parts[0];
      boolean up = parts[1].equals("1");
      orderIds.add(orderId);
      if (up) eventBus.add(orderId);
    }
    List<String> results = new ArrayList<>();
    for (String id : orderIds) results.add(eventBus.contains(id) ? "PUBLISHED" : "LOST");
    System.out.println(String.join(",", results));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <set>

int main() {
    int n;
    std::cin >> n;
    std::set<std::string> eventBus;
    std::vector<std::string> orderIds;
    for (int i = 0; i < n; i++) {
        std::string orderId;
        int up;
        std::cin >> orderId >> up;
        orderIds.push_back(orderId);
        if (up == 1) eventBus.insert(orderId);
    }
    std::vector<std::string> results;
    for (auto& id : orderIds) results.push_back(eventBus.count(id) ? "PUBLISHED" : "LOST");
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
3
o1 1
o2 0
o3 0
1

```

Expected:

```
PUBLISHED,PUBLISHED,PUBLISHED
```

**Test 2**

Input:

```
2
o1 0
o2 0
0

```

Expected:

```
LOST,LOST
```
