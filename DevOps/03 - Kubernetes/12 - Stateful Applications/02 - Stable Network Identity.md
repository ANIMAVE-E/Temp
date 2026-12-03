# Stable Network Identity

*Kubernetes › Stateful Applications*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-stable-network-identity

Aarav ran the event platform at a logistics company in Gurugram. Every parcel scan, from the warehouse in Manesar to the delivery van in Noida, became a message on a three broker Kafka cluster running in a StatefulSet on EKS. On a normal weekday that meant about 40,000 tracking events a minute.

The cluster used Kafka's KRaft mode, and someone had filled the controller quorum list with Pod IPs because "DNS felt slow". It worked for four months. Then a routine node group upgrade replaced two worker nodes. `kafka-1` and `kafka-2` came back with new IPs, the brokers kept calling addresses that no longer existed, and the quorum could not elect a leader. For 25 minutes no tracking updates went out, the customer support queue grew to 1,800 tickets, and Aarav was editing IPs by hand at 11 PM.

The fix was not a bigger cluster. It was using the one thing a StatefulSet promises never changes: the name.

![Map of this topic. At the top is a black header node, Stable Network Identity, pointing to six parts. Names that last, kafka-0 stays kafka-0. Restarts, the IP changes but the name stays. Headless Service, clusterIP None. Identity at work, Aarav's Kafka outage. DNS records, A and SRV records per Pod. And interview questions, what they really ask.](../images/kubernetes-stable-network-identity/1796029141975-35120434.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Stable Network Identity Means

> 💡 **In one line**
> 
> Stable network identity is the StatefulSet guarantee that each Pod keeps the same hostname and the same DNS name, such as kafka-1.kafka-headless.logistics.svc.cluster.local, across restarts and rescheduling, even though its IP address changes.

Pod IPs in Kubernetes are temporary. A Pod that is deleted and recreated, even with the same name, gets a new IP from the network plugin. Normal apps do not care, because they sit behind a Service with a virtual IP. Clustered systems care a lot. A Kafka controller, a MongoDB member or a ZooKeeper node must reach *one specific* peer, not any healthy replica.

A StatefulSet solves this with three pieces working together: the ordinal Pod name, a headless Service, and the cluster DNS server, CoreDNS.

---

## 2. How the Name Turns Into an IP

![Lookup flow from top to bottom. A client Pod looks up kafka-1 by its DNS name. The question goes to CoreDNS, the kube-dns Service, highlighted in yellow. CoreDNS reads the EndpointSlice, which says kafka-1 is at 10.20.42.17. It returns a DNS answer, an A record with 10.20.42.17. The client connects to kafka-1 straight at the Pod IP, shown in black as the outcome.](../images/kubernetes-stable-network-identity/1796029143248-845459604.png)

*A headless Service has no virtual IP, so DNS hands out Pod IPs directly.*

When the StatefulSet creates `kafka-1`, it sets two fields in the Pod spec: `hostname: kafka-1` and `subdomain: kafka-headless`, taken from `serviceName`. The EndpointSlice controller then records the Pod's IP together with that hostname. CoreDNS watches EndpointSlices and serves an A record for `<hostname>.<service>.<namespace>.svc.cluster.local`.

The same `hostname` and `subdomain` fields work on a plain Pod too, as long as a headless Service with the subdomain's name selects it. StatefulSets simply fill them in for you.

---

## 3. The DNS Names You Get

| Name | Example | What it returns |
|---|---|---|
| Pod FQDN | kafka-1.kafka-headless.logistics.svc.cluster.local | A record with that one Pod's IP |
| Short form in the same namespace | kafka-1.kafka-headless | Same, through the search domains in /etc/resolv.conf |
| Headless Service name | kafka-headless.logistics.svc.cluster.local | A records for all ready Pods, one each |
| SRV record | _kafka._tcp.kafka-headless.logistics.svc.cluster.local | Port and Pod FQDN for each Pod |
| Normal ClusterIP Service | kafka.logistics.svc.cluster.local | One virtual IP that load balances |

> **Note**
> 
> The cluster domain cluster.local is the default. Some clusters use a different one, so check the search line in a Pod's /etc/resolv.conf before hard coding it.

---

## 4. The Manifests

This is Aarav's corrected setup. The headless Service owns the DNS names, and the StatefulSet points at it through `serviceName`.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: kafka-headless
  namespace: logistics
spec:
  clusterIP: None
  publishNotReadyAddresses: true
  selector:
    app: kafka
  ports:
    - name: kafka
      port: 9092
    - name: controller
      port: 9093
---
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: kafka
  namespace: logistics
spec:
  serviceName: kafka-headless
  replicas: 3
  selector:
    matchLabels:
      app: kafka
  template:
    metadata:
      labels:
        app: kafka
    spec:
      securityContext:
        fsGroup: 1000
      containers:
        - name: kafka
          image: apache/kafka:4.0.0
          command: ["/bin/bash", "/scripts/start.sh"]
          env:
            - name: CLUSTER_ID
              value: "5L6g3nShT-eMCtK--X86sw"
          ports:
            - name: kafka
              containerPort: 9092
            - name: controller
              containerPort: 9093
          volumeMounts:
            - name: scripts
              mountPath: /scripts
            - name: data
              mountPath: /var/lib/kafka/data
      volumes:
        - name: scripts
          configMap:
            name: kafka-start
  volumeClaimTemplates:
    - metadata:
        name: data
      spec:
        accessModes: ["ReadWriteOnce"]
        resources:
          requests:
            storage: 50Gi
```

*publishNotReadyAddresses lets brokers find each other while they are still starting, before any of them is Ready.*

`publishNotReadyAddresses: true` needs a word. By default a Pod's DNS record appears only after it passes its readiness probe. A Kafka controller cannot become ready until it reaches the other controllers, and they cannot become ready until they reach it. Publishing addresses early breaks that circle. Keep a separate normal Service, without this flag, for clients that should only reach ready brokers.

The start script builds the broker config from the Pod's own hostname. The ordinal at the end of the name becomes the `node.id`, and every peer is listed by DNS name instead of IP.

```bash
#!/usr/bin/env bash
set -euo pipefail
ORDINAL="${HOSTNAME##*-}"
DOMAIN="kafka-headless.logistics.svc.cluster.local"
VOTERS=""
for i in 0 1 2; do
  VOTERS="${VOTERS:+$VOTERS,}${i}@kafka-${i}.${DOMAIN}:9093"
done
cat > /tmp/server.properties <<EOT
node.id=${ORDINAL}
process.roles=broker,controller
controller.quorum.voters=${VOTERS}
listeners=PLAINTEXT://:9092,CONTROLLER://:9093
advertised.listeners=PLAINTEXT://${HOSTNAME}.${DOMAIN}:9092
controller.listener.names=CONTROLLER
listener.security.protocol.map=PLAINTEXT:PLAINTEXT,CONTROLLER:PLAINTEXT
log.dirs=/var/lib/kafka/data
EOT
/opt/kafka/bin/kafka-storage.sh format --ignore-formatted -t "${CLUSTER_ID}" -c /tmp/server.properties
exec /opt/kafka/bin/kafka-server-start.sh /tmp/server.properties
```

*Saved as start.sh in a ConfigMap with kubectl create configmap kafka-start -n logistics --from-file=start.sh. Simplified for learning; production teams often use an operator such as Strimzi.*

---

## 5. Seeing the Identity From Inside

```bash
kubectl exec -n logistics kafka-1 -- hostname
kubectl exec -n logistics kafka-1 -- hostname -f
kubectl exec -n logistics kafka-1 -- grep kafka-1 /etc/hosts
```

*The kubelet writes the Pod's FQDN into its /etc/hosts file.*

On Aarav's EKS cluster the output looked like this; your IPs will differ.

```plaintext
kafka-1
kafka-1.kafka-headless.logistics.svc.cluster.local
10.20.42.17	kafka-1.kafka-headless.logistics.svc.cluster.local	kafka-1
```

Now look it up from another Pod, the way a peer would:

```bash
kubectl run dns-test -n logistics --rm -it --restart=Never --image=busybox:1.36 -- nslookup kafka-1.kafka-headless.logistics.svc.cluster.local
```

```plaintext
Server:		10.100.0.10
Address:	10.100.0.10:53

Name:	kafka-1.kafka-headless.logistics.svc.cluster.local
Address: 10.20.42.17
```

And the SRV records, which list every member with its port. The `jessie-dnsutils` image from the Kubernetes DNS debugging guide has `dig`:

```bash
kubectl run dnsutils -n logistics --rm -it --restart=Never --image=registry.k8s.io/e2e-test-images/jessie-dnsutils:1.3 -- dig +short SRV _kafka._tcp.kafka-headless.logistics.svc.cluster.local
```

```plaintext
0 33 9092 kafka-0.kafka-headless.logistics.svc.cluster.local.
0 33 9092 kafka-1.kafka-headless.logistics.svc.cluster.local.
0 33 9092 kafka-2.kafka-headless.logistics.svc.cluster.local.
```

---

## 6. Headless vs Normal Service

|  | Normal ClusterIP Service | Headless Service |
|---|---|---|
| clusterIP | A virtual IP such as 172.20.88.14 | None |
| DNS answer for the Service | One A record, the virtual IP | One A record per ready Pod |
| Per Pod DNS names | No | Yes, when Pods set hostname and subdomain |
| Load balancing | kube-proxy spreads connections | The client picks an IP itself |
| Typical client | Stateless apps calling an API | Peers in a cluster, smart clients |

Most stateful systems use both. The headless Service is for members to talk to each other by name. A normal Service gives applications a single stable entry point, such as `kafka.logistics.svc.cluster.local:9092` as a bootstrap address.

Remember that these names live only inside the cluster DNS. A laptop in the office or a service in another VPC cannot resolve `kafka-1.kafka-headless.logistics.svc.cluster.local`. Systems that need outside clients to reach one specific member usually give each member its own LoadBalancer or NodePort Service and advertise that address instead.

---

## 7. What Changes and What Stays on Restart

![Two rows showing a restart. Top row: a node is drained and kafka-1 is deleted. It is recreated as kafka-1 on another node, highlighted in yellow. It gets a new Pod IP, from 10.20.42.17 to 10.20.58.4. Bottom row: the EndpointSlice is updated with the same hostname and the new IP. The same DNS name now returns the new IP, highlighted in yellow. Peers reconnect with no config change, shown in black as the final outcome.](../images/kubernetes-stable-network-identity/1796029154558-178103087.png)

*The name is the contract. The IP is just today's address.*

| Stays the same | Changes |
|---|---|
| Pod name and hostname, kafka-1 | Pod IP address |
| DNS name kafka-1.kafka-headless... | The node it runs on, unless pinned |
| Its PVC, data-kafka-1 | Container ID and Pod UID |
| Ordinal used for node.id | Start time and restart count |

One catch is caching. The CoreDNS `kubernetes` plugin answers with a 5 second TTL by default, so the cluster side updates quickly. Clients can still hold an old answer longer. The JVM, for example, caches successful lookups for 30 seconds by default when no security manager is set, controlled by `networkaddress.cache.ttl`. Some older libraries resolve once at startup and never again. If a peer keeps calling a dead IP after a restart, look at client side caching first.

There is also a short gap while the Pod is being recreated. Between the old Pod going away and the new one being added to the EndpointSlice, a lookup can return no answer at all. Without `publishNotReadyAddresses`, the gap lasts until the new Pod passes its readiness probe. Clustered software is built to retry through this, but your own scripts and health checks should retry too instead of failing on the first NXDOMAIN.

---

## 8. Aarav's Outage, Replayed

1. **Create the headless Service:** `clusterIP: None`, `publishNotReadyAddresses: true`, named ports for kafka and controller.
2. **Point the StatefulSet at it:** `serviceName: kafka-headless`.
3. **Build config from the hostname:** `node.id` from the ordinal, voters and advertised listeners as DNS names.
4. **Verify from a peer:** `nslookup` and `dig SRV` from a throwaway Pod.
5. **Test the restart:** `kubectl delete pod kafka-1` and watch the quorum recover without any edits.

Two months later the platform team replaced every worker node for a new AMI. Each broker came back on a new node with a new IP. The controllers found each other by name within seconds, producers saw a few retries, and the tracking backlog never went above 3,000 messages. Aarav slept through it.

> 💡 **What changed**
> 
> Kafka was not tuned and no hardware was added. Aarav stopped writing down where a Pod happened to live today and started using the name Kubernetes promises it will always answer to.

---

## 9. Myths and Mistakes Beginners Make

**✅ Pros**

- Reality: StatefulSet Pods keep their name and DNS entry; the IP still changes.
- Reality: per Pod DNS needs a headless Service whose name matches serviceName.
- Reality: CoreDNS uses a short TTL; slow updates usually come from client caches.
- Reality: by default only ready Pods get DNS records, unless publishNotReadyAddresses is set.

**❌ Cons**

- Myth: StatefulSet Pods keep a fixed IP address.
- Myth: any Service gives each Pod its own DNS name.
- Myth: DNS is too slow for cluster peers, so IPs are safer.
- Myth: a Pod is resolvable by name the moment it is created.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Pod IPs in cluster config | Peers are lost after any restart | Use Pod FQDNs from the headless Service |
| serviceName does not match the Service | No per Pod DNS records appear | Use the exact headless Service name |
| Giving the headless Service a ClusterIP | Lookups return one virtual IP | Set clusterIP: None |
| Clients bootstrapping from the headless Service | Clients see not ready Pods too | Add a normal Service for clients |
| Hard coding cluster.local | Breaks on clusters with another domain | Use the short name or read resolv.conf |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What does stable network identity mean? | Same hostname and DNS name across restarts, IP may change |
| Why a headless Service? | No virtual IP, so DNS returns Pod IPs and per Pod records |
| Format of a StatefulSet Pod DNS name? | pod.service.namespace.svc.cluster.local |
| What is publishNotReadyAddresses for? | Peer discovery during bootstrap before readiness |
| A peer still calls an old IP. Why? | Client side DNS caching, config built from IPs |

#### A weak answer and a strong one

> StatefulSet Pods have a fixed IP, so other Pods can always reach them.

> StatefulSet Pods keep their name, like kafka-1, and the controller sets hostname and subdomain so a headless Service gives each one a DNS name, kafka-1.kafka-headless.logistics.svc.cluster.local. The IP changes on every recreate, so peers must use the name. We moved our KRaft voter list from IPs to these names and node upgrades stopped breaking the quorum.

The weak answer contains a real error: the IP is not fixed. The strong answer gets the mechanism and the DNS format right and finishes with a real fix.

---

## 11. Try This Today

Use a free kind cluster on your laptop. You do not need Kafka to see the identity work.

- **Create:** `kind create cluster --name dns`, then create a headless Service named `web` and a StatefulSet `web` with 3 replicas of `nginx:1.27` and `serviceName: web`.
- **Look up:** run the busybox `nslookup web-1.web.default.svc.cluster.local` command and note the IP.
- **Restart:** `kubectl delete pod web-1`, wait for it to return, look it up again and compare the IP.
- **Compare:** look up `web.default.svc.cluster.local` and count the addresses. Clean up with `kind delete cluster --name dns`.

---

## 12. Key Takeaways

- StatefulSet Pods keep their hostname and DNS name across restarts; their IP changes.
- A headless Service with clusterIP None, named in serviceName, creates per Pod DNS records.
- The format is pod.service.namespace.svc.cluster.local, and SRV records list every member.
- publishNotReadyAddresses helps peers find each other during bootstrap.
- Build cluster config from names and ordinals, never from Pod IPs.
- Next up is **Persistent Storage**, which explains how PersistentVolumes, claims and StorageClasses give each StatefulSet Pod a disk that survives restarts.
