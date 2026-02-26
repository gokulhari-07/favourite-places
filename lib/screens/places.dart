import 'package:favourite_places_12/models/place.dart';
import 'package:favourite_places_12/providers/user_places.dart';
import 'package:favourite_places_12/screens/add_place.dart';
import 'package:favourite_places_12/widgets/places_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PlacesScreen extends ConsumerStatefulWidget {
  const PlacesScreen({super.key});

  @override
  ConsumerState<PlacesScreen> createState() {
    return _PlacesScreenState();
  }
}

class _PlacesScreenState extends ConsumerState<PlacesScreen> {
  late Future<void> _placesFuture;

  @override
  void initState() {
    super.initState();
    _placesFuture = ref.read(userPlacesProvider.notifier).loadPlaces();
  }

  void _removePlace(Place place) {
    ref.read(userPlacesProvider.notifier).removePlace(place.id);
  }

  @override
  Widget build(BuildContext context) {
    final userPlaces = ref.watch(userPlacesProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text("Your Places"),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (context) => AddPlaceScreen()));
            },
            icon: Icon(Icons.add),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: FutureBuilder(
          //FutureBuilder is a built-in widget that takes a future and then will build a certain widget tree once that future resolved.
          future: _placesFuture,
          builder: (context, snapshot) =>
              snapshot.connectionState == ConnectionState.waiting
              ? const Center(child: CircularProgressIndicator())
              : PlacesList(
                  places: userPlaces,
                  onRemovePlace: _removePlace,
                ), //snapshot gives the info about current state of the future
        ),
      ),
    );
  }
}

//===================Task done by self=====================
// import 'package:favourite_places_12/models/place.dart';
// import 'package:favourite_places_12/providers/places_provider.dart';
// import 'package:favourite_places_12/screens/add_place.dart';
// import 'package:favourite_places_12/screens/places_detail.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class PlacesScreen extends ConsumerStatefulWidget {
//   const PlacesScreen({super.key});

//   @override
//   ConsumerState<PlacesScreen> createState() => _PlacesScreenState();
// }

// class _PlacesScreenState extends ConsumerState<PlacesScreen> {

//   List<Place> addedItems = [];

//   void _addItem(BuildContext context) {
//     Navigator.of(
//       context,
//     ).push(MaterialPageRoute(builder: (context) => AddPlace()));
//   }

//   @override
//   Widget build(BuildContext context) {
//     addedItems=ref.watch(placesProvider);
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Your Places"),
//         actions: [
//           IconButton(
//             onPressed: () {
//               _addItem(context);
//             },
//             icon: Icon(Icons.add),
//           ),
//         ],
//       ),
//       body:
//       addedItems.isEmpty?Center(child: Text("No items added yet.")) : ListView.builder(
//         itemCount: addedItems.length,
//         itemBuilder: (context, index) {
//           return Padding(
//             padding: const EdgeInsets.all(10.0),
//             child: ListTile(
//               title: Text(
//                 addedItems[index].title,
//                 style: TextStyle(color: Colors.white, fontSize: 16),
//               ),
//               onTap:() {
//                 Navigator.of(context).push(MaterialPageRoute(builder: (context) => FavouriteDetails(placeName: addedItems[index].title),));
//               },
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

//================without adding provider concept================
// import 'package:favourite_places_12/models/places.dart';
// import 'package:favourite_places_12/widgets/favourite_details.dart';
// import 'package:favourite_places_12/widgets/new_item.dart';
// import 'package:flutter/material.dart';

// List<Places> addedItems = [];

// class FavouriteList extends StatefulWidget {
//   const FavouriteList({super.key});

//   @override
//   State<FavouriteList> createState() => _FavouriteListState();
// }

// class _FavouriteListState extends State<FavouriteList> {

//   void _addItem(BuildContext context) async {
//     final newPlace = await Navigator.of(
//       context,
//     ).push<Places>(MaterialPageRoute(builder: (context) => NewItem()));
//     if (newPlace == null) {
//       return;
//     }
//     setState(() {
//       addedItems.add(newPlace);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Your Places"),
//         actions: [
//           IconButton(
//             onPressed: () {
//               _addItem(context);
//             },
//             icon: Icon(Icons.add),
//           ),
//         ],
//       ),
//       body: addedItems.isEmpty?Center(child: Text("No items added yet.")) : ListView.builder(
//         itemCount: addedItems.length,
//         itemBuilder: (context, index) {
//           return Padding(
//             padding: const EdgeInsets.all(10.0),
//             child: ListTile(
//               title: Text(
//                 addedItems[index].placeName,
//                 style: TextStyle(color: Colors.white, fontSize: 16),
//               ),
//               onTap:() {
//                 Navigator.of(context).push(MaterialPageRoute(builder: (context) => FavouriteDetails(placeName: addedItems[index].placeName),));
//               },
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
