import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'workfit_state.dart';

const ink = Color(0xff111827);
const coral = Color(0xfffe755d);
const gutter = EdgeInsets.symmetric(horizontal: 24);

extension WorkFitStyle on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Color get canvas => Theme.of(this).scaffoldBackgroundColor;
  Color get inkColor => isDark ? Colors.white : ink;
  Color get muted => isDark ? const Color(0xff9ca3af) : const Color(0xff6b7280);
  Color get border =>
      isDark ? const Color(0xff374151) : const Color(0xffe5e7eb);
  Color get panel => isDark ? const Color(0xff1c2431) : const Color(0xfff9fafb);
  Color get accent =>
      isDark ? const Color(0xfffea08f) : const Color(0xffb83f2b);
  Color get blush => isDark ? const Color(0xff34252a) : const Color(0xfffff2f0);
  Color get action => isDark ? Colors.white : ink;
  Color get onAction => isDark ? ink : Colors.white;
}

ThemeData workFitTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final text = dark ? Colors.white : ink;
  final surface = dark ? ink : Colors.white;
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: coral, brightness: brightness)
        .copyWith(
          primary: coral,
          onPrimary: ink,
          surface: surface,
          onSurface: text,
        ),
    scaffoldBackgroundColor: surface,
    canvasColor: surface,
    splashFactory: InkRipple.splashFactory,
    dividerColor: dark ? const Color(0xff374151) : const Color(0xffe5e7eb),
    textTheme: (dark ? ThemeData.dark() : ThemeData.light()).textTheme.apply(
      bodyColor: text,
      displayColor: text,
    ),
  );
}

SystemUiOverlayStyle systemBars(BuildContext context, {bool photo = false}) {
  final dark = context.isDark || photo;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
    statusBarBrightness: dark ? Brightness.dark : Brightness.light,
    systemNavigationBarColor: context.canvas,
    systemNavigationBarIconBrightness: context.isDark
        ? Brightness.light
        : Brightness.dark,
    systemNavigationBarDividerColor: Colors.transparent,
    systemNavigationBarContrastEnforced: false,
  );
}

class PageShell extends StatelessWidget {
  const PageShell({
    super.key,
    required this.body,
    this.title,
    this.tab,
    this.trailing,
    this.back = true,
    this.footer,
    this.background,
    this.floatingAction,
  });

  final Widget body;
  final String? title;
  final Screen? tab;
  final Widget? trailing;
  final bool back;
  final Widget? footer;
  final Color? background;
  final Widget? floatingAction;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: systemBars(context),
    child: Scaffold(
      backgroundColor: background,
      body: SafeArea(
        bottom: tab == null && footer == null,
        child: Column(
          children: [
            if (title != null) TopBar(title!, back: back, trailing: trailing),
            Expanded(child: body),
          ],
        ),
      ),
      floatingActionButton: floatingAction,
      bottomNavigationBar: tab == null
          ? (footer == null ? null : SafeArea(top: false, child: footer!))
          : BottomTabs(selected: tab!),
    ),
  );
}

class TopBar extends StatelessWidget {
  const TopBar(this.title, {super.key, this.back = true, this.trailing});
  final String title;
  final bool back;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    height: 69,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: context.canvas,
      border: Border(
        bottom: BorderSide(color: context.border.withValues(alpha: .5)),
      ),
    ),
    child: Row(
      children: [
        SizedBox(width: 48, child: back ? const BackButton() : null),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
          ),
        ),
        SizedBox(width: 48, child: trailing),
      ],
    ),
  );
}

class BottomTabs extends StatelessWidget {
  const BottomTabs({super.key, required this.selected});
  final Screen selected;
  static const tabs = [
    (Screen.home, Icons.home_rounded, 'Home'),
    (Screen.search, Icons.search_rounded, 'Search'),
    (Screen.discover, Icons.explore_rounded, 'Discover'),
    (Screen.calendar, Icons.calendar_month_rounded, 'Calendar'),
    (Screen.profile, Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) => Material(
    color: context.canvas,
    elevation: 8,
    borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.only(left: 12, right: 12, bottom: 6),
      child: SizedBox(
        height: 62,
        child: Row(
          children: [
            for (final (screen, icon, text) in tabs)
              Expanded(
                child: Center(
                  child: IconButton(
                    tooltip: text,
                    isSelected: screen == selected,
                    style: IconButton.styleFrom(
                      backgroundColor: screen == selected
                          ? context.blush
                          : null,
                      foregroundColor: screen == selected
                          ? context.accent
                          : context.inkColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => context.selectTab(screen),
                    icon: Icon(icon, size: 24),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.label,
    this.onPressed, {
    super.key,
    this.secondary = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool secondary;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 54,
    child: FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: secondary ? context.canvas : context.action,
        foregroundColor: secondary ? context.inkColor : context.onAction,
        disabledBackgroundColor: context.panel,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: secondary ? BorderSide(color: context.border) : BorderSide.none,
        ),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.onMore});
  final String title;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      if (onMore != null)
        InkWell(
          onTap: onMore,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'See all',
              style: TextStyle(
                color: context.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
    ],
  );
}

class Photo extends StatelessWidget {
  const Photo(
    this.asset, {
    super.key,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });
  final String asset;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/$asset.webp',
    width: double.infinity,
    height: double.infinity,
    fit: fit,
    alignment: alignment,
  );
}

class Avatar extends StatelessWidget {
  const Avatar(this.asset, {super.key, this.size = 44});
  final String asset;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: context.blush),
    clipBehavior: Clip.antiAlias,
    child: Photo(asset, alignment: const Alignment(0, -.32)),
  );
}

class SegmentBar extends StatelessWidget {
  const SegmentBar(this.options, this.selected, this.onSelect, {super.key});
  final List<String> options;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Container(
    height: 44,
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: context.panel,
      border: Border.all(color: context.border.withValues(alpha: .5)),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        for (var index = 0; index < options.length; index++)
          Expanded(
            child: Semantics(
              selected: selected == index,
              button: true,
              child: Material(
                color: selected == index ? context.action : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelect(index),
                  child: Center(
                    child: Text(
                      options[index],
                      style: TextStyle(
                        color: selected == index
                            ? context.onAction
                            : context.muted,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class WorkFitField extends StatelessWidget {
  const WorkFitField(
    this.label,
    this.controller, {
    super.key,
    this.hint,
    this.leading,
    this.trailing,
    this.keyboardType,
    this.obscure = false,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.action,
  });
  final String label;
  final TextEditingController controller;
  final String? hint;
  final Widget? leading;
  final Widget? trailing;
  final TextInputType? keyboardType;
  final bool obscure;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? action;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (label.isNotEmpty) ...[
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        const SizedBox(height: 8),
      ],
      TextFormField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboardType,
        validator: validator,
        onChanged: onChanged,
        onFieldSubmitted: onSubmitted,
        textInputAction: action,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: context.muted, fontSize: 14),
          prefixIcon: leading,
          suffixIcon: trailing,
          filled: true,
          fillColor: context.panel.withValues(alpha: .5),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(11),
            borderSide: BorderSide(color: context.border),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(11)),
        ),
      ),
    ],
  );
}

void showNotice(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

Future<T?> showWorkFitSheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      backgroundColor: context.canvas,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) => SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            0,
            24,
            16 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(child: child),
        ),
      ),
    );
