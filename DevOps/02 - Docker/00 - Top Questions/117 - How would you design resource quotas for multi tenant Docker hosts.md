# How would you design resource quotas for multi tenant Docker hosts

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-design-resource-quotas-for-multi-tenant-docker-hosts

#### **Interviewer:**

How would you design resource quotas for a multi tenant Docker host?

#### **Himanshu:**

Every single container needs an explicit memory and CPU limit set.

Without that one tenant's workload can effectively starve every other tenant sharing that host of resources.

#### **Interviewer:**

Can you elaborate on individual container limits versus fair overall allocation across separate tenants?

#### **Himanshu:**

- Individual limits prevent any single container from consuming unlimited resources on its own
- One tenant could still run many separate containers each individually within limit yet collectively consume a disproportionate share
- Cgroup based resource accounting per tenant addresses that specific gap directly

#### **Interviewer:**

What would you do if one particular tenant needed noticeably more resources than others?

#### **Himanshu:**

Uniform limits across the board are rarely the right answer in practice.

A more thoughtful approach ties each tenant's actual allocation to some fair sensible underlying basis.

#### **Interviewer:**

How would you detect and handle a tenant that is consistently hitting their own allocated limits?

#### **Himanshu:**

Not necessarily automatically a problem. It could reflect a workload that has legitimately grown beyond what its allocation was sized for.

Monitoring specifically for a consistent sustained pattern is what helps you distinguish that from a temporary unusual burst.

#### **Interviewer:**

Have you designed and operated resource quotas for a real multi tenant Docker environment?

#### **Himanshu:**

Yes. For a shared internal development platform we set both individual and overall combined limits per team using cgroup based grouping.

We reviewed each team's actual allocation on a regular recurring quarterly basis adjusting as real needs evolved over time.
