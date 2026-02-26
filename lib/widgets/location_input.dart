import 'dart:convert';

import 'package:favourite_places_12/models/place.dart';
import 'package:favourite_places_12/constants.dart';
import 'package:favourite_places_12/screens/map.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import "package:http/http.dart" as http;

class LocationInput extends StatefulWidget {
  const LocationInput({super.key, required this.onSelectLocation});

  final void Function(PlaceLocation location) onSelectLocation;

  @override
  State<LocationInput> createState() {
    return _LocationInputState();
  }
}

class _LocationInputState extends State<LocationInput> {
  PlaceLocation? _pickedLocation;
  var _isGettingLocation = false;

  String get locationImage {
    if (_pickedLocation == null) {
      return "";
    }
    final lat = _pickedLocation!.latitude;
    final lng = _pickedLocation!.longitude;
    return "https://maps.googleapis.com/maps/api/staticmap?center=$lat,$lng&zoom=16&size=600x300&maptype=roadmap&markers=color:red%7Clabel:A%7C$lat,$lng&key=$googleMapsApiKey";
  }

  Future<void> _savePlace(double latitude, double longitude) async {
    final url = Uri.parse(
      "https://maps.googleapis.com/maps/api/geocode/json?latlng=$latitude,$longitude&key=$googleMapsApiKey",
    );

    try {
      final response = await http.get(url);
      print("Status code: ${response.statusCode}");
      // print("Response body: ${response.body}");

      final resData = json.decode(response.body);

      if (resData["status"] != "OK") {
        print(
          "Geocoding API error: ${resData["status"]} - ${resData["error_message"] ?? "No error message"}",
        );
        setState(() {
          _isGettingLocation = false;
        });
        return;
      }

      final address = resData["results"][0]["formatted_address"];

      setState(() {
        _pickedLocation = PlaceLocation(
          latitude: latitude,
          longitude: longitude,
          address: address,
        );
        _isGettingLocation = false;
      });

      widget.onSelectLocation(_pickedLocation!);
    } catch (e) {
      print("Error in _savePlace: $e");
      setState(() {
        _isGettingLocation = false;
      });
    }
  }

  void _getCurrentLocation() async {
    // Code  Meaning
    // serviceEnabled() : Is phone location/GPS turned ON?
    // requestService() : Ask user to turn GPS ON
    // hasPermission()  : Does your app have permission to use GPS?
    // requestPermission() : Ask user for location permission

    Location location = Location();

    bool serviceEnabled;
    PermissionStatus permissionGranted;
    LocationData locationData;

    serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
      if (!serviceEnabled) {
        return;
      }
    }

    permissionGranted = await location.hasPermission();

    if (permissionGranted == PermissionStatus.denied) {
      permissionGranted = await location.requestPermission();
      if (permissionGranted != PermissionStatus.granted) {
        return;
      }
    }

    setState(() {
      _isGettingLocation = true;
    });

    locationData = await location.getLocation();
    final lat = locationData.latitude;
    final lng = locationData.longitude;

    if (lat == null || lng == null) {
      _isGettingLocation = false;
      return;
    }

    _savePlace(lat, lng);

    print(lat);
    print(lng);
  }

  void _selectOnMap() async {
    final pickedLocation = await Navigator.of(
      context,
    ).push<LatLng>(MaterialPageRoute(builder: (context) => const MapScreen()));
    if (pickedLocation == null) {
      return;
    }

    _savePlace(pickedLocation.latitude, pickedLocation.longitude);
  }

  @override
  Widget build(BuildContext context) {
    Widget previewContent = Text(
      "No location chosen",
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );

    if (_pickedLocation != null) {
      previewContent = Image.network(
        locationImage,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

    if (_isGettingLocation) {
      previewContent = const CircularProgressIndicator();
    }

    return Column(
      children: [
        Container(
          height: 170,
          width: double.infinity,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(
              width: 1,
              color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
            ),
          ),
          child: previewContent,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: _getCurrentLocation,
              label: const Text("Get Current Location"),
              icon: Icon(Icons.location_on),
            ),
            TextButton.icon(
              onPressed: _selectOnMap,
              label: const Text("Select on Map"),
              icon: Icon(Icons.map),
            ),
          ],
        ),
      ],
    );
  }
}

/* # Google Cloud & Firebase — Flutter Developer Notes

---

## 1. Firebase Console vs Google Cloud Console

They are **exactly the same project** — just two different dashboards!

```
Google Cloud Project (your-app-name)
│
├── Firebase Console View       → simplified, mobile/web focused
│     ├── Firestore
│     ├── Auth
│     ├── Storage
│     └── Firebase specific features
│
└── Google Cloud Console View   → full control room
      ├── APIs & Services
      ├── Billing
      ├── Credentials/API Keys
      └── Cloud specific features
```

When you create a project in Firebase Console → it **automatically creates** the same project in Google Cloud Console.

- Firebase Console = frontend friendly view 🎨
- Google Cloud Console = full control room 🎛️
- Same project underneath = same billing, same APIs, same credentials ✅

---

## 2. API Key Concept

**One API key = access to your Google Cloud project**

Think of it like a **hotel key card**:
- The key card = your API key (proves you are a valid user)
- The hotel system = Google Cloud (decides what you can access)
- The rooms = individual APIs (Geocoding, Maps, Firebase etc.)

```
Google Cloud Project (flutter-chat-app)
│
├── APIs Enabled
│     ├── Geocoding API
│     ├── Maps Static API
│     ├── Firebase Auth
│     └── Firestore
│
└── One API Key → can access ALL enabled APIs above
```

**One key can call multiple APIs** as long as:
1. Those APIs are enabled on the project
2. Those APIs are in the key's API restrictions list

---

## 3. API Key Restrictions (Security)

Two types of restrictions:

**Application Restrictions** — WHO can use the key
- Android apps → restrict to package name + SHA-1 fingerprint
- iOS apps → restrict to bundle ID
- Websites → restrict to domain URLs
- IP addresses → restrict to server IPs

**API Restrictions** — WHAT the key can access
- Restrict key to only specific APIs (e.g. only Geocoding + Static Maps)
- Even if someone steals your key, they can only use those specific APIs

**Best practice for Flutter:**
- Android restricted key → for Google Maps Flutter SDK (map widget)
- API restricted key (no app restriction) → for HTTP calls from Dart code

---

## 4. Why HTTP calls need different restriction

When you call Geocoding API via `http.get()` in Dart:
- Google sees it as a plain HTTP request
- Android restriction won't work here (that's for native SDK calls only)
- Use API restriction instead (limit to specific APIs only)

---

## 5. Billing & Free Credits

- Google gives **$200 free credit every month** for Maps APIs
- Geocoding API costs ~$5 per 1000 requests
- To exceed $200 = need 40,000+ requests/month (practically impossible for student projects)
- Free trial ≠ Pay As You Go account
- After free trial expires → must upgrade to Pay As You Go to enable APIs
- Upgrading doesn't mean immediate charges → $200 free credit applies first

**Always set a budget alert:**
- Billing → Budgets & Alerts → Create Budget → set ₹1 limit
- Get email instantly if anything is ever charged

---

## 6. Why APIs Stop Working After Free Trial

```
Free Trial Active (2 months ago)
└── All APIs automatically work
      └── No billing setup needed
      └── Google lets everything run on trial credits

Free Trial Expired (now)
└── APIs need explicit enabling + active billing
      └── Without billing = REQUEST_DENIED
      └── Must manually enable each API in Library
      └── Must upgrade to Pay As You Go
```

---

## 7. What Google Cloud Offers for Flutter Apps

### Authentication & Database (Firebase)
| Service | Use |
|---|---|
| Firebase Auth | Google/Email/Phone login |
| Firestore | Real time database |
| Firebase Storage | Store images, videos, files |
| Firebase Hosting | Host your web app |

### Maps & Location
| Service | Use |
|---|---|
| Geocoding API | Coordinates → address (reverse geocoding) |
| Maps Static API | Map preview images |
| Maps SDK | Interactive maps in app |
| Places API | Search nearby restaurants, shops etc |
| Directions API | Navigation, routes |
| Distance Matrix | Travel time between points |

### AI & Machine Learning
| Service | Use |
|---|---|
| Vision AI | Detect objects, OCR, face detection |
| Natural Language API | Sentiment analysis, text classification |
| Translation API | Translate text to any language |
| Speech to Text | Voice → text |
| Text to Speech | Text → voice |
| Vertex AI | Build your own AI models |
| Gemini API | Use Google's LLM in your app |

### Notifications & Analytics
| Service | Use |
|---|---|
| Firebase Cloud Messaging | Push notifications |
| Firebase Analytics | Track user behavior |
| Firebase Crashlytics | Track app crashes |
| Firebase Remote Config | Change app behavior without update |

### Backend & Infrastructure
| Service | Use |
|---|---|
| Cloud Functions | Run backend code without a server |
| Cloud Run | Deploy Python/Node backend |
| Cloud Storage | Store large files cheaply |

---

## 8. Modern Production Flutter App Stack

```
Flutter App
│
├── Firebase Auth          (login)
├── Firestore              (database)
├── Firebase Storage       (images/files)
├── Firebase Cloud Messaging (push notifications)
├── Google Maps SDK        (maps)
├── Places API             (location search)
├── Gemini API             (AI features)
└── Cloud Functions        (backend logic)
```

All under ONE Google Cloud project → ONE billing account → manage everything from one console.

---

## 9. GitHub Safety Checklist for API Keys

- [ ] Restrict key to specific APIs only
- [ ] For Android: add package name + SHA-1 fingerprint restriction
- [ ] Store key in `local.properties` (never in Dart code for production)
- [ ] Add `local.properties` to `.gitignore`
- [ ] Search codebase before pushing: `grep -r "AIzaSy" .`
- [ ] Set ₹1 billing alert in Google Cloud Console
- [ ] Never commit `google-services.json` with sensitive data publicly

---

## 10. Next Things to Learn

1. **Firebase Cloud Messaging** → push notifications (very in demand)
2. **Gemini API** → add AI features to Flutter apps
3. **Cloud Functions** → backend without a server
4. **Firebase Crashlytics** → professional crash reporting

---

*One project. One key. Infinite possibilities.* 🚀*/

