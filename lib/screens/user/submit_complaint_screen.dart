// ─── Submit Complaint Screen ───────────────────────────────────────────────────
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/auth_service.dart';
import '../../services/complaint_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';
import 'complaint_submitted_screen.dart';

class SubmitComplaintScreen extends StatefulWidget {
  const SubmitComplaintScreen({super.key});

  @override
  State<SubmitComplaintScreen> createState() => _SubmitComplaintScreenState();
}

class _SubmitComplaintScreenState extends State<SubmitComplaintScreen> {
  String? _selectedCategory;
  String _selectedPriority = AppConstants.priorityNormal;
  bool _isAnonymous = true;
  bool _isAgainstChairman = false;
  final _descCtrl = TextEditingController();
  File? _imageFile;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (picked != null) {
      setState(() => _imageFile = File(picked.path));
    }
  }

  Future<void> _submit() async {
    if (_selectedCategory == null) {
      _showSnack('Please select a complaint category', isError: true);
      return;
    }
    if (_descCtrl.text.trim().isEmpty) {
      _showSnack('Please describe your complaint', isError: true);
      return;
    }

    setState(() => _isSubmitting = true);

    final authService = context.read<AuthService>();
    final complaintService = context.read<ComplaintService>();
    final user = authService.currentUser;

    final trackingId = await complaintService.submitComplaint(
      userId: user?.uid ?? AppConstants.anonymousId,
      userName: user?.name,
      studentRegNo: user?.studentId,
      description: _descCtrl.text.trim(),
      category: _selectedCategory!,
      type: 'complaint',
      priority: _selectedPriority,
      isAnonymous: _isAnonymous,
      isAgainstChairman: _isAgainstChairman,
      imageFile: _imageFile,
    );

    setState(() => _isSubmitting = false);

    if (!mounted) return;

    if (trackingId != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ComplaintSubmittedScreen(
            trackingId: trackingId,
            type: 'complaint',
          ),
        ),
      );
    } else {
      _showSnack(
        'Failed to submit complaint. Please try again.',
        isError: true,
      );
    }
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: GoogleFonts.poppins()),
        backgroundColor: isError
            ? AppColors.redCard
            : const Color.fromARGB(255, 218, 22, 22),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: const AscmaAppBar(
        title: 'Submit Complaint',
        subtitle: 'Reviewed directly by University Super Admin',
        showMenu: false,
      ),
      body: LoadingOverlay(
        isLoading: _isSubmitting,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Category Header / Picker ────────────────────────────────────
              if (_selectedCategory == null) ...[
                CategoryGrid(
                  categories: AppConstants.complaintCategories,
                  headerTitle: 'Select Complaint Category',
                  headerColor: AppColors.redCard,
                  onSelected: (cat) => setState(() => _selectedCategory = cat),
                ),
              ] else ...[
                // ── Selected Category Header ────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 14,
                  ),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFFCDD2)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.campaign_rounded,
                              color: AppColors.redCard,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _selectedCategory!,
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                  color: AppColors.redCard,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => setState(() => _selectedCategory = null),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Direct Super Admin Review Banner ────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primaryBlue.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.verified_user_rounded,
                        color: AppColors.primaryBlue,
                        size: 22,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Your complaint will be reviewed by the Super Admin, who will evaluate and route it to the relevant department authority.',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: AppColors.primaryDark,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Description ─────────────────────────────────────────────
                Text(
                  'Complaint Description *',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFCFD8DC)),
                  ),
                  child: TextField(
                    controller: _descCtrl,
                    maxLines: 5,
                    maxLength: 500,
                    onChanged: (_) => setState(() {}),
                    style: GoogleFonts.poppins(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Provide detailed facts regarding the issue...',
                      hintStyle: GoogleFonts.poppins(
                        color: AppColors.textGrey,
                        fontSize: 13,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.all(14),
                      counterStyle: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // ── Priority & Anonymity Row ────────────────────────────────
                Row(
                  children: [
                    // Priority selector
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFCFD8DC)),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: _selectedPriority,
                            items: AppConstants.priorities.map((p) {
                              return DropdownMenuItem(
                                value: p,
                                child: Text(
                                  'Priority: $p',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (v) {
                              if (v != null)
                                setState(() => _selectedPriority = v);
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Anonymous Toggle Card
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _isAnonymous
                              ? const Color(0xFFE8F5E9)
                              : AppColors.cardWhite,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _isAnonymous
                                ? const Color.fromARGB(255, 218, 10, 10)
                                : const Color(0xFFCFD8DC),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _isAnonymous
                                  ? Icons.lock_outline_rounded
                                  : Icons.person_outline_rounded,
                              size: 16,
                              color: _isAnonymous
                                  ? const Color.fromARGB(255, 173, 13, 13)
                                  : AppColors.primaryBlue,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _isAnonymous ? 'Anonymous' : 'With Name',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: _isAnonymous
                                      ? const Color.fromARGB(255, 223, 12, 12)
                                      : AppColors.primaryBlue,
                                ),
                              ),
                            ),
                            Switch(
                              value: _isAnonymous,
                              activeThumbColor: const Color.fromARGB(
                                255,
                                245,
                                30,
                                30,
                              ),
                              onChanged: (v) =>
                                  setState(() => _isAnonymous = v),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // ── Complaint Against Chairman / Admin Toggle ────────────────
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _isAgainstChairman
                        ? const Color(0xFFFFF3E0)
                        : AppColors.cardWhite,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isAgainstChairman
                          ? Colors.deepOrange
                          : const Color(0xFFCFD8DC),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        size: 20,
                        color: _isAgainstChairman
                            ? Colors.deepOrange
                            : AppColors.textGrey,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Complaint is against Department Chairman / Admin',
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _isAgainstChairman
                                    ? Colors.deepOrange
                                    : AppColors.textDark,
                              ),
                            ),
                            Text(
                              'Will be handled exclusively by higher university authorities.',
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isAgainstChairman,
                        activeThumbColor: Colors.deepOrange,
                        onChanged: (v) =>
                            setState(() => _isAgainstChairman = v),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 14),

                // ── Upload Image Preview ────────────────────────────────────
                if (_imageFile != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(
                      _imageFile!,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],

                PrimaryButton(
                  text: _imageFile != null
                      ? 'Change Attachment'
                      : '⬆  Attach Supporting Photo',
                  color: AppColors.primaryDark,
                  onPressed: _pickImage,
                ),

                const SizedBox(height: 12),

                PrimaryButton(
                  text: 'Submit Complaint',
                  isLoading: _isSubmitting,
                  color: AppColors.primaryBlue,
                  onPressed: _submit,
                ),
              ],

              const SizedBox(height: 20),

              // ── Privacy Badge ───────────────────────────────────────────────
              const PrivacyBadge(),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _bottomNav(context),
    );
  }
}

Widget _bottomNav(BuildContext context) {
  return BottomNavigationBar(
    currentIndex: 1,
    type: BottomNavigationBarType.fixed,
    selectedItemColor: AppColors.primaryBlue,
    unselectedItemColor: AppColors.textGrey,
    selectedLabelStyle: GoogleFonts.poppins(
      fontSize: 11,
      fontWeight: FontWeight.w600,
    ),
    unselectedLabelStyle: GoogleFonts.poppins(fontSize: 11),
    items: const [
      BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
      BottomNavigationBarItem(
        icon: Icon(Icons.description_outlined),
        label: 'Submit',
      ),
      BottomNavigationBarItem(icon: Icon(Icons.search_rounded), label: 'Track'),
      BottomNavigationBarItem(
        icon: Icon(Icons.person_outline_rounded),
        label: 'About',
      ),
    ],
    onTap: (i) {
      if (i == 0) Navigator.pop(context);
    },
  );
}
