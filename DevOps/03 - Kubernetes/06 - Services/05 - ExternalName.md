# ExternalName

*Kubernetes › Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-externalname

Saanvi was a platform engineer at a digital lending company in Mumbai with about 2 lakh active borrowers. Fourteen microservices, owned by three different teams, all talked to one PostgreSQL database that ran as a StatefulSet inside their Kubernetes cluster. Every service found it through the same name, `db.data.svc.cluster.local`, which pointed at a ClusterIP Service in the `data` namespace.

The database had grown to 380 GB and backups were taking three hours, so leadership approved a move to Amazon RDS. The first migration plan was painful: change the database host in 14 ConfigMaps, raise 14 pull requests across three teams, and redeploy everything during a four hour maintenance window at 1 AM. One missed ConfigMap would mean a service writing loan data to the old database after the cutover. Nobody wanted to own that risk.

Saanvi noticed something. None of the 14 services cared where the database actually lived. They only cared about the name. If that one name could quietly start pointing at RDS, the code and ConfigMaps would not need to change at all. That is exactly what an ExternalName Service does.

![Map of this topic. A black header node reads ExternalName and points to six parts in a dashed box. What it is, a DNS alias and not a proxy. When to use it, and when to avoid it. How the CNAME works, CoreDNS answers the lookup. Sharp edges, TLS, ports and DNS caching. Your first manifest, an alias for Amazon RDS. Interview questions, what they really ask.](../images/kubernetes-externalname/1796028772031-399525523.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an ExternalName Service Is

> 💡 **In one line**
> 
> An ExternalName Service gives a name outside your cluster, such as a managed database endpoint, an in cluster DNS name, and works purely through a DNS CNAME record with no ClusterIP, no selector and no proxying.

Every other Service type you have met so far moves packets. ClusterIP gets a virtual IP and kube-proxy rules. NodePort and LoadBalancer add ports and cloud load balancers on top. **ExternalName** moves nothing. When a pod looks up the Service name, the cluster DNS server simply answers: "that name is really this other name". The pod then resolves the real name and connects straight to it.

Because of that, an ExternalName Service has no endpoints, no pod selector and no cluster IP. kube-proxy ignores it completely. It is a phone book entry, not a switchboard.

> ExternalName is a nickname. It tells you who to call, but it never carries the call.

---

## 2. How the DNS Trick Works

Here is what happens when one of Saanvi's services opens a connection to `db.data.svc.cluster.local` after the change.

![DNS flow in two rows. First row: the app pod connects to db.data. CoreDNS, in yellow, finds that db is an ExternalName Service. It returns a CNAME answer, in yellow, with the RDS endpoint name. Second row: the VPC DNS resolver turns the RDS name into the IP 10.20.31.45. Finally a direct TCP connection, in black, goes from the pod to RDS on port 5432.](../images/kubernetes-externalname/1796028772950-650325089.png)

*Kubernetes only answers the DNS question. The connection itself never touches kube-proxy.*

- **CoreDNS:** watches Services through the API server. For an ExternalName Service it serves a CNAME record instead of an A record.
- **Upstream resolver:** the pod's resolver follows the CNAME and asks the next DNS server, which on AWS is the VPC resolver, for the real IP.
- **Direct connection:** the pod opens a normal TCP connection to that IP. The Service plays no part after the lookup.

You can see it with `dig` from a debug pod. On Saanvi's EKS cluster the output looked like this; your names and IPs will differ.

```bash
kubectl run dnsutils -it --rm --restart=Never \
  --image=registry.k8s.io/e2e-test-images/jessie-dnsutils:1.3 \
  -- dig +noall +answer db.data.svc.cluster.local
```

```plaintext
db.data.svc.cluster.local. 5	IN	CNAME	prod-lending.c8xk2abc1def.ap-south-1.rds.amazonaws.com.
prod-lending.c8xk2abc1def.ap-south-1.rds.amazonaws.com. 5 IN A 10.20.31.45
pod "dnsutils" deleted
```

Two records come back: the CNAME that Kubernetes created, and the A record from AWS DNS for the RDS endpoint.

---

## 3. Your First ExternalName Service

```yaml
apiVersion: v1
kind: Service
metadata:
  name: db
  namespace: data
spec:
  type: ExternalName
  externalName: prod-lending.c8xk2abc1def.ap-south-1.rds.amazonaws.com
  ports:
    - name: postgres
      port: 5432
```

*No selector and no clusterIP. The ports list is only informational here; it does not open or remap anything.*

- **type: ExternalName:** tells Kubernetes this Service is a DNS alias.
- **externalName:** the real DNS name to return as a CNAME. It must be a host name, not a URL and not an IP address.
- **ports:** optional. Clients still connect on the real port of the external system.

```bash
kubectl apply -f db-externalname.yaml
kubectl get svc db -n data
kubectl get endpointslices -n data -l kubernetes.io/service-name=db
```

```plaintext
NAME   TYPE           CLUSTER-IP   EXTERNAL-IP                                              PORT(S)    AGE
db     ExternalName   <none>       prod-lending.c8xk2abc1def.ap-south-1.rds.amazonaws.com   5432/TCP   6s
No resources found in data namespace.
```

CLUSTER-IP is `<none>`, EXTERNAL-IP shows the alias target, and there are no EndpointSlices, because there are no pods behind it.

#### Aliasing a Service in another namespace

ExternalName also works for names inside the cluster. A team can keep a short local name while the real Service lives elsewhere.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: payments-db
  namespace: checkout
spec:
  type: ExternalName
  externalName: db.data.svc.cluster.local
```

*Pods in the checkout namespace can now use the short name payments-db.*

---

## 4. Where Teams Actually Use It

| Use case | Example externalName | Why it helps |
|---|---|---|
| Managed database alias | Amazon RDS, Azure Database for PostgreSQL, Cloud SQL host names | Apps use one stable in cluster name |
| Migrating into or out of the cluster | Switch from an in cluster Service to an RDS endpoint | Cutover is one Service change, not 14 deploys |
| Different targets per environment | staging-cache vs prod-cache host names | Same app config in every namespace |
| Cross namespace short names | db.data.svc.cluster.local | Teams keep local names while sharing one backend |

The common thread is that the target already has a proper DNS name and listens on the port your app expects.

---

## 5. ExternalName Compared With Other Options

ExternalName is not the only way to reach something outside a Service. Pick by what the outside system gives you.

![Decision diagram. A black node at the top says pods must reach something outside this Service. Three branches. First, it has a DNS name, the same port and no strict TLS name check, in yellow, leading to an ExternalName Service, a simple CNAME alias. Second, it has only an IP address or a port remap is needed, leading to a Service with no selector plus your own EndpointSlice. Third, strict TLS or a Host header where the name must match the certificate, leading to using the real hostname in the app config instead, in grey.](../images/kubernetes-externalname/1796028773693-105120879.png)

*ExternalName is the right tool only on the first branch.*

| Need | ExternalName | Service without selector | Real hostname in config |
|---|---|---|---|
| Target is an IP address | No | Yes, with a manual EndpointSlice | Yes |
| Change port, for example 443 to 8443 | No | Yes, through targetPort | No |
| Gets a ClusterIP and kube-proxy rules | No | Yes | No |
| TLS verify full or HTTP Host header | Often breaks | Often breaks | Works |
| One place to switch the target | Yes | Yes | No, every app changes |

```yaml
apiVersion: v1
kind: Service
metadata:
  name: legacy-crm
  namespace: sales
spec:
  ports:
    - name: https
      port: 443
      targetPort: 8443
      protocol: TCP
---
apiVersion: discovery.k8s.io/v1
kind: EndpointSlice
metadata:
  name: legacy-crm-1
  namespace: sales
  labels:
    kubernetes.io/service-name: legacy-crm
addressType: IPv4
ports:
  - name: https
    port: 8443
    protocol: TCP
endpoints:
  - addresses:
      - 10.40.2.15
```

*For an IP only target, use a normal Service without a selector and point an EndpointSlice at the IP yourself.*

---

## 6. The Sharp Edges: TLS, Host Headers, Ports and Caching

Because ExternalName only changes the DNS answer, the client still believes it is talking to `db.data.svc.cluster.local`. That causes real problems with some protocols.

- **TLS name checks:** a client that verifies the server certificate checks it against the name it connected to. The RDS certificate is for the RDS host name, not your Service name, so PostgreSQL `sslmode=verify-full` fails, while `sslmode=require` still encrypts without the name check.
- **HTTP Host header:** an HTTP client sends `Host: db.data.svc.cluster.local`. Shared web servers and CDNs route by Host, so you may get a 404 or a wrong certificate.
- **No port remap:** if the external system listens on 6380, your clients must use 6380. The ports list in the Service changes nothing.
- **DNS and connection caching:** CoreDNS caches answers for up to 30 seconds with the common default config, some runtimes cache DNS longer, and connection pools keep old connections open until they are recycled.

> 💡 **What Saanvi checked before the cutover**
> 
> All 14 services used sslmode=require, so the certificate name mismatch would not break them. Every service used a connection pool, so a Service change alone would leave live connections on the old database. The runbook therefore included a rolling restart of every Deployment right after the switch.

---

## 7. Saanvi's Migration, Done Properly

1. **Replicate first:** copy data to RDS with AWS Database Migration Service and keep it in sync with ongoing replication.
2. **Test the alias:** create `db-next` as an ExternalName Service in staging, point one service at it, and run the test suite.
3. **Freeze writes:** set the old database to read only at 1:00 AM and wait for replication lag to reach zero.
4. **Switch the name:** delete the old ClusterIP Service `db` and apply the ExternalName version in one command.
5. **Recycle connections:** run `kubectl rollout restart deployment -n <namespace>` for each team's namespace so pools reconnect.
6. **Verify:** check with dig, watch RDS connection count rise, and confirm new loans appear in RDS.

```bash
kubectl delete svc db -n data && kubectl apply -f db-externalname.yaml
kubectl rollout restart deployment -n lending
kubectl rollout status deployment/loan-api -n lending
```

```plaintext
service "db" deleted
service/db created
deployment.apps/loan-api restarted
deployment.apps/emi-scheduler restarted
deployment.apps/kyc-service restarted
Waiting for deployment "loan-api" rollout to finish: 2 of 4 updated replicas are available...
deployment "loan-api" successfully rolled out
```

Writes were paused for 6 minutes instead of a four hour window. No ConfigMap changed and no team had to ship code. A week later, when the old StatefulSet was retired, there was nothing to update at all.

---

## 8. Common Myths

**✅ Pros**

- Reality: it is only a DNS CNAME; traffic never passes through Kubernetes.
- Reality: externalName must be a DNS name; IP only targets need a selectorless Service.
- Reality: the ports list is informational and remaps nothing.
- Reality: NetworkPolicy sees the real destination IP, so egress rules must allow that IP range.

**❌ Cons**

- Myth: ExternalName proxies or load balances traffic to the outside system.
- Myth: you can put an IP address in externalName.
- Myth: you can map port 5432 to 6432 with an ExternalName Service.
- Myth: a NetworkPolicy can allow traffic to an ExternalName Service by name.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Putting a URL like https://api.example.com in externalName | DNS lookups fail | Use only the host name, api.example.com |
| Expecting a port remap | Clients connect to the wrong port | Use a selectorless Service with targetPort |
| Using it with strict TLS name checks | Certificate name mismatch errors | Connect with the real host name in config |
| Switching the alias without restarting pools | Apps keep writing to the old backend | Rolling restart or set a max connection lifetime |
| Using it for HTTPS SaaS APIs | Wrong Host header, 404s or TLS errors | Configure the SaaS host name directly |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is an ExternalName Service? | A CNAME alias served by cluster DNS, no ClusterIP, no selector, no proxying |
| How is it different from ClusterIP? | ClusterIP gets a virtual IP and kube-proxy rules; ExternalName only changes DNS |
| Why might HTTPS fail through it? | TLS name checks and the Host header still use the Service name |
| What if the target is an IP? | Selectorless Service plus a manual EndpointSlice |
| How would you use it in a migration? | Stable name, switch the CNAME, recycle connection pools, verify with dig |

#### A weak answer and a strong one

> ExternalName is used to connect to external services from Kubernetes.

> ExternalName makes CoreDNS return a CNAME, so a name like db.data.svc.cluster.local resolves to an RDS endpoint. There is no ClusterIP, no kube-proxy and no port remap, and TLS or Host header checks still see the Service name. I used it to move a database to RDS: we switched the CNAME, restarted Deployments to recycle pooled connections, and avoided changing 14 configs.

The strong answer explains the mechanism, names the limits honestly and finishes with a real migration story, which leads the interviewer toward questions the candidate can handle well.

---

## 11. Try This Today

This takes about 10 minutes on a free local cluster such as minikube or kind.

```bash
kubectl create service externalname web-alias --external-name example.com
kubectl get svc web-alias
kubectl run dnsutils -it --rm --restart=Never \
  --image=registry.k8s.io/e2e-test-images/jessie-dnsutils:1.3 \
  -- dig +noall +answer web-alias.default.svc.cluster.local
```

*kubectl can create an ExternalName Service directly without writing YAML.*

- **Step 1:** run the commands above and find the CNAME line in the dig output.
- **Step 2:** run `kubectl get endpointslices` and confirm there is nothing for web-alias.
- **Step 3:** run `curl -sI http://web-alias.default.svc.cluster.local` from a pod with curl and look at the response, then think about which Host header was sent.
- **Step 4:** patch the target with `kubectl patch svc web-alias -p '{"spec":{"externalName":"kubernetes.io"}}'` and run dig again.

---

## 12. Key Takeaways

- An ExternalName Service is a DNS CNAME alias served by cluster DNS, with no ClusterIP, selector or endpoints.
- Traffic goes straight from the pod to the real target; kube-proxy is not involved.
- externalName must be a host name, and the client must use the target's real port.
- TLS name checks, HTTP Host headers and connection caching are the usual sources of trouble.
- It shines in migrations: change one Service and many apps follow without config changes.
- Next up is **Headless Service**, which skips the ClusterIP in a different way and hands clients the IPs of every pod behind a Service.
