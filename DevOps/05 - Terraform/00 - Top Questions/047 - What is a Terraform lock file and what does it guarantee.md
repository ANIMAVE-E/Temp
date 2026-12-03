# What is a Terraform lock file and what does it guarantee

*Terraform › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/terraform/terraform-what-is-a-terraform-lock-file-and-what-does-it-guarantee

#### **Interviewer:**

What is a Terraform lock file and what does it guarantee?

#### **Himanshu:**

A file recording the exact provider versions and checksums selected during init.

It guarantees that everyone running Terraform against the same configuration gets the exact same provider versions rather than whatever happens to satisfy the constraint at that moment.

#### **Interviewer:**

Why does the lock file need to record checksums in addition to just the version number?

#### **Himanshu:**

- Checksums verify the downloaded provider binary has not been tampered with or corrupted
- This protects against a compromised registry or a man in the middle attack during download
- Two people with the same version but different checksums would indicate something is wrong

#### **Interviewer:**

Should the lock file be committed to version control alongside the rest of your configuration?

#### **Himanshu:**

Yes committing it is important for reproducibility across every team member and every CI run.

Without a committed lock file each fresh init could theoretically select a different version within your constraint range. Undermining the entire point of having one.

#### **Interviewer:**

What would happen if you deliberately wanted to upgrade a provider to a newer version within your existing constraints?

#### **Himanshu:**

Running terraform init with an upgrade flag lets Terraform select a newer version and update the lock file to reflect that new selection.

That updated lock file would then need to be committed so everyone else picks up the same new version on their next init as well.

#### **Interviewer:**

Have you caught a real security concern through the lock file's checksum verification?

#### **Himanshu:**

We have not personally caught an actual attack this way but we have seen init fail loudly when a corrupted download did not match the expected checksum.

That failure alone was reassuring. It confirmed the verification mechanism was working rather than silently accepting a potentially bad download.

It reinforced why we always keep the lock file committed rather than treating it as disposable local scaffolding the way we treat the actual.terraform directory.
