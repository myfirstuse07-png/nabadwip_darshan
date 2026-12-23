# Nabadwip Darshan — MapLibre / OpenFreeMap build

## Map navigation included
These Home actions open the interactive MapLibre screen directly:
- Start Exploring
- Temples, Sweet Shop, Ghats, Hotels
- Discover More cards: Temples, Ghats, Mayapur
- Discover More → See All: Temples, Ghats, Mayapur, Sweet Shop, Hotels
- Bottom navigation: Map

No sample markers or GPS blue dot are added in this phase. The map starts around Nabadwip–Mayapur and supports pan, zoom, rotate and tilt.

## Map stack
- MapLibre Flutter (`maplibre_gl`) renders the interactive map.
- OpenFreeMap Liberty style supplies the basemap style and tiles.
- Attribution is displayed for OpenStreetMap contributors and OpenFreeMap.

## Run on Android
1. Extract and open the `nabadwip_darshan` folder in VS Code.
2. Ensure Flutter SDK and Android SDK are installed and available in PATH.
3. Run `setup_and_run.bat`, or execute in the project root:
   `flutter create --platforms=android --project-name nabadwip_darshan .`
   `flutter pub get`
   `flutter run`
4. Keep internet enabled; map styles and tiles load online.

The Android platform folder is generated locally by Flutter because Flutter SDK is not installed in the build environment used to prepare this ZIP. Source navigation has been checked, but an Android build/emulator test could not be run here.

## Home screen updates
- The former Nearby shortcut is now Sweet Shop (cake icon).
- The former Ferry Info shortcut is now Hotels (hotel icon).
- The existing Temples, Ghats, Tour Planner and Saved Places shortcuts are retained.
- Discover More keeps its original three home cards; See All opens a five-category grid.
- Each of the five See All categories opens the existing MapScreen.
- MapScreen source was left unchanged.
