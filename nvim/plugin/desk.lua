-- Auto-generate Hugo front matter for new markdown files under the jar desk
-- site (desk/content). Ported from mac-mini's ~/.config/nvim/lua/desk.lua,
-- kept to the "jar" profile since ~/blog is handled by plugin/blog.lua.

local function starts_with(value, prefix)
  return value:sub(1, #prefix) == prefix
end

local function yaml_quote(value)
  return string.format("%q", value)
end

local function title_from_filename(path)
  local name = vim.fn.fnamemodify(path, ":t:r")
  name = name:gsub("[-_]+", " ")
  name = name:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
  return name
end

local jar_root = vim.fn.fnamemodify("~/code/jar/desk/content/", ":p")

local function generate_front_matter(args)
  local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(args.buf), ":p")
  if path == "" or not starts_with(path, jar_root) then
    return
  end

  -- Skip non-markdown buffers (filetype may not be detected yet on BufNewFile)
  if vim.bo[args.buf].filetype ~= "" and vim.bo[args.buf].filetype ~= "markdown" then
    return
  end

  -- Only touch empty buffers: brand-new files or empty files opened from disk
  if vim.api.nvim_buf_line_count(args.buf) > 1 then
    return
  end
  local first_line = vim.api.nvim_buf_get_lines(args.buf, 0, 1, false)[1]
  if first_line ~= "" then
    return
  end

  local title = title_from_filename(path)
  local date = os.date("%Y-%m-%dT%H:%M:%S+08:00")

  local lines = {
    "---",
    "title: " .. yaml_quote(title),
    "date: " .. yaml_quote(date),
    "draft: true",
    "tags: []",
    "---",
    "",
  }
  vim.api.nvim_buf_set_lines(args.buf, 0, -1, false, lines)
  -- Put the cursor right after `title: "` so the title can be edited inline
  vim.api.nvim_win_set_cursor(0, { 2, 8 })
end

vim.api.nvim_create_autocmd({ "BufNewFile", "BufReadPost" }, {
  group = vim.api.nvim_create_augroup("DeskFrontMatter", { clear = true }),
  pattern = "*.md",
  callback = generate_front_matter,
  desc = "Generate Hugo front matter for new jar desk markdown files",
})
