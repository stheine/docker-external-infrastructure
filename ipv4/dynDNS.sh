#!/bin/bash

username=heine7.de
password=$(cat ~/data/dynDNS/password)

domain=heine7.de
domainHost=cloudy.heine7.de
domainWireGuard=wireguard4.heine7.de
domainSpasmodischeDysphonie=spasmodische-dysphonie.de

# crontab
# @reboot /home/stheine/docker/dynDNS.sh
# 0 * * * * /home/stheine/docker/dynDNS.sh

if [ ! -x /bin/ip ]; then
  echo 'ERROR: ip missing'
  echo 'sudo apt install -y iproute2'

  exit 1
fi

if [ ! -x /usr/bin/lshw ]; then
  echo 'ERROR: lshw missing'
  echo 'sudo apt install -y lshw'

  exit 1
fi

if [ ! -x /usr/bin/wget ]; then
  echo 'ERROR: wget missing'
  echo 'sudo apt install -y wget'

  exit 1
fi

device=$(sudo lshw -class network -short 2>/dev/null | grep Ethernet | awk '{print $2}')
# Note: Oracle cloud uses 1:1 NAT, so the public IP is not visible on the OS NIC.
# ipv4=$(ip address show ${device} | grep '\binet\b.*global' | awk '{print $2}' | sed 's#/.*$##')
ipv4=$(curl -4 -s ifconfig.me)
ipv6=$(ip address show ${device} | \
  grep '\binet6\b.*global' | \
  grep -v -E '(deprecated|temporary)' | \
  grep -v -E 'inet6 (fd..|2002):' | \
  awk '{print $2}' | \
  sed 's#/.*$##')

dns=$(nslookup ${domain})
dns_ipv4=$(echo "${dns}" | grep '^Address: .*\..*\..*\..*' | sed -e 's/^Address: *//')
dns_ipv6=$(echo "${dns}" | grep '^Address: .*:.*:.*:.*' | sed -e 's/^Address: *//')

dnsHost=$(nslookup ${domainHost})
dnsHost_ipv4=$(echo "${dnsHost}" | grep '^Address: .*\..*\..*\..*' | sed -e 's/^Address: *//')
dnsHost_ipv6=$(echo "${dnsHost}" | grep '^Address: .*:.*:.*:.*' | sed -e 's/^Address: *//')

dnsWireGuard=$(nslookup ${domainWireGuard})
dnsWireGuard_ipv4=$(echo "${dnsWireGuard}" | grep '^Address: .*\..*\..*\..*' | sed -e 's/^Address: *//')

dnsSpasmodischeDysphonie=$(nslookup ${domainSpasmodischeDysphonie})
dnsSpasmodischeDysphonie_ipv4=$(echo "${dnsSpasmodischeDysphonie}" | grep '^Address: .*\..*\..*\..*' | sed -e 's/^Address: *//')
dnsSpasmodischeDysphonie_ipv6=$(echo "${dnsSpasmodischeDysphonie}" | grep '^Address: .*:.*:.*:.*' | sed -e 's/^Address: *//')

if [ "${ipv4}" != "${dns_ipv4}" ] || \
  [ "${ipv6}" != "${dns_ipv6}" ] || \
  [ "${ipv4}" != "${dnsHost_ipv4}" ] || \
  [ "${ipv6}" != "${dnsHost_ipv6}" ] || \
  [ "${ipv4}" != "${dnsWireGuard_ipv4}" ] || \
  [ "${ipv4}" != "${dnsSpasmodischeDysphonie_ipv4}" ] || \
  [ "${ipv6}" != "${dnsSpasmodischeDysphonie_ipv6}" ] || \
  false;
then
  echo -e "System"
  echo -e "  device=${device}"
  echo -e "  ipv4=${ipv4}"
  echo -e "  ipv6=${ipv6}"

  echo -e "DNS"
  echo -e "  ${domain} ipv4=${dns_ipv4}"
  echo -e "  ${domain} ipv6=${dns_ipv6}"
  echo -e "  ${domainHost} ipv4=${dnsHost_ipv4}"
  echo -e "  ${domainHost} ipv6=${dnsHost_ipv6}"
  echo -e "  ${domainWireGuard} ipv4=${dnsWireGuard_ipv4}"
  echo -e "  ${domainSpasmodischeDysphonie} ipv4=${dnsSpasmodischeDysphonie_ipv4}"
  echo -e "  ${domainSpasmodischeDysphonie} ipv6=${dnsSpasmodischeDysphonie_ipv6}"

  echo "DynDNS update required"

  # Update heine7.de ----------------
  url="https://${username}:${password}@dyndns.strato.com/nic/update?hostname=${domain}&myip=${ipv4},${ipv6}"

  result=$(wget --quiet --output-document - ${url})

  # echo "dynDns update url:    ${url}"
  echo "dynDns update result: ${result}"

  # Update cloudy.heine7.de ----------------
  urlHost="https://${username}:${password}@dyndns.strato.com/nic/update?hostname=${domainHost}&myip=${ipv4},${ipv6}"

  result=$(wget --quiet --output-document - ${urlHost})

  # echo "dynDns (Host) update url:    ${urlHost}"
  echo "dynDns (Host) update result: ${result}"

  # Update wireguard.heine7.de ----------------
  urlWireGuard="https://${username}:${password}@dyndns.strato.com/nic/update?hostname=${domainWireGuard}&myip=${ipv4}"

  result=$(wget --quiet --output-document - ${urlWireGuard})

  # echo "dynDns (WireGuard) update url:    ${urlWireGuard}"
  echo "dynDns (WireGuard) update result: ${result}"

  # Update spasmodische-dysphonie.de ----------------
  urlSpasmodischeDysphonie="https://${username}:${password}@dyndns.strato.com/nic/update?hostname=${domainSpasmodischeDysphonie}&myip=${ipv4},${ipv6}"

  result=$(wget --quiet --output-document - ${urlSpasmodischeDysphonie})

  # echo "dynDns (SpasmodischeDysphonie) update url:    ${urlSpasmodischeDysphonie}"
  echo "dynDns (SpasmodischeDysphonie) update result: ${result}"

# else
#   echo "DynDNS up-to-date"
fi
