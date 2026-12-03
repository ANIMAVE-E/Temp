# Signed URLs

*Google Cloud › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/gcp-signed-urls

Arjun ran the platform team at a small edtech startup in Pune that sold Class 11 and 12 notes, PDFs and short revision videos to about 40,000 students. All the files sat in one Cloud Storage bucket, and to keep things simple the bucket was public. The app simply showed a link like `https://storage.googleapis.com/notes-public/class12/physics-ch4.pdf`, and the student tapped it.

In October the Google Cloud bill arrived and the internet egress line had jumped from about ₹14,000 to ₹2.1 lakh. Arjun dug into the access logs and found the reason in ten minutes. The links had been pasted into dozens of Telegram groups. Anyone could download any file, forever, without paying, and the startup was paying for 23 TB of downloads it never sold. Worse, paid sign ups had dropped 18% that month.

Arjun could not just lock the bucket, because the app needed students to download files directly. Pushing every PDF and video through the backend would have meant bigger Cloud Run instances and slower downloads. The answer was a feature that had been there all along: **signed URLs**.

![Map of this topic. A black header node reads Signed URLs and points to six parts. Top row: what a signed URL is, temporary access to one object, in yellow; anatomy of the URL, the X-Goog parameters; and how signing works, keys, signBlob and IAM. Bottom row: uploads with PUT, content type and CORS, in yellow; Arjun's bandwidth bill, fixed with short links; and interview questions, what they really ask, in grey.](../images/gcp-signed-urls/1796026509212-819507331.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Signed URL Is

> 💡 **In one line**
> 
> A signed URL is a normal Cloud Storage URL with a cryptographic signature and an expiry time in its query string, so anyone holding it can perform one specific action, such as GET or PUT, on one specific object until it expires, without needing their own Google account or IAM role.

The person who creates the URL is the one with permission. Usually that is a service account your backend runs as. The backend decides who deserves access, signs a URL for that one object, and hands it out. The student's browser then talks to Cloud Storage directly.

- **Scoped to one object:** a URL for `physics-ch4.pdf` cannot be edited to fetch `chemistry-ch2.pdf`. Changing any part of the URL breaks the signature.
- **Scoped to one HTTP method:** a URL signed for GET cannot be used to PUT or DELETE.
- **Time limited:** V4 signed URLs can live for at most 7 days. Most real apps use 5 to 60 minutes.
- **Bound to the signer:** the URL only works while the signing service account still has permission on the object.

> A signed URL is a temporary permission slip. Your backend writes it, Cloud Storage reads it.

---

## 2. Anatomy of a V4 Signed URL

Cloud Storage supports two signing schemes, V2 and V4. V2 is legacy. Everything new should use V4, which is what the current tools and client libraries generate. A V4 URL looks long and scary, but every part has a job.

```plaintext
https://storage.googleapis.com/notes-private-pune/class12/physics-ch4.pdf
?X-Goog-Algorithm=GOOG4-RSA-SHA256
&X-Goog-Credential=notes-api%40notes-prod.iam.gserviceaccount.com%2F20261130%2Fauto%2Fstorage%2Fgoog4_request
&X-Goog-Date=20261130T051500Z
&X-Goog-Expires=900
&X-Goog-SignedHeaders=host
&X-Goog-Signature=5b1e9c0f...a41d
```

*A real URL is one line. It is split here so you can read it. The signature is shortened.*

| Parameter | What it holds | Why it matters |
|---|---|---|
| X-Goog-Algorithm | GOOG4-RSA-SHA256 for service account keys | Tells Cloud Storage how to verify the signature |
| X-Goog-Credential | Signer email, date, location and service | Identifies whose permissions the URL borrows |
| X-Goog-Date | Time of signing in UTC | Start of the validity window |
| X-Goog-Expires | Lifetime in seconds, here 900 | Up to 604800 seconds, which is 7 days |
| X-Goog-SignedHeaders | Headers included in the signature | A client must send exactly these header values |
| X-Goog-Signature | Hex encoded RSA signature | Proves the URL was not edited after signing |

If someone changes the object path, the method, the expiry or a signed header, Cloud Storage computes a different string to sign and rejects the request. If the clock passes `X-Goog-Date` plus `X-Goog-Expires`, the request is rejected as expired.

---

## 3. How Signing Works: Keys, signBlob and Permissions

To sign, you need a private key that belongs to a service account. There are two ways to get a signature.

- **A downloaded JSON key:** the private key sits in a file and the library signs locally. It works, but a leaked key file is a serious incident, and many organisations block key creation with the org policy constraint `iam.disableServiceAccountKeyCreation`.
- **The IAM signBlob API:** your code sends the bytes to sign to the IAM Service Account Credentials API, and Google signs them with a Google managed key. No key file ever exists. This is the right choice on Cloud Run, GKE and Compute Engine.

For signBlob, the calling identity needs the `iam.serviceAccounts.signBlob` permission on the service account, which comes with `roles/iam.serviceAccountTokenCreator`. If the backend signs as its own service account, it needs that role on itself. Separately, the service account needs the storage role for the action: `roles/storage.objectViewer` for GET URLs, `roles/storage.objectCreator` for PUT URLs.

![Download flow in two rows. First row: the student app asks for chapter 4. The Cloud Run API checks login and plan. IAM signBlob signs the URL, highlighted in yellow. Second row: the browser GETs the signed URL. Cloud Storage checks the signature and expiry, highlighted in yellow. Below it, the PDF streams straight from the bucket, shown in black.](../images/gcp-signed-urls/1796026511157-874004345.png)

*The backend only decides and signs. The heavy bytes never pass through it.*

> **Note**
> 
> Google documents a 12 hour practical limit for URLs signed through impersonation or signBlob, because the Google managed signing keys rotate. If you truly need multi day links, that is a sign to rethink the design rather than to download a key file.

---

## 4. Creating a Signed URL From the Command Line

The current tool is `gcloud storage sign-url`. The older `gsutil signurl` still exists, but gsutil is a legacy tool and new scripts should use gcloud storage. The cleanest way from a laptop or Cloud Shell is impersonation, so no key file is needed.

```bash
gcloud storage sign-url gs://notes-private-pune/class12/physics-ch4.pdf \
  --impersonate-service-account=notes-api@notes-prod.iam.gserviceaccount.com \
  --duration=15m \
  --http-verb=GET
```

*`--duration` accepts values like 15m, 2h or 1d. `--http-verb` defaults to GET.*

On Cloud Shell the output looks roughly like this; the signature and times will differ.

```plaintext
---
expiration: '2026-11-30 05:30:00'
http_verb: GET
resource: gs://notes-private-pune/class12/physics-ch4.pdf
signed_url: https://storage.googleapis.com/notes-private-pune/class12/physics-ch4.pdf?X-Goog-Algorithm=GOOG4-RSA-SHA256&X-Goog-Credential=...&X-Goog-Signature=5b1e9c...
```

Test it from any machine with curl. No login, no token.

```bash
curl -s -o physics-ch4.pdf -w '%{http_code}\n' "$SIGNED_URL"
```

```plaintext
200
```

Run the same command 16 minutes later and Cloud Storage refuses it. Edit one character of the object name and you get a signature error instead.

```plaintext
<?xml version='1.0' encoding='UTF-8'?><Error><Code>SignatureDoesNotMatch</Code><Message>Access denied.</Message><Details>The request signature we calculated does not match the signature you provided. Check your Google secret key and signing method.</Details></Error>
```

---

## 5. Signed URLs in Your Backend, Including Uploads

In production the URL comes from your API, right after it checks that the student is logged in and has paid. This Python module runs on Cloud Run with the `google-cloud-storage` library. It passes `service_account_email` and `access_token`, which makes the library sign through signBlob instead of looking for a key file.

```python
import datetime

import google.auth
from google.auth.transport import requests as g_requests
from google.cloud import storage

BUCKET = "notes-private-pune"

credentials, project = google.auth.default()
client = storage.Client(credentials=credentials, project=project)


def _fresh_token():
    credentials.refresh(g_requests.Request())
    return credentials.service_account_email, credentials.token


def download_url(object_name: str) -> str:
    email, token = _fresh_token()
    blob = client.bucket(BUCKET).blob(object_name)
    return blob.generate_signed_url(
        version="v4",
        expiration=datetime.timedelta(minutes=15),
        method="GET",
        response_disposition="inline",
        service_account_email=email,
        access_token=token,
    )


def upload_url(object_name: str, content_type: str) -> str:
    email, token = _fresh_token()
    blob = client.bucket(BUCKET).blob(object_name)
    return blob.generate_signed_url(
        version="v4",
        expiration=datetime.timedelta(minutes=10),
        method="PUT",
        content_type=content_type,
        service_account_email=email,
        access_token=token,
    )
```

*`download_url` serves a paid file. `upload_url` lets a teacher upload a scanned answer sheet directly.*

#### Uploading with a PUT URL

Because `content_type` was part of the signature, the client must send exactly that `Content-Type` header. That is a feature: a URL meant for a JPEG cannot be used to upload an executable with a different type.

```bash
curl -X PUT -H "Content-Type: image/jpeg" --upload-file sheet-17.jpg "$UPLOAD_URL"
```

![Upload flow from top to bottom. The app asks the API for an upload URL, sending the file name and image/jpeg. The API signs a PUT URL valid for 10 minutes with a fixed content type, highlighted in yellow. The browser sends the PUT and the file goes direct to the bucket. Cloud Storage checks the signature, headers, expiry and CORS, highlighted in yellow. The object is stored and the API never touched the bytes, shown in black.](../images/gcp-signed-urls/1796026513826-208874610.png)

*Direct uploads keep large files off your API servers.*

#### CORS for browser uploads

A browser will block a PUT to `storage.googleapis.com` from your web app unless the bucket has a CORS policy. Save this as `cors.json`:

```json
[
  {
    "origin": ["https://app.example.in"],
    "method": ["GET", "PUT"],
    "responseHeader": ["Content-Type"],
    "maxAgeSeconds": 3600
  }
]
```

```bash
gcloud storage buckets update gs://notes-private-pune --cors-file=cors.json
```

For HTML form uploads with size limits, Cloud Storage also supports **signed POST policy documents**, generated in Python with `generate_signed_post_policy_v4`. They let you add conditions such as a maximum file size, which a plain PUT URL cannot enforce.

---

## 6. Choosing the Right Way to Share an Object

| Method | Who can access | Best for |
|---|---|---|
| IAM role on the bucket | Named Google identities only | Staff, services, other projects |
| Public object (allUsers) | Anyone on the internet, forever | Website logos, open datasets |
| Signed URL | Anyone holding the URL, until expiry | One paid file, one upload, one report |
| Signed POST policy | A browser form, with conditions | Uploads with size or prefix limits |
| Cloud CDN signed URLs or cookies | Users of a CDN backed site | Heavy video served from edge caches |

Cloud CDN signed URLs use a separate signing key that you attach to a backend bucket or backend service. They are not interchangeable with Cloud Storage V4 signed URLs. If Arjun later moves revision videos behind Cloud CDN, signed cookies let one check cover all the video segments of a lesson.

---

## 7. Arjun's Fix, Step by Step

1. **Copy** all files to a new bucket, `notes-private-pune`, so the old public links die cleanly.
2. **Remove public access** by dropping the allUsers binding and enforcing public access prevention.
3. **Grant the API service account** objectViewer and objectCreator on the bucket, and Token Creator on itself.
4. **Change the app** so tapping a file calls `/files/:id/url`, which checks the subscription and returns a 15 minute signed URL.
5. **Add CORS** for the web app origin so teachers can upload directly.
6. **Watch** egress in Billing reports for a week and alert on unusual spikes.

```bash
#!/usr/bin/env bash
set -euo pipefail
PROJECT="notes-prod"
BUCKET="gs://notes-private-pune"
SA="notes-api@${PROJECT}.iam.gserviceaccount.com"

gcloud storage buckets remove-iam-policy-binding "$BUCKET" \
  --member=allUsers --role=roles/storage.objectViewer
gcloud storage buckets update "$BUCKET" --public-access-prevention
gcloud storage buckets add-iam-policy-binding "$BUCKET" \
  --member="serviceAccount:${SA}" --role=roles/storage.objectViewer
gcloud storage buckets add-iam-policy-binding "$BUCKET" \
  --member="serviceAccount:${SA}" --role=roles/storage.objectCreator
gcloud iam service-accounts add-iam-policy-binding "$SA" \
  --member="serviceAccount:${SA}" --role=roles/iam.serviceAccountTokenCreator
gcloud storage buckets update "$BUCKET" --cors-file=cors.json
```

*The setup script Arjun ran once. Public access prevention does not block signed URLs, because a signed request is an authenticated request.*

In November egress fell to 3.1 TB and the bill line dropped to about ₹31,000. Links pasted into Telegram now showed an expired error within 15 minutes, and paid sign ups recovered over the next two months.

> 💡 **What changed**
> 
> Arjun did not add a CDN or a new service. The files, the bucket region and the app stayed the same. The only change was who decides access: before, the URL itself was the permission forever; after, the backend decided every time and the URL was only a short lived proof of that decision.

---

## 8. Common Myths

**✅ Pros**

- Reality: a signed URL is a bearer token, so anyone holding it can use it until it expires.
- Reality: you cannot revoke one URL; you revoke the signer's permission or wait for expiry.
- Reality: signed URLs work with public access prevention and uniform bucket level access.
- Reality: signBlob lets Cloud Run and GKE sign without any downloaded key file.

**❌ Cons**

- Myth: only the user the URL was made for can open it.
- Myth: you can cancel a single signed URL from the console.
- Myth: the bucket must be public for signed URLs to work.
- Myth: you need a JSON key file to create signed URLs.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Using 7 day expiry by default | Leaked links work for a week | Use minutes, and sign again on each request |
| Shipping a JSON key in the container | Anyone with the image can sign anything | Use signBlob with the runtime service account |
| Forgetting Token Creator on the signer | Signing fails with a 403 on signBlob | Grant roles/iam.serviceAccountTokenCreator |
| Client sends a different Content-Type | PUT fails with SignatureDoesNotMatch | Send exactly the header you signed |
| No CORS on the bucket | Browser blocks the upload before it starts | Set a CORS policy for your app origin |
| Caching signed URLs in the app for days | Users see expired errors | Fetch a fresh URL when the user opens the file |

---

## 10. Interview Questions on This Topic

| Question | What a strong answer includes |
|---|---|
| What is a signed URL? | Time limited access to one object and one method, signed by a service account |
| How long can it be valid? | V4 up to 7 days, shorter in practice, 12 hours when signed with Google managed keys |
| How do you sign on Cloud Run? | signBlob through the IAM Credentials API, Token Creator role, no key file |
| How do you revoke one? | You cannot revoke a single URL; remove the signer's access or rotate its key |
| Signed URL or IAM? | IAM for known identities, signed URLs for temporary access by anyone |

#### A weak answer and a strong one

> A signed URL is a link that lets people download a file from a private bucket.

> A signed URL carries a V4 signature from a service account, scoped to one object and one HTTP method, with an expiry in seconds. My backend checks the user, signs through the IAM signBlob API so no key file exists, and returns a 15 minute URL. Since it is a bearer token, I keep expiry short. At my last project this cut a ₹2 lakh egress bill caused by public links shared on Telegram.

The strong answer covers scope, expiry, how signing works without keys, the bearer token risk, and a real result.

---

## 11. Try This Today

This takes about 20 minutes in Cloud Shell and stays inside the free tier if you use a small file in a US region bucket.

- **Create a bucket:** `gcloud storage buckets create gs://YOUR-NAME-signed-lab --location=us-central1 --uniform-bucket-level-access` and upload any small PDF.
- **Create a service account:** make `signer-lab`, give it objectViewer on the bucket, and give your own user Token Creator on it.
- **Sign a URL:** run `gcloud storage sign-url` with `--impersonate-service-account` and `--duration=2m`.
- **Test it:** open the URL in a private browser window, wait three minutes, and refresh to see it expire. Then edit one letter of the object name and note the error.
- **Clean up:** delete the bucket and the service account.

---

## 12. Key Takeaways

- A signed URL grants one method on one object until it expires, with no Google account needed by the user.
- Use V4 signing; it allows up to 7 days, but real apps use minutes.
- On Cloud Run, GKE and Compute Engine, sign through signBlob with Token Creator instead of a key file.
- PUT URLs lock the Content-Type, and browser uploads need a CORS policy on the bucket.
- Signed URLs are bearer tokens and cannot be revoked one by one, so keep them short.
- Next up is **Archive & Coldline Storage**, which shows how to store rarely read data for a fraction of the cost and what you pay when you do read it.
