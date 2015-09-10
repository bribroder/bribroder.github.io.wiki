define nginx::site(
    $env                    = $nginx::env,
    $siteRoot               = "/var/www/${title}",
    $siteEnabled            = true,
    $framework              = wordpress,
    $mysqlDb                = $title,
    $mysqlUser              = root,
    $mysqlPassword          = mysql,
    $mysqlHost              = "localhost:/var/run/mysqld/mysqld.sock",
    $wpTablePrefix          = wp,
    $redis                  = false,
    $redisDb                = 0,
    $nginxConf              = true,
    $manageDir              = true,
    $extraConf              = false,
    $www                    = false,
    $cdn                    = false,
    $wpConstants            = false,
    $shortUrl               = false,
    $shortUrlTarget         = false,
    $awskey                 = false,
    $awssecret              = false,
    $redirects              = false,
    $xmlrpc                 = false) {

    File {
        owner               => nginx,
        group               => nginx
    }
    
    if $siteEnabled {
        file { "/etc/nginx/sites-enabled/${title}.conf":
            ensure          => "/etc/nginx/sites-available/${title}.conf",
            subscribe       => Package["nginx"],
            notify          => Service["nginx"]
        }
    } else {
        file { "/etc/nginx/sites-enabled/${title}.conf":
            ensure          => absent,
            notify          => Service["nginx"]
        }
    }

    file { "/etc/nginx/sites-available/${title}.conf":
        content             => template("nginx/site.erb"),
        notify              => Service["nginx"]
    }
    
    if $extraConf {
        file { "/etc/nginx/conf.d/${title}-extra.conf":
            ensure          => file,
            content         => template("nginx/${title}-extra.conf.erb"),
            require         => Package["nginx"],
            notify          => Service["nginx"]
        }
    } else {
        file { "/etc/nginx/conf.d/${title}-extra.conf":
            ensure          => absent,
            require         => Package["nginx"],
            notify          => Service["nginx"]
        }
    }

    if $manageDir {
        file { "${siteRoot}":
            ensure          => directory,
            mode            => 0664,
            notify	        => Service["php-fpm-5.5"]
        }-> exec { "fixperms${siteRoot}":
            command         => "chown nginx.nginx -R ${siteRoot}; find ${siteRoot} -type d -exec chmod 0775 '{}' \;; find ${siteRoot} -type f -exec chmod 0664 '{}' \;",
            path            => "/bin:/usr/bin"
        }

        file { "${siteRoot}/robots.txt":
            ensure          => file,
            content         => template("nginx/robots.txt.erb"),
            require         => [File["${siteRoot}"], Exec["fixperms${siteRoot}"]],
            mode            => 0664
        }

        if $framework == 'wordpress' {
            file { "${siteRoot}/wp-config.php":
                ensure      => file,
                content     => template("nginx/wp-config.php.erb"),
                require     => [File["${siteRoot}"], Exec["fixperms${siteRoot}"]],
                mode        => 0440,
                notify      => Service["php-fpm-5.5"]
            }

            if $redis {
                file { "${siteRoot}/content/object-cache.php":
                    ensure => "${siteRoot}/content/plugins/redis-object-cache/includes/object-cache.php",
                    mode    => 0440,
                    require => File["${siteRoot}/content"]
                }
            } else {
                file { "${siteRoot}/content/object-cache.php":
                    ensure  => absent,
                    require => File["${siteRoot}/content"]
                }
            }

            file { "${siteRoot}/content":
                ensure      => directory,
                mode        => 0775,
                require     => [File["${siteRoot}"], Exec["fixperms${siteRoot}"]]
            }

            file { "${siteRoot}/content/plugins/ewww-image-optimizer/":
                ensure      => directory,
                mode        => 0775,
                require     => [File["${siteRoot}"], Exec["fixperms${siteRoot}"], File["${siteRoot}/content"]]
            }

            file { "${siteRoot}/content/ewww":
                ensure      => directory,
                mode        => 0775,
                recurse     => true,
                require     => [File["${siteRoot}"], Exec["fixperms${siteRoot}"], File["${siteRoot}/${wpTablePrefix}-content"]]
            }

            file { "${siteRoot}/content/uploads":
                ensure      => directory,
                mode        => 0664,
                recurse     => true,
                require     => [File["${siteRoot}"], Exec["fixperms${siteRoot}"]]
            }
        }
    }
}
