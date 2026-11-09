FROM php:7.4-fpm-alpine

WORKDIR /var/www

# Dépendances système et extensions PHP utilisées par Laravel.
RUN apk add --no-cache \
    build-base \
    libzip-dev \
    libpng-dev \
    libjpeg-turbo-dev \
    libxml2-dev \
    postgresql-dev \
    freetype-dev \
    oniguruma-dev \
    nginx \
    bash \
    git \
    unzip \
    zip \
    wget \
    supervisor

RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install pdo_mysql pdo_pgsql zip exif pcntl gd mbstring

# Utiliser le vrai binaire Composer, pas la page HTML getcomposer.org.
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Préparer les répertoires nécessaires à Laravel et Nginx.
RUN addgroup -g 1000 www \
    && adduser -u 1000 -G www -h /var/www -D www \
    && mkdir -p /run/nginx /var/www/storage /var/www/bootstrap/cache

COPY . /var/www

# Générer vendor/autoload.php pendant le build.
RUN COMPOSER_ALLOW_SUPERUSER=1 composer install \
    --no-dev --no-interaction --prefer-dist --optimize-autoloader

# Droits d'écriture pour les caches et fichiers générés par Laravel.
# Laravel and HTMLPurifier need writable runtime directories.
RUN mkdir -p /var/www/storage/framework/views \
    /var/www/storage/framework/cache/data \
    /var/www/storage/framework/sessions \
    /var/www/storage/app/purify/HTML \
    /var/www/bootstrap/cache \
    && chown -R www:www /var/www/storage /var/www/bootstrap/cache \
    # PHP-FPM must run as the same user that owns Laravel's writable directories.
    && sed -i 's/^user = .*/user = www/' /usr/local/etc/php-fpm.d/www.conf \
    && sed -i 's/^group = .*/group = www/' /usr/local/etc/php-fpm.d/www.conf

# Nginx sert le dossier public et transmet PHP-FPM sur le port local 9000.
COPY nginx/conf.d/app.conf /etc/nginx/http.d/default.conf
RUN sed -i 's/fastcgi_pass app:9000;/fastcgi_pass 127.0.0.1:9000;/' /etc/nginx/http.d/default.conf

EXPOSE 10000

# Ne jamais lancer migrate:fresh au démarrage : cette commande efface les tables.
CMD ["sh", "-c", "sed -i \"s/listen 80;/listen ${PORT:-10000};/\" /etc/nginx/http.d/default.conf && php-fpm -D && nginx -g 'daemon off;'"]
