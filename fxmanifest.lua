fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author '0xKhLd'
description 'Vehicle rentals for QBCore'
version '1.0.0'

shared_script 'config.lua'
client_script 'client.lua'
server_script 'server.lua'

dependencies {
    'qb-core',
    'qb-target',
    'qb-menu',
}
