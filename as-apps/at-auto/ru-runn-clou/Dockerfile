FROM debian:12-slim AS buil
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl xz-utils && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL -o /tmp/zig.tar.xz https://ziglang.org/download/0.17.0/zig-x86_64-linux-0.17.0.tar.xz && echo "1cbe9df9f27e6b78d14ccbca43b6703a404ef79ef1c463de901d7f088d4e2026  /tmp/zig.tar.xz" | sha256sum -c - && mkdir /opt/zig && tar -xJf /tmp/zig.tar.xz -C /opt/zig --strip-components=1 && rm /tmp/zig.tar.xz
WORKDIR /src
COPY . .
RUN /opt/zig/zig build -Doptimize=ReleaseSafe -Dtarget=x86_64-linux-musl --prefix /out
FROM alpine:3.20
RUN adduser -D -u 10001 runn
WORKDIR /app
COPY --from=buil /out/bin/ru-runn-clou /app/ru-runn-clou
COPY aa-conf-main.json /app/aa-conf-main.json
USER runn
ENV PORT=10000
EXPOSE 10000
CMD ["/app/ru-runn-clou", "serve"]
