#!/bin/sh
# writes many.pem: 300 distinct self-signed P-256 CA certificates, more than
# the 256 anchors mach-tls once held, as a Windows ROOT store has
set -e
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
: > many.pem
i=0
while [ $i -lt 300 ]; do
    openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes \
        -keyout "$out/key.pem" -out "$out/cert.pem" -days 36500 \
        -subj "/CN=mach-tls many anchors $i" \
        -addext basicConstraints=critical,CA:TRUE \
        -addext keyUsage=critical,keyCertSign,cRLSign 2> /dev/null
    cat "$out/cert.pem" >> many.pem
    i=$((i + 1))
done
