# What is an init container used for

*Kubernetes › Top Questions* · Difficulty: **Easy** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/kubernetes/kubernetes-what-is-an-init-container-used-for

#### **Interviewer:**

What is an init container used for?

#### **Himanshu:**

Running setup logic that must complete before the main application container starts.

Things like waiting for a dependency or preparing files on a shared volume.

#### **Interviewer:**

What are some concrete real world examples of init container use?

#### **Himanshu:**

- Waiting for a downstream service to become reachable before the app tries to connect
- Cloning configuration or code from a repository into a shared volume
- Running a database schema migration before the application boots against it
- Setting correct file permissions on a mounted volume before the main container reads it

#### **Interviewer:**

Can an init container use a completely different image than the main application container?

#### **Himanshu:**

Yes an init container is defined with its own image and its own command entirely separate from the main container.

A common pattern is using a tiny utility image just for the init step while the main container runs the actual full application image.

#### **Interviewer:**

What happens to resources requested by an init container once it finishes running?

#### **Himanshu:**

They get released back once the init container exits successfully since it is no longer running.

Kubernetes only needs to size the node for the largest single resource request across all init containers rather than summing them all with the main containers running at once.

#### **Interviewer:**

Have you used an init container to solve a real startup problem?

#### **Himanshu:**

Yes an application needed a configuration file pulled from a private git repository before it could start.

We used an init container running a small git client image to clone that repository into a shared volume that the main container then read from at startup.

It kept credential handling for that git clone completely isolated from the main application image which was a nice security side benefit as well.
