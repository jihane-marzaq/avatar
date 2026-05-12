// import 'package:flutter/material.dart';
// import 'package:supabase_flutter/supabase_flutter.dart';

// void main() async  {
//   WidgetsFlutterBinding.ensureInitialized();

//   await Supabase.initialize(
//     url: "https://mgintjgmdrdjpmjgeyta.supabase.co",
//     anonKey: 'sb_publishable_lKXnR9tQxL0Up3Vb8b3pZg_TL3IX5FN',
//   );

//   runApp(MaterialApp(home: Home())); }

// class Home extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('my first app'),
//         centerTitle: true,
//         backgroundColor: const Color.fromARGB(255, 182, 255, 23),
//       ),
//       body: Column(
//         children: <Widget>[
//           Container(
//             padding: EdgeInsets.all(30.0),
//             color: Colors.cyan,
//             child: Text('one'),
//           ),
//           Expanded(
//             child: Container(
//               padding: EdgeInsets.all(20.0),
//               color: Colors.cyan,
//               child: Text('two'),
//             ),
//           ),
//           Row(children: [Text('text 1'), Text('text 2')]),
//           Container(
//             padding: EdgeInsets.all(10.0),
//             color: Colors.cyan,
//             child: Text('three'),
//           ),
//         ],
//       ),
//       //  Row(
//       //   mainAxisAlignment: MainAxisAlignment.end,
//       //   crossAxisAlignment: CrossAxisAlignment.center,
//       //   children: <Widget>[
//       //     Text('hello jiji '),
//       //     TextButton(
//       //       onPressed: () {},
//       //       child: Text('click me'),
//       //       style: TextButton.styleFrom(backgroundColor: Colors.amberAccent),
//       //     ),
//       //     Container(
//       //       color: Colors.amberAccent,
//       //       padding: EdgeInsets.all(20.0),
//       //       margin: EdgeInsets.all(20.0),
//       //       child: Text('it\'s a container '),
//       //     ),
//       //   ],
//       // ),
//       //Padding(padding: EdgeInsets.all(40.0), child: Text('welcome babe')),

//       //   Container(
//       //   padding: EdgeInsets.fromLTRB(20.0, 20.9, 24, 30.0),
//       //   margin: EdgeInsets.all(20.0),
//       //   color: Colors.amberAccent,
//       //   child: Text('hello jiji'),
//       // ),
//       // Center(
//       //   child: //Icon(Icons.airport_shuttle, color: Colors.lightBlue, size: 50.0 ),
//       //   ElevatedButton.icon(
//       //     onPressed: () {},
//       //     icon: Icon(Icons.mail_outline),
//       //     label: Text('fatime zahra elmoufarrad'),
//       //     style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
//       //   ),
//       // child: IconButton(
//       //   onPressed: () {},
//       //   icon: Icon(Icons.mail_outline),
//       //   color: Colors.amber,
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {},
//         child: Text('click   '),
//       ),
//     );
//   }
// }

// class Test extends StatefulWidget {

//   @override
//   State<Test> createState() => _TestState();
// }

// class _TestState extends State<Test> {
// int conunter = 1;

//   @override
//   Widget build(BuildContext context) {
//     return const Placeholder();
//   }
// }

import 'package:flutter/material.dart';
import 'package:flutter_application_1/pages/login_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_application_1/screens/notifs/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://mgintjgmdrdjpmjgeyta.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1naW50amdtZHJkanBtamdleXRhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzU3NjA0NDQsImV4cCI6MjA5MTMzNjQ0NH0.I3dRB98Fw7xsSkgNPW226GGKxOXnLKN_SmlZoVuyYPw',
  );
  await NotificationService().initialize();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: LoginPage());
  }
}
