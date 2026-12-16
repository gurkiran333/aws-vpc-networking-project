# AWS Direct Connect  
**🔴 Paid (theory only)**

> **In one line:** A dedicated physical network line from your data centre to AWS. It does not use the public internet.

## What is it?
A dedicated physical network line between your data centre and AWS. It does not use the public internet.

## Why does it exist?
Internet-based VPN can be slow, unpredictable and limited in bandwidth. Direct Connect gives consistent latency and high bandwidth, which large enterprises need for big data transfers and critical systems.

## When should you use it?
- Large, continuous data transfers to AWS.
- You need predictable low latency.
- Strict compliance that avoids the public internet.
- Lower data-transfer-out costs at high volume.

## When should you NOT use it?
- Small or short-term needs: VPN is faster and cheaper to set up.
- You need connectivity in days: Direct Connect often takes weeks.

## Key benefits
- Consistent performance and bandwidth.
- Private path, not over the public internet.
- Can reduce data transfer costs at scale.
- Works with Transit Gateway for many VPCs.

## Key concepts
| Term | Meaning |
|---|---|
| **Direct Connect location** | A partner data centre where your line meets AWS. |
| **Connection** | The physical port (1, 10 or 100 Gbps dedicated, or hosted by a partner). |
| **Virtual Interface (VIF)** | Private (to a VPC), public (AWS public services) or transit (to TGW). |
| **Direct Connect Gateway** | Connects one line to VPCs in multiple regions. |
| **Not encrypted by default** | Add MACsec or run a VPN over it if you need encryption. |

## Real-world example
Banks and large enterprises that need stable, fast, private connectivity.

**Scenario:** A bank moves terabytes of data to AWS every night. A 10 Gbps Direct Connect line with a VPN backup keeps transfers fast and reliable.

## Diagram
```mermaid
flowchart LR
  DC["Your Data Centre"] --- L["Dedicated line"] --- DX["Direct Connect Location"] --- AWS["AWS Region<br/>via Virtual Interface (VIF)"]
```

## How it works
1. Order a connection at a Direct Connect location (takes days to weeks).
2. Create a **Virtual Interface** (private, public or transit).
3. Attach it to a Virtual Private Gateway, Direct Connect Gateway or Transit Gateway.
4. Often paired with a VPN as a backup.

## Hands-on steps
Not included on purpose, because this service costs money. The **How it works** section above lists the setup flow for reference.

## Common mistakes
- Assuming the connection is encrypted.
- Building a single connection with no redundancy.
- Underestimating the setup time and partner coordination.

## Cheaper or free alternatives
- Site-to-Site VPN (module 14), faster to set up and cheaper.
- VPN as a backup path alongside Direct Connect.

## Cost note
**Paid. Theory only.** Port-hour charges plus data transfer out. See the [Direct Connect pricing page](https://aws.amazon.com/directconnect/pricing/).

Charged per port-hour plus data transfer out. There may also be cross-connect fees at the data centre.

## Interview questions
**Q: Is Direct Connect encrypted?**  
A: Not by default. You can enable MACsec or run IPsec VPN over it.

**Q: Why pair Direct Connect with a VPN?**  
A: The VPN acts as a quick, cheap backup path.

---
[Previous: AWS Client VPN](../15-client-vpn/README.md) | [Next: AWS Network Firewall](../17-network-firewall/README.md)
