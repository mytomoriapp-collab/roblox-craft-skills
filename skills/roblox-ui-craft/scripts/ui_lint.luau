--!strict
-- Pure-Luau multi-device UI layout linter (runs in luau CLI or Studio).
-- Checks minimum touch size (44px), viewport bounds, and pairwise overlap.

export type Rect = {
	name: string,
	x: number,
	y: number,
	w: number,
	h: number,
	tappable: boolean?,
}

export type Preset = {
	name: string,
	w: number,
	h: number,
	scale: number,
}

local PRESETS: { Preset } = {
	{ name = "PhoneSmall_568x320", w = 568, h = 320, scale = math.min(568 / 960, 320 / 420, 1.45) },
	{ name = "Android_800x360", w = 800, h = 360, scale = math.min(800 / 960, 360 / 420, 1.45) },
	{ name = "NotchPhone_844x390", w = 844, h = 390, scale = math.min(844 / 960, 390 / 420, 1.45) },
	{ name = "Tablet43_1024x768", w = 1024, h = 768, scale = math.min(1024 / 960, 768 / 420, 1.45) },
	{ name = "Desktop_1920x1080", w = 1920, h = 1080, scale = math.min(1920 / 960, 1080 / 420, 1.45) },
}

local UILint = {}
UILint.Presets = PRESETS

function UILint.check(preset: Preset, rects: { Rect }): { string }
	local issues: { string } = {}
	for i, a in ipairs(rects) do
		local sx = a.x * preset.scale
		local sy = a.y * preset.scale
		local sw = a.w * preset.scale
		local sh = a.h * preset.scale
		if a.tappable and (sw < 44 or sh < 44) then
			table.insert(issues, string.format("[%s] %s touch target %.1fx%.1f < 44px", preset.name, a.name, sw, sh))
		end
		if sx < 0 or sy < 0 or sx + sw > preset.w + 0.5 or sy + sh > preset.h + 0.5 then
			table.insert(issues, string.format("[%s] %s out of bounds (%.1f,%.1f %.1fx%.1f)", preset.name, a.name, sx, sy, sw, sh))
		end
		for j = i + 1, #rects do
			local b = rects[j]
			local overlapX = a.x < b.x + b.w and b.x < a.x + a.w
			local overlapY = a.y < b.y + b.h and b.y < a.y + a.h
			if overlapX and overlapY then
				table.insert(issues, string.format("[%s] overlap between %s and %s", preset.name, a.name, b.name))
			end
		end
	end
	return issues
end

return UILint
