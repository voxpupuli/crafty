FROM ubuntu:26.04

ENV DEBIAN_FRONTEND=noninteractive

# Install OpenVox agent and Apache once at image build time.
RUN apt-get update \
  && apt-get install -y --no-install-recommends curl ca-certificates \
  && curl -LR https://apt.voxpupuli.org/openvox9-release-ubuntu26.04.deb -o /tmp/openvox9-release-ubuntu26.04.deb \
  && dpkg -i /tmp/openvox9-release-ubuntu26.04.deb \
  && apt-get update \
  && apt-get install -y --no-install-recommends openvox-agent=9.5.0-1+ubuntu26.04 apache2=2.4.66-2ubuntu2.10 \
  && rm -rf /var/lib/apt/lists/* /tmp/openvox9-release-ubuntu26.04.deb

COPY ./scripts/webserver-entrypoint.sh /usr/local/bin/webserver-entrypoint.sh
RUN chmod +x /usr/local/bin/webserver-entrypoint.sh

ENTRYPOINT ["/usr/local/bin/webserver-entrypoint.sh"]
