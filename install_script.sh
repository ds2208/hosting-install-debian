# inicial update
apt-get -y update
apt-get -y upgrade
apt-get -y install locales-all

#user add
useradd draseddo

# set sshd
wget -O /etc/ssh/sshd_config https://raw.githubusercontent.com/ds2208/hosting-install-debian/refs/heads/main/configs/sshd_config
systemctl restart sshd

# set timezone
timedatectl set-timezone Europe/Belgrade

# install nginx
apt-get -y update
apt-get -y install curl gnupg2 ca-certificates lsb-release debian-archive-keyring 
curl https://nginx.org/keys/nginx_signing.key | gpg --dearmor | tee /usr/share/keyrings/nginx-archive-keyring.gpg >/dev/null
echo "deb [signed-by=/usr/share/keyrings/nginx-archive-keyring.gpg] https://nginx.org/packages/debian `lsb_release -cs` nginx" | tee /etc/apt/sources.list.d/nginx.list
echo -e "Package: *\nPin: origin nginx.org\nPin: release o=nginx\nPin-Priority: 900\n" | tee /etc/apt/preferences.d/99nginx
apt-get -y update
apt-get -y install nginx
systemctl enable nginx
mkdir /etc/nginx/sites-available
mkdir /etc/nginx/sites-enabled
mkdir /etc/nginx/ssl
wget -O /etc/nginx/nginx.conf https://raw.githubusercontent.com/ds2208/hosting-install-debian/refs/heads/main/nginx/nginx.conf
wget -O /etc/nginx/conf.d/fastcgi_cache.conf https://raw.githubusercontent.com/ds2208/hosting-install-debian/refs/heads/main/nginx/fastcgi_cache.conf
systemctl restart nginx

# install php
apt-get -y install lsb-release ca-certificates apt-transport-https software-properties-common gnupg2
echo "deb https://packages.sury.org/php/ $(lsb_release -sc) main" | tee /etc/apt/sources.list.d/sury-php.list
curl -fsSL  https://packages.sury.org/php/apt.gpg| gpg --dearmor -o /etc/apt/trusted.gpg.d/sury-keyring.gpg
apt-get -y update
apt-get install -y php8.4-{amqp,bcmath,bz2,cli,common,amqp,bcmath,bz2,cli,common,curl,dev,fpm,gd,http,igbinary,imagick,imap,intl,ldap,mbstring,memcache,memcached,mongodb,mysql,oauth,odbc,opcache,phpdbg,readline,redis,soap,solr,sqlite3,ssh2,uploadprogress,uuid,xdebug,xml,xmlrpc,xsl,yaml,zi,pro,raphf}
wget -O /etc/php/8.4/fpm/pool.d/www.conf https://raw.githubusercontent.com/ds2208/hosting-install-debian/refs/heads/main/php/php8.4-fpm.conf
mkdir /var/log/php8.4-fpm
systemctl enable php8.4-fpm
systemctl restart php8.4-fpm

# install mysql
apt-get -y install curl apt-transport-https wget -y
apt-get -y update
apt-get -y install mariadb-server mariadb-backup
wget -O /etc/mysql/my.cnf https://raw.githubusercontent.com/ds2208/hosting-install-debian/refs/heads/main/mysql/my.cnf
wget -O /etc/mysql/mariadb.conf.d/99-performance-tunning.cnf https://raw.githubusercontent.com/ds2208/hosting-install-debian/refs/heads/main/mysql/99-perfomance-tunning.cnf
systemctl enable mariadb
systemctl restart mariadb
mysql -e "CREATE USER 'phpmyadmin'@'%' IDENTIFIED BY '********';"
mysql -e "GRANT ALL PRIVILEGES ON *.* TO 'phpmyadmin'@'%' WITH GRANT OPTION;"
mysql -e "CREATE USER backup@localhost IDENTIFIED BY '*********';"
mysql -e "GRANT SELECT, RELOAD, SHOW DATABASES, LOCK TABLES, REPLICATION CLIENT, SHOW VIEW, TRIGGER ON *.* TO 'backup'@'localhost';"
mysql -e "FLUSH PRIVILEGES;"

#iinstall docker

# Add Docker's official GPG key:
apt update
apt install ca-certificates curl
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
# Add the repository to Apt sources:
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
apt update
apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin


# install nftables
apt-get -y install nftables
wget -O /etc/nftables.conf https://raw.githubusercontent.com/ds2208/hosting-install-debian/refs/heads/main/nftables/nftables.conf
systemctl enable nftables
systemctl restart nftables

# install certbot for ssl
apt-get -y update
apt-get -y install snapd
snap install core
snap install --classic certbot
ln -s /snap/bin/certbot /usr/bin/certbot

# install mongo database
curl -fsSL https://www.mongodb.org/static/pgp/server-8.0.asc | \
   gpg -o /usr/share/keyrings/mongodb-server-8.0.gpg \
   --dearmor
echo "deb [ signed-by=/usr/share/keyrings/mongodb-server-8.0.gpg ] http://repo.mongodb.org/apt/debian bookworm/mongodb-org/8.0 main" | tee /etc/apt/sources.list.d/mongodb-org-8.0.list
apt-get update
apt-get install -y mongodb-org
systemctl enable mongod
systemctl restart mongod

# create user and database on mongo
db.createUser({user: "USERNAME_HERE", pwd: "PASSWORD_HERE", roles: [{ role: "dbAdmin", db: "DB_NAME_HERE" }]})
db.createUser({user: "admin", pwd: "jaka_lozinka", roles: [ { role: "root", db: "admin" }]})
