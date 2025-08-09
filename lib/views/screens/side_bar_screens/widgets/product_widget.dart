import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProductWidget extends StatelessWidget {
  const ProductWidget({super.key});

  Widget vendorData(int? flex, Widget widget) {
    return Expanded(
      flex: flex!,
      child: Padding(
        padding: const EdgeInsets.all(3.0),
        child: Container(
          decoration: BoxDecoration(border: Border.all(color: Colors.grey)),
          child: Padding(padding: const EdgeInsets.all(8.0), child: widget),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Stream<QuerySnapshot> _productsStream =
    FirebaseFirestore.instance.collection('products').snapshots();
    final FirebaseFirestore _firestore = FirebaseFirestore.instance;
    return StreamBuilder<QuerySnapshot>(
      stream: _productsStream,
      builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (snapshot.hasError) {
          return Text('Something went wrong');
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Text("Loading");
        }

        return ListView.builder(
          shrinkWrap: true,
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final vendorUserData = snapshot.data!.docs[index];
            return Container(
              child: Row(
                children: [
                  vendorData(
                    1,
                    Container(
                      height: 50,
                      width: 50,
                      child: Image.network(vendorUserData['imageUrl'][0]),
                    ),
                  ),
                  vendorData(
                    3,
                    Text(
                      vendorUserData['productName'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  vendorData(
                    2,
                    Text(
                      vendorUserData['productPrice'].toStringAsFixed(2),
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  vendorData(
                    2,
                    Text(
                      vendorUserData['quantity'].toString(),
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  vendorData(
                    1,
                    vendorUserData['approved'] == false
                        ? ElevatedButton(
                      onPressed: () async {
                        await _firestore
                            .collection('products')
                            .doc(vendorUserData['productId'])
                            .update({'approved': true});
                      },
                      child: Text('Approved'),
                    )
                        : ElevatedButton(
                      onPressed: () async {
                        await _firestore
                            .collection('products')
                            .doc(vendorUserData['productId'])
                            .update({'approved': false});
                      },
                      child: Text('Rejected'),
                    ),
                  ),
                  vendorData(
                    1,
                    ElevatedButton(onPressed: () {}, child: Text('View More')),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
