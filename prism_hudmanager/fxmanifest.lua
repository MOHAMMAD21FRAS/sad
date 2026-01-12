


fx_version 'cerulean'
author 'AER'
game 'gta5'
lua54 'yes'
shared_script {
  'Locales/*.lua',
  'Shared/shared.lua',
  'Modules/bridge/bridge.lua'
}
ui_page 'web/dist/index.html'
client_scripts {
  'Modules/client/**/*.lua',
  'stream/hud_reticle.gfx',
  'stream/minimap.gfx'
}
server_scripts {
  'Modules/server/*.lua'
}
files {
  'web/dist/index.html',
  'web/dist/assets/*',
  'web/dist/**',
  'web/dist/**/*'
}
escrow_ignore {
  'Locales/*.lua',
  'Shared/shared.lua',
  'Modules/bridge/bridge.lua' -- Only ignore one file
}
dependency '/assetpacks'
