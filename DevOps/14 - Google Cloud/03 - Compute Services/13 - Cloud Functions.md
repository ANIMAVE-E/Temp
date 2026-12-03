# Cloud Functions

*Google Cloud › Compute Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-functions

Inaya was a DevOps engineer at a property listing startup in Kochi. Every listing had 10 to 30 photos taken by field agents on their phones, about 6 MB each, and the app needed small and medium thumbnails of every photo. A thumbnail service ran on two `e2-standard-4` VMs, all day, every day. It cost around ₹18,000 a month, and for most of the week it sat almost idle.

Sunday mornings were different. Agents uploaded photos from weekend site visits, often 40,000 photos between 9 AM and noon. The two VMs fell behind, the queue took up to three hours to clear, and new listings showed grey boxes instead of photos during the busiest browsing hours. Adding more VMs would make the idle weekdays even more wasteful. Inaya wanted something that cost nothing when nothing was happening and scaled up instantly when Sunday arrived.

![Map of this topic. At the top is Cloud Functions. Below it are six parts: what a function is, code that runs on events. Where it fits, compared with Cloud Run and VMs. HTTP and event triggers, with a Cloud Storage upload example. Deploy and secure, with gcloud, IAM and secrets. Scaling and cold starts, instances and limits. And interview questions, what they really ask.](../images/gcp-cloud-functions/1796026800598-844804983.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Cloud Functions Actually Are

> 💡 **In one line**
> 
> Cloud Functions is Google Cloud's functions as a service: you write a single function, choose what triggers it, and Google builds it into a container, runs it, scales it from zero to many instances and bills you only while it handles requests or events.

You do not create VMs, choose an operating system or write a Dockerfile. You give Google a few files, such as `main.py` and `requirements.txt`, and say which function to call. Google builds a container image with Cloud Build, stores it in Artifact Registry and runs it.

A note on names, because interviewers and docs mix them up. In 2024 Google renamed Cloud Functions (2nd gen) to **Cloud Run functions**, since these functions are now built on and run by Cloud Run. Older functions are called Cloud Run functions (1st gen). The `gcloud functions` commands still work, and most engineers still say Cloud Functions. This lesson uses the 2nd generation model, which is the one to choose for new work.

> A function should do one small job well, triggered by one kind of event.

---

## 2. Where Functions Fit

Functions are one of several ways to run code on Google Cloud. Choosing well saves both money and pain.

|  | Cloud Functions | Cloud Run service | GKE | Compute Engine VM |
|---|---|---|---|---|
| What you deploy | Source code for one function | Any container image | Containers on a cluster | A whole VM |
| Scales to zero | Yes | Yes | Not by default | No |
| Typical use | Glue code, event handlers, small APIs | Web apps and APIs | Many services, platform teams | Legacy apps, full OS control |
| Who manages servers | Google | Google | Shared, you manage workloads | You |
| Billing | Per request and compute time | Per request and compute time | Nodes or Autopilot pods | Per second while running |

Inaya's thumbnail job is a textbook function: one event (a photo upload), one job (resize it), long idle periods and sudden bursts.

---

## 3. HTTP Functions and Event Functions

Every function has a trigger. There are two broad kinds.

- **HTTP functions:** get an HTTPS URL and run when someone calls it. Good for webhooks, such as a payment gateway calling you, and small APIs.
- **Event functions:** run when something happens in Google Cloud, delivered through **Eventarc** as a CloudEvent. Examples: a file lands in Cloud Storage, a message arrives on Pub/Sub, a Firestore document changes.

#### Write and test an HTTP function locally

Google's open source **Functions Framework** lets you run the same code on your laptop that will run in the cloud.

```python
import functions_framework


@functions_framework.http
def hello(request):
    name = request.args.get("name", "world")
    return {"message": f"Hello {name}"}, 200
```

*The decorator marks `hello` as an HTTP function. The request is a Flask request object.*

```bash
pip install functions-framework
functions-framework --target=hello --port=8080
curl "http://localhost:8080/?name=Inaya"
```

*Run the framework in one terminal and the curl in another.*

On a laptop with Python 3.12 the curl prints this:

```plaintext
{"message":"Hello Inaya"}
```

---

## 4. From Upload to Thumbnail: An Event Function

This is the flow Inaya built. Each upload produces one event, and Google runs as many copies of the function as the events need.

![Event flow from top to bottom: an agent uploads a photo from the mobile app. The uploads bucket records the object as finalized. An Eventarc trigger, in yellow, sends a CloudEvent. Function instances, also in yellow, run from 0 to 50 on demand. They write to the thumbnails bucket, which is a separate bucket.](../images/gcp-cloud-functions/1796026801300-639945085.png)

*One upload, one event, one function call. Output goes to a different bucket.*

```python
import io

import functions_framework
from google.cloud import storage
from PIL import Image

client = storage.Client()
OUTPUT_BUCKET = "kochi-homes-thumbs"
SIZES = [(320, 240), (800, 600)]


@functions_framework.cloud_event
def make_thumbnails(cloud_event):
    data = cloud_event.data
    name = data["name"]
    if not name.lower().endswith((".jpg", ".jpeg", ".png")):
        print(f"Skipping {name}")
        return
    blob = client.bucket(data["bucket"]).blob(name)
    original = Image.open(io.BytesIO(blob.download_as_bytes()))
    out_bucket = client.bucket(OUTPUT_BUCKET)
    base = name.rsplit(".", 1)[0]
    for width, height in SIZES:
        img = original.copy()
        img.thumbnail((width, height))
        buf = io.BytesIO()
        img.convert("RGB").save(buf, format="JPEG", quality=82)
        out_bucket.blob(f"{width}x{height}/{base}.jpg").upload_from_string(
            buf.getvalue(), content_type="image/jpeg"
        )
    print(f"Thumbnails done for {name}")
```

*`main.py`. The CloudEvent data carries the bucket and object name. The storage client is created once, outside the handler, so warm instances reuse it.*

```plaintext
functions-framework==3.*
google-cloud-storage==2.*
Pillow==11.*
```

*`requirements.txt`, installed by Cloud Build during deployment.*

---

## 5. Deploying, Securing and Reading Logs

One command builds and deploys the function and creates the Eventarc trigger.

```bash
gcloud functions deploy make-thumbnails \
  --gen2 \
  --runtime=python312 \
  --region=asia-south1 \
  --source=. \
  --entry-point=make_thumbnails \
  --trigger-event-filters="type=google.cloud.storage.object.v1.finalized" \
  --trigger-event-filters="bucket=kochi-homes-uploads" \
  --memory=1Gi \
  --max-instances=50 \
  --service-account=thumbnailer@kochi-homes-prod.iam.gserviceaccount.com
```

*`--entry-point` is the Python function name. The two event filters say which event and which bucket. `--max-instances` caps how far it can scale.*

The end of the output looks like this on Inaya's project, trimmed; your IDs and URL will differ.

```plaintext
Preparing function...done.
Deploying function...
  [Build]...done
  [Service]...done
  [Trigger]...done
Done.
name: projects/kochi-homes-prod/locations/asia-south1/functions/make-thumbnails
serviceConfig:
  availableMemory: 1Gi
  maxInstanceCount: 50
  serviceAccountEmail: thumbnailer@kochi-homes-prod.iam.gserviceaccount.com
state: ACTIVE
```

#### Who the function runs as, and who can call it

- **Runtime service account:** give each function its own service account with only the roles it needs. Here that is read access on the uploads bucket and write access on the thumbnails bucket, nothing more.
- **Event plumbing:** for Cloud Storage triggers, the Cloud Storage service agent needs the Pub/Sub Publisher role, and the trigger's service account needs the Eventarc Event Receiver role and permission to invoke the function. Missing roles are the most common reason a trigger never fires.
- **HTTP access:** deploy HTTP functions with `--no-allow-unauthenticated` unless they must be public, and grant `roles/run.invoker` only to the callers that need it.
- **Secrets:** never put API keys in environment variables in plain text. Use `--set-secrets=PAYMENT_KEY=payment-key:latest` to mount a value from Secret Manager.

#### Read the logs

```bash
gcloud functions logs read make-thumbnails --region=asia-south1 --limit=3
```

```plaintext
LEVEL  NAME             TIME_UTC                 LOG
I      make-thumbnails  2026-11-29 04:12:09.231  Thumbnails done for listings/8812/kitchen.jpg
I      make-thumbnails  2026-11-29 04:12:08.917  Thumbnails done for listings/8812/hall.jpg
I      make-thumbnails  2026-11-29 04:12:08.402  Thumbnails done for listings/8812/front.jpg
```

---

## 6. Scaling, Cold Starts and Limits

Functions scale by adding instances. An instance is one running copy of your container.

![Lifecycle of a call in two rows. First row: an event arrives as an HTTP request or a CloudEvent. If a warm instance exists, it is reused at once, shown in yellow. Else there is a cold start: the instance boots and loads the code. Second row: the handler runs and is billed while working, shown in yellow, and idle instances scale back to zero, shown in black.](../images/gcp-cloud-functions/1796026801963-919739790.png)

*Cold starts happen only when no warm instance is free. Idle instances eventually go away.*

| Setting | Flag | What it controls |
|---|---|---|
| Memory and CPU | --memory, --cpu | Size of each instance, up to 32 GiB and 8 vCPUs in 2nd gen |
| Timeout | --timeout | Up to 60 minutes for HTTP functions, 9 minutes for event functions |
| Concurrency | --concurrency | Requests one instance handles at once, up to 1,000; above 1 needs at least 1 vCPU |
| Minimum instances | --min-instances | Instances kept warm to avoid cold starts, billed even when idle |
| Maximum instances | --max-instances | Upper limit that protects your bill and downstream systems |
| Retries | --retry | Event functions are retried on failure, so handlers must be safe to run twice |

A **cold start** for a Python function with Pillow usually adds one to a few seconds. For thumbnails nobody notices. For a payment webhook with a tight timeout, set `--min-instances=1` and keep imports light.

> **Note**
> 
> Event delivery is at least once. The same upload event can arrive twice, so a handler should produce the same result if it runs again. Writing a thumbnail to the same object name is naturally safe; sending an email or charging a card is not.

---

## 7. Inaya's Pipeline, Done Properly

Inaya's first version had one painful bug. It wrote thumbnails back into the uploads bucket. Each thumbnail was a new object, which fired a new event, which made thumbnails of thumbnails. In 25 minutes the function ran about 1.9 lakh times before Inaya noticed the graph and deleted the function. The fix, and the rest of the design, looked like this:

1. **Separate buckets:** uploads go to `kochi-homes-uploads`, thumbnails to `kochi-homes-thumbs`, so the function can never trigger itself.
2. **Own service account:** read on uploads, write on thumbs, and no other roles.
3. **Cap the scale:** `--max-instances=50` so a bug or a flood cannot run up the bill or overload anything downstream.
4. **Safe to repeat:** output names are derived from input names, so a retried event overwrites the same thumbnails.
5. **Alert on errors:** a log based alert fires if errors pass 2 percent in 10 minutes.
6. **Retire the VMs:** once a full Sunday ran cleanly, both thumbnail VMs were deleted.

The next Sunday, 41,000 photos arrived between 9 AM and noon. Every thumbnail was ready within a few seconds of upload, the function peaked at 38 instances, and the monthly cost for thumbnails fell from about ₹18,000 to under ₹2,000.

> 💡 **What changed**
> 
> Inaya stopped paying for servers to wait for work. The work itself, each upload, now starts the compute, and the compute disappears when the work is done. The only new discipline was designing for retries, limits and loops.

---

## 8. Common Myths

**✅ Pros**

- Reality: functions are a good fit for short, event driven jobs and small APIs, not for every workload.
- Reality: you still own IAM, secrets, limits and idempotency; serverless removes servers, not responsibility.
- Reality: 2nd gen functions can run up to 60 minutes for HTTP and handle many requests per instance.
- Reality: min instances and light imports keep cold starts small for latency sensitive paths.

**❌ Cons**

- Myth: serverless means every service should become a function.
- Myth: serverless means nothing to configure or secure.
- Myth: functions can only run for a few seconds, one request at a time.
- Myth: cold starts make functions unusable for user facing APIs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing output to the trigger bucket | The function triggers itself in an endless loop | Write to a separate output bucket |
| No max instances | A bug or traffic flood scales cost and load without limit | Always set --max-instances |
| Using the default service account | The function gets far more access than it needs | Create one service account per function |
| Handlers that are not idempotent | Retries send duplicate emails or charges | Make repeat runs produce the same result |
| Creating clients inside the handler | Every call pays connection setup time | Create clients once at module level |
| Public HTTP functions by default | Anyone on the internet can call them | Use --no-allow-unauthenticated and grant run.invoker |

---

## 10. Interview Questions on This Topic

Serverless questions are common in cloud and DevOps rounds, often as part of a design question.

| Question | What a strong answer includes |
|---|---|
| What is Cloud Functions? | Functions as a service, triggers, scale to zero, now Cloud Run functions in 2nd gen |
| HTTP vs event functions? | HTTPS URL versus Eventarc CloudEvents from Storage, Pub/Sub, Firestore and more |
| What is a cold start and how do you reduce it? | New instance startup; min instances, light imports, concurrency |
| How do you handle retries? | At least once delivery, idempotent handlers, dead letter or alerting |
| Functions or Cloud Run? | One small event handler versus a full container app with many routes |

#### A weak answer and a strong one

> Cloud Functions is serverless, so you just write code and Google handles everything, and it is cheap.

> Cloud Functions, now Cloud Run functions, runs a single function on HTTP or Eventarc triggers and scales from zero, billing only for work done. I replaced two always on thumbnail VMs with a Cloud Storage triggered function. I wrote output to a separate bucket to avoid a trigger loop, capped max instances at 50, gave it its own service account and made it idempotent because events are delivered at least once. Cost fell from about ₹18,000 to under ₹2,000 a month.

The strong answer names the trigger model, the production safeguards and a measured result.

---

## 11. Try This Today

This fits inside the free tier, which includes 2 million requests a month. Delete everything afterwards.

- **Locally:** write the `hello` function above and run it with `functions-framework --target=hello`.
- **Deploy:** `gcloud functions deploy hello --gen2 --runtime=python312 --region=asia-south1 --source=. --entry-point=hello --trigger-http --no-allow-unauthenticated`.
- **Call it securely:** `curl -H "Authorization: Bearer $(gcloud auth print-identity-token)" FUNCTION_URL`, using the URL from the deploy output.
- **Clean up:** read the logs with `gcloud functions logs read hello --region=asia-south1`, then run `gcloud functions delete hello --region=asia-south1`.

---

## 12. Key Takeaways

- Cloud Functions runs one function per deployment on HTTP or event triggers, scaling from zero and billing only for work done.
- 2nd gen functions are now called Cloud Run functions and run on Cloud Run under the hood.
- Event functions get CloudEvents through Eventarc and must be idempotent, because delivery is at least once.
- Always set max instances, use a dedicated service account, and keep secrets in Secret Manager.
- Never write output where it can trigger the same function again.
- Next up is **Cloud Run**, which runs any container as a serverless service, for when one function is no longer enough.
