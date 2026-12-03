# Route problems

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-route-problems

Saanvi is a DevOps engineer at an edtech company in Pune that runs live coding classes every evening. The class platform runs on OpenShift 4.18. On a Thursday the team moved the `live-classes` app from an old namespace, `edu-old`, into a new one, `edu-prod`, with better quotas and policies. At 6:30 PM the new deployment was up, a new Route for `live.example.in` was created, and the old deployment was scaled to zero.

At 7 PM about 12,000 students opened the class link and saw a plain grey page: *Application is not available*. Saanvi checked the new pods, which were healthy. The new Service had three ready endpoints. In desperation the router pods were restarted, which dropped every other app on the cluster for a minute too. The class started 38 minutes late.

The cause was a single word in the Route status: `HostAlreadyClaimed`. The old Route in `edu-old` still owned the hostname, so the router kept sending students to a namespace with zero pods. This lesson shows how to find that, and every other common Route failure, in a few minutes.

![Map of this topic. A black header node reads Route problems and points to six parts. How a request arrives, DNS, router and endpoints. TLS termination, edge, passthrough and reencrypt. Reading the status code, 503, 502 and 504. Timeouts and logs, annotations and access logs. Admission and hosts, HostAlreadyClaimed. Interview questions, what they really ask.](../images/openshift-route-problems/1796029174681-788550295.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Route Problem Is

> 💡 **In one line**
> 
> A Route problem is any failure between a client outside the cluster and the pods behind a Route: DNS for the hostname, the load balancer, the HAProxy router admitting and matching the Route, TLS termination, or the router reaching ready endpoints in time.

The router tells you a lot through the status code alone. Learn this table and you will skip half the guessing.

| What the client sees | Usually means | Look at |
|---|---|---|
| 503 Application is not available | No admitted route for this host, or no ready endpoints | oc describe route, endpoints |
| 502 Bad Gateway | Backend closed the connection or spoke the wrong protocol | Pod logs, TLS termination type |
| 504 Gateway Time-out | Backend took longer than the route timeout, 30 seconds by default | Timeout annotation, app latency |
| Certificate warning in the browser | Router served the default wildcard certificate | Route TLS certificate |
| Name not resolved, or connection timed out | Hostname DNS or load balancer, before the router | dig the hostname |

---

## 2. How a Request Reaches Your Pod

The **Ingress Operator** runs the default router as the `router-default` deployment in the `openshift-ingress` namespace. Each router pod runs HAProxy and watches every Route in the cluster.

![Request path in three rows of two. First row: the browser opens live.example.in, then DNS returns a CNAME to the cluster apps domain. Second row: a load balancer on ports 80 and 443, then the router pod, highlighted in yellow, where HAProxy matches the host and handles TLS. Third row: the endpoints, ready pod IPs, also yellow, then the pod in black, the app on its port.](../images/openshift-route-problems/1796029175627-200367028.png)

*The router sends traffic straight to pod IPs from the endpoints. It does not go through the Service ClusterIP.*

- **DNS:** `*.apps.<cluster domain>` points at the router load balancer. A custom name like `live.example.in` needs its own CNAME or A record to the same place.
- **Admission:** before a router serves a Route it must *admit* it. A Route that loses a host conflict, or has invalid TLS data, is rejected and never reaches HAProxy.
- **Host match:** HAProxy picks the backend by the `Host` header, or by SNI for passthrough routes.
- **Endpoints:** the router reads the Service endpoints and balances across ready pod IPs itself. No ready endpoints means a 503.

---

## 3. First Checks: Operator, Routers, Route Status

The outputs below are from Saanvi's cluster during the incident; names and ages will differ on yours.

```bash
oc get clusteroperator ingress
oc get pods -n openshift-ingress
```

```plaintext
NAME      VERSION   AVAILABLE   PROGRESSING   DEGRADED   SINCE   MESSAGE
ingress   4.18.12   True        False         False      12d
NAME                              READY   STATUS    RESTARTS   AGE
router-default-5d8b7c9f6d-6j2xk   1/1     Running   0          12d
router-default-5d8b7c9f6d-q9wzt   1/1     Running   0          12d
```

Healthy routers and one broken app means the problem is that app's Route, not the platform. So look for every Route that claims the hostname, in every namespace:

```bash
oc get routes -A | grep -E 'NAMESPACE|live'
```

```plaintext
NAMESPACE   NAME           HOST/PORT            PATH   SERVICES       PORT   TERMINATION     WILDCARD
edu-old     live-classes   live.example.in             live-classes   http   edge/Redirect   None
edu-prod    live-classes   HostAlreadyClaimed          live-classes   http   edge/Redirect   None
```

Two Routes, one host. The new one shows `HostAlreadyClaimed` where the hostname should be.

#### A small triage script

```bash
#!/usr/bin/env bash
set -euo pipefail

host="${1:?usage: route-triage.sh <hostname>}"

echo "== Ingress operator and routers =="
oc get clusteroperator ingress
oc get pods -n openshift-ingress

echo "== Routes claiming ${host} =="
oc get routes -A -o jsonpath='{range .items[?(@.spec.host=="'"${host}"'")]}{.metadata.namespace}{"\t"}{.metadata.name}{"\t"}{.status.ingress[0].conditions[0].type}={.status.ingress[0].conditions[0].status}{"\t"}{.status.ingress[0].conditions[0].reason}{"\n"}{end}'

echo "== What the outside world gets =="
curl -s -o /dev/null -w '%{http_code}\n' "https://${host}/" || true

```

*Run it as `./route-triage.sh live.example.in`. It checks the routers, lists every Route that asks for the host with its admission status, and prints the status code the outside world gets.*

---

## 4. Admission Problems and HostAlreadyClaimed

```bash
oc describe route live-classes -n edu-prod | head -8
```

```plaintext
Name:			live-classes
Namespace:		edu-prod
Created:		31 minutes ago
Requested Host:		live.example.in
			  rejected by router default: HostAlreadyClaimed (31 minutes ago)
			    route live-classes already exposes live.example.in and is older
Path:			<none>
TLS Termination:	edge
```

When two Routes ask for the same host, the **oldest one wins**. By default the IngressController uses `namespaceOwnership: Strict`, so Routes in different namespaces cannot share a host at all, even on different paths. The old Route was still admitted, and its Service had no endpoints because the deployment was scaled to zero. Every student got a 503.

```bash
oc delete route live-classes -n edu-old
oc get route live-classes -n edu-prod
```

```plaintext
route.route.openshift.io "live-classes" deleted
NAME           HOST/PORT         PATH   SERVICES       PORT   TERMINATION     WILDCARD
live-classes   live.example.in          live-classes   http   edge/Redirect   None
```

Within a few seconds the router admits the new Route and traffic flows. Other admission failures show up the same way in `oc describe route`: `ExtendedValidationFailed` for a bad certificate or key. A Route that no router shard selects is quieter: it simply has no ingress status at all.

---

## 5. 503 From Endpoints and Ports

If the Route is admitted and you still get 503, the router has no ready endpoint to send to. Check the Service behind it exactly as in the previous lesson, then check the Route's port.

```bash
oc get route live-classes -n edu-prod -o jsonpath='{.spec.to.name}{"\t"}{.spec.port.targetPort}{"\n"}'
oc get endpointslices -n edu-prod -l kubernetes.io/service-name=live-classes
```

```plaintext
live-classes	http
NAME                 ADDRESSTYPE   PORTS   ENDPOINTS                 AGE
live-classes-p8x4d   IPv4          8080    10.128.6.21,10.131.2.14   42m
```

`spec.port.targetPort` on a Route is matched against the endpoint ports, not the Service's front port. A Service with `port: 80` and `targetPort: 8080` breaks if the Route says `targetPort: 80`. Using the Service port **name**, like `http`, avoids this. Here is a complete Route that does it right.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: live-classes
  namespace: edu-prod
  annotations:
    haproxy.router.openshift.io/timeout: 60s
spec:
  host: live.example.in
  to:
    kind: Service
    name: live-classes
    weight: 100
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
  wildcardPolicy: None

```

*An edge Route with an HTTP to HTTPS redirect, a named target port and a 60 second timeout. Apply it with `oc apply -f route.yaml`.*

---

## 6. TLS Termination Problems

| Termination | Where TLS ends | Typical failure |
|---|---|---|
| edge | At the router; plain HTTP to the pod | Pod only serves HTTPS, so the router gets a broken reply |
| passthrough | At the pod; the router only reads SNI | Pod serves plain HTTP, or its certificate is for another name |
| reencrypt | At the router, then new TLS to the pod | Router does not trust the pod certificate |
| none (plain HTTP) | No TLS | Users on HTTPS get the default certificate warning |

A custom domain on an edge Route without its own certificate gets the router's default wildcard certificate, which browsers reject. Check what is really served:

```bash
curl -kvI https://live.example.in 2>&1 | grep -E 'subject:|issuer:|expire date:'
```

```plaintext
*  subject: CN=*.apps.ocp-prod.example.in
*  expire date: Nov  2 10:14:51 2027 GMT
*  issuer: CN=ingress-operator@1730542487
```

The fix is to give the Route its own certificate, for example with `oc create route edge live-classes --service=live-classes --hostname=live.example.in --port=http --cert=tls.crt --key=tls.key --ca-cert=ca.crt`. For reencrypt, pods that use a **service serving certificate** from the service CA are trusted by the router automatically; anything else needs `destinationCACertificate` on the Route.

---

## 7. 504 Timeouts and Router Access Logs

The router waits 30 seconds for a backend by default. A report export that takes 75 seconds will always end in a 504, however healthy the pods are. Raise the timeout only for the Route that needs it:

```bash
oc annotate route reports -n edu-prod haproxy.router.openshift.io/timeout=120s --overwrite
```

Router access logs are off by default. Turn them on with a sidecar container, read them during the incident, and turn them off again if your log volume is a concern.

```bash
oc patch ingresscontroller default -n openshift-ingress-operator --type=merge \
  -p '{"spec":{"logging":{"access":{"destination":{"type":"Container"}}}}}'
oc logs -n openshift-ingress deploy/router-default -c logs | grep live.example.in | tail -1
```

```plaintext
2026-11-27T13:32:11.204Z router-default-5d8b7c9f6d-6j2xk haproxy[412]: 49.36.112.8:51422 [27/Nov/2026:13:32:11.204] fe_sni~ be_edge_http:edu-old:live-classes/<NOSRV> 0/-1/-1/-1/0 503 3125 - - SC-- 1/1/0/0/0 0/0 "GET / HTTP/1.1"
```

Read the backend name: `be_edge_http:edu-old:live-classes`. Traffic is going to the *old* namespace, and `<NOSRV>` means there was no server to send it to. That single line would have ended Saanvi's incident in a minute. The exact prefix of the line can differ between versions.

> **Note**
> 
> Never restart router pods to fix one Route. They serve every app on the cluster, and a restart cannot change which Route was admitted.

---

## 8. Saanvi's Incident, Replayed Properly

Here is the same Thursday once Saanvi knows the path. The fix takes about five minutes.

1. **Read the status:** 503 with *Application is not available* means no admitted Route for the host or no ready endpoints.
2. **Check the platform:** the ingress operator and router pods are healthy, so nothing is restarted.
3. **Find every claim:** `oc get routes -A` shows the new Route as `HostAlreadyClaimed`.
4. **Confirm:** the old Route in `edu-old` is admitted and its Service has no endpoints.
5. **Fix:** delete the old Route; the new one is admitted in seconds and students join.
6. **Prevent:** add "delete or move the old Route" to the migration runbook and keep Routes in Git per namespace.

> 💡 **What changed**
> 
> Saanvi stopped looking only at the new app. A Route problem is about which Route the router chose, and the router always tells you: in the Route status, in the HOST/PORT column, and in the backend name in its access log.

![Decision tree for Route errors. A black node says the route returns an error, note the exact status. It points to a yellow question: which status? If 503, check admission or endpoints: host already claimed or no ready pods. If 502, the backend broke the reply: protocol, TLS or a crash. If 504, the backend was too slow: raise the timeout or fix the app.](../images/openshift-route-problems/1796029176461-420323320.png)

*The status code alone tells you where to start.*

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: the oldest Route for a host wins; a new one is rejected.
- Reality: router restarts hit every app and change nothing about admission.
- Reality: Route targetPort is matched against endpoint ports, so use the port name.
- Reality: a custom domain needs its own certificate on the Route.

**❌ Cons**

- Myth: the newest Route for a hostname always takes over.
- Myth: restarting router pods clears a stuck Route.
- Myth: Route targetPort should be the Service front port.
- Myth: edge termination makes any hostname trusted automatically.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Leaving old Routes during a namespace move | Old Route keeps the host and serves 503 | Delete or move the old Route as part of the cutover |
| Raising the timeout on every Route | Slow requests pile up and hide real problems | Raise it only where the app truly needs it |
| Edge Route to a pod serving HTTPS | Router speaks HTTP to a TLS port and fails | Use reencrypt or passthrough |
| Testing only from inside the cluster | Misses DNS and load balancer issues | Test the public hostname with curl too |
| Using --insecure flags to hide certificate errors | Real certificate problems reach users | Check subject and issuer with curl -v |

---

## 10. Interview Questions on This Topic

A common question is: "Users get Application is not available on a Route. Walk me through it."

| Question | What a strong answer includes |
|---|---|
| How does traffic reach a pod via a Route? | Wildcard or custom DNS, load balancer, HAProxy router, admission, endpoints |
| What does a 503 from the router mean? | No admitted Route for the host or no ready endpoints |
| What is HostAlreadyClaimed? | Another, older Route owns the host; Strict namespace ownership by default |
| Edge, passthrough, reencrypt? | Where TLS ends, and what each needs from the pod |
| How do you fix a 504? | Timeout annotation for that Route, or fix the slow backend |

#### A weak answer and a strong one

> I would restart the router pods and check if the pods are running.

> I check that the ingress operator and router pods are healthy, then run oc get routes -A for the host. A HostAlreadyClaimed status means an older Route owns it. If the Route is admitted, I check the Service endpoints and that the Route targetPort matches the endpoint port name. 502 points me to the TLS termination or a crashing backend, and 504 to the timeout annotation. Router access logs show the exact backend chosen. We had an old Route steal a host during a namespace move and fixed it by deleting that Route.

The strong answer uses the status code to choose the next step and never restarts the shared router.

---

## 11. Try This Today

Reproduce three Route failures in about 30 minutes on the free Developer Sandbox for Red Hat OpenShift or on OpenShift Local.

- **Deploy and expose:** `oc new-app --name=hello --image=registry.access.redhat.com/ubi9/httpd-24`, then `oc create route edge hello --service=hello --port=8080-tcp` and open the host it prints.
- **Get a 503:** `oc scale deploy/hello --replicas=0`, load the page, then scale back to 1.
- **Claim a host twice:** `oc create route edge hello2 --service=hello --port=8080-tcp --hostname=<the first host>`, then read the HOST/PORT column and `oc describe route hello2`.
- **Check TLS:** run the `curl -kvI` command from section 6 against your Route and read the subject and issuer.

---

## 12. Key Takeaways

- Route traffic flows from DNS to the load balancer to the HAProxy router and straight to ready pod IPs.
- 503 means no admitted Route or no ready endpoints, 502 means the backend broke the reply, 504 means it was too slow.
- The oldest Route for a host wins; look for HostAlreadyClaimed with oc get routes -A.
- Match TLS termination to what the pod serves, and give custom domains their own certificate.
- Use the timeout annotation per Route and the router access log backend name to see exactly where traffic went.
- Next up is **NetworkPolicy problems**, which explains why traffic that should be allowed hangs and times out, and how to prove which policy is blocking it.
