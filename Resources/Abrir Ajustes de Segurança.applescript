-- Opens System Settings → Privacy & Security (Gatekeeper / Open Anyway lives here).
try
  open location "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension"
on error
  try
    open location "x-apple.systempreferences:com.apple.preference.security"
  on error
    do shell script "open /System/Applications/System\\ Settings.app"
  end try
end try
