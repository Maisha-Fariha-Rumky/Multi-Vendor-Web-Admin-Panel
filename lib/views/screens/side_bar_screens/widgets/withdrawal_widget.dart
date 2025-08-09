import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class WithdrawalWidget extends StatelessWidget {
  const WithdrawalWidget({super.key});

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
    final Stream<QuerySnapshot> _withdrawsStream =
    FirebaseFirestore.instance.collection('withdrawal').snapshots();
    final FirebaseFirestore _firestore = FirebaseFirestore.instance;
    return StreamBuilder<QuerySnapshot>(
      stream: _withdrawsStream,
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
                    Text(
                      vendorUserData['Name'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  vendorData(
                    3,
                    Text(
                      vendorUserData['Amount'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  vendorData(
                    2,
                    Text(
                      vendorUserData['BankNam'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  vendorData(
                    2,
                    Text(
                      vendorUserData['BankAccountName'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  vendorData(
                    1,
                    Text(
                      vendorUserData['Mobile'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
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
