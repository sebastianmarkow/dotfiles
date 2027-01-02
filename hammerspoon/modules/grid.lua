-- Grid manager with optimizations for latency
local Grid = {
  margin = { 0, 0 },
  resolution = { ['3008x1692'] = '6x4', ['2560x1440'] = '6x4', ['1920x1200'] = '6x4', ['1920x1080'] = '6x4', ['1440x900'] = '4x2' },
  animationDuration = 0, -- Keep zero for fastest response
  windowCache = {},      -- Cache focused window for better performance
}

function Grid:init()
  -- Apply grid settings in a single loop
  for r, g in pairs(self.resolution) do
    hs.grid.setGrid(g, r)
  end
  hs.grid.setMargins(self.margin)
  hs.window.animationDuration = self.animationDuration
end

function Grid:getFocusedWindow()
  -- Cache focused window to reduce system calls
  local now = hs.timer.secondsSinceEpoch()
  if not self.windowCache.time or (now - self.windowCache.time) > 0.5 then
    self.windowCache.window = hs.window.focusedWindow()
    self.windowCache.time = now
  end
  return self.windowCache.window
end

-- Clear the cache when windows change
hs.window.filter.default:subscribe(hs.window.filter.windowCreated, function()
  Grid.windowCache = {}
end)

-- Focus the nearest window in a direction, skipping windows hidden behind this one
local function focus(dir)
  return function()
    local win = hs.window.frontmostWindow()
    if win then
      win['focusWindow' .. dir](win, nil, true)
      Grid.windowCache = {}
    end
  end
end

if Grid then
  Grid:init()

  -- Define key mappings in a more structured way
  local hotkeys = {
    -- Command leader hotkeys
    [hs.settings.get('leadercmd')] = {
      h = function() 
        local win = Grid:getFocusedWindow()
        if win then
          hs.layout.apply({ { nil, win, win:screen(), hs.layout.left50, nil, nil } })
        end
      end,
      l = function() 
        local win = Grid:getFocusedWindow()
        if win then
          hs.layout.apply({ { nil, win, win:screen(), hs.layout.right50, nil, nil } })
        end
      end,
      j = function()
        local win = Grid:getFocusedWindow()
        if win then
          win:moveToUnit({ 0, 0.5, 1, 0.5 })
        end
      end,
      k = function()
        local win = Grid:getFocusedWindow()
        if win then
          win:moveToUnit({ 0, 0, 1, 0.5 })
        end
      end
    },
    
    -- Regular leader hotkeys
    [hs.settings.get('leader')] = {
      h = focus('West'),
      l = focus('East'),
      k = focus('North'),
      j = focus('South'),
      space = function() hs.grid.maximizeWindow() end,
      return_key = function() 
        local win = Grid:getFocusedWindow()
        if win then
          hs.grid.snap(win)
        end
      end,
      left = function()
        local win = Grid:getFocusedWindow()
        if win then
          win:moveToScreen(win:screen():toWest())
        end
      end,
      right = function()
        local win = Grid:getFocusedWindow()
        if win then
          win:moveToScreen(win:screen():toEast())
        end
      end
    },
  }
  
  -- Register all hotkeys in a single loop to improve startup time
  for modifiers, keymap in pairs(hotkeys) do
    for key, fn in pairs(keymap) do
      if key == "return_key" then key = "return" end -- Special case for return
      hs.hotkey.bind(modifiers, key, fn)
    end
  end

  -- Window mode: leader + r, then hjkl resize and shift + hjkl move on the grid.
  -- Esc or Return leaves, and so does 4 s without a key.
  local mode = hs.hotkey.modal.new(hs.settings.get('leader'), 'r')
  local hint
  local idle = hs.timer.delayed.new(4, function() mode:exit() end)
  function mode:entered()
    hint = hs.alert.show('Window: hjkl resize · ⇧hjkl move · esc done', true)
    idle:start()
  end
  function mode:exited()
    idle:stop()
    if hint then hs.alert.closeSpecific(hint) end
  end
  local function step(fn)
    return function()
      fn()
      idle:start()
    end
  end
  local resize = { h = hs.grid.resizeWindowThinner, j = hs.grid.resizeWindowTaller, k = hs.grid.resizeWindowShorter, l = hs.grid.resizeWindowWider }
  local push = { h = hs.grid.pushWindowLeft, j = hs.grid.pushWindowDown, k = hs.grid.pushWindowUp, l = hs.grid.pushWindowRight }
  for key, fn in pairs(resize) do
    mode:bind({}, key, step(fn), nil, step(fn))
  end
  for key, fn in pairs(push) do
    mode:bind({ 'shift' }, key, step(fn), nil, step(fn))
  end
  mode:bind({}, 'escape', function() mode:exit() end)
  mode:bind({}, 'return', function() mode:exit() end)
end
