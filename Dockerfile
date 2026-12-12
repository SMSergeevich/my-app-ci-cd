# ---------- Стадия сборки ----------
FROM golang:1.26.0-alpine AS builder

WORKDIR /app

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /app/tracker .

# ---------- Рантайм ----------
FROM alpine:3.20

RUN apk add --no-cache ca-certificates tzdata

WORKDIR /app

COPY --from=builder /app/tracker /app/tracker
COPY tracker.db /app/tracker.db

ENTRYPOINT ["/app/tracker"]