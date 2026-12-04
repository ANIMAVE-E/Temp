# Distributed Inference

*AI Engineer › Deep Learning Fundamentals › MLOps for Deep Learning* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/deep-learning/distributed-inference

The previous lesson covered multi-GPU training using several GPUs together for training. This lesson covers distributed inference spreading serving requests across multiple machines to handle high volumes of traffic reliably.

![A high volume of requests with the inference workload split across multiple machines handling much higher throughput](../images/distributed-inference/1785844361480-48831126.png)

*This is exactly what distributed inference does: it spreads prediction requests across multiple machines to handle much higher volume.*

---

## 1. Introduction

### 1.1 What is it?

Distributed inference means running a trained model on more than one GPU or machine when serving predictions. It comes in two forms. The first is replication: you place a full copy of the model on many machines and a load balancer spreads incoming requests across those copies. The second is model parallelism: one model is too big for a single GPU so its weights are split across several GPUs that work together on every request. Production systems for large language models usually combine both.

### 1.2 Why does it exist?

It exists for two separate reasons. A single serving machine can only answer so many requests per second so busy products need many copies of the model. Some models also do not fit on one GPU at all. A 70 billion parameter model stored in 16 bit precision needs about 140 GB just for its weights (70 billion × 2 bytes) while a single H100 GPU has 80 GB of memory. That model has to be split across at least two GPUs before it can answer even one request.

### 1.3 Why should you learn it?

Almost every model you deploy for real users will run on more than one machine. Knowing how requests are routed and how a large model is sharded helps you size hardware correctly and debug slow or uneven serving. It also lets you read the settings of tools like vLLM and Kubernetes with confidence.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> A busy restaurant opens multiple checkout counters to serve many customers at once rather than making everyone wait in a single long line. Distributed inference works the same way spreading requests across multiple machines instead of relying on just one.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A team's application grows popular enough that a single serving machine can no longer keep up with incoming requests. Distributed inference solves this by spreading the load across multiple machines keeping response times reliable even under heavy demand.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Without distributed inference a popular production application would quickly overwhelm a single serving machine leading to slow responses or outright failures under heavy load.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Distributed inference | Serving predictions from a model that runs on more than one GPU or machine |
| Replica | One complete running copy of the model that can answer requests on its own |
| Load balancer | A component that receives every request and forwards it to one of the replicas |
| Horizontal scaling | Adding more replicas to handle more load instead of buying one bigger machine |
| Tensor parallelism | Splitting each weight matrix of a layer across GPUs so they compute parts of the same layer together |
| Pipeline parallelism | Placing different groups of layers on different GPUs so a request passes from one GPU to the next |
| Health check | A regular probe that tells the load balancer whether a replica is alive and ready |

### 3.2 Fundamental principles

Many incoming requests get distributed across multiple serving machines. Each machine handles its share of the requests rather than one machine handling everything alone.

![Many incoming requests being distributed across multiple serving machines with each machine handling its share of requests](../images/distributed-inference/1785783393697-267594853.png)

*This distribution of load across multiple machines is exactly what allows a production system to handle far more traffic than a single machine ever could.*

### 3.3 Important components

- Replicas: several serving processes each holding the model and able to answer requests independently.
- A load balancer or router deciding which replica gets each incoming request.
- Health checks so that a crashed or overloaded replica stops receiving traffic.
- An autoscaler that adds or removes replicas as traffic rises and falls.
- For very large models a parallel runtime (such as vLLM or TensorRT-LLM) that shards one model across several GPUs inside each replica.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Deploy the same trained model across multiple serving machines.
> - Set up a load balancer to receive all incoming requests.
> - The load balancer distributes each request to one of the available machines.
> - Each machine independently processes its assigned requests and returns responses.

### 4.2 Internal processing

The load balancer picks a replica for each request using a routing rule. Round robin simply cycles through replicas in order. Least connections sends the request to the replica with the fewest requests currently in progress. Model requests vary a lot in cost (a short prompt and a long one can differ by ten times or more) so load aware rules like least connections usually keep latency steadier than plain round robin. LLM routers sometimes also route by prompt prefix so that requests sharing the same system prompt land on the replica that already has that prefix cached.

### 4.3 Data flow

Requests flow into a load balancer that routes each one to an available serving machine and the resulting response flows directly back to the original caller.

### 4.4 Splitting one model across GPUs

When a model does not fit on one GPU each replica itself becomes a small group of GPUs. With tensor parallelism every layer's weight matrix is cut into slices. Each GPU multiplies the input by its own slice and the partial results are combined over a fast link such as NVLink. All GPUs work on every token at the same time so this needs very fast connections and is normally kept inside one server.

With pipeline parallelism the layers are divided into stages. GPU 1 runs layers 1 to 40 and passes the activations to GPU 2 which runs layers 41 to 80. This needs less communication so it is often used across servers. The usual pattern is tensor parallelism inside a server and pipeline parallelism across servers then many such replicas behind a load balancer.

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

Multi-GPU training scales the training process. Distributed inference scales the serving process. Both approaches scale machine learning work across available hardware.

![Multi-GPU training scaling the training process and distributed inference scaling the serving process with both scaling machine learning work across hardware](../images/distributed-inference/1785783395235-378093873.png)

*This parallel between scaling training and scaling serving highlights how the same fundamental idea spreading work across hardware applies throughout the machine learning lifecycle.*

### 5.2 Component interaction

- Distributed inference builds on the serving and real-time inference lessons of the Production Deep Learning module.
- Each replica is usually made faster first with techniques from that module such as TensorRT and pruning so that fewer machines are needed.
- A/B testing (covered in the Production Machine Learning module of Machine Learning Fundamentals) often runs on top of a distributed setup by sending a share of traffic to replicas running a new model version.

### 5.3 Scalability considerations

Replication scales almost linearly. Doubling replicas roughly doubles the requests per second you can serve as long as the load balancer and any shared database keep up. Model parallelism does not scale the same way. Splitting a model over more GPUs lets a bigger model fit and can cut latency but every extra GPU adds communication so the gain per GPU falls.

### 5.4 Where it fits in production

Nearly every large-scale production machine learning system uses distributed inference to reliably handle real-world traffic volumes.

---

## 6. Examples

### 6.1 Beginner example

This small simulation compares two routing rules. Some requests are cheap (cost 1) and some are expensive (cost 8 such as a very long prompt). Round robin ignores cost while least loaded sends each request to the replica with the smallest current load.

```python
import itertools

servers = ["gpu-a", "gpu-b", "gpu-c"]
jobs = [8, 1, 1, 8, 1, 1, 8, 1, 1]

def round_robin(jobs):
    load = {s: 0 for s in servers}
    turn = itertools.cycle(servers)
    for cost in jobs:
        load[next(turn)] += cost
    return load

def least_loaded(jobs):
    load = {s: 0 for s in servers}
    for cost in jobs:
        target = min(load, key=load.get)
        load[target] += cost
    return load

print("request costs:", jobs)
print("round robin  :", round_robin(jobs))
print("least loaded :", least_loaded(jobs))
```

Output:

```text
request costs: [8, 1, 1, 8, 1, 1, 8, 1, 1]
round robin  : {'gpu-a': 24, 'gpu-b': 3, 'gpu-c': 3}
least loaded : {'gpu-a': 10, 'gpu-b': 9, 'gpu-c': 11}
```

Round robin happened to send every expensive request to gpu-a so that replica is overloaded while the other two sit idle. Least loaded keeps all three close to even. Real load balancers use the number of open connections as the load signal.

### 6.2 Intermediate example

This NumPy example shows the core idea of tensor parallelism. One weight matrix is split by columns across two pretend GPUs. Each GPU multiplies the same input by its own half and the two outputs are joined back together.

```python
import numpy as np

rng = np.random.default_rng(0)
x = rng.standard_normal((4, 512))
W = rng.standard_normal((512, 1024))

full = x @ W

W_gpu0, W_gpu1 = np.split(W, 2, axis=1)
part0 = x @ W_gpu0
part1 = x @ W_gpu1
combined = np.concatenate([part0, part1], axis=1)

print("each GPU holds weight shape:", W_gpu0.shape)
print("combined output shape:", combined.shape)
print("matches single GPU result:", np.allclose(full, combined))
print("weight memory per GPU:", W_gpu0.nbytes // 1024, "KB instead of", W.nbytes // 1024, "KB")
```

Output:

```text
each GPU holds weight shape: (512, 512)
combined output shape: (4, 1024)
matches single GPU result: True
weight memory per GPU: 2048 KB instead of 4096 KB
```

The result is exactly the same as one GPU doing the full multiplication but each GPU stores only half the weights. Real frameworks do this for every layer and join the slices with a fast all-gather or all-reduce step.

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A team serving a 70B chat model on 8 × 80 GB GPU servers runs each replica with tensor parallelism of 4 so one server holds two replicas. Kubernetes runs several such servers and a load balancer in front spreads chat requests across all the replicas. When traffic doubles in the evening the autoscaler adds servers and the load balancer starts sending them traffic once their health checks pass.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is an Nginx configuration that spreads requests across three model replicas. It uses least connections routing and takes a replica out of rotation for 30 seconds after 3 failed requests.

```nginx
upstream model_servers {
    least_conn;
    server model-server-1:8000 max_fails=3 fail_timeout=30s;
    server model-server-2:8000 max_fails=3 fail_timeout=30s;
    server model-server-3:8000 max_fails=3 fail_timeout=30s;
}

server {
    listen 80;
    location /predict {
        proxy_pass http://model_servers;
        proxy_read_timeout 120s;
    }
}
```

For a model too large for one GPU the sharding happens inside the serving engine. With vLLM a single command starts an OpenAI compatible server that splits the model across 4 GPUs with tensor parallelism. Add --pipeline-parallel-size to also split layers across servers.

```bash
vllm serve meta-llama/Llama-3.1-70B-Instruct --tensor-parallel-size 4 --port 8000
```

### 7.2 Code explanation

- The upstream block lists the replicas that can handle requests.
- least_conn sends each new request to the replica with the fewest active requests which suits model calls of very different lengths.
- max_fails and fail_timeout give passive health checking: a replica that keeps failing is skipped for a while.
- proxy_read_timeout is raised because long generations can take far longer than the 60 second default.
- In the vLLM command --tensor-parallel-size 4 shards every layer over 4 GPUs on the same server so the 70B model fits in memory.

### 7.3 Best coding practices

- Ensure every serving machine runs an identical consistent version of the model.
- Monitor each machine's health automatically removing unhealthy instances from the load balancer's rotation.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- Nginx, HAProxy and cloud load balancers for spreading requests across replicas.
- vLLM and SGLang: open source LLM serving engines with continuous batching plus tensor and pipeline parallelism.
- NVIDIA Triton Inference Server and TensorRT-LLM for multi-GPU serving on NVIDIA hardware.
- Hugging Face Text Generation Inference which can shard a model across GPUs.
- Ray Serve for scaling Python model replicas across a cluster.

### 8.2 Frameworks

Kubernetes is the common base for running replicas. Its Horizontal Pod Autoscaler adds or removes pods based on metrics and projects such as KServe add model specific features like scale to zero and canary rollouts on top of it.

### 8.3 Tools

Load testing tools such as Locust, k6 and vLLM's own benchmark scripts help you measure requests per second and latency percentiles before going live.

### 8.4 When to use each

Use plain replicas behind a load balancer when one GPU holds the model and you only need more throughput. Use an engine with tensor or pipeline parallelism when the model does not fit on one GPU or its latency on one GPU is too high. Use Kubernetes or Ray Serve once you need autoscaling and many models.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Enables handling far higher request volumes than a single machine could manage.
- Improves reliability since traffic can shift away from any unhealthy machine.

### 9.2 Drawbacks

- Requires additional infrastructure and coordination compared to single-machine serving.
- Ensuring consistent model versions across all machines requires careful deployment discipline.

### 9.3 Trade-offs

Distributed inference provides significant scalability and reliability benefits but at the cost of additional infrastructure complexity compared to single-machine serving.

### 9.4 Common mistakes

- Deploying inconsistent model versions across different serving machines.
- Not monitoring individual machine health allowing a failing machine to continue receiving traffic.

---

## 10. Best Practices

### 10.1 Industry standards

Industry standard practice uses distributed inference with automated health checks and load balancing for any production system expecting significant traffic.

### 10.2 Optimization techniques

Make each replica as fast as possible before adding more of them. TensorRT and pruning from the Production Deep Learning module and continuous batching in engines like vLLM can each cut the number of GPUs you need. Fewer and faster replicas are cheaper and simpler to run.

### 10.3 Performance recommendations

Load test a distributed inference setup under realistic traffic patterns before relying on it in production.

---

## 11. Real Company Usage

### 11.1 vLLM

vLLM is an open source serving engine that started at UC Berkeley. Its documentation describes tensor parallelism within a node and pipeline parallelism across nodes using the --tensor-parallel-size and --pipeline-parallel-size options.

### 11.2 NVIDIA TensorRT-LLM and Triton

NVIDIA publishes TensorRT-LLM and Triton Inference Server as open source. TensorRT-LLM supports tensor and pipeline parallel inference across multiple GPUs and nodes and Triton serves many model replicas behind one endpoint.

### 11.3 Hugging Face TGI

Hugging Face Text Generation Inference powers its Inference Endpoints. It can shard a model across several GPUs with tensor parallelism using its --num-shard option.

### 11.4 Ray Serve

Ray Serve from the Ray project lets you declare how many replicas of a model deployment to run and autoscales them across a cluster based on request load.

### 11.5 Kubernetes and KServe

KServe is a CNCF project for model serving on Kubernetes. It adds autoscaling (including scale to zero) and canary traffic splitting on top of standard Kubernetes deployments.

### 11.6 DeepSpeed Inference

Microsoft's open source DeepSpeed library includes DeepSpeed Inference which uses tensor parallelism and optimised kernels to serve large transformer models across GPUs.

### 11.7 Production architecture

A typical setup is a cloud load balancer in front of a Kubernetes cluster. Each pod runs a serving engine like vLLM that may shard the model over several GPUs. An autoscaler watches queue length or GPU usage and adds pods when traffic grows.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Set up a simple distributed inference system with multiple serving instances and a load balancer then test its request handling.

### 12.2 Step-by-step implementation

1. Deploy the same model across two or three separate serving instances.
2. Configure a load balancer to distribute requests across these instances.
3. Send a series of requests and confirm they get distributed across the instances.
4. Simulate one instance failing and confirm the load balancer routes around it.

### 12.3 Production-ready approach

A production-ready approach automates scaling the number of serving machines based on real-time traffic demand along with automated health checks.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

A common mistake is deploying an updated model to only some serving machines causing inconsistent responses depending on which machine handles a request.

### 13.2 Debugging techniques

If responses seem inconsistent across requests verify every serving machine is running the exact same model version.

### 13.3 Monitoring

Monitor the health latency and request load of each individual serving machine not just the system as a whole.

### 13.4 Logging

Log which machine handled each request helping trace and diagnose issues specific to individual machines.

### 13.5 Security

Secure communication between the load balancer and serving machines especially when running across shared or cloud infrastructure.

### 13.6 Cost optimization

Scale the number of serving machines based on actual measured demand avoiding over-provisioning idle capacity.

---

## 14. Summary

### 14.1 Key takeaways

- Distributed inference spreads serving requests across multiple machines.
- It enables handling far higher traffic volumes than a single machine could manage.
- A load balancer distributes requests and helps route around unhealthy machines.
- Large models are split with tensor parallelism inside a server and pipeline parallelism across servers.

### 14.2 Important points to remember

- Replication adds throughput while tensor and pipeline parallelism let one model use several GPUs.
- Every replica must run the same model version unless you are deliberately testing a new one.
- Distributed inference applies the same scaling idea as multi-GPU training from the previous lesson but to serving.
- The next lesson starts the Advanced Topics module with self-supervised learning.

### 14.3 Quick revision

Distributed inference serves a model from many GPUs or machines. Replicas behind a load balancer raise throughput and model parallelism lets one oversized model run at all. The next lesson begins the Advanced Topics module with self-supervised learning where models learn from unlabelled data.

