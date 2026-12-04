-- n: numbered lists   2: indent of a paragraph's 2nd line for the rest
-- t: wrap text   c: wrap comments   o/q/j: comment-leader handling
vim.opt_local.formatoptions = "n2tcoqj"
vim.opt_local.comments = "b:-,b:*,b:+,b:1.,n:>"
-- what counts as a list item: "1." "a)" "(i)" and - – + o * •
vim.opt_local.formatlistpat = [=[^\s*[[({]\?\([0-9]\+\|[a-zA-Z]\+\)[\]:.)}]\?\s\+\|^\s*[-–+o*•]\s\+]=]
