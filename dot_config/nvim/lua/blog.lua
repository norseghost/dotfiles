-- Hugo / Jekyll helpers: detect the site, serve/build in a terminal split,
-- scaffold new posts.   :Blog serve | build | prod | new [title]
local M = {}

-- project markers, checked in this order
local sites = {
    { kind = "hugo", markers = { "hugo.toml", "hugo.yaml", "hugo.json", "config.toml", "archetypes" } },
    { kind = "jekyll", markers = { "_config.yml", "_config.yaml" } },
}

-- accepts a buffer number or a path; unnamed buffers fall back to the cwd
local function start(source)
    if type(source) == "string" then return source end
    local name = vim.api.nvim_buf_get_name(source or 0)
    return name ~= "" and name or vim.uv.cwd()
end

local last -- {kind, root} of the most recently detected site

---@return "hugo"|"jekyll"|nil kind, string? root
function M.detect(source)
    -- terminal/scratch buffers (e.g. the :Blog split itself) have no project of their own
    if type(source) ~= "string" and vim.bo[source or 0].buftype ~= "" and last then
        return last[1], last[2]
    end
    for _, site in ipairs(sites) do
        local root = vim.fs.root(start(source), site.markers)
        if root then
            last = { site.kind, root }
            return site.kind, root
        end
    end
end

function M.kind(buf) return (M.detect(buf)) end

--- site root, else git root, else cwd
function M.root(buf)
    local _, root = M.detect(buf)
    return root or vim.fs.root(start(buf), ".git") or vim.uv.cwd()
end

local function commands(kind, root, action)
    if kind == "hugo" then
        return ({
            build = { "hugo" },
            serve = { "hugo", "server", "-D" },
            prod = { "hugo", "--gc", "--minify" },
        })[action]
    end
    local jekyll = vim.fn.filereadable(root .. "/Gemfile") == 1 and { "bundle", "exec", "jekyll" } or { "jekyll" }
    local args = { build = { "build" }, serve = { "serve", "--livereload", "--drafts" }, prod = { "build" } }
    return args[action] and vim.list_extend(jekyll, args[action]),
        action == "prod" and { JEKYLL_ENV = "production" } or nil
end

local function run(action)
    local kind, root = M.detect()
    if not kind then return vim.notify("Not in a Hugo or Jekyll project", vim.log.levels.WARN) end
    local cmd, env = commands(kind, root, action)
    if not cmd then return vim.notify("Unknown action: " .. action, vim.log.levels.ERROR) end
    require("term").run(cmd, { cwd = root, env = env, key = action == "serve" and "blog-serve" or nil })
end

-- æøå survive as ae/oe/aa in slugs
local translit = { ["æ"] = "ae", ["ø"] = "oe", ["å"] = "aa", ["Æ"] = "Ae", ["Ø"] = "Oe", ["Å"] = "Aa" }
local function slugify(title)
    local s = title
    for from, to in pairs(translit) do s = s:gsub(from, to) end
    s = s:lower():gsub("[^%w]+", "-")
    return (s:gsub("^%-+", ""):gsub("%-+$", ""))
end

function M.new(title)
    local kind, root = M.detect()
    if not kind then return vim.notify("Not in a Hugo or Jekyll project", vim.log.levels.WARN) end
    local slug = slugify(title)
    if slug == "" then return vim.notify("Can't make a slug from that title", vim.log.levels.ERROR) end

    local path
    if kind == "hugo" then
        -- the archetype decides the front matter
        if vim.fn.executable("hugo") == 0 then
            return vim.notify("hugo not found on PATH", vim.log.levels.ERROR)
        end
        local rel = "posts/" .. slug .. ".md"
        local res = vim.system({ "hugo", "new", "content", rel }, { cwd = root, text = true }):wait()
        if res.code ~= 0 then
            return vim.notify(vim.trim(res.stderr .. res.stdout), vim.log.levels.ERROR)
        end
        path = root .. "/content/" .. rel
        -- hugo derives the title from the file name; put the real one in
        local lines = vim.fn.readfile(path)
        local quoted = title:gsub('"', '\\"')
        for i, line in ipairs(lines) do
            local sep = line:match("^title%s*([:=])")
            if sep then
                lines[i] = ('title%s "%s"'):format(sep == ":" and ":" or " =", quoted)
                break
            end
        end
        vim.fn.writefile(lines, path)
    else
        path = ("%s/_posts/%s-%s.md"):format(root, os.date("%Y-%m-%d"), slug)
        vim.fn.mkdir(root .. "/_posts", "p")
        vim.fn.writefile({
            "---",
            "layout: post",
            ('title: "%s"'):format((title:gsub('"', '\\"'))),
            "date: " .. os.date("%Y-%m-%d %H:%M:%S"),
            "categories: []",
            "tags: []",
            "---",
            "",
            "",
        }, path)
    end
    vim.cmd.edit(vim.fn.fnameescape(path))
end

function M.setup()
    local actions = { "serve", "build", "prod", "new" }
    vim.api.nvim_create_user_command("Blog", function(o)
        local sub = o.fargs[1]
        if sub == "new" then
            local title = table.concat(o.fargs, " ", 2)
            if title ~= "" then return M.new(title) end
            return vim.ui.input({ prompt = "Post title: " }, function(t)
                if t and t ~= "" then M.new(t) end
            end)
        end
        if not vim.tbl_contains(actions, sub) then
            return vim.notify("Blog: expected one of " .. table.concat(actions, ", "), vim.log.levels.ERROR)
        end
        run(sub)
    end, {
        nargs = "+",
        complete = function() return actions end,
        desc = "Hugo/Jekyll: serve, build, prod, new [title]",
    })
end

return M
