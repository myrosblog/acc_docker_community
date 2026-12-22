#!/bin/bash
# Description: 
#    - Control Apache without systemd, as apache2ctl on Debian
#
# Start Apache before Campaign: httpd crashes when it loads
# the Campaign module while nlserver is running.

export LD_LIBRARY_PATH=/usr/local/neolane/nl6/lib:$LD_LIBRARY_PATH
export USERPATH=/usr/local/neolane

exec /usr/sbin/httpd -k "$@"
