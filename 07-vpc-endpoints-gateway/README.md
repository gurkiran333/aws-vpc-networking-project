# Gateway VPC Endpoints (S3 and DynamoDB)  
**🟢 Free (hands-on)**

> **In one line:** A free private path from your VPC to S3 or DynamoDB. No internet and no NAT Gateway needed.

## What is it?
A gateway endpoint lets resources in a private subnet talk to **S3 or DynamoDB over the AWS network**, without an Internet Gateway or NAT Gateway.

## Why does it exist?
Private servers often need to read or write S3. Without an endpoint, that traffic would go through a NAT Gateway and the internet, which costs money and is less secure. A gateway endpoint keeps the traffic **inside the AWS network** for free.

## When should you use it?
- Private instances or containers that use S3 (backups, logs, assets) or DynamoDB.
- You want to avoid NAT Gateway data charges.
- Security rules say traffic must not go over the internet.

## When should you NOT use it?
- You need access from **on-premises** or from another region. Gateway endpoints do not support that (Interface endpoints are used instead).
- Services other than S3 and DynamoDB. They need Interface endpoints (paid).

## Key benefits
- **Free** (no hourly or data charge for the endpoint).
- No IGW, NAT or public IP needed.
- More secure: traffic stays in the AWS network.
- Endpoint policies can limit which buckets are reachable.

## Key concepts
| Term | Meaning |
|---|---|
| **Gateway vs Interface** | Gateway endpoint: only S3 and DynamoDB, free, works through route tables. Interface endpoint: many services, paid, uses ENIs. |
| **Prefix list** | A managed list of the S3 IP ranges, used as the route destination (`pl-xxxx`). |
| **Route table association** | You choose which route tables get the endpoint route. |
| **Endpoint policy** | A JSON policy that controls which actions and buckets are allowed through the endpoint. |
| **Regional** | Works only for S3 buckets in the **same region** as the VPC. |

## Real-world example
Private servers often need to read or write S3 (backups, logs, assets). A gateway endpoint does this securely and saves NAT Gateway cost.

**Scenario:** An app in a private subnet uploads nightly backups to S3. With the gateway endpoint, the upload never touches the internet and a NAT Gateway (about USD 30+ per month) is not needed.

## Diagram
```mermaid
flowchart LR
  E["EC2 in Private Subnet"] --> RT["private-rt<br/>S3 prefix list to endpoint"]
  RT --> VPCE["Gateway Endpoint"]
  VPCE --> S3["Amazon S3"]
  E -. "no internet needed" .- X["Internet"]
```

## How it works
1. You create the endpoint and pick the route tables to update.
2. AWS adds a route for the S3 *prefix list* pointing to the endpoint.
3. Traffic to S3 now stays on the AWS private network.
4. An endpoint policy can restrict which buckets are reachable.

## Hands-on steps (AWS Console)
**Before you start:** Modules 01 to 03 completed (`private-rt` exists).

1. Open **VPC Console > Endpoints > Create endpoint**.
2. Name tag: `s3-gateway-endpoint`.
3. Service category: **AWS services**.
4. In the Services search box type `s3`. Select the service ending with `.s3` whose **Type is Gateway**.
   - Do **not** pick the `Interface` type, it is paid.
5. VPC: `demo-vpc`.
6. Route tables: tick **`private-rt`** only.
7. Policy: **Full access** (you can restrict later).
8. Click **Create endpoint** and wait until the status is **Available**.

## Verify it works
- Open `private-rt > Routes`. A new route with destination `pl-xxxxxxxx` and target `vpce-xxxxxxxx` appears.
- The endpoint details list `private-rt` under **Route tables**.
- Optional (small cost): launch a private EC2 with an S3 IAM role and run `aws s3 ls`. It works with no internet.

## Common mistakes and troubleshooting
- Forgetting to select the private route table when creating the endpoint.
- Choosing the **Interface** type for S3 by mistake (it is paid).
- Bucket in a different region.
- A too-strict endpoint policy that blocks access.

## Cleanup (do this when finished)
1. Delete the endpoint (**Actions > Delete VPC endpoints**). The route is removed automatically.

## Cost note
Gateway endpoints for S3 and DynamoDB are **free**. (Interface endpoints are paid, see module 12.)

## Interview questions
**Q: Gateway endpoint vs interface endpoint?**  
A: Gateway: S3 and DynamoDB only, free, route-table based. Interface: most AWS services, paid, ENI based.

**Q: Does a gateway endpoint cost money?**  
A: No.

---
[Previous: Network ACL (NACL)](../06-network-acl/README.md) | [Next: VPC Peering](../08-vpc-peering/README.md)
