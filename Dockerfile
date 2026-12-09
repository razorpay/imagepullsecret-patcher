# build stage
FROM c.rzp.io/razorpay/rzp-docker-image-inventory-multi-arch:rzp-golden-image-base-golang-1.27-alpine3.24 AS builder
ENV GO111MODULE=on

WORKDIR /app

COPY go.mod .
COPY go.sum .

RUN go mod download

COPY . .

ARG TARGETARCH
RUN CGO_ENABLED=0 GOOS=linux GOARCH=${TARGETARCH} go build

# final stage
FROM c.rzp.io/razorpay/rzp-docker-image-inventory-multi-arch:rzp-golden-image-base-golang-1.27-alpine3.24

COPY --from=builder /app/imagepullsecret-patcher /app/

# Run as an unprivileged user: the patcher only talks to the Kubernetes API.
USER 65534:65534

ENTRYPOINT ["/app/imagepullsecret-patcher"]
