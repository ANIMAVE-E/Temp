# Redis for Caching and Coordination

*AI Engineer › AI Agent Development › Agent Backend Engineering* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-redis-for-caching-and-coordination

An agent backend runs on several servers and workers that need to share small fast pieces of data. A weather forecast fetched a minute ago should not be fetched again by the next server. Each daily alert should be sent by one worker and not by all three. A limit of five questions per user per minute must count across every server. **Redis** is an in memory data store that every process can reach over the network. A simple command usually finishes in under a millisecond when the server sits in the same data centre. Keys can expire on their own. Commands like SET with NX and INCR are atomic so two processes cannot both win. Agent backends use it as a cache for model and tool results and as a lock to make sure only one worker does a job. They also use it for shared counters and short lived state.

![Redis is shared by every server. It holds caches with expiry and locks with SET NX and counters with INCR and sessions and short state](../images/aad-redis-for-caching-and-coordination/overview.png)

*One fast shared store for many small jobs.*

This lesson covers caching tool results and stopping cache stampedes. It also covers locks and counters across servers. A Python example then uses a small Redis stand in to serve sea weather to fishing boats.

---

## 1. Understanding Redis Uses

These words describe how agent backends use a shared in memory store.

- **Cache:** A saved copy of a result so it does not need to be fetched again.
- **TTL:** Time to live after which a key removes itself.
- **Cache stampede:** Many requests refilling the same expired key at once.
- **SET NX:** Set a key only if it does not exist which works as a lock.
- **INCR:** Add one to a number in a single atomic step.
- **Atomic:** Done as one step so other processes cannot slip in halfway.

> 💡 **Think of It Like This**
> 
> Think of the notice board at the fishing harbour in Veraval. The harbour office writes the morning sea forecast on it with the time. Boat owners read the board instead of each phoning the weather office.
> 
> When the forecast is old only the first clerk who puts his name on the board may phone for a new one. The rest read the old one until it is updated. A tally mark on the board counts how many boats left today.
> 
> **The board is Redis. Its written time is the TTL. A name on the board is a lock. Each tally mark is an INCR.**

---

## 2. A Real Story: Three Alerts and No Forecast

Veraval is a port town in Gir Somnath district of Gujarat. It has one of the biggest fishing harbours in India and sits close to the Somnath temple.

### 2.1 The Setup

A boat owners association in Veraval ran an agent that answered sea weather and fish price questions. It also sent a storm alert each morning when winds were high. President Velji Solanki wanted every crew to check before going out. Developer Mittal Tandel ran the agent on three servers with a fresh weather lookup for every question.

### 2.2 What Went Wrong

On a rough morning hundreds of boats asked at once. Every question called the weather API and the daily quota ran out by noon. Afternoon boats got no forecast at all. All three servers also ran the morning alert job so every crew got the same storm alert three times.

Crews began to ignore the alerts because they came in threes.

![Every question called the weather API. The daily quota ran out by noon. Three workers sent the same alert. Boats got no forecast and three alerts](../images/aad-redis-for-caching-and-coordination/storm.png)

*Each server acted alone.*

### 2.3 Sharing Through Redis

Mittal added Redis between the servers.

> 💡 **Step by Step**
> 
> - Forecasts were cached by zone for ten minutes.
> - Cache keys held a version and every input.
> - On expiry one worker took a lock to refresh and others served the last value.
> - The morning alert took a lock named for the date before sending.
> - A shared counter limited questions per boat per minute.
> - Redis keys always had a TTL so nothing grew forever.

---

## 3. Caching Tool and Model Results

A cache saves money and time when the same answer is asked for often.

| Cache What | Good TTL | Key Holds |
|---|---|---|
| Weather or prices | Minutes | Zone or item and version |
| Document embeddings | Days or weeks | Hash of text and model |
| Model answers to fixed prompts | Hours | Hash of prompt and model and settings |
| User profile lookups | Minutes | User id |

> **Golden Rule**
> 
> Put every input that changes the answer into the cache key. A key that leaves out the user or the model returns wrong answers to the wrong people.

---

## 4. Stopping Stampedes

A popular key that expires can trigger a flood.

![When a cache key expires the first worker takes the lock and one call refills the cache. Other workers miss the lock and serve the last value so there is no flood of API calls](../images/aad-redis-for-caching-and-coordination/stampede.png)

*One refresh and many patient readers.*

- **Lock the refresh:** Only the worker that wins SET NX calls the API.
- **Serve stale:** Others return the last value for a moment.
- **Jitter TTLs:** Add a little random time so keys do not expire together.
- **Refresh early:** Renew hot keys shortly before they expire.

---

## 5. Locks and Counters

Coordination needs atomic steps. Reading a value and then writing it in two commands lets another server slip in between. Redis commands such as SET NX and INCR do the read and the write as one step.

- **Lock with an expiry:** SET key owner NX EX so a crashed worker does not hold it forever.
- **Release only your own lock:** Check the owner value before deleting. Do the check and the delete in one small Lua script because two separate commands leave a gap in which the lock can expire and pass to another worker.
- **Expiry longer than the work:** If the job outlives the lock another worker can take it. Pick an expiry well above the normal run time or extend the lock while the job is still alive.
- **Counters with a window:** INCR a key named for the minute such as `rate:boat-4521:2026-11-20T06:15` and give it a TTL. With the redis package that is `r.incr(key)` and then `r.expire(key, 60)` when the count comes back as 1.
- **Not a database:** Keep durable records in a real database.
- **Back up must not repeat actions:** A Redis lock is best effort. For an action that must never happen twice such as a payment also keep a unique row in the database so a second attempt fails there.

---

## 6. Redis Patterns in Python

This example uses a tiny Redis stand in with GET and SET with expiry and NX and INCR and a fake clock. It caches sea weather for three zones over an hour. It then lets twenty workers hit an expired key with and without a lock. Three workers next try to send the daily storm alert. A shared counter then limits questions per boat.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. With a real server you would use the redis package and the same commands such as `r.set(key, value, ex=600, nx=True)`. One difference is that real INCR takes no expiry so you set it with EXPIRE as shown in section 5. Valkey an open source fork of Redis speaks the same protocol and works with the same client.

```python
import json

CLOCK = {"t": 0.0}


class MiniRedis:
    def __init__(self):
        self.data = {}
        self.expires = {}

    def _alive(self, key):
        if key in self.expires and self.expires[key] <= CLOCK["t"]:
            self.data.pop(key, None)
            self.expires.pop(key, None)
        return key in self.data

    def get(self, key):
        return self.data[key] if self._alive(key) else None

    def set(self, key, value, ex=None, nx=False):
        if nx and self._alive(key):
            return False
        self.data[key] = value
        if ex:
            self.expires[key] = CLOCK["t"] + ex
        else:
            self.expires.pop(key, None)
        return True

    def delete(self, key):
        self.data.pop(key, None)
        self.expires.pop(key, None)

    def incr(self, key, ex=None):
        value = int(self.get(key) or 0) + 1
        keep = self.expires.get(key)
        self.data[key] = str(value)
        if keep:
            self.expires[key] = keep
        elif ex:
            self.expires[key] = CLOCK["t"] + ex
        return value


class WeatherApi:
    def __init__(self):
        self.calls = 0

    def forecast(self, zone):
        self.calls += 1
        return {"zone": zone, "wind_kmph": 38 + len(zone), "advice": "small boats stay near shore"}


def cached_forecast(r, api, zone, ttl=600):
    key = f"weather:v1:{zone}"
    hit = r.get(key)
    if hit:
        return json.loads(hit), "hit"
    value = api.forecast(zone)
    r.set(key, json.dumps(value), ex=ttl)
    r.set(f"stale:{key}", json.dumps(value))
    return value, "miss"


def part_cache():
    r, api = MiniRedis(), WeatherApi()
    zones = ["Veraval", "Mangrol", "Porbandar"]
    results = []
    for minute in range(0, 60, 2):
        CLOCK["t"] = minute * 60
        for z in zones:
            results.append(cached_forecast(r, api, z)[1])
    hits = results.count("hit")
    print(f"  {len(results)} questions in an hour  API calls {api.calls}  cache hits {hits} ({hits / len(results):.0%})")


def stampede(use_lock):
    r, api = MiniRedis(), WeatherApi()
    CLOCK["t"] = 0
    cached_forecast(r, api, "Veraval")
    api.calls = 0
    CLOCK["t"] = 601
    key = "weather:v1:Veraval"
    workers = range(20)
    misses = [w for w in workers if r.get(key) is None]
    served_stale = 0
    for w in misses:
        if not use_lock:
            value = api.forecast("Veraval")
            continue
        if r.set(f"lock:{key}", f"worker-{w}", ex=10, nx=True):
            value = api.forecast("Veraval")
        else:
            served_stale += 1
    if use_lock:
        r.set(key, json.dumps(value), ex=600)
        r.delete(f"lock:{key}")
    return api.calls, served_stale


def send_storm_alert(r, worker, use_lock, sent):
    if use_lock and not r.set("lock:alert:2026-11-20:storm", worker, ex=3600, nx=True):
        return
    sent.append(worker)


def part_alert(use_lock):
    r, sent = MiniRedis(), []
    for worker in ("worker-1", "worker-2", "worker-3"):
        send_storm_alert(r, worker, use_lock, sent)
    return sent


def part_counter():
    r = MiniRedis()
    CLOCK["t"] = 0
    answers = []
    for n in range(7):
        CLOCK["t"] = n * 5
        count = r.incr("rate:boat-GJ11-MM-4521:minute", ex=60)
        answers.append("ok" if count <= 5 else "slow down")
    return answers


def main():
    print("Caching sea weather with a 10 minute TTL")
    part_cache()
    print()
    print("20 workers ask the moment the cache expires")
    calls, _ = stampede(use_lock=False)
    print(f"  without a lock: {calls} API calls")
    calls, stale = stampede(use_lock=True)
    print(f"  with SET NX lock: {calls} API call and {stale} workers served the last value")
    print()
    print("Three workers wake for the daily storm alert")
    print(f"  without a lock: sent by {part_alert(False)}")
    print(f"  with SET NX lock: sent by {part_alert(True)}")
    print()
    print("Shared counter of 5 questions per boat per minute across all servers")
    print(f"  {part_counter()}")


main()
```

### 6.2 What You Will See

Save the file as redis_patterns.py and run `python redis_patterns.py`.

```text
Caching sea weather with a 10 minute TTL
  90 questions in an hour  API calls 18  cache hits 72 (80%)

20 workers ask the moment the cache expires
  without a lock: 20 API calls
  with SET NX lock: 1 API call and 19 workers served the last value

Three workers wake for the daily storm alert
  without a lock: sent by ['worker-1', 'worker-2', 'worker-3']
  with SET NX lock: sent by ['worker-1']

Shared counter of 5 questions per boat per minute across all servers
  ['ok', 'ok', 'ok', 'ok', 'ok', 'slow down', 'slow down']
```

### 6.3 How the Code Works

1. **MiniRedis.** Stores keys with optional expiry and supports NX and INCR.
2. **cached_forecast.** Returns a cached forecast or calls the API and saves it.
3. **stampede.** Expires a key and lets twenty workers refresh it with or without a lock.
4. **part_alert.** Lets three workers send the alert with or without a dated lock.
5. **part_counter.** Counts questions per boat per minute with INCR.

Look at the cache line. Ninety questions needed only 18 API calls. Without a lock twenty workers made twenty calls the moment the key expired. With the lock one call refilled it while nineteen workers served the last value. The alert went out once with the lock. The sixth and seventh questions in one minute were told to slow down.

### 6.4 Try These Changes Yourself

1. Set the TTL to 2 minutes and count API calls.
2. Make the lock owner check its value before releasing.
3. Add random jitter of up to a minute to each TTL.

---

## 7. Common Mistakes

These mistakes make a shared cache cause harm.

### 7.1 Mistakes Teams Make

- Cache keys that leave out the user or model.
- Keys with no expiry.
- Locks with no expiry.
- Deleting a lock owned by another worker.
- Treating Redis as the only copy of important data.
- Every popular key expiring at the same second.

> **Golden Rule**
> 
> Give every lock an expiry. A worker that crashes while holding a lock with no expiry blocks the job for good.

---

## 8. Interview Questions

These questions check whether you understand Redis in agent backends.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why cache tool results? | To save calls and time on repeated questions. |
| What is a cache stampede? | Many workers refreshing one expired key at once. |
| How does SET NX act as a lock? | Only the first caller can create the key. |
| Why give locks an expiry? | So a crashed worker does not hold them forever. |
| How do you rate limit across servers? | INCR a shared key per user per window. |
| Should Redis hold your only copy of records? | No because durable data belongs in a database. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Cache with full keys and a TTL.
- Lock refreshes to stop stampedes.
- Use SET NX with expiry for locks.
- Count with INCR per window.
- Keep durable data elsewhere.

### 9.2 What Comes Next

Durable data needs a real database. The next lesson **PostgreSQL for Persistent State** covers storing agent runs and memory safely.

