import 'package:material_ui/material_ui.dart';
import '../data/models.dart';
import '../data/supabase_api.dart';
import '../theme/app_theme.dart';
import 'shared_components.dart';

Future<void> showQuickEnquiryDialog(
  BuildContext context, {
  required SiteShellData shell,
  String? preselectedProduct,
  String sourcePage = 'header',
}) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => _QuickEnquiryDialog(
      shell: shell,
      preselectedProduct: preselectedProduct,
      sourcePage: sourcePage,
    ),
  );
}

class _QuickEnquiryDialog extends StatefulWidget {
  const _QuickEnquiryDialog({
    required this.shell,
    this.preselectedProduct,
    required this.sourcePage,
  });

  final SiteShellData shell;
  final String? preselectedProduct;
  final String sourcePage;

  @override
  State<_QuickEnquiryDialog> createState() => _QuickEnquiryDialogState();
}

class _QuickEnquiryDialogState extends State<_QuickEnquiryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();

  String? _selectedProduct;
  bool _submitting = false;
  bool _submitted = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _selectedProduct = widget.preselectedProduct;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _cityCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      await SupabaseApi.instance.submitEnquiry(
        EnquirySubmission(
          enquiryType: widget.preselectedProduct != null
              ? 'product_enquiry'
              : 'quick_enquiry',
          fullName: _nameCtrl.text,
          phone: _phoneCtrl.text,
          email: _emailCtrl.text,
          cityState: _cityCtrl.text,
          interestedIn: _selectedProduct,
          message: _messageCtrl.text,
          sourcePage: widget.sourcePage,
        ),
      );
      if (mounted) {
        setState(() {
          _submitting = false;
          _submitted = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final productOptions = {
      ...widget.shell.footerProducts.map((p) => p.name),
      if (widget.preselectedProduct != null) widget.preselectedProduct!,
      'Dealership / Bulk Order',
    }.toList();

    return Dialog(
      backgroundColor: AppColors.cardBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: _submitted
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.brandGreenSoft,
                      child: Icon(
                        Icons.check_rounded,
                        color: AppColors.brandGreen,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Enquiry Submitted!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Thank you! Our team at ${widget.shell.settings.brandName} ${widget.shell.settings.brandHighlight} has received your request and will contact you within 24 hours.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textBody, fontSize: 13.5),
                    ),
                    const SizedBox(height: 20),
                    OrangeGradientButton(
                      label: 'Close',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                )
              : SingleChildScrollView(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'QUICK ENQUIRY',
                                    style: TextStyle(
                                      color: AppColors.brandOrange,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Get Today\'s Best Quote',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _nameCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Your Name *',
                            prefixIcon: Icon(Icons.person_outline, size: 18),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().length < 2) ? 'Enter your name' : null,
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _phoneCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Phone Number *',
                            prefixIcon: Icon(Icons.phone_outlined, size: 18),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().length < 7) ? 'Enter a valid phone number' : null,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _emailCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  prefixIcon: Icon(Icons.email_outlined, size: 18),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _cityCtrl,
                                decoration: const InputDecoration(
                                  labelText: 'City / State',
                                  prefixIcon: Icon(Icons.location_on_outlined, size: 18),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedProduct,
                          decoration: const InputDecoration(
                            labelText: 'Interested In',
                            prefixIcon: Icon(Icons.layers_outlined, size: 18),
                          ),
                          items: productOptions
                              .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                              .toList(),
                          onChanged: (v) => setState(() => _selectedProduct = v),
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _messageCtrl,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Requirement / Quantity',
                            hintText: 'E.g. 50 sheets of 18mm BWP Marine Ply...',
                          ),
                        ),
                        if (_error != null) ...[
                          const SizedBox(height: 10),
                          Text(
                            _error!,
                            style: const TextStyle(color: Colors.red, fontSize: 12.5),
                          ),
                        ],
                        const SizedBox(height: 18),
                        OrangeGradientButton(
                          label: 'Submit Enquiry',
                          trailingIcon: Icons.send_rounded,
                          fullWidth: true,
                          borderRadius: 8,
                          isLoading: _submitting,
                          onPressed: _submit,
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
