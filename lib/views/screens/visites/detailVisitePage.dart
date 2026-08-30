import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:minchapro/models/visite/%20visiteModel.dart';
import 'package:minchapro/utils/appTheme.dart';

class VisiteDetailsPage extends StatelessWidget {
  final String visiteTitle = "Demande de visite - Appartement Moderne";
  final String dateVisite = "2024-12-20 14:30";
  final String bienTitre = "Appartement Moderne";
  final String bienAdresse = "12 Rue des Lilas, Paris";
  final String bienStatut = "Disponible";
  final String clientNom = "John Doe";
  final String clientEmail = "john.doe@example.com";
  final String clientTelephone = "+33 6 12 34 56 78";
  final String bienImageUrl = AppTheme.asset.maisonImage1;

  VisiteDetailsPage({super.key, required Visite visite});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Détails de la visite',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: Container(
        color: AppTheme.color.primaryColor.withOpacity(0.05),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageSection(),
                SizedBox(height: 20),
                _buildTitleSection(),
                SizedBox(height: 15),
                _buildDateSection(),
                Divider(thickness: 1, height: 30),
                _buildBienSection(),
                Divider(thickness: 1, height: 30),
                _buildClientSection(),
                SizedBox(height: 30),
                _buildProposeNewDateButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          Image.asset(
            bienImageUrl,
            height: 220,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
          Positioned(
            bottom: 15,
            left: 15,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.location_pin, color: Colors.redAccent, size: 16),
                  SizedBox(width: 5),
                  Text(
                    bienAdresse,
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    return Text(
      visiteTitle,
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: AppTheme.color.secondaryColor,
      ),
    );
  }

  Widget _buildDateSection() {
    return Row(
      children: [
        Icon(Icons.calendar_today, color: AppTheme.color.primaryColor, size: 22),
        SizedBox(width: 10),
        Text(
          "Date de visite :",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        Spacer(),
        Text(
          dateVisite,
          style: TextStyle(fontSize: 16, color: Colors.grey[700]),
        ),
      ],
    );
  }

  Widget _buildBienSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Informations sur le bien",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.color.secondaryColor,
          ),
        ),
        SizedBox(height: 10),
        Text(
          "Titre : $bienTitre",
          style: TextStyle(fontSize: 16, color: Colors.grey[800]),
        ),
        Text(
          "Statut : $bienStatut",
          style: TextStyle(
            fontSize: 16,
            color: Colors.green,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildClientSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Informations du client",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.color.secondaryColor,
          ),
        ),
        SizedBox(height: 10),
        _buildIconTextRow(FontAwesomeIcons.user, "Nom", clientNom),
        SizedBox(height: 10),
        _buildIconTextRow(FontAwesomeIcons.envelope, "Email", clientEmail),
        SizedBox(height: 10),
        _buildIconTextRow(FontAwesomeIcons.phone, "Téléphone", clientTelephone),
      ],
    );
  }

  Widget _buildIconTextRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.color.primaryColor, size: 20),
        SizedBox(width: 8),
        Text(
          "$label : ",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(fontSize: 16, color: Colors.grey[800]),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildProposeNewDateButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => _showNewDateDialog(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.color.primaryColor,
          padding: EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: Icon(Icons.schedule, color: Colors.white),
        label: Text(
          "Proposer une nouvelle date",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  void _showNewDateDialog(BuildContext context) {
    final TextEditingController dateController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            "Proposer une nouvelle date",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: dateController,
                decoration: InputDecoration(
                  labelText: "Nouvelle date",
                  prefixIcon: Icon(Icons.calendar_today, color: AppTheme.color.primaryColor),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                readOnly: true,
                onTap: () async {
                  DateTime? selectedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2101),
                  );
                  if (selectedDate != null) {
                    dateController.text =
                        "${selectedDate.year}-${selectedDate.month}-${selectedDate.day}";
                  }
                },
              ),
              SizedBox(height: 20),
        

              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.color.primaryColor,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    "Confirmer",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
