# Eventarc

*Google Cloud › Messaging & Event-Driven Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-eventarc

Nitya ran DevOps at a health insurance startup in Hyderabad. Customers uploaded hospital bills and discharge papers as PDFs, about 9,000 a day, and a Python poller on a VM listed the uploads bucket every 5 minutes to find new files. Each new claim document was then sent to an OCR service and a fraud check. On paper it worked. In practice a customer often waited 8 to 12 minutes before the app said "documents received".

The bucket had grown past 3 lakh objects, so every listing took longer and cost more in Cloud Storage operations. Then one Monday the poller crashed on a malformed file name and nobody noticed for six hours. Around 4,000 claim documents sat untouched, the support team took 600 angry calls, and the operations head asked Nitya a simple question: why does the system have to keep asking whether something happened, instead of being told when it does?

That question is exactly the idea behind Eventarc. Nitya rebuilt the flow so that every upload pushed an event straight to a Cloud Run service, and the poller VM was switched off for good.

![Map of this topic. At the top is Eventarc. Below it, in a dashed box, are six parts: what Eventarc is, events routed to services. Event sources, direct, audit logs and Pub/Sub. CloudEvents, the ce headers and payload. Triggers and filters, with gcloud and Terraform. Delivery and retries, with Pub/Sub underneath. And interview questions, what they really ask.](../images/gcp-eventarc/1796027231176-146478123.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What Eventarc Actually Is

> 💡 **In one line**
> 
> Eventarc is Google Cloud's managed event router: it picks up events from Google services, audit logs, Pub/Sub and partners, matches them against triggers you define, and delivers them as CloudEvents over HTTP to targets such as Cloud Run, Workflows or GKE services.

With Eventarc your services stop polling. Something happens, such as a file landing in a bucket, a VM being created or a message being published, and the right service is called within seconds. The service only needs to accept an HTTP POST and return a 2xx status code.

There are two editions. **Eventarc Standard** is built around *triggers*: one trigger connects matching events to one destination, and it covers most needs. **Eventarc Advanced** adds a central message bus with pipelines and enrollments for larger organisations that route many event types between many teams. This lesson focuses on Eventarc Standard, the one you will use first.

> Polling asks "anything new?" every few minutes. Events say "something new" the moment it happens.

---

## 2. Where Events Come From

Eventarc Standard groups its sources into three families.

- **Direct events:** a Google service emits the event itself. Cloud Storage object events (finalized, deleted, archived, metadata updated) and Firestore document events are the common ones.
- **Cloud Audit Logs events:** any Google Cloud API call that writes an audit log entry can become an event, filtered by `serviceName` and `methodName`. That covers well over a hundred services, from Compute Engine to BigQuery.
- **Pub/Sub messages:** anything published to a Pub/Sub topic, including your own application events, can trigger a destination.

Third party partners can also publish events through Eventarc channels, but most DevOps work starts with the first three.

![Three sources at the top feed one Eventarc trigger. The sources are direct events from Cloud Storage and Firestore, audit log events from any logged API call, and Pub/Sub messages carrying your own events. The Eventarc trigger in the middle, highlighted in yellow, filters on event attributes. It can deliver to three kinds of destination: Cloud Run services and functions, shown in black, Workflows for multi step processes, and GKE or VPC HTTP endpoints for internal services.](../images/gcp-eventarc/1796027233590-163927364.png)

*Many sources, one routing layer, a few kinds of destination.*

> **Note**
> 
> Audit log events only fire if that audit log is actually written. Admin Activity logs are always on, but Data Access logs, such as reading an object, must be enabled first. If a trigger on a read operation never fires, check this before anything else.

---

## 3. CloudEvents: What Your Service Receives

Eventarc delivers every event in the **CloudEvents** format, an open CNCF standard. For HTTP delivery the event metadata arrives as headers starting with `ce-`, and the event data arrives as the JSON body.

| Header | Meaning | Example from a bucket upload |
|---|---|---|
| `ce-id` | Unique ID of this event | `11785634093412` |
| `ce-type` | What happened | `google.cloud.storage.object.v1.finalized` |
| `ce-source` | Which resource emitted it | `//storage.googleapis.com/projects/_/buckets/claims-uploads-prod` |
| `ce-subject` | The specific item | `objects/2026/11/30/claim-88213.pdf` |
| `ce-time` | When it happened | `2026-11-30T05:41:12.381Z` |

Nitya's claim reader is a small Flask app on Cloud Run. It logs the event type and object name, does its work and returns 204.

```python
import os

from flask import Flask, request

app = Flask(__name__)


@app.post("/")
def handle_event():
    event_id = request.headers.get("ce-id")
    event_type = request.headers.get("ce-type")
    data = request.get_json(silent=True) or {}
    bucket = data.get("bucket")
    name = data.get("name")
    print(f"{event_id} {event_type} gs://{bucket}/{name}")
    return ("", 204)


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", "8080")))
```

*Any 2xx reply tells Eventarc the event was handled. Anything else, or a timeout, means it will be retried.*

---

## 4. Creating a Trigger with gcloud

A trigger needs four things: where it lives, which events to match, where to send them and which service account to use. Here is the trigger Nitya created.

```bash
#!/usr/bin/env bash
set -euo pipefail

PROJECT_ID="claims-prod"
PROJECT_NUMBER="482915370661"
REGION="asia-south1"
SA="eventarc-claims@${PROJECT_ID}.iam.gserviceaccount.com"

gcloud iam service-accounts create eventarc-claims \
  --display-name="Eventarc claims trigger"

gcloud projects add-iam-policy-binding "${PROJECT_ID}" \
  --member="serviceAccount:${SA}" \
  --role="roles/eventarc.eventReceiver"

gcloud run services add-iam-policy-binding claim-reader \
  --region="${REGION}" \
  --member="serviceAccount:${SA}" \
  --role="roles/run.invoker"

gcloud projects add-iam-policy-binding "${PROJECT_ID}" \
  --member="serviceAccount:service-${PROJECT_NUMBER}@gs-project-accounts.iam.gserviceaccount.com" \
  --role="roles/pubsub.publisher"

gcloud eventarc triggers create claim-upload-trigger \
  --location="${REGION}" \
  --destination-run-service=claim-reader \
  --destination-run-region="${REGION}" \
  --event-filters="type=google.cloud.storage.object.v1.finalized" \
  --event-filters="bucket=claims-uploads-prod" \
  --service-account="${SA}"
```

*The trigger service account receives events and invokes the service. The Cloud Storage service agent needs Pub/Sub Publisher so it can emit events at all.*

Three details catch people out. For Cloud Storage triggers, the trigger `--location` must match the bucket's location, so an `asia-south1` bucket needs an `asia-south1` trigger. Every `--event-filters` flag narrows the match, so two filters mean type *and* bucket. And a new trigger can take up to two minutes to become active.

#### Checking the trigger

```bash
gcloud eventarc triggers list --location=asia-south1
```

On Nitya's project the output looks like this; your names will differ.

```plaintext
NAME                  TYPE                                      DESTINATION                     ACTIVE  LOCATION
claim-upload-trigger  google.cloud.storage.object.v1.finalized  Cloud Run service: claim-reader  Yes     asia-south1
```

#### An audit log trigger

Nitya also wanted the security team told whenever someone created a VM by hand. Compute Engine writes an Admin Activity audit log for every instance insert, so a trigger can match it.

```bash
gcloud eventarc triggers create vm-created-trigger \
  --location=global \
  --destination-run-service=security-notifier \
  --destination-run-region=asia-south1 \
  --event-filters="type=google.cloud.audit.log.v1.written" \
  --event-filters="serviceName=compute.googleapis.com" \
  --event-filters="methodName=v1.compute.instances.insert" \
  --service-account=eventarc-claims@claims-prod.iam.gserviceaccount.com
```

*A `global` location receives matching audit log events from every region.*

---

## 5. The Same Trigger in Terraform

```hcl
variable "project_id" {
  type = string
}

resource "google_service_account" "eventarc" {
  project      = var.project_id
  account_id   = "eventarc-claims"
  display_name = "Eventarc claims trigger"
}

resource "google_eventarc_trigger" "claim_upload" {
  project  = var.project_id
  name     = "claim-upload-trigger"
  location = "asia-south1"

  matching_criteria {
    attribute = "type"
    value     = "google.cloud.storage.object.v1.finalized"
  }

  matching_criteria {
    attribute = "bucket"
    value     = "claims-uploads-prod"
  }

  destination {
    cloud_run_service {
      service = "claim-reader"
      region  = "asia-south1"
    }
  }

  service_account = google_service_account.eventarc.email
}
```

*Each `matching_criteria` block is one filter, exactly like one `--event-filters` flag.*

---

## 6. Delivery, Retries and Duplicates

Eventarc Standard uses **Pub/Sub as its transport**. When you create a trigger, Eventarc creates a Pub/Sub subscription for it behind the scenes. That is where its reliability comes from.

![Flow from top to bottom. A customer uploads a claim PDF from the app. The Cloud Storage bucket records the object as finalized. The Eventarc trigger, highlighted in yellow, matches the event type and bucket name. The Pub/Sub transport holds the event and retries delivery if needed. Finally the Cloud Run service, shown in black, reads the claim within seconds.](../images/gcp-eventarc/1796027232333-415855538.png)

*The path of one upload event, from bucket to Cloud Run.*

- **Retries:** if the destination returns an error or does not answer in time, delivery is retried with exponential backoff.
- **Retention:** by default an undelivered event is kept and retried for up to 24 hours, then dropped.
- **Dead letters:** you can add a dead letter topic on the trigger's subscription so events that keep failing are parked for inspection instead of being lost.
- **At least once:** an event can occasionally be delivered more than once, so handlers must be idempotent. Store the `ce-id` or check whether the object was already processed.
- **No ordering promise:** events can arrive out of order. Never assume a delete arrives after its finalize.

> 💡 **Watch out for loops**
> 
> If the claim reader writes its output back into the same bucket it is triggered from, every write fires a new event, which writes again, which fires again. Write results to a separate bucket, or filter on a path prefix in code. A loop like this can burn through thousands of rupees of Cloud Run time in an hour.

---

## 7. Eventarc Compared with Other Options

|  | Polling a bucket | Cloud Storage notifications to Pub/Sub | Eventarc trigger | Cloud Scheduler |
|---|---|---|---|---|
| What starts work | Your loop, every few minutes | A message on a topic | A matched event | The clock |
| Delay | Minutes | Seconds | Seconds | Fixed by the schedule |
| Sources | One bucket you list | Cloud Storage only | Google services, audit logs, Pub/Sub, partners | None, time only |
| Event format | Whatever you build | Pub/Sub message with attributes | Standard CloudEvents | Your request body |
| Auth to target | Your own code | Push subscription settings | Trigger service account, IAM checked | OIDC or OAuth token |
| Best for | Almost nothing today | Simple Storage to Pub/Sub flows | Reacting to things that happen | Things that must happen at a time |

Events from Google sources carry no Eventarc charge at the time of writing; custom and third party events are billed per million. In practice the real cost is the destination's compute, which is exactly the work you wanted to do anyway.

---

## 8. Mistakes and Myths

#### Mistakes beginners make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Trigger location differs from the bucket | The trigger is rejected or never fires | Create the trigger in the bucket's location |
| Skipping Pub/Sub Publisher for the Storage agent | Trigger creation fails with a permission error | Grant `roles/pubsub.publisher` to the Storage service agent |
| Writing output to the trigger bucket | An endless event loop and a big bill | Use a separate output bucket |
| Non idempotent handlers | Duplicate OCR runs and double notifications | Deduplicate on `ce-id` or object name |
| Expecting Data Access events by default | Read triggers never fire | Enable Data Access audit logs for that service |
| Slow handlers that return late | Retries pile up while work is running | Reply fast and hand long work to a Cloud Run job |

#### Common myths

**✅ Pros**

- Reality: Eventarc delivers at least once, so duplicates are possible and must be handled.
- Reality: almost any Google Cloud API call can become an event through audit logs.
- Reality: targets stay private; the trigger's service account is checked by IAM.
- Reality: Pub/Sub sits underneath and retries failed deliveries for up to 24 hours by default.

**❌ Cons**

- Myth: each event is delivered exactly once, in order.
- Myth: only Cloud Storage and Pub/Sub can trigger anything.
- Myth: Cloud Run services must be public to receive events.
- Myth: if the service is down for ten minutes, those events are gone.

---

## 9. Nitya's Pipeline, Fixed Properly

1. **Split the buckets:** keep `claims-uploads-prod` for uploads and write OCR results to `claims-processed-prod`, so no loop is possible.
2. **Build the handler:** deploy `claim-reader` on Cloud Run with no public access, returning 204 once a claim is queued for OCR.
3. **Make it idempotent:** record each object name in Firestore and skip names already seen.
4. **Grant IAM:** give the trigger service account `eventarc.eventReceiver` and `run.invoker`, and the Storage agent `pubsub.publisher`.
5. **Create the trigger in Terraform:** type `object.v1.finalized`, bucket `claims-uploads-prod`, location `asia-south1`.
6. **Add safety nets:** a dead letter topic and an alert when it receives messages, then delete the poller VM.

Customers now see "documents received" in about 4 seconds instead of 12 minutes. On the busiest day of the next quarter, 21,000 PDFs arrived and Cloud Run simply scaled out. When the OCR vendor had a 20 minute outage, Pub/Sub held the events and retried them, and not one claim was lost. The six hour silent failure could not happen again, because there was no poller left to crash.

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is Eventarc? | Managed event routing from Google sources, audit logs and Pub/Sub to Cloud Run, Workflows or GKE, as CloudEvents |
| How do you react to any API call? | Audit log trigger filtered on `serviceName` and `methodName`, and Data Access logs if needed |
| How is delivery made reliable? | Pub/Sub transport, retries with backoff, 24 hour retention, dead letter topic |
| Can an event arrive twice? | Yes, at least once delivery, so handlers deduplicate on `ce-id` |
| Eventarc or Cloud Scheduler? | Eventarc when something happens, Cloud Scheduler when a time arrives |

#### A weak answer and a strong one

> Eventarc is a GCP service that triggers Cloud Run when something happens, like a file upload.

> Eventarc routes events from direct sources like Cloud Storage, from Cloud Audit Logs and from Pub/Sub to targets such as Cloud Run and Workflows, in CloudEvents format. Pub/Sub sits underneath, so failed deliveries retry for up to a day and can go to a dead letter topic. Delivery is at least once, so I make handlers idempotent and keep output buckets separate to avoid loops. We replaced a bucket poller that took 12 minutes with a trigger that reacts in seconds.

The strong answer names the sources, explains reliability and duplicates, mentions a real pitfall and ends with a measurable result.

---

## 11. Try This Today

This fits in the free tier and takes about 25 minutes in Cloud Shell.

- **Deploy a sample service:** `gcloud run deploy event-viewer --image=us-docker.pkg.dev/cloudrun/container/hello --region=asia-south1 --no-allow-unauthenticated`.
- **Create a bucket:** `gcloud storage buckets create gs://YOUR-UNIQUE-NAME --location=asia-south1`.
- **Create a trigger:** follow the gcloud script above with your project ID, bucket and service name.
- **Fire an event:** upload any file with `gcloud storage cp notes.txt gs://YOUR-UNIQUE-NAME/`, then open the service logs and find the request.
- **Clean up:** delete the trigger, the service and the bucket.

---

## 12. Key Takeaways

- Eventarc routes events to services so nothing has to poll.
- Sources are direct events, Cloud Audit Logs and Pub/Sub; targets include Cloud Run, Workflows and GKE.
- Events arrive as CloudEvents with `ce-` headers, and any 2xx reply acknowledges them.
- Pub/Sub underneath gives retries, 24 hour retention and dead letter topics, with at least once delivery.
- Match the trigger location to the bucket, grant the right IAM roles and never write back into the trigger bucket.
- Next up is **Dataflow**, which processes large streams and batches of data with Apache Beam, often fed by the same events and Pub/Sub topics.
