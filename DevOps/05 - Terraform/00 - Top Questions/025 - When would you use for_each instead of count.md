# When would you use for_each instead of count

*Terraform › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-when-would-you-use-for-each-instead-of-count

#### **Interviewer:**

When would you choose for_each instead of count?

#### **Himanshu:**

Whenever the collection of items you are iterating over is meaningful by identity rather than just position.

Anything keyed by name like a set of named S3 buckets or a map of environment specific settings fits for_each far better than a plain numeric count.

#### **Interviewer:**

What kind of collection types can be used with for_each?

#### **Himanshu:**

- A map where each key becomes the resource instance's unique key
- A set of strings where each string becomes the unique key
- Plain lists generally need to be converted to a set first to be usable with for_each

#### **Interviewer:**

Why would a plain list need converting to a set before being usable with for_each?

#### **Himanshu:**

Because for_each requires unique keys and a list on its own does not guarantee that uniqueness the way a set does.

Converting it forces you to confirm there are no duplicate values that would otherwise cause a confusing error during planning.

#### **Interviewer:**

Does for_each change how you reference a specific resource instance compared to count's numeric indexing?

#### **Himanshu:**

Yes with for_each you reference a specific instance using its actual key rather than a numeric index like you would with count.

That keyed reference stays stable even if other items in the collection change. Which is exactly the property that avoids count's shifting index problem.

#### **Interviewer:**

Have you migrated a real configuration from count to for_each and what benefit did it deliver?

#### **Himanshu:**

Yes we migrated a set of named S3 buckets that had originally been created with count indexed against a plain list.

After migrating to for_each keyed by bucket name adding or removing a single bucket only ever affected that specific bucket rather than risking a cascading destroy across unrelated ones.

It was a low risk migration that permanently removed a whole category of accidental destroy risk from that part of our configuration.
