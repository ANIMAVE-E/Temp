# Redis + OpenShift

*OpenShift › Production Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-redis-openshift

Tara was a platform engineer at a cricket fantasy app in Hyderabad. Around 1.2 lakh people stayed logged in during an IPL evening, and every login session lived in one Redis pod on the company's OpenShift cluster. That same pod also cached player stats and held the rate limiter counters. It ran as a Deployment with a 512Mi memory limit and no volume, because, as the original developer put it, "Redis is just a cache".

At 8:47 PM, ten minutes after the toss, the cache filled with match data. Memory crossed 512Mi, the kernel killed the container, and OpenShift restarted it empty. Every session vanished at once. Over the next six minutes about 9,000 users a minute tried to log in again, the PostgreSQL behind the login service hit 95% CPU, and support tickets about "logged out mid match" crossed 3,000 by night. Tara spent the next week fixing it properly, and this lesson follows that fix.

![Map of this topic. A black header node, Redis plus OpenShift, points to six parts. Know your data: cache, sessions and queues. Memory and eviction: maxmemory and OOMKilled. A StatefulSet: AOF and RDB on a PVC. Locking it down: auth and NetworkPolicy. Sentinel failover: replicas that take over. Interview questions: what they really ask.](../images/openshift-redis-openshift/1796022810158-131381452.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Running Redis on OpenShift Means

> 💡 **In one line**
> 
> Running Redis on OpenShift means deploying an in memory key value store as pods, deciding how much of its data must survive a restart, capping its memory below the pod limit, and adding replicas and Sentinel when the data matters.

Redis keeps everything in RAM, which is why it answers in under a millisecond. It is also why a restart without persistence means an empty Redis. Whether that is fine or a disaster depends entirely on what you store in it.

A quick note on names. Redis changed its licence in 2024, and the Linux Foundation now hosts **Valkey**, a fork that keeps the BSD licence and speaks the same protocol. RHEL 10 ships Valkey in place of Redis, and cloud providers offer both. Everything in this lesson works the same way on Valkey.

---

## 2. Know Your Data First

Tara's first mistake was mixing three kinds of data in one pod. Each kind needs different settings.

| What you store | If Redis restarts empty | Persistence | Eviction policy |
|---|---|---|---|
| Cache of database results | Slower for a few minutes, then fine | None needed | allkeys-lru |
| Login sessions | Every user is logged out | AOF with appendfsync everysec | volatile-lru or noeviction |
| Rate limiter counters | Limits reset, small risk | Usually none | volatile-ttl |
| Job queues (lists or streams) | Queued jobs are lost | AOF, plus replicas | noeviction |

The fix started with a split: one Redis for cache that may lose data, and one Redis for sessions that must not. Two small instances with clear rules are easier to run than one instance trying to be everything.

---

## 3. Memory Limits and Eviction

The 8:47 PM crash had a simple cause. Redis had no `maxmemory` set, so it kept growing until it hit the container's memory limit and the kernel killed it. On an OpenShift 4.17 cluster, `oc describe pod` showed this; your pod names will differ.

```bash
oc describe pod redis-7d9f6c5b8-x2kqp -n fantasy | grep -A4 'Last State'
```

```plaintext
    Last State:     Terminated
      Reason:       OOMKilled
      Exit Code:    137
      Started:      Sat, 15 Nov 2026 20:12:04 +0530
      Finished:     Sat, 15 Nov 2026 20:47:31 +0530
```

Exit code 137 means the process received SIGKILL. The rule is to set `maxmemory` to roughly 75% of the container limit. Redis then evicts keys according to its policy instead of growing, and the remaining headroom covers replication buffers, client output buffers and the extra memory used while saving a snapshot.

| Policy | What it evicts | Use it for |
|---|---|---|
| noeviction | Nothing; writes fail with an OOM error | Queues and data you cannot lose |
| allkeys-lru | Least recently used key of any kind | Pure caches |
| volatile-lru | Least recently used key that has a TTL | Mixed data where only TTL keys may go |
| allkeys-lfu | Least frequently used key | Caches with a stable set of hot keys |
| volatile-ttl | Key with the shortest remaining TTL | Counters and short lived keys |

---

## 4. A StatefulSet with Persistence

For the session store Tara used a StatefulSet with the Red Hat Redis image, a config file in a ConfigMap and a password in a Secret. The image runs under the default `restricted-v2` SCC with whatever UID OpenShift assigns, so no extra permissions are needed.

```bash
oc create secret generic redis-auth -n fantasy \
  --from-literal=REDIS_PASSWORD="$(openssl rand -base64 24)"
```

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: redis-sessions-config
  namespace: fantasy
data:
  redis.conf: |
    dir /var/lib/redis/data
    maxmemory 768mb
    maxmemory-policy volatile-lru
    appendonly yes
    appendfsync everysec
    save 900 1
    save 300 100
---
apiVersion: v1
kind: Service
metadata:
  name: redis-sessions
  namespace: fantasy
spec:
  clusterIP: None
  selector:
    app: redis-sessions
  ports:
    - name: redis
      port: 6379
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: redis-sessions
  namespace: fantasy
spec:
  serviceName: redis-sessions
  replicas: 1
  selector:
    matchLabels:
      app: redis-sessions
  template:
    metadata:
      labels:
        app: redis-sessions
    spec:
      containers:
        - name: redis
          image: registry.redhat.io/rhel9/redis-7:latest
          command: ["redis-server"]
          args: ["/etc/redis-custom/redis.conf", "--requirepass", "$(REDIS_PASSWORD)"]
          env:
            - name: REDIS_PASSWORD
              valueFrom:
                secretKeyRef:
                  name: redis-auth
                  key: REDIS_PASSWORD
          ports:
            - containerPort: 6379
          readinessProbe:
            tcpSocket:
              port: 6379
            periodSeconds: 5
          resources:
            requests:
              cpu: 200m
              memory: 1Gi
            limits:
              memory: 1Gi
          volumeMounts:
            - name: config
              mountPath: /etc/redis-custom
            - name: data
              mountPath: /var/lib/redis/data
      volumes:
        - name: config
          configMap:
            name: redis-sessions-config
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes: ["ReadWriteOnce"]
        resources:
          requests:
            storage: 5Gi
```

*Config in a ConfigMap, the password from a Secret, data on a PVC.*

- **maxmemory 768mb:** is 75% of the 1Gi limit, so Redis evicts long before the kernel kills it. Requests equal limits, which gives the pod a guaranteed memory slice.
- **appendonly yes with everysec:** writes every change to the AOF file and syncs once a second. At worst one second of sessions is lost on a crash.
- **save lines:** also write RDB snapshots, which load quickly and make good backups to copy off the cluster.
- **$(REDIS_PASSWORD):** is expanded by Kubernetes from the container's env, so the password never sits in the ConfigMap.

After a deliberate `oc delete pod redis-sessions-0`, Tara checked that the data came back. The output below is from that test.

```bash
oc exec redis-sessions-0 -n fantasy -- sh -c \
  'redis-cli --no-auth-warning -a "$REDIS_PASSWORD" INFO persistence' | grep -E 'loading|aof_enabled|rdb_last_bgsave_status'
```

```plaintext
loading:0
aof_enabled:1
rdb_last_bgsave_status:ok
```

---

## 5. How a Write Survives a Restart

![Path of a single write. A white login-api pod sends SET for a session key to the white redis Service on port 6379, reachable only inside the cluster. The Service routes to the yellow redis-0 primary, where data lives in memory. From the primary, three arrows go out: to the AOF file, appended every second; to the RDB snapshot, a full copy on a schedule; and to replicas, which get an async copy of writes. The AOF file and the RDB snapshot both land on a black PVC, which survives pod restarts.](../images/openshift-redis-openshift/1796022810936-752141362.png)

*Memory gives speed. The AOF, snapshots and replicas give the data a way back after a restart.*

Replication in Redis is asynchronous. The primary acknowledges the write first and sends it to replicas a moment later. That is why persistence and replicas solve different problems: the AOF protects against a restart of the same pod, while replicas protect against losing the node or its volume.

---

## 6. Locking It Down

Redis was designed for trusted networks. On a shared cluster, three habits keep it safe.

- **Never create a Route:** for Redis. Routes are for HTTP and TLS traffic from outside the cluster. Apps reach Redis through the internal Service.
- **Always set a password:** with `requirepass` or, better, ACL users with only the commands they need.
- **Allow only the right pods:** with a NetworkPolicy, so a compromised pod in another namespace cannot even open port 6379.

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: redis-sessions-allow-login-api
  namespace: fantasy
spec:
  podSelector:
    matchLabels:
      app: redis-sessions
  policyTypes:
    - Ingress
  ingress:
    - from:
        - podSelector:
            matchLabels:
              app: login-api
      ports:
        - protocol: TCP
          port: 6379
```

*Only pods labelled app: login-api in the same namespace can connect to the session Redis.*

---

## 7. High Availability with Sentinel

A single pod with a PVC survives restarts, but if the node dies, sessions are unavailable until the pod is rescheduled with its volume. For data that matters, Redis offers two built in options.

|  | Redis Sentinel | Redis Cluster |
|---|---|---|
| Goal | Automatic failover for one primary | Spread data across many primaries |
| Shape | 1 primary, 1 or more replicas, 3 Sentinels | At least 3 primaries, each with replicas |
| Data split | No, every node holds everything | Yes, 16384 hash slots shared out |
| Client needs | Ask Sentinel for the primary address | Cluster aware client that follows redirects |
| Fits when | Data fits in one node's memory | Data or traffic outgrows one node |

Tara's sessions fit easily in 1 GB, so Sentinel was the right size. Three Sentinel processes watch the primary and vote.

![Sentinel failover in two rows. First row: three Sentinels ping the primary. When there is no reply for 5 seconds, one Sentinel suspects it is down. When a quorum of 2 agrees, the primary is marked down, shown in yellow. Second row: a replica is promoted and the others follow it, shown in yellow. Clients ask Sentinel and connect to the new primary, shown in black.](../images/openshift-redis-openshift/1796022811701-270892339.png)

*Sentinels vote before acting, so one flaky network link cannot trigger a failover on its own.*

```plaintext
sentinel resolve-hostnames yes
sentinel announce-hostnames yes
sentinel monitor sessions redis-sessions-0.redis-sessions.fantasy.svc.cluster.local 6379 2
sentinel down-after-milliseconds sessions 5000
sentinel failover-timeout sessions 60000
sentinel auth-pass sessions CHANGE_ME
```

*Core lines of sentinel.conf. The 2 at the end of the monitor line is the quorum. Hostnames matter because pod IPs change on OpenShift.*

Apps should not hard code the primary. A Sentinel aware client library asks Sentinel on port 26379 for the current address. You can ask the same question by hand.

```bash
redis-cli -h redis-sentinel -p 26379 SENTINEL get-master-addr-by-name sessions
```

```plaintext
1) "redis-sessions-1.redis-sessions.fantasy.svc.cluster.local"
2) "6379"
```

> **Note**
> 
> You do not have to wire Sentinel by hand. Operators on OperatorHub, such as the certified Redis Enterprise operator, and community operators can build primaries, replicas and Sentinels from one custom resource. Managed options like Amazon ElastiCache, Azure Managed Redis and Google Memorystore remove the work entirely.

---

## 8. Tara's Fix, Step by Step

1. **Split the data:** a cache Redis with `allkeys-lru` and no persistence, and a session Redis with AOF.
2. **Cap memory:** `maxmemory` at 75% of each pod's limit, with requests equal to limits.
3. **Move sessions to a StatefulSet** with a PVC, then add two replicas and three Sentinels across zones.
4. **Lock it down:** a password from a Secret, a NetworkPolicy, and no Route.
5. **Alert early:** warn when `used_memory` crosses 85% of `maxmemory` or `evicted_keys` rises on the session Redis.
6. **Drill it:** delete the primary pod during a staging load test and watch whether anyone gets logged out.

> 💡 **The real lesson**
> 
> Redis was never the problem. Treating sessions like cache was. Once each kind of data got the persistence, eviction policy and availability it actually needed, Redis became one of the most boring parts of the stack, which is exactly what you want from it.

Two weeks later, during a Sunday double header, the session primary's node was drained for a patch. Sentinel promoted a replica in about 7 seconds, the login API logged a short burst of reconnects, and not a single user was logged out. The cache Redis was evicting around 400 keys a minute, exactly as designed.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Redis can persist data with AOF and RDB; you choose per instance.
- Reality: set maxmemory below the pod limit and Redis evicts instead of being killed.
- Reality: replicas are async, so persistence still matters for the primary.

**❌ Cons**

- Myth: Redis is only a cache, so losing it never matters.
- Myth: a bigger memory limit alone stops OOMKilled restarts.
- Myth: replicas make AOF unnecessary.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| No maxmemory setting | Redis grows until the pod is OOMKilled and restarts empty | Set maxmemory near 75% of the limit |
| Cache and sessions in one instance | Cache eviction or a restart logs users out | Run separate instances with separate rules |
| Using a Deployment with no volume | Every restart wipes the data | Use a StatefulSet with a PVC when data matters |
| Exposing Redis with a Route | Anyone who finds it can try to read or wipe it | Keep it on an internal Service with a NetworkPolicy |
| Hard coding the primary's address | Apps keep writing to a dead or demoted node after failover | Use a Sentinel aware client |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| Why did Redis get OOMKilled? | No maxmemory, memory limit hit, exit code 137, fix with maxmemory and eviction policy |
| AOF or RDB? | AOF for minimal loss with everysec, RDB for fast restarts and backups, often both |
| Sentinel or Cluster? | Sentinel for failover of one dataset, Cluster to shard across 16384 hash slots |
| How do you secure Redis on OpenShift? | Password or ACLs, NetworkPolicy, internal Service only, no Route |
| Redis or Valkey? | Licence change in 2024, Valkey is the BSD licensed fork, same protocol |

#### A weak answer and a strong one

> Redis is a cache, so I would just run it as a pod. If it restarts, the app can rebuild the cache.

> First I ask what the data is. Cache gets allkeys-lru and no persistence. Sessions get AOF with everysec, a StatefulSet with a PVC, and two replicas with three Sentinels. In both cases maxmemory sits at about 75% of the pod limit so Redis evicts instead of getting OOMKilled. Access is limited by a NetworkPolicy, and there is never a Route.

The strong answer starts from the data, then ties memory, persistence, availability and security to it.

---

## 11. Try This Today

Reproduce Tara's crash and the fix in about 30 minutes on the free Developer Sandbox for Red Hat OpenShift.

- **Break it:** deploy Redis with a 64Mi limit and no maxmemory, then fill it with `redis-benchmark -a "$REDIS_PASSWORD" -t set -n 300000 -d 512 -r 1000000 -q` and watch `oc get pods -w` show the restart.
- **Fix it:** apply the ConfigMap and StatefulSet from section 4 with `maxmemory 48mb`, a 64Mi limit, a 1Gi volume and `maxmemory-policy allkeys-lru`.
- **Watch eviction:** run the same benchmark again, then `redis-cli INFO stats | grep evicted_keys`. The number climbs and the pod stays up.
- **Prove persistence:** set a key, delete the pod, and read the key back once `redis-sessions-0` is Running again.

---

## 12. Key Takeaways

- Decide what the data is before deploying: cache, sessions and queues need different persistence and eviction rules.
- Set maxmemory to about 75% of the pod's memory limit, or the kernel will kill Redis and it will restart empty.
- Use a StatefulSet with a PVC and AOF everysec for data that must survive restarts.
- Add replicas and three Sentinels, or use an operator or managed service, when a node failure must not cause downtime.
- Keep Redis internal: a password, a NetworkPolicy and never a Route.
- Next up is **Elasticsearch/OpenSearch**, which covers running a search and log analytics engine on OpenShift with the right storage, memory and shard planning.
