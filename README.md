# frp Docker image

A single image containing both [frpc](https://github.com/fatedier/frp) and `frps`. Choose the process with `FRP_MODE` (or the first container argument), and mount its TOML configuration at `/etc/frp/frpc.toml` or `/etc/frp/frps.toml`.

The image is published as `docker.io/xlousp/frp`. The default mode is `frpc`. Supported platforms are `linux/amd64` and `linux/arm64`.

## Server (`frps`)

Create `/etc/frp/frps.toml` on the host, for example:

```toml
bindPort = 7000
auth.method = "token"
auth.token = "replace-with-a-secure-token"

webServer.port = 7500
webServer.user = "admin"
webServer.password = "replace-this-password"
```

Run with Docker:

```sh
docker run -d \
  --name frps \
  --restart unless-stopped \
  -p 7000:7000 \
  -p 7500:7500 \
  -v /etc/frp/frps.toml:/etc/frp/frps.toml:ro \
  -e FRP_MODE=frps \
  docker.io/xlousp/frp:latest
```

## Client (`frpc`)

Create `/etc/frp/frpc.toml` on the host, for example:

```toml
serverAddr = "your-server.example.com"
serverPort = 7000
auth.method = "token"
auth.token = "replace-with-a-secure-token"

[[proxies]]
name = "ssh"
type = "tcp"
localIP = "127.0.0.1"
localPort = 22
remotePort = 6000
```

Run with Docker, using host networking when the client should reach services on the host:

```sh
docker run -d \
  --name frpc \
  --restart unless-stopped \
  --network host \
  -v /etc/frp/frpc.toml:/etc/frp/frpc.toml:ro \
  -e FRP_MODE=frpc \
  docker.io/xlousp/frp:latest
```

You can also choose the mode as the first argument, for example `docker run ... docker.io/xlousp/frp:latest frps`. Set `FRP_CONFIG` to use a configuration file at another path. Additional arguments after the mode are passed to the selected FRP program.

## Build and publish

The GitHub Actions workflow builds and pushes multi-platform images on pushes to `main`, version tags, and manual runs. Add these repository secrets:

- `DOCKERHUB_USERNAME`: Docker Hub account name
- `DOCKERHUB_TOKEN`: Docker Hub access token with permission to push to `xlousp/frp`

FRP version is pinned in the `Dockerfile` (`FRP_VERSION`, currently `0.72.1`).
