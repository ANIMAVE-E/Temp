# Two Users Receive Different Versions Of The Same Resource

*Level 2: Hidden Backend Bugs* · Tags: Caching, Distributed Systems · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/two-users-receive-different-versions-of-the-same-resource

**The Cache That Lies**

🕒 *Wednesday, 6:50 PM*

*Two support tickets, same resource, two different answers.*

Two customers are looking at the exact same record and describing two different values, at the exact same moment. There are two app servers behind the load balancer, and whichever one a request happens to land on decides what the customer sees. A write on one server isn't reaching the other, even though both talk to the same database.

### Contract

- Each AppInstance shares the same underlying database with every other instance.
- read(id) may cache locally so repeated reads on the same instance are cheap.
- write(id, value) updates the shared database.
- After any write on any instance, a read for that id on ANY instance must return the newly written value, not a locally cached value from before the write.

### Input

First line: "n ops", n records then ops operations. Next n lines: "id value". Next ops lines: "READ instance id" or "WRITE instance id value", where instance is 1 or 2, processed in order.

### Output

One line: the result of every READ, in order, comma-separated.

### Sample

```json
{
  "stdin": "1 4\nA old\nREAD 1 A\nREAD 2 A\nWRITE 1 A new\nREAD 2 A\n",
  "expected": "old,old,new"
}
```

### Sample explanation

Both instances read A as old and cache it locally. Instance 1 writes new. The next read, from instance 2, must see new, not the value instance 2 cached before the write happened.

### Starter code: javascript

```javascript
// Two application instances share a database but each keeps its own local
// in-memory cache (a common setup behind a load balancer). One instance
// handles a write, the other still has the old value cached.
class AppInstance {
  constructor(sharedDb) {
    this.db = sharedDb; // shared across all instances
    this.cache = {}; // local to this instance only
  }

  read(id) {
    if (id in this.cache) return this.cache[id];
    const value = this.db[id];
    this.cache[id] = value;
    return value;
  }

  // BUG: writes to the shared database but only invalidates THIS
  // instance's local cache, other instances behind the load balancer keep
  // serving their own stale cached copy.
  write(id, value) {
    this.db[id] = value;
    this.cache[id] = value;
  }
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [n, ops] = lines[0].split(' ').map(Number);
  const db = {};
  for (let i = 0; i < n; i++) {
    const [id, val] = lines[1 + i].split(' ');
    db[id] = val;
  }
  const instances = { 1: new AppInstance(db), 2: new AppInstance(db) };
  const out = [];
  for (let i = 0; i < ops; i++) {
    const parts = lines[1 + n + i].split(' ');
    const inst = instances[parts[1]];
    if (parts[0] === 'READ') {
      out.push(inst.read(parts[2]));
    } else {
      inst.write(parts[2], parts[3]);
    }
  }
  console.log(out.join(','));
}
main();

```

### Starter code: python

```python
import sys


class AppInstance:
    def __init__(self, shared_db):
        self.db = shared_db
        self.cache = {}

    def read(self, id_):
        if id_ in self.cache:
            return self.cache[id_]
        value = self.db[id_]
        self.cache[id_] = value
        return value

    # BUG: writes to the shared database but only invalidates THIS
    # instance's local cache, other instances behind the load balancer keep
    # serving their own stale cached copy.
    def write(self, id_, value):
        self.db[id_] = value
        self.cache[id_] = value


def main():
    lines = sys.stdin.read().strip().split('\n')
    n, ops = map(int, lines[0].split(' '))
    db = {}
    for i in range(n):
        id_, val = lines[1 + i].split(' ')
        db[id_] = val
    instances = {'1': AppInstance(db), '2': AppInstance(db)}
    out = []
    for i in range(ops):
        parts = lines[1 + n + i].split(' ')
        inst = instances[parts[1]]
        if parts[0] == 'READ':
            out.append(inst.read(parts[2]))
        else:
            inst.write(parts[2], parts[3])
    print(','.join(out))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class AppInstance {
    Map<String, String> db;
    Map<String, String> cache = new HashMap<>();
    AppInstance(Map<String, String> db) { this.db = db; }

    String read(String id) {
      if (cache.containsKey(id)) return cache.get(id);
      String value = db.get(id);
      cache.put(id, value);
      return value;
    }

    // BUG: writes to the shared database but only invalidates THIS
    // instance's local cache, other instances keep serving stale copies.
    void write(String id, String value) {
      db.put(id, value);
      cache.put(id, value);
    }
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] firstLine = br.readLine().trim().split(" ");
    int n = Integer.parseInt(firstLine[0]);
    int ops = Integer.parseInt(firstLine[1]);

    Map<String, String> db = new LinkedHashMap<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      db.put(parts[0], parts[1]);
    }
    Map<String, AppInstance> instances = new HashMap<>();
    instances.put("1", new AppInstance(db));
    instances.put("2", new AppInstance(db));
    List<String> out = new ArrayList<>();
    for (int i = 0; i < ops; i++) {
      String[] parts = br.readLine().trim().split(" ");
      AppInstance inst = instances.get(parts[1]);
      if (parts[0].equals("READ")) {
        out.add(inst.read(parts[2]));
      } else {
        inst.write(parts[2], parts[3]);
      }
    }
    System.out.println(String.join(",", out));
  }
}

```

### Starter code: cpp

```cpp
#include <iostream>
#include <map>
#include <string>
#include <vector>

class AppInstance {
public:
    std::map<std::string, std::string>* db;
    std::map<std::string, std::string> cache;
    AppInstance(std::map<std::string, std::string>* db) : db(db) {}

    std::string read(const std::string& id) {
        auto it = cache.find(id);
        if (it != cache.end()) return it->second;
        std::string value = (*db)[id];
        cache[id] = value;
        return value;
    }

    // BUG: writes to the shared database but only invalidates THIS
    // instance's local cache, other instances keep serving stale copies.
    void write(const std::string& id, const std::string& value) {
        (*db)[id] = value;
        cache[id] = value;
    }
};

int main() {
    int n, ops;
    std::cin >> n >> ops;
    std::map<std::string, std::string> db;
    for (int i = 0; i < n; i++) {
        std::string id, val;
        std::cin >> id >> val;
        db[id] = val;
    }
    AppInstance inst1(&db), inst2(&db);
    std::vector<std::string> out;
    for (int i = 0; i < ops; i++) {
        std::string op, which, id;
        std::cin >> op >> which >> id;
        AppInstance& inst = (which == "1") ? inst1 : inst2;
        if (op == "READ") {
            out.push_back(inst.read(id));
        } else {
            std::string value;
            std::cin >> value;
            inst.write(id, value);
        }
    }
    for (size_t i = 0; i < out.size(); i++) {
        if (i > 0) std::cout << ",";
        std::cout << out[i];
    }
    std::cout << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
1 8
A v0
READ 1 A
READ 2 A
WRITE 2 A v1
READ 1 A
WRITE 1 A v2
READ 2 A
READ 1 A
READ 2 A

```

Expected:

```
v0,v0,v1,v2,v2,v2
```

**Test 2**

Input:

```
2 6
A a0
B b0
READ 1 A
READ 2 B
WRITE 1 B b1
READ 2 B
WRITE 2 A a1
READ 1 A

```

Expected:

```
a0,b0,b1,a1
```
