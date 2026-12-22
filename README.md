# Docker images for Adobe Campaign, community edition

Develop and test on a local Adobe Campaign instance with Docker images per infrastructure:

| Image        | Package                                | Java | PostgreSQL | Size   |
| ------------ | -------------------------------------- | ---- | ---------- | ------ |
| `debian13`   | `nlserver6-v7-[BUILD]-amd64_deb13.deb` | 21   | 17         | 590 MB |
| `debian12`   | `nlserver6-v7-[BUILD]-amd64_deb12.deb` | 17   | 15         | 570 MB |
| `almalinux9` | `nlserver6-v7-[BUILD]-x86_64_rh9.rpm`  | 17   | 16         | 332 MB |
| `debian9`    | Deprecated                             | 8    | 9          | -      |

These files are an upgrade of the official [adobe/acc_docker](https://github.com/adobe/acc_docker) with the following new features:

- **Recent images**: Debian 12 & 13, AlmaLinux 9 (compatible with RHEL 9)
- **SQL access** via the PostgreSQL port
- **Docker Compose** for customization: ports, names...
- **Smaller images** with the removal of Vertica, Snowflake, BigQuery and apt packages - and usage of the base `slim` images
- **& more!** Persistent database in a volume, Health check with `--wait`, Clean PostgreSQL shutdown, UTF-8 database

## Installation

1. Clone this repository.
1. Download `nlserver6-v7-*` from [Adobe Software Distribution](https://experience.adobe.com/#/downloads/content/software-distribution/en/campaign.html) to `sources/`.
1. Build and start the server:

   ```sh
   PORT=8081 docker compose up -d --build --wait debian13
   ```

1. Connect with the login `admin` and the password `neo`:
   - Browser: `http://localhost:8081/nl/jsp/logon.jsp`
   - Client console and SOAP: `http://localhost:8081`

## Change the Campaign build

The database is created with the image. Delete both the container and the database:

```sh
docker compose rm --stop --force debian13
docker volume rm acc_docker_community_debian13
```

Then replace the package in `sources/`, and build again.

## Changelog

### AlmaLinux 9

From Debian 13: same Campaign configuration scripts, with the RHEL equivalents in `almalinux9/`.

#### Changed

- Debian 13 to AlmaLinux 9
- Java 21 to 17, as required by the package
- PostgreSQL 17 to 16, with its data in `/var/lib/pgsql`
- `apache2` to `httpd`, configured by `almalinux9/apache.sh`
- `apache2ctl` and `/etc/init.d/postgresql` rewritten, as there is no systemd in the image
- The latest build is installed when `sources/` has several `rh9` packages

#### Added

- EPEL repository, for `xalan-c`
- `libpq`, not declared by the package but required to connect to PostgreSQL

#### Removed

- `openssh-server` and `wget`

#### Known issue

- Apache crashes if it is started while Campaign is running. Restart the container instead.

### Debian 13

From Debian 12: 96% identical (`diff debian12/Dockerfile debian13/Dockerfile`)

#### Changed

- Debian 12 to 13
- Java 17 to 21
- PostgreSQL 15 to 17

### Debian 12

From Debian 9: 88% identical (`diff ACC-Standalone/Dockerfile debian12/Dockerfile`)

#### Added

- `compose.yml`, to build and start the images

#### Changed

- Debian 9 to 12, on the `slim` base image
- Java 8 to 17
- PostgreSQL 9.6 to 15
- Campaign package copied from `sources/`, and installed with `apt-get` to include its dependencies
- Database created in UTF8, was SQL_ASCII

#### Removed

- `phantomjs`, `elinks`, `telnet`, `plocate`, `vim`, `systemd-container` and `apt-utils`
- Snowflake and BigQuery drivers, and client console: commented out, to keep the image small
- Vertica db client
- Adobe layer: maintainer, contribution guidelines, templates and Jekyll config

## Contributing

Commit messages must follow [Conventional Commits](https://www.conventionalcommits.org). Enable the hook that checks them:

```sh
npm install
```

## License

This is a community fork of [adobe/acc_docker](https://github.com/adobe/acc_docker). It is not affiliated with Adobe.

[Apache 2.0](LICENSE), as the original project.

Adobe Campaign binaries, source code and packages are proprietary.
