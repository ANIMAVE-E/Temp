# What is the difference between a Boto3 client and a Boto3 resource

*Scripting › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/scripting/scripting-what-is-the-difference-between-a-boto3-client-and-a-boto3-resource

#### **Interviewer:**

What is the actual difference between a Boto3 client and a Boto3 resource?

#### **Himanshu:**

A client maps closely to the raw AWS API returning plain dictionaries for every response.

A resource wraps that same API in higher level Python objects with actual methods attached to them.

#### **Interviewer:**

Why would you prefer a resource over a client for certain scripts?

#### **Himanshu:**

- Resources feel more Pythonic with object attributes instead of raw dictionary keys
- Common actions become simple method calls on the object itself
- Code reads more naturally when working with a small number of specific resources

#### **Interviewer:**

Why would you prefer a client instead despite that more Pythonic resource interface?

#### **Himanshu:**

Not every AWS service has a resource interface available. Some only expose the lower level client.

Clients also give more direct control and often expose newer API features before the resource wrapper catches up.

#### **Interviewer:**

Would you mix clients and resources within the same script?

#### **Himanshu:**

Yes that happens naturally. Using a resource where convenient and dropping to a client for anything the resource does not cover.

Both share the same underlying session and credentials so mixing them causes no real conflict in practice.

#### **Interviewer:**

Have you run into a situation where you needed the client because the resource interface was missing something?

#### **Himanshu:**

Yes I was working with a newer AWS feature that only existed on the client interface and had no resource wrapper yet.

Switching that one call to the client while keeping the rest of the script on resources worked without any actual friction.

It taught me to default to whichever interface fits the task rather than committing to only one for an entire script.
