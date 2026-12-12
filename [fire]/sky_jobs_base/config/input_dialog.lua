-- Client-side input dialogs. The built-in Sky dialog is used by default.
-- This Lua hook stays editable when /jobconfig is enabled.
Config.InputDialog = {
    -- Replace false with a function to use your own input resource.
    -- The function may yield. Return values in field order, nil to cancel,
    -- or false to show the built-in Sky dialog for this request.
    -- request.id identifies the caller's form; see docs/input-dialogs.md.
    handler = false,

    -- Example:
    -- handler = function(request)
    --     return exports["your_input"]:Open(request)
    -- end,
}
