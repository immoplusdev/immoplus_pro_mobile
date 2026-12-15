import 'package:flutter/material.dart';
import 'package:immoplus_pro/constantes/app_colors.dart';
import 'package:immoplus_pro/features/referral/data/pro_referral_models.dart';
import 'package:immoplus_pro/features/referral/data/pro_referral_repository.dart';
import 'package:immoplus_pro/features/referral/pages/pro_referral_recognized_page.dart';

/// Champ « Code d'invitation professionnel (facultatif) » pour les écrans
/// d'inscription Pro Particulier et Pro Entreprise (Capture 2).
class ProReferralCodeField extends StatefulWidget {
  const ProReferralCodeField({
    super.key,
    required this.onValidatedCodeChanged,
    this.onContinueWithoutCode,
  });

  final ValueChanged<String?> onValidatedCodeChanged;
  final VoidCallback? onContinueWithoutCode;

  @override
  State<ProReferralCodeField> createState() => _ProReferralCodeFieldState();
}

class _ProReferralCodeFieldState extends State<ProReferralCodeField> {
  static const Color _kBrandBlue = Color(0xFF213EEB);
  static const Color _kValidColor = Color(0xFF16A34A);
  static const Color _kValidBg = Color(0xFFECFDF5);
  static const Color _kInvalidColor = Color(0xFFDC2626);
  static const Color _kInvalidBg = Color(0xFFFEF2F2);
  static const Color _kBorderNeutral = Color(0xFFDDE1EA);
  static const Color _kTitleColor = Color(0xFF121826);
  static const Color _kMutedColor = Color(0xFF6B7280);

  final TextEditingController _controller = TextEditingController();
  final ProReferralRepository _repository = ProReferralRepository();

  bool _isLoading = false;
  bool _isExpanded = false;
  ProReferralValidationResult? _result;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _validate() async {
    final code = _controller.text.trim().toUpperCase();
    if (code.isEmpty || _isLoading) return;

    FocusScope.of(context).unfocus();
    setState(() => _isLoading = true);

    try {
      final result = await _repository.validateCode(code);
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _result = result;
      });

      if (result.valid) {
        final validatedCode = (result.code != null && result.code!.isNotEmpty)
            ? result.code!
            : code;
        widget.onValidatedCodeChanged(validatedCode);

        await Navigator.of(context).push<bool>(
          MaterialPageRoute<bool>(
            builder: (_) => ProReferralRecognizedPage(validation: result),
          ),
        );
      } else {
        widget.onValidatedCodeChanged(null);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _result = ProReferralValidationResult.invalid(
          code: code,
          reason: 'VALIDATION_ERROR',
        );
      });
      widget.onValidatedCodeChanged(null);
    }
  }

  void _clear() {
    FocusScope.of(context).unfocus();
    _controller.clear();
    setState(() {
      _isLoading = false;
      _result = null;
    });
    widget.onValidatedCodeChanged(null);
  }

  void _toggleExpanded(bool expanded) {
    if (!expanded && (_controller.text.isNotEmpty || _result != null)) {
      _clear();
    }
    setState(() => _isExpanded = expanded);
  }

  String _invalidMessage() {
    final typed = _controller.text.trim().toUpperCase();
    final reason = (_result?.reason ?? '').toUpperCase();
    final looksLikeClientCode = !typed.startsWith('PRO-') ||
        reason.contains('CLIENT') ||
        reason.contains('CUSTOMER') ||
        reason.contains('PROGRAM');

    if (looksLikeClientCode) {
      return "Ce code est un code client. Saisissez un code d'invitation professionnel (PRO-...). Aucun lien de parrainage n'est créé.";
    }
    return "Ce code d'invitation professionnel est invalide ou désactivé. Aucun lien de parrainage n'est créé.";
  }

  @override
  Widget build(BuildContext context) {
    final isValid = _result?.valid == true;
    final isInvalid = _result != null && !_result!.valid;
    final hasText = _controller.text.trim().isNotEmpty;

    final Color borderColor = isValid
        ? _kValidColor
        : isInvalid
            ? _kInvalidColor
            : _kBorderNeutral;
    final Color fillColor = isValid
        ? _kValidBg
        : isInvalid
            ? _kInvalidBg
            : Colors.white;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => _toggleExpanded(!_isExpanded),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 22,
                    height: 22,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color:
                          _isExpanded ? AppColors.primary : Colors.transparent,
                      border: Border.all(
                        color: _isExpanded
                            ? AppColors.primary
                            : AppColors.primary.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                    ),
                    child: _isExpanded
                        ? const Icon(Icons.check_rounded,
                            size: 16, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      "J'ai un code de parrainage",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: _kTitleColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _isExpanded
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 4, bottom: 8),
                        child: Text(
                          "Code d'invitation professionnel",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                      ),
                      Container(
                        height: 52,
                        decoration: BoxDecoration(
                          color: fillColor,
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: borderColor,
                            width: (isValid || isInvalid) ? 1.5 : 1,
                          ),
                        ),
                        padding: const EdgeInsets.only(left: 18, right: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                readOnly: isValid,
                                textCapitalization:
                                    TextCapitalization.characters,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) {
                                  if (!isValid) _validate();
                                },
                                onChanged: (_) {
                                  if (_result != null) {
                                    setState(() => _result = null);
                                    widget.onValidatedCodeChanged(null);
                                  } else {
                                    setState(() {});
                                  }
                                },
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w500,
                                  color: _kTitleColor,
                                ),
                                decoration: InputDecoration(
                                  hintText: 'PRO-XXXXXXX',
                                  hintStyle: TextStyle(
                                    color: Colors.grey.shade400,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w400,
                                  ),
                                  filled: false,
                                  fillColor: Colors.transparent,
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  focusedErrorBorder: InputBorder.none,
                                  isCollapsed: true,
                                ),
                              ),
                            ),
                            if (isValid) ...[
                              const Icon(
                                Icons.check_rounded,
                                size: 16,
                                color: _kValidColor,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Valide',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: _kValidColor,
                                ),
                              ),
                              IconButton(
                                onPressed: _clear,
                                tooltip: 'Retirer le code',
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: _kMutedColor,
                                ),
                              ),
                            ] else if (isInvalid)
                              IconButton(
                                onPressed: _clear,
                                tooltip: 'Effacer',
                                icon: const Icon(
                                  Icons.cancel_outlined,
                                  size: 20,
                                  color: _kInvalidColor,
                                ),
                              )
                            else
                              SizedBox(
                                height: 38,
                                child: ElevatedButton(
                                  onPressed: (!hasText || _isLoading)
                                      ? null
                                      : _validate,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _kBrandBlue,
                                    foregroundColor: Colors.white,
                                    disabledBackgroundColor:
                                        _kBrandBlue.withValues(alpha: 0.45),
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 18),
                                    shape: const StadiumBorder(),
                                  ),
                                  child: _isLoading
                                      ? const SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text(
                                          'Valider',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (isValid)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 1),
                              child: Icon(
                                Icons.check_rounded,
                                size: 15,
                                color: _kValidColor,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                (_result?.referrerName ?? '').isNotEmpty
                                    ? 'Code reconnu · Parrain : ${_result!.referrerName}.'
                                    : "Code d'invitation professionnel reconnu.",
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w500,
                                  color: _kValidColor,
                                ),
                              ),
                            ),
                          ],
                        )
                      else if (isInvalid) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 1),
                              child: Icon(
                                Icons.cancel_outlined,
                                size: 15,
                                color: _kInvalidColor,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _invalidMessage(),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  height: 1.35,
                                  fontWeight: FontWeight.w500,
                                  color: _kInvalidColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (widget.onContinueWithoutCode != null) ...[
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.center,
                            child: TextButton(
                              onPressed: () {
                                _clear();
                                widget.onContinueWithoutCode!();
                              },
                              child: const Text(
                                'Continuer sans code',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: _kBrandBlue,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ] else
                        const Text(
                          "Seuls les codes d'invitation PRO sont acceptés.",
                          style: TextStyle(
                            fontSize: 12,
                            color: _kMutedColor,
                          ),
                        ),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
