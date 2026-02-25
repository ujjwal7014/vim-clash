local auth = require("vimclash.auth")

vim.api.nvim_create_user_command("VimClashTest", function()
  print("VimClash loaded successfully 🚀")
end, {})

vim.api.nvim_create_user_command("VimClashSignup", function()
  local email = vim.fn.input("Email: ")
  local password = vim.fn.input("Password: ")
  auth.signup(email, password)
end, {})

vim.api.nvim_create_user_command("VimClashLogin", function()
  local email = vim.fn.input("Email: ")
  local password = vim.fn.input("Password: ")
  auth.login(email, password)
end, {})

vim.api.nvim_create_user_command("VimClashIsLoggedIn", function()
  local auth = require("vimclash.auth")
  local token = auth.get_token()

  if token then
    print("You are logged in ✅")
  else
    print("Not logged in ❌")
  end
end, {})