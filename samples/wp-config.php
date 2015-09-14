<?php

$wordpress_url = 'http://URL.com';
$table_prefix = 'wp_';
$content_folder = 'wp-content';

define( 'WP_HOME',                  $wordpress_url );
define( 'WP_SITEURL',               $wordpress_url );
define( 'WP_CONTENT_DIR',           dirname(__FILE__) .'/'. $content_folder );
define( 'WP_CONTENT_URL',           $wordpress_url .'/'. $content_folder );
define( 'DB_NAME',                  'dbname' );
define( 'DB_USER',                  'dbuser' );
define( 'DB_PASSWORD',              'dbpassword' );
define( 'DB_HOST',                  'dburl.amazonaws.com' );

define( 'DB_CHARSET',               'utf8' );
define( 'DB_COLLATE',               '' );
define( 'DISALLOW_FILE_EDIT',       true );
define( 'AUTOMATIC_UPDATER_DISABLED', true );

define( 'AWS_ACCESS_KEY_ID',        'keyid' );
define( 'AWS_SECRET_ACCESS_KEY',    'keysecret' );

include 'wp-salt.php';

define( 'WP_ALLOW_MULTISITE',       true );
define( 'MULTISITE',                true );
define( 'SUBDOMAIN_INSTALL',        true );
define( 'SUNRISE',                  'on' );
define( 'DOMAIN_CURRENT_SITE',      'URL.com' );
define( 'PATH_CURRENT_SITE',        '/' );
define( 'SITE_ID_CURRENT_SITE',     1 );
define( 'BLOG_ID_CURRENT_SITE',     1 );
define( 'UPLOADBLOGSDIR',           $content_folder );
define( 'UPLOADS',                  UPLOADBLOGSDIR . '/uploads' );

// Dev Environment Settings
define( 'WP_CACHE',                 false );
define( 'DEV_ENVIRONMENT',          true );
define( 'WP_DEBUG',                 true );

if (!defined('ABSPATH')) { define('ABSPATH', dirname(__FILE__) . '/'); }

require_once(ABSPATH . 'wp-settings.php');
   	


