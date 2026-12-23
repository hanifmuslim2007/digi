import 'package:flutter/material.dart';

import '../config/app_theme.dart';

class CustomSearchBar extends StatelessWidget {
  const CustomSearchBar({
    super.key,
    this.onChanged,
    this.controller,
    this.focusNode,
  });

  final ValueChanged<String>? onChanged;

  /// Controller opsional agar halaman pemanggil dapat mengosongkan teks
  /// pencarian secara programatis (misalnya tombol atur ulang filter).
  final TextEditingController? controller;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final pal = context.palette;
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: ShapeDecoration(
        color: pal.inputBackground,
        shape: RoundedRectangleBorder(
          side: BorderSide(color: pal.border),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: pal.iconColor, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              key: const Key('game-search-field'),
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              style: TextStyle(color: pal.text, fontSize: 14),
              cursorColor: pal.accent,
              decoration: InputDecoration(
                hintText: 'Cari game yang kamu inginkan...',
                hintStyle: TextStyle(color: pal.textSubtle, fontSize: 13),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            height: 22,
            child: VerticalDivider(width: 1, thickness: 1, color: pal.border),
          ),
          const SizedBox(width: 8),
          Icon(Icons.tune, color: pal.iconColor, size: 20),
        ],
      ),
    );
  }
}
