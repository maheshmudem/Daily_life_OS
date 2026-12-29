import 'package:flutter/material.dart';

/// Centralized Design System Colors for Daily Life OS.
/// Incorporates module-specific color codes according to the PRD:
/// - Core / Today Hub: Electric Indigo
/// - Planner & Focus: Sunrise Amber & Tangerine
/// - Money Manager: Emerald & Mint
/// - Notes & Mind: Sky & Cyan (Voice Pulse: Pink)
/// - Secure Vault: Royal Violet & Purple
class AppColors {
  AppColors._();

  // ==========================================
  // MODULE 1: TODAY HUB (Core Command Center)
  // ==========================================
  static const Color primary = Color(0xFF6366F1); // Electric Indigo
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF4338CA);
  static const Color primaryContainer = Color(0xFFEEF2FF);
  static const Color darkPrimaryContainer = Color(0xFF1E1B4B);

  // ==========================================
  // MODULE 2: PLANNER & FOCUS (Time Management)
  // ==========================================
  static const Color moduleTime = Color(0xFFF59E0B); // Amber
  static const Color moduleTimeLight = Color(0xFFFBBF24);
  static const Color moduleTimeDark = Color(0xFFD97706);
  static const Color focusPomodoro = Color(0xFFF97316); // Tangerine Focus
  static const Color focusBreak = Color(0xFF10B981); // Emerald Rest

  // ==========================================
  // MODULE 3: MONEY MANAGER (Wealth & Expenses)
  // ==========================================
  static const Color moduleMoney = Color(0xFF10B981); // Emerald
  static const Color moduleMoneyLight = Color(0xFF34D399);
  static const Color moduleMoneyDark = Color(0xFF059669);
  static const Color moneyWarning80 = Color(0xFFF59E0B); // 80% Budget alert
  static const Color moneyLimit100 = Color(0xFFEF4444); // 100% Limit reached
  static const Color safeSpendPositive = Color(0xFF10B981);
  static const Color safeSpendNegative = Color(0xFFEF4444);

  // Money — Spending Category Palette (charts, category tiles, budgets)
  static const Color moneyCatFood = Color(0xFFF97316); // Orange
  static const Color moneyCatTransport = Color(0xFF3B82F6); // Blue
  static const Color moneyCatShopping = Color(0xFFA855F7); // Purple
  static const Color moneyCatHealth = Color(0xFFEC4899); // Pink
  static const Color moneyCatEntertainment = Color(0xFF06B6D4); // Cyan
  static const Color moneyCatBills = Color(0xFF64748B); // Slate
  static const Color moneyCatTravel = Color(0xFF22C55E); // Green
  static const Color moneyCatOther = Color(0xFF78716C); // Stone
  static const Color moneyCatIncome = Color(0xFF10B981); // Emerald (credits)

  // Money — Asset / Account Palette (Total Assets bar)
  static const Color moneyAssetCash = Color(0xFF14B8A6); // Teal
  static const Color moneyAssetSavings = Color(0xFFF43F5E); // Rose
  static const Color moneyAssetInvest = Color(0xFF6366F1); // Indigo

  // Money — Chart helpers
  static const Color moneyChartPrevious = Color(
    0xFFA7F3D0,
  ); // Muted mint (previous period)

  // ==========================================
  // MODULE 4: NOTES & IDEAS (Mind & Thoughts)
  // ==========================================
  static const Color moduleNotes = Color(0xFF0EA5E9); // Electric Sky / Cyan
  static const Color moduleNotesLight = Color(0xFF38BDF8);
  static const Color moduleNotesDark = Color(0xFF0284C7);
  static const Color voiceWaveform = Color(0xFFEC4899); // Pulse Magenta

  // ==========================================
  // MODULE 5: SECURE VAULT (Security & Privacy)
  // ==========================================
  static const Color moduleVault = Color(0xFF8B5CF6); // Royal Violet
  static const Color moduleVaultLight = Color(0xFFA78BFA);
  static const Color moduleVaultDark = Color(0xFF6D28D9);
  static const Color panicDecoy = Color(0xFFDC2626); // Decoy / Panic Mode

  // ==========================================
  // SECONDARY & ACCENT
  // ==========================================
  static const Color secondary = Color(0xFF0EA5E9);
  static const Color secondaryLight = Color(0xFF38BDF8);
  static const Color secondaryDark = Color(0xFF0284C7);

  static const Color accent = Color(0xFF10B981);
  static const Color accentLight = Color(0xFF34D399);
  static const Color accentDark = Color(0xFF059669);

  // ==========================================
  // SURFACES & BACKGROUNDS (LIGHT THEME — Warm Pearl Editorial)
  // ==========================================
  static const Color scaffoldBackground = Color(0xFFF5F6FA); // Warm Pearl
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSecondary = Color(0xFFEEF1F6); // Soft Alabaster
  static const Color surfaceElevated = Color(0xFFEEF1F6);
  static const Color surfaceMuted = Color(0xFFE2E7F0);

  // ==========================================
  // SURFACES & BACKGROUNDS (DARK THEME — Linear/Copilot Obsidian Ladder)
  // ==========================================
  static const Color darkScaffoldBackground = Color(0xFF0B0E14);
  static const Color darkCardBackground = Color(0xFF141923);
  static const Color darkSurfaceColor = Color(0xFF141923);
  static const Color darkSurface = Color(0xFF141923);
  static const Color darkSurfaceSecondary = Color(0xFF1C2331);
  static const Color darkSurfaceMuted = Color(0xFF252E3F);

  // ==========================================
  // TYPOGRAPHY & TEXT COLORS
  // ==========================================
  static const Color textHeading = Color(0xFF0F172A); // Slate-900
  static const Color textPrimary = Color(0xFF0F172A); // Slate-900
  static const Color textBody = Color(0xFF334155); // Slate-700
  static const Color textSecondary = Color(0xFF475569); // Slate-600
  static const Color textCaption = Color(0xFF64748B); // Slate-500
  static const Color textMuted = Color(0xFF64748B); // Slate-500
  static const Color textWhite = Colors.white;

  static const Color darkTextHeading = Color(0xFFF8FAFC); // Slate-50
  static const Color darkTextPrimary = Color(0xFFF8FAFC); // Slate-50
  static const Color darkTextBody = Color(0xFFE2E8F0); // Slate-200
  static const Color darkTextSecondary = Color(0xFFCBD5E1); // Slate-300
  static const Color darkTextCaption = Color(0xFF94A3B8); // Slate-400
  static const Color darkTextMuted = Color(0xFF94A3B8); // Slate-400

  // ==========================================
  // STATUS & SEMANTIC FEEDBACK
  // ==========================================
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF0EA5E9);

  // ==========================================
  // DIVIDERS, BORDERS & SHADOWS
  // ==========================================
  static const Color divider = Color(0xFFE2E8F0);
  static const Color border = Color(0xFFCBD5E1);
  static const Color darkDivider = Color(0xFF242D3D);
  static const Color darkBorder = Color(0xFF313C52);
  static const Color iconColor = Color(0xFF475569);
  static const Color darkIconColor = Color(0xFF94A3B8);
  static const Color shadowColor = Color(0x140F172A);

  // Quick Action & Floating Bar
  static const Color floatingBarBackground = Color(0xEE0F172A);
  static const Color floatingBarSurface = Color(0xF20F172A);
  static const Color floatingBarGlassBorder = Color(0x33FFFFFF);

  // Hero Card Gradient Stops (Brushed Obsidian Metal & Luxury Accents)
  static const Color primaryDeep = Color(0xFF4F46E5);
  static const Color moduleMoneyDeep = Color(0xFF047857);
  static const Color moduleMoneyDarkest = Color(0xFF065F46);
  static const Color moduleTimeDarkest = Color(0xFFB45309);
  static const Color moduleVaultDarkest = Color(0xFF5B21B6);

  // Signature Midnight Metallic Obsidian Surfaces (Revolut Metal / Apple Card)
  static const Color obsidianIndigoStart = Color(0xFF141736);
  static const Color obsidianIndigoMid = Color(0xFF23256B);
  static const Color obsidianIndigoEnd = Color(0xFF0E1026);
  static const Color obsidianEmeraldStart = Color(0xFF0B191B);
  static const Color obsidianEmeraldMid = Color(0xFF0F2D2A);
  static const Color obsidianEmeraldEnd = Color(0xFF071113);
  static const Color obsidianAmberStart = Color(0xFF1E170F);
  static const Color obsidianAmberMid = Color(0xFF2D2113);
  static const Color obsidianAmberEnd = Color(0xFF130F0A);
  static const Color obsidianVaultStart = Color(0xFF17112B);
  static const Color obsidianVaultMid = Color(0xFF281B4D);
  static const Color obsidianVaultEnd = Color(0xFF0F0B1D);
  static const Color goldMetallic = Color(0xFFEAB308);
  static const Color emeraldGlow = Color(0xFF2DD4BF);
  static const Color glassFrostLight = Color(0xF5FFFFFF);
  static const Color glassFrostDark = Color(0xF2141923);

  // Routines Time of Day
  static const Color routineMorning = Color(0xFFF59E0B);
  static const Color routineAfternoon = Color(0xFF0EA5E9);
  static const Color routineEvening = Color(0xFF8B5CF6);
  static const Color routineNight = Color(0xFF4338CA);

  // ==========================================
  // BASE & OVERLAY TOKENS
  // ==========================================
  static const Color white = Colors.white;
  static const Color black = Colors.black;
  static const Color transparent = Colors.transparent;
  static const Color overlayScrim = Colors.black54;
  static const Color white70 = Colors.white70;
  static const Color white60 = Colors.white60;
  static const Color white54 = Colors.white54;
  static const Color white24 = Colors.white24;
  static const Color errorLight = Color(0xFFFCA5A5);

  // Additional Chart & Category Accents
  static const Color chartCyan = Color(0xFF06B6D4);
  static const Color chartPurple = Color(0xFFA855F7);
  static const Color chartRose = Color(0xFFF43F5E);
  static const Color moduleTasks = Color(0xFF0EA5E9);
  static const Color moduleTasksLight = Color(0xFF38BDF8);
  static const Color moduleTasksDark = Color(0xFF0284C7);
}
