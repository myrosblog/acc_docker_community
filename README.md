# Docker images for Adobe Campaign, community edition

Develop and test on a local Adobe Campaign instance with Docker images per infrastructure:

| Image      | Package                                | Java | PostgreSQL | Size   |
| ---------- | -------------------------------------- | ---- | ---------- | ------ |
| `debian13` | `nlserver6-v7-[BUILD]-amd64_deb13.deb` | 21   | 17         | 681 MB |
| `debian12` | `nlserver6-v7-[BUILD]-amd64_deb12.deb` | 17   | 15         | 646 MB |
| `debian9`  | Deprecated                             | 8    | 9          | -      |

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

- Debian 9 to 12
- Java 8 to 17
- PostgreSQL 9.6 to 15
- Campaign package copied from `sources/`, and installed with `apt-get` to include its dependencies
- Database created in UTF8, was SQL_ASCII
- `mlocate` to `plocate`

#### Removed

- `phantomjs`
- Snowflake and BigQuery drivers, and client console: commented out, to keep the image small
- Vertica db client
- Adobe layer: maintainer, contribution guidelines, templates and Jekyll config

## Contributing

Commit messages must follow [Conventional Commits](https://www.conventionalcommits.org). Enable the hook that checks them:

```sh
npm install
```

## License

[Apache 2.0](LICENSE), as the original project.

This is a community fork of [adobe/acc_docker](https://github.com/adobe/acc_docker). It is not affiliated with Adobe.

Campaign packages are proprietary. Never commit them, and never push an image that contains one.
