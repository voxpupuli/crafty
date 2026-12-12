#!/bin/sh
# The image serves the API without TLS or authentication on port 8080, to every
# container on the network. Keep that port on the loopback interface, where the
# health check uses it, so that the only way in is port 8081 with a client
# certificate.
set -e

sed -i 's/^host = 0\.0\.0\.0$/host = 127.0.0.1/' /etc/puppetlabs/puppetdb/conf.d/jetty.ini
