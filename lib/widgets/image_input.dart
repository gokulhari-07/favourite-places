import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImageInput extends StatefulWidget {
  const ImageInput({super.key, required this.onPickImage});

  final void Function(File image) onPickImage;

  @override
  State<ImageInput> createState() {
    return _ImageInputState();
  }
}

class _ImageInputState extends State<ImageInput> {

  File? _selectedImage; //to get File type, importing dart io package above
  
  void _takePicture() async { //since .pickImage holds future 
    final imagePicker=ImagePicker(); //key string has been added in info.plist file for ios. 
    final pickedImage = await imagePicker.pickImage(source: ImageSource.camera, maxWidth:600);

    if(pickedImage==null){ //this is the case when user took camera option and he dint click picture and came back. WHile hovering pickedImage, u can see ? which means it can be null also.
      return; 
    }
    
    setState(() {
      _selectedImage=File(pickedImage.path); //pickedImage is of type XFile, so its not compatible with _selectedImage having type File. FOr that we instatiated with File
    });
    
    widget.onPickImage(_selectedImage!);
  }

  @override
  Widget build(BuildContext context) {
    Widget content= TextButton.icon(
        onPressed: _takePicture,
        label: Text("Take picture"),
        icon: const Icon(Icons.camera),
      );

      if(_selectedImage!=null){
        content=
        GestureDetector( //allows us to listen all kinds of gestures on the child widget.
          onTap:_takePicture,
          child: Image.file(_selectedImage!, fit:BoxFit.cover, width:double.infinity, height:double.infinity)); //.file constructor allows us to show image n its expecting a file of type File which u can see while hovering and here we are the file which is _selectedImage
      }

    return Container(
      decoration: BoxDecoration(
        border:Border.all(width:1, color:Theme.of(context).colorScheme.primary.withOpacity(0.2))
      ),
      height: 250,
      width: double.infinity,
      alignment: Alignment.center,
      child: content,
    );
  }
}
