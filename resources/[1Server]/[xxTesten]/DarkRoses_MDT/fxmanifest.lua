fx_version 'cerulean'
game 'gta5'

author 'DarkRosesRP'
description 'All in One Tablet System'
version '1.0.0'

client_scripts {
    'client/main.lua',
    'client/tablet.lua',
    'client/vehicle_tracking.lua',
    'client/apps/*.lua'
}

server_scripts {
    'server/main.lua',
    'server/apps/*.lua'
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/apps/login/login.html',
    'html/apps/login/login.css',
    'html/apps/login/login.js',
    'html/apps/register/register.html',
    'html/apps/register/register.css',
    'html/apps/register/register.js',
    'html/apps/admin/admin.html',
    'html/apps/admin/admin.css',
    'html/apps/admin/admin.js',
    'html/apps/settings/settings.html',
    'html/apps/settings/settings.css',
    'html/apps/settings/settings.js',
    'html/apps/profile/profile.html',
    'html/apps/profile/profile.css',
    'html/apps/profile/profile.js',
    'html/apps/email/email.html',
    'html/apps/email/email.css',
    'html/apps/email/email.js',
    'html/apps/police/police.html',
    'html/apps/police/police.css',
    'html/apps/police/police.js',
    'html/apps/dispatch/dispatch.html',
    'html/apps/dispatch/dispatch.css',
    'html/apps/dispatch/dispatch.js',
    'html/apps/patrol/patrol.html',
    'html/apps/patrol/patrol.css',
    'html/apps/patrol/patrol.js'
}

exports {
    'openTablet',
    'closeTablet'
}
