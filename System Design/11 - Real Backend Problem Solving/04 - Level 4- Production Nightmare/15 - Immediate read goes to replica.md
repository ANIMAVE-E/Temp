# Immediate Read Goes To Replica

*Level 4: Production Nightmare* · Tags: Distributed Systems, Data Integrity · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/immediate-read-goes-to-replica

**The Replica That Doesn't Know**

🕒 *Thursday, 11:20 AM*

*There are three replicas. Two are fully caught up. The router keeps picking the one that isn't.*

The read-your-writes fix from this morning didn't fully solve it, some reads still come back stale. The read router picks a replica to serve the request, and it's always grabbing whichever one is first in its list, whether or not that particular replica has actually caught up to the write it's supposed to be reflecting.

### Contract

- readFromReplicas(replicas, key, minVersion) must return data from a replica whose version is at least minVersion.
- A replica whose version is behind minVersion must never be used to answer the read, even if it happens to be first in the list.
- If multiple replicas are caught up, any one of them may serve the read, but a lagging replica must always be skipped in favor of one that isn't.

### Input

First line: number of replicas, n. Next n lines: "version key value" for that replica's state. Last line: "key minVersion" for the read.

### Output

One line: the value read (or "(null)" if no replica qualifies).

### Sample

```json
{
  "stdin": "2\n1 key1 stale\n3 key1 fresh\nkey1 3\n",
  "expected": "fresh"
}
```

### Sample explanation

The first replica is only at version 1, behind the required version 3, its data must be skipped in favor of the second replica, which has caught up.

### Starter code: javascript

```javascript
// A read is routed to whichever replica is available, but different
// replicas can be at different points in the replication stream.
// BUG: always reads from the first replica in the list without checking
// whether ITS version has actually caught up to the version the read is
// expecting, so a lagging replica can serve stale data even when a
// perfectly up-to-date replica is sitting right there in the same list.
function readFromReplicas(replicas, key, minVersion) {
  return replicas[0].data[key];
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const n = parseInt(lines[0], 10);
  const replicas = [];
  for (let i = 0; i < n; i++) {
    const parts = lines[1 + i].split(' ');
    const version = Number(parts[0]);
    const key = parts[1];
    const value = parts[2];
    replicas.push({ version, data: { [key]: value } });
  }
  const [readKey, minVersion] = lines[1 + n].split(' ');
  const result = readFromReplicas(replicas, readKey, Number(minVersion));
  console.log(result === undefined ? '(null)' : result);
}
main();

```

### Starter code: python

```python
import sys


def read_from_replicas(replicas, key, min_version):
    return replicas[0]['data'].get(key)


def main():
    lines = sys.stdin.read().strip().split('\n')
    n = int(lines[0])
    replicas = []
    for i in range(n):
        parts = lines[1 + i].split(' ')
        version = int(parts[0])
        key, value = parts[1], parts[2]
        replicas.append({'version': version, 'data': {key: value}})
    read_key, min_version = lines[1 + n].split(' ')
    result = read_from_replicas(replicas, read_key, int(min_version))
    print('(null)' if result is None else result)


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class Replica { int version; Map<String, String> data = new HashMap<>(); }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    int n = Integer.parseInt(br.readLine().trim());
    List<Replica> replicas = new ArrayList<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      Replica r = new Replica();
      r.version = Integer.parseInt(parts[0]);
      r.data.put(parts[1], parts[2]);
      replicas.add(r);
    }
    String[] parts = br.readLine().trim().split(" ");
    String readKey = parts[0];
    String result = replicas.get(0).data.get(readKey);
    System.out.println(result == null ? "(null)" : result);
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <string>
#include <vector>
#include <map>

struct Replica { int version; std::map<std::string, std::string> data; };

int main() {
    int n;
    std::cin >> n;
    std::vector<Replica> replicas;
    for (int i = 0; i < n; i++) {
        int version; std::string key, value;
        std::cin >> version >> key >> value;
        Replica r; r.version = version; r.data[key] = value;
        replicas.push_back(r);
    }
    std::string readKey; int minVersion;
    std::cin >> readKey >> minVersion;
    auto it = replicas[0].data.find(readKey);
    if (it == replicas[0].data.end()) std::cout << "(null)" << std::endl;
    else std::cout << it->second << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
3
1 k v1
2 k v2
5 k v5
k 4

```

Expected:

```
v5
```

**Test 2**

Input:

```
1
5 only val
only 5

```

Expected:

```
val
```
