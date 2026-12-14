local view, err = rex.session.view {}
if err then error(err, 0) end

local windows = view.windows or {}
local existing_window_ids = {}
local current_window_index
for i, window in ipairs(windows) do
  existing_window_ids[window.window_id] = true
  if rex.args.block_id then
    for _, layer in ipairs(window.layers or {}) do
      for _, block in ipairs(layer.blocks or {}) do
        if block.block_id == rex.args.block_id then current_window_index = i end
      end
    end
  elseif window.window_id == view.active_window_id then
    current_window_index = i
  end
end
if rex.args.block_id and not current_window_index then
  error("Current pane is no longer in this session; no new tab was created", 0)
end
local next_window = current_window_index and windows[current_window_index + 1]
local before_window_id = next_window and next_window.window_id

local _, err = rex.call("client.perform", {
  client_id = rex.args.client_id,
  session_id = rex.session_id,
  block_id = rex.args.block_id,
  action = "client.tab.new",
})
if err then error(err, 0) end
if not before_window_id then return end

local updated_view, err = rex.session.view {}
if err then error(err, 0) end

local new_window_id
for _, window in ipairs(updated_view.windows or {}) do
  if not existing_window_ids[window.window_id] then
    if new_window_id then error("More than one new tab; leaving tab order unchanged", 0) end
    new_window_id = window.window_id
  end
end
if not new_window_id then error("New tab not ready; leaving tab order unchanged", 0) end

local _, err = rex.session.move_window {
  window_id = new_window_id,
  before_window_id = before_window_id,
}
if err then error(err, 0) end
