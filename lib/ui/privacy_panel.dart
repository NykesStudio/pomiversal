import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/privacy.dart';
import '../l10n/language.dart';
import 'theme.dart';

Future<void> showPrivacy(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: .85,
    minChildSize: .4,
    maxChildSize: .96,
    builder: (context, scroll) => ListView(
      controller: scroll,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
      children: [
        Text(
          l('Gizlilik ve destek', 'Privacy and support'),
          style: const TextStyle(fontSize: 28),
        ),
        const SizedBox(height: 12),
        const SelectableText(
          'NykesStudio · POMİVERSAL\nsenpaishouko@gmail.com',
        ),
        TextButton.icon(
          onPressed: () async {
            await Clipboard.setData(
              const ClipboardData(text: 'senpaishouko@gmail.com'),
            );
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    l('E-posta adresi kopyalandı.', 'Email address copied.'),
                  ),
                ),
              );
            }
          },
          icon: const Icon(Icons.copy_outlined),
          label: Text(l('E-posta adresini kopyala', 'Copy email address')),
        ),
        const SelectableText(
          'https://nykesstudio.github.io/privacy-policy.html',
          style: TextStyle(color: warm, fontSize: 13),
        ),
        for (final section in privacySections) ...[
          const SizedBox(height: 24),
          Text(l(section[0], section[1]), style: const TextStyle(fontSize: 19)),
          const SizedBox(height: 8),
          SelectableText(
            l(section[2], section[3]),
            style: const TextStyle(color: muted, height: 1.6),
          ),
        ],
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l('Kapat', 'Close')),
        ),
      ],
    ),
  ),
);
