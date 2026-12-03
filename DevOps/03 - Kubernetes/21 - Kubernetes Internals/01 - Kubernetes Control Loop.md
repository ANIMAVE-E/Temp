# Kubernetes Control Loop

*Kubernetes › Kubernetes Internals*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/kubernetes-kubernetes-control-loop

Saanvi was a platform engineer at a quick commerce startup in Pune. One Tuesday evening a new build of `notify-worker`, the service that sends order SMS, went out with a bug. Every order update triggered the same SMS again and again. Customers in Pune and Nashik started getting eight copies of "Your order is out for delivery", and the SMS gateway bill was climbing by about ₹1,500 a minute.

Saanvi did what felt natural. Find the three worker pods and delete them. `kubectl delete pod` returned instantly, and for a few seconds everything looked calm. Then `kubectl get pods` showed three brand new pods with fresh names, already running, already sending SMS. Saanvi deleted them again. And again. Seven rounds and 18 minutes later, about 1.1 lakh duplicate messages had gone out and the bill stood near ₹27,000.

Nothing was broken in Kubernetes. It was doing exactly its job. Saanvi was fighting a **control loop**, and you never win that fight by deleting what the loop creates. You win by changing what the loop is trying to achieve.

![Map of this topic. At the top is a black header node, Kubernetes Control Loop, pointing to a dashed box with six parts in two rows. Top row: yellow, observe, compare, act, the three step cycle; white, where loops live, controllers, scheduler and kubelet; white, a tiny loop in bash, build one yourself. Bottom row: yellow, level triggered, state beats events; white, Saanvi's SMS storm, pods that kept coming back; grey, interview questions, what they really ask.](../images/kubernetes-kubernetes-control-loop/1796029282650-357364359.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Control Loop Is

> 💡 **In one line**
> 
> A control loop is a small program that runs forever, repeatedly observing the current state of some objects, comparing it with the desired state written in their spec, and taking the smallest action that moves the cluster closer to that desired state.

The classic example is the air conditioner in your room. You set 24°C. The unit does not run one command and stop. It keeps reading the room temperature, compares it with 24, and switches the compressor on or off to close the gap. If someone opens the door and hot air comes in, the AC simply notices a bigger gap and works harder.

Kubernetes is built out of dozens of these loops. You never tell Kubernetes "start a pod now". You tell it "I want 3 replicas of this pod", and a loop keeps making that true. When a pod dies, a node fails, or a person deletes something by hand, the loop sees a gap and closes it.

---

## 2. Observe, Compare, Act

Every control loop in Kubernetes follows the same three step cycle.

- **Observe:** read the current state from the API server. Controllers do this with a long running watch, not by polling every second.
- **Compare:** work out the difference between the spec (what you asked for) and what actually exists.
- **Act:** make API calls that reduce the difference: create a pod, delete a pod, update a status field. Then go back to observing.

![A control loop in two rows. Top row from left to right: a black node, desired, spec.replicas is 3. Then observe, 2 Pods running. Then a yellow node, compare, one Pod missing. An arrow goes down to the second row: act, create one Pod. Then observe again, 3 Pods running. Then a yellow node, gap is zero, do nothing and keep watching.](../images/kubernetes-kubernetes-control-loop/1796029283379-204433223.png)

*The loop acts only when there is a gap, and does nothing when there is none.*

Two details matter here. First, a control loop does not talk to other loops directly. Everything goes through the API server, which stores objects in etcd. Second, when the gap is zero the loop does nothing at all. Calm clusters are quiet because the loops have nothing to fix.

---

## 3. Where the Control Loops Live

Most loops run inside one binary, `kube-controller-manager`, on the control plane. A few important ones run elsewhere. This table covers the loops you will meet most often.

| Loop | Runs in | Watches | Acts by |
|---|---|---|---|
| Deployment controller | kube-controller-manager | Deployments | Creating and scaling ReplicaSets |
| ReplicaSet controller | kube-controller-manager | ReplicaSets and Pods | Creating or deleting Pods to match replicas |
| Node lifecycle controller | kube-controller-manager | Node heartbeats (Leases) | Marking nodes NotReady, adding taints, evicting Pods |
| Job controller | kube-controller-manager | Jobs and their Pods | Starting Pods until completions are reached |
| EndpointSlice controller | kube-controller-manager | Services and Pods | Listing ready Pod IPs behind each Service |
| Scheduler | kube-scheduler | Pods with no node | Binding each Pod to a node |
| Kubelet | Every node | Pods bound to its node | Starting and restarting containers through the runtime |

Each loop owns a narrow job. The ReplicaSet controller knows nothing about nodes. The scheduler never creates pods. The kubelet only cares about pods assigned to its own node.

---

## 4. Level Triggered, Not Edge Triggered

Engineers coming from event driven systems expect this: "a pod was deleted" is an event, so a handler runs once and creates a replacement. If the event is lost, the replacement never happens. That design is called **edge triggered**, because it reacts to the moment something changes.

Kubernetes controllers are **level triggered**. Watch events are treated as a hint that something *may* need attention. The controller then looks at the full current state of that object and decides what to do. If a controller restarts and misses ten events, it just lists everything again, sees the current level, and fixes whatever gap exists right now.

> 💡 **Why this matters on call**
> 
> A level triggered system heals itself after crashes, network blips and missed messages, because it never depends on remembering history. The flip side is the one Saanvi met: anything you change by hand that disagrees with the spec will be undone, because the loop only cares about the gap between spec and reality.

---

## 5. Watching a Loop Fight Back

Here is the exact sequence Saanvi saw, which you can reproduce on any cluster. The Deployment asks for three replicas.

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: notify-worker
  namespace: notifications
spec:
  replicas: 3
  selector:
    matchLabels:
      app: notify-worker
  template:
    metadata:
      labels:
        app: notify-worker
    spec:
      containers:
        - name: worker
          image: registry.example.in/notify-worker:2.14.0
          resources:
            requests:
              cpu: 200m
              memory: 256Mi
```

*`spec.replicas: 3` is the desired state. The loops will keep exactly three matching pods alive.*

In one terminal, watch the pods. In another, delete one.

```bash
kubectl get pods -n notifications -l app=notify-worker -w
kubectl delete pod notify-worker-6c9f7d8b5-2xkqp -n notifications
```

*`-w` streams changes as they happen, so you see the loop react live.*

On a small managed cluster the watch output looks like this; names and timings will differ on yours.

```plaintext
NAME                            READY   STATUS              RESTARTS   AGE
notify-worker-6c9f7d8b5-2xkqp   1/1     Running             0          3h2m
notify-worker-6c9f7d8b5-9hd4w   1/1     Running             0          3h2m
notify-worker-6c9f7d8b5-tq7lm   1/1     Running             0          3h2m
notify-worker-6c9f7d8b5-2xkqp   1/1     Terminating         0          3h2m
notify-worker-6c9f7d8b5-r7m4z   0/1     Pending             0          0s
notify-worker-6c9f7d8b5-r7m4z   0/1     ContainerCreating   0          0s
notify-worker-6c9f7d8b5-r7m4z   1/1     Running             0          2s
```

The replacement appeared before the old pod even finished terminating. To see which loop did it, look at the ReplicaSet's events.

```bash
kubectl describe rs notify-worker-6c9f7d8b5 -n notifications | tail -4
```

```plaintext
Events:
  Type    Reason            Age   From                   Message
  ----    ------            ----  ----                   -------
  Normal  SuccessfulCreate  14s   replicaset-controller  Created pod: notify-worker-6c9f7d8b5-r7m4z
```

The `From` column names the loop: `replicaset-controller`. It observed two running pods against a desired three and created one. Deleting pods by hand is a test of the loop, not a way to stop a workload.

---

## 6. One kubectl apply, Many Loops

A single `kubectl apply` of a Deployment does not run a script that creates everything. It writes one object to the API server. After that, a chain of separate loops each notices something new that it owns and does its small part.

![Chain of loops after one apply, in two rows. Top row from left to right: kubectl apply saves the spec. Then a yellow node, the Deployment controller, which makes a ReplicaSet. Then a yellow node, the ReplicaSet controller, which makes 3 Pods. An arrow goes down to the second row: the scheduler, which picks a node. Then the kubelet, which starts containers. Then a black node, the EndpointSlice controller, which sends traffic to ready Pods.](../images/kubernetes-kubernetes-control-loop/1796029284069-903399292.png)

*Each loop reacts to objects written by the loop before it. Nobody coordinates them directly.*

1. The **Deployment controller** sees a Deployment with no matching ReplicaSet and creates one.
2. The **ReplicaSet controller** sees a ReplicaSet wanting 3 pods with 0 existing, and creates 3 Pod objects.
3. The **scheduler** sees pods with an empty `spec.nodeName` and binds each to a node.
4. The **kubelet** on each chosen node sees a pod assigned to it and starts the containers.
5. The **EndpointSlice controller** sees pods turn Ready and adds their IPs behind the Service.

If any step fails, say the scheduler finds no node with enough CPU, the chain simply stops at that point with the pod in `Pending`. The moment capacity appears, the scheduler's loop sees the gap again and continues.

---

## 7. A Tiny Control Loop in Bash

Writing a toy loop is the fastest way to feel the pattern. This script keeps a ConfigMap value correct in every namespace labelled `team=payments`. It observes, compares, acts, sleeps and repeats.

```bash
#!/usr/bin/env bash
set -euo pipefail

desired="on"

while true; do
  for ns in $(kubectl get namespaces -l team=payments -o jsonpath='{.items[*].metadata.name}'); do
    current=$(kubectl get configmap feature-flags -n "$ns" -o jsonpath='{.data.upi_retry}' 2>/dev/null || true)
    if [[ "$current" != "$desired" ]]; then
      kubectl create configmap feature-flags -n "$ns" \
        --from-literal=upi_retry="$desired" \
        --dry-run=client -o yaml | kubectl apply -f -
      echo "$(date +%T) fixed $ns: '${current}' -> '${desired}'"
    fi
  done
  sleep 10
done
```

*The `--dry-run=client -o yaml | kubectl apply -f -` trick creates the ConfigMap if missing and updates it if wrong.*

Run it against a kind cluster with two payments namespaces, one empty and one where someone set the flag to `off`. The first pass prints something like this:

```plaintext
configmap/feature-flags created
10:42:01 fixed payments-prod: '' -> 'on'
configmap/feature-flags configured
10:42:02 fixed payments-staging: 'off' -> 'on'
```

Every pass after that prints nothing, because the gap is zero. Edit the ConfigMap by hand and within 10 seconds the script puts it back. Real controllers do the same thing with watches, caches and work queues instead of `sleep 10`, which the next topic covers in detail.

---

## 8. Saanvi's SMS Storm, Replayed Properly

Once Saanvi understood the loop, the fix was obvious: change the desired state, not the pods. The next time a bad build went out, the whole thing took under two minutes.

1. **Stop the damage:** `kubectl scale deployment/notify-worker -n notifications --replicas=0`. The ReplicaSet controller now sees 3 pods against a desired 0 and removes them for you.
2. **Confirm:** `kubectl get deploy notify-worker -n notifications` shows `0/0` ready.
3. **Roll back:** `kubectl rollout undo deployment/notify-worker -n notifications` points the Deployment at the previous ReplicaSet with image 2.13.2.
4. **Bring it back:** scale to 3 again, and the loops recreate pods on the old image.
5. **Make it stick:** the team uses Argo CD with self heal, which is one more control loop. They revert the image tag in Git too, or Argo CD would put the bad image back.

```bash
kubectl scale deployment/notify-worker -n notifications --replicas=0
kubectl get deploy notify-worker -n notifications
```

```plaintext
deployment.apps/notify-worker scaled
NAME            READY   UP-TO-DATE   AVAILABLE   AGE
notify-worker   0/0     0            0           41d
```

> **Note**
> 
> Loops stack on top of each other. GitOps tools, the Horizontal Pod Autoscaler and operators are all control loops that write specs for other loops. Before changing anything by hand, ask which loop owns that field, or your change will be quietly undone.

---

## 9. Myths and Mistakes

**✅ Pros**

- Reality: Kubernetes runs many small independent loops, each owning one kind of object.
- Reality: controllers react to watch events but always decide from the current full state.
- Reality: to stop a workload, change its desired state with scale, suspend or delete of the owner.
- Reality: a restarted controller simply relists objects and continues from today's state.

**❌ Cons**

- Myth: there is one master brain in Kubernetes that decides everything.
- Myth: controllers are event handlers, so a missed event means a missed fix.
- Myth: deleting the pods is the fastest way to stop a broken app.
- Myth: if the controller manager crashes, the cluster loses track of what it was doing.

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Deleting pods owned by a ReplicaSet to stop them | New pods appear within seconds | Scale the Deployment to 0 or roll it back |
| Using kubectl edit on a resource managed by GitOps | Argo CD or Flux reverts the change on its next sync | Change the manifest in Git |
| Setting replicas by hand when an HPA owns the Deployment | The HPA overwrites replicas on its next check | Change minReplicas and maxReplicas on the HPA |
| Expecting kubectl apply to wait until pods run | Scripts move on while pods are still Pending | Use kubectl rollout status to wait for the loops |
| Writing a custom loop that reacts only to events | One missed event leaves the system wrong forever | Recheck full state on every pass and on a timer |

---

## 10. Interview Questions on This Topic

Control loops sit under almost every Kubernetes internals question, so interviewers love starting here.

| Question | What a strong answer includes |
|---|---|
| What is a control loop in Kubernetes? | Observe, compare spec with status, act, repeat forever |
| Where do controllers run? | Most in kube-controller-manager; scheduler and kubelet are loops too |
| Level triggered vs edge triggered? | Decide from current state, not from the event, so missed events heal |
| You delete a pod and it comes back. Why? | Its ReplicaSet controller sees fewer pods than replicas and creates one |
| How do loops coordinate? | Only through objects in the API server; no direct calls between controllers |

#### A weak answer and a strong one

> A control loop is something that keeps checking the pods and restarts them if they crash.

> A control loop watches objects through the API server, compares the spec with what actually exists, and makes the smallest change to close the gap, forever. Kubernetes runs many of them: the Deployment and ReplicaSet controllers in kube-controller-manager, the scheduler and the kubelet. They are level triggered, so a missed event is fixed on the next pass. In practice that means you stop a broken workload by scaling it to zero, not by deleting pods, which I learnt during an incident.

The strong answer names real components, explains level triggering and ends with a real on call decision.

---

## 11. Try This Today

This takes about 20 minutes on a laptop with Docker, and it costs nothing.

- **Create a cluster:** install kind and run `kind create cluster --name loops`.
- **Deploy:** `kubectl create deployment web --image=nginx:1.27 --replicas=3`.
- **Fight the loop:** in one terminal run `kubectl get pods -l app=web -w`, in another delete a pod and watch the replacement arrive.
- **Find the loop:** run `kubectl get events --sort-by=.lastTimestamp | tail -5` and spot the `SuccessfulCreate` event.
- **Win properly:** run `kubectl scale deployment/web --replicas=0` and see the pods go away for good.
- **Bonus:** run the bash loop from section 7 against two labelled namespaces and edit the ConfigMap by hand.

---

## 12. Key Takeaways

- A control loop observes current state, compares it with the spec, and acts to close the gap, forever.
- Kubernetes is many small loops: controllers in kube-controller-manager, the scheduler and the kubelet.
- Loops talk only through objects in the API server, never to each other directly.
- Controllers are level triggered, so they heal after crashes and missed events.
- To stop or change a workload, change its desired state; never fight a loop by deleting what it creates.
- Next up is **Reconciliation**, which opens up the compare and act step and shows how real controllers use informers, work queues and idempotent reconcile functions.
