import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Model/support_settings_model.dart';
import '../../Utilities/app_theme.dart';
import '../../Utilities/app_string.dart';
import '../../Utilities/app_fonts.dart';
import '../../Controller/profile_controller.dart';
import '../../Routes/my_routes.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen>
    with SingleTickerProviderStateMixin {
  late final ProfileController _profileController;
  final TextEditingController _messageController = TextEditingController();
  String? _selectedCategory;

  final Set<String> _expandedFaqKeys = <String>{};
  bool _initializedFirstExpansion = false;
  bool _isSupportConfigExpanded = false;

  late final AnimationController _supportConfigController;
  late final Animation<double> _configSizeFactor;
  late final Animation<double> _configFadeFactor;
  late final Animation<double> _configScaleFactor;
  late final Animation<double> _configArrowTurns;
  late final List<Animation<double>> _rowFadeAnimations;
  late final List<Animation<Offset>> _rowSlideAnimations;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _profileController = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController());

    _supportConfigController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
      reverseDuration: const Duration(milliseconds: 280),
    );
    _configSizeFactor = CurvedAnimation(
      parent: _supportConfigController,
      curve: Curves.easeInOutCubic,
      reverseCurve: Curves.easeInOutCubic,
    );
    _configFadeFactor = CurvedAnimation(
      parent: _supportConfigController,
      curve: const Interval(0.0, 0.72, curve: Curves.easeOutCubic),
      reverseCurve: const Interval(0.15, 1.0, curve: Curves.easeInCubic),
    );
    _configScaleFactor = Tween<double>(begin: 0.97, end: 1.0).animate(
      CurvedAnimation(
        parent: _supportConfigController,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );
    _configArrowTurns = Tween<double>(begin: 0.0, end: 0.5).animate(
      CurvedAnimation(
        parent: _supportConfigController,
        curve: Curves.easeInOutCubic,
        reverseCurve: Curves.easeInOutCubic,
      ),
    );

    const int maxRows = 6;
    _rowFadeAnimations = List<Animation<double>>.generate(maxRows, (i) {
      final double start = (i * 0.08).clamp(0.0, 0.45);
      final double end = (start + 0.55).clamp(start + 0.1, 1.0);
      return CurvedAnimation(
        parent: _supportConfigController,
        curve: Interval(start, end, curve: Curves.easeOutCubic),
        reverseCurve: Interval(start * 0.5, end, curve: Curves.easeInCubic),
      );
    });
    _rowSlideAnimations = List<Animation<Offset>>.generate(maxRows, (i) {
      return Tween<Offset>(
        begin: const Offset(0.0, 0.22),
        end: Offset.zero,
      ).animate(_rowFadeAnimations[i]);
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _profileController.fetchSupportSettings();
    });
  }

  void _toggleSupportConfig() {
    setState(() {
      _isSupportConfigExpanded = !_isSupportConfigExpanded;
    });
    if (_isSupportConfigExpanded) {
      _supportConfigController.forward();
    } else {
      _supportConfigController.reverse();
    }
  }

  @override
  void dispose() {
    _supportConfigController.dispose();
    _searchController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  List<SupportFaqItem> _filteredFaqItems(List<SupportFaqItem> items) {
    if (_searchQuery.trim().isEmpty) {
      return items;
    }
    final query = _searchQuery.trim().toLowerCase();
    return items.where((item) {
      final question = item.question.toLowerCase();
      final answer = item.answer.toLowerCase();
      return question.contains(query) || answer.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
          onPressed: () => Get.back(),
        ),
        title: Text(AppString.howCanWeHelpYou.tr, style: AppFonts.titleStyle.copyWith(fontSize: 18)),
        centerTitle: false,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 220),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildSearchBar(),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: _buildSupportDeskConfigSection(),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text("All Questions", style: AppFonts.semiBoldText.copyWith(fontSize: 16)),
                ),
                const SizedBox(height: 16),
                Obx(() {
                  final allFaqs = _profileController.faqList;
                  if (!_initializedFirstExpansion && allFaqs.isNotEmpty) {
                    _initializedFirstExpansion = true;
                    _expandedFaqKeys.add(allFaqs.first.uniqueKey);
                  }

                  if (_profileController.isFaqsLoading.value && allFaqs.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primaryDeepBlue,
                        ),
                      ),
                    );
                  }

                  if (_profileController.faqsErrorMessage.isNotEmpty &&
                      allFaqs.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _profileController.faqsErrorMessage.value,
                              textAlign: TextAlign.center,
                              style: AppFonts.regularText.copyWith(
                                color: AppTheme.subTextColor,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: () => _profileController
                                  .fetchSupportSettings(forceRefresh: true),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.primaryDeepBlue,
                                side: BorderSide(color: AppTheme.primaryDeepBlue),
                              ),
                              child: Text(AppString.retry.tr),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  final filtered = _filteredFaqItems(allFaqs);
                  if (filtered.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
                      child: Center(
                        child: Text(
                          "No questions found.",
                          style: AppFonts.regularText.copyWith(
                            color: AppTheme.textGrey400,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: filtered.map(_buildFaqItem).toList(),
                  );
                }),
              ],
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "View Tickets",
                        style: AppFonts.regularText.copyWith(
                          fontSize: 12,
                          color: AppTheme.subTextColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.searchBarBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.fieldBorderColor),
                      ),
                      child: InkWell(
                        onTap: () => Get.toNamed(MyRouters.myTicketsScreen),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          child: Row(
                            children: [
                              const Icon(Icons.help_outline, color: Colors.grey, size: 20),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  AppString.myTickets.tr,
                                  style: AppFonts.mediumText.copyWith(fontSize: 14, color: Colors.black),
                                ),
                              ),
                              const Icon(Icons.chevron_right, color: Colors.black, size: 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryDeepBlue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        onPressed: () => _showRaiseTicketSheet(context),
                        child: Text(
                          AppString.raiseTicket.tr,
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _cleanConfigValue(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return null;
    return trimmed;
  }

  Widget _buildSupportDeskConfigSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.searchBarBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.fieldBorderColor),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: _toggleSupportConfig,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  Icon(
                    Icons.support_agent_outlined,
                    size: 20,
                    color: AppTheme.primaryDeepBlue,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Support Desk Config',
                      style: AppFonts.semiBoldText.copyWith(
                        fontSize: 14.5,
                        color: AppTheme.secondaryColor,
                      ),
                    ),
                  ),
                  RotationTransition(
                    turns: _configArrowTurns,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 22,
                      color: AppTheme.subTextColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedBuilder(
            animation: _supportConfigController,
            builder: (context, child) {
              if (_supportConfigController.isDismissed &&
                  !_isSupportConfigExpanded) {
                return const SizedBox.shrink();
              }
              return ClipRect(
                child: SizeTransition(
                  sizeFactor: _configSizeFactor,
                  alignment: Alignment.topCenter,
                  child: FadeTransition(
                    opacity: _configFadeFactor,
                    child: ScaleTransition(
                      scale: _configScaleFactor,
                      alignment: Alignment.topCenter,
                      child: child,
                    ),
                  ),
                ),
              );
            },
            child: AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeInOutCubic,
              alignment: Alignment.topCenter,
              child: Obx(() {
                final settings = _profileController.supportSettings.value;
                final String? helplinePhone =
                    _cleanConfigValue(settings?.helplinePhone);
                final String? supportEmail =
                    _cleanConfigValue(settings?.supportEmail);
                final String? whatsappNumber =
                    _cleanConfigValue(settings?.whatsappNumber);
                final String? operatingHours =
                    _cleanConfigValue(settings?.operatingHours);
                final String? officeAddress =
                    _cleanConfigValue(settings?.officeAddress);
                final String? escalationNote =
                    _cleanConfigValue(settings?.escalationNote);

                final entries = <({String label, String value, IconData icon})>[
                  if (helplinePhone != null)
                    (
                      label: 'Helpline Phone',
                      value: helplinePhone,
                      icon: Icons.phone_outlined,
                    ),
                  if (supportEmail != null)
                    (
                      label: 'Support Email',
                      value: supportEmail,
                      icon: Icons.email_outlined,
                    ),
                  if (whatsappNumber != null)
                    (
                      label: 'WhatsApp Number',
                      value: whatsappNumber,
                      icon: Icons.chat_bubble_outline_rounded,
                    ),
                  if (operatingHours != null)
                    (
                      label: 'Operating Hours',
                      value: operatingHours,
                      icon: Icons.schedule_outlined,
                    ),
                  if (officeAddress != null)
                    (
                      label: 'Office Address',
                      value: officeAddress,
                      icon: Icons.location_on_outlined,
                    ),
                ];

                final bool hasAnyContent =
                    entries.isNotEmpty || escalationNote != null;

                return Column(
                  children: [
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: AppTheme.fieldBorderColor,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                      child: (_profileController.isFaqsLoading.value &&
                              settings == null)
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppTheme.primaryDeepBlue,
                                  ),
                                ),
                              ),
                            )
                          : !hasAnyContent
                              ? Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Support desk details are unavailable.',
                                    style: AppFonts.regularText.copyWith(
                                      fontSize: 12.5,
                                      color: AppTheme.subTextColor,
                                    ),
                                  ),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    for (int i = 0; i < entries.length; i++) ...[
                                      FadeTransition(
                                        opacity: _rowFadeAnimations[
                                            i.clamp(0, _rowFadeAnimations.length - 1)],
                                        child: SlideTransition(
                                          position: _rowSlideAnimations[
                                              i.clamp(0, _rowSlideAnimations.length - 1)],
                                          child: _buildConfigDetailRow(
                                            label: entries[i].label,
                                            value: entries[i].value,
                                            icon: entries[i].icon,
                                          ),
                                        ),
                                      ),
                                      if (i < entries.length - 1)
                                        Divider(
                                          height: 1,
                                          thickness: 1,
                                          color: AppTheme.fieldBorderColor
                                              .withValues(alpha: 0.7),
                                        ),
                                    ],
                                    if (escalationNote != null) ...[
                                      if (entries.isNotEmpty)
                                        const SizedBox(height: 12),
                                      FadeTransition(
                                        opacity: _rowFadeAnimations[
                                            entries.length.clamp(
                                              0,
                                              _rowFadeAnimations.length - 1,
                                            )],
                                        child: SlideTransition(
                                          position: _rowSlideAnimations[
                                              entries.length.clamp(
                                                0,
                                                _rowSlideAnimations.length - 1,
                                              )],
                                          child: _buildEscalationNoteCard(
                                            escalationNote,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfigDetailRow({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.blueLightBg,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              size: 17,
              color: AppTheme.primaryDeepBlue,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppFonts.mediumText.copyWith(
                    fontSize: 11.5,
                    color: AppTheme.subTextColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: AppFonts.semiBoldText.copyWith(
                    fontSize: 13.5,
                    color: AppTheme.secondaryColor,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEscalationNoteCard(String note) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.containeryellow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.borderyellow),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.warning_amber_rounded,
                size: 18,
                color: AppTheme.containertxt,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Emergency & Escalation Support',
                  style: AppFonts.semiBoldText.copyWith(
                    fontSize: 12.5,
                    color: AppTheme.containertxt,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            note,
            style: AppFonts.regularText.copyWith(
              fontSize: 12.5,
              color: AppTheme.secondaryColor,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.searchBarBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.fieldBorderColor),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          setState(() {
            _searchQuery = val;
          });
        },
        decoration: InputDecoration(
          hintText: "Search questions...",
          hintStyle: AppFonts.regularText.copyWith(color: AppTheme.textGrey400, fontSize: 13),
          prefixIcon: const Icon(Icons.search, color: Colors.grey, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  Widget _buildFaqItem(SupportFaqItem item) {
    final String key = item.uniqueKey;
    final bool isExpanded = _expandedFaqKeys.contains(key);
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: AppTheme.fieldBorderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            title: Text(
              item.question,
              style: AppFonts.mediumText.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
            trailing: Icon(
              isExpanded ? Icons.remove_circle_outline : Icons.add_circle_outline,
              color: Colors.grey,
              size: 20,
            ),
            onTap: () {
              setState(() {
                if (isExpanded) {
                  _expandedFaqKeys.remove(key);
                } else {
                  _expandedFaqKeys.add(key);
                }
              });
            },
          ),
          if (isExpanded)
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, bottom: 16),
              child: Text(
                item.answer,
                style: AppFonts.regularText.copyWith(
                  fontSize: 13,
                  color: AppTheme.subTextColor,
                  height: 1.5,
                ),
              ),
            ),
        ],
      ),
    );
  }


  void _showRaiseTicketSheet(BuildContext context) {
    _messageController.clear();
    _selectedCategory = null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateSheet) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(AppString.raiseTicket.tr, style: AppFonts.titleStyle.copyWith(fontSize: 18)),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.grey),
                          onPressed: () => Get.back(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.searchBarBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.fieldBorderColor),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          isExpanded: true,
                          value: _selectedCategory,
                          hint: Text(AppString.selectCategory.tr, style: AppFonts.regularText.copyWith(fontSize: 14, color: AppTheme.textGrey500)),
                          items: <String>['Donation Issue', 'Technical Bug', 'Account Query', 'Other'].map((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                          onChanged: (newValue) {
                            setStateSheet(() {
                              _selectedCategory = newValue;
                            });
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppTheme.searchBarBg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.fieldBorderColor),
                      ),
                      child: TextField(
                        controller: _messageController,
                        maxLines: null,
                        decoration: InputDecoration(
                          hintText: AppString.writeFeedback.tr,
                          hintStyle: AppFonts.regularText.copyWith(color: AppTheme.textGrey400, fontSize: 13),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryDeepBlue,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        onPressed: () async {
                          if (_selectedCategory == null) {
                            Get.snackbar(
                              "Required",
                              "Please select a category",
                              backgroundColor: AppTheme.redColor,
                              colorText: Colors.white,
                            );
                            return;
                          }
                          if (_messageController.text.trim().isEmpty) {
                            Get.snackbar(
                              "Required",
                              "Please write your feedback/message",
                              backgroundColor: AppTheme.redColor,
                              colorText: Colors.white,
                            );
                            return;
                          }

                          Get.back(); // Close bottom sheet
                          
                          bool success = await _profileController.raiseSupportTicket(
                            context: context,
                            subject: _selectedCategory!,
                            message: _messageController.text.trim(),
                          );

                          if (success) {
                            Get.snackbar(
                              "Success",
                              "Support ticket submitted successfully",
                              backgroundColor: AppTheme.greenColor,
                              colorText: Colors.white,
                            );
                          }
                        },
                        child: Text(
                          AppString.submit.tr,
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
