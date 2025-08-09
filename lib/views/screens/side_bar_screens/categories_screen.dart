
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:maisha_multi_web_admin/views/screens/side_bar_screens/widgets/category_widget.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CategoriesScreen extends StatefulWidget {
  static const String routeName = '\CategoriesScreen' ;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final SupabaseClient supabase = Supabase.instance.client;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  dynamic _image;

  String? fileName;

  late String categoryName;

  _pickImage()async{
    FilePickerResult? result = await FilePicker.platform.pickFiles(
        allowMultiple: false, type: FileType.image);

    if(result!=null){
      setState(() {
        _image = result.files.first.bytes;

        fileName = result.files.first.name;
      });
    }
  }

  Future<String?> uploadCategoryBannersToSupabase(_image) async {
    try {
      final storageResponse = await supabase.storage
          .from('bucket1')
          .uploadBinary('CategoryImage/$fileName', _image);

      if (storageResponse.isEmpty) {
        print("Upload failed");
        return null;
      }

      final String publicURL = supabase.storage
          .from('bucket1')
          .getPublicUrl('CategoryImage/$fileName');

      return publicURL;
    } catch (e) {
      print('Upload error: $e');
      return null;
    }
  }

  Future<void> uploadCategory(_image) async {
    EasyLoading.show();
    String? imageUrl = await uploadCategoryBannersToSupabase(_image);
    if (imageUrl != null) {
      await _firestore.collection('Categories').doc(fileName).set({
        'image': imageUrl,
        'CategoryName': categoryName,
      }).whenComplete(() {
        EasyLoading.dismiss();
        setState(() {
          _image = null;
          _formKey.currentState!.reset();
        });
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            Container(
              alignment: Alignment.topLeft,
              padding: const EdgeInsets.all(10),
              child: const Text(
                'Category',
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
                          child: Text('Category',),
                        ),
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.yellow.shade900),
                        onPressed: () {
                          _pickImage();
                        },
                        child: Text('Upload Image'),),
                    ],
                  ),
                ),
                Flexible(
                  child: SizedBox(
                    width: 180,
                    child: TextFormField(
                      onChanged: (value) {
                        categoryName = value ;
                      },
                      validator: (value) {
                        if(value!.isEmpty) {
                          return 'Please Category Name Must Not Be Empty';
                        }else {
                          return null;
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Enter Category Name',
                        hintText: 'Enter Category Name',
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 30,),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.yellow.shade900),
                  onPressed: () {
                    uploadCategory(_image);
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
                child: Text('Categories',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            CategoryWidget(),
          ],
        ),
      ),
    );
  }
}
