fx_version 'cerulean'
game 'gta6'
lua54 'yes'

description 'polis, ambulans, mekanik, taksi, kurye, kargo, para nakli, balikcilik'
version '1.0.0'

dependencies { 'zexframework', 'tq_core' }
zex_version '0.9'

shared_script '@zexframework/import.lua'
server_scripts { 'config.lua', 'server.lua', 'isler.lua' }
client_scripts { 'client.lua' }
