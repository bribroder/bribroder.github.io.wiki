class nginx($env = "production", $nginxVersion = "present", $apacheVersion = "present", $phpVersion = "present") {
    Exec { path => "/bin:/usr/bin:/usr/sbin:/sbin:/sbin" }

    package { "nginx":
        ensure          => $nginxVersion,
        subscribe       => Class["core"],
    }-> file { "/etc/nginx":
        ensure          => directory,
        owner           => nginx,
        group           => nginx,
        recurse         => true
    }-> file { "/etc/nginx/nginx.conf":
        content         => template("nginx/nginx.conf.erb")
    }

    file { ["/etc/nginx/sites-available", "/etc/nginx/sites-enabled", "/etc/nginx/conf.d"]:
        ensure          => directory,
        recurse         => true,
        purge           => true,
        require         => Package["nginx"],
        notify         => Service["nginx"]
    }-> service { "nginx":
        ensure          => running,
        enable          => true,
        hasstatus       => true,
        hasrestart      => true,
        require         => [Package["nginx"],
                            File["/etc/nginx/fastcgi_params"],
                            File["/etc/nginx/conf.d/cache-0.conf"],
                            File["/etc/nginx/conf.d/cache-60.conf"],
                            File["/etc/nginx/conf.d/cache-300.conf"],
                            File["/etc/nginx/conf.d/cache-3600.conf"],
                            File["/etc/nginx/conf.d/cache-86400.conf"],
                            File["/etc/nginx/conf.d/cache-31536000.conf"],
                            File["/var/log/nginx"],
                            File["/etc/logrotate.d/nginx"]],
        subscribe       => [Package["nginx"],
                            File["/etc/logrotate.d/nginx"],
                            File["/etc/nginx/fastcgi_params"],
                            File["/etc/nginx/conf.d/cache-0.conf"],
                            File["/etc/nginx/conf.d/cache-60.conf"],
                            File["/etc/nginx/conf.d/cache-300.conf"],
                            File["/etc/nginx/conf.d/cache-3600.conf"],
                            File["/etc/nginx/conf.d/cache-86400.conf"],
                            File["/etc/nginx/conf.d/cache-31536000.conf"],
                            File["/var/log/nginx"],
                            File["/etc/logrotate.d/nginx"]]
    }

    file { "/etc/nginx/fastcgi_params":
        source          => "puppet:///modules/nginx/fastcgi_params",
        require         => Package["nginx"]
    }

    file { "/etc/nginx/conf.d/cache-0.conf":
        source          => "puppet:///modules/nginx/cache-0.conf",
        require         => File["/etc/nginx/conf.d"]
    }

    file { "/etc/nginx/conf.d/cache-60.conf":
        source          => "puppet:///modules/nginx/cache-60.conf",
        require         => File["/etc/nginx/conf.d"]
    }

    file { "/etc/nginx/conf.d/cache-300.conf":
        source          => "puppet:///modules/nginx/cache-300.conf",
        require         => File["/etc/nginx/conf.d"]
    }

    file { "/etc/nginx/conf.d/cache-3600.conf":
        source          => "puppet:///modules/nginx/cache-3600.conf",
        require         => File["/etc/nginx/conf.d"]
    }

    file { "/etc/nginx/conf.d/cache-86400.conf":
        source          => "puppet:///modules/nginx/cache-86400.conf",
        require         => File["/etc/nginx/conf.d"]
    }

    file { "/etc/nginx/conf.d/cache-31536000.conf":
        source          => "puppet:///modules/nginx/cache-31536000.conf",
        require         => File["/etc/nginx/conf.d"]
    }

    file { "/var/log/nginx":
        ensure          => directory,
        owner           => nginx,
        group           => adm,
        mode            => 0644,
        recurse         => true,
        require         => Package["nginx"]
    }

    file { "/etc/logrotate.d/nginx":
        source          => "puppet:///modules/nginx/nginx.log",
        ensure          => file,
        owner           => root,
        group           => root,
        mode            => 0644,
        require         => Package["nginx"]
    }

`    service { "httpd":
        ensure          => stopped,
        enable          => false,
        before          => Service["nginx"]
    }-> package { ["php55", "php55-fpm"]:
        ensure          => $phpVersion
    }-> file { ["/etc/php-5.5.d", "/etc/php-fpm-5.5.d"]:
        ensure          => directory,
        recurse         => true
    }-> file { "/etc/php-fpm-5.5.d/www.conf":
        source          => "puppet:///modules/nginx/www.conf"
    }

    file { "/etc/php-5.5.ini":
        content         => template("nginx/php.ini.erb"),
        require         => Package["php55"]
    }

    file { "/etc/php-fpm-5.5.conf":
        source          => "puppet:///modules/nginx/php-fpm.conf",
        require         => Package["php55-fpm"]
    }

    file { "/etc/php-5.5.d/opcache.ini":
        content         => template("nginx/opcache.ini.erb"),
        require         => [Package["php55-fpm"], Package["php55-opcache"], File["/etc/php-5.5.d"]]
    }

    package { ["php55-common", "php55-mcrypt", "php55-mysqlnd", "php55-gd", "php55-pecl-redis", "php55-opcache"]:
        require         => Package["php55-fpm"]
    }-> service { "php-fpm-5.5":
        ensure          => running,
        enable          => true,
        hasstatus       => true,
        hasrestart      => true,
        require         => [File["/etc/php-5.5.ini"],
                            File["/etc/php-5.5.d"],
                            File["/etc/php-fpm-5.5.d"],
                            File["/etc/php-fpm-5.5.conf"],
                            File["/etc/php-fpm-5.5.d/www.conf"]],
        subscribe       => [File["/etc/php-5.5.ini"],
                            File["/etc/php-5.5.d"],
                            File["/etc/php-fpm-5.5.d"],
                            File["/etc/php-fpm-5.5.conf"],
                            File["/etc/php-fpm-5.5.d/www.conf"]]
    }

    file { "/etc/logrotate.d/php-fpm-5.5":
        require         => Package["php55-fpm"],
        source          => "puppet:///modules/nginx/php-fpm.log",
        owner           => root,
        group           => root,
        mode            => 0644
    }

    package { ["mysql55"]: require => Class["core::repositories"] }

    class { "ruby": require => Class["core::repositories"] }-> package { "sass": provider => gem }

    class { "nodejs":
        require     => Class["core::repositories"]
    }-> package { ["grunt", "grunt-cli", "grunt-contrib-sass", "grunt-contrib-watch", "grunt-contrib-uglify"]:
        provider    => npm,
        require     => Class["ruby"]
    }

    exec { "wp-cli":
        command     => "/usr/bin/curl https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar -o /usr/local/bin/wp",
        creates     => "/usr/local/bin/wp"
    }-> file { "/usr/local/bin/wp":
        mode        => 0555
    }
}
