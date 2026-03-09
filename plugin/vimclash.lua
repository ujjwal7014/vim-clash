local function reload(mod)
  package.loaded[mod] = nil
  return require(mod)
end

vim.api.nvim_create_user_command("VimClashTest", function()
  print("VimClash loaded successfully 🚀")
end, {})

vim.api.nvim_create_user_command("VimClashSignup", function()
  local auth = reload("vimclash.auth")
  local email = vim.fn.input("Email: ")
  local password = vim.fn.input("Password: ")
  auth.signup(email, password)
end, {})

vim.api.nvim_create_user_command("VimClashLogin", function()
  local auth = reload("vimclash.auth")
  local email = vim.fn.input("Email: ")
  local password = vim.fn.input("Password: ")
  auth.login(email, password)
end, {})

vim.api.nvim_create_user_command("VimClashIsLoggedIn", function()
  local auth = reload("vimclash.auth")
  local token = auth.get_token()

  if token then
    print("You are logged in ✅")
  else
    print("Not logged in ❌")
  end
end, {})

vim.api.nvim_create_user_command("VimClashCreate", function()
  local match = reload("vimclash.match")
  match.create_match()
end, {})

vim.api.nvim_create_user_command("VimClashJoin", function(opts)
  local match = reload("vimclash.match")
  match.join_match(opts.args)
end, { nargs = 1 })

