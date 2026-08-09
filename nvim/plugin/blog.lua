local home = vim.uv.os_homedir() or vim.fn.expand("~")
local blog_root = vim.fs.normalize(home .. "/blog")
local content_root = blog_root .. "/content"
local posts_root = content_root .. "/posts"
local drafts_root = content_root .. "/_drafts"

local function is_within(path, root)
  return path:sub(1, #root + 1) == root .. "/"
end

local function is_article(path)
  if path:lower():sub(-3) ~= ".md" or vim.fs.basename(path) == "_index.md" then
    return false
  end

  return is_within(path, posts_root) or is_within(path, drafts_root)
end

local function buffer_is_empty(bufnr)
  if not vim.api.nvim_buf_is_valid(bufnr) or not vim.api.nvim_buf_is_loaded(bufnr) then
    return false
  end

  if vim.bo[bufnr].buftype ~= "" or vim.bo[bufnr].modified then
    return false
  end

  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  return #lines == 1 and lines[1] == ""
end

local function notify_error(message)
  vim.notify("Blog front matter: " .. message, vim.log.levels.ERROR)
end

local function generate_front_matter(args)
  local path = vim.fs.normalize(vim.api.nvim_buf_get_name(args.buf))
  if path == "" or not is_article(path) or not buffer_is_empty(args.buf) then
    return
  end

  local stat = vim.uv.fs_stat(path)
  if stat and (stat.type ~= "file" or stat.size > 0) then
    return
  end

  local hugo = vim.fn.exepath("hugo")
  if hugo == "" then
    notify_error("cannot find the hugo executable")
    return
  end

  local relative_path = path:sub(#content_root + 2)
  local command = {
    hugo,
    "new",
    "content",
    "--source",
    blog_root,
    "--kind",
    "posts",
  }

  if stat then
    table.insert(command, "--force")
  end
  table.insert(command, relative_path)

  local result = vim.system(command, {
    cwd = blog_root,
    text = true,
  }):wait()

  if result.code ~= 0 then
    local detail = vim.trim((result.stderr or "") .. "\n" .. (result.stdout or ""))
    notify_error(detail ~= "" and detail or ("hugo exited with code " .. tostring(result.code)))
    return
  end

  vim.schedule(function()
    if not buffer_is_empty(args.buf) then
      return
    end

    local ok, err = pcall(vim.api.nvim_buf_call, args.buf, function()
      vim.cmd.edit({
        args = { path },
        bang = true,
        mods = { silent = true },
      })
    end)

    if not ok then
      notify_error("generated the file but could not reload it: " .. err)
    end
  end)
end

local group = vim.api.nvim_create_augroup("BlogFrontMatter", { clear = true })

vim.api.nvim_create_autocmd({ "BufNewFile", "BufReadPost" }, {
  group = group,
  pattern = "*.md",
  callback = generate_front_matter,
  desc = "Generate Hugo front matter for new blog articles",
})
