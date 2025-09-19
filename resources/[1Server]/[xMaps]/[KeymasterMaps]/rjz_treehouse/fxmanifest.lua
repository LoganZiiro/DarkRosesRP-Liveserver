fx_version 'cerulean'
game 'gta5'
author 'rojizo'
description 'TreeHouse'
this_is_a_map 'yes'

-- replace_level_meta 'gta5'

files {
	-- 'gta5.meta',
	-- 'doortuning.ymt'
}

data_file 'DLC_ITYP_REQUEST' 'stream/rjz_treehouse_contents.ytyp'

escrow_ignore {
  'stream/rjz_treehouse_rug_ext.ydr',
  'stream/rjz_treehouse_mesh.yft',
  'stream/rjz_treehouse_shieldmesh.yft'
}
dependency '/assetpacks'