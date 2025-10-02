import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:special_day_reminder/screens/wish_generator_screen.dart';
import '../models/special_day.dart';
import 'reusable_text.dart';

class SpecialDayCard extends StatelessWidget {
  final SpecialDay specialDay;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const SpecialDayCard({
    super.key,
    required this.specialDay,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: specialDay.colorTheme.cardColor,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with title and actions
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ReusableText.heading3(
                              specialDay.categoryBottomText,
                              maxLines: 2,
                              color: specialDay.colorTheme.textColor,
                            ),
                          ],
                        ),
                        ReusableText.heading3(
                          specialDay.title,
                          color: specialDay.colorTheme.textColor,
                        ),
                        ReusableText.bodySmall(
                          specialDay.formattedDate,
                          color: specialDay.colorTheme.textColor.withOpacity(0.7),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, color: specialDay.colorTheme.textColor.withOpacity(0.7)),
                    onSelected: (value) {
                      switch (value) {
                        case 'edit':
                          onEdit?.call();
                          break;
                        case 'delete':
                          _showDeleteDialog(context);
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 20),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 20, color: Colors.red),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Descriptive message in the middle
              ReusableText.bodyMedium(
                specialDay.descriptiveMessage,
                color: specialDay.colorTheme.textColor.withOpacity(0.7),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 16),
              GestureDetector(
                onTap: (){
                  Get.to(()=>WishGeneratorScreen());
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10,vertical: 5),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: specialDay.colorTheme.wishButtonColor,
                    borderRadius: BorderRadius.circular(50)
                  ),
                  child:  ReusableText.bodyMedium(
                    textAlign: TextAlign.center,
                    "Send Wish",
                    color: specialDay.colorTheme.wishButtonTextColor,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              



            ],
          ),
        ),
      ),
    );
  }


  void _showDeleteDialog(BuildContext context) {
    Get.dialog(
      AlertDialog(
        title: ReusableText.heading3('Delete Special Day'),
        content: ReusableText.bodyMedium(
          'Are you sure you want to delete "${specialDay.title}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: ReusableText.bodyMedium('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              onDelete?.call();
            },
            child: ReusableText.bodyMedium(
              'Delete',
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }
}
