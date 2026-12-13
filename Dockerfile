# benchwarmer: the binary plus the docker CLI, which drives the host's Docker through its mounted socket.
FROM golang:1.27.5@sha256:69a66737734b5ce5a8fd0d5f4a6f2cfa052d4c5771d9617947b0603680551deb AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY *.go ./
ARG VERSION=dev
RUN CGO_ENABLED=0 go build -trimpath -ldflags "-s -w -X main.version=${VERSION}" -o /benchwarmer .

FROM docker:29.10.1-cli@sha256:960ff7847fdf81be967b26b92fb38d89a2c887452d9c4e235e82b39737183967
COPY --from=build /benchwarmer /usr/local/bin/benchwarmer
ENTRYPOINT ["benchwarmer"]
CMD ["-config", "/etc/benchwarmer/benchwarmer.yaml"]
