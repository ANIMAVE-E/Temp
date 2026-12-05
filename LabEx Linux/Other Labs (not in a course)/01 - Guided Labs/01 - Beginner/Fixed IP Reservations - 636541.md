# Fixed IP Reservations

| | |
|---|---|
| Type | Guided Lab |
| Level | Beginner |
| Time | 20 min |
| Access | Pro |
| Content here | Intro and step titles only (rest needs LabEx Pro) |
| In courses | none (skill tree only) |
| Skills | Elevated Privileges, IP Addressing, Network Interface Configuration, Network Interface Inspection, Terminal File Editing, Command Execution, Service Control |
| Lab page | [https://labex.io/labs/fixed-ip-reservations-636541](https://labex.io/labs/fixed-ip-reservations-636541) |

> In this lab, you will learn how to configure a Linux DHCP server to reserve specific IP addresses for devices using their MAC addresses, ensuring stable network configurations for critical hardware.

## Steps

1. Introduction
2. Verify Network Status *(checked)* *(locked)*
3. Configure the Reservation *(checked)* *(locked)*
4. Verify and Apply *(checked)* *(locked)*
5. Summary *(locked)*

---

## 1. Introduction

In a standard DHCP setup, the server assigns addresses from a pool dynamically. While this works well for laptops and phones, it can be inconvenient for devices that should always appear at a predictable address.

You can solve this using **fixed IP reservations**, also called **static leases**. The DHCP server matches a device's MAC address and always gives that device the same IP address.

This preserves centralized management while still giving important devices stable addresses.

In this lab, you will:

1. **Identify** network interfaces and MAC addresses.
2. **Configure** a reservation in the DHCP server configuration.
3. **Validate** the configuration syntax.
4. **Restart** the service to apply the static binding.

## 2. Verify Network Status

*Locked on the site. Needs LabEx Pro.*

## 3. Configure the Reservation

*Locked on the site. Needs LabEx Pro.*

## 4. Verify and Apply

*Locked on the site. Needs LabEx Pro.*

## 5. Summary

*Locked on the site. Needs LabEx Pro.*

