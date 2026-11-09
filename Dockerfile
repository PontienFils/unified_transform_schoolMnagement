FROM php:7.4-fpm-alpine

# Définir le dossier de travail
WORKDIR /var/www

# Installer les outils et extensions nécessaires pour PostgreSQL et MySQL sous Alpine Linux
RUN apk update && apk add --no-interactive --no-cache \
    build-base \
    libzip-dev \
    pngquant \
    libpng-dev \
    libjpeg-turbo-dev \
    libxml2-dev \
    postgresql-dev \
    wget \
    zip \
    unzip \
    git \
    bash \
    freetype-dev

# Installer et configurer les extensions PHP
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install pdo_mysql pdo_pgsql zip exif pcntl gd

# Installer Composer (le robot qui télécharge le code)
RUN curl -sS https://getcomposer.org | php -- --install-dir=/usr/local/bin --filename=composer

# Créer un utilisateur sécurisé
RUN addgroup -g 1000 www && adduser -u 1000 -G www -h /var/www -D www

# Copier tout le code du projet dans la machine
COPY . /var/www
COPY --chown=www:www . /var/www

# Basculer sur l'utilisateur sécurisé
USER www

# Ouvrir le port
EXPOSE 9000

# LA LIGNE MAGIQUE : Crée d'abord les élèves, puis allume l'application !
CMD php artisan migrate:fresh --seed --force && php-fpm
