# Changelog

## 1.3.0

### Privacy screen

- Choose what appears when the privacy screen opens. By default, it uses the last message you showed in full screen, including reminders launched from the menu bar. Until you show your first reminder, it uses the editor message.
- Choose the current editor message or a fixed message from your shortcuts, saved phrases, or built-in presets. The privacy screen uses your current display settings and leaves your draft intact.
- Remote disconnects now leave the reminder on screen by default. Press **Control–Shift–Command–P** to dismiss it. Turn off **Keep showing the reminder after disconnecting** to restore automatic dismissal.
- Screen changes reuse existing reminder windows when possible, reducing flicker as remote displays connect or disconnect.

### Keep awake

- Full-screen reminders and privacy screens both request that macOS prevent idle system and display sleep. The request stays active while a reminder remains visible after a remote disconnect.
- Screminder checks the sleep prevention requests every four seconds and after wake events. It renews missing requests.
- Changing **Keep awake** while a privacy screen is active takes effect immediately.

macOS can still turn off the display when you close the lid, put the Mac to sleep, or lock it. Power and security policies still apply.

### Updates

- Screminder checks GitHub for a newer stable release once a day by default. You can check manually or turn off automatic checks in the menu bar.
- The update window renders Markdown release notes and waits until the reminder or privacy screen closes.
- Skip a specific version, decide later, or open its GitHub release page. Screminder does not download or install updates automatically.
