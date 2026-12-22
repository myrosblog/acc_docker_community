# ADOBE CAMPAIGN CLASSIC DOCKER PROJECT
# --------------------------
# This is the dockerfile for Adobe Campaign Classic (standalone version)
# 
# REQUIRED FILES TO BUILD THIS IMAGE
# ----------------------------------
# (1) nlserver6-v7-[BUILD]-x86_64_rh9.rpm
#
#     Download Adobe Campaign Classic from Support Portal 
#     https://experience.adobe.com/#/downloads
#
# HOW TO BUILD THIS IMAGE
# -----------------------
# See README.md, which also explains the differences with Debian
#
# Pull base image
# ---------------
FROM almalinux:9

# Maintainer
# ----------
LABEL maintainer="https://github.com/myrosblog/acc_docker_community"

# Environment variables required for PostgreSQL 
# ---------------------------------------------
ENV PG_DB_NAME_VAR=neolane_db
ENV PG_USER_VAR=neolane_user
ENV PG_PASSWORD_VAR=neolane_pwd
ENV PGDATA=/var/lib/pgsql/data

# Environment variables required for Campaign 
# -------------------------------------------
ENV INSTANCE=acc1
ENV CAMPAIGN_ADMIN_PASSWORD_VAR=neo
ENV CAMPAIGN_INTERNAL_PASSWORD_VAR=neo

# AlmaLinux prerequisites
# -----------------------
# - epel-release: provides xalan-c, and must be installed before the Campaign package
# - libpq: loaded by Campaign to connect to PostgreSQL, but not declared in its dependencies
# - glibc-langpack-en: en_US.ISO-8859-15, used by Campaign
# - procps-ng: pgrep, used by /etc/init.d/nlserver6
RUN echo -e "install_weak_deps=False\ntsflags=nodocs" >> /etc/dnf/dnf.conf &&\
	dnf -y upgrade &&\
	dnf -y install epel-release &&\
	dnf -y module enable postgresql:16 &&\
	dnf -y install postgresql-server postgresql-contrib libpq httpd mod_ssl glibc-langpack-en procps-ng bc openssl &&\
	dnf clean all &&\
	rm -rf /var/cache/dnf

# Campaign installer and configuration scripts
# --------------------------------------------
COPY acc_install.sh monitor.sh acc_start.sh setup_instance.js /
COPY --from=scripts apache.sh /
# Same commands as Debian, for acc_install.sh and acc_start.sh
COPY --from=scripts postgresql.sh /etc/init.d/postgresql
COPY --from=scripts apache2ctl.sh /usr/sbin/apache2ctl
RUN chmod a+x /*.sh /*.js /etc/init.d/postgresql /usr/sbin/apache2ctl

# PostgreSQL configuration
# ------------------------
# /run/postgresql is created by systemd on a real server
RUN install -d -o postgres -g postgres /run/postgresql &&\
	su postgres -c "initdb -D $PGDATA -E UTF8 --locale=C.UTF-8 --auth-local=trust --auth-host=scram-sha-256" &&\
	echo "listen_addresses = '*'" >> $PGDATA/postgresql.conf &&\
	echo "host neolane_db neolane_user all scram-sha-256" >> $PGDATA/pg_hba.conf

RUN /etc/init.d/postgresql start &&\
	su postgres -c "createuser -d -r -s root" &&\
	createuser $PG_USER_VAR &&\
	createdb $PG_DB_NAME_VAR -O $PG_USER_VAR -E UTF8 -T template0 &&\
	psql $PG_DB_NAME_VAR -c "alter user $PG_USER_VAR with encrypted password '$PG_PASSWORD_VAR';" &&\
	psql $PG_DB_NAME_VAR -c "create extension pgcrypto;" &&\
	/etc/init.d/postgresql stop

# Campaign installation & configuration
# -------------------------------------
# One layer, as acc_install.sh changes the rights of all the Campaign files.
# With several packages in sources/, the latest build is installed.
RUN --mount=type=bind,from=packages,target=/sources \
	dnf -y install "$(ls -v /sources/nlserver6-v7-*_rh9.rpm | tail -n 1)" &&\
	dnf clean all &&\
	rm -rf /var/cache/dnf &&\
	/acc_install.sh

RUN /etc/init.d/postgresql start &&\
	su neolane -c "/usr/local/neolane/nl6/bin/nlenv nlserver javascript -instance:$INSTANCE -file /setup_instance.js" &&\
	/etc/init.d/postgresql stop

# Apache configuration (port 80 and 443)
# --------------------------------------
RUN /apache.sh 

# DB Analyser plugin (optional)
# -----------------------------
COPY --chown=neolane:neolane --chmod=775 /sources/dbanalyser/ /usr/local/neolane/nl6/web/dbanalyser
COPY --chown=neolane:neolane --chmod=775 /sources/dbajssp /usr/local/neolane/nl6/datakit/xtk/eng/jssp/

# Docker internal network ports
# -----------------------------
EXPOSE 80
EXPOSE 443
EXPOSE 8080

# Default script to start Campaign + Apache + PostgreSQL
# ------------------------------------------------------
ENTRYPOINT ["/acc_start.sh"]
