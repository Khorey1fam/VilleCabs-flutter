import 'dart:math';
const double manchesterLat = 18.0416;
const double manchesterLng = -77.5036;
enum VehicleType { villeRide, villeXL, villeMoto }
class VehicleConfig {
  final String id, name;
  final int baseFare, perKmRate, perMinuteWait, capacity;
  const VehicleConfig({required this.id,required this.name,required this.baseFare,required this.perKmRate,required this.perMinuteWait,required this.capacity});
}
const Map<VehicleType,VehicleConfig> vehicleConfigs = {
  VehicleType.villeRide: VehicleConfig(id:'standard',name:'VilleRide',baseFare:300,perKmRate:55,perMinuteWait:10,capacity:4),
  VehicleType.villeXL:   VehicleConfig(id:'xl',      name:'VilleXL',  baseFare:400,perKmRate:98,perMinuteWait:15,capacity:6),
  VehicleType.villeMoto: VehicleConfig(id:'moto',    name:'VilleMoto',baseFare:200,perKmRate:37,perMinuteWait:8, capacity:1),
};
const double platformFeePercent = 15.0;
class FareBreakdown {
  final String vehicleName;
  final int baseFare,distanceCost,waitCost,subtotal,surgeCost,totalFare,platformFee,driverEarnings,waitMinutes;
  final double surgeMultiplier,distanceKm;
  const FareBreakdown({required this.vehicleName,required this.baseFare,required this.distanceCost,
    required this.waitCost,required this.subtotal,required this.surgeCost,required this.surgeMultiplier,
    required this.totalFare,required this.platformFee,required this.driverEarnings,required this.distanceKm,required this.waitMinutes});
  String get formattedTotal => formatJMD(totalFare);
  String get formattedDriver => formatJMD(driverEarnings);
}
FareBreakdown calculateFare({required VehicleType vehicleType,required double distanceKm,int waitMinutes=0,double surgeMultiplier=1.0}) {
  final v=vehicleConfigs[vehicleType]!;
  final dc=(distanceKm*v.perKmRate).round();
  final wc=waitMinutes*v.perMinuteWait;
  final sub=v.baseFare+dc+wc;
  final sc=(sub*(surgeMultiplier-1)).round();
  final tot=(sub*surgeMultiplier).round();
  final pf=(tot*platformFeePercent/100).round();
  return FareBreakdown(vehicleName:v.name,baseFare:v.baseFare,distanceCost:dc,waitCost:wc,subtotal:sub,
    surgeCost:sc,surgeMultiplier:surgeMultiplier,totalFare:tot,platformFee:pf,driverEarnings:tot-pf,distanceKm:distanceKm,waitMinutes:waitMinutes);
}
List<FareBreakdown> allFares(double km,{double surge=1.0}) =>
    VehicleType.values.map((t)=>calculateFare(vehicleType:t,distanceKm:km,surgeMultiplier:surge)).toList();
String formatJMD(int a) => 'J\$${a.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),(m)=>'${m[1]},')}';
double haversineKm(double a,double b,double c,double d){
  const R=6371.0;
  final dLat=(c-a)*pi/180,dLng=(d-b)*pi/180;
  final x=sin(dLat/2)*sin(dLat/2)+cos(a*pi/180)*cos(c*pi/180)*sin(dLng/2)*sin(dLng/2);
  return R*2*atan2(sqrt(x),sqrt(1-x));
}
