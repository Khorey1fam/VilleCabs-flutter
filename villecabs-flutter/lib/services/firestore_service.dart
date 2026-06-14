import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/booking_model.dart';
import '../models/driver_model.dart';
class FirestoreService {
  final _db=FirebaseFirestore.instance;
  final _st=FirebaseStorage.instance;
  Future<void> createCustomerProfile(String uid,{required String name,required String phone,required String email})=>
      _db.collection('customers').doc(uid).set({'name':name,'phone':phone,'email':email,'role':'customer','createdAt':FieldValue.serverTimestamp()});
  Future<void> createDriverApplication(String uid,Map<String,dynamic> data)=>
      _db.collection('drivers').doc(uid).set({...data,'status':'pending','role':'driver','createdAt':FieldValue.serverTimestamp()});
  Future<String> uploadDriverDoc(String uid,String type,File file) async {
    final r=_st.ref('drivers/$uid/$type');
    await r.putFile(file);
    final url=await r.getDownloadURL();
    await _db.collection('drivers').doc(uid).update({'docs.$type':url});
    return url;
  }
  Future<List<DriverModel>> getPendingDrivers() async {
    final s=await _db.collection('drivers').where('status',isEqualTo:'pending').get();
    return s.docs.map(DriverModel.fromFirestore).toList();
  }
  Future<void> approveDriver(String uid)=>
      _db.collection('drivers').doc(uid).update({'status':'approved','approvedAt':FieldValue.serverTimestamp()});
  Future<void> rejectDriver(String uid,{String reason=''})=>
      _db.collection('drivers').doc(uid).update({'status':'rejected','rejectionReason':reason,'rejectedAt':FieldValue.serverTimestamp()});
  Future<String> createBooking(Map<String,dynamic> data) async {
    final r=_db.collection('bookings').doc();
    await r.set({...data,'status':'searching','createdAt':FieldValue.serverTimestamp()});
    return r.id;
  }
  Stream<BookingModel> watchBooking(String id)=>
      _db.collection('bookings').doc(id).snapshots().map(BookingModel.fromFirestore);
  Stream<List<BookingModel>> watchAvailableBookings()=>
      _db.collection('bookings').where('status',isEqualTo:'searching')
         .orderBy('createdAt',descending:true).snapshots()
         .map((s)=>s.docs.map(BookingModel.fromFirestore).toList());
  Future<void> acceptBooking(String id,String driverId)=>
      _db.collection('bookings').doc(id).update({'driverId':driverId,'status':'active','acceptedAt':FieldValue.serverTimestamp()});
  Future<void> completeBooking(String id)=>
      _db.collection('bookings').doc(id).update({'status':'completed','completedAt':FieldValue.serverTimestamp()});
}
