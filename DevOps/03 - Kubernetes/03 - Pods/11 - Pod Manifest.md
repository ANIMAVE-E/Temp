# Pod Manifest

*Kubernetes › Pods*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-pod-manifest

Advik was a Java developer at a payroll software company in Chennai. The company was moving its services onto Kubernetes, and Advik was asked to get the payroll API running as a pod on the staging cluster. It sounded like a small job. The month end payroll run for 120 client companies, around 40,000 employees, was due the next morning, and the team wanted one last test on staging that evening.

Advik copied a manifest from a blog post and started fixing it. The first attempt failed because a port number in an environment variable was not a string. The second failed on a field name typed with the wrong capital letter. The third created a pod that sat in `ImagePullBackOff` because the image tag was wrong. Fourteen attempts and 90 minutes later the pod finally ran, and the test started an hour late. The YAML was never hard. Advik simply did not know what each field meant or how to check a manifest before sending it.

![Map of this topic. At the top is Pod Manifest. Below it are six parts: the top level fields, the four every object has: apiVersion, kind, metadata and spec. metadata, name, labels and annotations. containers, image, ports and env. Probes and volumes, health and storage. Checking a manifest, with explain and dry run. And interview questions, what they really ask.](../images/kubernetes-pod-manifest/1796028304017-433314276.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Pod Manifest Is

> 💡 **In one line**
> 
> A pod manifest is a YAML (or JSON) document that describes the pod you want, its name, labels and containers, which you send to the Kubernetes API server so the cluster can create it and keep reporting its actual state.

Kubernetes is declarative. You do not tell it "start this container". You describe the desired object and hand it to the API server with `kubectl apply`. The manifest is that description. The cluster then adds a `status` section of its own that tells you what actually happened.

In real projects you rarely create bare pods. Deployments, Jobs and StatefulSets create pods for you. But every one of them contains a pod template that uses exactly the same fields you learn here, so reading a pod manifest fluently pays off everywhere.

---

## 2. The Four Top Level Fields

Every Kubernetes object starts with the same four fields. Get these right and the API server at least knows what you are talking about.

![Structure of a pod manifest from top to bottom. At the top, in black, the pod manifest, one YAML document. It has three children: apiVersion and kind, which are v1 and Pod. metadata, with name and labels. And spec, what you want running, highlighted in yellow. spec has three children: containers, one or more and required, also yellow. volumes, storage for the pod. And pod settings, restartPolicy and more. containers leads to the settings of each container: image, ports, env and probes.](../images/kubernetes-pod-manifest/1796028305411-380886282.png)

*Most of what you write lives under spec.containers.*

| Field | Value for a pod | Who writes it | What it means |
|---|---|---|---|
| apiVersion | v1 | You | Pods belong to the core API group, so there is no group prefix |
| kind | Pod | You | The type of object; it is case sensitive |
| metadata | name, namespace, labels, annotations | You, plus some fields added by the cluster | Identity and tags for the object |
| spec | containers, volumes, restartPolicy and more | You | The desired state |
| status | phase, conditions, podIP | The cluster only | The actual state; never put it in your file |

---

## 3. metadata: Naming and Tagging the Pod

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: payroll-api
  namespace: payroll
  labels:
    app: payroll-api
    tier: backend
    env: staging
  annotations:
    team.example.com/owner: payroll-platform
spec:
  containers:
    - name: app
      image: nginx:1.27
```

*The smallest useful pod, with proper metadata.*

- **name:** must be unique among pods in the namespace, lowercase letters, digits, dashes and dots only. `Payroll_API` is rejected.
- **namespace:** optional. If you leave it out, the pod goes to the namespace in your current kubectl context, usually `default`.
- **labels:** short key value pairs that Services, Deployments and `kubectl get -l` use to find pods. The next topic is all about them.
- **annotations:** longer notes for tools and humans, such as an owner team or a build link. Nothing selects pods by annotation.

---

## 4. spec.containers: The Part That Runs

`containers` is a list, so each entry starts with a dash. A pod needs at least one. These are the fields almost every container uses.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: payroll-api
  labels:
    app: payroll-api
spec:
  containers:
    - name: app
      image: registry.example.com/payroll/payroll-api:2.4.1
      imagePullPolicy: IfNotPresent
      args: ["--spring.profiles.active=staging"]
      ports:
        - name: http
          containerPort: 8080
      env:
        - name: SERVER_PORT
          value: "8080"
        - name: DB_HOST
          value: payroll-db.payroll.svc.cluster.local
      resources:
        requests:
          cpu: 250m
          memory: 512Mi
        limits:
          memory: 768Mi
```

*One container with an image, arguments, a named port, environment variables and resources.*

| Field | What it does | Watch out for |
|---|---|---|
| name | Identifies the container inside the pod | Needed for kubectl logs -c and exec -c |
| image | Registry, repository and tag to pull | Avoid latest; pin a real version |
| command / args | Override the image ENTRYPOINT / CMD | command replaces ENTRYPOINT, args replaces CMD |
| ports.containerPort | Documents the port the app listens on | It does not open or publish anything by itself |
| env | Sets environment variables | Every value is a string, so quote numbers and true |
| resources | Requests for scheduling, limits for enforcement | Missing requests make scheduling guesswork |

The env row is the one that cost Advik the first attempt. YAML reads `8080` without quotes as a number, and the API server refuses it:

```plaintext
Error from server (BadRequest): error when creating "pod.yaml": Pod in version "v1" cannot be handled as a Pod: json: cannot unmarshal number into Go struct field EnvVar.spec.containers.env.value of type string
```

---

## 5. Probes, Volumes and Pod Level Settings

A production ready manifest adds health checks, scratch storage and a few safety settings. Here is the full manifest Advik ended up with.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: payroll-api
  namespace: payroll
  labels:
    app: payroll-api
    env: staging
spec:
  restartPolicy: Always
  securityContext:
    runAsNonRoot: true
    runAsUser: 10001
  containers:
    - name: app
      image: registry.example.com/payroll/payroll-api:2.4.1
      ports:
        - name: http
          containerPort: 8080
      env:
        - name: SERVER_PORT
          value: "8080"
      resources:
        requests:
          cpu: 250m
          memory: 512Mi
        limits:
          memory: 768Mi
      readinessProbe:
        httpGet:
          path: /actuator/health/readiness
          port: http
        periodSeconds: 10
      livenessProbe:
        httpGet:
          path: /actuator/health/liveness
          port: http
        initialDelaySeconds: 30
        periodSeconds: 15
      securityContext:
        allowPrivilegeEscalation: false
      volumeMounts:
        - name: tmp
          mountPath: /tmp
  volumes:
    - name: tmp
      emptyDir: {}
```

*A complete pod manifest. Probes can refer to the named port http instead of repeating 8080.*

- **readinessProbe:** while it fails, the pod is removed from Service endpoints and gets no traffic.
- **livenessProbe:** when it keeps failing, the kubelet restarts the container.
- **volumes and volumeMounts:** a volume is declared once at pod level, then each container mounts it by name at a path. `emptyDir` lives as long as the pod does.
- **securityContext:** can be set for the whole pod and per container. Running as a non root user is a sensible default.
- **restartPolicy:** Always, OnFailure or Never, and it applies to every container in the pod.

> **Note**
> 
> Indentation is meaning in YAML. Advik's fourth failure came from `containers` indented under `metadata` instead of `spec`. Use two spaces, never tabs, and let your editor show indentation guides.

---

## 6. Checking a Manifest Before It Bites

You do not need to memorise every field. kubectl can document, generate and test manifests for you.

#### Look up any field

```bash
kubectl explain pod.spec.containers.env | head -11
```

*explain reads the schema from your own cluster, so it matches your Kubernetes version.*

```plaintext
KIND:       Pod
VERSION:    v1

FIELD: env <[]EnvVar>

DESCRIPTION:
    List of environment variables to set in the container. Cannot be updated.
    EnvVar represents an environment variable present in a Container.

FIELDS:
  name	<string> -required-
```

#### Generate a starting point

```bash
kubectl run payroll-api --image=nginx:1.27 --port=8080 --dry-run=client -o yaml > pod.yaml
```

```plaintext
apiVersion: v1
kind: Pod
metadata:
  labels:
    run: payroll-api
  name: payroll-api
spec:
  containers:
  - image: nginx:1.27
    name: payroll-api
    ports:
    - containerPort: 8080
    resources: {}
  dnsPolicy: ClusterFirst
  restartPolicy: Always
status: {}
```

Older kubectl versions also print `creationTimestamp: null` under metadata. You can delete the empty `status` and `resources` lines and fill in the rest.

#### Test against the real API server without creating anything

```bash
kubectl apply -f pod.yaml --dry-run=server
kubectl diff -f pod.yaml
```

*A server dry run goes through schema checks and admission, but nothing is stored. diff shows what would change on an existing object.*

```plaintext
pod/payroll-api created (server dry run)
```

A typo like `imagePullpolicy` is caught here, because current kubectl uses strict field validation by default:

```plaintext
Error from server (BadRequest): error when creating "pod.yaml": Pod in version "v1" cannot be handled as a Pod: strict decoding error: unknown field "spec.containers[0].imagePullpolicy"
```

Once the manifest passes, this is what happens to it inside the cluster.

![Path of a manifest in two rows. Top row: kubectl apply sends the YAML. The API server checks the schema, highlighted in yellow. Defaults and admission fill gaps such as dnsPolicy and the service account and run admission checks. Bottom row: etcd stores the object. The scheduler sets nodeName. Finally the kubelet runs the pod and writes the status back, shown in black.](../images/kubernetes-pod-manifest/1796028306924-85808527.png)

*Your file is only the start. The cluster adds defaults, a node and a status.*

Run `kubectl get pod payroll-api -o yaml` after it starts and you will see many fields you never wrote, such as `nodeName`, `uid`, `terminationGracePeriodSeconds: 30` and the whole `status` block. Those are defaults and cluster state, not mistakes.

---

## 7. Advik's Deploy, Replayed Properly

1. **Generate:** `kubectl run --dry-run=client -o yaml` gives a valid skeleton with correct indentation.
2. **Fill in:** add labels, the real image tag, named ports, quoted env values and resources.
3. **Look up, not guess:** `kubectl explain pod.spec.containers.readinessProbe` for any field that is unclear.
4. **Lint locally:** `kubeconform -strict pod.yaml` catches typos and wrong types without a cluster.
5. **Server dry run:** `kubectl apply -f pod.yaml --dry-run=server` confirms the cluster accepts it.
6. **Apply and watch:** `kubectl apply -f pod.yaml` then `kubectl get pod payroll-api -w` until it is Running and Ready.

> 💡 **What changed**
> 
> The next service Advik moved, the payslip PDF generator, took ten minutes from blank file to a Ready pod. Every error that once needed a full round trip to the cluster was now caught by explain, kubeconform or a server dry run, and the team added kubeconform to the CI pipeline so no broken manifest reached staging again.

---

## 8. Common Myths

**✅ Pros**

- Reality: containerPort is informational; Services and network policies decide real access.
- Reality: the cluster writes status; anything you put there is ignored.
- Reality: Deployments use the same pod fields inside spec.template, so this knowledge carries over.
- Reality: kubectl explain and dry runs make memorising fields unnecessary.

**❌ Cons**

- Myth: listing a containerPort opens that port to the outside world.
- Myth: you can set a pod's status in the manifest.
- Myth: pod manifests are useless because nobody creates bare pods.
- Myth: you need to know every field by heart to write manifests.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Unquoted numbers or true in env | API server rejects the pod | Quote every env value |
| Tabs or wrong indentation | Fields land under the wrong parent | Two spaces, editor guides, a linter |
| Using the latest tag | Different nodes run different code | Pin a version or an image digest |
| Copying status from kubectl get -o yaml | Noise and stale fields in your repo | Keep only the fields you mean to set |
| Editing a running pod's spec | Most fields cannot be updated in place | Delete and recreate, or use a Deployment |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What are the top level fields of a manifest? | apiVersion, kind, metadata, spec, plus status written by the cluster |
| Difference between command and args? | command overrides ENTRYPOINT, args overrides CMD |
| Does containerPort expose the app? | No, it documents the port; a Service routes traffic |
| Readiness versus liveness probe? | Readiness controls traffic, liveness triggers restarts |
| How do you validate a manifest? | kubeconform or a linter, kubectl apply --dry-run=server, kubectl diff |

#### A weak answer and a strong one

> A pod manifest is a YAML file where we write the container image, and then we apply it with kubectl.

> It is a declarative description of a pod with apiVersion v1, kind Pod, metadata for name and labels, and a spec whose containers list sets the image, ports, env, resources and probes. The cluster adds defaults and a status section. Before applying I check it with kubeconform and a server side dry run, which catches things like an unquoted number in an env value.

The strong answer names the structure, separates desired state from status and shows a real habit for catching errors early.

---

## 11. Try This Today

Use any free local cluster, such as kind, minikube or the one built into Docker Desktop.

- **Generate:** `kubectl run demo --image=nginx:1.27 --port=80 --dry-run=client -o yaml > demo.yaml`.
- **Extend:** add a label, a quoted env value, CPU and memory requests and an httpGet readinessProbe on path / and port 80.
- **Break it on purpose:** remove the quotes from a numeric env value and run `kubectl apply -f demo.yaml --dry-run=server` to read the error.
- **Apply it:** `kubectl apply -f demo.yaml`, then compare your file with `kubectl get pod demo -o yaml` and list the fields the cluster added.
- **Clean up:** `kubectl delete -f demo.yaml`.

---

## 12. Key Takeaways

- Every manifest has apiVersion, kind, metadata and spec; status is written only by the cluster.
- spec.containers is a required list holding image, ports, env, resources and probes.
- Env values are strings, indentation is meaning, and containerPort exposes nothing by itself.
- kubectl explain, kubectl run --dry-run=client and kubectl apply --dry-run=server replace guesswork.
- Deployments and Jobs reuse the same pod fields, so this structure is worth learning well.
- Next up is **Labels**, which shows how the small key value pairs in metadata let Services, Deployments and kubectl find exactly the pods you mean.
