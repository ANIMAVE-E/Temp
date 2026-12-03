# How would you manage a large number of similar resources without duplicating code

*Terraform › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-how-would-you-manage-a-large-number-of-similar-resources-without-duplicating-code

#### **Interviewer:**

How would you manage a large number of similar resources without duplicating code across all of them?

#### **Himanshu:**

Using for_each against a well structured map of configuration values feeding one single resource block.

Each entry in that map produces its own resource instance without needing to hand write a separate resource block for each one.

#### **Interviewer:**

What would that map of configuration values look like for something like a set of similar S3 buckets?

#### **Himanshu:**

- Keys representing each bucket's unique name or identifier
- Values holding whatever configuration differs between each bucket
- One single resource block referencing that map through for_each

#### **Interviewer:**

Why does this approach scale better than writing separate hand written resource blocks for each similar resource?

#### **Himanshu:**

Because a fix or improvement to the shared resource block automatically applies to every instance generated from the map.

With separate hand written blocks the same fix would need to be manually applied to every single one individually. Error prone as the number of resources grows.

#### **Interviewer:**

Is there a point where this map driven approach stops being the right fit and something else becomes more appropriate?

#### **Himanshu:**

Yes if the resources diverge structurally rather than just differing in a few configuration values a single shared resource block trying to accommodate every variation can become unwieldy.

At that point separate resource blocks or even separate modules for distinct resource categories often become clearer than forcing everything through one shared for_each pattern.

#### **Interviewer:**

Have you scaled a real configuration using this map driven for_each pattern and what benefit did it deliver?

#### **Himanshu:**

Yes we managed over twenty similar S3 buckets through one resource block driven by a configuration map rather than twenty separate hand written blocks.

Adding a new required encryption setting later took one single change to that shared resource block rather than needing to manually update twenty separate blocks individually.

That single change propagating automatically to every bucket was exactly the kind of scaling benefit that made the upfront effort of structuring things this way worth it.
