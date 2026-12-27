<img src="icon.png" width="96" alt="">

# Online2MP3

Copy a link from YouTube, Instagram, SoundCloud or almost any other site, press Return, and the MP3 or the video is saved in the folder you choose.

## Install it on a Mac

Open **Terminal**, paste this line and press Return. Online2MP3 is installed and opens. It needs macOS 14 or newer on an Apple silicon Mac (M1 or newer).

```bash
curl -fsSL https://raw.githubusercontent.com/CiprianVatamanu/Online2MP3-Download/main/mac.sh | bash
```

Or by hand: [download Online2MP3.dmg](https://github.com/CiprianVatamanu/Online2MP3-Download/releases/latest/download/Online2MP3.dmg), open it and drag **Online2MP3** onto Applications. The app isn't registered with Apple, so macOS stops it the first time: click **Done** (not *Move to Trash*), go to **System Settings › Privacy & Security**, scroll down and click **Open Anyway**.

## How to use it

1. Copy the link of a video, song or playlist.
2. Open **Online2MP3** — the link appears right away, or press **⌘V** to paste.
3. Choose **MP3** or **Video** and press **Return**. Pick a folder, and the file is saved there.

## Updates

The app tells you when there is a new version: click **Update**. Coming from *YouTube to MP3* (1.2.0 or older)? Run the Terminal command above once; it replaces the old app. Installed by hand instead, Online2MP3 removes the old app the first time it opens.

---

Downloads with [yt-dlp](https://github.com/yt-dlp/yt-dlp) and converts with [FFmpeg](https://ffmpeg.org).
