
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:maisha_multi_web_admin/views/screens/side_bar_screens/widgets/banner_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


class UploadBannersScreen extends StatefulWidget {
  static const String routeName = '\UploadBannersScreen';

  @override
  State<UploadBannersScreen> createState() => _UploadBannersScreenState();
}

class _UploadBannersScreenState extends State<UploadBannersScreen> {
 final FirebaseFirestore _firestore = FirebaseFirestore.instance;


  dynamic _image;

  String? fileName;
  pickImage()async{
    FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: false, type: FileType.image);

    if(result!=null){
      setState(() {
        _image = result.files.first.bytes;

        fileName = result.files.first.name;
      });
    }
  }

  final SupabaseClient supabase = Supabase.instance.client;


  Future<String?> uploadBannersToSupabase(_image) async {
    try {
      final storageResponse = await supabase.storage
          .from('bucket1')
          .uploadBinary('Banner/$fileName', _image);

      if (storageResponse.isEmpty) {
        print("Upload failed");
        return null;
      }

      final String publicURL = supabase.storage
          .from('bucket1')
          .getPublicUrl('Banner/$fileName');

     return publicURL;
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }

  Future<void> uploadToFirestore(_image) async {
    EasyLoading.show();
    String? imageUrl = await uploadBannersToSupabase(_image);
    if (imageUrl != null) {
      await _firestore.collection('banners').doc(fileName).set({
        'image': imageUrl,
      }).whenComplete(() {
        EasyLoading.dismiss();
      });
    }
  }



  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          Container(
            alignment: Alignment.topLeft,
            padding: const EdgeInsets.all(10),
            child: const Text(
              'Banners',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 36),
            ),
          ),
          Divider(color: Colors.grey),
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  children: [
                    Container(
                      height: 140,
                      width: 140,
                      decoration: BoxDecoration(
                          color: Colors.grey.shade500,
                        border: Border.all(color: Colors.grey.shade800),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: _image != null ? Image.memory(
                        _image,
                        fit: BoxFit.cover,
                      )
                          : Center(
                        child: Text('Banner',),
                      ),
                    ),
                    SizedBox(
                      height: 20,
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.yellow.shade900),
                      onPressed: () {
                        pickImage();
                      },
                      child: Text('Upload Image'),),
                  ],
                ),
              ),
              SizedBox(width: 30,),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.yellow.shade900),
                onPressed: () {
                  uploadToFirestore(_image);
                },
                child: Text('Save'),),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Divider(
              color: Colors.grey,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              alignment: Alignment.topLeft,
              child: Text('Banners',
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          BannerWidget(),
        ],
      ),
    );
  }
}

extension on String {
  get error => null;
}
