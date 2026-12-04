# Endpoints

*AI Engineer › Hugging Face Ecosystem › Deployment* · Full Access

Source: https://algorithmxlr8.io/ai/engineering/home/huggingface/endpoints

The previous lesson covered hosted inference through Inference Providers where you share capacity with other users and can only call models a provider has deployed. This lesson covers Inference Endpoints. You pick a model (including your own private one) and hardware and Hugging Face runs it on machines reserved for you with a URL only your app uses.

![A dedicated server reserved just for one model always on with predictable latency and guaranteed capacity ready for real sustained production traffic any time](../images/endpoints/1785946202173-30086973.png)

*This is exactly what an Endpoint provides: a private always-on server reserved for one model ready for genuine production traffic.*

---

## 1. Introduction

### 1.1 What is it?

An Inference Endpoint is a managed deployment of one Hub model on dedicated CPU or GPU instances in a cloud region you choose (for example AWS us-east-1). Hugging Face starts a serving container that loads the model and gives you an HTTPS URL. You pay per instance per hour while it runs and you control scaling security and the model revision.

### 1.2 Why does it exist?

Shared hosted inference is great for trying models but it does not serve your private fine-tuned model and you cannot control hardware latency or where data is processed. Running your own Kubernetes cluster gives full control but needs a platform team. Endpoints sit in between: dedicated hardware without managing servers.

### 1.3 Why should you learn it?

Most fine-tuned models reach users through some kind of dedicated deployment. Endpoints teach the key production settings such as instance type replicas autoscaling scale to zero and security level. These ideas carry over to any serving platform you use later.

---

## 2. Real-World Story & Problem It Solves

### 2.1 Real-life example

> 💡 **Real-life example**
> 
> Booking a cab for each trip works for occasional travel. A company that moves staff every day hires its own fleet with a fixed number of cars and adds more during festival rush. An Inference Endpoint is that private fleet for your model with replicas instead of cars.

### 2.2 Business problem

> 💡 **Business problem**
> 
> A Hyderabad edtech team fine-tuned a doubt classifier and pushed it to a private Hub repository. The shared hosted API could not serve it. They deployed it as an Inference Endpoint with 1 to 3 replicas pinned to revision v1.0. Latency became steady and during exam season autoscaling added replicas without anyone touching servers.

### 2.3 Why this concept is needed

> 💡 **Why this concept is needed**
> 
> Hosted inference covers popular public models. Endpoints cover the models that matter most to your business: your own private fine-tuned ones with your own latency and data requirements.

---

## 3. Core Concepts

### 3.1 Key terminology

| Term | Meaning |
|---|---|
| Inference Endpoint | A managed deployment of one Hub model on dedicated instances with its own URL |
| Instance type and size | The hardware such as a CPU type or a GPU like nvidia-t4 or nvidia-l4 and how big it is (x1 x2 and so on) |
| Replica | One running copy of the model server. More replicas handle more traffic |
| Autoscaling | Adding or removing replicas between min_replica and max_replica based on load |
| Scale to zero | Letting min_replica be 0 so the endpoint shuts down when idle. The next request has a cold start |
| Security type | public (anyone) authenticated (needs a Hugging Face token) or private (reachable only through a private cloud link) |
| Serving container | The software inside each replica such as the default Hugging Face toolkit TGI vLLM or a custom image |

### 3.2 Fundamental principles

You pay for reserved hardware by the hour whether it is busy or idle. In return you get a model of your choice predictable latency and isolation from other users. The main levers are hardware size replica count and scale to zero. Scale to zero saves money but brings back cold starts so it suits dev and low traffic endpoints not latency sensitive production.

![Inference API covered in the previous lesson giving shared best-effort access with a possible cold start compared with Endpoints giving a dedicated private server with predictable latency and no cold start](../images/endpoints/1785946204063-942215646.png)

*This comparison shows exactly why a growing production feature moves from the Inference API to a dedicated Endpoint.*

### 3.3 Important components

- The Hub repository and revision of the model to deploy.
- The cloud vendor region instance type and size.
- Autoscaling settings: min_replica max_replica and scale_to_zero_timeout.
- The security type and the token your app uses to call the endpoint.
- The serving container which is picked automatically for the task or set to a custom image.

---

## 4. How It Works

### 4.1 Step-by-step workflow

> 💡 **Step-by-step workflow**
> 
> - Push the model to a Hub repository and tag the release.
> - Create the endpoint in the web UI or with create_inference_endpoint choosing region hardware revision and security type.
> - Wait until the status is running.
> - Call the endpoint URL with InferenceClient or plain HTTPS and a token.
> - Tune replicas and scale to zero then pause or delete endpoints you no longer need.

### 4.2 Internal processing

When you create an endpoint Hugging Face provisions instances in the chosen cloud region pulls the model files at the given revision from the Hub and starts the serving container. Status moves from pending to initializing to running. Requests to the URL hit a load balancer that spreads them across replicas. The autoscaler watches load and adds or removes replicas within your limits. With scale to zero it removes all replicas after the idle timeout and starts one again on the next request.

![Choosing a model and deploying it as a dedicated Endpoint Hugging Face provisioning a private server just for that model your application sending requests directly to that dedicated server predictions returned with predictable latency and no shared contention at all](../images/endpoints/1785946205724-86373672.png)

*This flow is exactly the practical process behind deploying and using a dedicated Endpoint for production traffic.*

### 4.3 Data flow

Your app sends a request with its token to the endpoint URL. The load balancer forwards it to a replica in your chosen region. The container tokenises the input runs the model and returns JSON. Data stays within that deployment and region which matters when customers or regulators ask where data is processed.

![Why dedicated Endpoints matter for real production traffic including predictable consistent latency with no shared cold starts guaranteed capacity reserved just for your application and a private deployment not shared with other users' traffic](../images/endpoints/1785946207312-32384507.png)

*Recognizing these benefits together is exactly why a real production feature depends on a dedicated Endpoint rather than shared best-effort access.*

---

## 5. Architecture & System Design

### 5.1 Architecture diagram

The Hub holds the versioned model. The endpoint pulls a pinned revision onto a group of replicas behind one URL. Your backend calls that URL with a token stored as a secret. An autoscaler adjusts replica count and logs and metrics flow to the endpoint dashboard.

![A production application needing guaranteed predictable model access always requests sent directly to a dedicated Endpoint reserved for this model alone a private server provisioned specifically for this deployment not shared predictions returned reliably with guaranteed capacity and predictable latency](../images/endpoints/1785946208975-514428331.png)

*This end-to-end view is exactly how a dedicated Endpoint fits into a real production application that depends on guaranteed predictable access.*

### 5.2 Component interaction

- It builds on the Model Hub lesson because an endpoint deploys a Hub repository at a chosen revision.
- It follows the hosted inference lesson and the same InferenceClient methods work against an endpoint URL.
- The next lesson covers model serving in general which explains what runs inside each replica and how to run it yourself.

### 5.3 Scalability considerations

Set max_replica for your peak traffic and min_replica for your normal floor. Each replica has its own copy of the model so GPU memory per replica must fit the model. For large language models choose a container such as TGI or vLLM that batches requests on the GPU. Scale to zero cuts idle cost but the first request after idling waits for a replica to start which can take from tens of seconds to minutes for large models.

### 5.4 Where it fits in production

Endpoints are a managed middle ground. Teams use them for private fine-tuned models internal tools and production features where they do not want to run their own GPU cluster. Teams with very large scale or strict platform rules often self host the same serving containers on their own infrastructure.

---

## 6. Examples

### 6.1 Beginner example

Once an endpoint is running you call it like any other model. Put its URL in ENDPOINT_URL and a token in HF_TOKEN. For a text classification endpoint the result has labels and scores.

```python
import os
from huggingface_hub import InferenceClient

ENDPOINT_URL = os.environ["ENDPOINT_URL"]

client = InferenceClient(model=ENDPOINT_URL, api_key=os.environ["HF_TOKEN"])

result = client.text_classification("My refund has not arrived after ten days.")
for item in result:
    print(item.label, round(item.score, 3))
```

### 6.2 Intermediate example

Endpoints are managed from code with huggingface_hub. Here an existing endpoint is scaled up for the day allowed to scale to zero at night and finally paused. A paused endpoint costs nothing for compute and must be resumed by hand.

```python
from huggingface_hub import get_inference_endpoint

endpoint = get_inference_endpoint("ticket-classifier-prod")
print(endpoint.status)

endpoint.update(min_replica=1, max_replica=4)
endpoint.wait()
print("Scaling between 1 and 4 replicas")

endpoint.update(min_replica=0, max_replica=2, scale_to_zero_timeout=30)
print("Night mode: scales to zero after 30 idle minutes")

endpoint.pause()
print(endpoint.fetch().status)
```

### 6.3 Real-world production example

> 💡 **Real-world production example**
> 
> A support platform runs its private ticket classifier on an authenticated endpoint with min_replica 2 and max_replica 6 on GPU instances. A separate staging endpoint uses scale to zero because nobody minds a slow first call there. Releases are new revisions of the Hub repo and rolling back means updating the endpoint to the previous tag.

---

## 7. Code Implementation

### 7.1 Complete implementation

Here is the full flow in Python: create an endpoint from a private repo at a pinned revision wait for it and send predictions. It needs a token with permission to manage endpoints and a billing method on your account so it is compile checked only. Hardware names change over time so check the current options with hf endpoints hardware or in the web UI before running.

```python
from huggingface_hub import create_inference_endpoint

endpoint = create_inference_endpoint(
    "ticket-classifier-prod",
    repository="your-username/ticket-classifier",
    revision="v1.0",
    framework="pytorch",
    task="text-classification",
    accelerator="cpu",
    vendor="aws",
    region="us-east-1",
    instance_type="intel-spr",
    instance_size="x2",
    type="authenticated",
    min_replica=1,
    max_replica=3,
)

endpoint.wait(timeout=900)
print("Endpoint URL:", endpoint.url)

client = endpoint.client
for text in ["Payment failed but money was debited.", "How do I change my delivery address?"]:
    best = max(client.text_classification(text), key=lambda item: item.score)
    print(text, "->", best.label, round(best.score, 3))
```

### 7.2 Code explanation

- create_inference_endpoint takes the repository revision task framework and hardware (accelerator vendor region instance_type instance_size).
- type="authenticated" means every request needs a Hugging Face token. Older docs call this protected.
- min_replica=1 and max_replica=3 set the autoscaling range. Use min_replica=0 with scale_to_zero_timeout to allow scale to zero.
- endpoint.wait() blocks until the status is running and raises an error if deployment fails or times out.
- endpoint.client returns an InferenceClient already pointed at the endpoint URL so text_classification works the same as in the previous lesson.

### 7.3 Best coding practices

- Always deploy a pinned revision not main.
- Store the calling token as a secret and use the authenticated or private security type for anything internal.
- Set max_replica so a traffic spike cannot run up an unlimited bill.
- Pause or delete endpoints you are not using.

---

## 8. Libraries & Ecosystem

### 8.1 Popular libraries

- huggingface_hub provides create_inference_endpoint get_inference_endpoint and InferenceEndpoint methods such as wait update pause resume scale_to_zero and delete.
- InferenceClient and the OpenAI SDK call the running endpoint. LLM endpoints served by TGI or vLLM expose an OpenAI compatible chat route.
- The hf endpoints command line tool covers deploy list describe pause and delete.

### 8.2 Frameworks

Inside each replica the serving framework depends on the task. Text Generation Inference (TGI) and vLLM serve large language models. Text Embeddings Inference (TEI) serves embedding models. A default toolkit handles common Transformers tasks and you can supply a custom handler or Docker image for anything else.

### 8.3 Tools

The Endpoints web UI shows status logs and metrics such as request count and latency. You can also create and update endpoints there without code.

### 8.4 When to use each

Use the web UI to explore hardware and first deploys. Use huggingface_hub or the hf command line tool in CI so deployments are repeatable. Use a custom container only when the built in ones cannot serve your model.

---

## 9. Advantages & Limitations

### 9.1 Benefits

- Serves your own private models on hardware reserved for you.
- Predictable latency because capacity is not shared with other users.
- Autoscaling pinned revisions and security options without managing servers.
- You choose the cloud region which helps with data location rules.

### 9.2 Drawbacks

- You pay per instance hour even when traffic is low unless you scale to zero.
- Scale to zero brings cold starts back.
- You still need to choose hardware and tune replicas and containers.

### 9.3 Trade-offs

Compared with hosted inference you pay more and do more set up but gain control and privacy. Compared with self hosting you pay a managed service premium but avoid running Kubernetes and GPU drivers yourself.

### 9.4 Common mistakes

- Choosing hardware too small for the model so it runs out of memory or is slow.
- Leaving test endpoints running for days.
- Deploying main instead of a pinned revision.
- Using scale to zero on a user facing endpoint and then blaming the model for slow first responses.

---

## 10. Best Practices

### 10.1 Industry standards

Pin revisions use authenticated or private endpoints keep separate staging and production endpoints and set clear replica limits.

### 10.2 Optimization techniques

Start with the smallest hardware that fits the model and load test before going live. Use scale to zero for dev and staging. For LLMs pick TGI or vLLM so requests are batched on the GPU.

### 10.3 Performance recommendations

Pick the region closest to your users (for Indian users an Asia region if one is offered for your hardware). Watch latency at the 95th percentile and raise min_replica if cold starts or queueing appear at peak times.

---

## 11. Real Company Usage

### 11.1 Text Generation Inference

Hugging Face built Text Generation Inference (TGI) and uses it to serve large language models including on Inference Endpoints. It is open source on GitHub so you can see exactly what an LLM endpoint runs.

### 11.2 Text Embeddings Inference

Text Embeddings Inference (TEI) is Hugging Face's open source server for embedding and reranker models. Endpoints use it when you deploy models for semantic search and RAG.

### 11.3 Cloud marketplaces

Hugging Face partners with AWS Google Cloud and Microsoft Azure so the same Hub models can be deployed from their consoles as well. Inference Endpoints run on those clouds too which is why you choose a vendor and region.

### 11.4 Production architecture

A typical setup is a private Hub repo with tagged releases a staging endpoint with scale to zero and a production endpoint with at least two replicas. CI updates the revision after evaluation passes and the backend calls the production URL with a secret token.

---

## 12. Hands-on Project

### 12.1 Build a real-world application

Deploy the private ticket classifier from the Model Hub lesson as an authenticated endpoint and call it from a small script.

### 12.2 Step-by-step implementation

1. Make sure the model and tokenizer are on the Hub with a v1.0 tag.
2. List hardware with hf endpoints hardware and pick a small CPU instance.
3. Create the endpoint with create_inference_endpoint pinned to v1.0 with min_replica 0 and a short scale_to_zero_timeout to keep cost low.
4. Wait for running then send ten test tickets through endpoint.client.
5. Measure the first call after idle (cold start) and later calls.
6. Delete the endpoint when you are done.

### 12.3 Production-ready approach

A production-ready setup has separate staging and production endpoints pinned revisions authenticated or private access replica limits sized from a load test and alerts on latency and errors.

---

## 13. Production Tips & Debugging

### 13.1 Common bugs

Common bugs are an endpoint stuck in failed state because the model does not fit in memory or the task was set wrong 401 errors from a missing token on an authenticated endpoint and slow first requests on endpoints that scaled to zero.

### 13.2 Debugging techniques

Open the endpoint logs in the web UI to see container start up errors. Call endpoint.fetch() to refresh status. Try the same model locally with the pipeline API to rule out model problems before blaming the endpoint.

### 13.3 Monitoring

Watch request count latency error rate and replica count. Alert when latency rises or when replicas sit at max_replica for long periods because that means you need more capacity.

### 13.4 Logging

Log the endpoint name revision and latency for each call from your backend. Avoid logging full user inputs unless you need them and are allowed to keep them.

### 13.5 Security

Use the authenticated type at minimum and private with a cloud private link for sensitive workloads. Use a token with the least permissions for calls and keep it in a secrets manager.

### 13.6 Cost optimization

Right size hardware use scale to zero for non production endpoints pause endpoints over weekends if nobody uses them and delete old ones. Compare the monthly cost with hosted inference for low traffic features.

---

## 14. Summary

### 14.1 Key takeaways

- An Inference Endpoint runs one Hub model on dedicated hardware with its own URL.
- It can serve private fine-tuned models that shared hosted inference cannot.
- You control region hardware replicas scale to zero revision and security type.
- You pay per instance hour so pause or delete idle endpoints.

### 14.2 Important points to remember

- Scale to zero saves money but adds cold starts.
- Security types are public authenticated and private.
- The next lesson covers model serving in general which explains what runs inside each replica.

### 14.3 Quick revision

Inference Endpoints deploy a pinned Hub model revision on dedicated instances with autoscaling and access control. They cost per hour and suit private models and steady traffic. The next lesson covers model serving in general.

