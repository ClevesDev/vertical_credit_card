import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../internal/card_palette.dart';
import '../models/card_brand.dart';
import 'brand_logo.dart';

/// Visual styling options for the fields rendered inside [VerticalCardInputForm].
class CardInputFieldDecoration {
  /// Background fill color of each input field container.
  final Color fillColor;

  /// Corner radius of each input field container.
  final BorderRadius borderRadius;

  /// Border color when the input field is unfocused.
  final Color borderColor;

  /// Border color when the input field has focus.
  final Color focusedBorderColor;

  /// Border stroke width when the input field is unfocused.
  final double borderWidth;

  /// Border stroke width when the input field has focus.
  final double focusedBorderWidth;

  /// Inner padding around the field content.
  final EdgeInsetsGeometry contentPadding;

  /// Optional override for field label typography.
  final TextStyle? labelStyle;

  /// Optional override for placeholder hint typography.
  final TextStyle? hintStyle;

  /// Caret cursor color inside the editable text field.
  final Color cursorColor;

  /// Creates a [CardInputFieldDecoration] with fintech dark defaults.
  const CardInputFieldDecoration({
    this.fillColor = const Color(0xFF141722),
    this.borderRadius = const BorderRadius.all(Radius.circular(12)),
    this.borderColor = const Color(0x1AFFFFFF),
    this.focusedBorderColor = CardColors.cyanAccent,
    this.borderWidth = 1.0,
    this.focusedBorderWidth = 1.5,
    this.contentPadding =
        const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    this.labelStyle,
    this.hintStyle,
    this.cursorColor = CardColors.cyanAccent,
  });
}

/// Interactive checkout input form designed specifically to synchronize with a [VerticalCard].
///
/// Features automatic card number grouping (4-4-4-4), expiry date slash formatting (MM/YY),
/// real-time card brand detection, and an **auto-flip callback** triggered whenever the user focuses
/// or unfocuses the CVV field.
class VerticalCardInputForm extends StatefulWidget {
  /// Controller for the card number field.
  final TextEditingController? cardNumberController;

  /// Controller for the cardholder name field.
  final TextEditingController? cardHolderController;

  /// Controller for the expiration date field.
  final TextEditingController? expiryDateController;

  /// Controller for the CVV verification code field.
  final TextEditingController? cvvController;

  /// Callback notified whenever the card number changes.
  final ValueChanged<String>? onCardNumberChanged;

  /// Callback notified whenever the cardholder name changes.
  final ValueChanged<String>? onCardHolderChanged;

  /// Callback notified whenever the expiry date changes.
  final ValueChanged<String>? onExpiryChanged;

  /// Callback notified whenever the CVV changes.
  final ValueChanged<String>? onCvvChanged;

  /// Callback notified when the detected card network brand changes.
  final ValueChanged<CardBrand>? onBrandChanged;

  /// Callback notified whenever the CVV field gains focus (true) or loses focus (false).
  /// Ideal for synchronizing with [VerticalCard.isFlipped].
  final ValueChanged<bool>? onCvvFocusChanged;

  /// Custom decoration styling for the text fields.
  final CardInputFieldDecoration? fieldDecoration;

  /// Primary text style for input text.
  final TextStyle? textStyle;

  /// Label text style.
  final TextStyle? labelStyle;

  /// Spacing between input fields.
  final double fieldSpacing;

  /// Creates a [VerticalCardInputForm].
  const VerticalCardInputForm({
    super.key,
    this.cardNumberController,
    this.cardHolderController,
    this.expiryDateController,
    this.cvvController,
    this.onCardNumberChanged,
    this.onCardHolderChanged,
    this.onExpiryChanged,
    this.onCvvChanged,
    this.onBrandChanged,
    this.onCvvFocusChanged,
    this.fieldDecoration,
    this.textStyle,
    this.labelStyle,
    this.fieldSpacing = 16.0,
  });

  @override
  State<VerticalCardInputForm> createState() => _VerticalCardInputFormState();
}

class _VerticalCardInputFormState extends State<VerticalCardInputForm> {
  late final TextEditingController _cardNumberController;
  late final TextEditingController _cardHolderController;
  late final TextEditingController _expiryDateController;
  late final TextEditingController _cvvController;

  final FocusNode _cardNumberFocusNode = FocusNode();
  final FocusNode _cardHolderFocusNode = FocusNode();
  final FocusNode _expiryFocusNode = FocusNode();
  final FocusNode _cvvFocusNode = FocusNode();
  CardBrand _detectedBrand = CardBrand.generic;

  @override
  void initState() {
    super.initState();
    _cardNumberController =
        widget.cardNumberController ?? TextEditingController();
    _cardHolderController =
        widget.cardHolderController ?? TextEditingController();
    _expiryDateController =
        widget.expiryDateController ?? TextEditingController();
    _cvvController = widget.cvvController ?? TextEditingController();

    _cvvFocusNode.addListener(_handleCvvFocus);
  }

  void _handleCvvFocus() {
    widget.onCvvFocusChanged?.call(_cvvFocusNode.hasFocus);
  }

  @override
  void dispose() {
    _cvvFocusNode.removeListener(_handleCvvFocus);
    _cardNumberFocusNode.dispose();
    _cardHolderFocusNode.dispose();
    _expiryFocusNode.dispose();
    _cvvFocusNode.dispose();
    if (widget.cardNumberController == null) _cardNumberController.dispose();
    if (widget.cardHolderController == null) _cardHolderController.dispose();
    if (widget.expiryDateController == null) _expiryDateController.dispose();
    if (widget.cvvController == null) _cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final decoration =
        widget.fieldDecoration ?? const CardInputFieldDecoration();
    final style = widget.textStyle ??
        const TextStyle(
          color: CardColors.white,
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
        );
    final labelStyle = widget.labelStyle ??
        decoration.labelStyle ??
        TextStyle(
          color: CardColors.white.withValues(alpha: 0.6),
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
        );
    final hintStyle = decoration.hintStyle ??
        TextStyle(
          color: CardColors.white.withValues(alpha: 0.25),
          fontSize: 13.5,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Card Number Field
        _CardEditableField(
          controller: _cardNumberController,
          focusNode: _cardNumberFocusNode,
          keyboardType: TextInputType.number,
          style: style,
          labelText: 'Card Number',
          hintText: '0000 0000 0000 0000',
          labelStyle: labelStyle,
          hintStyle: hintStyle,
          decoration: decoration,
          prefixIcon: const Icon(
            CardIcons.creditCardRounded,
            size: 20,
            color: CardColors.cyanAccent,
          ),
          suffixIcon: Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: BrandLogo(brand: _detectedBrand, height: 22),
          ),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(16),
            CardNumberInputFormatter(),
          ],
          onChanged: (val) {
            final brand = CardBrand.detect(val);
            if (brand != _detectedBrand) {
              setState(() => _detectedBrand = brand);
              widget.onBrandChanged?.call(brand);
            }
            widget.onCardNumberChanged?.call(val);
          },
        ),

        SizedBox(height: widget.fieldSpacing),

        // 2. Cardholder Name Field
        _CardEditableField(
          controller: _cardHolderController,
          focusNode: _cardHolderFocusNode,
          keyboardType: TextInputType.name,
          textCapitalization: TextCapitalization.characters,
          style: style,
          labelText: 'Cardholder Name',
          hintText: 'ELENA ROJAS',
          labelStyle: labelStyle,
          hintStyle: hintStyle,
          decoration: decoration,
          prefixIcon: const Icon(
            CardIcons.personOutlineRounded,
            size: 20,
            color: CardColors.white54,
          ),
          inputFormatters: [
            LengthLimitingTextInputFormatter(26),
          ],
          onChanged: (val) => widget.onCardHolderChanged?.call(val),
        ),

        SizedBox(height: widget.fieldSpacing),

        // 3. Row for Expiry Date & CVV
        Row(
          children: [
            // Expiration Date
            Expanded(
              child: _CardEditableField(
                controller: _expiryDateController,
                focusNode: _expiryFocusNode,
                keyboardType: TextInputType.number,
                style: style,
                labelText: 'Expires',
                hintText: 'MM/YY',
                labelStyle: labelStyle,
                hintStyle: hintStyle,
                decoration: decoration,
                prefixIcon: const Icon(
                  CardIcons.calendarTodayOutlined,
                  size: 18,
                  color: CardColors.white54,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                  CardExpiryInputFormatter(),
                ],
                onChanged: (val) => widget.onExpiryChanged?.call(val),
              ),
            ),

            const SizedBox(width: 14),

            // CVV / CVC
            Expanded(
              child: _CardEditableField(
                controller: _cvvController,
                focusNode: _cvvFocusNode,
                keyboardType: TextInputType.number,
                obscureText: true,
                style: style,
                labelText: 'CVV / CVC',
                hintText: '•••',
                labelStyle: labelStyle,
                hintStyle: hintStyle,
                decoration: decoration,
                prefixIcon: const Icon(
                  CardIcons.lockOutlineRounded,
                  size: 18,
                  color: CardColors.amberAccent,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                onChanged: (val) => widget.onCvvChanged?.call(val),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CardEditableField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final TextInputType keyboardType;
  final TextCapitalization textCapitalization;
  final bool obscureText;
  final TextStyle style;
  final String labelText;
  final String hintText;
  final TextStyle labelStyle;
  final TextStyle hintStyle;
  final CardInputFieldDecoration decoration;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;

  const _CardEditableField({
    required this.controller,
    required this.focusNode,
    required this.keyboardType,
    required this.style,
    required this.labelText,
    required this.hintText,
    required this.labelStyle,
    required this.hintStyle,
    required this.decoration,
    this.textCapitalization = TextCapitalization.none,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.inputFormatters,
    this.onChanged,
  });

  @override
  State<_CardEditableField> createState() => _CardEditableFieldState();
}

class _CardEditableFieldState extends State<_CardEditableField> {
  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFieldStateChanged);
    widget.controller.addListener(_onFieldStateChanged);
  }

  @override
  void didUpdateWidget(covariant _CardEditableField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode.removeListener(_onFieldStateChanged);
      widget.focusNode.addListener(_onFieldStateChanged);
    }
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onFieldStateChanged);
      widget.controller.addListener(_onFieldStateChanged);
    }
  }

  void _onFieldStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFieldStateChanged);
    widget.controller.removeListener(_onFieldStateChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFocused = widget.focusNode.hasFocus;
    final hasText = widget.controller.text.isNotEmpty;
    final deco = widget.decoration;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => widget.focusNode.requestFocus(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: deco.contentPadding,
        decoration: BoxDecoration(
          color: deco.fillColor,
          borderRadius: deco.borderRadius,
          border: Border.all(
            color: isFocused ? deco.focusedBorderColor : deco.borderColor,
            width: isFocused ? deco.focusedBorderWidth : deco.borderWidth,
          ),
        ),
        child: Row(
          children: [
            if (widget.prefixIcon != null) ...[
              widget.prefixIcon!,
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.labelText,
                    style: isFocused
                        ? widget.labelStyle.copyWith(
                            color: deco.focusedBorderColor,
                          )
                        : widget.labelStyle,
                  ),
                  const SizedBox(height: 3),
                  Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      if (!hasText)
                        IgnorePointer(
                          child: Text(
                            widget.hintText,
                            style: widget.hintStyle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      EditableText(
                        controller: widget.controller,
                        focusNode: widget.focusNode,
                        style: widget.style,
                        cursorColor: deco.cursorColor,
                        backgroundCursorColor: const Color(0xFF4B5563),
                        keyboardType: widget.keyboardType,
                        textCapitalization: widget.textCapitalization,
                        obscureText: widget.obscureText,
                        inputFormatters: widget.inputFormatters,
                        maxLines: 1,
                        onChanged: widget.onChanged,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (widget.suffixIcon != null) widget.suffixIcon!,
          ],
        ),
      ),
    );
  }
}

/// Custom [TextInputFormatter] that automatically formats digits into 4-character chunks.
class CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text.replaceAll(' ', '');
    if (text.isEmpty) return newValue;

    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      final nonZeroIndex = i + 1;
      if (nonZeroIndex % 4 == 0 && nonZeroIndex != text.length) {
        buffer.write(' ');
      }
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// Custom [TextInputFormatter] that automatically inserts a slash after the 2-digit month (MM/YY).
class CardExpiryInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final newText = newValue.text.replaceAll('/', '');
    if (newText.isEmpty) return newValue;

    final buffer = StringBuffer();
    for (int i = 0; i < newText.length; i++) {
      buffer.write(newText[i]);
      if (i == 1 && newText.length > 2) {
        buffer.write('/');
      }
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
