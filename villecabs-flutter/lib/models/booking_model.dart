import 'package:cloud_firestore/cloud_firestore.dart';
enum BookingStatus { searching, active, completed, cancelled }
class LocationPoint {
  final double lat,lng; final String address;
  const LocationPoint({required this.lat,required this.lng,required this.address});
  Map<String,dynamic> toMap()=>{'lat':lat,'lng':lng,'address':address};
  factory LocationPoint.fromMap(Map<String,dynamic> m)=>LocationPoint(lat:(m['lat'] as num).toDouble(),lng:(m['lng'] as num).toDouble(),address:m['address']??'');
}
class BookingModel {
  final String id,customerId,customerName,vehicleType; final String? driverId;
  final LocationPoint pickup,dropoff; final int fare; final double distanceKm;
  final BookingStatus status; final DateTime createdAt;
  const BookingModel({required this.id,required this.customerId,required this.customerName,
    required this.pickup,required this.dropoff,required this.vehicleType,required this.fare,
    required this.distanceKm,required this.status,this.driverId,required this.createdAt});
  factory BookingModel.fromFirestore(DocumentSnapshot doc){
    final d=doc.data() as Map<String,dynamic>;
    return BookingModel(id:doc.id,customerId:d['customerId']??'',customerName:d['customerName']??'',
      pickup:LocationPoint.fromMap(d['pickup']),dropoff:LocationPoint.fromMap(d['dropoff']),
      vehicleType:d['vehicleType']??'villeRide',fare:(d['fare'] as num).toInt(),
      distanceKm:(d['distanceKm'] as num).toDouble(),
      status:BookingStatus.values.firstWhere((s)=>s.name==d['status'],orElse:()=>BookingStatus.searching),
      driverId:d['driverId'],createdAt:(d['createdAt'] as Timestamp).toDate());
  }
}
