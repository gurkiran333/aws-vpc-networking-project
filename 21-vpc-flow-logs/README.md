# VPC Flow Logs  
**🔴 Paid (theory only)**

> **In one line:** A record of who talked to whom in your VPC, with ports and whether the traffic was accepted or rejected.

## What is it?
Flow Logs record information about the IP traffic going to and from network interfaces (source, destination, port, accepted or rejected).

## Why does it exist?
When a connection fails you need to know why: was it blocked by a security group, a NACL, or not routed at all? Flow Logs show each flow's source, destination, port and ACCEPT or REJECT, so you can troubleshoot and investigate security events.

## When should you use it?
- Troubleshooting connectivity problems.
- Security investigations and auditing.
- Spotting unusual traffic or unexpected top talkers.

## When should you NOT use it?
- You need packet contents (use Traffic Mirroring).
- You only need to test one path (Reachability Analyzer may be better).

## Key benefits
- Visibility at VPC, subnet or network interface level.
- Helps prove or fix firewall misconfigurations.
- Can be stored in S3 for cheap long-term retention.
- Does not affect network performance.

## Key concepts
| Term | Meaning |
|---|---|
| **Log record** | Contains fields such as source, destination, ports, protocol, bytes, packets, action and time. |
| **ACCEPT / REJECT** | Whether security groups and NACLs allowed the flow. |
| **Aggregation interval** | Logs are collected per 1 or 10 minutes, not in real time. |
| **Destinations** | CloudWatch Logs, S3 or Kinesis Data Firehose. |
| **Not captured** | Some traffic such as DHCP and instance metadata calls is not logged. |

## Real-world example
Troubleshooting 'why is my connection blocked?' and security investigations.

**Scenario:** A developer cannot connect to a database. Flow Logs show `REJECT` entries from the app server to port 3306. The security group was missing a rule.

## Diagram
```mermaid
flowchart LR
  ENI["VPC / Subnet / ENI"] --> FL["Flow Log"] --> D["CloudWatch Logs or S3"]
```

## How it works
1. Enable a flow log on a VPC, subnet or network interface.
2. Choose accepted, rejected or all traffic.
3. Choose the destination (S3 or CloudWatch Logs).
4. Query the logs, for example with Athena.

## Hands-on steps
Not included on purpose, because this service costs money. The **How it works** section above lists the setup flow for reference.

## Common mistakes
- Logging everything at huge volume and paying for storage.
- Expecting real-time results.
- Expecting packet contents.
- Forgetting to grant the IAM role or bucket permissions.

## Cheaper or free alternatives
- VPC Reachability Analyzer (also paid per analysis).
- Traffic Mirroring for packet-level inspection.
- Temporary logging on a single subnet only.

## Cost note
**Paid. Theory only.** The feature is free to turn on, but log delivery and storage (CloudWatch Logs or S3) are charged. See the [VPC pricing page](https://aws.amazon.com/vpc/pricing/).

Turning it on is free, but delivering and storing logs (CloudWatch Logs or S3) is charged.

## Interview questions
**Q: What do Flow Logs not show?**  
A: Packet contents, and some traffic like DHCP and metadata.

**Q: How would you debug a REJECT?**  
A: Check the flow's source and destination, then the security group, the NACL (stateless) and routes.

---
[Previous: Amazon Route 53 (DNS)](../20-route-53/README.md) | [Next: Amazon CloudFront (CDN)](../22-cloudfront/README.md)
