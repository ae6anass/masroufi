import 'package:flutter/material.dart';
import '../data/initial_data.dart';
import '../models/models.dart';
import '../services/budget_service.dart';
import '../theme/masroufi_theme.dart';
import '../utils/formatters.dart';
import '../utils/icon_mapper.dart';

/// Bottom sheet de création ou d'édition d'une catégorie (`Categorie`).
class CategoryModalSheet extends StatefulWidget {
  final BudgetService service;
  final Categorie? existing;
  final bool defaultEstProvision;

  const CategoryModalSheet({
    super.key,
    required this.service,
    this.existing,
    required this.defaultEstProvision,
  });

  static Future<void> show(
    BuildContext context, {
    required BudgetService service,
    Categorie? existing,
    bool defaultEstProvision = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CategoryModalSheet(
        service: service,
        existing: existing,
        defaultEstProvision: defaultEstProvision,
      ),
    );
  }

  @override
  State<CategoryModalSheet> createState() => _CategoryModalSheetState();
}

class _CategoryModalSheetState extends State<CategoryModalSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _limitCtrl;
  late bool _estProvision;
  late String _selectedIcon;
  late String _selectedColorHex;

  @override
  void initState() {
    super.initState();
    final cat = widget.existing;
    _nameCtrl = TextEditingController(text: cat?.nom ?? '');
    _limitCtrl = TextEditingController(
      text: (cat?.plafondMensuel ?? 500).round().toString(),
    );
    _estProvision = cat?.estProvision ?? widget.defaultEstProvision;
    _selectedIcon = cat?.iconeCode ?? 'shopping-bag';
    _selectedColorHex =
        cat?.couleurHex ?? InitialMasroufiData.chartPaletteHex.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _limitCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final name = _nameCtrl.text.trim();
    final limit = (double.tryParse(_limitCtrl.text.replaceAll(',', '.').trim()) ?? 500)
        .clamp(50, 50000)
        .toDouble();
    final messenger = ScaffoldMessenger.of(context);

    if (widget.existing != null) {
      widget.service.modifierCategorie(
        widget.existing!.copyWith(
          nom: name,
          estProvision: _estProvision,
          plafondMensuel: limit,
          iconeCode: _selectedIcon,
          couleurHex: _selectedColorHex,
        ),
      );
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Catégorie « $name » mise à jour')),
      );
    } else {
      widget.service.ajouterCategorie(
        nom: name,
        iconeCode: _selectedIcon,
        couleurHex: _selectedColorHex,
        estProvision: _estProvision,
        plafondMensuel: limit,
      );
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Catégorie « $name » créée')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    widget.existing != null
                        ? 'Modifier la catégorie'
                        : 'Nouvelle catégorie',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: MasroufiColors.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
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
                      'Nom de la catégorie',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.ink,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _nameCtrl,
                      maxLength: 24,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: 'Ex : Téléphone & Fibre, Sport...',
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
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nom requis'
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
                                'Type',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: MasroufiColors.ink,
                                ),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<bool>(
                                initialValue: _estProvision,
                                isExpanded: true,
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: MasroufiColors.canvas,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 10),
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
                                items: const [
                                  DropdownMenuItem(
                                    value: false,
                                    child: Text('Courantes',
                                        style: TextStyle(fontSize: 13)),
                                  ),
                                  DropdownMenuItem(
                                    value: true,
                                    child: Text('Provisions',
                                        style: TextStyle(fontSize: 13)),
                                  ),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _estProvision = val);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Plafond (MAD)',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: MasroufiColors.ink,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _limitCtrl,
                                keyboardType: TextInputType.number,
                                style: const TextStyle(fontSize: 13),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: MasroufiColors.canvas,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 12),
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
                                validator: (v) {
                                  final parsed = double.tryParse(
                                      (v ?? '').replaceAll(',', '.').trim());
                                  if (parsed == null || parsed < 50) {
                                    return 'Min. 50 MAD';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
                    const SizedBox(height: 14),
                    const Text(
                      'Choisir une icône',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: MasroufiColors.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: MasroufiIcons.availableCodes.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 6,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      itemBuilder: (_, idx) {
                        final code = MasroufiIcons.availableCodes[idx];
                        final selected = code == _selectedIcon;
                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => setState(() => _selectedIcon = code),
                          child: Container(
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
                            child: Icon(
                              MasroufiIcons.fromCode(code),
                              size: 18,
                              color: selected
                                  ? MasroufiColors.emeraldMa
                                  : MasroufiColors.muted,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    FilledButton(
                      onPressed: _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: MasroufiColors.emeraldMa,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Enregistrer la catégorie',
                        style: TextStyle(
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
