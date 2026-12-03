# What is fact caching and how does it help performance

*Ansible › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ansible/ansible-what-is-fact-caching-and-how-does-it-help-performance

#### **Interviewer:**

What is fact caching and how does it help performance?

#### **Himanshu:**

Storing gathered facts from previous runs so subsequent runs can reuse them rather than re gathering from scratch every single time.

It helps most when running frequent playbooks against the same hosts where facts rarely change between runs.

#### **Interviewer:**

What are the actual different backends you could use to store this cached fact data?

#### **Himanshu:**

- A simple local JSON file cache
- A shared backend like Redis for coordinating across multiple control nodes
- Other supported caching plugins depending on your specific infrastructure

#### **Interviewer:**

Why would a shared backend like Redis matter more than a simple local file cache for some teams?

#### **Himanshu:**

Because a local file cache only benefits runs from that exact same control node. A shared backend lets multiple control nodes or CI runners all benefit from the same cached facts.

For a team with multiple people or multiple CI runners triggering playbook runs a shared cache delivers much broader performance benefit.

#### **Interviewer:**

Does fact caching introduce any real risk of using stale information?

#### **Himanshu:**

Yes a real tradeoff. Cached facts could reflect an outdated state if something changed on the host since the last actual fact gathering.

Setting an appropriate cache expiration time balances that staleness risk against the performance benefit caching provides.

#### **Interviewer:**

Have you configured fact caching with an appropriate expiration for a real environment and what timeout did you settle on?

#### **Himanshu:**

Yes we configured a Redis backed fact cache with a twenty four hour expiration for our fleet of relatively stable long running servers.

That timeout balanced meaningful performance improvement against an acceptable staleness risk given how rarely those specific facts changed on that particular fleet.

For a more dynamic environment we would have chosen a much shorter expiration or possibly skipped caching entirely depending on how quickly the underlying facts tended to change there.
