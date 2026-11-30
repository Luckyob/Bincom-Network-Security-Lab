# Network Security Fundamentals – Evidence Notes

1. UFW Firewall Hardening
- Verified UFW status and existing firewall rules on the Azure Ubuntu VM.
- Removed duplicate SSH rules.
- Removed the unnecessary HTTP port 80 allowance.
- Confirmed default incoming traffic is denied and outgoing traffic is allowed.
- Retained SSH access.

2. Network Namespace Firewall Test
- Created an isolated network namespace named scanner.
- Configured a virtual Ethernet pair for communication between the namespace and host.
- Temporarily allowed TCP port 8000 from the scanner namespace.
- Nmap identified port 8000 as open before removing the temporary rule.
- After removing the rule, Nmap identified port 8000 as filtered.

Evidence:
- nmap_before_ufw.txt
- nmap_after_ufw.txt

3. HTTP and HTTPS Packet Capture
- Captured HTTP traffic using tcpdump on the loopback interface.
- Inspected http_plaintext.pcap and verified that the HTTP form data was visible.
- Captured HTTPS traffic using tcpdump on the loopback interface.
- Inspected https_encrypted.pcap to examine TLS traffic.

Evidence:
- http-auth-lab/http_plaintext.pcap
- http-auth-lab/https_encrypted.pcap

4. Nmap Service and Version Detection
- Performed Nmap service and version detection using -sV and default scripts using -sC.
- Identified SSH on port 22.
- Nmap also reported port 587 as open, but SMTP service identification was unsuccessful.

Evidence:
- service_version_scan.txt

5. Port 587 Investigation
- Confirmed that Ubuntu had no local TCP listener on port 587.
- Checked listening sockets using ss.
- Checked Docker containers and published ports.
- Inspected iptables NAT rules.
- Reviewed Azure NSG inbound security rules.
- Captured traffic on both the any and eth0 interfaces while scanning from Kali.
- Nmap continued to report port 587 as open with a SYN-ACK response.
- No corresponding packets were displayed in the Azure captures.

Conclusion:
The source of the port 587 response remains unidentified. The available evidence does not establish whether the response originates from the VM or an upstream network component. Further investigation is required.

6. Security Notes
- UFW currently allows inbound SSH only.
- Apache listens on port 80, but UFW does not allow inbound HTTP traffic.
- XRDP listens on port 3389, but UFW does not allow inbound RDP traffic.
- No Docker containers were running during the investigation.

