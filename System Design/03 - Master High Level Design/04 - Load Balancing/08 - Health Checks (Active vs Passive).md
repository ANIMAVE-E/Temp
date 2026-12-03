# Health Checks (Active vs Passive)

*Master High Level Design › Load Balancing*

Source: https://algorithmxlr8.io/hld/health-checks

A clothing marketplace in Surat runs a big sale every Diwali. Six app servers sit behind a load balancer. Two hours into the sale one server fills its disk with logs and starts answering every request with an error in 5 milliseconds.

The load balancer keeps sending traffic to it. Its health check only tests whether port 8080 accepts a connection and the port is still open. Worse still the load balancer sends new requests to the server with the fewest open connections. The broken server finishes requests fastest so it gets even more traffic.

For twenty minutes about one in four shoppers sees an error page until an engineer removes the server by hand. Better health checks would have caught it in seconds.

![A load balancer uses active probes and passive checks of real replies to decide whether to keep a server in rotation](../images/health-checks/overview.png)

*Two ways a load balancer judges server health*

This topic explains **active** and **passive** health checks. It covers how to tune them and what a good health endpoint should check.

---

## 1. What Is a Health Check?

A health check is how a load balancer decides whether a server should receive traffic. Healthy servers stay in rotation. Unhealthy servers are taken out until they recover.

Without health checks a load balancer keeps sending a share of users to a dead or broken server. With good health checks a single bad server becomes almost invisible to users.

> 💡 **Think of a School Attendance Check**
> 
> A class teacher calls out names every morning. A student who does not answer three days in a row is marked absent and gets no new homework until they come back to school.
> 
> The teacher also notices during lessons. A student who gets every answer wrong today may be unwell even though they said present in the morning.
> 
> **The roll call is an active check. Watching performance during the lesson is a passive check. Good teachers use both.**

---

## 2. Active Health Checks

In an active check the load balancer sends its own test request to every server at a fixed interval. The server's answer decides its state.

### 2.1 Kinds of Probes

| Probe | What It Tests | Misses |
|---|---|---|
| TCP connect | The port accepts a connection | Apps that are up but broken |
| HTTP GET /health | The app answers with 200 OK | Problems the endpoint does not check |
| gRPC health service | The service reports SERVING | Same as HTTP |
| Custom script | Anything you code | Can be slow or flaky |

A TCP check is what failed in Surat. The process was alive and the port was open but every real request failed. An HTTP check against a real endpoint is the minimum for web services.

### 2.2 The Settings That Matter

- **Interval:** how often a probe is sent such as every 10 seconds.
- **Timeout:** how long to wait for an answer such as 2 seconds.
- **Unhealthy threshold:** how many failures in a row mark a server down such as 3.
- **Healthy threshold:** how many successes in a row bring it back such as 2.

Thresholds stop one dropped probe from removing a good server. They also stop a flapping server from bouncing in and out of rotation.

### 2.3 Tuning the Numbers

The settings decide how fast a broken server is removed and how often a healthy one is removed by mistake. A simple formula ties them together.

**Worst case detection time ≈ interval × unhealthy threshold + timeout**

| Interval | Unhealthy Threshold | Timeout | Worst Case Detection |
|---|---|---|---|
| 30 s | 3 | 5 s | About 95 s |
| 10 s | 3 | 2 s | About 32 s |
| 5 s | 2 | 2 s | About 12 s |
| 2 s | 2 | 1 s | About 5 s |

Faster settings catch problems sooner but send more probe traffic and are more likely to remove a server during a short hiccup. Most teams pick something in the middle and rely on passive checks for the fastest reaction.

---

## 3. Passive Health Checks

A passive check sends no extra traffic. The load balancer watches the real requests it is already forwarding. If a server returns too many errors or timeouts it is ejected for a short time.

Envoy calls this **outlier detection**. By default it ejects a server after 5 server errors in a row and keeps it out for 30 seconds at first. The time grows if the server keeps failing. NGINX has a simpler form through its max_fails and fail_timeout settings.

### 3.1 Active and Passive Compared

| Factor | Active | Passive |
|---|---|---|
| Extra traffic | Yes from probes | None |
| Speed of detection | Interval × threshold | Within a few failed requests |
| Works with no traffic | Yes | No |
| Sees real user errors | Only what /health covers | Yes |
| Brings servers back | Yes when probes pass | Needs a timer or an active probe |

Each one covers the gaps of the other. Passive checks react fast to real errors. Active checks find dead servers even when traffic is low and confirm when a server has recovered. Most production setups use both.

---

## 4. A Worked Example

Let us replay the Surat incident with better settings. Total traffic is 3,600 requests per second across 6 servers so each server gets about 600 per second. The active check probes /health every 10 seconds with a 2 second timeout and an unhealthy threshold of 3.

> 💡 **Dry Run**
> 
> - **The disk fills right after a passing probe.** The next probes go out 10 and 20 and 30 seconds later and each one fails.
> - **Active only:** the third failure marks the server down about 30 seconds after the problem began. At 600 requests per second about 18,000 requests fail in that window.
> - **Passive added:** 5 errors in a row arrive within about 10 milliseconds at that traffic rate. The server is ejected almost at once and only a handful of requests fail.
> - **Disk cleared:** passive ejection ends after 30 seconds. The active probe also passes twice in a row so the server returns to rotation.

![With only active checks the server is removed after about 30 seconds while a passive check removes it in under 1 second](../images/health-checks/detection.png)

*How quickly each kind of check removes a failing server*

| Setup | Time to Remove the Server | Failed Requests |
|---|---|---|
| TCP check only | Never until a human acts | Hundreds of thousands |
| HTTP active check | About 30 seconds | About 18,000 |
| HTTP active and passive | Under 1 second | A handful |

---

## 5. What a Health Endpoint Should Check

Writing /health looks trivial. Choosing what it checks is the hard part.

### 5.1 Shallow and Deep Checks

A **shallow check** answers 200 if the process can serve requests. A **deep check** also tests the database and cache and other dependencies.

Deep checks sound safer but carry a big risk. If the shared database slows down every server fails its deep check at the same moment. The load balancer removes all of them and a partial slowdown becomes a full outage.

- **Check what the server itself owns:** its disk space and thread pools and ability to answer.
- **Report dependencies separately:** expose them on a detailed status page for dashboards instead of failing the health check.
- **Keep it fast and cheap:** health endpoints are called constantly so they must not run heavy queries.

### 5.2 When Everything Looks Unhealthy

Good load balancers protect against removing every server. The AWS Application Load Balancer sends traffic to all targets if all of them fail their checks. Envoy has a panic threshold that ignores health status when too few hosts look healthy. Serving some requests beats serving none.

### 5.3 Liveness and Readiness

Kubernetes splits health into separate probes because they lead to different actions.

| Probe | Question | Action When It Fails |
|---|---|---|
| Liveness | Is the process stuck? | Restart the container |
| Readiness | Can it take traffic right now? | Stop sending traffic but do not restart |
| Startup | Has a slow app finished starting? | Hold other probes until it has |

![After the startup probe passes the readiness probe controls traffic and the liveness probe controls restarts](../images/health-checks/probes.png)

*How the three Kubernetes probes work together*

A server that is warming its cache should fail readiness but pass liveness. Restarting it would only make the warm up start again.

### 5.4 Designing the Endpoint

A few conventions make health endpoints safe and useful.

- **Separate paths:** use /health/live for liveness and /health/ready for readiness so each probe asks the right question.
- **Clear status codes:** return 200 when healthy and 503 when not. Load balancers read the code and ignore the body.
- **A small body:** include the app version and the check results for humans but never secrets or internal addresses.
- **No login needed:** load balancers cannot log in so keep the endpoint open but limit it to the internal network if possible.
- **Cheap answers:** cache the result of slow internal checks for a few seconds so probes never pile up work.

---

## 6. Health Checks at Every Layer

Health is checked in many places in a real system. Each layer protects a different part.

| Layer | Who Checks | What It Protects |
|---|---|---|
| DNS | A DNS service such as Route 53 | Sends users away from a whole failed region |
| Load balancer | The load balancer | Removes failed servers from a pool |
| Service mesh | Envoy sidecars | Ejects bad instances between services |
| Container platform | Kubernetes probes | Restarts stuck containers and holds back unready ones |
| Outside the system | Synthetic monitoring from other cities | Catches problems users would see |

The layers work together. A server failure is handled by the load balancer in seconds. A whole region failing is handled by DNS in minutes. A check from outside tells the team when users are affected even if every internal check looks green.

---

## 7. Health Checks During Deploys and Scaling

Health checks matter most when servers come and go on purpose. A careless deploy can cause errors even when every server is healthy.

1. **Stop being ready first:** when a server is about to shut down it starts failing its readiness check.
2. **Wait for the load balancer to notice:** after a few check intervals the load balancer stops sending new requests.
3. **Drain the work in flight:** the server finishes the requests it already has.
4. **Then stop the process:** only now does the old version exit.
5. **Start new servers carefully:** a new server joins the pool only after its readiness check passes.

Skipping the first two steps is a classic cause of 502 errors during every release. Kubernetes supports this flow with a pre stop hook that waits a few seconds before the container receives its stop signal. The **Graceful Shutdown** topic covers the details.

Autoscaling groups use health checks too. A server that fails them is terminated and replaced. New servers get a grace period so that slow startup is not mistaken for failure. A grace period that is too short creates a loop where servers are replaced before they ever finish starting.

---

## 8. Common Mistakes

Health checks fail in quiet ways that only show up during incidents.

- **Checking only the port:** a running process with a broken app passes and keeps receiving traffic.
- **Deep checks on shared dependencies:** one slow database removes every server at once.
- **A threshold of 1:** a single dropped probe removes a healthy server and causes flapping.
- **Heavy health endpoints:** probes from many load balancers add real load on the database.
- **Using liveness for dependency checks:** Kubernetes restarts healthy pods in a loop when the database is slow.

---

## 9. Questions Interviewers Ask

Health checks are a quick way to show that you think about failure in a design. These answers cover the usual questions.

- **How does a load balancer know a server is down?** Active probes to a health endpoint at a fixed interval plus passive checks of real responses.
- **Why not check the database in the health endpoint?** If the shared database slows down every server fails together and all of them get pulled out at once.
- **How fast is a dead server detected?** Roughly interval × threshold. With 10 seconds and 3 failures it is about 30 seconds and passive checks make it much faster.
- **What is the difference between liveness and readiness?** Liveness failure restarts the container. Readiness failure only stops traffic until it passes again.
- **What if all servers fail their checks?** Good load balancers fail open and keep sending traffic because serving some requests beats serving none.

> **Golden Rule**
> 
> A health check should answer one question honestly. Can this server handle a request right now? Anything shared by all servers belongs on a dashboard and not in the health check.

---

## 10. Quick Revision

Use this page to revise the whole topic in two minutes.

| Point | Remember This |
|---|---|
| Purpose | Keep traffic away from servers that cannot serve it |
| Active check | Probe /health at an interval with a timeout and thresholds |
| Passive check | Watch real responses and eject after errors in a row |
| Detection time | About interval × threshold plus timeout |
| Best practice | Use active and passive together |
| Shallow check | Only what the server itself owns |
| Deep check risk | One shared dependency can remove every server |
| Fail open | Keep serving when every check fails |
| Kubernetes | Startup and readiness and liveness probes |
| Endpoint | Separate live and ready paths and return 200 or 503 |
