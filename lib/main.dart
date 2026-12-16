import 'dart:math' as math;
import 'package:adhan/adhan.dart';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const IslamicApp());

const green = Color(0xFF075E46);
const gold = Color(0xFFD6AE55);

class IslamicApp extends StatelessWidget {
  const IslamicApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Akram Islamic 1122',
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: green), useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF7F8F4), appBarTheme: const AppBarTheme(backgroundColor: green, foregroundColor: Colors.white)),
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState() => _HomePageState();
}
class _HomePageState extends State<HomePage> {
  int tab = 0;
  @override Widget build(BuildContext context) {
    final pages = [const Dashboard(), const PrayerPage(), const QiblaPage(), const TasbeehPage(), const MorePage()];
    return Scaffold(body: pages[tab], bottomNavigationBar: NavigationBar(
      selectedIndex: tab, onDestinationSelected: (v)=>setState(()=>tab=v),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label:'Home'),
        NavigationDestination(icon: Icon(Icons.access_time), label:'Prayer'),
        NavigationDestination(icon: Icon(Icons.explore_outlined), label:'Qibla'),
        NavigationDestination(icon: Icon(Icons.fingerprint), label:'Tasbeeh'),
        NavigationDestination(icon: Icon(Icons.grid_view), label:'More'),
      ]));
  }
}

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});
  @override Widget build(BuildContext context) => SafeArea(child: ListView(padding: const EdgeInsets.all(18), children: [
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors:[green,Color(0xFF138365)]), borderRadius: BorderRadius.circular(24)),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
        Text('السلام علیکم', style: TextStyle(color:gold,fontSize:22,fontWeight:FontWeight.bold)),
        SizedBox(height:8), Text('Your daily companion for worship',style:TextStyle(color:Colors.white,fontSize:17)),
        SizedBox(height:18), Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',style:TextStyle(color:Colors.white,fontSize:22)),
      ])),
    const SizedBox(height:20), const Text('Quick access',style:TextStyle(fontSize:20,fontWeight:FontWeight.bold)),
    const SizedBox(height:12),
    GridView.count(shrinkWrap:true, physics:const NeverScrollableScrollPhysics(), crossAxisCount:2, mainAxisSpacing:12,crossAxisSpacing:12, childAspectRatio:1.35,
      children: const [
        QuickCard(icon:Icons.access_time,title:'Prayer Times',subtitle:'Daily salah schedule'),
        QuickCard(icon:Icons.explore,title:'Qibla Finder',subtitle:'Find direction'),
        QuickCard(icon:Icons.fingerprint,title:'Digital Tasbeeh',subtitle:'Count your dhikr'),
        QuickCard(icon:Icons.menu_book,title:'Daily Duas',subtitle:'Selected supplications'),
      ]),
    const SizedBox(height:20), const Text('Today’s reminder',style:TextStyle(fontWeight:FontWeight.bold,fontSize:18)),
    const Card(child:Padding(padding:EdgeInsets.all(16),child:Text('اَسْتَغْفِرُ اللّٰهَ\\nSeek forgiveness and remember Allah throughout your day.',style:TextStyle(fontSize:17)))),
  ]));
}
class QuickCard extends StatelessWidget {
 final IconData icon; final String title,subtitle;
 const QuickCard({super.key,required this.icon,required this.title,required this.subtitle});
 @override Widget build(BuildContext context)=>Card(child:Padding(padding:const EdgeInsets.all(14),child:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,color:green,size:30),const SizedBox(height:8),Text(title,style:const TextStyle(fontWeight:FontWeight.bold)),Text(subtitle,style:const TextStyle(color:Colors.black54,fontSize:12))])));
}

class PrayerPage extends StatefulWidget { const PrayerPage({super.key}); @override State<PrayerPage> createState()=>_PrayerPageState(); }
class _PrayerPageState extends State<PrayerPage> {
 Position? position; String status='Finding your location…'; Map<String,String> times={};
 @override void initState(){super.initState(); load();}
 Future<void> load() async {
  try {
   if(!await Geolocator.isLocationServiceEnabled()) {setState(()=>status='Please turn on Location/GPS.');return;}
   var permission=await Geolocator.checkPermission();
   if(permission==LocationPermission.denied) permission=await Geolocator.requestPermission();
   if(permission==LocationPermission.denied || permission==LocationPermission.deniedForever){setState(()=>status='Location permission is required.');return;}
   final p=await Geolocator.getCurrentPosition();
   final coords=Coordinates(p.latitude,p.longitude);
   final params=CalculationMethod.karachi.getParameters();
   final prayer=PrayerTimes(coords,DateComponents.from(DateTime.now()),params);
   final f=DateFormat('h:mm a');
   setState(()=>{position=p,status='Prayer times calculated using Karachi method.',times={
    'Fajr':f.format(prayer.fajr),'Sunrise':f.format(prayer.sunrise),'Dhuhr':f.format(prayer.dhuhr),
    'Asr':f.format(prayer.asr),'Maghrib':f.format(prayer.maghrib),'Isha':f.format(prayer.isha)}});
  } catch(e){setState(()=>status='Could not calculate prayer times. Check GPS and try again.');}
 }
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Prayer Times')),body:ListView(padding:const EdgeInsets.all(16),children:[
  Text(DateFormat('EEEE, d MMMM yyyy').format(DateTime.now()),style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
  const SizedBox(height:8),Text(status,style:const TextStyle(color:Colors.black54)),
  const SizedBox(height:16),...['Fajr','Sunrise','Dhuhr','Asr','Maghrib','Isha'].map((n)=>Card(child:ListTile(leading:const Icon(Icons.mosque,color:green),title:Text(n),trailing:Text(times[n]??'--:--',style:const TextStyle(fontWeight:FontWeight.bold,fontSize:16))))),
  FilledButton.icon(onPressed:load,icon:const Icon(Icons.refresh),label:const Text('Refresh location & times')),
  const Text('Calculation: Muslim World League? No — Karachi method. Verify local mosque timetable for your area.',style:TextStyle(fontSize:12,color:Colors.black54))
 ]));
}

class QiblaPage extends StatefulWidget { const QiblaPage({super.key}); @override State<QiblaPage> createState()=>_QiblaPageState(); }
class _QiblaPageState extends State<QiblaPage> {
 Position? pos; double? bearing;
 @override void initState(){super.initState();locate();}
 Future<void> locate() async {try{var p=await Geolocator.requestPermission();if(p==LocationPermission.denied||p==LocationPermission.deniedForever)return;final v=await Geolocator.getCurrentPosition();const kaabaLat=21.4225,kaabaLon=39.8262;final lat1=v.latitude*math.pi/180,lat2=kaabaLat*math.pi/180,dl=(kaabaLon-v.longitude)*math.pi/180;final y=math.sin(dl),x=math.cos(lat1)*math.tan(lat2)-math.sin(lat1)*math.cos(dl);setState(()=>{pos=v,bearing=(math.atan2(y,x)*180/math.pi+360)%360});}catch(_){ }}
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Qibla Finder')),body:Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
  const Text('Face your device towards the Qibla',style:TextStyle(fontSize:17)),
  const SizedBox(height:26),
  StreamBuilder<CompassEvent>(stream:FlutterCompass.events,builder:(c,s){final heading=s.data?.heading;final angle=(bearing??0)-(heading??0);return Container(width:250,height:250,decoration:BoxDecoration(shape:BoxShape.circle,border:Border.all(color:gold,width:5),color:Colors.white),child:Transform.rotate(angle:angle*math.pi/180,child:const Icon(Icons.navigation,color:green,size:145)));}),
  const SizedBox(height:20),Text(bearing==null?'Allow location and compass access':'Qibla bearing: ${bearing!.toStringAsFixed(1)}°',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
  const Padding(padding:EdgeInsets.all(18),child:Text('Keep the phone flat and away from magnetic objects. Calibrate the compass if direction is unstable.',textAlign:TextAlign.center))
 ])));
}

class TasbeehPage extends StatefulWidget { const TasbeehPage({super.key}); @override State<TasbeehPage> createState()=>_TasbeehPageState(); }
class _TasbeehPageState extends State<TasbeehPage> {
 int count=0,target=100; String phrase='سُبْحَانَ اللّٰهِ';
 @override void initState(){super.initState();restore();}
 Future<void> restore() async {final p=await SharedPreferences.getInstance();setState(()=>count=p.getInt('tasbeeh_count')??0);}
 Future<void> save()=>SharedPreferences.getInstance().then((p)=>p.setInt('tasbeeh_count',count));
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Digital Tasbeeh')),body:Center(child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
  DropdownButton<String>(value:phrase,items:const ['سُبْحَانَ اللّٰهِ','اَلْحَمْدُ لِلّٰهِ','اللّٰهُ أَكْبَرُ','أَسْتَغْفِرُ اللّٰهَ'].map((s)=>DropdownMenuItem(value:s,child:Text(s))).toList(),onChanged:(s)=>setState(()=>phrase=s!)),
  const SizedBox(height:24),Text('$count',style:const TextStyle(fontSize:64,fontWeight:FontWeight.bold,color:green)),
  Text('Target: $target',style:const TextStyle(fontSize:16)),
  const SizedBox(height:24),FilledButton(onPressed:(){setState(()=>count++);save();},style:FilledButton.styleFrom(shape:const CircleBorder(),padding:const EdgeInsets.all(55),backgroundColor:green),child:const Icon(Icons.add,size:44)),
  TextButton.icon(onPressed:(){setState(()=>count=0);save();},icon:const Icon(Icons.refresh),label:const Text('Reset'))
 ])));
}

class MorePage extends StatelessWidget {
 const MorePage({super.key});
 static const duas=[
  ('صبح و شام','أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلّٰهِ','We have reached the morning and at this very time unto Allah belongs all sovereignty.'),
  ('کھانے سے پہلے','بِسْمِ اللّٰهِ','In the name of Allah.'),
  ('کھانے کے بعد','الْحَمْدُ لِلّٰهِ','All praise is for Allah.'),
  ('سفر کی دعا','سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَذَا','Glory to Him who has subjected this to us.'),
 ];
 @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('Islamic Library')),body:ListView(padding:const EdgeInsets.all(14),children:[
  const Text('Daily Duas',style:TextStyle(fontWeight:FontWeight.bold,fontSize:21)),
  ...duas.map((d)=>Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(d.$1,style:const TextStyle(fontWeight:FontWeight.bold)),const SizedBox(height:8),Text(d.$2,textDirection:TextDirection.rtl,style:const TextStyle(fontSize:23)),const SizedBox(height:8),Text(d.$3)])))),
  const Card(child:ListTile(leading:Icon(Icons.calendar_month,color:green),title:Text('Hijri Calendar'),subtitle:Text('Coming in the next development stage'))),
  const Card(child:ListTile(leading:Icon(Icons.menu_book,color:green),title:Text('Quran with translation'),subtitle:Text('Add a verified Quran text and licensed recitation source'))),
  const Card(child:ListTile(leading:Icon(Icons.stars,color:green),title:Text('99 Names of Allah'),subtitle:Text('Content module planned for next stage'))),
 ]));
}
