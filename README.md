# Don't Quit Me

A [Hammerspoon](https://github.com/Hammerspoon/hammerspoon) Spoon for those of you who get a little `⌘Q` happy 🤦‍♂️.

Helps to prevent accidental `⌘Q` in certain apps by requiring a hold before quitting (idea "borrowed" from Google Chrome).

## Setup

1. Clone the DontQuitMe.spoon into your local Hammerspoon config.

```bash
git clone https://github.com/joshbduncan/DontQuitMe.spoon.git ~/.hammerspoon/Spoons/DontQuitMe.spoon
```

2. Load the spoon in your Hammerspoon `init.lua`.

```lua
hs.loadSpoon("DontQuitMe")
```

3. Initialize with the apps you want delay quitting via `⌘Q`, and start the service.

```lua
spoon.DontQuitMe:init({ "Safari", "Ghostty", "Things" })
spoon.DontQuitMe:start()
```

> [!IMPORTANT]
> The first (and only required) argument to `DontQuitMe:init()` should be a table of installed application names like you would find with [`hs.appfinder.appFromName()`](https://www.hammerspoon.org/docs/hs.appfinder.html#appFromName)

> [!TIP]
> You can also pass a second argument table to `DontQuitMe:init()` with options. Currently the only supported option is the delay time (time required to hold `⌘Q` before the app quits). The default is 2 seconds, but can be what ever you want (e.g. `{ delay = 5 }`).