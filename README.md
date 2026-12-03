# ARQOP Doriancoin image

[![Image build](https://github.com/arqop/docker-doriancoin/actions/workflows/publish.yml/badge.svg)](https://github.com/arqop/docker-doriancoin/actions/workflows/publish.yml)

A small, non-root container for the upstream Doriancoin Core Linux release. The image packages the upstream daemon and CLI binaries; it does not compile Doriancoin source. The x86_64 release archive is pinned by SHA-256 in the Dockerfile.

- Upstream project: <https://github.com/doriancoin-project/doriancoin>
- ARQOP source fork: <https://github.com/arqop/doriancoin>
- Image: `ghcr.io/arqop/doriancoin:v0.21.83-arqop1`
- Mainnet P2P: TCP 1949, published by the sample Compose file
- RPC: TCP 1950, private to the container network
- Data and home: `/home/doriancoin/.doriancoin`, owned by UID/GID 10001
- Runtime user: UID/GID 10001; daemon is the direct container entrypoint

## Elias image build and smoke check

Run from `/mnt/disk6/arqop/docker-doriancoin` on Elias:

```sh
docker build --platform linux/amd64 -t ghcr.io/arqop/doriancoin:v0.21.83-arqop1 .
docker run --rm ghcr.io/arqop/doriancoin:v0.21.83-arqop1 --version
```

Pushing the `v0.21.83` Git tag runs the GitHub Actions workflow and publishes the same versioned image plus `latest` to GHCR.

## Compose use

Copy `doriancoin.conf.example` to `doriancoin.conf`, set a unique long RPC password, then create the data directory with ownership for UID 10001. The sample publishes only P2P; it does not publish RPC.

```sh
cp doriancoin.conf.example doriancoin.conf
mkdir -p doriancoin-data
sudo chown -R 10001:10001 doriancoin-data
docker compose up -d
```

Keep the RPC password out of Git. Back up the data directory before changing the image or performing any chain recovery.

## License

The Docker recipe and deployment files are MIT licensed. Doriancoin's upstream license is included at `licenses/upstream-COPYING`.

## RPC credentials and access

The daemon reads unique `DORIANCOIN_RPC_USER` and `DORIANCOIN_RPC_PASSWORD` values from the parent `/mnt/disk6/arqop/.env` through read-only Compose secrets. Its entrypoint applies them to `/home/doriancoin/.doriancoin/doriancoin.conf` at startup and keeps that file at mode 0600. RPC is restricted to loopback and the dedicated `10.240.16.0/24` backend network; RPC is not published on the host. P2P remains published on the coin's existing port. To rotate credentials, update those two values in the root `.env` and recreate `doriancoin` with `docker compose up -d doriancoin` from `/mnt/disk6/arqop`; a plain container restart does not refresh Compose secrets.
