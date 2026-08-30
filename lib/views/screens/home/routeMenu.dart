// import 'package:flutter/material.dart';
// import '../../../utils/appTheme.dart';
// import '../../calendar/calendarPage.dart';
// import '../clients/clientPage.dart';
// import '../modelGallery/modelGalleryPage.dart';
// import '../settings/settingsPage.dart';
// import 'homeDashboardPage.dart';

// class RootApp extends StatefulWidget {
//   const RootApp({super.key});

//   @override
//   State<RootApp> createState() => _RootAppState();
// }

// class _RootAppState extends State<RootApp> {
//   int pageIndex = 0;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       bottomNavigationBar: getFooter(),
//       body: getBody(),
//     );
//   }

//   // Corps de la page qui affiche les pages en fonction de l'index sélectionné
//   Widget getBody() {
//     return IndexedStack(
//       index: pageIndex,
//       children: [
//         HomeDashboard(), // Tableau de bord
//         ClientsPage(), // Liste des clients
//         CalendarPage(), // Calendrier des échéances
//         ModelsGalleryPage(), // Galerie des modèles
//         SettingsPage() // Paramètres
//       ],
//     );
//   }

//   // Footer contenant le menu de navigation
//   Widget getFooter() {
//     List items = [
//       Icons.dashboard, // Tableau de bord
//       Icons.people, // Clients
//       Icons.calendar_today, // Calendrier
//       Icons.image_outlined, // Galerie des modèles
//       Icons.settings // Paramètres
//     ];

//     List itemsName = [
//       'Accueil',
//       'Clients',
//       'Calendrier',
//       'Galerie', 
//       'Paramètres'
//     ];

//     return Container(
//       width: MediaQuery.of(context).size.width,
//       height: 80,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(5),
//         color: AppTheme.color.whithColor,
//         boxShadow: const [
//           BoxShadow(
//             color: Color.fromARGB(255, 208, 172, 226),
//             blurRadius: 5,
//             spreadRadius: 1,
//             offset: Offset(4, 4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.only(top: 15),
//         child: Row(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           mainAxisAlignment: MainAxisAlignment.spaceAround,
//           children: List.generate(
//             items.length,
//             (index) {
//               return InkWell(
//                 onTap: () {
//                   setState(() {
//                     pageIndex = index;
//                   });
//                 },
//                 child: AnimatedContainer(
//                   duration: const Duration(milliseconds: 500),
//                   child: pageIndex == index
//                       ? Container(
//                           decoration: BoxDecoration(
//                             color: AppTheme.color.primaryColor,
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: Padding(
//                             padding: const EdgeInsets.all(12.0),
//                             child: Row(
//                               children: [
//                                 Icon(
//                                   items[index],
//                                   size: 25,
//                                   color: AppTheme.color.whithColor,
//                                 ),
//                                 const SizedBox(
//                                   width: 5,
//                                 ),
//                                 Text(
//                                   itemsName[index],
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.w600,
//                                     color: AppTheme.color.whithColor,
//                                   ),
//                                 )
//                               ],
//                             ),
//                           ),
//                         )
//                       : Icon(
//                           items[index],
//                           size: 25,
//                           color: AppTheme.color.primaryColor,
//                         ),
//                 ),
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }
// }
