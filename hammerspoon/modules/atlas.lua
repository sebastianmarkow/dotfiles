-- Keymap atlas: leader + / opens the generated overview, if there is one
local path = os.getenv('HOME') .. '/Desktop/keymap-atlas.html'

hs.hotkey.bind(hs.settings.get('leader'), '/', function()
  if hs.fs.attributes(path) then
    hs.urlevent.openURL('file://' .. path)
  else
    hs.alert.show('No keymap atlas at ' .. path)
  end
end)
