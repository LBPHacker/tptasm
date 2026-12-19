local known_archs = {
	[   "A728D28" ] = require("tptasm.archs.a728d28"  ),
	[ "B29K1QS60" ] = require("tptasm.archs.b29k1qs60"),
	[  "I8M7D28S" ] = require("tptasm.archs.i8m7d28s" ),
	[      "MAPS" ] = require("tptasm.archs.maps"     ),
	[   "MICRO21" ] = require("tptasm.archs.micro21"  ),
	[      "PTP7" ] = require("tptasm.archs.ptp7"     ),
	[        "R2" ] = require("tptasm.archs.r2"       ),
	[        "R3" ] = require("tptasm.archs.r3"       ),
	[        "R4" ] = require("tptasm.archs.r4"       ),
	[ "Armatoste" ] = require("tptasm.archs.armatoste"),
	[      "BSAC" ] = require("tptasm.archs.bsac"     ),
	[ "IOP97108B" ] = require("tptasm.archs.iop97108b"),
}
local function get_description(architecture_name)
	return known_archs[architecture_name]
end

local known_models_to_archs = {
	[  "A728D280" ] = "A728D28",   -- * "A7-28D28 Microcomputer" by Sam_Hayzen, id:2460726
	[  "A728D28A" ] = "A728D28",   -- * "A7-28D28 Microcomputer" by Sam_Hayzen, id:2460726
	[ "B29K1QS60" ] = "B29K1QS60", -- * "B29K1QS60" by unnick, id:2435570
	[  "I8M7D28S" ] = "I8M7D28S",  -- * "Guardian I8M7D28S" by Sam_Hayzen, id:2473628
	[      "MAPS" ] = "MAPS",      -- * "Computer (mapS)" by drakide, id:975033
	[   "MICRO21" ] = "MICRO21",   -- * "Micro Computer v2.1" by RockerM4NHUN, id:1599945
	[     "PTP7A" ] = "PTP7",      -- * "PTP7" by unnick, id:2458644
	[   "R216K2A" ] = "R2",        -- * "R216K2A" by LBPHacker, id:2303519
	[   "R216K4A" ] = "R2",        -- * "R216K4A" by LBPHacker, id:2305835
	[   "R216K8B" ] = "R2",        -- * "R216K8B" by LBPHacker, id:2342633
	[ "Armatoste" ] = "Armatoste", -- * yet unreleased architecture by DanielUbTb
	[   "BSAC304" ] = "BSAC",      -- * "CL304: Jump" by Isidor10, id:3361819
	[ "IOP97108B" ] = "IOP97108B", -- * "8-Bit Computer" by iop9710, id:3459802
}
for core_count = 1, 99 do
	for memory_rows = 1, 64 do
		known_models_to_archs[("R3A%02i%02i"):format(memory_rows, core_count)] = "R3" -- * "R3A1016" et al by LBPHacker, id:3236906
	end
end
for core_count = 1, 99 do
	for memory_rows = 1, 64 do
		local key = ("R4A%02i%02i"):format(core_count, memory_rows)
		known_models_to_archs[key] = "R4" -- * "R4A0316M" et al by LBPHacker, id:3399886
		known_models_to_archs[key .. "M"] = "R4"
	end
end

local function get_name(model_name)
	return known_models_to_archs[model_name]
end

return {
	get_description = get_description,
	get_name = get_name,
}
