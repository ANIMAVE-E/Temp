# Annotations

*OpenShift › Projects & Resource Management*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-annotations-2

Ruhi was a platform engineer at an edtech company in Pune that ran online exams for about 900 schools on an OpenShift cluster. On result day in March, teachers started clicking *Download term report* at 10 AM. For a school with 2,000 students, building the PDF bundle took about 75 seconds. By 10:20 the support inbox had 340 complaints, all with the same screenshot: **504 Gateway Time-out**.

The app was healthy. CPU was at 40%, the pods were running, and the logs showed every export finishing. The browser simply never got the file. Worse, when Ruhi tried to find which team owned the `report-export` service, nobody knew. The cluster had 140 projects, and the only clue was a project name. It took 25 minutes and three Slack threads to reach the right developer.

Both problems had the same fix, and it was not new code. It was a few short lines of metadata called **annotations**: one that told the router to wait longer, and a few that told humans who owned the service and where its runbook lived.

![Map of this topic. In the centre is Annotations. Around it are six parts: what annotations are, notes on any object. Commands that matter, oc annotate and jsonpath. Labels vs annotations, select vs describe. Annotations at work, Ruhi's 504 errors. Who reads them, the router, operators and the console. And interview questions, what they really ask.](../images/openshift-annotations-2/1796026768879-61160556.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Annotations Actually Are

> 💡 **In one line**
> 
> An annotation is a key and string value stored under metadata.annotations on any OpenShift or Kubernetes object, used to attach extra information that tools, operators and people can read, but that can never be used to select objects.

Every object in OpenShift has a `metadata` section. Labels live there, and so do annotations. Both are key value pairs, but they have very different jobs. Labels are for *grouping and selecting*: a Service finds its pods through labels. Annotations are for *describing and configuring*: a note that says who owns the object, a setting that tells the router how long to wait, or a hint that tells an operator to create a certificate.

The values are always strings. If you want to store a number or a boolean, you quote it: `"120"` or `"true"`. Values can be long, even full JSON documents, which labels can never hold. The only hard limit is that all annotations on one object together must stay under 256 KiB.

Keys follow the same format as label keys: an optional prefix that looks like a DNS name, a slash, then a name of up to 63 characters. For example, in `haproxy.router.openshift.io/timeout`, the prefix is `haproxy.router.openshift.io` and the name is `timeout`. Prefixes ending in `openshift.io` or `kubernetes.io` belong to the platform. For your own notes, use your company domain as the prefix.

---

## 2. Labels and Annotations Side by Side

Beginners often put everything into labels. This table shows why that does not work.

|  | Labels | Annotations |
|---|---|---|
| Main job | Identify and select objects | Describe and configure objects |
| Used by selectors | Yes: Services, Deployments, oc get -l | No, never |
| Value size | Up to 63 characters, limited characters | Any string, total under 256 KiB per object |
| Allowed values | Letters, digits, dash, dot, underscore | Anything, including JSON, URLs and spaces |
| Typical example | app=report-export, env=prod | owner, runbook URL, route timeout |
| Who usually reads them | Controllers that match objects | Operators, the router, the console, humans |
| Command | oc label | oc annotate |

A simple test helps. If you will ever ask "give me all objects where X", it is a label. If you will only ever ask "what is X for this object", it is an annotation.

---

## 3. Adding, Reading and Removing Annotations

The main command is `oc annotate`. It works on any resource type, and the same syntax works with `kubectl annotate`. The outputs below are from an OpenShift 4 cluster; your names and values will differ.

#### Add an annotation

```bash
oc annotate route report-export haproxy.router.openshift.io/timeout=120s -n exam-portal
```

*Sets the HAProxy server timeout for this one route to 120 seconds.*

```plaintext
route.route.openshift.io/report-export annotated
```

#### Change an existing value

If the key already exists, `oc annotate` refuses to change it unless you say so. This protects you from overwriting a value by accident.

```bash
oc annotate route report-export haproxy.router.openshift.io/timeout=180s -n exam-portal
```

```plaintext
error: --overwrite is false but found the following declared annotation(s): 'haproxy.router.openshift.io/timeout' already has a value (120s)
```

```bash
oc annotate route report-export haproxy.router.openshift.io/timeout=180s --overwrite -n exam-portal
```

#### Read annotations

```bash
oc get route report-export -n exam-portal -o jsonpath='{.metadata.annotations}{"\n"}'
oc get route report-export -n exam-portal -o jsonpath='{.metadata.annotations.haproxy\.router\.openshift\.io/timeout}{"\n"}'
```

*The first prints the whole map. The second prints one value. Dots inside the key must be escaped with a backslash in jsonpath.*

```plaintext
{"haproxy.router.openshift.io/timeout":"180s","openshift.io/host.generated":"true"}
180s
```

`oc describe` also lists annotations near the top, which is often the quickest way to read them during an incident.

#### Remove an annotation

```bash
oc annotate route report-export haproxy.router.openshift.io/timeout- -n exam-portal
```

*A trailing dash after the key removes it. The route goes back to the router default.*

#### Annotate many objects at once

```bash
oc annotate deployment --all platform.example.com/owner=reports-team -n exam-portal
```

*--all applies the annotation to every Deployment in the project. A label selector with -l works too.*

```plaintext
deployment.apps/question-bank annotated
deployment.apps/report-export annotated
```

> **Note**
> 
> Project display names and descriptions are annotations too: openshift.io/display-name and openshift.io/description. The easy way to set them is at creation time with oc new-project exam-portal --display-name='Exam Portal' --description='Prod exams', or later through Edit Project in the web console.

---

## 4. Annotations in YAML

In real teams, annotations live in Git along with the rest of the manifest. Here is the Route Ruhi committed after the incident.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: report-export
  namespace: exam-portal
  annotations:
    haproxy.router.openshift.io/timeout: 120s
    haproxy.router.openshift.io/balance: leastconn
    platform.example.com/owner: reports-team
    platform.example.com/runbook: https://wiki.example.com/runbooks/report-export
spec:
  host: reports.exam.example.com
  to:
    kind: Service
    name: report-export
  port:
    targetPort: 8080
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
```

*Two annotations configure the router. Two are notes for humans and scripts, under the company's own prefix.*

- **haproxy.router.openshift.io/timeout:** how long HAProxy waits for the backend to respond. The router default is 30 seconds, which is why the 75 second export failed.
- **haproxy.router.openshift.io/balance:** the load balancing algorithm for this route: `roundrobin`, `leastconn`, `source` or `random`. `leastconn` suits long requests.
- **platform.example.com/owner and runbook:** plain notes. OpenShift ignores them, but people and scripts can read them in seconds.

Annotations on a Service can ask the platform to do work for you. This one tells the service CA operator to issue a TLS certificate for the Service's internal DNS name.

```yaml
apiVersion: v1
kind: Service
metadata:
  name: report-export
  namespace: exam-portal
  annotations:
    service.beta.openshift.io/serving-cert-secret-name: report-export-tls
spec:
  selector:
    app: report-export
  ports:
    - name: https
      port: 8443
      targetPort: 8443
```

*The operator creates a Secret called report-export-tls with tls.crt and tls.key, and renews it before expiry.*

On a Deployment, annotations can sit in two places, and the difference matters.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: report-export
  namespace: exam-portal
  annotations:
    kubernetes.io/change-cause: "raise export workers from 4 to 8"
spec:
  replicas: 3
  selector:
    matchLabels:
      app: report-export
  template:
    metadata:
      labels:
        app: report-export
      annotations:
        platform.example.com/config-version: "2026-11-28"
    spec:
      containers:
        - name: app
          image: image-registry.openshift-image-registry.svc:5000/exam-portal/report-export:1.8.2
          ports:
            - containerPort: 8443
```

*metadata.annotations describes the Deployment. spec.template.metadata.annotations is copied onto every pod.*

Changing `metadata.annotations` on the Deployment does not touch the pods. Changing an annotation inside `spec.template` changes the pod template, so OpenShift rolls out new pods. That is exactly how `oc rollout restart` works: it adds a `kubectl.kubernetes.io/restartedAt` annotation to the template. The `kubernetes.io/change-cause` annotation is shown in the CHANGE-CAUSE column of `oc rollout history`.

---

## 5. Who Reads Annotations

An annotation does nothing on its own. It matters only because some component watches for it. In OpenShift, several platform components read specific keys.

![An annotation on an object, shown as a key and string value at the top, is read by three components in a row. The router reads Route keys and turns them into HAProxy config such as timeout and balance. The service CA operator reads Service keys and creates a TLS Secret with the crt and key. The console reads Project keys and shows the display name and description.](../images/openshift-annotations-2/1796026770103-89818430.png)

*Each platform component watches only its own annotation keys and ignores the rest.*

| Annotation | Set on | Read by | What it does |
|---|---|---|---|
| haproxy.router.openshift.io/timeout | Route | Ingress router | Overrides the 30 second server timeout |
| haproxy.router.openshift.io/balance | Route | Ingress router | Picks the load balancing algorithm |
| haproxy.router.openshift.io/disable_cookies | Route | Ingress router | Stops sticky session cookies |
| service.beta.openshift.io/serving-cert-secret-name | Service | Service CA operator | Creates and renews a TLS Secret |
| service.beta.openshift.io/inject-cabundle | ConfigMap | Service CA operator | Injects the service CA bundle |
| image.openshift.io/triggers | Deployment | Image trigger controller | Updates the image when an ImageStreamTag changes |
| openshift.io/display-name | Project | Web console and oc | Friendly project name |
| openshift.io/requester | Project | Humans and audits | Who requested the project |
| openshift.io/scc | Pod | Humans debugging | Which SCC admitted the pod |

Some annotations are written by the platform, not by you. On every project you will see `openshift.io/sa.scc.uid-range`, `openshift.io/sa.scc.mcs` and `openshift.io/sa.scc.supplemental-groups`. These set the user ID range and SELinux labels that pods in the project get. Read them, but do not edit them.

```bash
oc get pod report-export-7d9c5b8f4-k2xqp -n exam-portal -o jsonpath='{.metadata.annotations.openshift\.io/scc}{"\n"}'
```

```plaintext
restricted-v2
```

---

## 6. Ruhi's Fix, Step by Step

Here is what Ruhi did on result day and in the week after. The live fix took four minutes.

1. **Confirm the cause:** the browser got a 504 at almost exactly 30 seconds, while app logs showed exports finishing in about 75 seconds. That pointed at the router timeout, not the app.
2. **Raise the timeout on one route only:** `oc annotate route report-export haproxy.router.openshift.io/timeout=120s -n exam-portal`. No pod restart was needed.
3. **Spread long requests better:** add `haproxy.router.openshift.io/balance=leastconn` so new exports go to the least busy pod.
4. **Record ownership:** add owner and runbook annotations under `platform.example.com` to every Deployment and Route in the project.
5. **Commit it:** move all annotations into the YAML in Git so the next deploy does not wipe them.
6. **Make it searchable:** a small script lists every Deployment with no owner annotation, so gaps show up before the next incident.

![Flow of the fix in two rows. First row: oc annotate route with timeout 120s, then the API server stores it in the Route metadata, then the router pods, which watch Routes, see the change. Second row: HAProxy reloads with timeout server 120s, and the export finishes in 75 seconds with no 504 error.](../images/openshift-annotations-2/1796026771373-565036599.png)

*The router picks up a new annotation within seconds, without restarting your app.*

```bash
oc get deployments -A -o custom-columns='NS:.metadata.namespace,NAME:.metadata.name,OWNER:.metadata.annotations.platform\.example\.com/owner' | head -4
```

*Custom columns print one field per column. Dots in the annotation key are escaped, and a missing annotation shows as none.*

```plaintext
NS            NAME             OWNER
exam-portal   report-export    reports-team
exam-portal   question-bank    content-team
payments      fee-gateway      <none>
```

By the next result day, 214 of 220 Deployments had an owner annotation. Exports ran for up to 90 seconds and none failed, and when the fee gateway threw errors the on call engineer found its owner in one command instead of 25 minutes.

> 💡 **What changed**
> 
> Ruhi did not touch the application code or add servers. A few annotations told the router to wait long enough and told people who to call. Annotations are where OpenShift keeps settings that belong to one object but are not part of its core spec.

---

## 7. Common Myths

**✅ Pros**

- Reality: annotations can be read by controllers and change real behaviour, like route timeouts and certificates.
- Reality: selectors only see labels; annotations are invisible to them.
- Reality: only annotations inside the pod template trigger a rollout.
- Reality: annotation values are free text, but the total per object is capped at 256 KiB.

**❌ Cons**

- Myth: annotations are just comments that nothing reads.
- Myth: you can select pods by annotation if you add the right flag.
- Myth: changing any annotation on a Deployment restarts its pods.
- Myth: annotations have no size limit, so store whole config files there.

---

## 8. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Raising the timeout on the whole router | Every route now holds slow connections longer | Annotate only the route that needs it |
| Typo in a platform annotation key | Nothing fails, the setting is silently ignored | Copy keys from the docs and verify with oc describe |
| Annotating live objects only | The next oc apply from Git removes the change | Put annotations in the YAML in Git |
| Using a label for a URL or note | Invalid label value error, or a cut down note | Use an annotation for free text |
| Huge ConfigMap with client side apply | last-applied-configuration annotation exceeds 256 KiB | Use oc apply --server-side for large objects |
| Writing numbers without quotes in YAML | The API rejects a non string value | Quote values like "true" and "120" |

---

## 9. Interview Questions on This Topic

Annotations come up whenever an interviewer asks about labels, routes or rollouts.

| Question | What a strong answer includes |
|---|---|
| Labels vs annotations? | Labels select and group, annotations describe and configure; selectors never see annotations |
| How do you raise a route timeout? | haproxy.router.openshift.io/timeout on that Route, default is 30 seconds |
| Why did editing an annotation restart pods? | It was inside spec.template, so the pod template changed |
| How does oc rollout restart work? | It sets a restartedAt annotation on the pod template |
| How do you get a TLS cert for a Service? | serving-cert-secret-name annotation, service CA operator creates the Secret |

#### A weak answer and a strong one

> Annotations are like labels but used for comments. I do not use them much.

> Labels identify objects and are used by selectors. Annotations hold non identifying data that tools read, like haproxy.router.openshift.io/timeout on a Route or service.beta.openshift.io/serving-cert-secret-name on a Service. Annotations in the pod template trigger a rollout, which is how oc rollout restart works. On result day we had 504s because exports took 75 seconds against the 30 second router default, and a timeout annotation on that one route fixed it without touching the app.

The strong answer separates the two concepts, names real keys, explains the rollout behaviour and ends with a real incident, which invites follow ups the candidate can handle.

---

## 10. Try This Today

Use the free Red Hat Developer Sandbox for OpenShift or OpenShift Local on your laptop. This takes about 20 minutes.

- **Deploy a sample app:** `oc new-app --name hello registry.access.redhat.com/ubi9/httpd-24`, then `oc expose service hello`.
- **Annotate the route:** `oc annotate route hello haproxy.router.openshift.io/timeout=60s` and confirm with `oc describe route hello`.
- **Add an owner note:** `oc annotate deployment hello lab.example.com/owner=$(oc whoami)` and read it back with jsonpath.
- **Watch a rollout:** run `oc rollout restart deployment/hello`, then find the `restartedAt` annotation in `oc get deployment hello -o yaml`.
- **Clean up:** remove each annotation with the trailing dash syntax and check it is gone.

---

## 11. Key Takeaways

- Annotations are string key value pairs in metadata.annotations that describe or configure an object.
- Labels select objects; annotations never do.
- Platform components such as the router, the service CA operator and the console read specific annotation keys.
- Use oc annotate, --overwrite to change, and a trailing dash to remove; keep the final values in Git.
- Annotations in the pod template trigger a rollout; annotations on the Deployment itself do not.
- Next up is **Project templates**, which shows how to give every new project the same quotas, limits and defaults automatically.
