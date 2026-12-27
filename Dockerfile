# benchwarmer: the binary plus the docker CLI, which drives the host's Docker through its mounted socket.
FROM golang:1.27.5@sha256:3e9fdd830830e9c6005d172aefd8a14aa1fd193c9975c6cb244b7810173f6d1a AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY *.go ./
ARG VERSION=dev
RUN CGO_ENABLED=0 go build -trimpath -ldflags "-s -w -X main.version=${VERSION}" -o /benchwarmer .

FROM docker:29.10.2-cli@sha256:cc8dfc3346c62e18fef4a763004e6a4a09edbe23c2796b5a531bc416fea27439
COPY --from=build /benchwarmer /usr/local/bin/benchwarmer
ENTRYPOINT ["benchwarmer"]
CMD ["-config", "/etc/benchwarmer/benchwarmer.yaml"]
