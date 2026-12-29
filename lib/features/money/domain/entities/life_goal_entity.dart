import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

/// A Savings Pocket or Life Milestone Goal stored in Drift v6 (`LifeGoals`).
@immutable
class LifeGoalEntity extends Equatable {
  final int id;
  final String title;
  final String kind; // 'financial' | 'milestone'
  final double targetAmount;
  final double savedAmount;
  final double monthlyContribution;
  final String? targetDateIso;
  final int? linkedHabitId;
  final bool roundUpEnabled;
  final int colorValue;
  final int iconCodePoint;

  const LifeGoalEntity({
    required this.id,
    required this.title,
    this.kind = 'financial',
    required this.targetAmount,
    required this.savedAmount,
    this.monthlyContribution = 0,
    this.targetDateIso,
    this.linkedHabitId,
    this.roundUpEnabled = false,
    required this.colorValue,
    required this.iconCodePoint,
  });

  bool get isFinancial => kind == 'financial';

  double get progress =>
      targetAmount <= 0 ? 0.0 : (savedAmount / targetAmount).clamp(0.0, 1.0);

  double get remainingAmount =>
      (targetAmount - savedAmount).clamp(0.0, double.infinity);

  bool get isCompleted => targetAmount > 0 && savedAmount >= targetAmount;

  int? get projectedMonthsToGoal {
    if (isCompleted) return 0;
    if (monthlyContribution <= 0 || remainingAmount <= 0) return null;
    return (remainingAmount / monthlyContribution).ceil();
  }

  String get projectedEtaLabel {
    if (isCompleted) return 'Goal reached';
    final months = projectedMonthsToGoal;
    if (months == null) return 'Set monthly auto-save';
    if (months <= 1) return '~1 mo left';
    if (months < 12) return '~$months mo left';
    final years = (months / 12).toStringAsFixed(1);
    return '~${years}y left';
  }

  Color get accentColor => Color(colorValue);

  LifeGoalEntity copyWith({
    int? id,
    String? title,
    String? kind,
    double? targetAmount,
    double? savedAmount,
    double? monthlyContribution,
    String? targetDateIso,
    int? linkedHabitId,
    bool? roundUpEnabled,
    int? colorValue,
    int? iconCodePoint,
  }) {
    return LifeGoalEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      kind: kind ?? this.kind,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      monthlyContribution: monthlyContribution ?? this.monthlyContribution,
      targetDateIso: targetDateIso ?? this.targetDateIso,
      linkedHabitId: linkedHabitId ?? this.linkedHabitId,
      roundUpEnabled: roundUpEnabled ?? this.roundUpEnabled,
      colorValue: colorValue ?? this.colorValue,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
    );
  }

  @override
  List<Object?> get props => [
    id,
    title,
    kind,
    targetAmount,
    savedAmount,
    monthlyContribution,
    targetDateIso,
    linkedHabitId,
    roundUpEnabled,
    colorValue,
    iconCodePoint,
  ];
}
