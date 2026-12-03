# Updated Record Is Overwritten By Stale Cache

*Level 2: Hidden Backend Bugs* · Tags: Caching, Data Integrity · Languages: java, python, cpp, javascript

Source: https://algorithmxlr8.io/system-design/real-backend-problem-solving/updated-record-is-overwritten-by-stale-cache

**The Cache That Lies**

🕒 *Wednesday, 3:30 PM*

*Fixing the read path didn't fix it. Now a write is undoing someone else's change.*

The stale-read bug from this morning is patched, but now something worse is happening: a user's status gets set to 'suspended' by the trust and safety service, and minutes later it silently flips back to 'active' with no one touching it. The only thing that happened in between was an unrelated profile edit, changing a display name.

### Contract

- ProfileService is constructed once from a map of id to {name, status}.
- getProfile(id) may cache its result so repeated reads are cheap.
- updateName(id, name) must change only that record's name, it must never revert any other field to an older value.
- externalStatusUpdate(id, status) simulates another service writing status directly to the underlying store, bypassing this service entirely.
- After any sequence of operations, every field in the store must reflect the most recent write made to that specific field, regardless of which operation last touched the record as a whole.

### Input

First line: "n ops", n records then ops operations. Next n lines: "id name status". Next ops lines: "GET id", "UPDATE_NAME id name", or "EXTERNAL_STATUS id status", processed in order.

### Output

One line: every record's final "id:name:status", comma-separated, sorted by id.

### Sample

```json
{
  "stdin": "1 3\nA Alice active\nGET A\nEXTERNAL_STATUS A suspended\nUPDATE_NAME A Alicia\n",
  "expected": "A:Alicia:suspended"
}
```

### Sample explanation

GET caches A as {Alice, active}. EXTERNAL_STATUS changes A's status directly in the store to suspended, bypassing the cache. UPDATE_NAME must change only the name, the status must stay suspended, not revert to the cached active.

### Starter code: javascript

```javascript
class ProfileService {
  constructor(store) {
    this.store = store; // id -> { name, status } (the "database")
    this.cache = {};
  }

  getProfile(id) {
    if (id in this.cache) return this.cache[id];
    const value = { ...this.store[id] };
    this.cache[id] = value;
    return value;
  }

  // BUG: reads the (possibly stale) cached copy, changes one field, then
  // writes the WHOLE cached object back, clobbering any field that was
  // updated elsewhere since this profile was cached.
  updateName(id, name) {
    const profile = this.getProfile(id);
    profile.name = name;
    this.store[id] = { ...profile };
    this.cache[id] = { ...profile };
  }

  // Simulates another service updating a field directly in the database,
  // bypassing this service's cache entirely.
  externalStatusUpdate(id, status) {
    this.store[id].status = status;
  }
}

function main() {
  const lines = require('fs').readFileSync(0, 'utf8').trim().split('\n');
  const [n, ops] = lines[0].split(' ').map(Number);
  const store = {};
  for (let i = 0; i < n; i++) {
    const [id, name, status] = lines[1 + i].split(' ');
    store[id] = { name, status };
  }
  const svc = new ProfileService(store);
  for (let i = 0; i < ops; i++) {
    const parts = lines[1 + n + i].split(' ');
    if (parts[0] === 'GET') {
      svc.getProfile(parts[1]);
    } else if (parts[0] === 'UPDATE_NAME') {
      svc.updateName(parts[1], parts[2]);
    } else if (parts[0] === 'EXTERNAL_STATUS') {
      svc.externalStatusUpdate(parts[1], parts[2]);
    }
  }
  const ids = Object.keys(svc.store).sort();
  console.log(ids.map(id => `${id}:${svc.store[id].name}:${svc.store[id].status}`).join(','));
}
main();

```

### Starter code: python

```python
import sys


class ProfileService:
    def __init__(self, store):
        self.store = store
        self.cache = {}

    def get_profile(self, pid):
        if pid in self.cache:
            return self.cache[pid]
        value = dict(self.store[pid])
        self.cache[pid] = value
        return value

    # BUG: reads the (possibly stale) cached copy, changes one field, then
    # writes the WHOLE cached object back, clobbering any field that was
    # updated elsewhere since this profile was cached.
    def update_name(self, pid, name):
        profile = self.get_profile(pid)
        profile['name'] = name
        self.store[pid] = dict(profile)
        self.cache[pid] = dict(profile)

    def external_status_update(self, pid, status):
        self.store[pid]['status'] = status


def main():
    lines = sys.stdin.read().strip().split('\n')
    n, ops = map(int, lines[0].split(' '))
    store = {}
    for i in range(n):
        pid, name, status = lines[1 + i].split(' ')
        store[pid] = {'name': name, 'status': status}
    svc = ProfileService(store)
    for i in range(ops):
        parts = lines[1 + n + i].split(' ')
        if parts[0] == 'GET':
            svc.get_profile(parts[1])
        elif parts[0] == 'UPDATE_NAME':
            svc.update_name(parts[1], parts[2])
        elif parts[0] == 'EXTERNAL_STATUS':
            svc.external_status_update(parts[1], parts[2])
    ids = sorted(svc.store.keys())
    print(','.join(f"{pid}:{svc.store[pid]['name']}:{svc.store[pid]['status']}" for pid in ids))


main()

```

### Starter code: java

```java
import java.io.*;
import java.util.*;

public class Main {
  static class Profile { String name, status; Profile(String n, String s) { name=n; status=s; } Profile(Profile p) { name=p.name; status=p.status; } }

  static class ProfileService {
    Map<String, Profile> store;
    Map<String, Profile> cache = new HashMap<>();
    ProfileService(Map<String, Profile> s) { store = s; }

    Profile getProfile(String id) {
      if (cache.containsKey(id)) return cache.get(id);
      Profile value = new Profile(store.get(id));
      cache.put(id, value);
      return value;
    }

    // BUG: reads the (possibly stale) cached copy, changes one field, then
    // writes the WHOLE cached object back, clobbering any field that was
    // updated elsewhere since this profile was cached.
    void updateName(String id, String name) {
      Profile profile = getProfile(id);
      profile.name = name;
      store.put(id, new Profile(profile));
      cache.put(id, new Profile(profile));
    }

    void externalStatusUpdate(String id, String status) {
      store.get(id).status = status;
    }
  }

  public static void main(String[] args) throws IOException {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String[] firstLine = br.readLine().trim().split(" ");
    int n = Integer.parseInt(firstLine[0]);
    int ops = Integer.parseInt(firstLine[1]);

    Map<String, Profile> store = new LinkedHashMap<>();
    for (int i = 0; i < n; i++) {
      String[] parts = br.readLine().trim().split(" ");
      store.put(parts[0], new Profile(parts[1], parts[2]));
    }
    ProfileService svc = new ProfileService(store);
    for (int i = 0; i < ops; i++) {
      String[] parts = br.readLine().trim().split(" ");
      if (parts[0].equals("GET")) {
        svc.getProfile(parts[1]);
      } else if (parts[0].equals("UPDATE_NAME")) {
        svc.updateName(parts[1], parts[2]);
      } else if (parts[0].equals("EXTERNAL_STATUS")) {
        svc.externalStatusUpdate(parts[1], parts[2]);
      }
    }
    List<String> ids = new ArrayList<>(svc.store.keySet());
    Collections.sort(ids);
    List<String> out = new ArrayList<>();
    for (String id : ids) {
      Profile p = svc.store.get(id);
      out.add(id + ":" + p.name + ":" + p.status);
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

struct Profile { std::string name, status; };

class ProfileService {
public:
    std::map<std::string, Profile> store;
    std::map<std::string, Profile> cache;
    ProfileService(std::map<std::string, Profile> s) : store(std::move(s)) {}

    Profile getProfile(const std::string& id) {
        auto it = cache.find(id);
        if (it != cache.end()) return it->second;
        Profile value = store[id];
        cache[id] = value;
        return value;
    }

    // BUG: reads the (possibly stale) cached copy, changes one field, then
    // writes the WHOLE cached object back, clobbering any field that was
    // updated elsewhere since this profile was cached.
    void updateName(const std::string& id, const std::string& name) {
        Profile profile = getProfile(id);
        profile.name = name;
        store[id] = profile;
        cache[id] = profile;
    }

    void externalStatusUpdate(const std::string& id, const std::string& status) {
        store[id].status = status;
    }
};

int main() {
    int n, ops;
    std::cin >> n >> ops;
    std::map<std::string, Profile> store;
    for (int i = 0; i < n; i++) {
        std::string id, name, status;
        std::cin >> id >> name >> status;
        store[id] = Profile{name, status};
    }
    ProfileService svc(store);
    for (int i = 0; i < ops; i++) {
        std::string op;
        std::cin >> op;
        if (op == "GET") {
            std::string id;
            std::cin >> id;
            svc.getProfile(id);
        } else if (op == "UPDATE_NAME") {
            std::string id, name;
            std::cin >> id >> name;
            svc.updateName(id, name);
        } else if (op == "EXTERNAL_STATUS") {
            std::string id, status;
            std::cin >> id >> status;
            svc.externalStatusUpdate(id, status);
        }
    }
    bool first = true;
    for (auto& kv : svc.store) {
        if (!first) std::cout << ",";
        std::cout << kv.first << ":" << kv.second.name << ":" << kv.second.status;
        first = false;
    }
    std::cout << std::endl;
    return 0;
}

```

### Hidden test cases (2)

**Test 1**

Input:

```
2 8
A Alice active
B Bob active
GET A
GET B
EXTERNAL_STATUS A vip
EXTERNAL_STATUS B banned
UPDATE_NAME A Alicia
UPDATE_NAME B Bobby
UPDATE_NAME A Al
UPDATE_NAME B Bo

```

Expected:

```
A:Al:vip,B:Bo:banned
```

**Test 2**

Input:

```
1 5
A Alice active
GET A
UPDATE_NAME A Bea
EXTERNAL_STATUS A vip
GET A
UPDATE_NAME A Cee

```

Expected:

```
A:Cee:vip
```
