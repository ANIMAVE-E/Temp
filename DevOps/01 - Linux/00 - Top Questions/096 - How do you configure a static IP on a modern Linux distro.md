# How do you configure a static IP on a modern Linux distro

*Linux › Top Questions* · Difficulty: **Medium** · 8 min

Source: https://algorithmxlr8.io/devops/engineering/home/interview-prep/linux/linux-how-do-you-configure-a-static-ip-on-a-modern-linux-distro

#### **Interviewer:**

How would you set a static IP on a modern Linux distribution?

#### **Himanshu:**

It depends a fair amount on the specific distro.

Newer Ubuntu versions use netplan and a YAML configuration file where you specify the address and gateway directly.

#### **Interviewer:**

What about other distributions?

#### **Himanshu:**

Others might use NetworkManager or systemd-networkd configuration files instead.

The underlying concept is the same everywhere though and you are telling the network stack to stop asking DHCP for an address and use this fixed one instead.

#### **Interviewer:**

What would go wrong if the gateway address was configured incorrectly?

#### **Himanshu:**

The machine would end up with a valid IP address. But no way to reach anything outside its own local subnet.

Local network access might still work fine. But internet access or anything beyond that local segment and would fail entirely.

#### **Interviewer:**

Would you apply a network config change like this immediately or does it need a reboot?

#### **Himanshu:**

Usually you can apply it without a reboot and netplan apply for example takes effect right away.

It is still good practice to have console access ready before making the change though and just in case a mistake locks you out of SSH entirely. Since a broken network config over a remote session can be hard to fix without some other way in.

#### **Interviewer:**

If you needed to configure a static IP across a large number of servers consistently and how would you approach that differently from doing it manually?

#### **Himanshu:**

Manually editing config on each server does not scale and it invites drift between servers over time.

I would template the network configuration through whatever provisioning or configuration management tooling the team already uses. So every server ends up with a consistent and predictable network setup and rather than each one being configured slightly differently by hand.
