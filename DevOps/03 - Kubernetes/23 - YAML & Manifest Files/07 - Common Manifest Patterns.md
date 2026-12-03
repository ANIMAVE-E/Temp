# Common Manifest Patterns

*Kubernetes › YAML & Manifest Files*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-common-manifest-patterns

Samar joined a B2B invoicing SaaS company in Chennai as its second DevOps engineer. The platform had 14 microservices on Amazon EKS, and every one of them had manifests copied from whichever service the developer opened first. Some used the label `app`, some `service`, some `app.kubernetes.io/name`. Configuration was baked into images in five services and passed as env vars in the rest.

The cost showed up on a Tuesday. A developer created the new `invoice-pdf` service by copying the payments manifests and changing names. The Service selector still said `app: payments`. For 35 minutes, requests for PDFs went to payment Pods, which answered with 404. About 2,300 invoices failed to generate for 140 customers, and support spent the afternoon on apology emails. Nothing was wrong with Kubernetes. The manifests just had no shared shape.

Samar's fix was not a new tool. It was a small set of patterns that every service follows. This lesson walks through the patterns real teams reuse every day, and why each one exists.

![Map of this topic. A black header node named Common Manifest Patterns points to six parts. The web service trio, Deployment, Service and Ingress. Init and sidecar, helpers inside the Pod. Files and labels, one folder per service. Pattern catalogue, stateful, batch and autoscaling. Config injection, ConfigMap and Secret. And interview questions, what they really ask.](../images/kubernetes-common-manifest-patterns/1796031311271-485661963.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Manifest Pattern Is

> 💡 **In one line**
> 
> A manifest pattern is a repeatable combination of Kubernetes objects and fields, such as Deployment plus Service plus Ingress, that solves a common need in the same proven way every time.

Kubernetes gives you dozens of object kinds, but most applications need the same few combinations. A web API needs Pods, a stable address and a way in from outside. A database needs stable names and its own disk. A nightly report needs something that runs and stops. Once you recognise these shapes, writing manifests turns into filling in a known skeleton instead of designing from zero.

Patterns also make review faster. A reviewer who knows the trio checks three things in seconds: do the labels line up, do the ports line up, and is there a readiness probe. Anything that does not fit the pattern stands out.

---

## 2. Pattern 1: The Web Service Trio

This is the most common shape in any cluster. A **Deployment** runs the Pods, a **Service** gives them one stable name and IP, and an **Ingress** routes outside HTTP traffic to that Service. All three live in one file separated by `---` lines.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: invoice-pdf
  labels:
    app.kubernetes.io/name: invoice-pdf
    app.kubernetes.io/part-of: billing
spec:
  replicas: 3
  selector:
    matchLabels:
      app.kubernetes.io/name: invoice-pdf
  template:
    metadata:
      labels:
        app.kubernetes.io/name: invoice-pdf
        app.kubernetes.io/part-of: billing
    spec:
      containers:
        - name: app
          image: registry.example.in/invoice-pdf:1.0.3
          ports:
            - name: http
              containerPort: 8080
          readinessProbe:
            httpGet:
              path: /healthz
              port: http
---
apiVersion: v1
kind: Service
metadata:
  name: invoice-pdf
spec:
  selector:
    app.kubernetes.io/name: invoice-pdf
  ports:
    - name: http
      port: 80
      targetPort: http
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: invoice-pdf
  annotations:
    alb.ingress.kubernetes.io/scheme: internet-facing
    alb.ingress.kubernetes.io/target-type: ip
spec:
  ingressClassName: alb
  rules:
    - host: invoices.example.in
      http:
        paths:
          - path: /pdf
            pathType: Prefix
            backend:
              service:
                name: invoice-pdf
                port:
                  name: http
```

*invoice-pdf.yaml: three objects, one file. The ingress class here is the AWS Load Balancer Controller used on Samar's EKS cluster.*

Three things must agree, and they are where most bugs hide:

- **Label handshake:** the Deployment `selector`, the template labels and the Service `selector` all use `app.kubernetes.io/name: invoice-pdf`. The copied `app: payments` broke exactly this.
- **Port chain:** the Ingress sends to Service port `http`, the Service forwards to `targetPort: http`, and that name maps to `containerPort: 8080`. Named ports mean you change the number in one place.
- **Readiness:** the Service only sends traffic to Pods whose readiness probe passes, so a slow starting Pod does not receive requests early.

![Request path through the web service trio, in two rows. First row: a browser calls invoices.example.in. The Ingress applies host and path rules. The Service invoice-pdf, in yellow, selects Pods by the name label. Second row: the EndpointSlice, in yellow, lists the IPs of matching Pods. The final black node is the ready Pods on port 8080.](../images/kubernetes-common-manifest-patterns/1796031311999-267106758.png)

*The Service never talks to the Deployment. It only finds Pods whose labels match its selector.*

After applying, check that the Service really found Pods. On Samar's cluster the output looked like this; your IPs will differ.

```bash
kubectl apply -f invoice-pdf.yaml
kubectl get endpointslices -l kubernetes.io/service-name=invoice-pdf
```

```plaintext
deployment.apps/invoice-pdf created
service/invoice-pdf created
ingress.networking.k8s.io/invoice-pdf created
NAME                ADDRESSTYPE   PORTS   ENDPOINTS                               AGE
invoice-pdf-7x2kq   IPv4          8080    10.0.42.17,10.0.43.201,10.0.44.88       41s
```

If `ENDPOINTS` shows `<unset>`, the selector matches no ready Pods. That one line would have caught the Tuesday incident before a single customer noticed.

> **Note**
> 
> Ingress is stable and widely used, but the community ingress-nginx controller stopped receiving updates in 2026, and many new clusters use the Gateway API with an HTTPRoute for the same job. The trio pattern stays the same: workload, Service, and a routing object in front.

---

## 3. Pattern 2: Files, Folders and Recommended Labels

Samar's second rule was about where manifests live. One folder per service, one file per concern, and the same labels everywhere.

```plaintext
k8s/
  invoice-pdf/
    deployment-service-ingress.yaml
    config.yaml
    hpa-pdb.yaml
  payments/
    deployment-service-ingress.yaml
    config.yaml
    hpa-pdb.yaml
```

*A layout like this lets `kubectl apply -f k8s/invoice-pdf/` apply one whole service.*

Kubernetes documents a set of recommended labels. Tools like dashboards and Helm understand them, and using them in every service makes selectors predictable.

| Label | Example value | What it tells you |
|---|---|---|
| app.kubernetes.io/name | invoice-pdf | The application name, used in selectors |
| app.kubernetes.io/instance | invoice-pdf-prod | Which installation of the app |
| app.kubernetes.io/version | 1.0.3 | The app version running |
| app.kubernetes.io/component | api | The role inside the architecture |
| app.kubernetes.io/part-of | billing | The larger system it belongs to |
| app.kubernetes.io/managed-by | Helm | The tool that manages the object |

Keep selectors small and stable, usually just the name label. Never put `version` in a Deployment selector, because selectors are immutable and the version changes on every release.

---

## 4. Pattern 3: Config Injection with ConfigMap and Secret

The same image should run in staging and production. Only the configuration changes. The pattern is: plain settings in a ConfigMap, passwords and tokens in a Secret, and the Pod pulls both in.

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: invoice-pdf-config
data:
  LOG_LEVEL: info
  PDF_TIMEOUT_SECONDS: "20"
  fonts.conf: |
    default_font=NotoSans
    rupee_symbol=true
---
apiVersion: v1
kind: Pod
metadata:
  name: invoice-pdf-config-demo
spec:
  containers:
    - name: app
      image: registry.example.in/invoice-pdf:1.0.3
      envFrom:
        - configMapRef:
            name: invoice-pdf-config
      env:
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: invoice-pdf-db
              key: password
      volumeMounts:
        - name: config
          mountPath: /etc/invoice-pdf
          readOnly: true
  volumes:
    - name: config
      configMap:
        name: invoice-pdf-config
        items:
          - key: fonts.conf
            path: fonts.conf
```

*`envFrom` turns every key into an environment variable. `secretKeyRef` pulls one value from a Secret. The volume mounts one key as a file.*

| Method | Best for | Updates when the ConfigMap changes? |
|---|---|---|
| envFrom or env | Simple key value settings | No, only when the Pod restarts |
| Mounted volume | Whole config files like fonts.conf | Yes, after a short delay, unless mounted with subPath |
| secretKeyRef | Single secret values like a DB password | No, only when the Pod restarts |

Inside a Deployment, this same `envFrom` and volume block sits under `spec.template.spec`. Remember the previous topic: changing ConfigMap data does not change the template, so plan a `kubectl rollout restart` or a hash based name when values must take effect.

---

## 5. Pattern 4: Init Containers and Sidecars

Sometimes the app needs a helper in the same Pod. Two patterns cover nearly every case.

- **Init container:** runs to completion before the app starts. Typical jobs are waiting for a database, running a migration or downloading a file.
- **Sidecar:** runs alongside the app for its whole life, for example a log shipper or a proxy. Since Kubernetes 1.33 native sidecars are stable: an init container with `restartPolicy: Always` starts before the app and keeps running.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: invoice-pdf-helpers-demo
spec:
  initContainers:
    - name: wait-for-db
      image: busybox:1.37
      command: ["sh", "-c", "until nc -z postgres 5432; do echo waiting for db; sleep 2; done"]
    - name: log-shipper
      image: fluent/fluent-bit:3.2
      restartPolicy: Always
      volumeMounts:
        - name: logs
          mountPath: /var/log/app
  containers:
    - name: app
      image: registry.example.in/invoice-pdf:1.0.3
      volumeMounts:
        - name: logs
          mountPath: /var/log/app
  volumes:
    - name: logs
      emptyDir: {}
```

*`wait-for-db` blocks until Postgres answers on port 5432. `log-shipper` is a native sidecar sharing an emptyDir volume with the app.*

![Pod startup with helpers, in two rows. First row: the init container wait-for-db runs, then exits. The sidecar starts, in yellow, a log shipper that stays up. The app starts and reads its config from the ConfigMap and Secret. Second row: the app serves traffic while the sidecar ships its logs. The final black node shows shutdown order: the app stops first, then the sidecar.](../images/kubernetes-common-manifest-patterns/1796031312748-293654853.png)

*Native sidecars start before the app and stop after it, so no log lines are lost.*

Before native sidecars, teams put the log shipper in `containers`. That works for Deployments, but in a Job the Pod never finishes because the sidecar never exits. Native sidecars solve that, since the Job completes when the main container exits.

---

## 6. The Pattern Catalogue

Most workloads fit one row of this table. Samar printed it and pinned it in the team channel.

| Need | Objects in the pattern | Key fields to get right |
|---|---|---|
| Stateless web API | Deployment, Service, Ingress, HPA, PDB | Label handshake, readiness probe, requests |
| Database or queue | StatefulSet, headless Service, volumeClaimTemplates | serviceName, storage size, clusterIP: None |
| Agent on every node | DaemonSet | tolerations, hostPath only when needed |
| One off task | Job | restartPolicy Never or OnFailure, backoffLimit |
| Scheduled task | CronJob | schedule, timeZone, concurrencyPolicy |
| Internal only service | Deployment, ClusterIP Service | No Ingress at all |

#### Autoscaling and disruption budget

Every stateless API in Samar's catalogue also gets an HPA and a PodDisruptionBudget. The HPA adds Pods under load, and the PDB stops node drains from taking down too many at once.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: invoice-pdf
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: invoice-pdf
  minReplicas: 3
  maxReplicas: 12
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
---
apiVersion: policy/v1
kind: PodDisruptionBudget
metadata:
  name: invoice-pdf
spec:
  minAvailable: 2
  selector:
    matchLabels:
      app.kubernetes.io/name: invoice-pdf
```

*hpa-pdb.yaml: scale between 3 and 12 Pods at 70% average CPU, and always keep at least 2 Pods during voluntary disruptions.*

The HPA needs the metrics server and CPU `requests` on the container, because utilisation is measured against the request. Without requests the HPA reports `<unknown>` and never scales.

---

## 7. Samar's Fix, Step by Step

Over two weeks Samar moved all 14 services to the same shape. The next new service, `gst-export`, went from empty folder to production in 40 minutes.

1. **Pick the pattern:** gst-export is a stateless web API, so it gets the trio plus HPA and PDB.
2. **Copy the skeleton folder:** three files, with names and labels replaced in one search and replace on `invoice-pdf`.
3. **Check the handshake:** `grep -rn 'app.kubernetes.io/name' k8s/gst-export/` must show the same value in every selector and label.
4. **Validate offline:** `kubeconform -strict -summary k8s/gst-export/` in the pipeline catches typos and wrong fields.
5. **Preview against the cluster:** `kubectl diff -f k8s/gst-export/` shows exactly what will be created.
6. **Apply and verify:** apply the folder, then confirm the EndpointSlice lists ready Pod IPs before sharing the URL.

> 💡 **Why it worked**
> 
> The copied payments selector was not a Kubernetes problem but a consistency problem. When every service uses the same labels, the same ports and the same file layout, a wrong value looks wrong at first glance, and a simple grep or EndpointSlice check catches it before customers do.

---

## 8. Common Myths

**✅ Pros**

- Reality: a Service finds Pods only by label selector; it has no link to the Deployment.
- Reality: one file with --- separators is normal and keeps a service's objects together.
- Reality: env values from a ConfigMap stay the same until the Pod restarts.
- Reality: native sidecars are a stable feature, declared as init containers with restartPolicy Always.

**❌ Cons**

- Myth: a Service points at a Deployment by its name.
- Myth: every object must live in its own separate file.
- Myth: editing a ConfigMap updates env vars in running Pods.
- Myth: sidecars are just a naming convention with no real support.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Copying manifests and missing one selector | Traffic goes to the wrong Pods or none | Use one name label and grep it before applying |
| Putting version in the selector | Next release cannot change the immutable selector | Keep selectors to the name label only |
| Baking config into the image | A new build for every config change | Use ConfigMaps and Secrets |
| Hard coding port numbers everywhere | One change breaks the chain silently | Use named ports from container to Ingress |
| HPA without CPU requests | Targets show unknown and nothing scales | Set requests on every container |
| Log shipper as a normal container in a Job | The Job never completes | Use a native sidecar |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| How does a Service find its Pods? | Label selector, EndpointSlices with ready Pod IPs, no link to the Deployment |
| Name a typical pattern for a web app | Deployment, Service, Ingress or Gateway, plus HPA and PDB |
| ConfigMap as env or as volume? | Env for simple values, volume for files; only volumes refresh without restart |
| What is a native sidecar? | Init container with restartPolicy Always, starts first, stops after the app |
| How do you stop a bad selector reaching prod? | Consistent labels, kubeconform in CI, kubectl diff, check EndpointSlices |

#### A weak answer and a strong one

> For a web app I write a Deployment and a Service and then expose it.

> For a stateless API I use the trio: a Deployment, a ClusterIP Service selecting on app.kubernetes.io/name, and an Ingress or HTTPRoute in front, with named ports so the chain stays consistent. I add an HPA, which needs CPU requests, and a PDB so drains keep at least two Pods. Config comes from a ConfigMap and Secret. After applying I check the EndpointSlice, because an empty one means the selector matches nothing, which is exactly how we once sent PDF traffic to payment Pods.

The strong answer lists the objects, explains how they connect, adds the operational pieces and ends with a real check and a real failure.

---

## 11. Try This Today

About 30 minutes on a free kind or minikube cluster.

- **Write the trio:** copy the invoice-pdf file, use the public image `nginx:1.27`, set `containerPort: 80`, change the probe path to `/`, and drop the Ingress if your cluster has no controller.
- **Break the handshake:** change the Service selector to `payments`, apply, and run `kubectl get endpointslices -l kubernetes.io/service-name=invoice-pdf`.
- **Fix it:** restore the selector and watch the Pod IPs appear.
- **Add config:** create the ConfigMap, add `envFrom` to the Deployment template, and check with `kubectl exec deploy/invoice-pdf -- env | grep LOG_LEVEL`.
- **Validate:** install kubeconform and run `kubeconform -strict -summary` on your folder.

---

## 12. Key Takeaways

- Most workloads fit a small set of patterns; learn the shapes and fill in the names.
- The web service trio depends on one label handshake and one named port chain.
- Use the recommended app.kubernetes.io labels and keep selectors to the name label.
- Inject config with ConfigMaps and Secrets; env values only change after a restart.
- Init containers prepare the Pod; native sidecars run beside the app and stop after it.
- Next up is **Best Practices**, which turns these patterns into production ready manifests with resources, probes, security and safe rollouts.
