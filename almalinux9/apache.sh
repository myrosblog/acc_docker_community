#!/bin/bash
# Description: 
#    - Configure Apache / Campaign integration, as ACC-Standalone/apache.sh on Debian

set -e

NEOLANE_CONF=/usr/local/neolane/nl6/tomcat-7/conf/apache_neolane.conf

#Auto-Signed certificate (to use HTTPS), at the path set in ssl.conf
openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
  -subj "/C=EU/ST=FR/L=Paris/O=Campaign/OU=Classic/CN=$INSTANCE" \
  -keyout /etc/pki/tls/private/localhost.key \
  -out /etc/pki/tls/certs/localhost.crt
chmod 600 /etc/pki/tls/private/localhost.key

#Apache modules not used by Campaign
sed -i -E 's/^( *LoadModule (auth_basic|authn_file|authz_user|autoindex|cgi|cgid|dir|env|negotiation|userdir)_module)/#\1/' /etc/httpd/conf.modules.d/*.conf
rm -f /etc/httpd/conf.d/{autoindex,userdir,welcome}.conf

#Campaign module
sed -i '/Order allow\,deny/d;s/Allow from all/Require all granted/g' $NEOLANE_CONF
sed -i '/Order deny,allow/d;s/Deny from all/Require all denied/g' $NEOLANE_CONF
echo "LoadModule requesthandler24_module /usr/local/neolane/nl6/lib/libnlsrvmod.so
Include $NEOLANE_CONF
<Directory /var/www/html>
  AllowOverride All
</Directory>" > /etc/httpd/conf.d/nlsrv.conf

usermod neolane -a -G apache
usermod apache -a -G neolane
