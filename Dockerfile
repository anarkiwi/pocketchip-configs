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
RUN sh /tests/cpufreq.sh
RUN timeout 30 xvfb-run -a awesome -c /tests/focus.lua && test -f /tmp/passed
FROM test AS icons
RUN . /etc/X11/Xsession.d/55pocketchip-vice-icons && test -z "$G_RESOURCE_OVERLAYS"
RUN sed -i 's/^Components: main$/Components: main contrib/' /etc/apt/sources.list.d/debian.sources && \
    apt-get update && apt-get install -y --no-install-recommends lua5.3 && \
    apt-get download vice && dpkg-deb -x vice_*.deb /
RUN export G_RESOURCE_OVERLAYS=/unrelated=/tmp && . /etc/X11/Xsession.d/55pocketchip-vice-icons && \
    test "${G_RESOURCE_OVERLAYS%%:*}" = /unrelated=/tmp && lua /tests/icons.lua
