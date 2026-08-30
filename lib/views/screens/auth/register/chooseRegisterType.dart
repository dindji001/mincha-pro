import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:minchapro/utils/appTheme.dart';
import 'package:minchapro/utils/navigation_service.dart';
import 'package:minchapro/viewModels/register/registerViewModel.dart';
import 'package:minchapro/views/screens/auth/register/registerBaileur.dart';

import 'registerAgentImmobilier.dart';

class ChooseRegisterType extends StatelessWidget {
  const ChooseRegisterType({super.key});

  @override
  Widget build(BuildContext context) {
    final RegisterViewModels controller = Get.put(RegisterViewModels());

    return Scaffold(
      appBar: AppBar(forceMaterialTransparency: true),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: 50),
              // Titre de la page
              Text(
                "Créer un compte",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.color.secondaryColor,
                ),
              ),
              SizedBox(height: 10),
              Text(
                "Choisissez votre type d'utilisateur",
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 40),
              // Liste des types d'utilisateurs
              Expanded(
                child: ListView.builder(
                  itemCount: controller.userTypes.length,
                  itemBuilder: (context, index) {
                    final userType = controller.userTypes[index];
                    return GestureDetector(
                      onTap: () {
                        controller.selectedUserType(userType);
                      },
                      child: Obx(() {
                        // Observe selectedUserType to highlight selected type
                        final isSelected =
                            controller.selectedUserType.value == userType;

                        return Container(
                          margin: EdgeInsets.only(bottom: 16),
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color:
                                isSelected
                                    ? userType.color.withOpacity(0.2)
                                    : userType.color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color:
                                  isSelected
                                      ? userType.color
                                      : Colors.grey[300]!,
                              width: isSelected ? 3 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                height: 60,
                                width: 60,
                                decoration: BoxDecoration(
                                  color: userType.color.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  userType.icon,
                                  size: 30,
                                  color: userType.color,
                                ),
                              ),
                              SizedBox(width: 20),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    userType.title,
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.black,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  // Responsive description text
                                  SizedBox(
                                    width:
                                        MediaQuery.of(context).size.width -
                                        200, // Ensure text doesn't overflow
                                    child: Text(
                                      userType.description,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey[700],
                                      ),
                                      softWrap: true,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
              SizedBox(height: 20),
              // Texte au bas de la page
              Text(
                "© 2024 Mon App Immobilier. Tous droits réservés.",
                style: TextStyle(fontSize: 12, color: Colors.grey[500]),
              ),
              SizedBox(height: 10),
            ],
          ),
        ),
      ),
      // Floating Action Button that appears after selecting a user type
      floatingActionButton: Obx(() {
        return controller.selectedUserType.value != null
            ? FloatingActionButton(
              onPressed: () {
                controller.selectedUserType.value?.title == "Agent Immobilier"
                    ? routeAnimation(
                      context,
                      RegisterAgentImmobilier(
                        typeUser:
                            (controller.selectedUserType.value?.title)
                                .toString(),
                      ),
                    )
                    : routeAnimation(
                      context,
                      RegisterBaileur(
                        typeUser:
                            (controller.selectedUserType.value?.title)
                                .toString(),
                      ),
                    );
                print(
                  "Proceed to registration for ${controller.selectedUserType.value?.title}",
                );
              },
              backgroundColor: AppTheme.color.primaryColor,
              child: Icon(Icons.arrow_forward),
            )
            : SizedBox(); // Empty space if no user type is selected
      }),
    );
  }
}
