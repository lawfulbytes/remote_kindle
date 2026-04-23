# 📖 Kindle Remote

![Kindle Remote Hero](kindle_remote_hero.png)

A high-performance, premium Flutter application designed to turn your Android device into a powerful remote control for Kindle devices. Navigate your books with ease using physical buttons, even when your screen is off.

## ✨ Features

- **🚀 Instant Page Turns**: Execute lightning-fast SSH commands to turn pages.
- **🔊 Hardware Button Control**: Use physical Volume Up/Down keys to navigate, powered by a background MediaSession service.
- **📱 Background Operation**: Works even when the screen is locked or the app is backgrounded using a silent audio heartbeat.
- **🔍 Auto-Discovery**: Scan your network for Kindle devices automatically.
- **🔒 Secure SSH**: Supports passwordless root SSH connections for seamless integration.
- **🎨 Modern UI**: A sleek, dark-mode-first design with smooth transitions and a premium feel.

## 🛠 Tech Stack

- **Flutter**: Cross-platform high-performance framework.
- **Dart**: Strong typed language for reactive UI.
- **SSH2**: Secure communication with Kindle devices.
- **MediaSession API**: Advanced background event handling.

## 📦 Installation

1. Download the [latest APK](app-release.apk).
2. Install it on your Android device.
3. Ensure your Kindle has SSH enabled (usually via Jailbreak + KUAL).
4. Connect both devices to the same Wi-Fi network.

## 🚀 Getting Started

1. Open **Kindle Remote**.
2. Add a new Kindle profile with the IP address and SSH credentials.
3. Toggle the "Remote Service" to start listening for volume button events.
4. Open a book on your Kindle and enjoy!

---

Built with ❤️ by [Antigravity](https://github.com/google-deepmind)
