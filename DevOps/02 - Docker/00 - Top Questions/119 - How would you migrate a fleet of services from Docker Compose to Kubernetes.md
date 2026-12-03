# How would you migrate a fleet of services from Docker Compose to Kubernetes

*Docker › Top Questions* · Difficulty: **Hard** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/docker/docker-how-would-you-migrate-a-fleet-of-services-from-docker-compose-to-kubernetes

#### **Interviewer:**

How would you approach migrating a whole fleet of services from Docker Compose to Kubernetes?

#### **Himanshu:**

Incrementally with one well understood comparatively low risk service first.

That first service becomes both a real learning proving ground and the template every subsequent migration can follow.

#### **Interviewer:**

What would the actual first concrete steps of that migration process look like for one single service?

#### **Himanshu:**

- Translate the Compose service definition into equivalent Kubernetes manifests
- Set up proper health checks translating from whatever Compose healthcheck configuration already existed
- Configure appropriate resource requests and limits
- Test thoroughly in a non production Kubernetes environment first

#### **Interviewer:**

What are some common gaps or surprises that tend to show up during a migration like this?

#### **Himanshu:**

Proper health checks are a big one since many Compose setups simply never define one at all.

Resource limits are another and graceful shutdown handling matters considerably more under Kubernetes given how often it reschedules pods.

#### **Interviewer:**

How would you decide the overall order in which to migrate the rest of the fleet?

#### **Himanshu:**

Generally starting with lower risk lower traffic services and gradually working toward higher risk higher traffic ones.

Dependency ordering also matters so migrating a natural dependency chain together as one coherent unit often makes sense.

#### **Interviewer:**

Have you led or been closely involved in a real migration like this and what was the biggest underestimated piece?

#### **Himanshu:**

Yes. The single most underestimated piece was not the actual manifest translation work itself.

It was operational readiness. Training the team on kubectl and on debugging pod level issues took considerably longer.
