FROM php:8.3-apache
RUN docker-php-ext-install pdo_mysql
ADD --chmod=644 https://truststore.pki.rds.amazonaws.com/global/global-bundle.pem /etc/rds-ca.pem
COPY . /var/www/html/
RUN rm -rf /var/www/html/database /var/www/html/cloth-bank /var/www/html/manifests /var/www/html/Dockerfile /var/www/html/compose.yml /var/www/html/package.json /var/www/html/Jenkinsfile /var/www/html/terraform /var/www/html/README.md
