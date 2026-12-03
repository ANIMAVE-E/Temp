# Presigned URLs

*AWS › Storage Services*

Source: https://algorithmxlr8.io/devops/engineering/home/topic/aws-presigned-urls

Harsh ran infrastructure at an online exam startup in Indore. Twice a year, about 9,000 engineering students submitted practical exams as screen recordings, each around 250 MB, all inside a 3 hour window. Every upload went through the company's Django API on EC2, which received the file and then wrote it to S3. During the November exam, the API servers sat at 95% CPU, Nginx timed out long uploads, and 18% of students saw a failed upload in the final hour. The team added four more instances in a panic, which cost about ₹38,000 extra that month.

A week later came a worse problem. Results were PDFs in an S3 prefix that had been made public so students could download them. One student noticed the file names were just roll numbers, changed the number in the link and downloaded about 600 other students' results. The links were also being forwarded on WhatsApp groups, and nobody could take them back.

Both problems had the same fix, and it needed no new servers at all: presigned URLs.

![Map of this topic. A black header node, Presigned URLs, points to six parts. Borrowed permission for one object for a short time. The upload flow, from browser straight to S3. Inside the URL, with expiry and signature. Uploads from the app with boto3, curl and CORS. Harsh's exam week with 9,000 uploads. And interview questions, what they really ask.](../images/aws-presigned-urls/1796033187772-560859869.png)

*A quick map of what this topic covers. Each part gets its own section below.*

---

## 1. What a Presigned URL Is

> 💡 **In one line**
> 
> A presigned URL is a normal S3 link with a signature and an expiry time in its query string, created with someone's AWS credentials, that lets whoever holds it perform one specific action, such as GET or PUT on one object, until it expires, without having any AWS credentials themselves.

The bucket stays private. Your backend, which already has permission, signs a URL for exactly one object and one action. The user's browser or app then talks to S3 directly using that URL. S3 checks the signature, checks the time and checks that the signer is still allowed to do that action.

Two facts surprise most people. Creating a presigned URL makes **no call to AWS**; the SDK signs it locally with your keys, in microseconds. And the URL carries the **signer's permissions**. If the signer cannot read that object, neither can the URL.

---

## 2. How the Upload Flow Works

This is the pattern Harsh switched to. The API still decides who may upload, but it no longer carries the bytes.

![Upload flow from top to bottom. The browser asks the API: I want to upload answer.mp4. The API checks the student is logged in and the exam is open. The API signs a URL locally, highlighted, for a PUT on one key valid for 15 minutes. The browser uploads directly, highlighted, with a PUT to S3, and the API is not involved. S3 checks the signature, the expiry and the signer's permission. The final outcome, in black: the object is stored and the API records the key.](../images/aws-presigned-urls/1796033188954-417124959.png)

*The API handles a tiny JSON request. The 250 MB goes straight from the student to S3.*

- **Authorisation stays in your app:** the API decides who gets a URL and for which key, so a student can only upload to their own path.
- **Bytes skip your servers:** S3 absorbs the upload load, and uploads into S3 have no data transfer charge.
- **Every link expires:** a URL that leaks is useless after its window closes.

---

## 3. What Is Inside the URL

A presigned URL uses Signature Version 4. The interesting parts are in the query string.

![Two rows. First row from left to right: bucket and key, one exact object. X-Amz-Expires, the seconds it stays valid. X-Amz-Credential, who signed it. Second row: X-Amz-Signature, highlighted, an HMAC of the request. S3 recomputes it, highlighted, with the signer's key. The final outcome, in black: if the signature matches and the time is valid the request is allowed, otherwise denied.](../images/aws-presigned-urls/1796033190153-171149469.png)

*Change one character of the key, the expiry or the method and the signature no longer matches.*

| Query parameter | What it holds |
|---|---|
| X-Amz-Algorithm | Always AWS4-HMAC-SHA256 for Signature Version 4 |
| X-Amz-Credential | Access key ID, date, Region and service of the signer |
| X-Amz-Date | When it was signed, in UTC |
| X-Amz-Expires | How many seconds after X-Amz-Date it stays valid |
| X-Amz-SignedHeaders | Headers the caller must send exactly, at least host |
| X-Amz-Security-Token | Present when signed with temporary credentials from a role |
| X-Amz-Signature | The HMAC that proves the signer created this exact request |

How long a URL can live depends on what signed it.

| Signed with | Longest it can work |
|---|---|
| IAM user access keys | 7 days (604,800 seconds) |
| An IAM role or other temporary credentials | Until those credentials expire, even if X-Amz-Expires is longer |
| The S3 console share option | Up to 12 hours |
| aws s3 presign with no flag | 1 hour by default (3,600 seconds) |

---

## 4. Download Links With the CLI

The quickest way to see one is the AWS CLI. `aws s3 presign` creates download (GET) URLs only.

```bash
aws s3 presign s3://evalbox-results/2026/nov/roll-48213.pdf --expires-in 300
```

*Signs a GET for one object, valid for 300 seconds. Nothing is sent to AWS. With AWS CLI v2 set to ap-south-1 the output looks like this; your key ID and signature will differ.*

```plaintext
https://evalbox-results.s3.ap-south-1.amazonaws.com/2026/nov/roll-48213.pdf?X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=AKIAIOSFODNN7EXAMPLE%2F20261130%2Fap-south-1%2Fs3%2Faws4_request&X-Amz-Date=20261130T091500Z&X-Amz-Expires=300&X-Amz-SignedHeaders=host&X-Amz-Signature=5d672d79c15b13162d9279b0855cfba6789a8edb4c82c400e06b5924a6f2b5d7
```

Open it within five minutes and the PDF downloads. Open it after that and S3 answers with an error like this; the IDs will differ.

```plaintext
<?xml version="1.0" encoding="UTF-8"?>
<Error><Code>AccessDenied</Code><Message>Request has expired</Message><X-Amz-Expires>300</X-Amz-Expires><Expires>2026-11-30T09:20:00Z</Expires><ServerTime>2026-11-30T09:41:12Z</ServerTime><RequestId>7QZ9K1M4XH2B8C3D</RequestId><HostId>q3b1yJ0dVb2xHkQ7m9sWnT4pLc5aRf8eZu6Gi1oNw3Kd2Ys5Xh=</HostId></Error>
```

---

## 5. Upload URLs From Your Backend

For uploads you use an SDK. Here is the function Harsh added to the Django API. It signs a PUT for one key that includes the student's ID, so nobody can overwrite someone else's file.

```python
import boto3
from botocore.config import Config

s3 = boto3.client(
    "s3",
    region_name="ap-south-1",
    config=Config(signature_version="s3v4"),
)


def upload_url(student_id, exam_id):
    key = f"uploads/{exam_id}/{student_id}.mp4"
    url = s3.generate_presigned_url(
        "put_object",
        Params={
            "Bucket": "evalbox-submissions",
            "Key": key,
            "ContentType": "video/mp4",
        },
        ExpiresIn=900,
    )
    return {"url": url, "key": key}
```

*Setting the Region and s3v4 explicitly avoids redirect and signature errors in newer Regions. ContentType becomes part of the signature.*

Because `ContentType` was signed, the client must send exactly that header. You can test an upload URL from a terminal with curl.

```bash
curl -s -o /dev/null -w "%{http_code}\n" -X PUT \
  -H "Content-Type: video/mp4" \
  --upload-file answer.mp4 "$UPLOAD_URL"
```

*Prints only the HTTP status. Leave out the Content-Type header and S3 returns 403 SignatureDoesNotMatch.*

```plaintext
200
```

#### CORS for browser uploads

A browser on `app.evalbox.in` uploading to an S3 domain is a cross origin request, so the bucket needs a CORS rule. Without it, the browser blocks the request even though the URL is valid.

```json
{
  "CORSRules": [
    {
      "AllowedOrigins": ["https://app.evalbox.in"],
      "AllowedMethods": ["PUT", "POST", "GET"],
      "AllowedHeaders": ["*"],
      "ExposeHeaders": ["ETag"],
      "MaxAgeSeconds": 3000
    }
  ]
}
```

*cors.json, applied with aws s3api put-bucket-cors --bucket evalbox-submissions --cors-configuration file://cors.json*

---

## 6. Limiting Size, Type and Lifetime

A presigned PUT cannot cap the file size; a student could upload 5 GB, the limit for a single PUT. When size matters, use a **presigned POST**, which carries a policy with conditions that S3 enforces.

```python
import boto3

s3 = boto3.client("s3", region_name="ap-south-1")

post = s3.generate_presigned_post(
    Bucket="evalbox-submissions",
    Key="uploads/nov-2026/48213.mp4",
    Fields={"Content-Type": "video/mp4"},
    Conditions=[
        {"Content-Type": "video/mp4"},
        ["content-length-range", 1, 524288000],
    ],
    ExpiresIn=900,
)
print(post["url"])
print(sorted(post["fields"]))
```

*The browser sends a multipart form to post url with every field in post fields plus the file. Anything over 500 MB is rejected.*

To make sure no URL in your company lives too long, whoever signed it, add a bucket policy condition on `s3:signatureAge`, measured in milliseconds.

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid": "DenyOldSignatures",
      "Effect": "Deny",
      "Principal": "*",
      "Action": "s3:*",
      "Resource": "arn:aws:s3:::evalbox-results/*",
      "Condition": {
        "NumericGreaterThan": { "s3:signatureAge": "600000" }
      }
    }
  ]
}
```

*Any signed request older than 10 minutes is denied, even if someone signed it with a 7 day expiry.*

> **Note**
> 
> You cannot revoke a single presigned URL. To kill links early, remove the signer's permission, deactivate the access key that signed them, or tighten the bucket policy. That is why short expiries are the real control.

---

## 7. Harsh's Exam Week, Replayed

Before the April exam, Harsh made these changes.

1. Made the results bucket fully private again with Block Public Access on.
2. Added an API endpoint that checks the logged in student and returns a 5 minute GET URL for that student's own result.
3. Added the upload endpoint above with 15 minute PUT URLs for each student's own key.
4. Added the CORS rule and changed the frontend to upload straight to S3, with a retry on failure.
5. Added an S3 event notification so the API learns when each upload actually lands.
6. Scaled the API back down to the original two instances.

On exam day, 9,140 recordings, about 2.2 TB, went straight into S3. The API handled small JSON requests and peaked at 15% CPU. Upload failures dropped from 18% to under 1%, and the few that failed were students on weak mobile data who retried. Result links shared on WhatsApp showed Request has expired within minutes, and changing the roll number in a URL simply broke the signature.

> 💡 **What changed**
> 
> Harsh stopped treating the API as a pipe for files and started treating it as a ticket counter. It checks who you are, hands you a ticket for one object and one action, and S3 does the heavy lifting.

---

## 8. Common Myths

**✅ Pros**

- Reality: the bucket stays private; only the holder of a valid, unexpired URL gets one action on one object.
- Reality: signing happens locally with no network call, so it is fast and free.
- Reality: a URL signed by a role dies when the role's temporary credentials expire.
- Reality: anyone who has the link can use it until it expires, so keep expiries short.

**❌ Cons**

- Myth: presigned URLs mean the bucket is public.
- Myth: every presigned URL costs an API call to S3.
- Myth: a URL with a 7 day expiry always lasts 7 days.
- Myth: presigned URLs only work for the person they were made for.

---

## 9. Mistakes Beginners Make

| Mistake | What goes wrong | Do this instead |
|---|---|---|
| Signing from a Lambda role with a 7 day expiry | Links break after a few hours | Sign with short expiries, or use IAM user keys only if truly needed |
| Letting the client choose the key | Users overwrite each other's files | Build the key on the server from the user ID |
| Forgetting CORS | Browser uploads fail with a CORS error | Add a CORS rule for your app's origin |
| Signing ContentType but not sending it | 403 SignatureDoesNotMatch | Send exactly the signed headers |
| Long expiries on private data | Forwarded links work for days | Use minutes, not days, and add an s3:signatureAge limit |

---

## 10. Interview Questions on This Topic

Presigned URLs come up in almost every system design round that has file uploads.

| Question | What a strong answer includes |
|---|---|
| What is a presigned URL? | Signed SigV4 URL, one action on one object, expiry, signer's permissions |
| How long can it last? | Up to 7 days with IAM user keys, less with temporary credentials |
| How do you handle large uploads? | Direct to S3 with presigned PUT or POST, multipart with a URL per part for very large files |
| How do you limit file size? | Presigned POST with content-length-range |
| How do you revoke one? | You cannot directly; remove permission, deactivate the key or deny by policy |

#### A weak answer and a strong one

> A presigned URL is a temporary link that lets people download private files.

> A presigned URL is a SigV4 signed S3 URL that lets the holder do one action, GET or PUT, on one object until X-Amz-Expires runs out, using the signer's permissions. It is signed locally, lasts at most 7 days with user keys and less with role credentials. For uploads the API authorises the user, signs a key it builds itself, and the browser sends the file straight to S3, with CORS on the bucket and a presigned POST when size must be capped. We moved 9,000 exam uploads off our API this way and failures fell from 18% to under 1%.

The strong answer covers both directions, the limits, how to secure it and a measured result.

---

## 11. Try This Today

This takes about 15 minutes and stays within the free tier with a small file.

- **Create:** a private bucket and upload any small PDF to it.
- **Share:** run `aws s3 presign s3://YOUR-BUCKET/file.pdf --expires-in 120` and open the URL in a private browser window.
- **Break it:** wait two minutes and reload to see Request has expired, then change one letter of the key in a fresh URL and see SignatureDoesNotMatch.
- **Upload:** use the Python function above to sign a PUT URL and upload a file with curl, then delete the bucket.

---

## 12. Key Takeaways

- A presigned URL grants one action on one object for a limited time, using the signer's permissions.
- Signing is local and free; S3 checks the signature, expiry and permission when the URL is used.
- IAM user keys allow up to 7 days; role credentials end the URL when they expire.
- Direct uploads to S3 take load off your servers; add CORS, server built keys and presigned POST for size limits.
- You cannot revoke one URL, so short expiries and an s3:signatureAge policy are the real controls.
- Next up is **Glacier**, which covers the S3 Glacier storage classes for archives and how retrieval times and costs work.
