fx_version 'cerulean'
game 'gta6'
lua54 'yes'

description 'admin menusu'
version '1.0.0'

dependencies { 'zexframework', 'tq_core' }
zex_version '0.9'

shared_script '@zexframework/import.lua'
server_script 'server.lua'
client_scripts { 'config.lua', 'client.lua' }
