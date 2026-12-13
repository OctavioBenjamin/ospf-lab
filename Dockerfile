FROM frrouting/frr:latest AS router
RUN apk add --no-cache tcpdump vim

FROM alpine:latest AS host
RUN apk add --no-cache tcpdump vim
