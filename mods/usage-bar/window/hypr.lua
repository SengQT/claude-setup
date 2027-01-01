local width = 380

hl.window_rule({
    name  = "ai-team",
    match = { title = "^AI Team" },
    no_initial_focus = true,
})

local function isTeam(window)
    return window.class == "org.quickshell" and window.title:find("^AI Team") ~= nil
end

local function parent(pid)
    local file = io.open("/proc/" .. pid .. "/status")
    if not file then return nil end
    local text = file:read("a")
    file:close()
    return tonumber(text:match("PPid:%s*(%d+)"))
end

local function chatOf(pid)
    local byPid = {}
    for _, window in ipairs(hl.get_windows({ mapped = true })) do
        if not isTeam(window) then byPid[window.pid] = window end
    end
    while pid and pid > 1 do
        if byPid[pid] then return byPid[pid] end
        pid = parent(pid)
    end
end

local function address(window) return "address:" .. window.address end

local function focus(window) hl.dispatch(hl.dsp.focus({ window = address(window) })) end

local function sideBySide(a, b)
    if a.workspace.id ~= b.workspace.id or a.at.y ~= b.at.y or a.size.y ~= b.size.y then return false end
    local left, right = a, b
    if a.at.x > b.at.x then left, right = b, a end
    local gap = right.at.x - left.at.x - left.size.x
    return gap >= 0 and gap < 100
end

function aiTeamFocusChat(pid)
    local chat = chatOf(pid)
    if chat then focus(chat) end
end

hl.on("window.open", function (window)
    if not isTeam(window) or window.floating then return end
    local chat = chatOf(window.pid)
    if not chat or chat.floating or not chat.workspace then return end
    if not sideBySide(window, chat) then
        local before = hl.get_active_window()
        hl.dispatch(hl.dsp.window.move({ workspace = "special:aiteam", follow = false, window = address(window) }))
        focus(chat)
        hl.dispatch(hl.dsp.window.move({ workspace = chat.workspace.id, follow = false, window = address(window) }))
        if before and before.address ~= chat.address then focus(before) end
    end
    if not sideBySide(window, chat) then return end
    if chat.at.x > window.at.x then
        hl.dispatch(hl.dsp.window.swap({ window = address(window), target = address(chat) }))
    end
    local function widen(by)
        hl.dispatch(hl.dsp.window.resize({ x = by, y = 0, relative = true, window = address(window) }))
    end
    widen(width - window.size.x)
    if math.abs(window.size.x - width) > 2 then widen(window.size.x - width) end
end)
