<img src="icon.png" width="96" alt="">

# YouTube to MP3

Copy a YouTube link, press Return, and the MP3 lands on your Desktop — with the title, artist and cover picture already filled in.

## Install it on a Mac

Open **Terminal**, paste this line and press Return. YouTube to MP3 is installed and opens. It needs macOS 14 or newer on an Apple silicon Mac (M1 or newer).

```bash
curl -fsSL https://raw.githubusercontent.com/CiprianVatamanu/YouTubeToMP3-Download/main/mac.sh | bash
```

Or by hand: [download YouTubeToMP3.dmg](https://github.com/CiprianVatamanu/YouTubeToMP3-Download/releases/latest/download/YouTubeToMP3.dmg), open it and drag **YouTube to MP3** onto Applications. The app isn't registered with Apple, so macOS stops it the first time: click **Done** (not *Move to Trash*), go to **System Settings › Privacy & Security**, scroll down and click **Open Anyway**.

## How to use it

1. Copy a video or playlist link on YouTube.
2. Open **YouTube to MP3** — the video appears right away, or press **⌘V** to paste.
3. Press **Return** to save the MP3 to your Desktop.

## Updates

Run the Terminal command above again to install the newest version.

---

Downloads audio with [yt-dlp](https://github.com/yt-dlp/yt-dlp) and converts with [FFmpeg](https://ffmpeg.org).
