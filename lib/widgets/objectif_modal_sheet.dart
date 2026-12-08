import 'package:flutter/material.dart';
import '../data/initial_data.dart';
import '../models/models.dart';
import '../services/budget_service.dart';
import '../theme/masroufi_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_mapper.dart';

/// Bottom sheet de création / édition d'un objectif financier (voyage, voiture, achat...).
class ObjectifModalSheet extends StatefulWidget {
  final BudgetService service;
  final ObjectifFinancier? existing;

  const ObjectifModalSheet({
    super.key,
    required this.service,
    this.existing,
  });

  static Future<void> show(
    BuildContext context, {
    required BudgetService service,
    ObjectifFinancier? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ObjectifModalSheet(
        service: service,
        existing: existing,
      ),
    );
  }

  @override
  State<ObjectifModalSheet> createState() => _ObjectifModalSheetState();
}

class _ObjectifModalSheetState extends State<ObjectifModalSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _targetCtrl;
  late TextEditingController _initialCtrl;
  late TypeObjectif _selectedType;
  late DateTime _targetDate;
  late String _selectedIcon;
  late String _selectedColorHex;
  late bool _shareWithFoyer;

  @override
  void initState() {
    super.initState();
    final ex = widget.existing;
    _titleCtrl = TextEditingController(text: ex?.titre ?? '');
    _targetCtrl = TextEditingController(
      text: ex != null ? ex.montantCible.round().toString() : '',
    );
    _initialCtrl = TextEditingController(
      text: ex != null ? ex.montantActuel.round().toString() : '0',
    );
    _selectedType = ex?.type ?? TypeObjectif.VOYAGE;
    _targetDate = ex?.dateEcheance ?? DateTime(2027, 8, 1);
    _selectedIcon =
        ex?.iconeCode ?? ObjectifFinancier.defaultIconForType(_selectedType);
    _selectedColorHex =
        ex?.couleurHex ?? InitialMasroufiData.chartPaletteHex.first;
    _shareWithFoyer =
        ex?.estPartageFoyer ?? (widget.service.currentFoyer != null);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _targetCtrl.dispose();
    _initialCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2035, 12, 31),
    );
    if (picked != null) {
      setState(() => _targetDate = picked);
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final title = _titleCtrl.text.trim();
    final target =
        double.tryParse(_targetCtrl.text.replaceAll(',', '.').trim()) ?? 0;
    final initial =
        double.tryParse(_initialCtrl.text.replaceAll(',', '.').trim()) ?? 0;
    if (target <= 0) return;

    final messenger = ScaffoldMessenger.of(context);
    if (widget.existing != null) {
      widget.service.modifierObjectif(
        widget.existing!.copyWith(
          titre: title,
          type: _selectedType,
          montantCible: target,
          montantActuel: initial,
          dateEcheance: _targetDate,
          iconeCode: _selectedIcon,
          couleurHex: _selectedColorHex,
          estPartageFoyer:
              _shareWithFoyer && widget.service.currentFoyer != null,
        ),
      );
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Objectif « $title » mis à jour')),
      );
    } else {
      widget.service.ajouterObjectif(
        titre: title,
        type: _selectedType,
        montantCible: target,
        montantInitial: initial,
        dateEcheance: _targetDate,
        iconeCode: _selectedIcon,
        couleurHex: _selectedColorHex,
        estPartageFoyer: _shareWithFoyer,
      );
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Objectif « $title » créé')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final hasFoyer = widget.service.currentFoyer != null;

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
                  child: Text(
                    widget.existing != null
                        ? 'Modifier l\'objectif'
                        : 'Nouvel objectif',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: MasroufiColors.ink,
                    ),
                  ),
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
                    const Text(
                      'Type de projet',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: TypeObjectif.values.map((t) {
                        final selected = t == _selectedType;
                        return ChoiceChip(
                          label: Text(
                            ObjectifFinancier.labelForType(t),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? MasroufiColors.emeraldMa
                                  : MasroufiColors.ink,
                            ),
                          ),
                          avatar: Icon(
                            MasroufiIcons.fromCode(
                              ObjectifFinancier.defaultIconForType(t),
                            ),
                            size: 15,
                            color: selected
                                ? MasroufiColors.emeraldMa
                                : MasroufiColors.muted,
                          ),
                          selected: selected,
                          selectedColor: MasroufiColors.emeraldSoft,
                          onSelected: (_) => setState(() {
                            _selectedType = t;
                            if (widget.existing == null) {
                              _selectedIcon =
                                  ObjectifFinancier.defaultIconForType(t);
                            }
                          }),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Titre de l\'objectif',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      key: const Key('objectif_title_field'),
                      controller: _titleCtrl,
                      decoration: _fieldDecoration(
                        'Ex : Voyage en Espagne, Achat voiture...',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Titre requis'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Montant cible (MAD)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: MasroufiColors.ink,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                key: const Key('objectif_target_field'),
                                controller: _targetCtrl,
                                keyboardType: TextInputType.number,
                                decoration: _fieldDecoration('20000'),
                                validator: (v) {
                                  final val = double.tryParse(
                                      (v ?? '').replaceAll(',', '.').trim());
                                  if (val == null || val <= 0) {
                                    return 'Montant > 0';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Déjà épargné (MAD)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: MasroufiColors.ink,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                key: const Key('objectif_initial_field'),
                                controller: _initialCtrl,
                                keyboardType: TextInputType.number,
                                decoration: _fieldDecoration('0'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Date souhaitée',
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
                          border:
                              Border.all(color: MasroufiColors.borderSubtle),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              MasroufiFormatters.formatInputDate(_targetDate),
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
                    if (hasFoyer) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: MasroufiColors.emeraldSoft
                              .withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.home_rounded,
                              size: 18,
                              color: MasroufiColors.emeraldMa,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Partager avec le foyer (couple)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: MasroufiColors.ink,
                                ),
                              ),
                            ),
                            Switch(
                              value: _shareWithFoyer,
                              activeThumbColor: Colors.white,
                              activeTrackColor: MasroufiColors.emeraldMa,
                              onChanged: (v) =>
                                  setState(() => _shareWithFoyer = v),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    const Text(
                      'Couleur',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: InitialMasroufiData.chartPaletteHex
                          .take(8)
                          .map((hex) {
                        final selected = hex == _selectedColorHex;
                        final color = MasroufiFormatters.parseHexColor(hex);
                        return GestureDetector(
                          onTap: () => setState(() => _selectedColorHex = hex),
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: selected
                                    ? MasroufiColors.ink
                                    : Colors.transparent,
                                width: 2.5,
                              ),
                            ),
                            child: selected
                                ? const Icon(Icons.check,
                                    size: 14, color: Colors.white)
                                : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      key: const Key('save_objectif_button'),
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: MasroufiColors.emeraldMa,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Text(
                        widget.existing != null
                            ? 'Mettre à jour l\'objectif'
                            : 'Créer l\'objectif',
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

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: MasroufiColors.canvas,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: MasroufiColors.borderSubtle),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: MasroufiColors.borderSubtle),
      ),
    );
  }
}

/// Bottom sheet pour verser un montant sur un objectif existant.
class ContributeObjectifSheet extends StatefulWidget {
  final BudgetService service;
  final ObjectifFinancier objectif;

  const ContributeObjectifSheet({
    super.key,
    required this.service,
    required this.objectif,
  });

  static Future<void> show(
    BuildContext context, {
    required BudgetService service,
    required ObjectifFinancier objectif,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ContributeObjectifSheet(
        service: service,
        objectif: objectif,
      ),
    );
  }

  @override
  State<ContributeObjectifSheet> createState() =>
      _ContributeObjectifSheetState();
}

class _ContributeObjectifSheetState extends State<ContributeObjectifSheet> {
  final _amountCtrl = TextEditingController(text: '500');
  final _noteCtrl = TextEditingController();
  bool _recordAsExpense = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final amount =
        double.tryParse(_amountCtrl.text.replaceAll(',', '.').trim());
    if (amount == null || amount <= 0) return;
    widget.service.contribuerObjectif(
      widget.objectif.id,
      amount,
      note: _noteCtrl.text,
      creerDepenseEpargne: _recordAsExpense,
    );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '+${MasroufiFormatters.formatMAD(amount)} ajoutés à « ${widget.objectif.titre} »',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Verser sur : ${widget.objectif.titre}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: MasroufiColors.ink,
                      ),
                    ),
                    Text(
                      'Reste à financer : ${MasroufiFormatters.formatMAD(widget.objectif.montantRestant)}',
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: MasroufiColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded,
                    size: 18, color: MasroufiColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [500, 1000, 2500, 5000].map((preset) {
              return ActionChip(
                label: Text(
                  '+$preset MAD',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: MasroufiColors.emeraldMa,
                  ),
                ),
                backgroundColor: MasroufiColors.emeraldSoft,
                onPressed: () =>
                    setState(() => _amountCtrl.text = '$preset'),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('contribute_amount_field'),
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Montant à verser (MAD)',
              filled: true,
              fillColor: MasroufiColors.canvas,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _noteCtrl,
            decoration: InputDecoration(
              labelText: 'Note (optionnel)',
              hintText: 'Ex : Prime du mois, virement couple...',
              filled: true,
              fillColor: MasroufiColors.canvas,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _recordAsExpense,
            activeColor: MasroufiColors.emeraldMa,
            title: const Text(
              'Enregistrer aussi dans les dépenses Épargne du mois',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            onChanged: (v) => setState(() => _recordAsExpense = v ?? false),
          ),
          const SizedBox(height: 8),
          FilledButton(
            key: const Key('confirm_contribute_button'),
            onPressed: _submit,
            style: FilledButton.styleFrom(
              backgroundColor: MasroufiColors.emeraldMa,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text(
              'Valider le versement',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
