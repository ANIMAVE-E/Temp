# Load Balancing

*AI Engineer › AI Agent Development › Deploying AI Agents to Production* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/ai-agent-development/aad-load-balancing

Once an agent runs as several copies something must decide which copy gets each request. That is the job of a load balancer. It is also the single public door that handles HTTPS and spreads traffic across zones. Simple web pages take about the same time each so sending them turn by turn works well. Agent runs are different. One question takes three seconds and another runs tools for ninety. Turn by turn sending can pile long runs onto one copy while others sit idle. **Load balancing** for agents means choosing a policy that looks at how busy each copy is. It also means keeping session state outside the copies so any copy can serve any request.

![Users and apps reach a load balancer with HTTPS. It picks the copy with the fewest open runs. Ready copies run in two zones. State is kept in shared stores](../images/aad-load-balancing/overview.png)

*Spread work by how busy each copy is.*

This lesson covers balancing policies and why agents need busy aware ones. It also covers sticky sessions and streaming and draining. A Python example then compares three policies on a mix of short and long agent runs.

---

## 1. Understanding Load Balancing

These words describe how traffic is spread.

- **Load balancer:** The service that receives requests and passes each to a copy.
- **Round robin:** Sending requests to copies in turn.
- **Least outstanding requests:** Sending each request to the copy with the fewest open requests.
- **Sticky session:** Sending a user to the same copy every time.
- **Connection draining:** Letting open requests finish before a copy leaves.
- **Cross zone balancing:** Spreading traffic across copies in all zones.

> 💡 **Think of It Like This**
> 
> Think of a silk saree shop in Kollegal with three salesmen. Some customers only ask a price and leave. Others sit for an hour choosing a wedding saree.
> 
> A doorman who sends customers to salesmen in turn may send five quick buyers to a man busy with a wedding party. A wise doorman looks at who is free.
> 
> **The doorman is the load balancer. Sending in turn is round robin. Looking at who is free is least outstanding requests.**

---

## 2. A Real Story: Stuck Behind Long Runs

Kollegal is a town in Chamarajanagar district of Karnataka on the banks of the Kaveri. It is famous for its silk weaving.

### 2.1 The Setup

A silk weavers cooperative in Kollegal ran three copies of an agent. Weavers asked it for yarn prices which took a few seconds. Buyers asked it to plan custom designs which took over a minute of tool calls. Secretary Mahadevaiah wanted both served by one service. Developer Kavya Murthy used the default round robin policy of the load balancer.

### 2.2 What Went Wrong

When several design runs landed on one copy its slots filled up. Price questions sent to that copy waited behind them while the other copies were free. Later Kavya turned on sticky sessions to keep chat history in memory. One busy buyer then tied a copy to himself and deploys cut off his long chats.

Weavers sometimes waited over a minute for a simple yarn price.

![Round robin sent requests turn by turn. One copy got several long design runs. Quick questions waited behind them. Weavers waited a minute for prices](../images/aad-load-balancing/pileup.png)

*Equal turns are not equal work.*

### 2.3 Busy Aware Balancing

Kavya changed the setup.

> 💡 **Step by Step**
> 
> - The policy changed to least outstanding requests.
> - Chat history moved to a shared store so any copy could continue a chat.
> - Sticky sessions were turned off.
> - Idle timeouts were raised for streaming replies.
> - Copies drained open runs before leaving during deploys.
> - Long design runs moved to a job queue with an id returned at once.

---

## 3. Balancing Policies

The policy decides who gets the next request.

![Round robin gives equal turns. Weighted sends more to bigger copies. Least outstanding sends to the least busy copy](../images/aad-load-balancing/policies.png)

*Pick by how work varies.*

| Policy | Good When | Weak When |
|---|---|---|
| Round robin | Requests take similar time | Run lengths vary a lot |
| Random | Very many copies | Few copies and long runs |
| Weighted | Copies differ in size | Weights go stale |
| Power of two choices | Many copies and many balancers | Needs balancer support |
| Least outstanding | Run lengths vary as with agents | Needs balancer support |

Power of two choices picks two copies at random and sends the request to the less busy one. It gives almost the same result as checking every copy and works well when several balancers share the same copies. Envoy uses it for its least request policy. Most managed balancers offer a busy aware option. The AWS Application Load Balancer has a least outstanding requests algorithm on each target group and NGINX has `least_conn`. Round robin is usually the default so you must switch it on yourself.

> **Golden Rule**
> 
> Use a policy that counts open requests for agent traffic. Run times vary too much for turn by turn sending.

---

## 4. Sessions and State

Where state lives decides how free the balancer is.

- **Keep state shared:** Chat history and job state go in a database or cache.
- **Avoid sticky sessions:** They tie users to copies and break on deploys.
- **Pass a session id:** Any copy loads the session from the shared store.
- **Cache with care:** A local cache is fine if a miss only costs time.

---

## 5. Streaming and Draining

Agents often stream and run long so a few settings matter.

- **Idle timeout:** Must be longer than the longest quiet gap in a stream.
- **Draining time:** Long enough for open runs to finish on deploy.
- **Protocol support:** The balancer must pass server sent events through without buffering them and must allow the WebSocket upgrade if the agent uses WebSockets.
- **Health checks:** Only ready copies should receive traffic.

Here is a small NGINX setup that follows these rules for the Kollegal agent. TLS lines are left out to keep it short. In production the same server block would also listen on 443 with a certificate.

```nginx
upstream silk_agent {
    least_conn;
    server agent-1:8000;
    server agent-2:8000;
    server agent-3:8000;
}

server {
    listen 80;

    location /chat/stream {
        proxy_pass http://silk_agent;
        proxy_http_version 1.1;
        proxy_buffering off;
        proxy_read_timeout 300s;
    }

    location / {
        proxy_pass http://silk_agent;
    }
}
```

- **least_conn:** Sends each request to the copy with the fewest active connections. This is NGINX's busy aware policy.
- **proxy_buffering off:** Passes each streamed token to the user at once instead of holding the reply.
- **proxy_read_timeout 300s:** Allows five quiet minutes between chunks. The default of sixty seconds would cut a long tool call.

---

## 6. Compare Policies in Python

This example sends four hundred requests to three copies that can each run two requests at once. Most runs take three to six seconds and some take sixty to ninety. Round robin and random and least outstanding are compared on how long short requests wait before they start.

### 6.1 The Full Code

The code needs Python 3.10 or newer and uses only the standard library. Arrival times come from a fixed seed.

```python
import random

SERVERS = 3
SLOTS = 2
REQUESTS = 400


def workload(seed=11):
    rng = random.Random(seed)
    t = 0.0
    jobs = []
    for _ in range(REQUESTS):
        t += rng.expovariate(1 / 4.5)
        work = rng.choice([3, 4, 5, 6]) if rng.random() < 0.85 else rng.choice([60, 75, 90])
        jobs.append((t, work))
    return jobs


class Server:
    def __init__(self):
        self.slot_free = [0.0] * SLOTS
        self.ends = []

    def outstanding(self, now):
        self.ends = [e for e in self.ends if e > now]
        return len(self.ends)

    def take(self, now, work):
        start = max(now, min(self.slot_free))
        i = self.slot_free.index(min(self.slot_free))
        end = start + work
        self.slot_free[i] = end
        self.ends.append(end)
        return end - now


def run(policy):
    servers = [Server() for _ in range(SERVERS)]
    rng = random.Random(3)
    times = []
    for n, (now, work) in enumerate(workload()):
        if policy == "round robin":
            s = servers[n % SERVERS]
        elif policy == "random":
            s = rng.choice(servers)
        else:
            s = min(servers, key=lambda x: x.outstanding(now))
        took = s.take(now, work)
        if work < 10:
            times.append(took - work)
    times.sort()
    stuck = sum(1 for w in times if w > 30)
    return times[int(0.95 * (len(times) - 1))], times[-1], stuck


def main():
    print(f"{REQUESTS} requests  {SERVERS} copies with {SLOTS} runs each  most runs 3 to 6 s  some 60 to 90 s")
    print("Waiting time of short requests before they start")
    print(f"{'policy':<20}{'p95 wait s':>11}{'worst wait s':>14}{'waited over 30 s':>18}")
    for policy in ("round robin", "random", "least outstanding"):
        p95, worst, stuck = run(policy)
        print(f"{policy:<20}{p95:>11.1f}{worst:>14.1f}{stuck:>18}")


main()
```

### 6.2 What You Will See

Save the file as load_balancing.py and run `python load_balancing.py`.

```text
400 requests  3 copies with 2 runs each  most runs 3 to 6 s  some 60 to 90 s
Waiting time of short requests before they start
policy               p95 wait s  worst wait s  waited over 30 s
round robin                34.4          66.6                30
random                     50.7         135.2                60
least outstanding           2.4          56.5                 5
```

### 6.3 How the Code Works

1. **workload.** Makes arrivals with mostly short runs and some long ones.
2. **Server.take.** Starts a run in the first free slot and returns the time it took.
3. **Server.outstanding.** Counts runs that have not finished yet.
4. **run.** Sends each request by the chosen policy and records waits of short requests.
5. **main.** Prints the 95th percentile wait and the worst wait for each policy.

Look at the waits. With round robin thirty short requests waited more than thirty seconds and random was worse. With least outstanding the 95th percentile wait fell to about two seconds. Only a few short requests waited long when every copy was busy at once.

### 6.4 Try These Changes Yourself

1. Give each copy four slots and compare again.
2. Make every run take five seconds and see if policy still matters.
3. Send long runs to a separate pool and measure short waits.

---

## 7. Common Mistakes

These mistakes make some users wait while copies sit idle.

### 7.1 Mistakes Teams Make

- Round robin for runs of very different lengths.
- Chat history kept in one copy's memory.
- Sticky sessions to work around local state.
- Idle timeouts that cut streams.
- No draining on deploy.
- All copies in one zone.

> **Golden Rule**
> 
> Keep chat and job state in shared stores. Then any copy can serve any request and the balancer is free to choose.

---

## 8. Interview Questions

These questions check whether you understand load balancing for agents.

### 8.1 Questions With Short Answers

| Question | Short Answer |
|---|---|
| Why is round robin weak for agents? | Run lengths vary so long runs pile up. |
| What does least outstanding do? | Sends to the copy with the fewest open requests. |
| Why avoid sticky sessions? | They tie users to copies and break on deploys. |
| Where should chat history live? | In a shared database or cache. |
| What setting matters for streaming? | The idle timeout. |
| What is connection draining? | Letting open requests finish before a copy leaves. |

---

## 9. Quick Revision

Here is the lesson in a few lines.

### 9.1 Points to Remember

- Balance on how busy copies are.
- Keep state in shared stores.
- Avoid sticky sessions.
- Raise idle timeouts for streams.
- Drain on deploy and spread across zones.

### 9.2 What Comes Next

When all copies are busy you need more of them. The next lesson **Autoscaling** covers adding and removing copies automatically.

