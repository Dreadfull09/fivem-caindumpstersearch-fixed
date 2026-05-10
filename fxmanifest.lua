fx_version 'cerulean'
games {'gta5'}
lua54 "yes"

author 'Walter Cain'
description 'Cain QB Dumpster Search adapted from mrp-dumpster'
version '1.0.0'

client_scripts {
	'config.lua',
	'client/main.lua'
}

server_scripts {
server_script 'sv_bridge.lua'
	'config.lua',
	'server/main.lua'
}

exports {

}

server_exports {

}


escrow_ignore {
    "config.lua",
    "client/*.lua",
    "server/*.lua",
}

dependencies {
}
