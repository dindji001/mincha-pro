// // Page principale des biens
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:minchapro/utils/navigation_service.dart';

// import '../../../viewModels/propertyImmobilier/propertyImmobilierViewModel.dart';
// import 'ajouterPropertyPage.dart';
// import 'detailPropertyImmobilerPage.dart';
// import 'registerPropertyImmobilier.dart';

// class PropertyPage extends StatefulWidget {
//   @override
//   _PropertyPageState createState() => _PropertyPageState();
// }

// class _PropertyPageState extends State<PropertyPage>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;
//   final PropertyViewModel _propertyViewModel = Get.put(PropertyViewModel());

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 4, vsync: this);
//     _propertyViewModel.loadProperties;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Mes Biens"),
//         bottom: TabBar(
//           controller: _tabController,
//           tabs: [
//             Tab(icon: Icon(Icons.apartment), text: "Appartements"),
//             Tab(icon: Icon(Icons.house), text: "Maisons"),
//             Tab(icon: Icon(Icons.landscape), text: "Terrains"),
//             Tab(
//               icon: Icon(Icons.storefront),
//               text: "Magasins",
//             ),
//           ],
//         ),
//       ),
//       body: TabBarView(
//         controller: _tabController,
//         children: [
//           _buildBiensList("Appartement"),
//           _buildBiensList("Maison"),
//           _buildBiensList("Terrain"),
//           _buildBiensList("Magasin"),
//         ],
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () {
//           // Redirige vers la page d'ajout de bien
//           Navigator.push(
//             context,
//             MaterialPageRoute(builder: (context) => RegisterBienPage()),
//           );
//         },
//         child: Icon(Icons.add),
//       ),
//     );
//   }

//   Widget _buildBiensList(String typeBien) {
//     return Obx(() {
//       final biensFiltres = _propertyViewModel.filterBiensByType(typeBien);

//       if (biensFiltres.isEmpty) {
//         return Center(
//           child: Text(
//             "Aucun bien trouvé pour le type $typeBien.",
//             style: TextStyle(
//                 fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey),
//           ),
//         );
//       }

//       return ListView.builder(
//         itemCount: biensFiltres.length,
//         itemBuilder: (context, index) {
//           final bien = biensFiltres[index];

//           // Couleurs pour chaque état
//           final Map<String, Color> statusColors = {
//             "Disponible": Colors.green,
//             "Loué": Colors.red,
//             "En attente": Colors.orange,
//           };

//           return Card(
//             margin: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//             elevation: 6,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Image du bien
//                 ClipRRect(
//                   borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
//                   child: Stack(
//                     children: [
//                       Image.network(
//                         bien.imageUrl,
//                         height: 180,
//                         width: double.infinity,
//                         fit: BoxFit.cover,
//                       ),
//                       Positioned(
//                         top: 8,
//                         right: 8,
//                         child: Container(
//                           padding:
//                               EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                           decoration: BoxDecoration(
//                             color: Colors.black.withOpacity(0.6),
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Row(
//                             children: [
//                               Icon(Icons.visibility,
//                                   color: Colors.white, size: 16),
//                               SizedBox(width: 4),
//                               Text(
//                                 '124 vues',
//                                 // "${bien.vues} vues", // Nombre de vues
//                                 style: TextStyle(
//                                     color: Colors.white, fontSize: 12),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // Titre du bien
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Expanded(
//                             child: Text(
//                               bien.titre,
//                               style: TextStyle(
//                                 fontSize: 18,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.black87,
//                               ),
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ),
//                           // Badge pour le statut
//                           Container(
//                             padding: EdgeInsets.symmetric(
//                                 horizontal: 12, vertical: 6),
//                             decoration: BoxDecoration(
//                               color: statusColors[bien.statut] ?? Colors.grey,
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: Text(
//                               bien.statut,
//                               style: TextStyle(
//                                 color: Colors.white,
//                                 fontWeight: FontWeight.bold,
//                                 fontSize: 12,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 8),
//                       // Adresse et date d’ajout
//                       Row(
//                         children: [
//                           Icon(Icons.location_on, size: 16, color: Colors.grey),
//                           SizedBox(width: 4),
//                           Expanded(
//                             child: Text(
//                               bien.adresse,
//                               style:
//                                   TextStyle(color: Colors.grey, fontSize: 14),
//                               maxLines: 1,
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 4),
//                       // Date d'ajout
//                       Text(
//                         "Ajouté le ${bien.dateAjout.toLocal().toIso8601String().split('T')[0]}", // Format : YYYY-MM-DD
//                         style: TextStyle(
//                             color: Colors.grey[600],
//                             fontSize: 12,
//                             fontStyle: FontStyle.italic),
//                       ),
//                       SizedBox(height: 12),
//                       // Bouton Voir les détails
//                       ElevatedButton(
//                         onPressed: () {
//                           route(context, BienDetailsPage(bien: bien,));
//                         },
//                         child: Text("Voir les détails"),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: Theme.of(context).primaryColor,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       );
//     });
//   }
// }
