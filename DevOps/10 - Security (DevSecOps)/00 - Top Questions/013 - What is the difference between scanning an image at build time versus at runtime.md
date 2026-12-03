# What is the difference between scanning an image at build time versus at runtime

*Security (DevSecOps) › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/security-devsecops/security-devsecops-what-is-the-difference-between-scanning-an-image-at-build-time-versus-at-runtime

#### **Interviewer:**

What is the difference between scanning an image at build time versus at runtime?

#### **Himanshu:**

Build time scanning checks an image before it ever gets deployed catching known issues early.

Runtime scanning checks an already running container catching a newly disclosed vulnerability in something already deployed.

#### **Interviewer:**

Why would you need runtime scanning if build time scanning already caught everything known at the time?

#### **Himanshu:**

- A new CVE can get published for a package after the image already passed its build time scan
- An image sitting deployed for months could develop a newly disclosed vulnerability nobody rescanned for
- Runtime scanning catches that drift between when an image was built and what is currently known

#### **Interviewer:**

What would you do once runtime scanning flags a vulnerability in something already deployed?

#### **Himanshu:**

Assessing the real exposure and prioritizing a rebuild and redeploy with the fix applied.

The response timeline should scale with severity rather than treating every finding with the same urgency.

#### **Interviewer:**

Would you rely on runtime scanning alone and skip build time scanning to save pipeline time?

#### **Himanshu:**

No skipping build time scanning would let a known bad image reach production before ever being deployed.

Both layers matter since they catch different windows of exposure rather than duplicating the same check.

#### **Interviewer:**

Have you caught a real vulnerability through runtime scanning that build time scanning had missed?

#### **Himanshu:**

Yes a critical CVE was published for a package already running in several of our deployed containers.

Runtime scanning flagged every affected container immediately even though each had passed its original build time scan cleanly.

That catch let us prioritize patching before the vulnerability was ever exploited in the wild.
