# oc annotate

*OpenShift › OpenShift CLI*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/openshift-oc-annotate

Kriti was the only DevOps engineer at an edtech company in Hyderabad that ran online exams for about 300 schools. Everything lived on a managed OpenShift cluster. On result day in March, around 1,200 teachers logged in between 4 PM and 5 PM to export class result PDFs. Each export took about 45 seconds to build. Nearly every one of them failed with `504 Gateway Timeout`.

Kriti spent the first hour inside the application: more threads for the PDF worker, a bigger pod, a restart. Nothing helped, because nothing was wrong with the app. The pods finished every PDF, but by then the OpenShift router had already given up on the request at its default 30 second timeout. The real fix was one line of metadata on the Route, added with `oc annotate`. It took ten seconds to apply. Learning why it worked, and how to stop it from silently disappearing the following week, is what this lesson is about.

![Map of this topic. A black header node reads oc annotate and points to six parts. What an annotation is, notes that tools read. Annotations OpenShift reads, routes, certs and rollouts. Add, change, remove, same syntax as labels. Kriti's timeout fix, no more 504 errors. Labels vs annotations, select or describe. Interview questions, what they really ask.](../images/openshift-oc-annotate/1796027131029-594524627.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What an Annotation Is

> 💡 **In one line**
> 
> An annotation is a key value pair stored in an object's `metadata.annotations` that holds information for tools and people rather than for selectors, and `oc annotate` adds, changes or removes it on a live object.

Annotations sit right next to labels in an object's metadata, but they do a different job. You cannot select objects by annotation. Instead, controllers, operators, the router and humans *read* them. An annotation can tell the OpenShift router to wait 90 seconds, ask the service CA operator to create a TLS certificate, record why a rollout happened, or simply hold a link to the team's runbook.

Keys follow the same rules as label keys: an optional DNS style prefix such as `haproxy.router.openshift.io/` and a name of up to 63 characters. Values are much freer. They can contain spaces, slashes, URLs or even JSON, as long as all the annotations on one object add up to no more than 256 KiB.

> Labels answer "which ones?". Annotations answer "what should I know about this one?"

---

## 2. Adding, Changing and Removing Annotations

The syntax mirrors `oc label`. The outputs below are from an OpenShift 4.16 cluster; your object names will differ.

#### Add an annotation

```bash
oc annotate route exam-reports exams.example.in/runbook=https://wiki.example.in/exams/reports -n exams-prod
```

*A team specific key with your own domain as the prefix, so it never clashes with platform keys.*

```plaintext
route.route.openshift.io/exam-reports annotated
```

#### Change an existing value

```bash
oc annotate route exam-reports haproxy.router.openshift.io/timeout=90s -n exams-prod
oc annotate route exam-reports haproxy.router.openshift.io/timeout=90s --overwrite -n exams-prod
```

*As with labels, replacing a value needs `--overwrite`.*

```plaintext
error: --overwrite is false but found the following declared annotation(s): 'haproxy.router.openshift.io/timeout' already has a value (30s)
route.route.openshift.io/exam-reports annotated
```

#### Remove and inspect

```bash
oc annotate route exam-reports exams.example.in/runbook- -n exams-prod
oc annotate route exam-reports --list -n exams-prod
oc get route exam-reports -n exams-prod -o jsonpath='{.metadata.annotations.haproxy\.router\.openshift\.io/timeout}'
```

*A trailing minus removes a key. In jsonpath, the dots inside the key must be escaped with a backslash.*

```plaintext
route.route.openshift.io/exam-reports annotated
haproxy.router.openshift.io/timeout=90s
90s
```

> **Note**
> 
> Unlike `oc label`, removing an annotation still prints `annotated`. Check with `--list` if you want to be sure it is gone.

The `-l`, `--all` and `-A` flags work too, but remember that `-l` selects by **label**. There is no annotation selector. `oc annotate pods -l app=exam-reports owner=exams-team` finds pods by their labels and then annotates them.

---

## 3. Labels vs Annotations

|  | Labels | Annotations |
|---|---|---|
| Purpose | Group and select objects | Attach information for tools and people |
| Can you select on them? | Yes, with -l and in Service, ReplicaSet and NetworkPolicy selectors | No |
| Value rules | 63 characters, letters, numbers, dash, dot, underscore | Any string; all annotations together up to 256 KiB |
| Typical examples | app=exam-reports, env=prod, tier=backend | Route timeout, change cause, runbook URL, cert requests |
| Command | oc label | oc annotate |
| Who reads them | Controllers that need to find objects | Controllers that need settings, plus humans |

A simple test helps. If anything will ever need to *find* objects by this value, it is a label. If something needs to *read* this value from one object it already has, it is an annotation.

---

## 4. Annotations OpenShift Reads

Many OpenShift features are switched on or tuned by an annotation instead of a separate field. These are the ones you will meet most often.

| Annotation | Put it on | What it does |
|---|---|---|
| haproxy.router.openshift.io/timeout | Route | Server side timeout for that route; the router default is 30s |
| haproxy.router.openshift.io/balance | Route | Load balancing algorithm such as roundrobin or leastconn |
| haproxy.router.openshift.io/disable_cookies | Route | Turns off sticky session cookies for that route |
| service.beta.openshift.io/serving-cert-secret-name | Service | Service CA operator creates a TLS Secret with that name |
| service.beta.openshift.io/inject-cabundle | ConfigMap | Injects the service CA bundle so clients can trust those certs |
| kubernetes.io/change-cause | Deployment | Shown in the CHANGE-CAUSE column of oc rollout history |
| openshift.io/display-name and openshift.io/description | Project namespace | Friendly name and description in the web console |

Some annotations are written by the platform, not by you. `deployment.kubernetes.io/revision` tracks rollout revisions, `kubectl.kubernetes.io/restartedAt` is set on the pod template by `oc rollout restart`, and `kubectl.kubernetes.io/last-applied-configuration` is written by `oc apply`. Read them freely, but do not edit them by hand.

---

## 5. Kriti's Timeout Fix

Here is how the request flows once the annotation is in place. The router reads the Route's annotations and builds its HAProxy configuration from them, so the change takes effect within seconds and no pod restarts.

![Request flow in three steps down the page. First row: a teacher clicks export for a class results PDF, the request reaches the OpenShift router, shown in yellow, where HAProxy reads the timeout of 90 seconds from the Route annotation. Second row: the Service exam-reports picks a ready pod, and the pod builds the PDF in about 45 seconds. Below that, the response arrives in 47 seconds with no more 504, shown in black.](../images/openshift-oc-annotate/1796027131985-919829100.png)

*The router, not the app, decides how long a request may take. The annotation changes that limit for one route only.*

1. **Prove where the 504 comes from:** `oc logs` on the pod shows the PDF finished, so the app is not failing.
2. **Check the current timeout:** `oc annotate route exam-reports --list` shows no timeout key, so the 30s router default applies.
3. **Set a sensible limit:** `haproxy.router.openshift.io/timeout=90s`, double the real work time, not ten minutes.
4. **Test from outside:** `curl -s -o /dev/null -w '%{http_code} %{time_total}\n'` against the export URL.
5. **Write it into Git:** add the annotation to the Route YAML so the next deploy keeps it.

```bash
curl -s -o /dev/null -w '%{http_code} %{time_total}\n' "https://exams.example.in/reports/export?class=10B"
```

*Prints the HTTP status and total seconds. Before the fix this printed 504 after about 30 seconds.*

```plaintext
200 47.218604
```

---

## 6. Recording Why a Rollout Happened

Annotations are also a place to leave notes for your future self. The `kubernetes.io/change-cause` annotation on a Deployment is copied to its current ReplicaSet and shows up in rollout history.

```bash
oc set image deployment/exam-reports api=quay.io/examsco/exam-reports:3.8.2 -n exams-prod
oc annotate deployment/exam-reports kubernetes.io/change-cause="PDF worker pool 4 to 8, ticket EXM-311" --overwrite -n exams-prod
oc rollout history deployment/exam-reports -n exams-prod
```

*Annotate straight after the change, so the note lands on the new revision.*

```plaintext
deployment.apps/exam-reports image updated
deployment.apps/exam-reports annotated
deployment.apps/exam-reports
REVISION  CHANGE-CAUSE
6         <none>
7         PDF worker pool 4 to 8, ticket EXM-311
```

When something breaks at 11 PM, a history with real reasons beats a list of `<none>`. You can see at a glance which revision to roll back to.

---

## 7. Keep Annotations in Git, and Let Operators Do the Work

The week after the fix, a teammate deleted and recreated the Route from the old YAML in Git during a domain change, and the 504s came back. `oc annotate` had changed only the live object. Anything that matters belongs in the manifest.

```yaml
apiVersion: route.openshift.io/v1
kind: Route
metadata:
  name: exam-reports
  namespace: exams-prod
  annotations:
    haproxy.router.openshift.io/timeout: 90s
    exams.example.in/runbook: https://wiki.example.in/exams/reports
spec:
  host: exams.example.in
  path: /reports
  to:
    kind: Service
    name: exam-reports
  port:
    targetPort: http
  tls:
    termination: edge
    insecureEdgeTerminationPolicy: Redirect
---
apiVersion: v1
kind: Service
metadata:
  name: exam-reports
  namespace: exams-prod
  annotations:
    service.beta.openshift.io/serving-cert-secret-name: exam-reports-tls
spec:
  selector:
    app: exam-reports
  ports:
    - name: http
      port: 8080
      targetPort: 8080
    - name: https
      port: 8443
      targetPort: 8443
```

*route-and-service.yaml: the timeout and the certificate request now live in Git with the app.*

The Service annotation shows the second big use of annotations: asking an operator to do work. The service CA operator watches Services, sees the request and creates a TLS Secret signed by the cluster's internal CA, so other pods can call the app over HTTPS without anyone running openssl.

![A short top to bottom chain. In yellow, annotate the Service with serving-cert-secret-name. That is noticed by the Service CA operator, which watches Service annotations. It creates the Secret exam-reports-tls with a signed cert and key. Finally, in black, the pod mounts the Secret and serves HTTPS inside the cluster.](../images/openshift-oc-annotate/1796027132671-814371423.png)

*One annotation turns into a real, rotated certificate without any manual steps.*

> 💡 **What changed**
> 
> Kriti stopped thinking of metadata as decoration. The router, the service CA operator and rollout history all read annotations, so the right one line note fixed a result day outage and kept it fixed once it lived in Git.

---

## 8. Common Myths

**✅ Pros**

- Reality: many OpenShift features, from route timeouts to service certificates, are controlled by annotations.
- Reality: -l always selects by label; there is no annotation selector.
- Reality: oc annotate changes only the live object; recreating it from Git drops the annotation.
- Reality: changing an existing value needs --overwrite, exactly like labels.

**❌ Cons**

- Myth: annotations are just comments and never change behaviour.
- Myth: you can find all objects with a given annotation using -l.
- Myth: once annotated, an object keeps the annotation forever.
- Myth: oc annotate always replaces whatever value is already there.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Fixing a 504 inside the app first | Hours lost while the router keeps cutting requests at 30s | Check the route timeout annotation early |
| Setting a huge timeout like 30m | Stuck requests hold router connections for half an hour | Pick about twice the real work time |
| Annotating the Deployment instead of the Route | The router never sees it and nothing changes | Put each annotation on the object its reader watches |
| Typing a key with a small typo | No error, the router simply ignores the unknown key | Copy keys from the docs and check with --list |
| Leaving live only annotations | Recreating the object from Git silently drops them | Commit them to the manifest the same day |

---

## 10. Interview Questions on This Topic

This topic usually appears as a follow up to labels, or inside a Routes troubleshooting question.

| Question | What a strong answer includes |
|---|---|
| Label or annotation, how do you decide? | Labels for selecting; annotations for information tools or people read |
| Users get 504 on a slow endpoint behind a Route. Why? | Router default 30s timeout; set haproxy.router.openshift.io/timeout on the Route |
| How do you get an internal TLS cert for a Service? | serving-cert-secret-name annotation and the service CA operator |
| How do you make rollout history useful? | kubernetes.io/change-cause annotation on the Deployment |
| Why did an annotation disappear? | It was set only on the live object, which was later recreated or replaced from Git |

#### A weak answer and a strong one

> Annotations are like labels but you cannot search on them. You add them with oc annotate.

> Annotations are metadata that tools read instead of select on. On OpenShift the router reads Route annotations, so when our 45 second PDF export kept returning 504 I set haproxy.router.openshift.io/timeout to 90s with oc annotate, confirmed a 200 with curl, then moved it into the Route YAML in Git so recreating the Route could not lose it. I also use change-cause so rollout history shows why each revision exists.

The second answer explains the difference, names a real annotation, and shows the candidate knows imperative changes must end up in Git.

---

## 11. Try This Today

Use the free Red Hat Developer Sandbox or OpenShift Local. About 20 minutes.

- **Deploy:** `oc create deployment web --image=registry.access.redhat.com/ubi9/httpd-24`, `oc expose deployment web --port=8080` and `oc expose service web`.
- **Annotate the Route:** `oc annotate route web haproxy.router.openshift.io/timeout=60s`, then run it again without `--overwrite` and with a new value to see the error.
- **Record a change:** change the image tag with `oc set image`, add `kubernetes.io/change-cause`, and read `oc rollout history deployment/web`.
- **Ask for a cert:** annotate the Service with `service.beta.openshift.io/serving-cert-secret-name=web-tls` and watch `oc get secret web-tls` appear.

---

## 12. Key Takeaways

- `oc annotate TYPE NAME key=value` adds an annotation, `--overwrite` changes one and `key-` removes one.
- Annotations hold information for tools and people; you cannot select on them.
- The router, the service CA operator and rollout history all read annotations to change behaviour.
- Put each annotation on the object its reader watches, such as the Route for router settings.
- Live changes are temporary until the annotation is committed to the manifest in Git.
- Next up is **oc patch**, which changes any field of a live object, not just its metadata, in one precise command.
