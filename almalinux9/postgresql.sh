#!/bin/bash
# Description: 
#    - Start and stop PostgreSQL without systemd, as /etc/init.d/postgresql on Debian

PGDATA=${PGDATA:-/var/lib/pgsql/data}

case "$1" in
  start)
    su postgres -c "pg_ctl -w -D $PGDATA -l /var/lib/pgsql/startup.log start"
    ;;
  stop)
    su postgres -c "pg_ctl -w -D $PGDATA -m fast stop"
    ;;
  restart)
    su postgres -c "pg_ctl -w -D $PGDATA -l /var/lib/pgsql/startup.log -m fast restart"
    ;;
  status)
    su postgres -c "pg_ctl -D $PGDATA status"
    ;;
  *)
    echo "Usage: $0 {start|stop|restart|status}"
    exit 1
    ;;
esac
