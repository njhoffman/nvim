local load_main = function()
  local setup = require("configs.flash.setup")
  local config = setup.get_config()
  require("flash").setup(config)
end

load_main()
-- load_lambda()
