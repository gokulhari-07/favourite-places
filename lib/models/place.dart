import 'dart:io';

import 'package:uuid/uuid.dart';

const uuid = Uuid();

class Place {
  Place({
    required this.title,
    required this.image, 
    required this.location,
    String? id
    })
    : id = id??uuid //means either the id inside the constructor fn if value assigned for that or will assign the automatically generated from uuid 
          .v4(); // for this constructor, we cant give const because we are deriving a value dynamically for id using uuid

  final String id;
  final String title;
  final File image;
  final PlaceLocation location;
}

class PlaceLocation {
  const PlaceLocation({
    required this.latitude,
    required this.longitude,
    required this.address,
  });
  final double latitude;
  final double longitude;
  final String address;
}
