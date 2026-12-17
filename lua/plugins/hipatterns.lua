local hi = require("mini.hipatterns")

local function group(hex)
	return hi.compute_hex_color_group(hex, "bg")
end

local function to_hex(r, g, b)
	local clamp = function(x)
		return math.max(0, math.min(255, math.floor(x + 0.5)))
	end
	return string.format("#%02x%02x%02x", clamp(r), clamp(g), clamp(b))
end

local function hsl_to_hex(h, s, l)
	h, s, l = (h % 360) / 360, s / 100, l / 100
	if s == 0 then
		return to_hex(l * 255, l * 255, l * 255)
	end
	local function hue(p, q, t)
		if t < 0 then
			t = t + 1
		end
		if t > 1 then
			t = t - 1
		end
		if t < 1 / 6 then
			return p + (q - p) * 6 * t
		end
		if t < 1 / 2 then
			return q
		end
		if t < 2 / 3 then
			return p + (q - p) * (2 / 3 - t) * 6
		end
		return p
	end
	local q = l < 0.5 and l * (1 + s) or l + s - l * s
	local p = 2 * l - q
	return to_hex(hue(p, q, h + 1 / 3) * 255, hue(p, q, h) * 255, hue(p, q, h - 1 / 3) * 255)
end

hi.setup({
	highlighters = {
		-- #rrggbb
		hex_color = hi.gen_highlighter.hex_color(),

		-- #rgb
		short_hex = {
			pattern = "#%x%x%x%f[%X]",
			group = function(_, match)
				local r, g, b = match:sub(2, 2), match:sub(3, 3), match:sub(4, 4)
				return group("#" .. r .. r .. g .. g .. b .. b)
			end,
		},

		-- rgb(0, 128, 255) / rgba(0, 128, 255, 0.5) / rgb(0 128 255)
		rgb_color = {
			pattern = "rgba?%(%s*%d+%s*[, ]%s*%d+%s*[, ]%s*%d+.-%)",
			group = function(_, match)
				local r, g, b = match:match("(%d+)%s*[, ]%s*(%d+)%s*[, ]%s*(%d+)")
				return group(to_hex(tonumber(r), tonumber(g), tonumber(b)))
			end,
		},

		-- hsl(120, 50%, 50%) / hsla(...) / hsl(120deg 50% 50%)
		hsl_color = {
			pattern = "hsla?%(%s*[%d.]+%a*%s*[, ]%s*[%d.]+%%%s*[, ]%s*[%d.]+%%.-%)",
			group = function(_, match)
				local h, s, l = match:match("([%d.]+)%a*%s*[, ]%s*([%d.]+)%%%s*[, ]%s*([%d.]+)%%")
				return group(hsl_to_hex(tonumber(h), tonumber(s), tonumber(l)))
			end,
		},
	},
})
