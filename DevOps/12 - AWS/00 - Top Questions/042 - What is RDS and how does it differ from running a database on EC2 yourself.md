# What is RDS and how does it differ from running a database on EC2 yourself

*AWS › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/aws/aws-what-is-rds-and-how-does-it-differ-from-running-a-database-on-ec2-yourself

#### **Interviewer:**

What is RDS and how does it differ from running a database on EC2 yourself?

#### **Himanshu:**

RDS is AWS's managed relational database service handling patching backups and failover automatically.

Running a database on EC2 yourself gives full control but requires manually handling all of that operational work directly.

#### **Interviewer:**

Why would a team accept the reduced control of RDS in exchange for that operational simplicity?

#### **Himanshu:**

- Managed patching and backups remove significant recurring operational burden from the team
- Automated failover through Multi AZ deployments would otherwise require substantial custom engineering
- That freed up time can go toward application work rather than routine database maintenance

#### **Interviewer:**

What scenario would still justify running a database on EC2 rather than using RDS?

#### **Himanshu:**

A database engine or specific configuration not supported by RDS or a need for very fine grained control over the underlying host.

Those cases are increasingly rare given how broad RDS's supported engine list has become over time.

#### **Interviewer:**

How would you weigh the cost difference between RDS and a self managed database on EC2?

#### **Himanshu:**

RDS typically costs more per hour but that premium often costs less than the engineering time self management demands.

Factoring in engineer time rather than comparing raw infrastructure cost alone usually favors the managed option.

#### **Interviewer:**

Have you migrated a self managed database on EC2 to RDS and seen a concrete operational benefit?

#### **Himanshu:**

Yes a team manually patched and backed up a database on EC2 and had suffered more than one incident from missed maintenance.

Migrating to RDS eliminated that recurring maintenance burden and its associated incident risk almost entirely.

That migration freed up real engineering time the team then redirected toward actual product work.
