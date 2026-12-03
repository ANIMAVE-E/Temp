# Service problems

*OpenShift › Troubleshooting*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-service-problems

Aarav is an SRE at a digital lending fintech in Gurugram. The loan approval API runs on OpenShift 4.18 as three pods behind a Service called `loan-api`, and the mobile app calls it about 40 times a second during office hours. On a Tuesday at 11:20 AM a developer merged a cleanup of the Helm chart. Among other things, it changed the pod label from `app: loan-api` to the recommended `app.kubernetes.io/name: loan-api`.

The rollout looked perfect. Every new pod was `1/1 Running`. But as each old pod went away, errors climbed, and by 11:24 every call from the gateway failed with *connection refused*. Aarav checked DNS, which was fine. Then the pods were restarted and scaled to six. Nothing changed. For 34 minutes about 1,800 loan applications failed at the approval step.

The Service was still selecting `app=loan-api`. No pod had that label any more, so the Service had zero endpoints. One command would have shown it. This lesson teaches that command and the few others that solve almost every Service problem.

![Map of this topic. A black header node reads Service problems and points to six parts. How a Service works, selector, EndpointSlice and ports. Ports and bind address, port, targetPort and 0.0.0.0. First checks, svc, describe and endpointslices. Refused or timeout, what each one means. No ready endpoints, labels and readiness. Interview questions, what they really ask.](../images/openshift-service-problems/1796029011856-200078113.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Service Problem Is

> 💡 **In one line**
> 
> A Service problem is when the Service name resolves but traffic to it fails, because the Service selects no ready pods, points at the wrong port, or the packets are blocked on the way to a pod that is listening correctly.

DNS gave you an IP, so the previous lesson is done. Now the question is what sits behind that IP. The error type is your first clue.

| Symptom | Most likely cause | First command |
|---|---|---|
| Connection refused, instantly | No ready endpoints, or wrong targetPort | oc get endpointslices |
| Hangs, then times out | NetworkPolicy or a pod network problem | oc get networkpolicy |
| Some requests fail, some work | One bad pod still marked ready | curl each pod IP |
| Route shows Application is not available | Service behind the route has no ready endpoints | oc describe svc |
| Works by pod IP, fails by Service | Service port or targetPort mismatch | oc get svc -o yaml |

---

## 2. How a Service Works Under the Hood

A Service is only configuration. Nothing listens on its ClusterIP. OVN-Kubernetes, the default network plugin in OpenShift 4, turns each Service into load balancer rules on every node.

![Service traffic in two rows. Top row from left to right: a client pod calls loan-api on port 8080. The Service, with its ClusterIP and selector, highlighted in yellow. The EndpointSlice, which lists ready pod IPs only, also yellow. An arrow drops to the bottom row: the OVN load balancer picks one endpoint. Then the pod in black, with the app listening on targetPort 8081.](../images/openshift-service-problems/1796029012648-634582376.png)

*The selector decides which pods are endpoints. Readiness decides which endpoints get traffic.*

- **selector:** labels a pod must have. The EndpointSlice controller watches for pods that match.
- **EndpointSlice:** the list of pod IPs and ports behind the Service, each marked ready or not. Only ready ones receive traffic.
- **port:** the port clients use on the Service, here 8080.
- **targetPort:** the port on the pod that traffic is sent to. It can be a number or a container port name like `http`.
- **containerPort:** documentation of what the container listens on. A named containerPort is what a named targetPort resolves to.

So there are only three places a Service can break: the selector matches nothing, the pods are not ready, or the port chain from port to targetPort to the real listening socket is wrong.

---

## 3. First Checks: Service, Describe, EndpointSlices

These three commands answer most Service questions in under a minute. The outputs are from Aarav's cluster during the incident; your names and IPs will differ.

```bash
oc get svc loan-api -n lending -o wide
```

```plaintext
NAME       TYPE        CLUSTER-IP      EXTERNAL-IP   PORT(S)    AGE   SELECTOR
loan-api   ClusterIP   172.30.148.22   <none>        8080/TCP   41d   app=loan-api
```

```bash
oc describe svc loan-api -n lending
```

```plaintext
Name:                     loan-api
Namespace:                lending
Selector:                 app=loan-api
Type:                     ClusterIP
IP Family Policy:         SingleStack
IP Families:              IPv4
IP:                       172.30.148.22
IPs:                      172.30.148.22
Port:                     http  8080/TCP
TargetPort:               http/TCP
Endpoints:                
Session Affinity:         None
Internal Traffic Policy:  Cluster
Events:                   <none>
```

An empty `Endpoints` line is the whole story. Confirm it with the EndpointSlice:

```bash
oc get endpointslices -n lending -l kubernetes.io/service-name=loan-api
```

```plaintext
NAME             ADDRESSTYPE   PORTS     ENDPOINTS   AGE
loan-api-7xk2p   IPv4          <unset>   <unset>     41d
```

> **Note**
> 
> `oc get endpoints` still works, but from Kubernetes 1.33 (OpenShift 4.20) it prints a deprecation warning. Get used to `endpointslices` now.

#### A small triage script

```bash
#!/usr/bin/env bash
set -euo pipefail

svc="${1:?usage: svc-triage.sh <service> <namespace>}"
ns="${2:?usage: svc-triage.sh <service> <namespace>}"

echo "== Service =="
oc get svc "${svc}" -n "${ns}" -o wide

sel=$(oc get svc "${svc}" -n "${ns}" -o go-template='{{range $k, $v := .spec.selector}}{{$k}}={{$v}},{{end}}')
sel="${sel%,}"
echo "== Pods matching ${sel} =="
oc get pods -n "${ns}" -l "${sel}" -o wide

echo "== Endpoints (address, ready, pod) =="
oc get endpointslices -n "${ns}" -l kubernetes.io/service-name="${svc}" \
  -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{"\t"}{.conditions.ready}{"\t"}{.targetRef.name}{"\n"}{end}'

echo "== Ports (service port, targetPort) =="
oc get svc "${svc}" -n "${ns}" -o jsonpath='{range .spec.ports[*]}{.name}{"\t"}{.port}{"\t"}{.targetPort}{"\n"}{end}'

```

*Run it as `./svc-triage.sh loan-api lending`. It shows the selector, which pods match it, which endpoints are ready and how ports map.*

---

## 4. No Endpoints: The Selector Does Not Match

Compare the Service selector with the labels the pods actually have.

```bash
oc get pods -n lending -l app=loan-api
oc get pods -n lending --show-labels
```

```plaintext
No resources found in lending namespace.
NAME                        READY   STATUS    RESTARTS   AGE   LABELS
loan-api-6c8d9f7b5d-4hq2x   1/1     Running   0          6m    app.kubernetes.io/name=loan-api,pod-template-hash=6c8d9f7b5d
loan-api-6c8d9f7b5d-k8n3w   1/1     Running   0          5m    app.kubernetes.io/name=loan-api,pod-template-hash=6c8d9f7b5d
loan-api-6c8d9f7b5d-zr5tq   1/1     Running   0          5m    app.kubernetes.io/name=loan-api,pod-template-hash=6c8d9f7b5d
```

The pods are healthy. They just do not carry the label the Service asks for. The emergency fix is one command, which updates the live object:

```bash
oc set selector svc/loan-api app.kubernetes.io/name=loan-api -n lending
```

```plaintext
service/loan-api selector updated
```

The proper fix goes in Git, so the next deploy does not undo it. Here is the Service and Deployment pair Aarav's team now uses, with labels and port names that line up.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: loan-api
  namespace: lending
spec:
  type: ClusterIP
  selector:
    app.kubernetes.io/name: loan-api
  ports:
    - name: http
      port: 8080
      targetPort: http
      protocol: TCP
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: loan-api
  namespace: lending
spec:
  replicas: 3
  selector:
    matchLabels:
      app.kubernetes.io/name: loan-api
  template:
    metadata:
      labels:
        app.kubernetes.io/name: loan-api
    spec:
      containers:
        - name: app
          image: quay.io/example/loan-api:3.2.0
          ports:
            - name: http
              containerPort: 8081
          readinessProbe:
            httpGet:
              path: /healthz/ready
              port: http
            periodSeconds: 10
            failureThreshold: 3

```

*The selector and pod labels use the same key, and targetPort refers to the container port by name, so changing 8081 later needs only one edit.*

---

## 5. Endpoints Exist but Are Not Ready

If the selector matches but traffic still fails, check readiness. A pod that is `Running` but `0/1` ready is kept out of the Service on purpose.

```bash
oc get endpointslices -n lending -l kubernetes.io/service-name=loan-api \
  -o jsonpath='{range .items[*].endpoints[*]}{.addresses[0]}{"\t"}{.conditions.ready}{"\t"}{.targetRef.name}{"\n"}{end}'
oc describe pod loan-api-6c8d9f7b5d-4hq2x -n lending | tail -3
```

```plaintext
10.129.2.47	false	loan-api-6c8d9f7b5d-4hq2x
10.128.4.19	false	loan-api-6c8d9f7b5d-k8n3w
10.131.0.88	false	loan-api-6c8d9f7b5d-zr5tq
  Type     Reason     Age                 From     Message
  ----     ------     ----                ----     -------
  Warning  Unhealthy  12s (x9 over 92s)   kubelet  Readiness probe failed: Get "http://10.129.2.47:8081/healthz/ready": dial tcp 10.129.2.47:8081: connect: connection refused
```

Now the question is why the probe fails: the app is still starting, a dependency like the database is down, or the probe points at the wrong path or port. The probe message usually says which.

---

## 6. Ports and Bind Address

When endpoints are ready but calls still fail, split the problem in half. Call the pod IP directly on the targetPort, which skips the Service completely. Run a throwaway pod in the same namespace; the UBI image includes `curl`.

```bash
oc run svc-test -n lending --rm -i --restart=Never \
  --image=registry.access.redhat.com/ubi9/ubi -- \
  sh -c 'curl -sS -m 5 http://loan-api:8080/healthz; echo; curl -sS -m 5 http://10.129.2.47:8081/healthz'
```

```plaintext
curl: (7) Failed to connect to loan-api port 8080: Connection refused
{"status":"UP"}
```

The pod answers on 8081, but the Service fails. The fault is in the Service, usually a targetPort that says 8080 while the app listens on 8081. If the pod IP fails too, the fault is in the app.

| Check | What you see | What it means |
|---|---|---|
| Service port vs targetPort | targetPort 8080, containerPort 8081 | Traffic reaches the pod on a port nothing listens on |
| Named targetPort | targetPort http, container port named web | Name does not resolve, endpoint has no port |
| App bind address | Listens on 127.0.0.1:8081 | Works inside the pod, refused from anywhere else |
| Protocol | Service TCP, app speaks UDP | Nothing answers |

The bind address one is sneaky. Frameworks such as Flask and some Node.js setups default to `127.0.0.1`, so `oc exec` into the pod and calling `localhost` works perfectly while every other caller is refused. The app must listen on `0.0.0.0`.

---

## 7. Refused Versus Timeout

These two errors point in different directions, so never treat them as the same thing.

- **Connection refused:** something answered and said no. With OVN-Kubernetes a Service with no ready endpoints usually rejects at once, and a pod with nothing on the targetPort sends a reset. Look at endpoints and ports.
- **Timeout:** nobody answered. Packets were dropped, most often by a NetworkPolicy that does not allow the client namespace, or by a node network problem. Look at policies with `oc get networkpolicy -n lending`; the NetworkPolicy problems lesson goes deeper.

---

## 8. Aarav's Incident, Replayed Properly

Here is the same Tuesday once Aarav knows the order of checks. The fix takes about four minutes.

1. **Read the error:** instant *connection refused* on a name that resolves means endpoints or ports, not DNS.
2. **Describe the Service:** `oc describe svc loan-api` shows an empty Endpoints line.
3. **Compare labels:** the selector is `app=loan-api`, the new pods carry `app.kubernetes.io/name=loan-api`.
4. **Patch live:** `oc set selector` restores endpoints in seconds, and errors stop.
5. **Fix Git:** update the chart so the Service selector and pod labels come from one value.
6. **Guard it:** add a CI check that renders the chart and fails if any Service selector matches no pod template.

> 💡 **What changed**
> 
> Restarting and scaling healthy pods could never help, because the pods were not the problem. The change was looking at the link between the Service and the pods, the EndpointSlice, before touching anything else.

![Decision tree for Service failures. A black node says calls to a Service fail and the name resolves fine. It points to a yellow question: ready endpoints? If none, fix the selector or readiness: labels, probe and pod events. If yes, curl the pod IP on the targetPort, a yellow node. If that fails, fix the app: its port or bind address. If it works, fix the Service path: targetPort or NetworkPolicy.](../images/openshift-service-problems/1796029013661-692681089.png)

*Endpoints first, then the pod IP. Two checks split almost every Service problem in half.*

---

## 9. Common Myths and Beginner Mistakes

**✅ Pros**

- Reality: Running pods with no matching labels get zero traffic.
- Reality: a ClusterIP is a rule, not a process, so you cannot restart a Service.
- Reality: scaling adds pods with the same labels and the same bug.
- Reality: curl to localhost inside the pod hides bind address problems.

**❌ Cons**

- Myth: if every pod is 1/1 Running, the Service must work.
- Myth: deleting and recreating the Service clears stuck traffic.
- Myth: more replicas will fix a failing Service.
- Myth: if curl localhost works inside the pod, the app is reachable.

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Renaming pod labels without the selector | Endpoints drop to zero during rollout | Change both in one commit and check endpoints |
| Confusing port with targetPort | Traffic lands on a closed port | Use a named targetPort that matches containerPort |
| Readiness probe on a slow dependency | All pods go unready at once | Probe the app itself, not every downstream |
| Testing from your laptop with port forward | port-forward skips the Service and policies | Test from a pod in the caller's namespace |
| Two Services with overlapping selectors | Traffic for one app lands on another | Use specific labels like app.kubernetes.io/name |

---

## 10. Interview Questions on This Topic

A common senior question is: "The Service exists, DNS works, and calls fail. What do you check?"

| Question | What a strong answer includes |
|---|---|
| How does a Service find its pods? | Selector, EndpointSlice controller, ready condition, OVN load balancing |
| Service has no endpoints. Why? | Selector does not match labels, or no pod is ready |
| port vs targetPort vs containerPort? | Client port, pod port, and the documented container port a name resolves to |
| Refused vs timeout? | Refused is no listener or no endpoints; timeout is dropped packets, often NetworkPolicy |
| How do you isolate the fault? | curl the pod IP on targetPort from a pod in the same namespace |

#### A weak answer and a strong one

> I would restart the pods and maybe recreate the Service.

> I describe the Service and check its EndpointSlice. Empty endpoints means the selector does not match the pod labels or no pod is ready, and pod events show probe failures. If endpoints are ready, I curl the pod IP on the targetPort from a pod in the same namespace. If that works the Service ports are wrong, if it fails the app is listening on the wrong port or on 127.0.0.1. A timeout instead of refused sends me to NetworkPolicy. We hit an empty selector after a Helm label rename and fixed it in minutes.

The strong answer follows the traffic from Service to EndpointSlice to pod and uses the error type to pick the next step.

---

## 11. Try This Today

Break a Service three ways in about 30 minutes on the free Developer Sandbox for Red Hat OpenShift or OpenShift Local.

- **Deploy:** `oc new-app --name=hello --image=registry.access.redhat.com/ubi9/httpd-24`, which creates a Deployment and a Service that includes port 8080.
- **Break the selector:** `oc set selector svc/hello app=wrong`, then run the triage script and see the empty endpoints. Put it back with `deployment=hello`, the label new-app gave the pods.
- **Break the port:** `oc patch svc hello --type=json -p '[{"op":"replace","path":"/spec/ports/0/targetPort","value":9999}]'` and compare curl by Service and by pod IP.
- **Break readiness:** add a readiness probe on a path that does not exist with `oc set probe deploy/hello --readiness --get-url=http://:8080/nope` and watch endpoints go not ready.

---

## 12. Key Takeaways

- A Service is rules, not a process. Its selector builds an EndpointSlice and only ready endpoints get traffic.
- An empty Endpoints line in oc describe svc means a label mismatch or no ready pods.
- Curl the pod IP on the targetPort to split Service problems from app problems.
- Refused points to endpoints, ports or bind address; a timeout points to NetworkPolicy or the network.
- Keep labels and named ports consistent in Git so a refactor cannot silently empty a Service.
- Next up is **Route problems**, which follows the traffic one step further out, from the OpenShift router to your Service, and explains 503, 502 and 504 errors.
