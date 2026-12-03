# Labels

*Kubernetes › Pods*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-labels

Aadhya was an SRE at a lending app in Gurugram. Customers paid their monthly loan instalments through UPI, and the payments API ran as three pods on Kubernetes behind a Service. One Tuesday at 11:20 AM, the error rate on payment confirmations jumped from almost zero to about 25%. Nothing had been deployed. CPU and memory looked normal on all three pods.

For 40 minutes the team restarted pods and checked the database while around 3,400 payments failed and had to be retried. Then Aadhya listed the pods with their labels and saw a fourth one: `payments-debug`. A developer had copied the production pod manifest that morning to test a database query, and the copy still carried the label `app: payments-api`. The Service found it, added it to its endpoints, and sent it one request in every four. The debug pod had no database credentials, so every one of those requests failed. A single label had quietly changed where real money went.

![Map of this topic. At the top is Labels. Below it are six parts: key value tags on any object. Syntax rules, prefix, name and value. kubectl label, to add, change and remove labels. How Kubernetes uses them, in Services and ReplicaSets. Recommended labels, the app.kubernetes.io keys. And interview questions, what they really ask.](../images/kubernetes-labels/1796028448180-548646578.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Labels Are

> 💡 **In one line**
> 
> Labels are key value pairs attached to the metadata of Kubernetes objects, such as `app: payments-api` or `env: prod`, which people and controllers use to group, find and select those objects.

A pod has a name, but names are unique and change every time a Deployment creates a new pod. Labels are different. Many objects can share the same label, and a label says what an object *is*: which app, which team, which environment, which version. Kubernetes itself never links a Service to a pod by name or ID. It links them by matching labels.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: payments-api-6c9f7d8b5-k2x8p
  labels:
    app: payments-api
    env: prod
    team: payments
    version: "2.7.0"
spec:
  containers:
    - name: app
      image: nginx:1.27
```

*Labels live under metadata.labels. Values are strings, so a version like 2.7.0 is safest in quotes.*

Any object can carry labels: pods, nodes, Services, Deployments, namespaces, even persistent volumes. Pods and nodes are where you will use them most.

---

## 2. Label Syntax Rules

A label key has an optional **prefix** and a **name**, separated by a slash. The prefix is a DNS style domain that says who owns the key. The value is a short string, and it may even be empty.

| Part | Rules | Example |
|---|---|---|
| Prefix (optional) | DNS subdomain up to 253 characters, ends with / | app.kubernetes.io/, team.example.com/ |
| Name | Up to 63 characters; letters, digits, dash, underscore, dot; starts and ends with a letter or digit | name, tier, cost-centre |
| Value | Up to 63 characters, same characters as name, or empty | payments-api, prod, "" |
| Reserved prefixes | kubernetes.io/ and k8s.io/ belong to Kubernetes itself | kubernetes.io/arch, topology.kubernetes.io/zone |

Some quick examples of what the API server accepts and rejects:

| Label | Valid? | Why |
|---|---|---|
| env=prod | Yes | Simple name and value |
| app.kubernetes.io/name=payments-api | Yes | Prefix plus name |
| Env=Prod | Yes, but different from env=prod | Keys and values are case sensitive |
| owner=aadhya@example.com | No | @ is not allowed in a value |
| build=-nightly | No | Values must start with a letter or digit |

---

## 3. Adding, Viewing, Changing and Removing Labels

You can set labels in YAML, but `kubectl label` changes them on live objects instantly. The outputs below are from a kind cluster running Kubernetes 1.33; your names will differ.

```bash
kubectl get pods --show-labels
kubectl get pods -L app,env
```

*--show-labels prints every label. -L turns chosen label keys into their own columns.*

```plaintext
NAME                            READY   STATUS    RESTARTS   AGE   LABELS
payments-api-6c9f7d8b5-k2x8p    1/1     Running   0          3d    app=payments-api,env=prod,pod-template-hash=6c9f7d8b5
payments-api-6c9f7d8b5-m7qzt    1/1     Running   0          3d    app=payments-api,env=prod,pod-template-hash=6c9f7d8b5
payments-api-6c9f7d8b5-w4rhd    1/1     Running   0          3d    app=payments-api,env=prod,pod-template-hash=6c9f7d8b5
payments-debug                  1/1     Running   0          2h    app=payments-api,env=prod

NAME                            READY   STATUS    RESTARTS   AGE   APP            ENV
payments-api-6c9f7d8b5-k2x8p    1/1     Running   0          3d    payments-api   prod
payments-api-6c9f7d8b5-m7qzt    1/1     Running   0          3d    payments-api   prod
payments-api-6c9f7d8b5-w4rhd    1/1     Running   0          3d    payments-api   prod
payments-debug                  1/1     Running   0          2h    payments-api   prod
```

Notice `pod-template-hash`. The Deployment's ReplicaSet added it to its own pods. The debug pod lacks it, which is the first clue that nobody's controller owns it.

#### Add, overwrite and remove

```bash
kubectl label pod payments-debug purpose=debug
kubectl label pod payments-debug env=dev
kubectl label pod payments-debug env=dev --overwrite
kubectl label pod payments-debug app-
```

*Add a label, try to change one without --overwrite, change it properly, then remove the app label with a trailing minus.*

```plaintext
pod/payments-debug labeled
error: 'env' already has a value (prod), and --overwrite is false
pod/payments-debug labeled
pod/payments-debug unlabeled
```

#### Filter by label

```bash
kubectl get pods -l app=payments-api,env=prod
kubectl get pods -l 'env in (staging,qa)'
kubectl get pods -l '!pod-template-hash'
```

*Comma means AND. in matches any listed value. ! finds pods without that key, which here lists hand made pods.*

These filters are **selectors**, and the next topic covers them properly. For now, notice that the third command would have found Aadhya's stray pod in one line.

---

## 4. How Kubernetes Uses Labels

Labels are not just notes for humans. Core controllers depend on them every second.

![How labels connect objects. Three objects at the top each select pods by label: a ReplicaSet, which counts matching pods. A Service, which routes to matching pods. And kubectl get with -l, which lists matching pods. All three point to the pods labelled app: payments-api, highlighted in yellow. That leads to the conclusion, shown in black: labels are the glue, there are no IDs, only matches.](../images/kubernetes-labels/1796028448901-530489948.png)

*Every one of these relationships is a label match, not a fixed link.*

| Object | How it uses labels | What happens if labels are wrong |
|---|---|---|
| Service | Its selector picks the pods that receive traffic | Traffic goes to the wrong pods, or to none |
| ReplicaSet / Deployment | Its selector counts the pods it owns | It creates extra pods or loses track of some |
| NetworkPolicy | podSelector decides which pods a rule covers | Traffic is blocked or left open by mistake |
| nodeSelector on a pod | Matches labels on nodes | Pod stays Pending |
| Monitoring tools | Prometheus and dashboards group series by labels | Metrics split or merge wrongly |

> **Note**
> 
> Changing a label on a pod owned by a ReplicaSet so it no longer matches the selector is a real debugging trick. The ReplicaSet creates a fresh replacement, and the old pod keeps running outside the Service for you to inspect. Remember to delete it afterwards.

---

## 5. Recommended Labels

Kubernetes documents a shared set of label keys under the `app.kubernetes.io/` prefix. Helm charts and many tools already set them, so using them makes your objects look familiar to everyone.

| Key | Meaning | Example |
|---|---|---|
| app.kubernetes.io/name | Name of the application | payments-api |
| app.kubernetes.io/instance | This particular install of it | payments-api-prod |
| app.kubernetes.io/version | Version of the app | 2.7.0 |
| app.kubernetes.io/component | Role inside the architecture | api |
| app.kubernetes.io/part-of | Bigger system it belongs to | loan-platform |
| app.kubernetes.io/managed-by | Tool that manages it | helm |

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments-api
  labels:
    app.kubernetes.io/name: payments-api
    app.kubernetes.io/part-of: loan-platform
spec:
  replicas: 3
  selector:
    matchLabels:
      app.kubernetes.io/name: payments-api
      app.kubernetes.io/instance: payments-api-prod
  template:
    metadata:
      labels:
        app.kubernetes.io/name: payments-api
        app.kubernetes.io/instance: payments-api-prod
        app.kubernetes.io/version: "2.7.0"
        app.kubernetes.io/component: api
        team: payments
    spec:
      containers:
        - name: app
          image: nginx:1.27
```

*The pod template carries the full set. The selector uses only the stable keys, never version, because a Deployment's selector cannot be changed after creation.*

---

## 6. Labels Versus Annotations

Both live in metadata and both are key value pairs, so people mix them up. The difference is whether anything needs to select by it.

|  | Labels | Annotations |
|---|---|---|
| Purpose | Identify and group objects | Attach extra information |
| Used in selectors | Yes | No |
| Value size | Up to 63 characters | Can be large, total limit 256 KiB per object |
| Typical content | app, env, team, version | Git commit, build URL, owner contact, tool settings |
| Example | env: prod | example.com/runbook: https://wiki.example.com/payments |

A good test: if you would ever write `-l key=value` for it, make it a label. If it is only something to read, make it an annotation.

---

## 7. Aadhya's Incident, Replayed Properly

![Incident flow in two rows. Top row: a debug pod is copied and keeps the label app: payments-api. The Service selector matches it too, highlighted in yellow. The EndpointSlice now lists 4 pods. Bottom row: 1 in 4 requests hit the debug pod. kubectl label removes the app label, also yellow. The endpoint is removed and the errors stop, shown in black.](../images/kubernetes-labels/1796028449584-939745662.png)

*One copied label pulled a broken pod into live traffic. Removing it took the pod out in seconds.*

1. **List with labels:** `kubectl get pods -l app=payments-api --show-labels` shows four pods where three were expected.
2. **Confirm the routing:** `kubectl get endpointslices -l kubernetes.io/service-name=payments-api` shows four endpoints.
3. **Pull it out of traffic:** `kubectl label pod payments-debug app-` removes the label, and the Service drops the endpoint within seconds.
4. **Keep the evidence:** label it `purpose=debug` instead of deleting it straight away, so the developer can finish the test safely.
5. **Fix the habit:** adopt the app.kubernetes.io labels with an `instance` key in every Service selector, so a copied pod also needs the exact instance value to receive traffic.
6. **Guard it:** add a policy check in CI or an admission policy that blocks bare pods labelled with production app names.

The EndpointSlice check from step 2 looked like this during the incident; your IPs and names will differ. Three IPs are shown and the fourth hides behind + 1 more.

```plaintext
NAME                 ADDRESSTYPE   PORTS   ENDPOINTS                                   AGE
payments-api-7xk2p   IPv4          8080    10.42.1.17,10.42.2.33,10.42.3.9 + 1 more...   62d
```

> 💡 **What changed**
> 
> Three weeks later another engineer copied a production manifest for a test, exactly as before. This time the Service selected on both `app.kubernetes.io/name` and `app.kubernetes.io/instance`, the admission policy rejected the bare pod with a production label, and not one payment failed. The fix was not more servers or more restarts. It was treating labels as part of the routing, because they are.

---

## 8. Common Myths

**✅ Pros**

- Reality: Services and ReplicaSets find pods only through label selectors.
- Reality: labels can be added, changed or removed on a running pod with kubectl label.
- Reality: labels must stay short and simple; long data belongs in annotations.
- Reality: two objects with the same labels are treated the same by any selector that matches them.

**❌ Cons**

- Myth: a Service is tied to the pods of one Deployment by name.
- Myth: labels are fixed once a pod is created.
- Myth: labels are a good place for URLs, emails and long notes.
- Myth: a pod you create by hand is invisible to existing Services.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying production manifests with labels intact | Test pods receive real traffic | Change or remove app labels in copies |
| Putting version in a Deployment selector | Selector is immutable, upgrades get stuck | Select on name and instance only |
| Inconsistent keys like App, app, application | Selectors and dashboards miss pods | Agree on one label scheme per company |
| Using labels for long notes | API server rejects values over 63 characters | Use annotations for long data |
| Relabelling a managed pod by accident | ReplicaSet starts an extra pod | Know which labels the selector uses |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are labels used for? | Grouping and selection by Services, ReplicaSets, policies and kubectl |
| Labels versus annotations? | Labels are selectable and short; annotations are not selectable and can be large |
| What happens if you remove a matching label from a Deployment's pod? | ReplicaSet creates a replacement, the old pod is orphaned and leaves the Service |
| Why keep version out of the Deployment selector? | Selectors are immutable in apps/v1 and every version would need a new Deployment |
| What are the recommended labels? | app.kubernetes.io name, instance, version, component, part-of, managed-by |

#### A weak answer and a strong one

> Labels are tags we put on pods so we can identify them more easily.

> Labels are key value pairs in metadata that Kubernetes uses for selection. A Service sends traffic to any pod whose labels match its selector, and a ReplicaSet counts pods the same way, so labels are effectively routing and ownership rules. I keep selectors on stable keys like app.kubernetes.io/name and instance, put version only on the pod template, and use annotations for longer data. I once traced a 25% error rate to a debug pod that had copied a production app label.

The strong answer explains why labels matter to controllers, gives a concrete labelling habit and backs it with a real failure.

---

## 11. Try This Today

Use any free local cluster such as kind or minikube.

- **Create:** `kubectl create deployment web --image=nginx:1.27 --replicas=2` and `kubectl expose deployment web --port=80`.
- **Look:** run `kubectl get pods --show-labels` and spot `app=web` and `pod-template-hash`.
- **Sneak in a pod:** `kubectl run stray --image=nginx:1.27 --labels=app=web`, then check `kubectl get endpointslices -l kubernetes.io/service-name=web` for a third endpoint.
- **Quarantine:** `kubectl label pod stray app-` and watch the endpoint disappear. Then relabel one Deployment pod and watch a replacement appear.
- **Clean up:** `kubectl delete deployment web`, `kubectl delete service web` and delete the leftover pods.

---

## 12. Key Takeaways

- Labels are short key value pairs in metadata that identify and group objects.
- Services, ReplicaSets, NetworkPolicies and nodeSelector all work by matching labels, so labels decide routing and ownership.
- kubectl label adds labels, needs --overwrite to change one, and removes one with a trailing minus.
- Use the app.kubernetes.io keys, keep selectors on stable keys, and put long data in annotations.
- A copied label can pull a pod into live traffic, so treat labels with the same care as code.
- Next up is **Selectors**, which explains equality and set based selectors and exactly how Services, Deployments and kubectl use them to pick pods.
