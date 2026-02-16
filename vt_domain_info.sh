#!/bin/bash

APIKEY="$1"
DOMAIN="$2"

if [[ -z "$APIKEY" || -z "$DOMAIN" ]]; then
    echo "Usage: $0 <APIKEY> <DOMAIN>"
    exit 1
fi

URL="https://www.virustotal.com/vtapi/v2/domain/report?apikey=${APIKEY}&domain=${DOMAIN}"

echo "[+] Querying VirusTotal for domain: $DOMAIN"
RESPONSE=$(curl -s "$URL")

if [[ -z "$RESPONSE" ]]; then
    echo "[-] No response from VirusTotal"
    exit 1
fi

# Output files
IPS_FILE="ips.txt"
SUBS_FILE="subdomains.txt"

# Clear old files
> "$IPS_FILE"
> "$SUBS_FILE"

echo "[+] Extracting IP addresses..."

# From resolutions
echo "$RESPONSE" | jq -r '.resolutions[]?.ip_address' >> "$IPS_FILE"

# From subdomains if object format
echo "$RESPONSE" | jq -r '.subdomains[]?.ip_address' 2>/dev/null >> "$IPS_FILE"

# Clean & deduplicate IPs
sort -u "$IPS_FILE" -o "$IPS_FILE"

echo "[+] Extracting subdomains..."

# Case 1: subdomains as strings
echo "$RESPONSE" | jq -r '.subdomains[]? | select(type=="string")' >> "$SUBS_FILE"

# Case 2: subdomains as objects
echo "$RESPONSE" | jq -r '.subdomains[]? | select(type=="object") | .domain' 2>/dev/null >> "$SUBS_FILE"

# Clean & deduplicate subdomains
sort -u "$SUBS_FILE" -o "$SUBS_FILE"

echo
echo "======================="
echo " Results Saved"
echo "======================="
echo "IPs        → $IPS_FILE"
echo "Subdomains → $SUBS_FILE"
echo
echo "[+] Done."
