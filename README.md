<div align="center">

<img src="assets/icon/icon.png" width="128" alt="Skyline logo" />

# Skyline

**Weather and walking, together in one calm, sky-inspired app.**

[![Try it live](https://img.shields.io/badge/▶%20Try%20it%20live%20in%20your%20browser-Appetize.io-5AA9FF?style=for-the-badge)](https://appetize.io/app/b_5sddzyilxlt7dnzh7mkyl6ivom)

Runs in an Android emulator right in your browser. No install needed.

</div>

---

## About

Skyline is a Flutter app that pairs live weather with step tracking, then connects the two: it tells you not just what the weather is, but whether it is a good time to go for a walk. Every screen has its own sky-inspired colour, glass panels, and a clean, quiet layout.

## Features

- **Live weather** from Open-Meteo (current, hourly, and a 7-day forecast), with no API key required.
- **Real location** using GPS, reverse-geocoded to your actual town or area.
- **Step counter** that works from the phone's accelerometer, counting real walking in real time.
- **Walkability score** (0 to 100) that blends temperature, rain, UV, wind, and air quality into one number: how good is it to walk right now?
- **Best time to walk** timeline that colours each upcoming hour so you can pick the nicest window at a glance.
- **Air quality and UV** screen with live AQI and a UV gauge.
- **Day and night aware** weather icons (a moon after sunset, not a sun).
- **Notifications** for reaching your step goal, a halfway nudge, and a morning weather greeting.
- **Completion chime** that rings a warm bell when you hit your daily goal.
- **Celsius / Fahrenheit**, 12h / 24h, and km / miles toggles, plus an adjustable step goal.

## Screens

| Screen | What it shows |
| --- | --- |
| **Now** | Current temperature, conditions, walkability, and the next 24 hours. |
| **Explore** | Search any city, use your location, and revisit recent places. |
| **Walk** | Step ring, distance and calories, the best-time-to-walk timeline, and your week. |
| **7 days** | A weekly trend with warmest and wettest insights. |
| **Air & UV** | Live air quality index, UV, and pollutant details. |

## Try it

Open the live demo and tap around, no sign-up needed:

**https://appetize.io/app/b_5sddzyilxlt7dnzh7mkyl6ivom**

## Built with

- **Flutter** and **Dart**
- **Provider** for state management
- **Open-Meteo** for weather, geocoding, and air quality (no API key)
- **sensors_plus** for step detection, **geolocator** for GPS
- **flutter_local_notifications** for alerts, **audioplayers** for the completion chime
- **shared_preferences** for saved settings and history

## Run it yourself

```bash
git clone https://github.com/oyeniyi66/Skyline.git
cd Skyline
flutter pub get
flutter run
```

Requires the Flutter SDK. No API keys or secrets to set up.

---

<div align="center">
Made with Flutter. Powered by Open-Meteo.
</div>
