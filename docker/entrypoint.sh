#!/bin/sh
set -e

mkdir -p /var/www/html/storage
chown -R www-data:www-data /var/www/html/storage || true

if [ -f /var/www/html/vendor/bin/phinx ]; then
  php /var/www/html/vendor/bin/phinx migrate -e development
fi

exec "$@"
