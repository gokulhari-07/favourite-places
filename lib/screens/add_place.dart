import 'dart:io';

import 'package:favourite_places_12/models/place.dart';
import 'package:favourite_places_12/providers/user_places.dart';
import 'package:favourite_places_12/widgets/image_input.dart';
import 'package:favourite_places_12/widgets/location_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddPlaceScreen extends ConsumerStatefulWidget {
  const AddPlaceScreen({super.key});

  @override
  ConsumerState<AddPlaceScreen> createState() {
    return _AddPlaceScreenState();
  }
}

class _AddPlaceScreenState extends ConsumerState<AddPlaceScreen>{
   final _titleController=TextEditingController();
   File? _selectedImage;
   PlaceLocation? _selectedLocation;

   void _savePlace(){
    final enteredText=_titleController.text;

    if(enteredText.isEmpty||_selectedImage==null||_selectedLocation==null){
      return ;
    }
    ref.read(userPlacesProvider.notifier).addPlace(enteredText, _selectedImage!, _selectedLocation!);
    Navigator.of(context).pop();
   }
   
   @override
   void dispose(){
    _titleController.dispose(); //we must dispose the controller which we used like this as a part app optimization and storage cleaning
    super.dispose();
   }

   @override
   Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title:const Text("Add new place"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(decoration: const InputDecoration(
              labelText:"Title",
            ),
            controller: _titleController,
            style:TextStyle(color:Theme.of(context).colorScheme.onSurface)
            ),
            const SizedBox(height:10),
            ImageInput(
              onPickImage: (image) {
              _selectedImage=image;
            },),
            const SizedBox(height:10),
            LocationInput(onSelectLocation:(location) {
              _selectedLocation=location;
            } ,),
            const SizedBox(height:16),
            ElevatedButton.icon(onPressed:_savePlace , label: const Text("Add Place"), icon:const Icon(Icons.add) )
          ],
        ),
      )
    );
   }
}



//=======================Task done by self===========================
// import 'package:favourite_places_12/models/place.dart';
// import 'package:favourite_places_12/providers/places_provider.dart';
// import 'package:favourite_places_12/screens/places.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class AddPlace extends ConsumerWidget {
//   AddPlace({super.key});

//   var _enteredPlaceName = "";
//   final _formKey = GlobalKey<FormState>();

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Add new Place")),
//       body: Padding(
//         padding: const EdgeInsets.all(10.0),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               TextFormField(
//                 decoration: InputDecoration(label: Text("Title")),
//                 validator: (value) {
//                   //if the validator returns a non string other than null, its considered as invalid
//                   if (value == null || value.trim().isEmpty) {
//                     return "Enter a value";
//                   }
//                   return null;
//                 },
//                 onSaved: (newValue) => _enteredPlaceName = newValue!,
//               ),
//               SizedBox(height: 10),
//               ElevatedButton.icon(
//                 onPressed: () {
//                   if (_formKey.currentState!.validate()) {
//                     _formKey.currentState!.save();
//                     ref
//                         .read(placesProvider.notifier)
//                         .savePlace(Place(title: _enteredPlaceName));
//                     Navigator.of(context).pop();
//                   }
//                 },
//                 label: Text("Add Place"),
//                 icon: Icon(Icons.add),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }



//============before adding riverpod provider==============
// import 'package:favourite_places_12/models/places.dart';
// import 'package:flutter/material.dart';

// class NewItem extends StatelessWidget {
//   NewItem({super.key});

//   var _enteredPlaceName = "";
//   final _formKey = GlobalKey<FormState>();

//    void _savePlace(BuildContext context) {
//     if (_formKey.currentState!.validate()) {
//       _formKey.currentState!.save();
//       Navigator.of(context).pop(Places(placeName: _enteredPlaceName));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("Add new Place")),
//       body: Padding(
//         padding: const EdgeInsets.all(10.0),
//         child: Form(
//           key: _formKey,
//           child: Column(
//             children: [
//               TextFormField(
//                 decoration: InputDecoration(label: Text("Title")),
//                 validator: (value) { //if the validator returns a non string other than null, its considered as invalid 
//                   if (value == null||value.trim().isEmpty) {
//                     return "Enter a value";
//                   }
//                   return null;
//                 },
//                 onSaved: (newValue) => _enteredPlaceName = newValue!,
//               ),
//               SizedBox(height: 10),
//               ElevatedButton.icon(
//                 onPressed: () {
//                   _savePlace(context);
//                 },
//                 label: Text("Add Place"),
//                 icon: Icon(Icons.add),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
