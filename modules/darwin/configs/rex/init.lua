local config_home = os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config"
local config_dir = config_home .. "/rex"

rex.bind("shift+enter", "pane.send_key", { key = "alt+enter" })

rex.action {
  name = "tab_new_next",
  title = "New Tab Next to Current",
  run = function(ctx)
    if not ctx.session_id then
      rex.client.queue("client.tab.new")
      return
    end

    if not ctx.server then
      local client_id = ctx.client_id
      local lock_file = (os.getenv("TMPDIR") or "/tmp") .. "/rex-tab-" .. client_id .. ".lock"

      local process, err = rex.exec.start({
        config_dir .. "/bin/flock", lock_file,
        "/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex",
        "--autostart=false", "-C", client_id,
        "do", "--session", ctx.session_id,
        config_dir .. "/new-tab-next.lua",
        "--args", rex.json.encode { client_id = client_id, block_id = ctx.block_id },
      }, { detach = true })
      if not process then error(err, 0) end
      return
    end

    local host = rex.server(ctx.server)
    local attached = assert(host.call("session.attach", { session_id = ctx.session_id }))
    local client = assert(host.call("client.inspect", { client_id = attached.client_id })).client
    if not client.info or client.info.kind ~= "app" or client.connection_state ~= "connected" then
      error("The remote attachment did not identify a connected Rex app", 0)
    end

    local windows = attached.view.windows or {}
    local existing_window_ids = {}
    local current_window_index
    for i, window in ipairs(windows) do
      existing_window_ids[window.window_id] = true
      if ctx.block_id then
        for _, layer in ipairs(window.layers or {}) do
          for _, block in ipairs(layer.blocks or {}) do
            if block.block_id == ctx.block_id then current_window_index = i end
          end
        end
      elseif window.window_id == attached.view.active_window_id then
        current_window_index = i
      end
    end
    if ctx.block_id and not current_window_index then
      error("Current pane is no longer in this session; no new tab was created", 0)
    end
    local next_window = current_window_index and windows[current_window_index + 1]
    local before_window_id = next_window and next_window.window_id

    local _, err = host.call("client.perform", {
      client_id = attached.client_id,
      session_id = ctx.session_id,
      block_id = ctx.block_id,
      action = "client.tab.new",
    })
    if err then
      error("Could not confirm remote tab creation. Check the sidebar before retrying: " .. err, 0)
    end
    if not before_window_id then return end

    local updated_view = assert(host.call("session.view", { session_id = ctx.session_id }))
    local new_window_id
    for _, window in ipairs(updated_view.windows or {}) do
      if not existing_window_ids[window.window_id] then
        if new_window_id then error("More than one new tab; leaving tab order unchanged", 0) end
        new_window_id = window.window_id
      end
    end
    if not new_window_id then
      error("Could not confirm the new tab. Check the sidebar before retrying", 0)
    end

    assert(host.call("session.move_window", {
      session_id = ctx.session_id,
      window_id = new_window_id,
      before_window_id = before_window_id,
    }))
  end,
}

rex.bind("cmd+t", "tab_new_next")
