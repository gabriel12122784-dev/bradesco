FROM php:8.2-apache-bookworm

# 1. Habilita o mod_rewrite (necessário para o .htaccess)
# 2. Instala dependências e extensões do PHP
RUN a2enmod rewrite \
    && apt-get update && apt-get install -y \
        libpq-dev \
        unzip \
        git \
    && docker-php-ext-install pdo pdo_pgsql pgsql \
    && rm -rf /var/lib/apt/lists/*

# Instalar composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Definir o diretório de trabalho padrão do Apache
WORKDIR /var/www/html

# Sobrescreve a configuração padrão, apontando para 'public/'
COPY 000-default.conf /etc/apache2/sites-available/000-default.conf

# Copiar arquivos do composer e instalar dependências (aproveita o cache)
COPY composer.json composer.lock ./
RUN composer install --no-dev --optimize-autoloader --no-scripts

# Copiar o restante da aplicação
COPY . .

# Executar scripts do composer e otimizar
RUN composer dump-autoload --optimize && composer run-script post-install-cmd --no-dev || true

# Definir permissões
RUN chown -R www-data:www-data /var/www/html

EXPOSE 80
CMD ["apache2-foreground"]
