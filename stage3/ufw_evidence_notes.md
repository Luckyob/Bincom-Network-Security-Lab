# UFW Firewall Evidence

## Baseline Test
UFW was temporarily disabled on the Azure Ubuntu VM during the baseline external scan on December 8, 2026. The Azure Network Security Group remained active throughout the test.

The baseline scan showed:
- TCP 22: Open
- TCP 80: Filtered
- TCP 587: Open
- TCP 3389: Filtered

The external scan alone cannot isolate UFW behaviour because Azure NSG filtering remained active.

## Final Firewall State
UFW was re-enabled after the baseline test. The final configuration confirms:
- Default incoming policy: Deny
- Default outgoing policy: Allow
- Default routed policy: Deny
- SSH port 22: Rate limited for IPv4 and IPv6
- No inbound HTTP port 80 allow rule

## Validation
The separate network namespace test demonstrated UFW's effect: port 8000 was open with a temporary UFW allowance and filtered after the allowance was removed.

## Evidence Notes
- ufw_before_hardening.txt is a reconstructed status note based on the recorded baseline test, not an original terminal capture.
- ufw_after_hardening.txt is a manually transcribed copy of the final UFW status output.
- targeted_scan_before_hardening.txt contains the saved Nmap scan output.
