# What is a pre signed URL in S3 and when would you use one

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-a-pre-signed-url-in-s3-and-when-would-you-use-one

#### **Interviewer:**

What is a pre-signed URL in S3 and when would you use one?

#### **Himanshu:**

A pre-signed URL grants temporary time limited access to a specific S3 object without requiring the requester to have AWS credentials.

You would use one to let an external user upload or download a specific object directly without exposing broader bucket access.

#### **Interviewer:**

Why is generating a temporary URL preferable to simply making the object or bucket publicly accessible?

#### **Himanshu:**

- A public object stays exposed indefinitely while a pre-signed URL expires automatically after a set time
- It grants access to one specific object rather than exposing the whole bucket
- That narrow time limited scope significantly reduces the risk compared to permanent public access

#### **Interviewer:**

How would you decide the right expiration time when generating a pre-signed URL for a given use case?

#### **Himanshu:**

Set it just long enough to cover the expected use case like a file download link shared briefly with a user.

A shorter expiration reduces risk while still giving enough time for the legitimate intended use to complete.

#### **Interviewer:**

Would a pre-signed URL still work if the underlying IAM permissions of the identity that generated it later changed?

#### **Himanshu:**

If the generating identity's permissions are revoked the pre-signed URL typically stops working even before its stated expiration.

That dependency on the underlying identity's permissions is worth understanding when reasoning about a URL's real validity window.

#### **Interviewer:**

Have you used pre-signed URLs to solve a real access sharing problem without exposing broader bucket permissions?

#### **Himanshu:**

Yes an application needed to let users download generated reports without granting them any direct AWS access at all.

Generating a short lived pre-signed URL per report solved that cleanly while keeping the underlying bucket fully private.

That pattern has become a standard tool I reach for whenever external users need narrow temporary access to specific objects.
