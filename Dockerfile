FROM golang:1.27.5-alpine3.24 as development
WORKDIR /build
COPY . /build
RUN go build \
    -o alertmanager-to-bigquery \
    -ldflags "-X main.Commit=$COMMIT_HASH -X 'main.BuildTime=`date '+%b %_d %Y, %H:%M:%S'`'" \
    ./cmd/alertmanager-to-bigquery
RUN go install github.com/mitranim/gow@3b8e4d082711cd6f5ce5139450fcb3d01613c546
ENTRYPOINT ["gow", "run", "./cmd/alertmanager-to-bigquery"]


FROM alpine:3.24
RUN apk upgrade --no-cache && apk add --no-cache ca-certificates
COPY --from=development /build/alertmanager-to-bigquery /alertmanager-to-bigquery
ENTRYPOINT ["/alertmanager-to-bigquery"]
