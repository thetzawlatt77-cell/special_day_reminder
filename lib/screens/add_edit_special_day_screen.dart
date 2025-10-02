import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../controllers/special_day_controller.dart';
import '../models/special_day.dart';
import '../models/color_theme.dart';
import '../widgets/reusable_text.dart';
import '../widgets/banner_ad_widget.dart';
import '../widgets/color_picker_widget.dart';
import '../services/ad_service.dart';

class AddEditSpecialDayScreen extends StatefulWidget {
  final SpecialDay? specialDay;

  const AddEditSpecialDayScreen({super.key, this.specialDay});

  @override
  State<AddEditSpecialDayScreen> createState() => _AddEditSpecialDayScreenState();
}

class _AddEditSpecialDayScreenState extends State<AddEditSpecialDayScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _personNameController = TextEditingController();
  final _notesController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now();
  bool _isRecurring = true;
  bool _isEditing = false;
  SpecialDayCategory _selectedCategory = SpecialDayCategory.birthday;
  ColorTheme _selectedColorTheme = ColorTheme.predefinedThemes.first;

  @override
  void initState() {
    super.initState();
    _isEditing = widget.specialDay != null;
    
    if (_isEditing) {
      _titleController.text = widget.specialDay!.title;
      _personNameController.text = widget.specialDay!.personName;
      _notesController.text = widget.specialDay!.notes ?? '';
      _selectedDate = widget.specialDay!.date;
      _isRecurring = widget.specialDay!.isRecurring;
      _selectedCategory = widget.specialDay!.category;
      _selectedColorTheme = widget.specialDay!.colorTheme;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _personNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SpecialDayController>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: isDark ? [
              const Color(0xFF121212), // Dark background
              const Color(0xFF1E1E1E), // Slightly lighter dark
              const Color(0xFF2D2D2D), // Even lighter dark
            ] : [
              const Color(0xFFF8F9FF), // Very light purple
              const Color(0xFFF0F2FF), // Light blue-purple
              const Color(0xFFE8EBFF), // Slightly darker purple
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: Column(
          children: [
            // Enhanced App Bar
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFB39DDB), // Light lavender
                    Color(0xFFE1BEE7), // Very light purple
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color(0xFFB39DDB).withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: AppBar(
                title: ReusableText.heading3(
                  _isEditing ? 'Edit Special Day' : 'Add Special Day',
                  color: Colors.white,
                ),
                backgroundColor: Colors.transparent,
                elevation: 0,
                centerTitle: true,
                actions: [
                  if (_isEditing)
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.white),
                      onPressed: () => _showDeleteDialog(controller),
                      tooltip: 'Delete',
                    ),
                ],
              ),
            ),
            // Main Content
            Expanded(
              child: Obx(() {
                if (controller.isSaving.value) {
                  return Center(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.pink.withOpacity(isDark ? 0.3 : 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: const CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFB39DDB)),
                      ),
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                // Category selection
                _buildCategoryField(),

                const SizedBox(height: 16),

                // Title field
                _buildInputField(
                  controller: _titleController,
                  label: 'Title',
                  hint: 'e.g., Birthday, Anniversary, Graduation',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                  enabled: _selectedCategory == SpecialDayCategory.custom,
                ),

                const SizedBox(height: 16),

                // Person name field
                _buildInputField(
                  controller: _personNameController,
                  label: 'Person Name',
                  hint: 'e.g., John, Mom, Sarah',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a person name';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Date selection
                _buildDateField(),

                const SizedBox(height: 16),

                // Recurring toggle
                _buildRecurringToggle(),

                const SizedBox(height: 16),

                // Notes field
                _buildInputField(
                  controller: _notesController,
                  label: 'Notes (Optional)',
                  hint: 'Add any additional notes...',
                  maxLines: 3,
                ),

                const SizedBox(height: 16),

                // Color theme selection
                ColorPickerWidget(
                  selectedTheme: _selectedColorTheme,
                  onThemeSelected: (theme) {
                    setState(() {
                      _selectedColorTheme = theme;
                    });
                  },
                ),

                const SizedBox(height: 32),

                        // Save button
                        Container(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFFB39DDB),
                                Color(0xFFE1BEE7),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.pink.withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: () => _saveSpecialDay(controller),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: ReusableText.button(
                              _isEditing ? 'Update Special Day' : 'Add Special Day',
                              color: Colors.white,
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Cancel button
                        OutlinedButton(
                          onPressed: () => Get.back(),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            side: const BorderSide(color: Color(0xFFB39DDB), width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: ReusableText.button(
                            'Cancel',
                            color: const Color(0xFFB39DDB),
                          ),
                        ),
                        if (AdService.isInitialized)
                          Container(
                            margin: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.pink.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: BannerAdWidget(
                                adUnitId: AdService.getBannerAdUnitId(),
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              );

            // Banner Ad at the bottom


              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? Function(String?)? validator,
    int maxLines = 1,
    bool enabled = true,
  }) {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReusableText.bodyMedium(
              label,
              fontWeight: FontWeight.w600,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: controller,
              validator: validator,
              maxLines: maxLines,
              enabled: enabled,
              decoration: InputDecoration(
                hintText: hint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: enabled ? (isDark ? const Color(0xFF2D2D2D) : Colors.white) : (isDark ? const Color(0xFF1E1E1E) : Colors.grey[100]),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDateField() {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReusableText.bodyMedium(
              'Date',
              fontWeight: FontWeight.w600,
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: _selectDate,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: isDark ? Colors.grey[600]! : Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(8),
                  color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 20),
                    const SizedBox(width: 12),
                    ReusableText.bodyMedium(
                      DateFormat('MMMM dd, yyyy').format(_selectedDate),
                    ),
                    const Spacer(),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRecurringToggle() {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF2D2D2D) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isDark ? Colors.grey[600]! : Colors.grey[300]!),
          ),
          child: Row(
            children: [
              const Icon(Icons.repeat, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ReusableText.bodyMedium(
                      'Recurring Event',
                      fontWeight: FontWeight.w600,
                    ),
                    ReusableText.caption(
                      'This event repeats every year',
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ],
                ),
              ),
              Switch(
                value: _isRecurring,
                onChanged: (value) {
                  setState(() {
                    _isRecurring = value;
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCategoryField() {
    return Builder(
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReusableText.bodyMedium(
              'Category',
              fontWeight: FontWeight.w600,
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<SpecialDayCategory>(
              value: _selectedCategory,
              decoration: InputDecoration(
                hintText: 'Select category',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: isDark ? const Color(0xFF2D2D2D) : Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              items: SpecialDayCategory.values.map((category) {
                return DropdownMenuItem<SpecialDayCategory>(
                  value: category,
                  child: Text(_getCategoryDisplayName(category)),
                );
              }).toList(),
              onChanged: (SpecialDayCategory? newValue) {
                if (newValue != null) {
                  setState(() {
                    _selectedCategory = newValue;
                    // Auto-fill title based on category
                    _titleController.text = _getCategoryDisplayName(_selectedCategory);
                  });
                }
              },
            ),
          ],
        );
      },
    );
  }

  String _getCategoryDisplayName(SpecialDayCategory category) {
    switch (category) {
      case SpecialDayCategory.birthday:
        return 'Birthday';
      case SpecialDayCategory.anniversary:
        return 'Anniversary';
      case SpecialDayCategory.graduation:
        return 'Graduation';
      case SpecialDayCategory.custom:
        return 'Custom';
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveSpecialDay(SpecialDayController controller) {
    if (_formKey.currentState!.validate()) {
      final specialDay = SpecialDay(
        id: _isEditing ? widget.specialDay!.id : DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        personName: _personNameController.text.trim(),
        date: _selectedDate,
        isRecurring: _isRecurring,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
        createdAt: _isEditing ? widget.specialDay!.createdAt : DateTime.now(),
        updatedAt: DateTime.now(),
        category: _selectedCategory,
        colorTheme: _selectedColorTheme,
      );

      controller.saveSpecialDay(specialDay);
      Get.back();
    }
  }

  void _showDeleteDialog(SpecialDayController controller) {
    Get.dialog(
      AlertDialog(
        title: ReusableText.heading3('Delete Special Day'),
        content: ReusableText.bodyMedium(
          'Are you sure you want to delete this special day? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: ReusableText.bodyMedium('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Get.back();
              controller.deleteSpecialDay(widget.specialDay!.id);
              Get.back();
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
