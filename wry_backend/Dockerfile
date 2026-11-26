# Nginx + PHP-FPM 8.4 + Composer + pdo_mysql.
# Laravel 13 referencia Pdo\Mysql en su configuración de MySQL, disponible desde PHP 8.4.
FROM serversideup/php:8.4-fpm-nginx

ENV PHP_OPCACHE_ENABLE=1

WORKDIR /var/www/html

# 1) Dependencias PHP primero, para aprovechar la caché de capas de Docker.
COPY --chown=www-data:www-data composer.json composer.lock ./
RUN composer install \
    --no-dev \
    --no-interaction \
    --no-autoloader \
    --no-scripts

# 2) Código de la aplicación y autoload optimizado (ejecuta package:discover).
COPY --chown=www-data:www-data . .
RUN composer dump-autoload --no-dev --optimize

# La imagen sirve /var/www/html/public y escucha en el puerto 8080.
EXPOSE 8080
