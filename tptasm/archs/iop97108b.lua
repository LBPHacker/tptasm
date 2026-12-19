local printf = require("tptasm.printf")
local config = require("tptasm.config")
local opcode = require("tptasm.opcode")
local detect = require("tptasm.detect")
local xbit32 = require("tptasm.xbit32")

local includes = {
	["common"] = ([==[
		%ifndef _COMMON_INCLUDED_
		%define _COMMON_INCLUDED_

		%define dw `dw'
		%define org `org'

		%macro jmp thing
			jmpr thing
			nop
		%endmacro
		%macro jc thing
			jcr thing
			nop
		%endmacro
		%macro jz thing
			jzr thing
			nop
		%endmacro

		%endif ; _COMMON_INCLUDED_
	]==]):gsub("`([^\']+)'", function(cap)
		return config.reserved[cap]
	end)
}

local dw_bits = 15

local nop = opcode.make(15)

local entities = {}

local mnemonics = {}
local mnemonic_to_class_code = {
	[ "nop"  ] = { class = "N", code = 0x0 },
	[ "ldi"  ] = { class = "I", code = 0x1 },
	[ "sta"  ] = { class = "A", code = 0x2 },
	[ "lda"  ] = { class = "A", code = 0x3 },
	[ "ldb"  ] = { class = "A", code = 0x4 },
	[ "add"  ] = { class = "N", code = 0x5 },
	[ "sub"  ] = { class = "N", code = 0x6 },
	[ "inc"  ] = { class = "N", code = 0x7 },
	[ "dec"  ] = { class = "N", code = 0x8 },
	[ "jmpr" ] = { class = "I", code = 0x9 },
	[ "jcr"  ] = { class = "I", code = 0xA },
	[ "jzr"  ] = { class = "I", code = 0xB },
	[ "out"  ] = { class = "N", code = 0xC },
	[ "in"   ] = { class = "N", code = 0xD },
	[ "hlt"  ] = { class = "N", code = 0xE },
}

local mnemonic_desc = {}

function mnemonic_desc.length()
	return true, 1 -- * RISC :)
end

function mnemonic_desc.emit(mnemonic_token, parameters)
	local operands = {}
	for ix, ix_param in ipairs(parameters) do
		if #ix_param == 1
		   and ix_param[1]:number() then
			table.insert(operands, {
				type = "imm",
				value = ix_param[1].parsed,
				token = ix_param[1]
			})
		   
		else
			if ix_param[1] then
				ix_param[1]:blamef(printf.err, "operand format not recognised")
			else
				ix_param.before:blamef_after(printf.err, "operand format not recognised")
			end
			return false

		end
	end

	local desc = mnemonic_to_class_code[mnemonic_token.value]
	local operand_mode_valid = false
	if (desc.class == "N" and #operands == 0)
	or ((desc.class == "I" or desc.class == "A") and #operands == 1) then
		operand_mode_valid = true
	end
	if not operand_mode_valid then
		local operands_repr = {}
		for _, ix_oper in ipairs(operands) do
			table.insert(operands_repr, ix_oper.type)
		end
		mnemonic_token:blamef(printf.err, "no variant of %s exists that takes '%s' operands", mnemonic_token.value, table.concat(operands_repr, ", "))
		return false
	end

	local final_code = opcode.make(15):merge(desc.code, 11)
	local function bind_operand(slot, operand)
		if operand.type == "imm" and desc.class == "I" then
			local truncated = operand.value % 0x100
			local value = operand.value
			if value >= 0x100 then
				value = value % 0x100
				operands[slot].token:blamef(printf.warn, "number truncated to 8 bits")
			end
			final_code:merge(value, 0)
		elseif operand.type == "imm" and desc.class == "A" then
			local truncated = operand.value % 8
			local value = operand.value
			if value >= 8 then
				value = value % 8
				operands[slot].token:blamef(printf.warn, "number truncated to 3 bits")
			end
			final_code:merge(value, 8)
		end
	end
	for ix, ix_op in ipairs(operands) do
		bind_operand(ix, ix_op)
	end
	return true, { final_code }
end
for mnemonic in pairs(mnemonic_to_class_code) do
	mnemonics[mnemonic] = mnemonic_desc
end

local function flash(model, target, opcodes)
	local x, y = detect.cpu(model, target)
	if not x then
		return
	end
	local space_available = 0x40
	if #opcodes >= space_available then
		printf.err("out of space; code takes %i cells, only have %i", #opcodes + 1, space_available)
		return
	end
	for iy = 0, 63 do
		local code = opcodes[iy] and opcodes[iy].dwords[1] or 0
		local function emit_bit(b, p)
			local px, py = x + p + 185, y + iy - 73
			local old_id = sim.partID(px, py)
			if old_id then
				sim.partKill(old_id)
			end
			if xbit32.band(code, 2 ^ b) ~= 0 then
				sim.partCreate(-2, px, py, elem.DEFAULT_PT_ARAY)
			end
		end
		emit_bit(14,  0)
		emit_bit(13,  1)
		emit_bit(12,  2)
		emit_bit(11,  3)
		emit_bit(10,  5)
		emit_bit( 9,  6)
		emit_bit( 8,  7)
		emit_bit( 7,  9)
		emit_bit( 6, 10)
		emit_bit( 5, 11)
		emit_bit( 4, 12)
		emit_bit( 3, 13)
		emit_bit( 2, 14)
		emit_bit( 1, 15)
		emit_bit( 0, 16)
	end
end

return {
	includes  = includes,
	dw_bits   = dw_bits,
	nop       = nop,
	entities  = entities,
	mnemonics = mnemonics,
	flash     = flash,
}
