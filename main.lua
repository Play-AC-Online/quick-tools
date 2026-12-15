-- D-pad right takes out the next tool in your pockets, D-pad left the
-- previous one. Going past either end puts the tool away.

local ORDER = { "shovel", "net", "rod", "axe", "umbrella" }

local function cycle(step)
  local player = game.player()
  if not player then return end

  local have = {}
  if player.tool then have[player.tool] = true end
  for _, item in ipairs(game.pockets()) do
    if item.tool then have[item.tool] = true end
  end

  local tools, current = {}, 0
  for _, tool in ipairs(ORDER) do
    if have[tool] then
      tools[#tools + 1] = tool
      if tool == player.tool then current = #tools end
    end
  end
  if #tools == 0 then return end

  -- Slot 0 is empty hands, so tools[0] is nil and puts the tool away.
  local _, _, code = cmd.hold_tool(tools[(current + step) % (#tools + 1)])

  -- No empty pocket to put it in: carry on to the other end.
  if code == "command-no-room" then
    cmd.hold_tool(step > 0 and tools[1] or tools[#tools])
  end
end

on("button_pressed", function(e)
  if e.button == "dpad_right" then
    cycle(1)
  elseif e.button == "dpad_left" then
    cycle(-1)
  end
end)
