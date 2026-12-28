local PathZoom = require(script.Parent.Parent.PathZoom)
local Parts = require(script.Parent.Parent.Parent.HalloweenEvent.Parts)
local PathView = require(script.Parent.Parent.PathView)
local PathTile = require(script.Parent.Parent.PathTile)
local PathPanel = require(script.Parent.Parent.PathPanel)
local Path = {}

function Path.Build(p, context)
	local dims, imageSlot = context.Dims, context.Helpers.ImageSlot
	local rewardPath = context.Config and context.Config.RewardPath
	local path = context.Path
	if not rewardPath then
		return {
			context.Helpers.FrostedFrame(p, {
				Name = "Viewport",
				Size = UDim2.fromOffset(dims.PathW, dims.PageH),
				SlotLabels = context.SlotLabels,
				Children = {
					imageSlot(p, "PathBackground", {
						Empty = true,
						Width = dims.PathW,
						Height = dims.PageH,
						SlotLabels = context.SlotLabels,
					}),
					Parts.Text(p, {
						Text = "Reward path unavailable.",
						Position = UDim2.fromOffset(dims.Pad, dims.Pad),
					}),
				},
			}),
		}
	end
	local layout = PathView.Layout(rewardPath, dims)
	path.Context = context
	path.Tooltips = {}
	local list = {}
	local function add(p) -- 6 equivalent calls inferred from this helper
		table.insert(list, p)
	end
	for i, band in layout.Bands do
		local slotKey = context.ChristmasUI.SlotKey("Branch", (band.Name:gsub("%s", "")))
		add(imageSlot(p, slotKey, { -- inferred equivalent call
			Empty = true,
			Position = UDim2.fromOffset(0, band.Top),
			Size = UDim2.fromOffset(layout.Width, band.Height),
			Width = layout.Width,
			Height = band.Height,
			SlotLabels = context.SlotLabels,
		}))
		if i > 1 then
			add(imageSlot(p, "SectionDivider", { -- inferred equivalent call
				Empty = true,
				Position = UDim2.fromOffset(0, band.Top - 1),
				Size = UDim2.fromOffset(layout.Width, 3),
				Width = layout.Width,
				Height = 3,
				SlotLabels = context.SlotLabels,
				ZIndex = 2,
			}))
		end
	end
	local sum = dims.Tile + dims.TileGap
	local function label(text, xOffset, yOffset, xOffset2, yOffset2)
		add(Parts.Text(p, { -- inferred equivalent call
			Text = text,
			Position = UDim2.fromOffset(xOffset, yOffset),
			Size = UDim2.fromOffset(xOffset2, yOffset2),
			MaxTextSize = if context.Compact then 10 else 13,
			TextXAlignment = Enum.TextXAlignment.Center,
			Outline = 1,
			ZIndex = 3,
		}))
	end
	for i = 1, layout.Rows do
		label(string.char(i + 65 - 1), 0, dims.MapTop + (i - 1) * sum, dims.MapLeft, dims.Tile)
	end
	for i = 1, layout.Columns do
		label(tostring(i), dims.MapLeft + (i - 1) * sum, layout.Height - dims.MapLabel, dims.Tile, dims.MapLabel)
	end
	for _, link in layout.Links do
		add(PathTile.Link(p, context, layout, link)) -- inferred equivalent call
	end
	add(PathTile.Hub(p, context, layout.Cells[rewardPath.Hub])) -- inferred equivalent call
	for _, node in rewardPath.Nodes do
		add(PathTile.Build(p, context, node, layout.Cells[node.Id])) -- inferred equivalent call
	end
	local pathZoom, v = PathZoom(p, context, layout, list)
	return {
		context.Helpers.FrostedFrame(p, {
			Name = "Viewport",
			Width = dims.PathW,
			Size = UDim2.fromOffset(dims.PathW, dims.PageH),
			SlotLabels = context.SlotLabels,
			ClipsDescendants = true,
			Children = {
				imageSlot(p, "PathBackground", {
					Empty = true,
					Width = dims.PathW,
					Height = dims.PageH,
					TagPosition = UDim2.new(0, 6, 1, -38),
					SlotLabels = context.SlotLabels,
				}),
				pathZoom,
				v,
				imageSlot(p, "StringLights", {
					Empty = true,
					Size = UDim2.new(1, 0, 0, dims.LightsH),
					Width = dims.PathW,
					Height = dims.LightsH,
					Pitch = dims.LightPitch,
					Twinkle = context.Twinkle,
					SlotLabels = context.SlotLabels,
					ZIndex = 3,
					TagPosition = UDim2.fromOffset(dims.PathW / 2, 0),
				}),
			},
		}),
		PathPanel.Build(p, context),
	}
end
return Path