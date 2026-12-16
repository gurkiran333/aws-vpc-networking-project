# AWS Network Firewall  
**🔴 Paid (theory only)**

> **In one line:** A managed firewall that inspects traffic across your VPC with domain filtering and intrusion prevention.

## What is it?
A managed firewall that inspects traffic at the VPC level using stateful rules, domain filtering and intrusion prevention.

## Why does it exist?
Security groups and NACLs only look at IPs and ports. Sometimes you need to filter by **domain name**, inspect traffic patterns or block known threats. Network Firewall does deeper inspection centrally, so you do not manage appliances.

## When should you use it?
- Allow outbound traffic only to approved domains.
- Intrusion prevention (IPS) and threat signatures.
- Compliance needs central traffic inspection.

## When should you NOT use it?
- Simple allow/deny by IP and port: security groups and NACLs are enough.
- Web application attacks such as SQL injection: use AWS WAF instead.

## Key benefits
- Managed and scalable, no appliances to patch.
- Stateful and stateless rules with Suricata-compatible rule syntax.
- Central logging.
- Integrates with Firewall Manager for multi-account control.

## Key concepts
| Term | Meaning |
|---|---|
| **Firewall endpoint** | Sits in a dedicated firewall subnet, one per AZ. |
| **Firewall policy** | Defines which rule groups apply. |
| **Rule groups** | Stateless (fast, simple) and stateful (inspects connections). |
| **Inspection VPC** | A common design where all traffic is routed through a central firewall VPC. |
| **Route tables** | Must be set up so traffic goes through the endpoint both ways. |

## Real-world example
Companies that must filter outgoing traffic by domain or meet compliance requirements.

**Scenario:** A company allows its servers to reach only `*.amazonaws.com` and a few vendor domains. Network Firewall blocks every other outbound domain and logs the attempts.

## Diagram
```mermaid
flowchart LR
  I["Internet"] --> IGW["IGW"] --> FW["Network Firewall Endpoint<br/>(firewall subnet)"] --> S["Workload Subnet"]
```

## How it works
1. Create a firewall subnet.
2. Create a firewall policy with rule groups.
3. Route traffic through the firewall endpoint using route tables.
4. Review logs in S3 or CloudWatch.

## Hands-on steps
Not included on purpose, because this service costs money. The **How it works** section above lists the setup flow for reference.

## Common mistakes
- Asymmetric routing: traffic goes in through the firewall but returns another way.
- Forgetting the return routes.
- Confusing it with WAF or security groups.

## Cheaper or free alternatives
- Security groups and NACLs (free).
- AWS WAF for web (HTTP) protection.
- Route 53 Resolver DNS Firewall for DNS-level domain filtering.

## Cost note
**Paid. Theory only.** Charged per firewall endpoint per hour plus per GB processed. See the [Network Firewall pricing page](https://aws.amazon.com/network-firewall/pricing/).

Charged per firewall endpoint per hour (per AZ) plus per GB processed. It is one of the more expensive networking services.

## Interview questions
**Q: Network Firewall vs WAF?**  
A: Network Firewall inspects network traffic at the VPC level. WAF protects web applications at layer 7.

**Q: Why is a firewall subnet needed?**  
A: The firewall endpoint is placed there and traffic is routed through it.

---
[Previous: AWS Direct Connect](../16-direct-connect/README.md) | [Next: AWS Global Accelerator](../18-global-accelerator/README.md)
