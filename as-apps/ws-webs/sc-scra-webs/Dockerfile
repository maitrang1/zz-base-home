FROM debian:12-slim AS buil
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl xz-utils && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL -o /tmp/zig.tar.xz https://ziglang.org/download/0.17.0/zig-x86_64-linux-0.17.0.tar.xz && echo "1cbe9df9f27e6b78d14ccbca43b6703a404ef79ef1c463de901d7f088d4e2026  /tmp/zig.tar.xz" | sha256sum -c - && mkdir /opt/zig && tar -xJf /tmp/zig.tar.xz -C /opt/zig --strip-components=1 && rm /tmp/zig.tar.xz
WORKDIR /src
COPY vd-vend-deps/sqlite-3540100/sqlite-amalgamation-3540100 vd-vend-deps/sqlite-3540100/sqlite-amalgamation-3540100
COPY as-apps/ws-webs/sc-scra-webs as-apps/ws-webs/sc-scra-webs
WORKDIR /src/as-apps/ws-webs/sc-scra-webs
RUN rm -rf zig-out dist .zig-cache && /opt/zig/zig build -Doptimize=ReleaseSafe -Dtarget=x86_64-linux-musl --prefix /out
FROM alpine:3.20
RUN adduser -D -u 10001 scra
WORKDIR /app
COPY --from=buil /out/bin/sc-scra-webs /app/sc-scra-webs
COPY as-apps/ws-webs/sc-scra-webs/aa-conf-main.json /app/aa-conf-main.json
COPY as-apps/ws-webs/sc-scra-webs/cl-clou-entr.sh /app/cl-clou-entr.sh
USER scra
ENTRYPOINT ["/bin/sh", "/app/cl-clou-entr.sh"]
CMD ["help"]
