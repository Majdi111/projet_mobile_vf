import 'package:flutter/material.dart';
import '../controllers/service_controller.dart';
import '../controllers/auth_controller.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddServicePage extends StatefulWidget {
  const AddServicePage({super.key});

  @override
  State<AddServicePage> createState() => _AddServicePageState();
}

class _AddServicePageState extends State<AddServicePage>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final ServiceController _serviceController = ServiceController();
  final AuthController _authController = AuthController();

  final TextEditingController serviceNameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController durationController = TextEditingController();

  String selectedCategory = 'Hair';
  final List<Map<String, dynamic>> categories = [
    {'name': 'Hair', 'icon': Icons.content_cut},
    {'name': 'Skin Care', 'icon': Icons.spa},
    {'name': 'Makeup', 'icon': Icons.brush},
    {'name': 'Nails', 'icon': Icons.back_hand},
    {'name': 'Massage', 'icon': Icons.self_improvement},
    {'name': 'Waxing', 'icon': Icons.auto_fix_high},
  ];

  bool isLoading = false;
  int _currentStep = 0;
  String? _errorMessage;

  // Theme colors
  static const Color primaryColor = Color(0xFF064e3b);
  static const Color secondaryColor = Color(0xFF065f46);
  static const Color tertiaryColor = Color(0xFF047857);
  static const Color accentColor = Color(0xFF059669);

  // Animation controllers
  late AnimationController _contentAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final List<Map<String, dynamic>> _steps = [
    {
      'icon': Icons.info_outline_rounded,
      'title': 'Details',
      'subtitle': 'Name & description'
    },
    {
      'icon': Icons.category_rounded,
      'title': 'Category',
      'subtitle': 'Select category'
    },
    {
      'icon': Icons.monetization_on_rounded,
      'title': 'Pricing',
      'subtitle': 'Price & duration'
    },
  ];

  @override
  void initState() {
    super.initState();
    _contentAnimationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _contentAnimationController, curve: Curves.easeOutCubic),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0.05, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _contentAnimationController, curve: Curves.easeOutCubic));

    _contentAnimationController.forward();
  }

  @override
  void dispose() {
    serviceNameController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    durationController.dispose();
    _contentAnimationController.dispose();
    super.dispose();
  }

  void _animateToStep(int step) {
    _contentAnimationController.reset();
    setState(() => _currentStep = step);
    _contentAnimationController.forward();
  }

  void _nextStep() {
    if (_currentStep < _steps.length - 1) {
      // Validate current step before proceeding
      if (_currentStep == 0) {
        if (serviceNameController.text.trim().isEmpty) {
          _showError('Please enter a service name');
          return;
        }
        if (descriptionController.text.trim().isEmpty) {
          _showError('Please enter a description');
          return;
        }
      }
      _animateToStep(_currentStep + 1);
    } else {
      _handleAddService();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      _animateToStep(_currentStep - 1);
    } else {
      Navigator.pop(context);
    }
  }

  void _showError(String message) {
    setState(() {
      _errorMessage = message;
    });
    // Clear error after 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _errorMessage = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        children: [
          // Modern Header with Step Indicators
          _buildHeader(),

          // Step Content
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: _buildStepContent(),
              ),
            ),
          ),

          // Error Message Display
          if (_errorMessage != null)
            _buildErrorAlert(),
          
          // Bottom Navigation Buttons
          _buildBottomNavigation(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primaryColor,
            secondaryColor,
            tertiaryColor,
            accentColor,
          ],
          stops: [0.0, 0.3, 0.6, 1.0],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            children: [
              // App Bar Row
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Create New Service',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 24),

              // Horizontal Step Indicators
              _buildHorizontalStepIndicators(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHorizontalStepIndicators() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: List.generate(_steps.length * 2 - 1, (index) {
        if (index.isOdd) {
          // Connector line
          final stepIndex = index ~/ 2;
          final isCompleted = stepIndex < _currentStep;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeOutCubic,
                height: isCompleted ? 3 : 2,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2),
                  gradient: isCompleted
                      ? const LinearGradient(
                          colors: [Colors.white, Colors.white70],
                        )
                      : null,
                  color: isCompleted ? null : Colors.white.withOpacity(0.2),
                  boxShadow: isCompleted
                      ? [
                          BoxShadow(
                            color: Colors.white.withOpacity(0.3),
                            blurRadius: 4,
                            spreadRadius: 0,
                          ),
                        ]
                      : null,
                ),
              ),
            ),
          );
        } else {
          // Step indicator
          final stepIndex = index ~/ 2;
          return _buildStepIndicator(stepIndex);
        }
      }),
    );
  }

  Widget _buildStepIndicator(int index) {
    final isActive = index == _currentStep;
    final isCompleted = index < _currentStep;
    final step = _steps[index];

    return GestureDetector(
      onTap: () {
        if (index < _currentStep) {
          _animateToStep(index);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        transform: isActive
            ? (Matrix4.identity()..scale(1.0))
            : (Matrix4.identity()..scale(0.9)),
        transformAlignment: Alignment.center,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutCubic,
              width: isActive ? 52 : 40,
              height: isActive ? 52 : 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive
                    ? Colors.white
                    : isCompleted
                        ? Colors.white.withOpacity(0.9)
                        : Colors.white.withOpacity(0.12),
                border: Border.all(
                  color: isActive
                      ? Colors.white.withOpacity(0.6)
                      : isCompleted
                          ? Colors.white.withOpacity(0.25)
                          : Colors.white.withOpacity(0.15),
                  width: isActive ? 2.5 : 1.5,
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: Colors.white.withOpacity(0.4),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ]
                    : isCompleted
                        ? [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.2),
                              blurRadius: 6,
                              spreadRadius: 0,
                            ),
                          ]
                        : null,
              ),
              child: Icon(
                isCompleted ? Icons.check_rounded : step['icon'],
                color: isActive || isCompleted ? primaryColor : Colors.white,
                size: isActive ? 24 : 18,
              ),
            ),
            const SizedBox(height: 8),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 400),
              style: TextStyle(
                fontSize: isActive ? 12 : 10,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                color: isActive
                    ? Colors.white
                    : isCompleted
                        ? Colors.white.withOpacity(0.9)
                        : Colors.white.withOpacity(0.5),
                letterSpacing: 0.2,
              ),
              child: Text(step['title']),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _getStepWidget(),
        ),
      ),
    );
  }

  Widget _getStepWidget() {
    switch (_currentStep) {
      case 0:
        return _buildDetailsStep();
      case 1:
        return _buildCategoryStep();
      case 2:
        return _buildPricingStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildDetailsStep() {
    return Column(
      key: const ValueKey('details'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildStepHeader(
          'Service Details',
          'Enter the name and description of your service',
          Icons.edit_note_rounded,
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: _buildSectionCard(
            children: [
              _buildTextField(
                controller: serviceNameController,
                label: 'Service Name',
                hint: 'Enter your service name',
                icon: Icons.content_cut,
                iconColor: primaryColor,
              ),
              const SizedBox(height: 24),
              _buildTextField(
                controller: descriptionController,
                label: 'Description',
                hint: 'Describe your service in detail...',
                icon: Icons.description,
                iconColor: Colors.purple,
                maxLines: 4,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryStep() {
    return Column(
      key: const ValueKey('category'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          'Select Category',
          'Choose the category that best fits your service',
          Icons.category_rounded,
        ),
        const SizedBox(height: 24),
        _buildSectionCard(
          children: [
            _buildCategorySelector(),
          ],
        ),
      ],
    );
  }

  Widget _buildPricingStep() {
    return Column(
      key: const ValueKey('pricing'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStepHeader(
          'Pricing & Duration',
          'Set the price and estimated duration',
          Icons.monetization_on_rounded,
        ),
        const SizedBox(height: 24),
        _buildSectionCard(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: priceController,
                    label: 'Price',
                    hint: '0.00',
                    icon: Icons.attach_money,
                    iconColor: Colors.green,
                    keyboardType: TextInputType.number,
                    suffix: 'TND',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    controller: durationController,
                    label: 'Duration',
                    hint: '30',
                    icon: Icons.timer,
                    iconColor: Colors.teal,
                    keyboardType: TextInputType.number,
                    suffix: 'min',
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Summary Card
        _buildSummaryCard(),
      ],
    );
  }

  Widget _buildStepHeader(String title, String subtitle, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primaryColor.withOpacity(0.1),
            accentColor.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: primaryColor.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: primaryColor,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withOpacity(0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: Colors.grey[200]!,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 24,
            spreadRadius: 2,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primaryColor,
            accentColor,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.summarize_rounded,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Text(
                'Service Summary',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _buildSummaryRow(
              'Service Name', serviceNameController.text.isEmpty ? '-' : serviceNameController.text),
          _buildSummaryRow('Category', selectedCategory),
          _buildSummaryRow(
              'Price', priceController.text.isEmpty ? '-' : '${priceController.text} TND'),
          _buildSummaryRow(
              'Duration', durationController.text.isEmpty ? '-' : '${durationController.text} min'),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required Color iconColor,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? suffix,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Colors.grey[600],
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400], fontSize: 15),
          prefixIcon: Container(
            margin: const EdgeInsets.all(12),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: iconColor.withOpacity(0.2),
                width: 1.5,
              ),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          suffixText: suffix,
          suffixStyle: const TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: Colors.grey[200]!, width: 2),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: Colors.grey[200]!, width: 2),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: primaryColor, width: 2.5),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Center(
      child: Wrap(
        spacing: 14,
        runSpacing: 14,
        alignment: WrapAlignment.center,
        runAlignment: WrapAlignment.center,
        children: categories.map((category) {
          final isSelected = selectedCategory == category['name'];
          return GestureDetector(
            onTap: () => setState(() => selectedCategory = category['name']),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          primaryColor,
                          accentColor,
                        ],
                      )
                    : null,
                color: isSelected ? null : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? Colors.white.withOpacity(0.3)
                      : Colors.grey[300]!,
                  width: 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: isSelected
                        ? primaryColor.withOpacity(0.4)
                        : Colors.grey.withOpacity(0.15),
                    blurRadius: isSelected ? 18 : 10,
                    spreadRadius: isSelected ? 2 : 0,
                    offset: const Offset(0, 6),
                  ),
                  if (!isSelected)
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.08),
                      blurRadius: 8,
                      spreadRadius: 0,
                      offset: const Offset(0, 2),
                    ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white.withOpacity(0.25)
                          : primaryColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isSelected
                            ? Colors.white.withOpacity(0.4)
                            : primaryColor.withOpacity(0.2),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      category['icon'],
                      size: 22,
                      color: isSelected ? Colors.white : primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    category['name'],
                    style: TextStyle(
                      fontSize: 16,
                      color: isSelected ? Colors.white : primaryColor,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildErrorAlert() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFff6b6b).withOpacity(0.95),
              Color(0xFFee5a52).withOpacity(0.95),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Color(0xFFff6b6b).withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.info_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Required Field',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white.withOpacity(0.9),
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _errorMessage ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _errorMessage = null;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    final isLastStep = _currentStep == _steps.length - 1;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Back Button
            Expanded(
              flex: 1,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[300]!, width: 1.5),
                ),
                child: TextButton(
                  onPressed: _previousStep,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    _currentStep == 0 ? 'Cancel' : 'Back',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Next/Submit Button
            Expanded(
              flex: 2,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: const LinearGradient(
                    colors: [primaryColor, accentColor],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: primaryColor.withOpacity(0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: isLoading ? null : _nextStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              isLastStep ? 'Create Service' : 'Continue',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Icon(
                              isLastStep
                                  ? Icons.check_circle_rounded
                                  : Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleAddService() async {
    // Validate pricing step
    if (priceController.text.trim().isEmpty) {
      _showError('Please enter a price');
      return;
    }
    if (double.tryParse(priceController.text.trim()) == null) {
      _showError('Please enter a valid price');
      return;
    }
    if (durationController.text.trim().isEmpty) {
      _showError('Please enter a duration');
      return;
    }
    if (int.tryParse(durationController.text.trim()) == null) {
      _showError('Please enter a valid duration');
      return;
    }

    setState(() => isLoading = true);

    final user = _authController.getCurrentUser();
    if (user == null) {
      setState(() => isLoading = false);
      _showError('Please sign in');
      return;
    }

    // Get provider name
    final providerDoc = await FirebaseFirestore.instance
        .collection('providers')
        .doc(user.uid)
        .get();
    final providerName = providerDoc.data()?['full_name'] ?? 'Provider';

    final result = await _serviceController.addService(
      providerId: user.uid,
      providerName: providerName,
      serviceName: serviceNameController.text.trim(),
      description: descriptionController.text.trim(),
      price: double.parse(priceController.text.trim()),
      duration: int.parse(durationController.text.trim()),
      category: selectedCategory,
    );

    setState(() => isLoading = false);

    if (result['success']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: const [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Text('Service added successfully!'),
            ],
          ),
          backgroundColor: primaryColor,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      Navigator.pop(context);
    } else {
      _showError('Error: ${result['error']}');
    }
  }
}
