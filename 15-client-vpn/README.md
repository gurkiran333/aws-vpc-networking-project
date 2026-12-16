# AWS Client VPN  
**🔴 Paid (theory only)**

> **In one line:** A managed VPN service so individual users can securely connect to your VPC from their laptops.

## What is it?
A managed VPN service for **individual users** (laptops) to securely connect to a VPC from anywhere.

## Why does it exist?
Remote staff need access to private servers, databases and internal tools without exposing them to the internet. Client VPN gives each user a secure tunnel using a standard OpenVPN client.

## When should you use it?
- Remote developers or admins need private access.
- You want user-level authentication (certificates, Active Directory or SSO).
- You do not want to run and patch your own VPN server.

## When should you NOT use it?
- Only a few admin tasks: Systems Manager Session Manager or a bastion host is cheaper.
- Site-to-site connectivity: use Site-to-Site VPN.

## Key benefits
- Fully managed and scalable.
- Integrates with Active Directory and SAML SSO.
- Fine-grained access rules.
- No VPN server to maintain.

## Key concepts
| Term | Meaning |
|---|---|
| **Client VPN endpoint** | The managed VPN server you create. |
| **Client CIDR** | IP range given to connected users. Must not overlap with the VPC. |
| **Authentication** | Mutual certificates, Active Directory, or SAML SSO. |
| **Authorization rules** | Define which networks a user or group can reach. |
| **Split tunnel** | Only VPC traffic goes through the VPN. Other internet traffic goes directly. |

## Real-world example
Remote developers accessing private databases or internal tools.

**Scenario:** A company's developers connect with the OpenVPN client, sign in through company SSO, and can reach a private test database but not production.

## Diagram
```mermaid
flowchart LR
  U["Remote user<br/>OpenVPN client"] -->|"TLS VPN"| CV["Client VPN Endpoint"] --> S["Target Subnet"] --> R["Private resources"]
```

## How it works
1. Create a Client VPN endpoint with a client CIDR range and authentication (certificate, Active Directory or SSO).
2. Associate it with a subnet.
3. Add authorization rules (who can reach what).
4. Users download the config file and connect.

## Hands-on steps
Not included on purpose, because this service costs money. The **How it works** section above lists the setup flow for reference.

## Common mistakes
- Client CIDR overlapping with the VPC or office network.
- Forgetting authorization rules.
- Forgetting the route to the target network.
- Leaving the endpoint associated, since it is billed per hour.

## Cheaper or free alternatives
- Systems Manager Session Manager (no VPN, no open ports).
- A bastion host in a public subnet.
- Site-to-Site VPN for network-to-network connectivity.

## Cost note
**Paid. Theory only.** Charged per endpoint association per hour and per active connection per hour. See the [Client VPN pricing page](https://aws.amazon.com/vpn/pricing/).

Charged per subnet association per hour and per active connection per hour, so it is not suitable for idle labs.

## Interview questions
**Q: Client VPN vs Site-to-Site VPN?**  
A: Client VPN is for individual users on laptops. Site-to-Site VPN joins two networks.

**Q: What protocol does AWS Client VPN use?**  
A: OpenVPN (TLS).

---
[Previous: Site-to-Site VPN](../14-site-to-site-vpn/README.md) | [Next: AWS Direct Connect](../16-direct-connect/README.md)
