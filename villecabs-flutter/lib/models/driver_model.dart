import 'package:cloud_firestore/cloud_firestore.dart';
enum DriverStatus { pending, approved, rejected }
class DriverModel {
  final String id,name,trn,dob,phone,email,vehicleMake,vehicleModel,licensePlate;
  final DriverStatus status; final Map<String,String> docs;
  final double rating; final int totalTrips;
  const DriverModel({required this.id,required this.name,required this.trn,required this.dob,
    required this.phone,required this.email,required this.vehicleMake,required this.vehicleModel,
    required this.licensePlate,required this.status,required this.docs,this.rating=5.0,this.totalTrips=0});
  factory DriverModel.fromFirestore(DocumentSnapshot doc){
    final d=doc.data() as Map<String,dynamic>;
    return DriverModel(id:doc.id,name:d['name']??'',trn:d['trn']??'',dob:d['dob']??'',
      phone:d['phone']??'',email:d['email']??'',vehicleMake:d['vehicleMake']??'',
      vehicleModel:d['vehicleModel']??'',licensePlate:d['licensePlate']??'',
      status:DriverStatus.values.firstWhere((s)=>s.name==d['status'],orElse:()=>DriverStatus.pending),
      docs:Map<String,String>.from(d['docs']??{}),
      rating:(d['rating'] as num?)?.toDouble()??5.0,totalTrips:(d['totalTrips'] as num?)?.toInt()??0);
  }
}
