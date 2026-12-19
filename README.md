![Sparky Avatar Recipes — wide framing lab with Orbit](demo/wide1250.png)

# Sparky Avatar Recipes

**Build a portrait call that still looks right when the phone unfolds.** Start with a square frame. Keep the face in view, let the shoulders move slightly between turns, and give different portraits the same voice without copying recordings.

[Try the framing lab](#framing-lab) · [Run the checks](#try-it) · [Integrate with SparkLive](#integration-order) · [Credits & licenses](CREDITS.md)

## Framing lab

Download the repository and open [`demo/index.html`](demo/index.html) in a modern browser. Toggle **Portrait → Wide** and resize the window. Watch the antenna: it stays in frame while the extra width fills with color from the portrait. No server, account, camera or model needed.

| Portrait · browser screenshot | Listening · actual Python output |
|:---:|:---:|
| <img src="demo/portrait375.png" width="210" alt="Portrait mode in the offline lab"> | <img src="demo/listen.webp" width="320" alt="Orbit shifts slightly while listening"> |
| [SwiftUI framing](PortraitStage.swift) | [ListeningPose](listening.py) · 25 fps input |

Orbit is an original illustration. The browser lab demonstrates framing, not face detection or a live call. The animation runs the same still through `ListeningPose` for 120 frames. During speech the code returns the original frame unchanged.

## Pick a recipe

- [Capture one face](PortraitCamera.swift) — normalize orientation and reject empty or group shots with Apple Vision.
- [Fit the screen](PortraitStage.swift) — keep a sharp foreground and soften only the surrounding space.
- [Reuse a voice](VoiceCatalog.swift) — change outfits or portraits without enrolling again.
- [Animate the pause](listening.py) — apply subtle idle motion before encoding, never over talking frames.

Independent integration examples for portrait calls built around [SparkLive](https://github.com/Enntity/sparklive). This is a companion, not a fork, an official distribution, or a complete call service. These examples cover the phone and the boundary between decoded video and transport. No private app history, avatar assets, speech profiles, models or upstream source are included.

## Try it

On a Python 3.11+ Linux machine with a compatible OpenCV wheel:

```sh
python3 -m venv .venv
.venv/bin/python -m pip install -r requirements.txt
.venv/bin/python check.py
```

On a Mac with Xcode, from this directory:

```sh
swiftc VoiceCatalog.swift CheckVoices.swift -o ./CheckVoices && ./CheckVoices
xcrun swiftc -sdk "$(xcrun --sdk iphoneos --show-sdk-path)" -target arm64-apple-ios18.0 -typecheck PortraitCamera.swift PortraitStage.swift VoiceCatalog.swift
```

Use CheckVoices only as a standalone test executable. Do not add its main entry point to your app.

## Integration order

1. **Capture.** Add PortraitCamera.swift, PortraitStage.swift and VoiceCatalog.swift to a SwiftUI iOS target. Set `NSCameraUsageDescription`. Offer a Menu with camera, PhotosPicker and fileImporter. Before presenting `PortraitCamera` full screen, check `UIImagePickerController.isSourceTypeAvailable(.camera)` and request video access. On denial leave Photos and Files usable. Dismiss on nil. After dismissal pass JPEG bytes or the original image data to `try SingleFace.crop(data)` off the main thread. This normalizes orientation and uses Vision to require exactly one face. Keep the returned square JPEG protected and out of backups. Use only consenting subjects.
2. **Display.** Pass a square decoded frame to `PortraitStage(image: frame)`. For a production player use a reused UIImageView for the foreground and keep the same sizing and masks. Landscape fits the square to height and blends the sides into a blurred frame. Test folded, wide and split-screen layouts and verify hair and chin stay visible. The stage is decorative; label call controls separately.
3. **Listen.** Create one `ListeningPose()` per uploaded portrait stream. At 25 fps pass `pose.frame(rgb, speaking)` a 512×512×3 uint8 RGB array before resizing and JPEG encoding. Use the renderer speech flag, not a volume threshold. Speech passes through unchanged. Reset the instance on avatar switch. This adds a small posture change, not eye animation or a replacement mouth. Keep the built-in motion banks for stock avatars.
4. **Assign.** Store an opaque profile identifier rather than copying audio. Enumerate `VoiceCatalog.library(VoiceCatalog.all)` alongside presets. Set the same voice identifier on any number of custom entries and call `try VoiceCatalog.save(entries)`. Reserve `nova` and `mira` for built-ins and `pv` for saved profiles. A profile is not an authorization token: enforce ownership at every server lookup. Obtain explicit consent before enrollment. Clean the recording once before conditioning, not during playback. Keep samples ephemeral, protect profiles and support revocation independently of removing a portrait.
5. **Connect.** Run the upstream service following its own versioned instructions on a private network. In a compatible SparkLive build, encode the square RGB anchor, register a separate entity with its own anchor bank, feed mono 16 kHz PCM to play_pcm, and consume next_chunk in a separate task. Check your build’s format before decoding. Keep rendering independent of text generation, flush old buffers on interruption and defer specialist replies until the floor is free. Do not expose an unauthenticated renderer to the internet.

## Credit and use boundaries

Our integration examples are MIT. That grant applies only to this repository. See [CREDITS](CREDITS.md) for separate upstream terms and research restrictions. Do not use this repo as clearance for a commercial demo.