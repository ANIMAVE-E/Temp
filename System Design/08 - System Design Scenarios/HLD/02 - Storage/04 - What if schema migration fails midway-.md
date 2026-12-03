# What if schema migration fails midway?

*HLD › Storage*

Difficulty: **Hard** · Read: 10 min · Tags: migration, expand-contract, dual-write

> Expand-contract pattern, backward-compatible migrations, dual-write period, and blue-green DB migrations.

Source: https://algorithmxlr8.io/system-design-scenario/what-if-schema-migration-fails

#### **Interviewer:**

What if schema migration fails midway?

#### **Himanshu:**

If schema migration fails midway, then part of the system may start using the new schema while other parts still depend on the old schema.

This creates inconsistency between services, databases, and application versions.

As a result:

- APIs may fail
- queries may break
- services may crash
- data inconsistencies may happen

This is a very common risk in large distributed systems during deployments.

#### **Interviewer:**

Can you explain this with a simple real-world example?

#### **Himanshu:**

Sure.

Imagine an e-commerce application where we rename a database column from:

`phone_number`

to

`mobile_number`

Now suppose:

- migration starts successfully
- some servers deploy the new code
- but migration fails before all databases update completely

Now some services expect:  
`mobile_number`

while older services still expect:  
`phone_number`

As a result:

- some API requests fail
- queries break
- certain user operations stop working

This happens because the system is partially migrated.

#### **Interviewer:**

Why is this problem difficult in distributed systems?

#### **Himanshu:**

Because deployments happen gradually.

Different:

- servers
- services
- replicas
- background workers

may not update at the exact same time.

So during migration, old and new versions often run together temporarily.

If the migration is not backward compatible, failures can spread quickly.

#### **Interviewer:**

So how do companies handle schema migrations safely?

#### **Himanshu:**

The most important approach is backward-compatible migrations.

Instead of directly replacing old schema:

- first add the new field
- update applications to support both versions
- migrate data gradually
- remove old fields later

This reduces deployment risk significantly.

#### **Interviewer:**

Can rollback solve migration problems?

#### **Himanshu:**

Sometimes yes, but rollback can become difficult if:

- new data is already written
- schema changes are irreversible
- multiple services already depend on the new structure

That is why migration planning is extremely important before production deployment.

#### **Interviewer:**

Can large migrations affect performance too?

#### **Himanshu:**

Yes.

Large schema migrations may:

- lock database tables
- slow queries
- increase replication lag
- affect live traffic

That is why many companies use online migration techniques to reduce downtime and minimize performance impact.

#### **Interviewer:**

How do teams reduce migration risk?

#### **Himanshu:**

Usually by:

- testing migrations carefully
- taking backups
- running staged deployments
- monitoring production closely
- using feature flags

If issues appear, teams can stop rollout quickly before the impact spreads widely.

#### **Interviewer:**

Have you seen migration issues in real projects?

#### **Himanshu:**

Yes.

I saw situations where schema-related deployments created temporary compatibility issues because some services were updated before others.

We improved the process using backward-compatible migrations and gradual rollout strategies.

After that, deployments became much safer and smoother.

#### **Interviewer:**

So what is the biggest learning here?

#### **Himanshu:**

The biggest learning is this:

Schema migrations are not just database changes they affect the entire distributed system.

So migrations should always be designed carefully with backward compatibility, gradual rollout, monitoring, and recovery planning.

Because even a small migration mistake can quickly create production-wide issues at scale.
