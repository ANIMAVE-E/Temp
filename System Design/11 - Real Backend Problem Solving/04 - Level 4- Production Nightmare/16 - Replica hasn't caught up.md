# Replica Hasn't Caught Up

*Level 4: Production Nightmare* · Tags: Distributed Systems, Data Integrity · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/replica-hasnt-caught-up

**The Replica That Doesn't Know**

🕒 *Thursday, 11:45 AM*

*The client got a success response. The primary crashed a second later. The write never existed anywhere else.*

A write was acknowledged as successful, and then the primary database instance went down, an unrelated infrastructure blip, the kind of thing that's supposed to be survivable. Failover to a replica happened automatically, exactly as designed. The write that was already confirmed successful simply isn't there.

### Contract

- writeWithAck(primary, replicas, key, value) must not report ACKNOWLEDGED to the caller until the write is durable somewhere beyond just the primary.
- At least one replica must have the write applied before the write is acknowledged as successful.
- A failover read from a replica, immediately after an acknowledged write, must be able to find that write.

### Input

One line: "key value".

### Output

Two lines: the acknowledgement result, then what a failover read from the replica finds (or "(lost)" if it's not there).

### Sample

```json
{
  "stdin": "key1 val1\n",
  "expected": "ACKNOWLEDGED\nval1"
}
```

### Sample explanation

The write must be present on the replica by the time the primary acknowledges it, since only the replica survives if the primary goes down right after.

### Starter code: javascript

```javascript
// BUG: acknowledges the write to the client as soon as it lands on the
// primary, without waiting for at least one replica to also have it, so
// if the primary is lost right after, the write vanishes with it even
// though the client was already told it succeeded.
function writeWithAck(primary, replicas, key, value) {
  primary.data[key] = value;
  return 'ACKNOWLEDGED';
}

function failoverRead(replicas, key) {
  return replicas[0].data[key];
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [key, value] = lines[0].split(' ');
  const primary = { data: {} };
  const replicas = [{ data: {} }];
  const ackResult = writeWithAck(primary, replicas, key, value);
  // Primary is lost immediately after acknowledging the write.
  const readResult = failoverRead(replicas, key);
  console.log(ackResult);
  console.log(readResult === undefined ? '(lost)' : readResult);
}
main();

```

### Starter code: python

```python
import sys


def write_with_ack(primary, replicas, key, value):
    primary['data'][key] = value
    return 'ACKNOWLEDGED'


def failover_read(replicas, key):
    return replicas[0]['data'].get(key)


def main():
    line = sys.stdin.read().strip().split('\n')[0]
    key, value = line.split(' ')
    primary = {'data': {}}
    replicas = [{'data': {}}]
    ack_result = write_with_ack(primary, replicas, key, value)
    read_result = failover_read(replicas, key)
    print(ack_result)
    print('(lost)' if read_result is None else read_result)


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] parts = br.readLine().trim().split(" ");
    String key = parts[0], value = parts[1];
    Map<String, String> primaryData = new HashMap<>();
    Map<String, String> replicaData = new HashMap<>();
    primaryData.put(key, value);
    String ackResult = "ACKNOWLEDGED";
    String readResult = replicaData.get(key);
    System.out.println(ackResult);
    System.out.println(readResult == null ? "(lost)" : readResult);
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <map>

int main() {
    std::string key, value;
    std::cin >> key >> value;
    std::map<std::string, std::string> primaryData;
    std::map<std::string, std::string> replicaData;
    primaryData[key] = value;
    std::cout << "ACKNOWLEDGED" << std::endl;
    auto it = replicaData.find(key);
    if (it == replicaData.end()) std::cout << "(lost)" << std::endl;
    else std::cout << it->second << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
orderId ORD-789

```

Expected:

```
ACKNOWLEDGED
ORD-789
```

**Test 2**

Input:

```
flag true

```

Expected:

```
ACKNOWLEDGED
true
```
