hl.monitor({
  output = "DP-2",
  mode = "2560x1440@200",
  position = "0x0",
  scale = 1.0,
})

hl.monitor({
  output = "ipad",
  mode = "2360x1640@60",
  position = "690x1440",
  scale = 2,
})

-- Workspaces 1-5 on DP-2
for i = 1, 5 do
  hl.workspace_rule({ workspace = tostring(i), monitor = "DP-2", default = (i == 1) })
end

-- Workspaces 6-10 on the iPad
for i = 6, 10 do
  hl.workspace_rule({ workspace = tostring(i), monitor = "ipad", default = (i == 6) })
end
