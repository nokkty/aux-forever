# CurseForge comments (2026-11-29: user_dukecs8kvla8mj40, user_ocz0x8hzb0rkl7me, marstech1, larilille, user_xfnva6wai40ziruy)

- Where: comments on the auxForever project page on CurseForge
- Passed on by Tyler: 2026-11-29 (Tyler's time), as one screenshot (`image.png`).
- Posted: relative timestamps in the screenshot:
  - `user_dukecs8kvla8mj40` (8 hours ago).
  - `user_ocz0x8hzb0rkl7me` (16 hours ago).
  - `marstech1` (17 hours ago).
  - `larilille` (1 day ago).
  - `user_xfnva6wai40ziruy` (3 days ago; duplicate of comment already logged in `2026-11-25-curseforge-comments.md` as `FB-071`).
- The screenshot shows only CurseForge comments, avatars, timestamps, and Reply/Quote controls. It is not saved: the picture does not matter to any fix.
- Entries from these comments: `FB-073` (`user_dukecs8kvla8mj40` and `marstech1`), `FB-074` (`user_ocz0x8hzb0rkl7me`), `FB-075` (`larilille`) in `docs/feedback.md`. Comment 5 is already logged as `FB-071`.

Word for word, spelling as given:

## Comment 1 (`user_dukecs8kvla8mj40`, 8 hours ago)

> Super cool addon. Unfortunately, the Blizzard UI feature doesn't work. The window is distorted, and elements of the bars are warped or overlapping.

## Comment 2 (`user_ocz0x8hzb0rkl7me`, 16 hours ago)

> Hi there, Bro this is superb work - the best Auctioning Addon! Only thing that´s missing is a graphic graph that shows the price movements over let´s say 30 days or more. Then it would be 100/100.
>
> There are plugins for other Auctioning addons that offer this but I just wanna use aux so bad I love it.
>
> Please consider adding such a feature!

## Comment 3 (`marstech1`, 17 hours ago)

> Love the addon, it's my favorite for buying and one-off sells. I use it alongside TSM and EllesmereUI and ran into one conflict: clicking Blizzard UI brought up a garbled window, and TSM's tab was way too wide.
>
> The cause is aux hiding the Blizzard window by shrinking it to 1% scale. Skins and TSM's tab measure the window while it's shrunk, and the sizes stay wrong when it's restored.
>
> I fixed it locally in aux-addon.lua by leaving the window at full scale and parking it off screen instead (alpha 0, anchored to UIParent at x = -20000, re-parked in an OnUpdate since the game re-anchors it, anchors restored on show). Everything comes up clean now.

## Comment 4 (`larilille`, 1 day ago)

> Could we get a keybind for buying all of the commodity selected - e.g. if there's 325 linen cloth at 26c then buy all 325 of them without having to type 325 in the box.

## Comment 5 (`user_xfnva6wai40ziruy`, 3 days ago, duplicate of `FB-071`)

> Thank you for breathing new life into an addon I've been using since 2017 on Elysium/Light's Hope. There is just one major feature missing. A button to list a single item; right now you have to manually change the stack size to 1 and press "list", and then the stack size automatically changes back to 20 again, leading to a lot of repetitive clicking to list things individually. I would be grateful if you could return the single item listing functionality - and also prevent the stack size resetting back to 20 after listing it. Keep up the great work!
