local ipc = "qs -c omarchy-radial ipc call radial "

local function under_pointer(p)
  local best
  for _, w in ipairs(hl.get_windows()) do
    if w.mapped and w.visible and not w.hidden and w.accepts_input
      and p.x >= w.at.x and p.y >= w.at.y
      and p.x < w.at.x + w.size.x and p.y < w.at.y + w.size.y then
      if not best or (w.floating and not best.floating)
        or (w.floating == best.floating and w.focus_history_id < best.focus_history_id) then
        best = w
      end
    end
  end
  return best
end

local function press()
  local p = hl.get_cursor_pos()
  local w = under_pointer(p)
  if w and not w.active then hl.dispatch(hl.dsp.focus({window=w})) end
  local target = w and string.format("%s:%d:%s",w.address,w.pid,(w.class or ""):gsub("[^%w_.-]","_")) or "desktop"
  local request = string.format("click:%d:%d:%s", math.floor(p.x), math.floor(p.y), target)
  hl.exec_cmd(ipc .. "open " .. request .. " || qs -c omarchy-radial -d -n")
end

o.bind_hold("mouse:273", "Right-click menu", press, "Release right-click menu", ipc .. "release")
