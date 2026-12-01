# Site-to-Site VPN Module

Pass an existing Transit Gateway, its hybrid and inspection return route table IDs, and a map of customer peers. The module creates customer gateways, BGP VPNs, one association per attachment to the hybrid table, and one propagation per attachment into the inspection return table.

Use stable peer names as map keys. Each peer needs a public IPv4 address, customer ASN, and two distinct inside tunnel CIDRs. Use an empty `peers` map to plan removal of the resources this module owns. The Transit Gateway owner manages the shared routing and firewall policy.

Both tunnels use IKEv2. AWS generates the pre-shared keys and stores them in Secrets Manager. The outputs give the router team the AWS-side ASN, VPN IDs, and inside and outside tunnel addresses.
