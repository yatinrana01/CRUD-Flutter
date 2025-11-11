import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreServices {
  // get collection from firebase
  final CollectionReference notes = FirebaseFirestore.instance.collection(
    'notes',
  );

  // Create a new note
  Future<void> addnote(String note) {
    return notes.add({'note': note, 'time': Timestamp.now()});
  }

  // Read note
  Stream<QuerySnapshot> getNoteStream() {
    final NoteStream = notes.orderBy('timestamp', descending: true).snapshots();
    return NoteStream;
  }

  // update note

  // delete note
}
