import 'dart:async';
import 'package:daily_life_os/core/widgets/app_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theme/app_colors.dart';
import '../../../../config/theme/app_radius.dart';
import '../../../../config/theme/app_spacing.dart';
import '../../../../config/theme/theme_context.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/monitoring/app_monitor.dart';
import '../../../../core/services/on_device_ocr_service.dart';
import '../../../../core/services/on_device_voice_service.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../core/utils/snackbar_utils.dart';
import '../../../../core/widgets/app_inset_group.dart';
import '../../../../core/widgets/app_segmented_control.dart';
import '../../../../core/widgets/bloc_effect_listener.dart';
import '../../../../di/injection_container.dart';
import '../../../money/data/datasources/merchant_rules_service.dart';
import '../../../money/domain/services/bank_sms_transaction_parser.dart';
import '../../data/datasources/quick_capture_local_datasource.dart';
import '../../domain/entities/quick_capture_entities.dart';
import '../../domain/services/brain_dump_parser.dart';
import '../bloc/quick_capture_bloc.dart';

export '../../domain/entities/quick_capture_entities.dart';

class QuickCaptureSheet extends StatefulWidget {
  final QuickCaptureMode initialMode;

  const QuickCaptureSheet({
    super.key,
    this.initialMode = QuickCaptureMode.text,
  });

  static Future<QuickCaptureResult?> show(
    BuildContext context, {
    QuickCaptureMode mode = QuickCaptureMode.text,
  }) {
    return showModalBottomSheet<QuickCaptureResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (ctx) => QuickCaptureSheet(initialMode: mode),
    );
  }

  @override
  State<QuickCaptureSheet> createState() => _QuickCaptureSheetState();
}

class _QuickCaptureSheetState extends State<QuickCaptureSheet> {
  late QuickCaptureMode _mode;
  late final QuickCaptureBloc _bloc;
  final TextEditingController _textController = TextEditingController();
  final TextEditingController _amountController = TextEditingController(
    text: '450',
  );

  bool _isRecording = false;
  int _voiceWaveStep = 0;

  // Smart intent & manual override
  DetectedIntent _detectedIntent = DetectedIntent.reminder;
  DetectedIntent? _manualIntentOverride;

  // Configurable Expense / Money fields
  bool _isIncome = false;
  String _expenseCategory = 'bills';
  String _paymentMode = 'UPI';

  // Configurable Reminder / Planner fields
  bool _isTomorrow = false;
  String _reminderTime = '05:00 PM';
  String _reminderPriority = 'medium';
  String _reminderCategory = 'Personal';

  // Configurable Habit fields
  String _habitCategory = 'Health';

  // Configurable Note fields
  String _noteTag = '@QuickCapture';
  bool _pinNote = false;

  // Selected Scan Preset Index
  int _selectedScanPreset = 0;

  // V2.0 Multi-Intent Brain Dump Ghost Preview state
  final BrainDumpParser _brainDumpParser = const BrainDumpParser();
  List<BrainDumpDraftItem> _ghostDrafts = const [];
  final Set<String> _dismissedDraftIds = {};
  final Map<String, BrainDumpItemKind> _draftKindOverrides = {};
  Map<String, MerchantRuleMemory> _learnedRules = const {};
  bool _isBatchSaving = false;

  List<BrainDumpDraftItem> get _activeGhostDrafts =>
      _ghostDrafts.where((d) => !_dismissedDraftIds.contains(d.id)).map((d) {
        final override = _draftKindOverrides[d.id];
        if (override == null || override == d.kind) return d;
        return BrainDumpDraftItem(
          id: d.id,
          kind: override,
          title: d.title,
          rawClause: d.rawClause,
          amount: d.amount,
          categoryKey: d.categoryKey ?? 'other',
          paymentMode: d.paymentMode ?? 'UPI',
          targetDate: d.targetDate,
          timeLabel: d.timeLabel ?? '09:00 AM',
          priority: d.priority,
          noteTag: d.noteTag,
          iouPerson: d.iouPerson,
          iouIsLent: d.iouIsLent,
          matchedLearnedRule: d.matchedLearnedRule,
        );
      }).toList();

  void _cycleGhostDraftKind(BrainDumpDraftItem draft) {
    if (draft.kind == BrainDumpItemKind.iou) return;
    HapticFeedback.selectionClick();
    final next = switch (draft.kind) {
      BrainDumpItemKind.expense => BrainDumpItemKind.reminder,
      BrainDumpItemKind.income => BrainDumpItemKind.expense,
      BrainDumpItemKind.reminder => BrainDumpItemKind.note,
      BrainDumpItemKind.note =>
        draft.amount != null
            ? BrainDumpItemKind.expense
            : BrainDumpItemKind.habit,
      BrainDumpItemKind.habit => BrainDumpItemKind.reminder,
      BrainDumpItemKind.iou => BrainDumpItemKind.iou,
    };
    setState(() => _draftKindOverrides[draft.id] = next);
  }

  bool get _isBrainDumpBatchMode =>
      _manualIntentOverride == null &&
      (_activeGhostDrafts.length >= 2 ||
          (_activeGhostDrafts.length == 1 &&
              _activeGhostDrafts.first.kind == BrainDumpItemKind.iou));

  static const List<({String label, String transcript, String hint})>
  _voiceSamplePhrases = [
    (
      label: '🎙️ "Spent ₹450 on electricity bill"',
      transcript: 'Spent ₹450 on electricity bill via UPI',
      hint: 'Auto-detects ₹450 Expense • Bills • UPI',
    ),
    (
      label: '🎙️ "Call bank tomorrow at 5 PM urgent"',
      transcript: 'Call bank tomorrow at 5:00 PM urgent',
      hint: 'Auto-detects Reminder • Tomorrow 05:00 PM • Urgent',
    ),
    (
      label: '🎙️ "Daily habit Drink 3L water"',
      transcript: 'Daily habit Drink 3L water and electrolytes',
      hint: 'Auto-detects Today Habit • Health',
    ),
    (
      label: '🎙️ "Idea: Launch Q4 product roadmap @Office"',
      transcript: 'Note idea: Launch Q4 product roadmap @Office',
      hint: 'Auto-detects Note • @Office tag',
    ),
  ];

  static const List<
    ({
      String title,
      String subtitle,
      IconData icon,
      String extractedText,
      DetectedIntent intent,
      String amount,
      String category,
      String mode,
    })
  >
  _scanTemplates = [
    (
      title: 'Electricity Bill',
      subtitle: '₹1,240 • Utility Receipt',
      icon: Icons.bolt_rounded,
      extractedText: 'Paid ₹1240 State Electricity Bill receipt',
      intent: DetectedIntent.expense,
      amount: '1240',
      category: 'bills',
      mode: 'UPI',
    ),
    (
      title: 'Grocery Receipt',
      subtitle: '₹865 • Supermarket',
      icon: Icons.shopping_bag_rounded,
      extractedText: 'Spent ₹865 at FreshMart Grocery Store',
      intent: DetectedIntent.expense,
      amount: '865',
      category: 'food',
      mode: 'Card',
    ),
    (
      title: 'Cab Invoice',
      subtitle: '₹520 • Transit Bill',
      icon: Icons.local_taxi_rounded,
      extractedText: 'Paid ₹520 for Uber airport ride',
      intent: DetectedIntent.expense,
      amount: '520',
      category: 'transport',
      mode: 'UPI',
    ),
    (
      title: 'Action Item',
      subtitle: 'Whiteboard / Task',
      icon: Icons.task_alt_rounded,
      extractedText:
          'Remind to submit Q4 architecture spec tomorrow at 10:00 AM',
      intent: DetectedIntent.reminder,
      amount: '0',
      category: 'Work',
      mode: 'UPI',
    ),
    (
      title: 'Book Highlight',
      subtitle: 'Study / Page OCR',
      icon: Icons.menu_book_rounded,
      extractedText:
          'Atomic Habits takeaway: 1% daily improvements compound @Office',
      intent: DetectedIntent.note,
      amount: '0',
      category: 'Personal',
      mode: 'UPI',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _bloc = sl<QuickCaptureBloc>();
    _mode = widget.initialMode;
    if (_mode == QuickCaptureMode.voice) {
      _isRecording = true;
      _voiceWaveStep = 1;
    } else if (_mode == QuickCaptureMode.scan) {
      _applyScanTemplate(0);
    }

    _textController.addListener(_dispatchParseIntent);
    unawaited(_loadLearnedMerchantRules());
  }

  Future<void> _loadLearnedMerchantRules() async {
    if (!sl.isRegistered<MerchantRulesService>()) return;
    try {
      final rules = await sl<MerchantRulesService>().loadRules();
      if (!mounted) return;
      _learnedRules = rules;
      if (_textController.text.trim().isNotEmpty) {
        _reparseBrainDump(_textController.text);
      }
    } catch (_) {}
  }

  void _reparseBrainDump(String raw) {
    final drafts = _brainDumpParser.parseAll(raw, learnedRules: _learnedRules);
    _dismissedDraftIds.clear();
    _draftKindOverrides.clear();
    if (mounted) {
      setState(() => _ghostDrafts = drafts);
    }
  }

  Future<void> _pasteBankSmsFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final raw = data?.text?.trim() ?? '';
    if (!mounted) return;
    if (raw.isEmpty) {
      SnackbarUtils.showInfo(
        context,
        'Copy a bank or UPI alert first, then tap Paste SMS.',
      );
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    _manualIntentOverride = null;
    _textController.text = raw;
  }

  @override
  void dispose() {
    if (sl.isRegistered<OnDeviceVoiceService>()) {
      unawaited(sl<OnDeviceVoiceService>().stopListening());
    }
    _textController.dispose();
    _amountController.dispose();
    _bloc.close();
    super.dispose();
  }

  Future<void> _toggleLiveVoiceDictation() async {
    unawaited(HapticFeedback.lightImpact());
    final voice = sl.isRegistered<OnDeviceVoiceService>()
        ? sl<OnDeviceVoiceService>()
        : OnDeviceVoiceService();

    if (_isRecording && voice.isListening) {
      await voice.stopListening();
      if (mounted) setState(() => _isRecording = false);
      return;
    }

    setState(() {
      _isRecording = true;
      _voiceWaveStep++;
    });

    final started = await voice.startListening(
      onTranscript: (words) {
        if (!mounted) return;
        _manualIntentOverride = null;
        _textController.text = words;
        _textController.selection = TextSelection.collapsed(
          offset: words.length,
        );
      },
      onStopped: () {
        if (mounted) setState(() => _isRecording = false);
      },
      onError: (msg) {
        if (mounted) {
          setState(() => _isRecording = false);
          SnackbarUtils.showInfo(context, msg);
        }
      },
    );
    if (!started && mounted) {
      setState(() => _isRecording = false);
    }
  }

  Future<void> _scanRealReceiptInCapture() async {
    final ocr = sl.isRegistered<OnDeviceOcrService>()
        ? sl<OnDeviceOcrService>()
        : OnDeviceOcrService();
    final cap = ocr.checkAvailability();
    if (!cap.canAttemptHardware) {
      SnackbarUtils.showInfo(context, cap.userMessage);
      return;
    }
    final res = await ocr.scanReceipt(fromCamera: true);
    if (!mounted || res == null) return;
    if (res.usedFallback || res.rawText.isEmpty) {
      SnackbarUtils.showInfo(
        context,
        'Could not read receipt text clearly. Try better lighting or pick a sample below.',
      );
      return;
    }
    unawaited(HapticFeedback.selectionClick());
    setState(() {
      _manualIntentOverride = DetectedIntent.expense;
      _detectedIntent = DetectedIntent.expense;
      if (res.detectedAmount != null) {
        _amountController.text = res.detectedAmount!.toStringAsFixed(0);
      }
      _textController.text = res.detectedVendor != null
          ? 'Paid ${res.detectedAmount?.toStringAsFixed(0) ?? ''} at ${res.detectedVendor}'
          : res.rawText;
    });
    SnackbarUtils.showSuccess(context, 'Receipt text extracted offline');
  }

  void _applyScanTemplate(int index) {
    final tpl = _scanTemplates[index];
    setState(() {
      _selectedScanPreset = index;
      _manualIntentOverride = tpl.intent;
      _detectedIntent = tpl.intent;
      if (tpl.amount != '0') {
        _amountController.text = tpl.amount;
      }
      if (tpl.intent == DetectedIntent.expense) {
        _expenseCategory = tpl.category;
        _paymentMode = tpl.mode;
        _isIncome = false;
      } else if (tpl.intent == DetectedIntent.reminder) {
        _reminderCategory = tpl.category;
      }
      _textController.text = tpl.extractedText;
    });
  }

  void _dispatchParseIntent() {
    final raw = _textController.text;
    _reparseBrainDump(raw);
    _bloc.add(
      ParseQuickCaptureText(raw, manualOverride: _manualIntentOverride),
    );
  }

  void _applyParsedIntent(ParsedQuickCaptureIntentEntity parsed) {
    setState(() {
      if (parsed.extractedAmount != null) {
        _amountController.text = parsed.extractedAmount!;
      }
      if (parsed.extractedTime != null) {
        _reminderTime = parsed.extractedTime!;
      }
      if (parsed.isTomorrow != null) {
        _isTomorrow = parsed.isTomorrow!;
      }
      if (parsed.reminderPriority != null) {
        _reminderPriority = parsed.reminderPriority!;
      }
      if (parsed.isIncome != null) {
        _isIncome = parsed.isIncome!;
      }
      if (parsed.expenseCategory != null) {
        _expenseCategory = parsed.expenseCategory!;
      }
      if (parsed.paymentMode != null) {
        _paymentMode = parsed.paymentMode!;
      }
      if (parsed.noteTag != null) {
        _noteTag = parsed.noteTag!;
      }
      _detectedIntent = _manualIntentOverride ?? parsed.detectedIntent;
    });
  }

  Future<void> _submitQuickCapture(BuildContext context) async {
    unawaited(HapticFeedback.mediumImpact());
    if (_isBrainDumpBatchMode) {
      await _submitBrainDumpBatch(context);
      return;
    }
    final submission = QuickCaptureSubmissionEntity(
      mode: _mode,
      intent: _detectedIntent,
      rawText: _textController.text,
      amountText: _amountController.text,
      isIncome: _isIncome,
      expenseCategory: _expenseCategory,
      paymentMode: _paymentMode,
      isTomorrow: _isTomorrow,
      reminderTime: _reminderTime,
      reminderPriority: _reminderPriority,
      reminderCategory: _reminderCategory,
      habitCategory: _habitCategory,
      noteTag: _noteTag,
      pinNote: _pinNote,
    );
    _bloc.add(SubmitQuickCapture(submission));
  }

  Future<void> _submitBrainDumpBatch(BuildContext context) async {
    final drafts = _activeGhostDrafts;
    if (drafts.isEmpty || _isBatchSaving) return;
    if (!sl.isRegistered<QuickCaptureLocalDataSource>()) return;

    setState(() => _isBatchSaving = true);
    try {
      final ds = sl<QuickCaptureLocalDataSource>();
      final rulesService = sl.isRegistered<MerchantRulesService>()
          ? sl<MerchantRulesService>()
          : null;
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      for (final d in drafts) {
        switch (d.kind) {
          case BrainDumpItemKind.expense:
          case BrainDumpItemKind.income:
            final amt = d.amount ?? 0;
            if (amt > 0) {
              final cat = d.categoryKey ?? 'other';
              final mode = d.paymentMode ?? 'UPI';
              await ds.insertTransaction(
                title: d.title,
                amount: amt,
                isIncome: d.kind == BrainDumpItemKind.income,
                category: cat,
                paymentMode: mode,
                source: _mode,
              );
              if (rulesService != null) {
                unawaited(
                  rulesService.learnRule(
                    displayTitle: d.title,
                    categoryKey: cat,
                    defaultMode: mode,
                  ),
                );
              }
            }
            break;
          case BrainDumpItemKind.iou:
            final amt = d.amount ?? 0;
            if (amt > 0 && d.iouPerson != null) {
              await ds.insertIou(
                person: d.iouPerson!,
                amount: amt,
                isLent: d.iouIsLent,
                note: d.rawClause,
              );
            }
            break;
          case BrainDumpItemKind.reminder:
            final target = d.targetDate ?? today;
            final isToday = AppDateUtils.isSameDay(target, today);
            await ds.insertReminder(
              title: d.title,
              date: target,
              time: d.timeLabel ?? '09:00 AM',
              priority: d.priority,
              category: _reminderCategory,
              addToTodayTimeline: isToday,
              notifyAt: null,
              source: _mode,
            );
            break;
          case BrainDumpItemKind.habit:
            await ds.insertHabit(title: d.title, category: _habitCategory);
            break;
          case BrainDumpItemKind.note:
            await ds.insertNote(
              title: d.title,
              content: d.rawClause,
              tag: d.noteTag ?? '@QuickCapture',
              isPinned: _pinNote,
            );
            break;
        }
      }

      if (!context.mounted) return;
      final first = drafts.first;
      final targetTab = switch (first.kind) {
        BrainDumpItemKind.expense ||
        BrainDumpItemKind.income ||
        BrainDumpItemKind.iou => 2,
        BrainDumpItemKind.reminder => 1,
        BrainDumpItemKind.habit => 0,
        BrainDumpItemKind.note => 3,
      };
      Navigator.of(context).pop(
        QuickCaptureResult(
          intent: first.asDetectedIntent,
          summary: '${drafts.length} items from Brain Dump',
          targetTabIndex: targetTab,
        ),
      );
    } catch (e) {
      if (context.mounted) {
        setState(() => _isBatchSaving = false);
        SnackbarUtils.showError(
          context,
          AppMonitor.friendlyMessage(e, fallbackAction: 'save brain dump'),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = palette.isDark;
    final headingColor = palette.heading;
    final captionColor = palette.caption;
    final dividerColor = palette.divider;

    return BlocProvider<QuickCaptureBloc>.value(
      value: _bloc,
      child: BlocEffectListener<QuickCaptureEffect>(
        effects: _bloc.effects,
        listener: (context, effect) {
          switch (effect) {
            case QuickCaptureSubmitted(:final result):
              Navigator.of(context).pop(result);
          }
        },
        child: BlocListener<QuickCaptureBloc, QuickCaptureState>(
          listenWhen: (previous, current) =>
              previous.parsedIntent != current.parsedIntent &&
              current.parsedIntent != null,
          listener: (context, state) => _applyParsedIntent(state.parsedIntent!),
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.pageGutter,
                    AppSpacing.sm + AppSpacing.xxxs,
                    AppSpacing.pageGutter,
                    AppSpacing.lg,
                  ),
                  decoration: BoxDecoration(
                    color: palette.card,
                    borderRadius: AppRadius.topXxl,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.shadowColor.withValues(alpha: 0.35),
                        blurRadius: AppSpacing.xxl,
                        offset: const Offset(0, -AppSpacing.xxs),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Drag handle
                      Center(
                        child: Container(
                          width: AppSpacing.xxl + AppSpacing.xxs,
                          height: AppSpacing.xxs,
                          decoration: BoxDecoration(
                            color: dividerColor,
                            borderRadius: AppRadius.radiusFull,
                          ),
                        ),
                      ),
                      AppSpacing.gapH12,

                      // Clean Single-Line Header + Compact Segmented Mode Bar
                      Row(
                        children: [
                          Expanded(
                            child: AppText.titleMedium(
                              StringConstants.quickCaptureTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              color: headingColor,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (_isBrainDumpBatchMode)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(
                                  alpha: 0.14,
                                ),
                                borderRadius: AppRadius.radiusFull,
                              ),
                              child: AppText.labelSmall(
                                '${_activeGhostDrafts.length} items',
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            )
                          else
                            _buildIntentBadge(),
                        ],
                      ),
                      const SizedBox(height: 10),
                      AppSegmentedControl<QuickCaptureMode>(
                        height: 36,
                        selected: _mode,
                        accentColor: AppColors.primary,
                        onChanged: (mode) {
                          setState(() {
                            _mode = mode;
                            _isRecording = mode == QuickCaptureMode.voice;
                            if (mode == QuickCaptureMode.scan &&
                                _textController.text.trim().isEmpty) {
                              _applyScanTemplate(_selectedScanPreset);
                            }
                          });
                        },
                        options: const [
                          AppSegmentOption(
                            value: QuickCaptureMode.text,
                            icon: Icons.keyboard_rounded,
                            label: 'Type',
                          ),
                          AppSegmentOption(
                            value: QuickCaptureMode.voice,
                            icon: Icons.mic_rounded,
                            label: 'Speak',
                          ),
                          AppSegmentOption(
                            value: QuickCaptureMode.scan,
                            icon: Icons.document_scanner_rounded,
                            label: 'Scan',
                          ),
                        ],
                      ),
                      AppSpacing.gapH12,

                      // Dynamic Body based on Mode
                      AnimatedSize(
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_mode == QuickCaptureMode.voice) ...[
                              _buildVoiceRecordingView(
                                isDark,
                                headingColor,
                                captionColor,
                              ),
                              AppSpacing.gapH8,
                            ] else if (_mode == QuickCaptureMode.scan) ...[
                              _buildScanView(
                                isDark,
                                headingColor,
                                captionColor,
                                dividerColor,
                              ),
                              AppSpacing.gapH8,
                            ],
                            _buildTextInputView(
                              isDark,
                              headingColor,
                              captionColor,
                            ),
                          ],
                        ),
                      ),
                      AppSpacing.gapH12,

                      // V2.0 Live Ghost-Preview Cards OR Single-Item Module Selector
                      if (_isBrainDumpBatchMode) ...[
                        _buildGhostPreviewStack(
                          headingColor: headingColor,
                          captionColor: captionColor,
                        ),
                        AppSpacing.gapH12,
                      ] else ...[
                        const AppFieldLabel(
                          'Save to',
                          padding: EdgeInsets.only(bottom: 6),
                        ),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: DetectedIntent.values.map((intent) {
                              final selected = _detectedIntent == intent;
                              final color = _intentColor(intent);
                              return Padding(
                                padding: const EdgeInsets.only(
                                  right: AppSpacing.xs,
                                ),
                                child: ChoiceChip(
                                  selected: selected,
                                  showCheckmark: false,
                                  avatar: Icon(
                                    _intentIcon(intent),
                                    size: AppSpacing.sm + AppSpacing.xxxs,
                                    color: selected
                                        ? AppColors.textWhite
                                        : color,
                                  ),
                                  label: AppText(_intentLabel(intent)),
                                  labelStyle: context.text.captionBold.copyWith(
                                    color: selected
                                        ? AppColors.textWhite
                                        : headingColor,
                                  ),
                                  selectedColor: color,
                                  backgroundColor: palette.surfaceMuted,
                                  visualDensity: VisualDensity.compact,
                                  materialTapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                  onSelected: (_) {
                                    HapticFeedback.selectionClick();
                                    setState(() {
                                      _manualIntentOverride = intent;
                                      _detectedIntent = intent;
                                    });
                                  },
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        AppSpacing.gapH8,
                        _buildSmartParametersCard(
                          isDark: isDark,
                          headingColor: headingColor,
                          captionColor: captionColor,
                          dividerColor: dividerColor,
                        ),
                        AppSpacing.gapH12,
                      ],

                      // Clean 2-Action Utility Bar (Paste Bank SMS | Scan Receipt)
                      Row(
                        children: [
                          Expanded(
                            child: _buildUtilityActionButton(
                              icon: Icons.sms_outlined,
                              label: 'Paste Bank / UPI SMS',
                              accent: AppColors.primary,
                              onTap: _pasteBankSmsFromClipboard,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildUtilityActionButton(
                              icon: Icons.document_scanner_outlined,
                              label: 'Scan Receipt',
                              accent: AppColors.moduleMoney,
                              onTap: _scanRealReceiptInCapture,
                            ),
                          ),
                        ],
                      ),

                      // Contextual Example Chips (shown only when input is empty)
                      if (_textController.text.trim().isEmpty) ...[
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildQuickChip(
                                'Lunch 340 UPI, call bank 5pm',
                                isDark,
                                () {
                                  _manualIntentOverride = null;
                                  _textController.text =
                                      'Lunch 340 UPI, call bank tomorrow 5pm';
                                },
                              ),
                              AppSpacing.gapW8,
                              _buildQuickChip(
                                'Spent ₹450 Electricity',
                                isDark,
                                () {
                                  _manualIntentOverride = null;
                                  _textController.text =
                                      'Spent ₹450 on electricity bill';
                                },
                              ),
                              AppSpacing.gapW8,
                              _buildQuickChip(
                                'Daily Habit: Read 20m',
                                isDark,
                                () {
                                  _manualIntentOverride = null;
                                  _textController.text =
                                      'Daily habit Read 20 mins before bed';
                                },
                              ),
                              AppSpacing.gapW8,
                              _buildQuickChip(
                                'Buy charger @Market',
                                isDark,
                                () {
                                  _manualIntentOverride = null;
                                  _textController.text =
                                      'Buy phone charger @Market';
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                      AppSpacing.gapH12,

                      // Save / Execute Button (+ inline failure message)
                      BlocBuilder<QuickCaptureBloc, QuickCaptureState>(
                        buildWhen: (previous, current) =>
                            previous.submitStatus != current.submitStatus ||
                            previous.failure != current.failure,
                        builder: (context, captureState) {
                          final failure = captureState.failure;
                          final isSubmitting = captureState.isSubmitting;
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (failure != null) ...[
                                Row(
                                  key: const ValueKey('quick_capture_error'),
                                  children: [
                                    const Icon(
                                      Icons.error_outline_rounded,
                                      size: AppSpacing.md,
                                      color: AppColors.error,
                                    ),
                                    AppSpacing.gapW8,
                                    Expanded(
                                      child: AppText.bodySmall(
                                        AppMonitor.friendlyMessage(
                                          failure,
                                          fallbackAction: 'save that item',
                                        ),
                                        color: AppColors.error,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                AppSpacing.gapH8,
                              ],
                              SizedBox(
                                height: AppSpacing.huge,
                                child: ElevatedButton.icon(
                                  key: const ValueKey(
                                    'quick_capture_submit_btn',
                                  ),
                                  onPressed: (isSubmitting || _isBatchSaving)
                                      ? null
                                      : () => _submitQuickCapture(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _isBrainDumpBatchMode
                                        ? AppColors.primary
                                        : _intentColor(_detectedIntent),
                                    foregroundColor: AppColors.textWhite,
                                    disabledBackgroundColor:
                                        (_isBrainDumpBatchMode
                                                ? AppColors.primary
                                                : _intentColor(_detectedIntent))
                                            .withValues(alpha: 0.6),
                                    disabledForegroundColor:
                                        AppColors.textWhite,
                                    shape: const RoundedRectangleBorder(
                                      borderRadius: AppRadius.radiusMd,
                                    ),
                                    elevation: 0,
                                  ),
                                  icon: (isSubmitting || _isBatchSaving)
                                      ? const SizedBox.square(
                                          dimension: AppSpacing.md,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: AppColors.textWhite,
                                          ),
                                        )
                                      : Icon(
                                          _isBrainDumpBatchMode
                                              ? Icons.auto_awesome_rounded
                                              : Icons.bolt_rounded,
                                        ),
                                  label: AppText.titleSmall(
                                    _isBrainDumpBatchMode
                                        ? 'Save All (${_activeGhostDrafts.length} ${_activeGhostDrafts.length == 1 ? 'item' : 'items'})'
                                        : 'Log to ${_intentLabel(_detectedIntent)} (Instant)',
                                    color: AppColors.textWhite,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGhostPreviewStack({
    required Color headingColor,
    required Color captionColor,
  }) {
    final palette = context.palette;
    final drafts = _activeGhostDrafts;

    Color colorFor(BrainDumpItemKind k) => switch (k) {
      BrainDumpItemKind.expense ||
      BrainDumpItemKind.income ||
      BrainDumpItemKind.iou => AppColors.moduleMoney,
      BrainDumpItemKind.reminder => AppColors.moduleTime,
      BrainDumpItemKind.habit => AppColors.primary,
      BrainDumpItemKind.note => AppColors.moduleNotes,
    };

    IconData iconFor(BrainDumpItemKind k) => switch (k) {
      BrainDumpItemKind.expense => Icons.arrow_outward_rounded,
      BrainDumpItemKind.income => Icons.south_west_rounded,
      BrainDumpItemKind.iou => Icons.swap_horiz_rounded,
      BrainDumpItemKind.reminder => Icons.notifications_active_outlined,
      BrainDumpItemKind.habit => Icons.repeat_rounded,
      BrainDumpItemKind.note => Icons.sticky_note_2_outlined,
    };

    String badgeFor(BrainDumpItemKind k) => switch (k) {
      BrainDumpItemKind.expense => 'Expense',
      BrainDumpItemKind.income => 'Income',
      BrainDumpItemKind.iou => 'Lend / Borrow',
      BrainDumpItemKind.reminder => 'Reminder',
      BrainDumpItemKind.habit => 'Habit',
      BrainDumpItemKind.note => 'Note',
    };

    return Container(
      key: const ValueKey('brain_dump_ghost_stack'),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: palette.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.auto_awesome_rounded,
                size: 14,
                color: AppColors.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: AppText.labelSmall(
                  'Detected ${drafts.length} items — tap an icon to switch type',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  color: headingColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < drafts.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: palette.card,
                borderRadius: AppRadius.radiusSm,
                border: Border.all(color: palette.divider),
              ),
              child: Row(
                children: [
                  Tooltip(
                    message: 'Change item type',
                    child: InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _cycleGhostDraftKind(drafts[i]),
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: colorFor(
                            drafts[i].kind,
                          ).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          iconFor(drafts[i].kind),
                          size: 16,
                          color: colorFor(drafts[i].kind),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.bodySmall(
                          drafts[i].title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          color: headingColor,
                          fontWeight: FontWeight.w600,
                        ),
                        const SizedBox(height: 2),
                        AppText.labelSmall(
                          [
                            badgeFor(drafts[i].kind),
                            if (drafts[i].paymentMode != null &&
                                (drafts[i].kind == BrainDumpItemKind.expense ||
                                    drafts[i].kind == BrainDumpItemKind.income))
                              drafts[i].paymentMode!,
                            if (drafts[i].timeLabel != null &&
                                drafts[i].kind == BrainDumpItemKind.reminder)
                              drafts[i].timeLabel!,
                            if (drafts[i].noteTag != null) drafts[i].noteTag!,
                            if (drafts[i].matchedLearnedRule) 'Learned',
                          ].join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          color: captionColor,
                        ),
                      ],
                    ),
                  ),
                  if (drafts[i].amount != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colorFor(drafts[i].kind).withValues(alpha: 0.12),
                        borderRadius: AppRadius.radiusFull,
                      ),
                      child: AppText(
                        CurrencyUtils.format(drafts[i].amount!, decimals: 0),
                        style: context.text.labelSmall?.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: colorFor(drafts[i].kind),
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                  IconButton(
                    tooltip: 'Remove item',
                    constraints: const BoxConstraints(
                      minWidth: 28,
                      minHeight: 28,
                    ),
                    padding: EdgeInsets.zero,
                    onPressed: () {
                      setState(() => _dismissedDraftIds.add(drafts[i].id));
                    },
                    icon: Icon(
                      Icons.close_rounded,
                      size: 15,
                      color: captionColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTextInputView(
    bool isDark,
    Color headingColor,
    Color captionColor,
  ) {
    final palette = context.palette;
    return Container(
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: AppRadius.radiusLg,
        border: Border.all(color: palette.border),
      ),
      child: TextField(
        controller: _textController,
        autofocus: _mode == QuickCaptureMode.text,
        maxLines: 2,
        minLines: 1,
        style: context.text.bodyMedium?.copyWith(color: headingColor),
        decoration: InputDecoration(
          hintText: StringConstants.quickCaptureHint,
          hintStyle: context.text.bodySmall?.copyWith(color: captionColor),
          prefixIcon: Icon(
            _mode == QuickCaptureMode.voice
                ? Icons.record_voice_over_rounded
                : (_mode == QuickCaptureMode.scan
                      ? Icons.document_scanner_rounded
                      : Icons.edit_note_rounded),
            size: AppSpacing.lg - AppSpacing.xxxs,
            color: _intentColor(_detectedIntent),
          ),
          suffixIcon: _textController.text.isNotEmpty
              ? IconButton(
                  tooltip: 'Clear text',
                  onPressed: () {
                    setState(() {
                      _manualIntentOverride = null;
                      _textController.clear();
                    });
                  },
                  icon: Icon(
                    Icons.close_rounded,
                    size: AppSpacing.md,
                    color: captionColor,
                  ),
                )
              : null,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm + AppSpacing.xxxs,
            vertical: AppSpacing.sm,
          ),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildVoiceRecordingView(
    bool isDark,
    Color headingColor,
    Color captionColor,
  ) {
    return Container(
      width: double.infinity,
      padding: AppSpacing.edgeInsetsAllSm,
      decoration: BoxDecoration(
        color: AppColors.voiceWaveform.withValues(alpha: isDark ? 0.15 : 0.08),
        borderRadius: AppRadius.radiusLg,
        border: Border.all(
          color: AppColors.voiceWaveform.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => unawaited(_toggleLiveVoiceDictation()),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: AppSpacing.xxxl + AppSpacing.xxs,
                  height: AppSpacing.xxxl + AppSpacing.xxs,
                  decoration: BoxDecoration(
                    color: _isRecording
                        ? AppColors.voiceWaveform
                        : AppColors.voiceWaveform.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    boxShadow: _isRecording
                        ? [
                            BoxShadow(
                              color: AppColors.voiceWaveform.withValues(
                                alpha: 0.35,
                              ),
                              blurRadius: AppSpacing.sm,
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    _isRecording ? Icons.mic_rounded : Icons.mic_off_rounded,
                    color: _isRecording
                        ? AppColors.textWhite
                        : AppColors.voiceWaveform,
                    size: AppSpacing.lg + AppSpacing.xxxs,
                  ),
                ),
              ),
              AppSpacing.gapW12,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.bodySmall(
                      _isRecording
                          ? 'Listening... Tap a voice phrase or dictate below'
                          : 'Voice capture paused — Tap mic to resume',
                      fontWeight: FontWeight.w700,
                      color: AppColors.voiceWaveform,
                    ),
                    AppSpacing.gapH4,
                    Row(
                      children: List.generate(14, (index) {
                        final activeHeight = _isRecording
                            ? 8.0 +
                                  ((index * 7 + _voiceWaveStep * 5) % 18)
                                      .toDouble()
                            : 5.0;
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.only(right: 3),
                          width: 3.5,
                          height: activeHeight,
                          decoration: BoxDecoration(
                            color: AppColors.voiceWaveform.withValues(
                              alpha: _isRecording ? 0.9 : 0.35,
                            ),
                            borderRadius: AppRadius.radiusFull,
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.gapH8,
          Wrap(
            spacing: AppSpacing.xxs + AppSpacing.xxxs,
            runSpacing: AppSpacing.xxs + AppSpacing.xxxs,
            children: _voiceSamplePhrases.map((phrase) {
              return ActionChip(
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                backgroundColor: context.palette.card,
                side: BorderSide(
                  color: AppColors.voiceWaveform.withValues(alpha: 0.3),
                ),
                label: AppText.labelSmall(phrase.label, color: headingColor),
                onPressed: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _manualIntentOverride = null;
                    _voiceWaveStep++;
                    _textController.text = phrase.transcript;
                  });
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildScanView(
    bool isDark,
    Color headingColor,
    Color captionColor,
    Color dividerColor,
  ) {
    return Container(
      width: double.infinity,
      padding: AppSpacing.edgeInsetsAllSm,
      decoration: BoxDecoration(
        color: AppColors.moduleMoney.withValues(alpha: isDark ? 0.14 : 0.08),
        borderRadius: AppRadius.radiusLg,
        border: Border.all(color: AppColors.moduleMoney.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: AppSpacing.xxl + AppSpacing.xs,
                height: AppSpacing.xxl + AppSpacing.xs,
                decoration: BoxDecoration(
                  color: AppColors.moduleMoney.withValues(alpha: 0.18),
                  borderRadius: AppRadius.borderSm,
                ),
                child: const Icon(
                  Icons.document_scanner_rounded,
                  size: AppSpacing.lg,
                  color: AppColors.moduleMoney,
                ),
              ),
              AppSpacing.gapW8,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppText.titleSmall(
                      'Camera OCR Text & Bill Grabber',
                      fontWeight: FontWeight.w800,
                      color: AppColors.moduleMoney,
                    ),
                    AppText.labelSmall(
                      'Select a receipt/document scan preset or edit OCR text below',
                      color: captionColor,
                    ),
                  ],
                ),
              ),
            ],
          ),
          AppSpacing.gapH8,
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(_scanTemplates.length, (index) {
                final tpl = _scanTemplates[index];
                final isSelected = _selectedScanPreset == index;
                return Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.xs),
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      _applyScanTemplate(index);
                    },
                    borderRadius: AppRadius.radiusMd,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xs + AppSpacing.xxxs,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.moduleMoney
                            : context.palette.card,
                        borderRadius: AppRadius.radiusMd,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.moduleMoney
                              : dividerColor,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            tpl.icon,
                            size: AppSpacing.md,
                            color: isSelected
                                ? AppColors.textWhite
                                : AppColors.moduleMoney,
                          ),
                          const SizedBox(width: AppSpacing.xxs + 2),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppText.captionBold(
                                tpl.title,
                                color: isSelected
                                    ? AppColors.textWhite
                                    : headingColor,
                              ),
                              AppText.labelSmall(
                                tpl.subtitle,
                                color: isSelected
                                    ? AppColors.textWhite.withValues(
                                        alpha: 0.85,
                                      )
                                    : captionColor,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSmartParametersCard({
    required bool isDark,
    required Color headingColor,
    required Color captionColor,
    required Color dividerColor,
  }) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs + AppSpacing.xxxs,
      ),
      decoration: BoxDecoration(
        color: palette.surfaceMuted,
        borderRadius: AppRadius.radiusMd,
        border: Border.all(color: dividerColor, width: 0.8),
      ),
      child: switch (_detectedIntent) {
        DetectedIntent.expense => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ChoiceChip(
                  label: const AppText('Expense'),
                  selected: !_isIncome,
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onSelected: (_) => setState(() => _isIncome = false),
                ),
                const SizedBox(width: AppSpacing.xxs + 2),
                ChoiceChip(
                  label: const AppText('Income'),
                  selected: _isIncome,
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onSelected: (_) => setState(() => _isIncome = true),
                ),
                AppSpacing.gapW8,
                Expanded(
                  child: SizedBox(
                    height: AppSpacing.xxl,
                    child: TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      style: context.text.bodySmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: headingColor,
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        prefixText: '₹ ',
                        labelText: 'Amount',
                        labelStyle: context.text.labelSmall?.copyWith(
                          color: captionColor,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.xs,
                          vertical: AppSpacing.xxs + AppSpacing.xxxs,
                        ),
                        border: const OutlineInputBorder(
                          borderRadius: AppRadius.borderSm,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            AppSpacing.gapH8,
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final mode in ['UPI', 'Card', 'Cash'])
                    Padding(
                      padding: const EdgeInsets.only(
                        right: AppSpacing.xxs + AppSpacing.xxxs,
                      ),
                      child: ChoiceChip(
                        label: AppText(mode),
                        selected: _paymentMode == mode,
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        labelStyle: context.text.labelSmall,
                        onSelected: (_) => setState(() => _paymentMode = mode),
                      ),
                    ),
                  Container(
                    width: 1,
                    height: AppSpacing.md + AppSpacing.xxxs,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xxs,
                    ),
                    color: dividerColor,
                  ),
                  for (final cat in [
                    'bills',
                    'food',
                    'transport',
                    'shopping',
                    'other',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(
                        right: AppSpacing.xxs + AppSpacing.xxxs,
                      ),
                      child: ChoiceChip(
                        label: AppText(cat[0].toUpperCase() + cat.substring(1)),
                        selected: _expenseCategory == cat,
                        showCheckmark: false,
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        labelStyle: context.text.labelSmall,
                        onSelected: (_) =>
                            setState(() => _expenseCategory = cat),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        DetectedIntent.reminder => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ChoiceChip(
                label: const AppText('Today'),
                selected: !_isTomorrow,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                labelStyle: context.text.labelSmall,
                onSelected: (_) => setState(() => _isTomorrow = false),
              ),
              const SizedBox(width: AppSpacing.xxs + 2),
              ChoiceChip(
                label: const AppText('Tomorrow'),
                selected: _isTomorrow,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                labelStyle: context.text.labelSmall,
                onSelected: (_) => setState(() => _isTomorrow = true),
              ),
              AppSpacing.gapW8,
              for (final t in ['09:00 AM', '01:00 PM', '05:00 PM', '08:00 PM'])
                Padding(
                  padding: const EdgeInsets.only(
                    right: AppSpacing.xxs + AppSpacing.xxxs,
                  ),
                  child: ChoiceChip(
                    label: AppText(t),
                    selected: _reminderTime == t,
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    labelStyle: context.text.labelSmall,
                    onSelected: (_) => setState(() => _reminderTime = t),
                  ),
                ),
              for (final p in ['medium', 'high', 'urgent'])
                Padding(
                  padding: const EdgeInsets.only(
                    right: AppSpacing.xxs + AppSpacing.xxxs,
                  ),
                  child: ChoiceChip(
                    label: AppText(p[0].toUpperCase() + p.substring(1)),
                    selected: _reminderPriority == p,
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    labelStyle: context.text.labelSmall,
                    onSelected: (_) => setState(() => _reminderPriority = p),
                  ),
                ),
            ],
          ),
        ),
        DetectedIntent.habit => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              AppText.labelSmall(
                'Habit Category:',
                fontWeight: FontWeight.w700,
                color: captionColor,
              ),
              AppSpacing.gapW8,
              for (final cat in [
                'Health',
                'Mindfulness',
                'Learning',
                'Fitness',
              ])
                Padding(
                  padding: const EdgeInsets.only(
                    right: AppSpacing.xxs + AppSpacing.xxxs,
                  ),
                  child: ChoiceChip(
                    label: AppText(cat),
                    selected: _habitCategory == cat,
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    labelStyle: context.text.labelSmall,
                    onSelected: (_) => setState(() => _habitCategory = cat),
                  ),
                ),
            ],
          ),
        ),
        DetectedIntent.note => SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              FilterChip(
                label: const AppText('Pin Note'),
                selected: _pinNote,
                showCheckmark: false,
                visualDensity: VisualDensity.compact,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                labelStyle: context.text.labelSmall,
                onSelected: (v) => setState(() => _pinNote = v),
              ),
              AppSpacing.gapW8,
              for (final tag in [
                '@QuickCapture',
                '@Office',
                '@Market',
                '@Home',
                '@Vault',
              ])
                Padding(
                  padding: const EdgeInsets.only(
                    right: AppSpacing.xxs + AppSpacing.xxxs,
                  ),
                  child: ChoiceChip(
                    label: AppText(tag),
                    selected: _noteTag == tag,
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    labelStyle: context.text.labelSmall,
                    onSelected: (_) => setState(() => _noteTag = tag),
                  ),
                ),
            ],
          ),
        ),
      },
    );
  }

  Widget _buildIntentBadge() {
    final color = _intentColor(_detectedIntent);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxxs + 1,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: AppRadius.radiusSm,
      ),
      child: AppText.labelSmall(
        _intentLabel(_detectedIntent),
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }

  Widget _buildUtilityActionButton({
    required IconData icon,
    required String label,
    required Color accent,
    required VoidCallback onTap,
  }) {
    final palette = context.palette;
    return Material(
      color: accent.withValues(alpha: palette.isDark ? 0.14 : 0.08),
      borderRadius: AppRadius.radiusMd,
      child: InkWell(
        borderRadius: AppRadius.radiusMd,
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: AppRadius.radiusMd,
            border: Border.all(
              color: accent.withValues(alpha: palette.isDark ? 0.28 : 0.20),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: accent),
              const SizedBox(width: 6),
              Flexible(
                child: AppText.labelSmall(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  fontWeight: FontWeight.w700,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickChip(String label, bool isDark, VoidCallback onTap) {
    final palette = context.palette;
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xs + AppSpacing.xxxs,
          vertical: AppSpacing.xxs + AppSpacing.xxxs,
        ),
        decoration: BoxDecoration(
          color: palette.surfaceMuted,
          borderRadius: AppRadius.radiusFull,
          border: Border.all(color: palette.divider),
        ),
        child: AppText.captionBold(label, color: palette.body),
      ),
    );
  }

  Color _intentColor(DetectedIntent intent) {
    switch (intent) {
      case DetectedIntent.expense:
        return AppColors.moduleMoney;
      case DetectedIntent.reminder:
        return AppColors.moduleTime;
      case DetectedIntent.habit:
        return AppColors.primary;
      case DetectedIntent.note:
        return AppColors.moduleNotes;
    }
  }

  IconData _intentIcon(DetectedIntent intent) {
    switch (intent) {
      case DetectedIntent.expense:
        return Icons.account_balance_wallet_rounded;
      case DetectedIntent.reminder:
        return Icons.notifications_active_rounded;
      case DetectedIntent.habit:
        return Icons.repeat_rounded;
      case DetectedIntent.note:
        return Icons.lightbulb_rounded;
    }
  }

  String _intentLabel(DetectedIntent intent) {
    switch (intent) {
      case DetectedIntent.expense:
        return StringConstants.intentLabelExpense;
      case DetectedIntent.reminder:
        return StringConstants.intentLabelReminder;
      case DetectedIntent.habit:
        return StringConstants.intentLabelHabit;
      case DetectedIntent.note:
        return StringConstants.intentLabelNote;
    }
  }
}
