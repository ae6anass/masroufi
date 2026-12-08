import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/budget_service.dart';
import '../theme/masroufi_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_mapper.dart';

/// Bottom sheet « Ajout Rapide » (création Dépense/Revenu, ou édition/suppression Dépense).
class QuickAddSheet extends StatefulWidget {
  final BudgetService service;
  final bool initialIsIncome;
  final TypeRevenu initialIncomeType;
  final Depense? existingDepense;

  const QuickAddSheet({
    super.key,
    required this.service,
    this.initialIsIncome = false,
    this.initialIncomeType = TypeRevenu.FIXE,
    this.existingDepense,
  });

  static Future<void> show(
    BuildContext context, {
    required BudgetService service,
    bool initialIsIncome = false,
    TypeRevenu initialIncomeType = TypeRevenu.FIXE,
    Depense? existingDepense,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => QuickAddSheet(
        service: service,
        initialIsIncome: initialIsIncome,
        initialIncomeType: initialIncomeType,
        existingDepense: existingDepense,
      ),
    );
  }

  @override
  State<QuickAddSheet> createState() => _QuickAddSheetState();
}

class _QuickAddSheetState extends State<QuickAddSheet> {
  final _formKey = GlobalKey<FormState>();
  late bool _isIncome;
  late TypeRevenu _incomeType;
  late int _selectedCategoryId;
  late DateTime _selectedDate;
  late TextEditingController _amountCtrl;
  late TextEditingController _noteCtrl;
  late TextEditingController _sourceCtrl;

  bool get _isEditingDepense => widget.existingDepense != null;

  @override
  void initState() {
    super.initState();
    final dep = widget.existingDepense;
    _isIncome = dep == null ? widget.initialIsIncome : false;
    _incomeType = widget.initialIncomeType;

    final cats = widget.service.categories;
    _selectedCategoryId = dep?.categorieId ?? (cats.isNotEmpty ? cats.first.id : 1);
    if (!cats.any((c) => c.id == _selectedCategoryId) && cats.isNotEmpty) {
      _selectedCategoryId = cats.first.id;
    }

    final active = widget.service.moisActif;
    _selectedDate = dep?.date ?? DateTime(active.annee, active.mois, 24);
    _amountCtrl = TextEditingController(
      text: dep != null
          ? (dep.montant == dep.montant.roundToDouble()
              ? dep.montant.round().toString()
              : dep.montant.toString())
          : '',
    );
    _noteCtrl = TextEditingController(text: dep?.description ?? '');
    _sourceCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    _sourceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2027, 12, 31),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', '.').trim());
    if (amount == null || amount <= 0) return;

    final messenger = ScaffoldMessenger.of(context);
    if (_isEditingDepense) {
      final updated = widget.existingDepense!.copyWith(
        montant: amount,
        categorieId: _selectedCategoryId,
        date: _selectedDate,
        description: _noteCtrl.text.trim().isEmpty
            ? widget.service.getCategorieById(_selectedCategoryId).nom
            : _noteCtrl.text.trim(),
      );
      widget.service.modifierDepense(updated);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Dépense de ${MasroufiFormatters.formatMAD(amount)} mise à jour',
          ),
        ),
      );
      return;
    }

    if (!_isIncome) {
      widget.service.ajouterDepense(
        montant: amount,
        categorieId: _selectedCategoryId,
        date: _selectedDate,
        description: _noteCtrl.text,
      );
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Dépense de ${MasroufiFormatters.formatMAD(amount)} ajoutée',
          ),
        ),
      );
    } else {
      widget.service.ajouterRevenu(
        montant: amount,
        source: _sourceCtrl.text,
        type: _incomeType,
        date: _selectedDate,
      );
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Revenu de ${MasroufiFormatters.formatMAD(amount)} ajouté',
          ),
        ),
      );
    }
  }

  void _deleteExisting() {
    final dep = widget.existingDepense;
    if (dep == null) return;
    final messenger = ScaffoldMessenger.of(context);
    widget.service.supprimerDepense(dep.id);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('Dépense supprimée')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final cats = widget.service.categories;
    final selectedCat = widget.service.getCategorieById(_selectedCategoryId);
    final activeMonthLabel = MasroufiFormatters.formatMonthYear(
      _selectedDate.month,
      _selectedDate.year,
    );

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditingDepense
                            ? 'Modifier la dépense'
                            : 'Ajout Rapide',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: MasroufiColors.ink,
                        ),
                      ),
                      Text(
                        activeMonthLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          color: MasroufiColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_isEditingDepense)
                  IconButton(
                    onPressed: _deleteExisting,
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: MasroufiColors.terracotta, size: 20),
                    tooltip: 'Supprimer la dépense',
                  ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.grey.shade100,
                  ),
                  icon: const Icon(Icons.close_rounded,
                      size: 18, color: MasroufiColors.muted),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: MasroufiColors.borderSubtle),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!_isEditingDepense) ...[
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: _SegmentButton(
                                label: 'Dépense',
                                active: !_isIncome,
                                activeTextColor: MasroufiColors.terracotta,
                                onTap: () => setState(() => _isIncome = false),
                              ),
                            ),
                            Expanded(
                              child: _SegmentButton(
                                label: 'Revenu',
                                active: _isIncome,
                                activeTextColor: MasroufiColors.emeraldMa,
                                onTap: () => setState(() => _isIncome = true),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Large MAD Amount Input
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: MasroufiColors.canvas,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: MasroufiColors.borderSubtle,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'MONTANT (MAD)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: MasroufiColors.muted,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              SizedBox(
                                width: 165,
                                child: TextFormField(
                                  controller: _amountCtrl,
                                  keyboardType:
                                      const TextInputType.numberWithOptions(
                                          decimal: true),
                                  textAlign: TextAlign.center,
                                  autofocus: !_isEditingDepense,
                                  style: const TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.w800,
                                    color: MasroufiColors.ink,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: '0',
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  validator: (v) {
                                    final parsed = double.tryParse(
                                        (v ?? '').replaceAll(',', '.').trim());
                                    if (parsed == null || parsed <= 0) {
                                      return 'Montant invalide';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const Text(
                                'MAD',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: MasroufiColors.emeraldMa,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    if (!_isIncome) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Catégorie',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: MasroufiColors.ink,
                            ),
                          ),
                          Text(
                            selectedCat.nom,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: MasroufiColors.emeraldMa,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: cats.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                          childAspectRatio: 1.08,
                        ),
                        itemBuilder: (_, idx) {
                          final cat = cats[idx];
                          final selected = cat.id == _selectedCategoryId;
                          return InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () =>
                                setState(() => _selectedCategoryId = cat.id),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 6),
                              decoration: BoxDecoration(
                                color: selected
                                    ? MasroufiColors.emeraldSoft
                                    : MasroufiColors.canvas,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? MasroufiColors.emeraldMa
                                      : MasroufiColors.borderSubtle,
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    MasroufiIcons.fromCode(cat.iconeCode),
                                    size: 18,
                                    color: selected
                                        ? MasroufiColors.emeraldMa
                                        : MasroufiColors.muted,
                                  ),
                                  const SizedBox(height: 4),
                                  Flexible(
                                    child: Text(
                                      cat.nom,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: selected
                                            ? MasroufiColors.emeraldMa
                                            : MasroufiColors.muted,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Note (optionnel)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: MasroufiColors.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _noteCtrl,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText:
                              'Ex : Courses Marjane, Plein station Afriquia...',
                          filled: true,
                          fillColor: MasroufiColors.canvas,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: MasroufiColors.borderSubtle),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: MasroufiColors.borderSubtle),
                          ),
                        ),
                      ),
                    ] else ...[
                      const Text(
                        'Type de revenu',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: MasroufiColors.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: _IncomeTypeChip(
                              label: 'Fixe',
                              icon: Icons.work_outline_rounded,
                              selected: _incomeType == TypeRevenu.FIXE,
                              onTap: () =>
                                  setState(() => _incomeType = TypeRevenu.FIXE),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _IncomeTypeChip(
                              label: 'Ponctuel (Prime)',
                              icon: Icons.auto_awesome_rounded,
                              selected: _incomeType == TypeRevenu.PONCTUEL,
                              onTap: () => setState(
                                  () => _incomeType = TypeRevenu.PONCTUEL),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Source',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: MasroufiColors.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _sourceCtrl,
                        style: const TextStyle(fontSize: 13),
                        decoration: InputDecoration(
                          hintText: 'Ex : Salaire mensuel, Prime projet...',
                          filled: true,
                          fillColor: MasroufiColors.canvas,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: MasroufiColors.borderSubtle),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                                color: MasroufiColors.borderSubtle),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    const Text(
                      'Date',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: _pickDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: MasroufiColors.canvas,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: MasroufiColors.borderSubtle,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              MasroufiFormatters.formatInputDate(_selectedDate),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: MasroufiColors.ink,
                              ),
                            ),
                            const Icon(Icons.calendar_today_rounded,
                                size: 16, color: MasroufiColors.muted),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        backgroundColor: MasroufiColors.emeraldMa,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        _isEditingDepense ? 'Mettre à jour' : 'Enregistrer',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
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
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool active;
  final Color activeTextColor;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.active,
    required this.activeTextColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: active ? activeTextColor : MasroufiColors.muted,
          ),
        ),
      ),
    );
  }
}

class _IncomeTypeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _IncomeTypeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
        decoration: BoxDecoration(
          color: selected ? MasroufiColors.emeraldSoft : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? MasroufiColors.emeraldMa
                : MasroufiColors.borderSubtle,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 15,
              color:
                  selected ? MasroufiColors.emeraldMa : MasroufiColors.muted,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? MasroufiColors.emeraldMa
                      : MasroufiColors.muted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
