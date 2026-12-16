# Glossary (simple words)

| Term | Simple meaning |
|---|---|
| **Region** | A geographic area with AWS data centres (for example Mumbai, `ap-south-1`). |
| **Availability Zone (AZ)** | One or more separate data centres inside a region. |
| **VPC** | Your private network in AWS. |
| **CIDR** | A way to write an IP range, like `10.0.0.0/16`. A bigger number after `/` means fewer IPs. |
| **Subnet** | A smaller part of a VPC, inside one AZ. |
| **Multi-AZ** | Running the same layout in two or more AZs so one failure does not stop the app. |
| **Public subnet** | A subnet with a route to an Internet Gateway. |
| **Private subnet** | A subnet with no direct route to the internet. |
| **Route table** | Rules that decide where network traffic goes. |
| **Internet Gateway (IGW)** | The door between your VPC and the internet. |
| **NAT Gateway** | Lets private resources go out to the internet, but not be reached from it. |
| **Security Group** | Instance-level firewall, stateful, allow rules only. |
| **Network ACL** | Subnet-level firewall, stateless, allow and deny rules. |
| **Stateful / Stateless** | Stateful automatically allows reply traffic. Stateless needs a rule for the reply. |
| **ENI** | Elastic Network Interface, a virtual network card. |
| **Elastic IP** | A fixed public IPv4 address you own until you release it. |
| **Endpoint** | A private path from your VPC to an AWS service. |
| **Peering** | A private link between two VPCs. |
| **Ephemeral ports** | Temporary ports (1024-65535) used for replies. |
| **Prefix list** | A named group of CIDR blocks, such as all S3 IPs. |
