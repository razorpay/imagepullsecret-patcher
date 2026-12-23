# build stage
FROM golang:1.27-alpine3.24 AS builder

ENV GO111MODULE=on

WORKDIR /app

COPY go.mod .
COPY go.sum .

RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build

# final stage
# scratch keeps the Go toolchain and every OS package out of the runtime image,
# so the shipped artifact is a single static binary with no EOL surface.
FROM scratch

COPY --from=builder /app/imagepullsecret-patcher /app/

USER 10001

ENTRYPOINT ["/app/imagepullsecret-patcher"]
