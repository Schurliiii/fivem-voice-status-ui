fx_version 'cerulean'
games { 'gta5' }

author 'discord.gg/WxdVfZvHnR'
description 'FiveM Voice Status UI mit Tastatur-Mute-Funktion, visueller Stummschaltungsanzeige und Mikrofonstatus-Erkennung mit entsprechender Warnanzeige.'
version '1.1.0'
lua54 'yes'


client_scripts {
    'script/client.lua',
}

shared_scripts {
    'config.lua',
    'script/exports.lua',
}

ui_page 'html/index.html'

files {
    'html/style.css',
    'html/config.css',
    'html/script.js',
    'html/index.html',
    'html/img/*',
}

escrow_ignore {
    'config.lua',
    'script/exports.lua',
}
dependency '/assetpacks'