fx_version 'cerulean'
game 'gta6'
lua54 'yes'

description 'menu, mekan sistemi, arac cikarma, /me /do /ooc'
version '1.0.0'

dependencies { 'zex_sql', 'zexframework' }
zex_version '0.9'

shared_scripts { '@zexframework/import.lua', 'config.lua' }
server_scripts { '@zex_sql/lib/MySQL.lua', 'server.lua' }
client_scripts { 'client.lua', 'menu.lua', 'hareket.lua' }

ui_page 'page/index.html'
file 'page/index.html'
