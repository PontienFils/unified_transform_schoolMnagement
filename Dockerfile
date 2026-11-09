FROM php:7.4-fpm

# Copier les fichiers de dépendances
COPY composer.lock composer.json /var/www/

# Définir le dossier de travail
WORKDIR /var/www

# Installer les outils nécessaires (Ajout de libpq-dev pour PostgreSQL)
RUN apt-get update && apt-get install -y \
    build-essential \
    libzip-dev \
    libpng-dev \
    libjpeg62-turbo-dev \
    libxml2 \
    libpq-dev \
    wget \
    zip \
    unzip \
    git

# Nettoyer les fichiers temporaires
RUN apt-get clean && rm -rf /var/lib/apt/lists/*

# Installer les extensions (Ajout de pdo_pgsql pour Render)
RUN docker-php-ext-install pdo_mysql pdo_pgsql zip exif pcntl
RUN docker-php-ext-install gd && docker-php-ext-enable gd

# Installer Composer (le robot qui télécharge les morceaux de code)
RUN curl -sS https://getcomposer.org/installer | php -- --install-dir=/usr/local/bin --filename=composer

# Créer un utilisateur sécurisé
RUN groupadd -g 1000 www
RUN useradd -u 1000 -ms /bin/bash -g www www

# Copier tout ton code dans la machine
COPY . /var/www
COPY --chown=www:www . /var/www

# Utiliser l'utilisateur sécurisé
USER www

# Ouvrir la porte de sortie
EXPOSE 9000

# LA LIGNE MAGIQUE : Crée les élèves d'abord, puis allume l'application !
CMD php artisan migrate:fresh --seed --force && php-fpm
