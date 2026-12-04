# Autoscaling

*AI Engineer › Deployment & LLMOps › Production Systems* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deployment-llmops/autoscaling

Scaling earlier in this module showed how to plan capacity by hand and High Availability in the previous lesson kept spare replicas ready for failures. This lesson covers Autoscaling: letting the platform add and remove replicas automatically as demand changes. For LLM servers the main challenges are choosing a metric that really reflects load and dealing with replicas that take minutes to start.

![Traffic that rises and falls throughout the day autoscaling adjusting capacity automatically to match it right now just enough capacity always without anyone manually adjusting it](../images/autoscaling/1785948568836-673934386.png)

*This is exactly what autoscaling provides: capacity that automatically tracks real changing demand without any manual intervention.*

---

## 1. Introduction

### 1.1 What is it?

Autoscaling is a control loop. It reads a metric such as CPU use queue length or requests in flight every few seconds and compares it with a target. When the metric is above target it adds replicas and when it stays below target for a while it removes them. The replica count always stays between a configured minimum and maximum.

### 1.2 Why does it exist?

Manual scaling needs someone to notice and react every time demand changes and people forget to scale back down. Traffic to AI products swings a lot between day and night and around events. Autoscaling exists so capacity follows demand without constant attention and so you stop paying for idle GPUs.

### 1.3 Why should you learn it?

GPU replicas are expensive so autoscaling has a direct effect on the bill tracked in Cost Monitoring. Done badly it also causes slow answers during spikes or constant flapping. This lesson builds on Scaling and High Availability and on the Kubernetes lesson from the Deployment module.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A thermostat automatically adjusts heating or cooling based on the current temperature rather than requiring someone to manually adjust it constantly throughout the day. Autoscaling gives a deployment that same automatic continuous adjustment based on real changing demand.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team put a CPU based autoscaler on its GPU model server. The GPU was fully busy during a spike but the container's CPU use stayed around 20 percent because the work ran on the GPU. The autoscaler never added replicas and users waited over a minute. Switching the metric to the number of requests waiting in the model server queue fixed it.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Manual scaling still needs someone to decide and act. Autoscaling makes that decision continuously. It only works well when its metric limits and timing match how the service actually behaves.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Target metric | The measured value the autoscaler tries to keep near a target such as CPU use or waiting requests per replica |
| Scale out and scale in | Adding replicas when demand rises and removing them when it falls |
| Min and max replicas | The limits that keep autoscaling within a safe and affordable range |
| Stabilization window | How long the autoscaler looks back before scaling down so short dips do not remove replicas |
| Cold start | The time a new replica needs before it can serve including node creation image pull and model loading |
| Flapping | Repeatedly adding and removing replicas because the settings react too fast |
| Cluster autoscaler | A component such as Cluster Autoscaler or Karpenter that adds machines when new pods have nowhere to run |
| Scale to zero | Removing all replicas when idle which saves money but makes the next request wait for a cold start |

### 3.2 Fundamental principles

The Kubernetes Horizontal Pod Autoscaler uses a simple rule: desired replicas equal the current replicas multiplied by the current metric divided by the target metric rounded up. A tolerance of about 10 percent stops tiny changes from causing a scale.

![Manual scaling covered in the previous lesson requiring someone to notice and react every time compared with autoscaling letting the system adjust capacity by itself automatically and continuously](../images/autoscaling/1785948570811-883291765.png)

*This comparison shows exactly why autoscaling matters more than relying on someone to manually scale a deployment every time demand changes.*

Pick a metric that rises before users suffer. For LLM servers CPU and even GPU utilisation are poor signals because a GPU can look fully used while serving few users or many. Queue length or requests running per replica from the model server's own metrics are better.

Plan for slow starts. A new GPU replica may need a new node a multi gigabyte image and model weights loaded into memory which can take several minutes. Keep enough minimum replicas to absorb the first part of a spike and scale up early and quickly while scaling down slowly.

### 3.3 Important components

- A metrics source such as the Kubernetes metrics server for CPU or Prometheus for model server metrics.
- The autoscaler itself such as the Horizontal Pod Autoscaler or KEDA which drives it from external metrics.
- Min and max replicas and scale up and scale down behaviour rules.
- A cluster autoscaler that adds GPU nodes when replicas cannot be scheduled.
- Readiness probes so new replicas receive traffic only after the model has loaded.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - The metrics pipeline collects the target metric from every replica.
> - Every 15 seconds by default the HPA computes the desired replica count from current and target values.
> - The result is limited by min and max replicas and by the scale up and scale down policies.
> - New pods are created and the cluster autoscaler adds nodes if none have free GPUs.
> - Pods pass their readiness probe after the model loads and start receiving traffic.
> - When load falls replicas are removed slowly after the stabilization window.

### 4.2 Internal processing

The HPA does not see the future. It reacts to the metric as it is now so any delay in metrics plus the cold start of new replicas is time when existing replicas are overloaded. That is why scale up policies usually allow large fast jumps while scale down policies remove only one or two pods per period after a long stabilization window.

![Real-time traffic or resource usage measured continuously autoscaling comparing current usage against a defined target if usage is too high or too low capacity adjusted automatically the deployment always running with close to the right amount of capacity](../images/autoscaling/1785948572523-714573380.png)

*This flow is exactly the practical process behind keeping a deployment efficiently and reliably sized without manual intervention.*

### 4.3 Data flow

The model server exposes metrics such as vLLM's vllm:num_requests_waiting. Prometheus scrapes them and KEDA or the Prometheus Adapter makes them available to the HPA. The HPA updates the Deployment's replica count. The scheduler places new pods and if no GPU node is free the cluster autoscaler or Karpenter asks the cloud for one. The Service sends traffic to a new pod only once its readiness probe passes.

![Why autoscaling matters for efficient reliable operations including automatically adding capacity during a sudden spike in real traffic automatically reducing capacity during quiet periods saving real cost and removing the need for someone to manually watch and react constantly](../images/autoscaling/1785948574516-799605679.png)

*Recognizing these benefits together is exactly why autoscaling is standard practice for any production deployment with variable traffic.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

A model deployment facing naturally varying traffic throughout the day has an autoscaler continuously comparing real usage against a target threshold. Capacity is added or removed automatically matching real current demand keeping the deployment efficient and reliable without constant manual tuning.

![A model deployment facing naturally varying traffic throughout the day an autoscaler continuously comparing real usage against a target threshold capacity added or removed automatically matching real current demand the deployment staying efficient and reliable without constant manual tuning](../images/autoscaling/1785948576166-61335142.png)

*This end-to-end view is exactly how autoscaling keeps a deployment matched to real demand continuously without manual effort.*

### 5.2 Component interaction

- Scaling earlier in this module gives the per replica capacity that sets the autoscaling target.
- High Availability from the previous lesson sets the minimum replicas needed to survive a failure.
- The next lesson covers Disaster Recovery and Cost Monitoring from the Monitoring module shows whether autoscaling actually saved money.

### 5.3 Scalability considerations

Max replicas should match your GPU quota and budget. If the cloud has no free GPUs in your region the autoscaler cannot help so keep some capacity reserved and consider several node types or regions for large spikes.

### 5.4 Where it fits in production

Most production services with variable traffic use autoscaling. For LLM services it is combined with a sensible minimum for latency and with scheduled scaling before known peaks such as a sale or a results day.

---

## 6. Examples

### 6.1 Beginner example

This function applies the HPA formula. The target is 5 waiting requests per replica.

```python
import math

def desired_replicas(current_replicas, current_metric, target_metric, tolerance=0.1):
    ratio = current_metric / target_metric
    if abs(ratio - 1.0) <= tolerance:
        return current_replicas
    return math.ceil(current_replicas * ratio)

print(desired_replicas(4, current_metric=12, target_metric=5))
print(desired_replicas(4, current_metric=5.3, target_metric=5))
print(desired_replicas(10, current_metric=1, target_metric=5))

```

Output:

```text
10
4
2
```

With 12 waiting per replica on 4 replicas it asks for 10. With 5.3 the ratio is within the 10 percent tolerance so nothing changes. With 1 waiting per replica on 10 replicas it asks for 2 although real scale down would be slowed by the behaviour policies.

### 6.2 Intermediate example

For a CPU bound service such as an API gateway or a small embedding model CPU is a reasonable metric. This HPA keeps CPU near 70 percent and adds the behaviour section so scale up is fast and scale down is gradual.

```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: api-gateway
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: api-gateway
  minReplicas: 3
  maxReplicas: 20
  metrics:
    - type: Resource
      resource:
        name: cpu
        target:
          type: Utilization
          averageUtilization: 70
  behavior:
    scaleUp:
      stabilizationWindowSeconds: 0
      policies:
        - type: Percent
          value: 100
          periodSeconds: 60
    scaleDown:
      stabilizationWindowSeconds: 300
      policies:
        - type: Pods
          value: 2
          periodSeconds: 60

```

scaleUp can double the replicas every minute while scaleDown waits 5 minutes of lower demand and then removes at most 2 pods per minute.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> An LLM chat service runs at least 2 vLLM replicas at night. KEDA scales on waiting requests so a morning surge adds replicas within a minute of the queue growing. Karpenter adds GPU nodes when needed and model weights are cached on a local disk image to cut start time. Replicas are removed one at a time after 10 quiet minutes.

---

## 7. Code Implementation

### 7.1 Complete implementation

First a simulation that shows how a queue based autoscaler behaves with a 4 minute cold start and a 10 minute scale down window. Each line is one minute.

```python
import math

class QueueAutoscaler:
    def __init__(self, target_waiting=5, min_replicas=2, max_replicas=12,
                 startup_minutes=4, scale_down_window=10):
        self.target = target_waiting
        self.min, self.max = min_replicas, max_replicas
        self.startup = startup_minutes
        self.window = scale_down_window
        self.ready = min_replicas
        self.starting = []
        self.recent = []

    def step(self, minute, waiting_requests):
        self.ready += sum(1 for t in self.starting if t == minute)
        self.starting = [t for t in self.starting if t > minute]
        total = self.ready + len(self.starting)

        wanted = math.ceil(waiting_requests / self.target) if waiting_requests else self.min
        wanted = max(self.min, min(self.max, wanted))
        self.recent = (self.recent + [wanted])[-self.window:]

        if wanted > total:
            for _ in range(wanted - total):
                self.starting.append(minute + self.startup)
            action = f"scale up to {wanted}"
        elif max(self.recent) < total and self.ready > self.min:
            self.ready -= 1
            action = "remove 1"
        else:
            action = "hold"
        return self.ready, len(self.starting), action

waiting = [4, 6, 30, 55, 60, 58, 40, 20, 8, 4, 3, 2, 2, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
scaler = QueueAutoscaler()
for minute, w in enumerate(waiting):
    ready, starting, action = scaler.step(minute, w)
    if action != "hold" or minute % 6 == 0:
        print(f"min {minute:>2} waiting {w:>2} ready {ready:>2} starting {starting:>2} {action}")

```

Output:

```text
min  0 waiting  4 ready  2 starting  0 hold
min  2 waiting 30 ready  2 starting  4 scale up to 6
min  3 waiting 55 ready  2 starting  9 scale up to 11
min  4 waiting 60 ready  2 starting 10 scale up to 12
min  6 waiting 40 ready  6 starting  6 hold
min 12 waiting  2 ready 12 starting  0 hold
min 15 waiting  0 ready 11 starting  0 remove 1
min 16 waiting  0 ready 10 starting  0 remove 1
min 17 waiting  0 ready  9 starting  0 remove 1
min 18 waiting  0 ready  8 starting  0 remove 1
min 19 waiting  0 ready  7 starting  0 remove 1
min 20 waiting  0 ready  6 starting  0 remove 1
min 21 waiting  0 ready  5 starting  0 remove 1
min 22 waiting  0 ready  4 starting  0 remove 1
min 23 waiting  0 ready  3 starting  0 remove 1
min 24 waiting  0 ready  2 starting  0 remove 1
```

The spike starts at minute 2 but new replicas are only ready from minute 6. Those four minutes are why minimum replicas and fast scale up matter. Scale down starts only after the window and removes one replica per minute.

The real configuration below uses KEDA to scale the llm-server Deployment from the Scaling lesson on vLLM's waiting request count from Prometheus.

```yaml
apiVersion: keda.sh/v1alpha1
kind: ScaledObject
metadata:
  name: llm-server
spec:
  scaleTargetRef:
    name: llm-server
  minReplicaCount: 2
  maxReplicaCount: 12
  triggers:
    - type: prometheus
      metadata:
        serverAddress: http://prometheus.monitoring.svc:9090
        query: sum(vllm:num_requests_waiting{job="llm-server"})
        threshold: "5"
  advanced:
    horizontalPodAutoscalerConfig:
      behavior:
        scaleUp:
          stabilizationWindowSeconds: 0
          policies:
            - type: Pods
              value: 4
              periodSeconds: 60
        scaleDown:
          stabilizationWindowSeconds: 600
          policies:
            - type: Pods
              value: 1
              periodSeconds: 120

```

### 7.2 Code explanation

- In the simulation wanted is total waiting requests divided by the target per replica limited to between 2 and 12 replicas.
- New replicas join starting and only count as ready after startup_minutes which models the cold start.
- Scale down happens only when every value in the recent window is below the current count so short dips do not remove replicas.
- In the ScaledObject the prometheus trigger query sums waiting requests across replicas and threshold 5 is the target per replica.
- minReplicaCount 2 keeps a warm base for latency and availability and maxReplicaCount 12 caps GPU spend.
- The behaviour rules add up to 4 pods per minute and remove 1 pod every 2 minutes after 10 stable minutes.

### 7.3 Best coding practices

- Scale LLM servers on queue length or running requests and not on CPU.
- Keep minReplicas above zero for user facing latency sensitive services.
- Make scale up fast and scale down slow.
- Reduce cold start time by pre-pulling images and caching model weights near the node.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Kubernetes Horizontal Pod Autoscaler scales replicas on CPU memory or custom metrics.
- KEDA scales on external metrics such as Prometheus queries or message queue length and can scale to zero.
- Cluster Autoscaler and Karpenter add and remove nodes including GPU nodes.
- KServe and Knative offer request based autoscaling for model servers.

### 8.2 Frameworks

Serverless GPU platforms and managed endpoints such as SageMaker endpoints with application autoscaling or Vertex AI endpoints scale replicas for you based on traffic. Scale to zero on these platforms brings cold starts so it suits batch or internal tools better than live chat.

### 8.3 Tools

Prometheus and Grafana from the Monitoring module supply and display the metrics that drive scaling and show each scaling event next to latency and traffic.

### 8.4 When to use each

Use the HPA on CPU for CPU bound services. Use KEDA or custom metrics for GPU model servers and queue workers. Use managed endpoint autoscaling when you do not run Kubernetes and scale to zero only where a cold start is acceptable.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Automatically adds capacity during a sudden spike in real traffic.
- Automatically reduces capacity during quiet periods saving real cost.

### 9.2 Drawbacks

- A poor metric makes autoscaling react too late or not at all.
- Cold starts of GPU replicas can take minutes so sudden spikes still hurt.
- Fast scale down settings cause flapping and wasted cold starts.

### 9.3 Trade-offs

Autoscaling trades some upfront tuning effort for ongoing automatic efficiency and reliability without constant manual attention.

### 9.4 Common mistakes

- Scaling GPU model servers on CPU utilisation.
- Setting minReplicas to zero or one for a latency sensitive service.
- Forgetting that the cluster also needs free GPU nodes and quota for new replicas.
- Not adding readiness probes so traffic reaches pods still loading the model.

---

## 10. Best Practices

### 10.1 Industry standards

Industry practice configures autoscaling as a standard part of any production deployment with real variable traffic.

### 10.2 Optimization techniques

Tune target metrics and thresholds based on real observed traffic patterns rather than a guessed arbitrary number.

### 10.3 Performance recommendations

Set a minimum replica count high enough to absorb a sudden traffic spike gracefully while autoscaling catches up.

---

## 11. Real Company Usage

### 11.1 Kubernetes and KEDA

The Horizontal Pod Autoscaler is part of Kubernetes itself and KEDA is a CNCF graduated project. Together they are the most common way to autoscale containerised model servers.

### 11.2 vLLM production stack

The vLLM project publishes Kubernetes deployment guides and a production stack that expose metrics such as waiting and running requests for autoscaling.

### 11.3 Managed ML platforms

Amazon SageMaker endpoints use Application Auto Scaling with target tracking on metrics such as invocations per instance. Google Vertex AI endpoints scale between a minimum and maximum replica count based on load.

### 11.4 Production architecture

A typical production architecture configures autoscaling with sensible minimum and maximum limits letting capacity track real demand automatically throughout the day.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Plan out an autoscaling configuration for a model deployment with variable traffic.

### 12.2 Step-by-step implementation

1. Deploy a model server and expose its waiting and running request metrics to Prometheus.
2. Measure the waiting requests per replica at which latency starts to suffer and use a lower value as the target.
3. Set minReplicas from your High Availability needs and maxReplicas from your GPU quota and budget.
4. Create a KEDA ScaledObject or HPA with fast scale up and slow scale down rules.
5. Run a load test with a sudden spike and record how long until new replicas are ready.
6. Tune the minimum and the target until the spike stays within your latency goal.

### 12.3 Production-ready approach

A production-ready approach chooses a meaningful target metric sets sensible capacity limits and validates the configuration under realistic traffic patterns before relying on it fully.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are an autoscaler that cannot read its metric and silently stays at the minimum new pods stuck in Pending because no GPU node is available and flapping caused by a short scale down window.

### 13.2 Debugging techniques

Run kubectl describe hpa to see the current metric value the desired replicas and any errors reading metrics. Check pending pods and cluster autoscaler events when replicas do not appear and compare the scaling timeline with the latency graph.

### 13.3 Monitoring

Monitor scale-out and scale-in events over time confirming autoscaling is actually responding sensibly to real traffic patterns.

### 13.4 Logging

Log every autoscaling event supporting later review of how capacity changes correlated with real traffic and cost.

### 13.5 Security

Ensure newly autoscaled instances inherit the same security configuration automatically without manual setup.

### 13.6 Cost optimization

Autoscaling removes idle capacity during quiet hours. Combine it with scheduled scaling before known peaks and cheaper spot GPUs for extra replicas while keeping the minimum on regular instances.

---

## 14. Summary

### 14.1 Key takeaways

- Autoscaling adjusts replicas automatically between a minimum and maximum based on a metric.
- For LLM servers scale on queue length or running requests rather than CPU.
- Cold starts make minimum replicas fast scale up and slow scale down essential.

### 14.2 Important points to remember

- Choose a metric that rises before users feel the load.
- Plan GPU node capacity and quota as well as pod replicas.
- The next lesson covers Disaster Recovery for when a whole zone or region fails.

### 14.3 Quick revision

Autoscaling adds and removes replicas automatically to keep a metric near its target. For LLM services use queue based metrics keep a warm minimum and scale up fast and down slowly because new GPU replicas take minutes to start. The next lesson covers Disaster Recovery.

