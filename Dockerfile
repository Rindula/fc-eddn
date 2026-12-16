FROM --platform=$BUILDPLATFORM golang:1.27.5-alpine@sha256:5f45016684b61f62471a0fb44e9f5db16a4583df2cd2897c8e601123415c124d AS build
RUN apk add --no-cache ca-certificates && mkdir /state
WORKDIR /src
COPY go.mod *.go ./
ARG TARGETOS
ARG TARGETARCH
ARG VERSION=0.0.0-dev
RUN CGO_ENABLED=0 GOOS="$TARGETOS" GOARCH="$TARGETARCH" go build -trimpath -ldflags "-s -w -X main.version=$VERSION" -o /out/fc-eddn .

FROM alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e
COPY --from=build /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=build --chown=65532:65532 /state/ /state/
COPY --from=build /out/fc-eddn /usr/local/bin/fc-eddn
USER 65532:65532
ENV FC_EDDN_STATE_DIR=/state
ENTRYPOINT ["fc-eddn"]
CMD ["sync"]
