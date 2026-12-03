# How would you ensure base images stay patched without manual intervention

*Security (DevSecOps) › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-how-would-you-ensure-base-images-stay-patched-without-manual-intervention

#### **Interviewer:**

How would you ensure base images stay patched without manual intervention?

#### **Himanshu:**

Automating a rebuild pipeline that rebuilds the base image on a schedule pulling in the latest available patches.

Downstream images built from that base automatically inherit the fix the next time they get built.

#### **Interviewer:**

Why does scheduling automatic rebuilds matter more than waiting for someone to manually trigger a patch update?

#### **Himanshu:**

- Manual triggers depend on someone remembering to do it regularly without fail
- Automated scheduling applies patches consistently without depending on human memory at all
- That consistency closes the gap a forgotten manual process would eventually leave open

#### **Interviewer:**

What would you do to confirm an automated base image rebuild applied the intended patches correctly?

#### **Himanshu:**

Running a vulnerability scan against the newly built image before promoting it to actual real use.

That verification step catches a rebuild that silently failed to pick up the patch it was supposed to include.

#### **Interviewer:**

Would you automatically deploy every patched base image or require review before it reaches production?

#### **Himanshu:**

Routine patches can often deploy automatically while a major version change deserves human review before rolling out.

That distinction balances staying current against the real risk of an unreviewed major change breaking something unexpectedly.

#### **Interviewer:**

Have you automated base image patching for a real system and did it close a real gap manual patching had left open?

#### **Himanshu:**

Yes automating base image rebuilds closed a gap where images had gone months without any patches being applied manually.

That automation meant every downstream service started inheriting current patches without anyone needing to remember to do it.

It reinforced why automation matters far more than relying on a manual process that inevitably gets forgotten eventually.
