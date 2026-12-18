# Sling Chef — playable ad demo

> **Self-initiated portfolio demo.** This project is based on a fictional practice brief for Blue Kettle Studio. It is not paid client work.

[Play the live demo](https://avsbf.github.io/playable-sling-chef/) · [Watch gameplay video](demo/sling-chef-gameplay.mp4)

[<img src="demo/sling-chef-gameplay.gif" width="480" alt="Sling Chef gameplay preview: three slingshot throws into the bowl, combo stars and end card">](demo/sling-chef-gameplay.mp4)

## Brief

The exercise: build a landscape playable ad for an ironSource/LevelPlay placement, 1920×1080 with a 120 px safe margin.

| Requirement | Delivery |
| --- | --- |
| Placement | ironSource/LevelPlay landscape, 1920×1080, 120 px safe margin |
| Package | One `index.html` with every texture and sound inlined, no external requests |
| Orientation | Landscape only. On a portrait screen the ad pauses and asks the player to rotate |
| Weight | 70 KB (limit 4 MB) |
| Duration | 20 s round, end card at 15 s at the earliest, 25 s idle deadline |
| Core loop | Pull the chef back, release, dumpling flies into the bowl |
| Interaction | Free drag aim, three throws, live trajectory preview |
| Combo | Star row fills left to right on consecutive hits, a miss resets the streak |
| Attention | Chef, bowl and aim guide sway for 3 s, then the hand hint appears; any touch stops them |
| Audio | Mono 22 050 Hz MP3, silent until the first gesture, mute button top right |
| Languages | EN / RU / PT-BR from `navigator.language` |
| CTA | `mraid.open()` where available, `window.open()` fallback, no click-anywhere |
| End card | Icon, title, Install CTA and More Games, both to the same store URL |
