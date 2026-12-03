# Event Publishing Fails

*Level 4: Production Nightmare* · Tags: Data Integrity, Distributed Systems · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/event-publishing-fails

**The Event That Was Never Lost**

🕒 *Tuesday, 10:20 AM*

*The outbox pattern was supposed to fix this. Some events are still going missing.*

The team added an outbox table so orders and their events are written together, no more dual-write problem. But a handful of events from this morning's flush batch are still unaccounted for, and the outbox table is empty, like they were flushed successfully, except the fulfillment system never received them.

### Contract

- flushOutbox(outbox, eventBus, publishResults) attempts to publish every pending outbox entry, publishResults[i] tells whether entry i's publish attempt succeeded.
- An entry whose publish attempt succeeded must be published to the event bus and removed from the outbox.
- An entry whose publish attempt failed must remain in the outbox afterward, available to be retried on the next flush.
- A partially successful flush must never clear entries that didn't actually succeed.

### Input

Two lines: the outbox entries (space-separated), then their publish results (1 for success, 0 for failure), matched by position.

### Output

Two lines: the outbox's remaining contents after the flush (or "(empty)"), then the entries that were published, comma-separated.

### Sample

```json
{
  "stdin": "e1 e2 e3\n1 0 1\n",
  "expected": "e2\ne1,e3"
}
```

### Sample explanation

e1 and e3 published successfully and leave the outbox. e2 failed to publish and must remain in the outbox for a later retry, not be discarded.

### Starter code: javascript

```javascript
// BUG: clears the ENTIRE outbox after a flush attempt, regardless of
// which individual events actually succeeded, so an event that failed to
// publish gets removed anyway and is never retried, permanently lost.
function flushOutbox(outbox, eventBus, publishResults) {
  for (let i = 0; i < outbox.length; i++) {
    if (publishResults[i]) eventBus.push(outbox[i]);
  }
  outbox.length = 0;
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const outbox = lines[0].split(' ');
  const publishResults = lines[1].split(' ').map((x) => x === '1');
  const eventBus = [];
  flushOutbox(outbox, eventBus, publishResults);
  console.log(outbox.join(',') || '(empty)');
  console.log(eventBus.join(','));
}
main();

```

### Starter code: python

```python
import sys


def flush_outbox(outbox, event_bus, publish_results):
    for i in range(len(outbox)):
        if publish_results[i]:
            event_bus.append(outbox[i])
    outbox.clear()


def main():
    lines = sys.stdin.read().strip().split('\n')
    outbox = lines[0].split(' ')
    publish_results = [x == '1' for x in lines[1].split(' ')]
    event_bus = []
    flush_outbox(outbox, event_bus, publish_results)
    print(','.join(outbox) if outbox else '(empty)')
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
    String[] resultParts = br.readLine().trim().split(" ");
    boolean[] publishResults = new boolean[resultParts.length];
    for (int i = 0; i < resultParts.length; i++) publishResults[i] = resultParts[i].equals("1");

    List<String> eventBus = new ArrayList<>();
    for (int i = 0; i < outbox.size(); i++) {
      if (publishResults[i]) eventBus.add(outbox.get(i));
    }
    outbox.clear();

    System.out.println(outbox.isEmpty() ? "(empty)" : String.join(",", outbox));
    System.out.println(String.join(",", eventBus));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <sstream>

int main() {
    std::string line1, line2;
    std::getline(std::cin, line1);
    std::getline(std::cin, line2);
    std::vector<std::string> outbox;
    std::istringstream iss1(line1);
    std::string tok;
    while (iss1 >> tok) outbox.push_back(tok);
    std::vector<bool> publishResults;
    std::istringstream iss2(line2);
    while (iss2 >> tok) publishResults.push_back(tok == "1");

    std::vector<std::string> eventBus;
    for (size_t i = 0; i < outbox.size(); i++) {
        if (publishResults[i]) eventBus.push_back(outbox[i]);
    }
    outbox.clear();

    if (outbox.empty()) std::cout << "(empty)" << std::endl;
    else {
        for (size_t i = 0; i < outbox.size(); i++) { std::cout << outbox[i]; if (i+1<outbox.size()) std::cout << ","; }
        std::cout << std::endl;
    }
    for (size_t i = 0; i < eventBus.size(); i++) { std::cout << eventBus[i]; if (i+1<eventBus.size()) std::cout << ","; }
    std::cout << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
a b c d
0 0 1 0

```

Expected:

```
a,b,d
c
```

**Test 2**

Input:

```
x y
1 1

```

Expected:

```
(empty)
x,y
```
