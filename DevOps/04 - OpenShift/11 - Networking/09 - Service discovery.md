# Service discovery

*OpenShift › Networking*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-service-discovery

Rohan was a backend engineer at a food delivery startup in Hyderabad. About 40,000 orders a day went through an OpenShift cluster: an order service in the `orders` project and a payment service in the `payments` project. Months earlier, someone had copied the payment Service's ClusterIP, `172.30.88.201`, into the order service ConfigMap because "the IP is faster than DNS".

One Friday at 8:15 PM, peak dinner time, the payments team reinstalled their Helm release to fix a broken chart. Helm deleted the Service and created it again. The new Service got a new ClusterIP, `172.30.112.45`. Every checkout call from the order service now went to an address that no longer existed and hung until timeout. For 18 minutes about 2,300 customers could not pay, and the company lost roughly ₹9 lakh of orders before Rohan found the hardcoded IP.

The fix took one line. The real lesson was bigger: in OpenShift, you never find another service by its address. You find it by its name, and the platform tells you where it lives right now. That is service discovery.

![Map of this topic. A black header node reads Service discovery and points to six parts. Why IPs fail: addresses keep changing. Discovery by DNS: service.namespace.svc. Environment variables: the older, fragile way. Headless Services: find each pod by name. Outside services: ExternalName as a CNAME. Interview questions: what they really ask.](../images/openshift-service-discovery/1796025639631-959729318.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Service Discovery Means

> 💡 **In one line**
> 
> Service discovery is how one workload finds the current network location of another workload by a stable name, so callers keep working while pods, IPs and even Services are replaced underneath them.

In a cluster, almost every address is temporary. Pods get a new IP from the cluster network, by default `10.128.0.0/14`, every time they restart. A Service ClusterIP from `172.30.0.0/16` lasts as long as the Service object, which is longer, but not forever, as Rohan found out.

OpenShift gives you two built in ways to discover a Service, plus a third through the API:

- **DNS:** the cluster DNS answers a name like `payment.payments.svc.cluster.local` with the current address. This is the method you should use almost always.
- **Environment variables:** the kubelet injects variables such as `INVENTORY_SERVICE_HOST` into a pod when it starts. Older and limited.
- **The API:** controllers and service meshes watch EndpointSlices directly to get every pod address in real time.

---

## 2. Discovery by DNS

Every Service gets a DNS name built from its name and namespace. The DNS Operator runs CoreDNS as the `dns-default` DaemonSet in the `openshift-dns` namespace, and every pod is configured to use it.

| Name you use | When it works | Example |
|---|---|---|
| service | Caller is in the same namespace | inventory |
| service.namespace | Any namespace, thanks to the search list | payment.payments |
| service.namespace.svc | Any namespace, a little clearer | payment.payments.svc |
| service.namespace.svc.cluster.local | Always, the fully qualified name | payment.payments.svc.cluster.local |

Short names work because of the search list in each pod's `/etc/resolv.conf`. You will look at that file properly in the next topic, but here is how it looks from inside an order service pod.

```bash
oc rsh -n orders deploy/order-service cat /etc/resolv.conf
```

*`oc rsh` runs a command inside a running pod of the Deployment.*

```plaintext
search orders.svc.cluster.local svc.cluster.local cluster.local ap-south-1.compute.internal
nameserver 172.30.0.10
options ndots:5
```

The nameserver `172.30.0.10` is the ClusterIP of the cluster DNS Service. When the app asks for `payment.payments`, the resolver tries the search domains in order until `payment.payments.svc.cluster.local` answers.

![Path of one lookup in three rows. Top row: the order-service pod asks for payment.payments, and the search list adds svc.cluster.local. Middle row, both in yellow: cluster DNS, the CoreDNS dns-default pods, returns the answer, the ClusterIP 172.30.112.45. Bottom row: OVN-Kubernetes picks a ready pod, and the payment pod at 10.129.2.17 port 8080, in black, receives the request.](../images/openshift-service-discovery/1796025640350-867696175.png)

*DNS turns the name into the Service IP. OVN-Kubernetes turns the Service IP into a pod.*

#### Checking a name yourself

```bash
oc run dnscheck -n orders --rm -i --restart=Never \
  --image=nicolaka/netshoot:v0.13 -- dig +short payment.payments.svc.cluster.local
```

*A throwaway pod with `dig` installed. `--rm` deletes it when the command finishes.*

On a cluster where the payment Service exists, the output is the current ClusterIP, and `oc run` then prints a short line saying the pod was deleted; your IP will differ.

```plaintext
172.30.112.45
```

---

## 3. Using the Name in Real Config

Here is the change that fixed Rohan's incident. The order service reads the payment URL from a ConfigMap, and that URL now holds a name instead of an IP.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: order-service-config
  namespace: orders
data:
  PAYMENT_URL: http://payment.payments.svc:8080
  INVENTORY_URL: http://inventory:8080
```

*Cross namespace calls use `service.namespace.svc`. Same namespace calls can use the short name.*

Now a Helm reinstall can delete and recreate the payment Service as often as it likes. The name stays the same, DNS hands out the new ClusterIP within seconds, and the order service never notices.

> **Note**
> 
> Being able to discover a Service does not mean you are allowed to reach it. If the payments project has a NetworkPolicy that only allows the orders namespace, a pod in another project will resolve the name fine and then time out on the connection.

---

## 4. The Older Way: Environment Variables

When a pod starts, the kubelet adds environment variables for every Service that already exists *in the same namespace*. The Service name is upper cased and dashes become underscores.

```bash
oc rsh -n orders deploy/order-service env | grep '^INVENTORY_' | sort
```

```plaintext
INVENTORY_PORT=tcp://172.30.41.9:8080
INVENTORY_PORT_8080_TCP=tcp://172.30.41.9:8080
INVENTORY_PORT_8080_TCP_ADDR=172.30.41.9
INVENTORY_PORT_8080_TCP_PORT=8080
INVENTORY_PORT_8080_TCP_PROTO=tcp
INVENTORY_SERVICE_HOST=172.30.41.9
INVENTORY_SERVICE_PORT=8080
INVENTORY_SERVICE_PORT_HTTP=8080
```

These look handy, but they have three sharp edges:

- **Start order matters:** a Service created after the pod started never shows up in its variables until the pod restarts.
- **Same namespace only:** there were no `PAYMENT_` variables at all, because payment lives in a different project.
- **Clutter:** a project with 150 Services adds over a thousand variables to every pod, and some apps fail to start when names clash.

Many teams switch them off and rely only on DNS:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: order-service
  namespace: orders
spec:
  replicas: 3
  selector:
    matchLabels:
      app: order-service
  template:
    metadata:
      labels:
        app: order-service
    spec:
      enableServiceLinks: false
      containers:
        - name: app
          image: quay.io/example/order-service:2.4.1
          envFrom:
            - configMapRef:
                name: order-service-config
          ports:
            - containerPort: 8080
```

*`enableServiceLinks: false` stops the per Service variables. The `KUBERNETES_SERVICE_HOST` variables for the API server are still added.*

---

## 5. Headless Services: Finding Each Pod

A normal Service hides its pods behind one virtual IP. Sometimes the client needs each pod individually. A Kafka client must talk to the exact broker that leads a partition. A PostgreSQL replica must find the primary. For that you create a **headless** Service by setting `clusterIP: None`.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: kafka-headless
  namespace: events
spec:
  clusterIP: None
  selector:
    app: kafka
  ports:
    - name: kafka
      port: 9092
      targetPort: 9092
```

*No ClusterIP is assigned. DNS answers with the pod IPs directly.*

```bash
oc run dnscheck -n events --rm -i --restart=Never \
  --image=nicolaka/netshoot:v0.13 -- dig +short kafka-headless.events.svc.cluster.local
```

```plaintext
10.128.4.22
10.129.2.31
10.131.0.14
```

When the pods belong to a StatefulSet whose `serviceName` is `kafka-headless`, each pod also gets its own stable name such as `kafka-0.kafka-headless.events.svc.cluster.local`. Kafka brokers advertise those names, so clients reconnect to the right broker even after it restarts with a new IP.

Headless Services with named ports also publish SRV records, which return the port along with the host:

```bash
dig +short SRV _kafka._tcp.kafka-headless.events.svc.cluster.local
```

*Run this from the same netshoot pod. The format is `_portname._protocol.service.namespace.svc.cluster.local`.*

```plaintext
0 33 9092 kafka-0.kafka-headless.events.svc.cluster.local.
0 33 9092 kafka-1.kafka-headless.events.svc.cluster.local.
0 33 9092 kafka-2.kafka-headless.events.svc.cluster.local.
```

---

## 6. Discovering Things Outside the Cluster

Rohan's order service also called an external UPI gateway and a managed PostgreSQL database. Hardcoding those hostnames in every app makes a migration painful. An `ExternalName` Service gives them a cluster name too.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: orders-db
  namespace: orders
spec:
  type: ExternalName
  externalName: orders-prod.cluster-c8x2k1.ap-south-1.rds.amazonaws.com
```

*Apps connect to `orders-db:5432`. DNS returns a CNAME to the real hostname.*

When the database moves, you change one Service instead of five apps. Two cautions apply: ExternalName works at the DNS level only, so there is no port mapping and no load balancing, and HTTPS clients will still check the certificate against the hostname they used, so it suits databases better than TLS web APIs.

![Decision diagram. A black node asks: what does the client need? Three yellow options. One stable address for any healthy pod leads to a ClusterIP Service, where DNS gives one virtual IP. Each pod by name, for databases and Kafka brokers, leads to a headless Service, where DNS gives every pod IP. Something outside, like a partner or managed database, leads to an ExternalName Service, where DNS gives a CNAME.](../images/openshift-service-discovery/1796025641121-720991560.png)

*Three needs, three kinds of Service, one DNS system answering all of them.*

---

## 7. Rohan's Fix, Step by Step

1. **Find every hardcoded address:** `oc get configmaps -A -o yaml | grep -E '172\.30\.[0-9]+\.[0-9]+'` found the payment IP and two more.
2. **Replace with names:** `payment.payments.svc:8080` and similar names in each ConfigMap.
3. **Roll the apps:** `oc rollout restart deploy/order-service -n orders` so pods read the new values.
4. **Prove it:** delete and recreate the payment Service in staging and watch checkouts keep working.
5. **Turn off service links:** set `enableServiceLinks: false` so nobody relies on start order again.
6. **Add a review rule:** pull requests that contain a `172.30.` address get flagged in CI.

A month later the payments team moved their whole release to a new Helm chart during the day. The Service was deleted and recreated twice. Checkout errors on the dashboard stayed at zero.

> 💡 **Why names win**
> 
> An IP answers the question "where was it". A DNS name answers "where is it now". In a cluster that replaces pods and Services all the time, only the second question is safe to build on.

---

## 8. Common Myths

**✅ Pros**

- Reality: cluster DNS lookups are answered locally in a millisecond or two, and most clients cache them.
- Reality: a ClusterIP lives only as long as the Service object, and reinstalls recreate it.
- Reality: DNS discovery works across namespaces; environment variables do not.
- Reality: resolving a name says nothing about whether NetworkPolicy allows the connection.

**❌ Cons**

- Myth: DNS is slow, so hardcode IPs for speed.
- Myth: a ClusterIP never changes once assigned.
- Myth: environment variables are enough for discovery.
- Myth: if the name resolves, the service is reachable.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Hardcoding a ClusterIP | Breaks when the Service is recreated | Use service.namespace.svc names |
| Short name across namespaces | payment resolves only inside payments | Add the namespace: payment.payments |
| Relying on SERVICE_HOST variables | Missing if the Service came later | Use DNS and set enableServiceLinks: false |
| Using a normal Service for Kafka | Clients hit random brokers | Use a headless Service with a StatefulSet |
| ExternalName for an HTTPS API | Certificate name mismatch errors | Call the real hostname or use an egress proxy |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How do pods find each other? | Service DNS names through cluster DNS, plus the older env variables |
| What is the full DNS name of a Service? | service.namespace.svc.cluster.local and how search domains shorten it |
| What is a headless Service? | clusterIP: None, DNS returns pod IPs, stable names with StatefulSets |
| Why avoid env var discovery? | Start order, same namespace only, clutter |
| How do you point apps at an outside DB? | ExternalName Service as a CNAME, with its limits |

#### A weak answer and a strong one

> Pods find each other using Services, and Services have IPs that other pods can use.

> Every Service gets a DNS name like payment.payments.svc.cluster.local, served by CoreDNS in openshift-dns, and pods resolve it through the search list in resolv.conf. Environment variables also exist but only for Services in the same namespace that existed before the pod started, so I disable them. For stateful apps I use a headless Service so DNS returns each pod. I once fixed an outage caused by a hardcoded ClusterIP that changed after a Helm reinstall.

The strong answer names the DNS format, the component that serves it, the limits of the alternative and a real failure that shows why it matters.

---

## 11. Try This Today

Use the free Developer Sandbox for Red Hat OpenShift or OpenShift Local. It takes about 20 minutes.

- **Create two Services:** `oc create deployment web --image=registry.k8s.io/e2e-test-images/agnhost:2.53 -- /agnhost netexec --http-port=8080`, then `oc expose deployment web --port=8080`.
- **Look it up:** run the `netshoot` pod with `dig +short web` and note the ClusterIP.
- **Break the IP:** `oc delete svc web`, expose it again and run `dig` once more. The IP changes; the name does not.
- **Check the variables:** start a new pod and compare its `env | grep WEB_` with a pod that started before the Service existed.
- **Go headless:** create a second Service with `clusterIP: None` for the same pods, scale to three replicas and see three IPs come back.

---

## 12. Key Takeaways

- Pods and Services get new addresses when they are recreated, so callers must use names.
- Every Service has a DNS name: service.namespace.svc.cluster.local, served by the cluster DNS in openshift-dns.
- Environment variables only cover Services in the same namespace that existed before the pod started.
- Headless Services return pod IPs and give StatefulSet pods stable names; ExternalName gives outside systems a cluster name.
- Discovery is not permission: NetworkPolicy still decides who can connect.
- Next up is **DNS**, which goes inside the cluster DNS itself: the DNS Operator, resolv.conf, ndots and how to debug lookups that fail.
