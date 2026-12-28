on run {daemon_file, agent_file, user}

  set prefs_dir to "/Users/" & user & "/Library/Preferences/com.carriez.RustDeskHost/"
  set prefs_toml to quoted form of (prefs_dir & "RustDeskHost.toml")
  set prefs2_toml to quoted form of (prefs_dir & "RustDeskHost2.toml")
  set root_prefs to quoted form of "/var/root/Library/Preferences/com.carriez.RustDeskHost"

  set user_q to quoted form of user
  if user is "" or user is "root" then error "No active non-root user"

  -- Only the console user reads user-owned preferences. Stage the data under
  -- root's private host preferences directory, then publish with a rename.
  -- A changed symlink in the user directory cannot grant root read access.
  set sh1 to "uid=$(/usr/bin/id -u " & user_q & ") && test \"$uid\" -ne 0 && test ! -L " & root_prefs & " && /bin/mkdir -p -m 700 " & root_prefs & " && test -d " & root_prefs & " && test $(/usr/bin/stat -f %u " & root_prefs & ") = 0 && /bin/chmod 700 " & root_prefs & " || exit 1; "
  set sh1 to sh1 & "copy_host_pref() { src=$1; dest=$2; /usr/bin/sudo -u " & user_q & " -- /bin/test -f \"$src\" && /usr/bin/sudo -u " & user_q & " -- /bin/test ! -L \"$src\" || return 1; tmp=$(/usr/bin/mktemp " & root_prefs & "/.install-XXXXXX) || return 1; if /usr/bin/sudo -u " & user_q & " -- /bin/cat \"$src\" > \"$tmp\" && test -s \"$tmp\" && /bin/chmod 600 \"$tmp\" && test ! -L \"$dest\" && { test ! -e \"$dest\" || test -f \"$dest\"; } && /bin/mv -f \"$tmp\" \"$dest\"; then return 0; fi; /bin/rm -f \"$tmp\"; return 1; }; "
  set sh1 to sh1 & "copy_host_pref " & prefs_toml & " " & root_prefs & "/RustDeskHost.toml || exit 1; "
  set sh2 to "if /usr/bin/sudo -u " & user_q & " -- /bin/test -f " & prefs2_toml & "; then copy_host_pref " & prefs2_toml & " " & root_prefs & "/RustDeskHost2.toml || exit 1; fi; "
  set sh3 to "echo " & quoted form of daemon_file & " > /Library/LaunchDaemons/com.carriez.RustDeskHost_service.plist && chown root:wheel /Library/LaunchDaemons/com.carriez.RustDeskHost_service.plist || exit 1;"
  set sh4 to "echo " & quoted form of agent_file & " > /Library/LaunchAgents/com.carriez.RustDeskHost_server.plist && chown root:wheel /Library/LaunchAgents/com.carriez.RustDeskHost_server.plist || exit 1;"
  set sh5 to "launchctl bootout system/com.carriez.RustDeskHost_service 2>/dev/null || launchctl unload -w /Library/LaunchDaemons/com.carriez.RustDeskHost_service.plist 2>/dev/null || true; launchctl bootstrap system /Library/LaunchDaemons/com.carriez.RustDeskHost_service.plist 2>/dev/null || launchctl load -w /Library/LaunchDaemons/com.carriez.RustDeskHost_service.plist;"

  set sh to sh1 & sh2 & sh3 & sh4 & sh5

  do shell script sh with prompt "RustDeskHost wants to install daemon and agent" with administrator privileges
end run
