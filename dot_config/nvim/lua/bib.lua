-- BibTeX for markdown: find a project's .bib files and insert citations with
-- the picker (mini.pick). No completion framework involved.
local blog = require("blog")
local M = {}

--- .bib files for a buffer: pandoc-style `bibliography:` in the front matter,
--- plus the usual places in the project root.
function M.files(buf)
    buf = buf or 0
    local root = blog.root(buf)
    local found, seen = {}, {}
    local function add(path)
        path = vim.fs.normalize(path)
        if not seen[path] and vim.fn.filereadable(path) == 1 then
            seen[path] = true
            found[#found + 1] = path
        end
    end

    local dir = vim.fs.dirname(vim.api.nvim_buf_get_name(buf))
    for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, 20, false)) do
        local rel = line:match("^bibliography:%s*[\"']?([^\"']+%.bib)")
        if rel then
            add(vim.fs.joinpath(dir, rel))
            add(vim.fs.joinpath(root, rel))
        end
    end
    for _, sub in ipairs({ ".", "_bibliography", "bib", "bibliography" }) do
        for _, f in ipairs(vim.fn.glob(vim.fs.joinpath(root, sub, "*.bib"), false, true)) do add(f) end
    end
    return found
end

local skip = { comment = true, string = true, preamble = true }
local function parse(path)
    local entries, cur = {}, nil
    for _, line in ipairs(vim.fn.readfile(path)) do
        local kind, key = line:match("^@(%w+)%s*[{(]%s*([^,%s]+)%s*,")
        if kind and not skip[kind:lower()] then
            cur = { key = key }
            entries[#entries + 1] = cur
        elseif cur then
            local field, value = line:match("^%s*(%w+)%s*=%s*(.-),?%s*$")
            if field then cur[field:lower()] = (value:gsub("^[{\"]+", ""):gsub("[}\"]+$", "")) end
        end
    end
    return entries
end

local function label(e)
    local author = (e.author or "?"):match("^(.-) and ") or e.author or "?"
    return ("%s  %s (%s)  %s"):format(e.key, author, e.year or e.date or "n.d.", e.title or "")
end

local function format(keys)
    if blog.kind() == "jekyll" then -- jekyll-scholar
        return "{% cite " .. table.concat(keys, " ") .. " %}"
    end
    return "[@" .. table.concat(keys, "; @") .. "]" -- pandoc
end

--- Pick one (<CR>) or several (<C-x> to mark) entries and insert the citation.
function M.pick()
    local files = M.files()
    if #files == 0 then return vim.notify("No .bib file found", vim.log.levels.WARN) end
    local items = {}
    for _, f in ipairs(files) do
        for _, e in ipairs(parse(f)) do items[#items + 1] = { text = label(e), key = e.key } end
    end
    local function insert(keys)
        local win = MiniPick.get_picker_state().windows.target
        vim.api.nvim_win_call(win, function() vim.api.nvim_put({ format(keys) }, "c", true, true) end)
    end
    MiniPick.start({
        source = {
            name = "Citations",
            items = items,
            choose = function(item) insert({ item.key }) end,
            choose_marked = function(marked)
                insert(vim.tbl_map(function(i) return i.key end, marked))
            end,
        },
    })
end

return M
