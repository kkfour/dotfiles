hl.monitor({
  output = "DP-2",
  mode = "2560x1440@200",
  position = "0x0",
  scale = 1.0,
})

-- Workspaces 1-5 on DP-2
for i = 1, 5 do
  hl.workspace_rule({ workspace = tostring(i), monitor = "DP-2", default = (i == 1) })
end
