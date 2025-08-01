--- === DontQuitMe ===
---
--- Prevent accidental `⌘Q` in certain apps by requiring a hold before quitting.
---
--- Download: https://github.com/joshbduncan/DontQuitMe.spoon

local M = {}

M.name = "DontQuitMe"
M.version = "0.1.0"
M.author = "Josh Duncan <joshbduncan@gmail.com>"
M.homepage = "https://github.com/joshbduncan/DontQuitMe.spoon"
M.license = "MIT - https://opensource.org/licenses/MIT"

M.apps = {}           -- Table of apps to delay quitting via ⌘+Q.
M.window_filter = nil -- Window Filter for initialized apps.
M.delay = 2           -- Integer for quit delay (how long to hold keybind).
M.timer = nil         -- Timer for tracking the current delay.
M.hotkey = nil        -- Keybind object.
M.alert = nil         -- Visual alert.

M.logger = hs.logger.new("DontQuitMe")
-- M.logger.setLogLevel("info")

--- Initialize DontQuitMe spoon.
---@param apps table Application names to enable DontQuitMe for.
---@param opts table Spoon options (delay).
function M:init(apps, opts)
    M.logger.i("init apps " .. hs.inspect(apps))
    M.logger.i("init opts " .. hs.inspect(opts))
    opts = opts or {}
    self.apps = apps or {}
    self.delay = opts.delay or self.delay

    self.window_filter = hs.window.filter.new(self.apps)
    self.logger.i(hs.inspect(self.window_filter))

    self.timer = hs.timer.delayed.new(self.delay, function()
        self:quit_frontmost_app()
    end)
end

--- Start DontQuitMe service.
function M:start()
    if self.hotkey == nil then
        self.hotkey = hs.hotkey.bind({ "cmd" }, "q", function() self:on_key_down() end, function() self:on_key_up() end)
    end

    self.window_filter:subscribe(hs.window.filter.windowFocused, function() self.hotkey:enable() end)
    self.window_filter:subscribe(hs.window.filter.windowUnfocused, function() self.hotkey:disable() end)
end

--- Stop DontQuitMe service.
function M:stop()
    if self.timer then
        self.timer:stop()
    end
    if self.hotkey then
        self.hotkey:disable()
    end
    if self.alert then
        hs.alert.closeSpecific(self.alert)
        self.alert = nil
    end
end

--- Start the quit delay timer and show alert.
function M:on_key_down()
    if self.alert then
        hs.alert.closeSpecific(self.alert)
    end

    local app = hs.application.frontmostApplication()
    local message = "Hold ⌘Q to Quit"
    if app and app:name() then
        message = message .. " " .. app:name()
    end

    self.alert = hs.alert.show(message, {
        padding = 30,
        textSize = 30,
    }, nil, self.delay)

    -- restart the timer fresh each press
    if self.timer:running() then
        self.timer:stop()
    end
    self.timer:start()
end

--- Stop the quit delay timer.
function M:on_key_up()
    if self.timer:running() then
        self.timer:stop()
    end
end

--- Kill the frontmost application.
function M:quit_frontmost_app()
    local app = hs.application.frontmostApplication()
    if app then
        self.logger.i("quitting app: " .. app:name())
        app:kill()
    else
        self.logger.w("no frontmost app to quit")
    end
end

return M
