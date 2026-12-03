# What is image scanning and why is it part of a secure pipeline

*Docker › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-what-is-image-scanning-and-why-is-it-part-of-a-secure-pipeline

#### **Interviewer:**

What is image scanning and why is it part of a secure CI pipeline?

#### **Himanshu:**

A scanner examines an image's layers comparing installed packages and libraries against known vulnerability databases.

It flags anything with a known CVE giving you visibility into vulnerabilities before that image ever gets deployed.

#### **Interviewer:**

Where in a pipeline would you run a scan like this and why does that placement matter?

#### **Himanshu:**

Right after the image is built before it gets pushed to a registry or deployed anywhere.

Catching a critical vulnerability at that point blocks it from ever reaching production in the first place.

Scanning only after deployment still gives you visibility but by then the vulnerable image is already running somewhere.

#### **Interviewer:**

What would a pipeline do once a scan finds a vulnerability? Does it just report it or does it take action?

#### **Himanshu:**

- Fail the build outright for anything above a configured severity threshold
- Allow the build to proceed but log lower severity findings for visibility
- Some setups allow an explicit time bound exception for a specific known issue that cannot be fixed immediately

Having some enforced threshold is what turns scanning from a report nobody reads into something that changes what ships.

#### **Interviewer:**

Is scanning a one time check at build time enough or does it need to happen again later?

#### **Himanshu:**

Build time scanning alone is not enough on its own.

New vulnerabilities get discovered in existing packages constantly well after an image has already been built and deployed.

Periodic rescanning of images already running in production catches vulnerabilities discovered after the original build time.

#### **Interviewer:**

Have you had image scanning catch something real before it reached production?

#### **Himanshu:**

Yes. A scan flagged a critical vulnerability in a transitive dependency nobody on the team had even been aware was part of the image.

The build was blocked automatically by our configured severity threshold.

That forced an update to that dependency before the image could ship.
