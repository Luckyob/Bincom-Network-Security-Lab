# 🛡️ Network Security Fundamentals – Port Scanning, Packet Capture and Host Firewall Hardening

## 📌 Project Overview

This project was carried out as part of the Bincom Cybersecurity Internship onboarding activities. It involved assessing the network exposure of an Azure-hosted Ubuntu Server through network reconnaissance, packet capture, protocol analysis, host-based firewall configuration and post-hardening validation.

The practical assessment was conducted using Kali Linux as the testing workstation and Ubuntu Server 24.04.5 LTS hosted on Microsoft Azure as the target system.

The project was completed in three stages:

1. 🔍 Network Reconnaissance and Service Enumeration
2. 📡 Packet Capture and Protocol Analysis
3. 🔥 Host-Based Firewall Hardening, Validation and Network Investigation

## 🧪 Lab Environment

| Component | Details |
|---|---|
| 💻 Testing Machine | Kali Linux |
| 🎯 Target Machine | Ubuntu Server 24.04.5 LTS |
| ☁️ Hosting Platform | Microsoft Azure |
| 🌐 Target Private IP | 172.16.0.4 |
| 🙈 Target Public IP | Redacted |
| 🧱 Firewall | UFW |
| 🦈 Packet Analysis | Wireshark 4.6.6 |
| 📦 Network Capture | tcpdump |
| 🗺️ Scanning Tool | Nmap |

## 🔍 Stage 1 – Network Reconnaissance and Service Enumeration

### 🎯 Objective

To identify accessible ports, running services, service versions and potential network exposure on the Azure Ubuntu server.

### ⚙️ Activities Performed

Nmap was used to perform host discovery, TCP port scanning, service/version detection and operating-system fingerprinting.

Commands used included:

```bash
nmap -Pn -p 22 <TARGET_IP>
```

```bash
sudo nmap -sS -Pn -p- -T4 <TARGET_IP> -oN full_tcp_scan.txt
```

```bash
sudo nmap -sV -sC -Pn -p 22,587 <TARGET_IP> -oN service_version_scan.txt
```

```bash
sudo nmap -O -Pn <TARGET_IP> -oN os_detection.txt
```

```bash
sudo nmap -A -Pn -p 22,587 <TARGET_IP> -oN detailed_enumeration.txt
```

### 🔑 Findings

Initial reconnaissance identified the following externally visible TCP ports:

| Port | State | Service | Observation |
|---|---|---|---|
| 22/tcp | 🟢 Open | 🔐 SSH | OpenSSH 9.6p1 Ubuntu |
| 587/tcp | 🟢 Open | 📧 Submission | SMTP commands could not be established |

The full TCP scan identified ports 22 and 587 as open, while 65,533 ports were filtered.

Server-side inspection also identified Apache listening on port 80. UFW was initially inactive.

Port 587 was recorded for further investigation because Nmap reported it as open, but its service probe could not confirm an active SMTP service.

### ✅ Stage 1 Outcome

Network reconnaissance established the initial network exposure of the target system and provided information for the subsequent packet analysis and firewall-hardening activities.

---

## 📡 Stage 2 – Packet Capture and Protocol Analysis

### 🎯 Objective

To capture and analyse network traffic between Kali Linux and the Azure Ubuntu server, examine SSH communication and compare plaintext HTTP traffic with HTTPS/TLS traffic.

### 🧰 Tools Used

- 📦 tcpdump
- 🦈 Wireshark 4.6.6
- 🐉 Kali Linux
- 🌐 curl

### 🔐 SSH Traffic Capture

Traffic was captured using tcpdump while SSH connections were initiated from Kali Linux.

```bash
sudo tcpdump -i any -nn 'host <TARGET_IP> and (tcp port 22 or tcp port 587)' -w azure_traffic.pcap
```

The capture was reviewed using Wireshark with the display filter:

```text
tcp.port == 22
```

### 👀 SSH Capture Findings

The packet analysis revealed:

- TCP SYN, SYN-ACK and ACK connection establishment.
- SSH version banners exchanged between the client and server.
- SSH key exchange messages.
- Encrypted SSH packets following key exchange.
- TCP acknowledgements and retransmissions.
- FIN/ACK packets indicating connection termination.

The identified SSH versions were:

- Kali Linux: OpenSSH 10.3p1 Debian-5.
- Ubuntu Server: OpenSSH 9.6p1 Ubuntu-3ubuntu13.20.

### 🌍 HTTP and HTTPS Packet Capture

Separate controlled authentication tests were conducted on the Ubuntu server.

An HTTP test server was configured on the loopback interface using port 8081. A simulated login request was submitted, and tcpdump captured the traffic in:

```text
http_plaintext.pcap
```

The captured HTTP request showed the submitted form data in plaintext. 🔓

A separate HTTPS test server was configured on the loopback interface using port 8443 with a self-signed certificate. A simulated login request was submitted, and the resulting traffic was saved as:

```text
https_encrypted.pcap
```

The HTTPS capture was retained for TLS traffic analysis. 🔒 The credentials used in both demonstrations were simulated lab values.

### ✅ Stage 2 Outcome

The packet-capture activities provided practical experience in TCP communication, SSH negotiation, encrypted traffic, plaintext HTTP exposure and packet-level analysis.

The HTTP and HTTPS tests demonstrated the difference between transmitting application data without encryption and using TLS to protect communication.

---

## 🔥 Stage 3 – Host-Based Firewall Hardening, Validation and Network Investigation

### 🎯 Objective

To configure UFW on the Ubuntu server, restrict unnecessary inbound connections, preserve SSH administrative access, validate firewall behaviour and investigate the unexpected external accessibility of TCP port 587.

### 🧱 Initial Firewall Status

The initial firewall inspection was performed using:

```bash
sudo ufw status verbose
```

The result showed that UFW was inactive.

### 🛠️ Firewall Configuration

The initial configuration included allowing SSH and HTTP traffic and setting the default firewall policies.

```bash
sudo ufw allow 22/tcp
sudo ufw allow 80/tcp
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw enable
```

During the subsequent review, the explicit SSH rule was identified as a duplicate of the OpenSSH application rule in effect. The earlier HTTP port 80 allowance was also removed because it was not required for the intended final inbound policy.

The final configuration retained the OpenSSH application rule and established the following policies:

| Rule | Final Configuration |
|---|---|
| 🔐 OpenSSH – TCP 22 | ✅ Allowed (IPv4 and IPv6) |
| 🌍 HTTP – TCP 80 | 🚫 No inbound UFW allow rule |
| 🖥️ XRDP – TCP 3389 | 🚫 No inbound UFW allow rule |
| ⬇️ Default Incoming | 🚫 Deny |
| ⬆️ Default Outgoing | ✅ Allow |
| 🧱 UFW Status | 🟢 Active |

Server-side socket inspection showed Apache listening on port 80 and XRDP listening on port 3389. However, neither had an inbound UFW allow rule in the final configuration.

No local process was found listening on port 587.

### 🧪 Controlled Firewall Validation – Network Namespace Test

A temporary network namespace named `scanner` was created on the Ubuntu server to test the effect of UFW rules.

The network configuration used:

| Interface | IP Address |
|---|---|
| Host-side veth-host | 10.10.10.1/24 |
| Namespace-side veth-scanner | 10.10.10.2/24 |

A temporary UFW rule was added to allow TCP traffic from the namespace to port 8000:

```bash
sudo ufw allow from 10.10.10.2 to any port 8000 proto tcp
```

A scan from the namespace identified port 8000 as:

```text
8000/tcp open
```

After the temporary allow rule was removed, the same scan was repeated. Port 8000 was then identified as:

```text
8000/tcp filtered
```

This demonstrated that the firewall rule controlled access to the test service. The port was reachable while the temporary allow rule was active and became filtered after the rule was removed.

📂 Evidence files:

- `nmap_before_ufw.txt`
- `nmap_after_ufw.txt`

### 🕵️ Investigation of Unexpected Port 587 Accessibility

External Nmap scans continued to report TCP port 587 as open, despite the absence of a local listening process on the Ubuntu server.

Several investigation methods were used to determine the source of the response.

**1. 🗺️ Focused Nmap Scans**

A SYN scan was performed:

```bash
sudo nmap -sS -Pn -p 587 <TARGET_IP>
```

A TCP-connect scan was also performed:

```bash
sudo nmap -sT -Pn -p 587 --reason <TARGET_IP>
```

Both scans reported port 587 as open. The TCP-connect scan reported a SYN-ACK response. However, the SMTP service probe could not establish SMTP commands.

**2. 🔌 Local Socket Inspection**

The server was checked using:

```bash
sudo ss -lntp
```

A focused check was also performed:

```bash
sudo ss -lntp | grep ':587' || echo "No local listener on port 587"
```

No local process was identified listening on port 587.

**3. 🐳 Docker Container Inspection**

Running containers and published ports were checked using:

```bash
sudo docker ps --format "table {{.Names}}\t{{.Ports}}"
```

No running containers or published port 587 mapping were identified.

**4. 🔀 iptables NAT Inspection**

The NAT table was reviewed using:

```bash
sudo iptables -t nat -L -n -v
```

Docker-related chains and general masquerading entries were present, but no visible port-587-specific forwarding or redirection rule was identified.

**5. ☁️ Azure Network Security Group Review**

The Azure NSG inbound rules were reviewed.

The rules included:

- SSH allow rule for TCP port 22.
- AllowVnetInBound.
- AllowAzureLoadBalancerInBound.
- DenyAllInBound.

No explicit inbound allow rule for TCP port 587 was identified.

**6. ⚖️ Public IP and Load Balancer Checks**

The public IP was confirmed as belonging to the virtual machine. No Load Balancer association was identified.

**7. 🧭 Effective Route Inspection**

The effective routes assigned to the virtual machine were reviewed. The default route pointed to the Internet, but the route entries did not provide a port-specific explanation for the port 587 response.

**8. 📦 tcpdump Investigation**

Packet-capture attempts were made on all interfaces and directly on the main network interface.

Commands included:

```bash
sudo tcpdump -ni any -vvv 'tcp port 587'
```

```bash
sudo tcpdump -ni eth0 -vvv 'tcp port 587'
```

External scans were initiated while the captures were running. The tests did not display matching port 587 packet details on eth0 during the observation windows.

### ❓ Port 587 Investigation Result

The investigation established that external Nmap scans continued to report port 587 as open and received a SYN-ACK response. However, no local listener, running Docker container mapping, visible port-specific NAT forwarding rule, explicit Azure NSG allow rule or Load Balancer association was identified.

The packet-capture attempts on the server did not establish where the externally observed response was being generated.

The source of the port 587 response therefore remains unresolved. It was documented as an observation requiring further investigation rather than attributed to a specific Azure component or local service without sufficient evidence.

### ✅ Stage 3 Outcome

UFW was successfully activated and configured with a default-deny incoming policy and default-allow outgoing policy. The unnecessary HTTP allowance and duplicate SSH rule were removed, while SSH access was preserved.

The network-namespace test confirmed the effect of the firewall rule through the observed change of port 8000 from open to filtered.

The port 587 investigation documented the discrepancy between external Nmap results and server-side inspection. Although several possible sources were examined, the origin of the response could not be determined.

---

## 🔑 Key Findings

- 🟢 Initial reconnaissance identified TCP ports 22 and 587 as open.
- 🧱 UFW was initially inactive and was successfully activated.
- 🚫 The final UFW policy denied incoming connections by default and allowed outgoing connections.
- 🔐 OpenSSH was retained as the required inbound exception.
- 🧹 The earlier HTTP allowance and duplicate SSH rule were removed.
- 🖥️ Apache and XRDP were listening locally, but neither had an inbound UFW allow rule in the final configuration.
- 🧪 The network-namespace test demonstrated that port 8000 changed from open to filtered after removal of its temporary allow rule.
- 📡 SSH traffic was successfully captured and analysed.
- 🌍 Separate controlled HTTP and HTTPS packet captures were created.
- 📧 No local listener or confirmed SMTP service was identified on port 587.
- 🔎 Docker, iptables NAT, Azure NSG, Load Balancer, effective route and tcpdump checks did not identify the source of the port 587 response.
- ❓ The source of the externally observed port 587 response remains unresolved.

## 🧰 Tools and Technologies

| Tool | Purpose |
|---|---|
| 🗺️ Nmap | Network scanning and service enumeration |
| 📦 tcpdump | Network traffic capture |
| 🦈 Wireshark | Packet inspection and protocol analysis |
| 🧱 UFW | Linux host firewall configuration |
| 🐳 Docker CLI | Container and published-port inspection |
| 🔀 iptables | NAT and firewall rule inspection |
| ☁️ Azure | Virtual machine hosting and network security configuration |
| 🐉 Kali Linux | Security testing workstation |
| 🐧 Ubuntu Server | Target environment |

## 📁 Repository Structure

```text
Bincom-Network-Security-Lab/
│
├── README.md
│
├── NETWORK SECURITY ONBOARDING REPORT.pdf
│
├── stage1/
│   ├── os_detection.txt
│   ├── service_version_scan.txt
│   ├── detailed_enumeration.txt
│   └── full_tcp_scan.txt
│
├── stage2/
│   ├── azure_traffic.pcap
│   └── post_hardening_scan.txt
│
├── stage3/
│   ├── evidence_notes.md
│   ├── harden_ufw.sh
│   ├── nmap_before_ufw.txt
│   ├── nmap_after_ufw.txt
│   ├── service_version_scan.txt
│   │
│   └── http-auth-lab/
│       ├── http_plaintext.pcap
│       └── https_encrypted.pcap
│
└── screenshots/
```

## 🏁 Conclusion

This project provided practical experience in network reconnaissance, service enumeration, packet capture, protocol analysis, Linux firewall configuration and network troubleshooting.

The three stages demonstrated the process of identifying network exposure, examining communication at packet level, hardening a Linux host and validating the resulting firewall behaviour.

The investigation into port 587 also demonstrated the importance of verifying scan results against server-side and cloud-network evidence. Although the source of the externally observed response could not be identified, the investigation steps and limitations were documented for further review.

**📝 Assessment:** Network Security Fundamentals – Port Scanning, Packet Capture and Host Firewall Hardening  
**🧪 Environment:** Kali Linux and Azure-hosted Ubuntu Server 24.04.5 LTS
