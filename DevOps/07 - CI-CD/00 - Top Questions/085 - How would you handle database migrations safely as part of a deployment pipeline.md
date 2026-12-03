# How would you handle database migrations safely as part of a deployment pipeline

*CI/CD › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/ci-cd/ci-cd-how-would-you-handle-database-migrations-safely-as-part-of-a-deployment-pipeline

#### **Interviewer:**

How would you handle database migrations safely as part of a deployment pipeline?

#### **Himanshu:**

Running migrations as a separate explicit step before deploying the new application code that depends on that schema change.

Designing migrations to be backward compatible so the old application version keeps working correctly even while the migration is being applied.

#### **Interviewer:**

Why does that backward compatibility requirement matter so much for a safe migration process?

#### **Himanshu:**

- During a rolling deployment both old and new application versions may run simultaneously
- A migration breaking the old version would cause real errors during that transition window
- Backward compatible migrations let both versions coexist safely until the rollout fully completes

#### **Interviewer:**

What would a backward compatible migration look like in practice for something like adding a new column?

#### **Himanshu:**

Adding the new column as optional first. Only making it required in a later separate migration once every application instance has been updated to populate it.

That two step approach avoids ever having a window where the old application version would break trying to interact with a newly required column it does not yet know how to populate.

#### **Interviewer:**

Would you recommend running migrations automatically as part of every deployment or as a separate deliberate step?

#### **Himanshu:**

Depends on the migration's own actual risk. Low risk additive migrations can often run automatically. Higher risk ones deserve a separate deliberate reviewed step.

Treating every migration with the exact same automation level regardless of its actual real risk is not the safest approach for anything beyond the simplest additive change.

#### **Interviewer:**

Have you designed a real migration this two step backward compatible way and did it avoid a real problem during rollout?

#### **Himanshu:**

Yes we added a new required field using this exact two step approach. Optional first then required only once every instance had been updated to populate it.

That approach meant our rolling deployment never had a window where old application instances broke trying to interact with a field they did not yet know how to handle.

It reinforced why thinking carefully about migration compatibility during rolling deployments matters rather than assuming a migration is safe just because it looks simple on the surface.
