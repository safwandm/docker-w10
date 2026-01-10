# syntax=docker/dockerfile:1

FROM composer:lts AS deps
WORKDIR /app

RUN --mount=type=bind,source=composer.json,target=composer.json \
    --mount=type=bind,source=composer.lock,target=composer.lock \
    --mount=type=cache,target=/tmp/cache \
    composer install --no-dev --no-interaction


FROM php:8.2-apache AS final

# Enable database support
RUN docker-php-ext-install pdo pdo_mysql

# Use production PHP config
RUN mv "$PHP_INI_DIR/php.ini-production" "$PHP_INI_DIR/php.ini"

# Copy dependencies + app
COPY --from=deps /app/vendor /var/www/html/vendor
COPY ./src /var/www/html

# Security: non-root
USER www-data
