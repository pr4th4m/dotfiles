All the plugins are written, but I haven't run any of them in k9s. The YAML parses with no duplicate names and the scripts pass bash -n. Reload k9s to pick them up.

Layout

• plugins/logs.yaml, plugins/inspect.yaml and plugins/ops.yaml hold the new plugins, and k9s loads them alongside your existing plugins.yaml.
• scripts/ holds the logic. tab.sh is the shared kitty-tab opener (with --add-to-session=.), plus one small script per action.
• I extended k9s-stern.sh so it accepts workload filters like deployments/x.

Keys

┌─────────┬──────────────────────────────────────────────────────────┬─────────────────────────────────────────────────────────────────────────────────────┐
│ Key     │ Scope                                                    │ Action                                                                              │
├─────────┼──────────────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────────────────────────────┤
│ Shift-B │ pods, containers                                         │ Previous (crashed) logs                                                             │
├─────────┼──────────────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────────────────────────────┤
│ Shift-W │ pods, containers                                         │ Dump logs to ~/k9s-logs/                                                            │
├─────────┼──────────────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────────────────────────────┤
│ Shift-L │ deployments, statefulsets, daemonsets, replicasets, jobs │ Stern for the whole workload                                                        │
├─────────┼──────────────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────────────────────────────┤
│ Shift-L │ nodes                                                    │ journalctl for kubelet, containerd, crio, kernel or all                             │
├─────────┼──────────────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────────────────────────────┤
│ Shift-I │ all                                                      │ Describe, including events                                                          │
├─────────┼──────────────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────────────────────────────┤
│ Shift-U │ pods, containers, nodes                                  │ kubectl top, refreshing every 5s                                                    │
├─────────┼──────────────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────────────────────────────┤
│ Shift-Y │ secrets                                                  │ Decode secret                                                                       │
├─────────┼──────────────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────────────────────────────┤
│ Shift-J │ all                                                      │ Neat YAML                                                                           │
├─────────┼──────────────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────────────────────────────┤
│ Shift-H │ pods, services                                           │ Port-forward with prompts for local and remote port, optionally opening the browser │
├─────────┼──────────────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────────────────────────────┤
│ Shift-V │ pods, containers                                         │ kubectl cp upload or download                                                       │
├─────────┼──────────────────────────────────────────────────────────┼─────────────────────────────────────────────────────────────────────────────────────┤
│ Shift-Z │ deployments, statefulsets, daemonsets                    │ Rollout status, history, restart or undo                                            │
└─────────┴──────────────────────────────────────────────────────────┴─────────────────────────────────────────────────────────────────────────────────────┘

I avoided Shift-X because your hotkeys.yaml already uses it. Press ? in k9s to check for clashes with built-in keys.

Things to know

• Neat YAML needs krew and the plugin: brew install krew, then kubectl krew install neat. Add ~/.krew/bin to your PATH.
• Node logs start a node-debugger pod in the default namespace and leave it behind, so delete it afterwards.
• kubectl cp needs tar in the target container. If it fails, cp.sh retries a single file through `cat` (needs sh and cat, no directories). Distroless images have neither, so use `kubectl debug` there.
• Copy files prompts (Shift-V):
  - download: Direction `download`, Remote `/var/log/app/app.log`, Local `~/Downloads/app.log` (runs kubectl cp <ns>/<pod>:/var/log/app/app.log ~/Downloads/app.log)
  - upload: Direction `upload`, Remote `/tmp/config.yaml`, Local `~/configs/config.yaml`
  - Remote paths must be absolute. `~` in Local is expanded. Directories work with kubectl cp, e.g. Remote `/var/log/app`, Local `~/Downloads/app-logs`.
• Describe and Neat YAML use the all scope, so they fail on the containers view.
