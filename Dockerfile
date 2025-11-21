FROM php:8.2-fpm

# 1. Install dependencies sistem & Node.js
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    zip \
    unzip \
    libzip-dev \
    default-mysql-client \
    && curl -fsSL https://deb.nodesource.com/setup_20.x | bash - \
    && apt-get install -y nodejs

# 2. Install PHP Extensions
RUN docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd zip

# 3. Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# 4. Set working directory
WORKDIR /var/www

# 5. Copy seluruh project
COPY . .

# 6. Install Dependensi PHP
RUN composer install --no-interaction --optimize-autoloader --no-dev

# 7. Install Dependensi Node & Build Vite (PENTING UNTUK CSS KAMU)
# Ini akan membaca vite.config.js kamu dan mengompilasi semua scss/css dari node_modules
RUN npm install
RUN npm run build

# 8. Set permission folder storage
RUN chown -R www-data:www-data /var/www/storage /var/www/bootstrap/cache

CMD ["php-fpm"]