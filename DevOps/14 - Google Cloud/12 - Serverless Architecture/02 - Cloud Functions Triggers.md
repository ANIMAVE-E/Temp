# Cloud Functions Triggers

*Google Cloud › Serverless Architecture*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-cloud-functions-triggers

Parth was a DevOps engineer at a logistics company in Ahmedabad that delivered parcels for online sellers across Gujarat. Every delivery ended with the rider uploading a signed proof of delivery PDF to a Cloud Storage bucket, around 25,000 files a day. A cron job on a small VM ran `gcloud storage ls` every 10 minutes, compared the list with a text file of already processed names and handed new PDFs to an invoicing script.

It mostly worked, which made it dangerous. When the bucket listing took longer than usual, two cron runs overlapped and some sellers got the same invoice twice. When the VM rebooted for patches, files waited 40 minutes. The finance team counted 312 duplicate invoices in one month. Parth decided to stop asking the bucket what was new and let the bucket say so itself, using a Cloud Functions trigger. The first attempt went badly, and that story comes later in this lesson.

![Map of this topic. At the top is Cloud Functions Triggers. Below it are six parts: what a trigger is, what starts your code. HTTP triggers, a URL you can call. Storage triggers, react to uploads. Pub/Sub and Firestore, messages and documents. Retries and loops, safe event handling. And interview questions, what they really ask.](../images/gcp-cloud-functions-triggers/1796027259081-305000338.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Trigger Actually Is

> 💡 **In one line**
> 
> A trigger is the rule that decides when a Cloud Function runs: either an HTTP request to the function's URL, or an event such as a file landing in a bucket, a message on a Pub/Sub topic or a Firestore document changing, delivered to the function through Eventarc.

Every function has exactly one trigger, chosen when you deploy it. Google renamed Cloud Functions (2nd gen) to **Cloud Run functions** in 2024, and the trigger model is the same under both names. This lesson uses the 2nd gen model and the `gcloud functions` commands, which still work.

There are only two shapes of function. An **HTTP function** receives a request and must send a response. An **event driven function** receives a CloudEvent, a standard envelope with fields like `id`, `source`, `type` and `data`, and returns nothing. If it finishes without an error, the event counts as handled.

> Do not poll for change. Let the thing that changed tell you.

---

## 2. The Trigger Types at a Glance

| Trigger | Fires when | gcloud flag | Typical use |
|---|---|---|---|
| HTTP | Someone calls the function URL | --trigger-http | Webhooks, small APIs, Cloud Scheduler jobs |
| Cloud Storage | An object is finalized, deleted, archived or has metadata updated | --trigger-bucket or event filters | Process uploads, generate thumbnails |
| Pub/Sub | A message is published to a topic | --trigger-topic | Fan out work, decouple services |
| Firestore | A document is created, updated, deleted or written | event filters plus a path pattern | Send emails, keep counters in sync |
| Other Google events | An API call shows up in Cloud Audit Logs | event filters with type google.cloud.audit.log.v1.written | React to IAM or resource changes |

All event triggers in 2nd gen are Eventarc triggers underneath. The flags above are shortcuts that create the Eventarc trigger for you.

---

## 3. HTTP Triggers

Parth's support team needed a quick way to check whether an invoice was ready. A tiny HTTP function was enough.

```python
import functions_framework


@functions_framework.http
def invoice_status(request):
    shipment_id = request.args.get("shipment")
    if not shipment_id:
        return {"error": "shipment is required"}, 400
    return {"shipment": shipment_id, "invoice": "ready"}, 200
```

*main.py: the decorator marks an HTTP function, and request is a Flask request object.*

```bash
gcloud functions deploy invoice-status \
  --gen2 \
  --runtime=python312 \
  --region=asia-south1 \
  --source=. \
  --entry-point=invoice_status \
  --trigger-http \
  --no-allow-unauthenticated

curl -H "Authorization: Bearer $(gcloud auth print-identity-token)" \
  "https://asia-south1-parcelpath-prod.cloudfunctions.net/invoice-status?shipment=AMD-88213"
```

*--no-allow-unauthenticated keeps the URL private. Callers need roles/run.invoker and must send an identity token.*

```plaintext
{"invoice":"ready","shipment":"AMD-88213"}
```

HTTP functions can run for up to 60 minutes per request. They are never retried by the platform, so the caller decides what to do when a request fails.

---

## 4. How Event Triggers Work Underneath

When you deploy an event driven function, Google creates an Eventarc trigger with filters, plus a Pub/Sub topic and subscription that carry events to your function. You do not manage those pieces, but knowing they exist explains permissions and retries.

![Event path from top to bottom: an invoice is uploaded and the object is finalized in the bucket. The Cloud Storage service agent publishes the event. The Eventarc trigger, highlighted in yellow, filters on event type and bucket. The Pub/Sub transport holds and delivers the event. Finally the function runs and receives a CloudEvent.](../images/gcp-cloud-functions-triggers/1796027260375-171262306.png)

*Storage events travel through Eventarc and Pub/Sub before your code sees them.*

- **Storage service agent:** a Google managed account that needs `roles/pubsub.publisher` so it can publish bucket events.
- **Trigger service account:** the identity Eventarc uses to call your function. It needs `roles/eventarc.eventReceiver` and `roles/run.invoker`.
- **Trigger location:** for Storage triggers, it must match the bucket's location, such as `asia-south1`.

---

## 5. Cloud Storage Triggers

This is the function that replaced Parth's cron job. Note the output bucket and the check at the top; both matter in section 7.

```python
import functions_framework
from google.cloud import storage

client = storage.Client()
OUTPUT_BUCKET = "parcelpath-invoices-processed"


@functions_framework.cloud_event
def process_invoice(cloud_event):
    data = cloud_event.data
    name = data["name"]
    if not name.endswith(".pdf"):
        print(f"Skipping {name}")
        return
    out = client.bucket(OUTPUT_BUCKET).blob(name)
    if out.exists():
        print(f"Already processed {name}, event {cloud_event['id']}")
        return
    src = client.bucket(data["bucket"]).blob(name)
    out.upload_from_string(src.download_as_bytes(), content_type="application/pdf")
    print(f"Processed {name} ({data['size']} bytes)")
```

*cloud_event.data holds the object's bucket, name, size and more.*

```bash
SERVICE_AGENT="$(gcloud storage service-agent --project=parcelpath-prod)"
gcloud projects add-iam-policy-binding parcelpath-prod \
  --member="serviceAccount:${SERVICE_AGENT}" \
  --role="roles/pubsub.publisher"

gcloud functions deploy process-invoice \
  --gen2 \
  --runtime=python312 \
  --region=asia-south1 \
  --source=. \
  --entry-point=process_invoice \
  --trigger-event-filters="type=google.cloud.storage.object.v1.finalized" \
  --trigger-event-filters="bucket=parcelpath-pod-uploads" \
  --trigger-location=asia-south1 \
  --trigger-service-account=invoice-trigger@parcelpath-prod.iam.gserviceaccount.com \
  --retry
```

*Grant the Storage service agent its publisher role once per project, then deploy with two event filters and retries turned on.*

`finalized` fires when a new object is fully written, including when an existing name is overwritten. The other Storage event types are `deleted`, `archived` and `metadataUpdated`.

---

## 6. Pub/Sub, Firestore and Scheduled Triggers

#### Pub/Sub

After an invoice is processed, the invoicing system publishes a message to `shipment-delivered`. A second function sends the customer an SMS. The message body arrives base64 encoded.

```python
import base64
import json

import functions_framework


@functions_framework.cloud_event
def notify_customer(cloud_event):
    payload = base64.b64decode(cloud_event.data["message"]["data"]).decode()
    event = json.loads(payload)
    print(f"Delivery SMS queued for shipment {event['shipmentId']}")
```

```bash
gcloud functions deploy notify-customer \
  --gen2 --runtime=python312 --region=asia-south1 \
  --source=. --entry-point=notify_customer \
  --trigger-topic=shipment-delivered

gcloud pubsub topics publish shipment-delivered \
  --message='{"shipmentId":"AMD-88213","status":"DELIVERED"}'

gcloud functions logs read notify-customer --region=asia-south1 --limit=1
```

```plaintext
messageIds:
- '13283490812739812'
LEVEL  NAME             TIME_UTC                 LOG
I      notify-customer  2026-11-29 06:41:12.508  Delivery SMS queued for shipment AMD-88213
```

*Output from the publish command, then the log line a few seconds later. Your IDs and times will differ.*

#### Firestore

Firestore triggers use event filters plus a path pattern. The event data is protobuf encoded, so in Python you decode it with the `google-events` package.

```bash
gcloud functions deploy on-shipment-write \
  --gen2 --runtime=python312 --region=asia-south1 \
  --source=. --entry-point=on_shipment_write \
  --trigger-event-filters="type=google.cloud.firestore.document.v1.written" \
  --trigger-event-filters="database=(default)" \
  --trigger-event-filters-path-pattern="document=shipments/{shipmentId}" \
  --trigger-location=asia-south1
```

#### Schedules

There is no schedule trigger type. You point Cloud Scheduler at an HTTP function, using an OIDC token so the function can stay private.

```bash
gcloud scheduler jobs create http daily-summary \
  --location=asia-south1 \
  --schedule="0 23 * * *" \
  --time-zone="Asia/Kolkata" \
  --uri="https://asia-south1-parcelpath-prod.cloudfunctions.net/daily-summary" \
  --http-method=POST \
  --oidc-service-account-email=scheduler-invoker@parcelpath-prod.iam.gserviceaccount.com
```

*Runs at 11 PM India time every day. The service account needs run.invoker on the function.*

---

## 7. Retries, Idempotency and the Loop That Cost ₹6,500

Parth's first version of `process_invoice` wrote the stamped PDF back into the *same* upload bucket. Every write was a new `finalized` event, which triggered the function again, which wrote again. In 40 minutes it ran about 2.3 lakh times before Parth noticed the invocation graph and deleted the function. The bill for that hour was about ₹6,500.

Two rules came out of that hour. Never write output to the bucket that triggers you. And because events are delivered **at least once**, the same event can arrive twice, so the handler must be safe to run twice.

![Retry flow in two rows. First row, left to right: an event is delivered, at least once. The handler process_invoice runs. The handler fails with an exception or timeout. Second row: if retry is enabled, the event is redelivered with backoff. Finally the idempotent handler skips duplicates, shown as the outcome.](../images/gcp-cloud-functions-triggers/1796027261503-294832012.png)

*Retries are only safe when running the handler twice does no harm.*

- **--retry:** event driven functions are not retried by default. With `--retry`, a failed event is redelivered with backoff until it succeeds or its retry window runs out.
- **Idempotency:** check whether the work is already done before doing it. Here, the output object existing means the invoice was handled.
- **Timeouts:** event driven functions can run for at most 9 minutes. Long jobs belong in Cloud Run jobs or Workflows.
- **Poison events:** an event that always fails will retry again and again. Log it, and return without raising for errors that a retry cannot fix.

The fixed rollout took one afternoon:

1. Create a separate output bucket, `parcelpath-invoices-processed`.
2. Add the output exists check to the handler and filter to `.pdf` files only.
3. Deploy with `--retry` and `--max-instances=40` to cap the blast radius.
4. Move SMS sending to a Pub/Sub triggered function so a slow SMS gateway never delays invoices.
5. Replace the 10 minute cron VM with the trigger, and delete the VM.

A month later the finance team counted zero duplicate invoices, and the median time from upload to invoice dropped from about 6 minutes to 4 seconds.

> 💡 **What changed**
> 
> The work itself was the same PDF processing. What changed was who decides when it runs: the bucket announces each file exactly when it lands, and the handler is written to expect repeats.

---

## 8. Common Myths

**✅ Pros**

- Reality: events are delivered at least once, so duplicates can happen and handlers must handle them.
- Reality: retries are off by default for event driven functions; you opt in with --retry.
- Reality: schedules come from Cloud Scheduler calling an HTTP function.
- Reality: one function has one trigger; deploy another function for another event.

**❌ Cons**

- Myth: each event reaches the function exactly once.
- Myth: a failed event is always retried automatically.
- Myth: you can attach a cron schedule directly to a function.
- Myth: a single function can listen to a bucket and a topic together.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Writing output to the trigger bucket | Infinite loop and a big bill | Use a separate output bucket or a prefix check |
| Missing publisher role for the Storage agent | Deploy fails or no events arrive | Grant roles/pubsub.publisher to the Storage service agent |
| Trigger location different from bucket | Deploy error about location | Set --trigger-location to the bucket's location |
| Turning on --retry without idempotency | Duplicate invoices, emails or payments | Check if the work is done, keyed on the object or event id |
| Raising errors for bad input forever | Endless retries of an event that cannot succeed | Log and return for permanent failures |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What trigger types do Cloud Functions support? | HTTP, and event triggers via Eventarc: Storage, Pub/Sub, Firestore, Audit Logs and more |
| How do you run a function on a schedule? | Cloud Scheduler HTTP job with an OIDC token, or a Pub/Sub target |
| What delivery guarantee do events have? | At least once, so handlers must be idempotent |
| How do retries work? | Off by default, --retry for event functions, never for HTTP |
| How would you avoid a recursive trigger? | Separate output bucket, prefix filters, max instances as a safety cap |

#### A weak answer and a strong one

> Cloud Functions can be triggered by HTTP or by events, and they retry automatically if something goes wrong.

> A function has one trigger. HTTP functions get a URL and are never retried. Event functions receive CloudEvents through Eventarc, from sources like Storage, Pub/Sub and Firestore. Delivery is at least once and retries are opt in with --retry, so I make handlers idempotent. Once I hit a recursive loop writing back to the trigger bucket, so now outputs always go to a separate bucket.

The strong answer is accurate on retries, shows the mechanism and admits a real mistake that the candidate learned from.

---

## 11. Try This Today

This takes about 30 minutes and fits in the free tier of a new Google Cloud project.

- **Buckets:** create two buckets in `asia-south1`: one for uploads and one for output.
- **Function:** deploy a Storage triggered function that copies each new file to the output bucket and logs its size.
- **Test:** run `gcloud storage cp test.pdf gs://YOUR-UPLOADS/` and read the logs with `gcloud functions logs read`.
- **Duplicate:** upload the same file again and confirm your idempotency check logs *Already processed*.
- **Clean up:** delete the function and both buckets.

---

## 12. Key Takeaways

- Each function has exactly one trigger: HTTP, or an event delivered through Eventarc.
- Storage, Pub/Sub and Firestore triggers create Eventarc triggers and Pub/Sub plumbing for you.
- Events arrive at least once, retries are opt in, and handlers must be idempotent.
- Never write output into the bucket that triggers the function.
- Schedules come from Cloud Scheduler calling a private HTTP function with an OIDC token.
- Next up is **Eventarc-Driven Serverless**, which uses Eventarc directly to route events from many sources to Cloud Run services, functions and Workflows.
