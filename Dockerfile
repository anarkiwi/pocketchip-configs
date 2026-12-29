FROM debian:trixie AS deps
RUN apt-get update && apt-get install -y --no-install-recommends \
    awesome xvfb xauth x11-utils x11-xserver-utils debhelper build-essential
FROM deps AS package
WORKDIR /build/pocketchip-configs
COPY pocketchip-configs/ ./
RUN dpkg-buildpackage -b -us -uc
FROM deps AS test
COPY --from=package /build/*.deb /build/
RUN dpkg-deb -x /build/*.deb / && cp -R /etc/skel/.config /root/
COPY tests/ /tests/
RUN timeout 30 xvfb-run -a awesome -c /tests/focus.lua && test -f /tmp/passed
