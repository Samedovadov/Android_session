import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/job.dart';
import '../../providers/app_state.dart';

class ApplicationFormScreen extends StatefulWidget {
  const ApplicationFormScreen({super.key, required this.job});
  final Job job;
  @override
  State<ApplicationFormScreen> createState() => _ApplicationFormScreenState();
}

class _ApplicationFormScreenState extends State<ApplicationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _messageController;
  late final TextEditingController _priceController;
  late final TextEditingController _daysController;
  bool _saving = false;

  String? _validatePrice(String? value) {
    final price = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
    if (price == null || !price.isFinite || price <= 0) {
      return 'Введите цену больше нуля';
    }
    return null;
  }

  String? _validateDays(String? value) {
    final days = int.tryParse((value ?? '').trim());
    if (days == null || days < 1 || days > 365) {
      return 'Укажите от 1 до 365 дней';
    }
    return null;
  }

  String? _validateMessage(String? value) {
    if ((value?.trim().length ?? 0) < 10) {
      return 'Напишите хотя бы 10 символов';
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    final saved = context.read<AppState>().applicationFor(widget.job.id);
    _messageController = TextEditingController(text: saved?.message ?? '');
    _priceController = TextEditingController(
      text: (saved?.price ?? widget.job.budget).toString(),
    );
    _daysController = TextEditingController(
      text: (saved?.days ?? 7).toString(),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await context.read<AppState>().prepareApplication(
        widget.job,
        _messageController.text,
        price: double.parse(_priceController.text.trim().replaceAll(',', '.')),
        days: int.parse(_daysController.text.trim()),
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось сохранить отклик')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    _priceController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Подготовить отклик')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    widget.job.title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(widget.job.client),
                  Text('Бюджет заказчика: ${widget.job.budgetLabel}'),
                  const SizedBox(height: 20),
                  const Text(
                    'Отклик сохранится на этом устройстве. Заказчику он не отправляется.',
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _priceController,
                    enabled: !_saving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Ваша цена, ₸',
                    ),
                    validator: _validatePrice,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _daysController,
                    enabled: !_saving,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Срок, дней'),
                    validator: _validateDays,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _messageController,
                    enabled: !_saving,
                    minLines: 4,
                    maxLines: 8,
                    maxLength: 1000,
                    decoration: const InputDecoration(
                      labelText: 'Ваше предложение',
                      alignLabelWithHint: true,
                      hintText:
                          'Расскажите об опыте и как вы выполните проект.',
                    ),
                    validator: _validateMessage,
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(_saving ? 'Сохранение…' : 'Сохранить отклик'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
