import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../blocs/deals/deals_bloc.dart';
import '../blocs/settings/settings_cubit.dart';
import '../blocs/stores/stores_cubit.dart';
import '../blocs/theme/theme_cubit.dart';
import '../core/app_info.dart';
import '../core/network/api_urls.dart';
import '../core/theme/app_tokens.dart';
import '../core/utils/formatters.dart';
import '../widgets/settings_dialogs.dart';

/// Tab 3: dark mode, default store, alert email, cache, about.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickStore(BuildContext context) async {
    final settings = context.read<SettingsCubit>();
    final deals = context.read<DealsBloc>();
    final choice = await showStorePicker(
      context,
      stores: context.read<StoresCubit>().state.chipStores,
      selectedId: settings.state.defaultStoreId,
    );
    if (choice == null) return;
    await settings.setDefaultStore(choice.storeId);
    // Apply it to the feed right away, keeping price and sort.
    final filters = deals.state.filters;
    deals.add(DealsFilterChanged(storeId: choice.storeId, maxPrice: filters.maxPrice, sort: filters.sort));
  }

  Future<void> _editEmail(BuildContext context) async {
    final settings = context.read<SettingsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final email = await showAlertEmailDialog(context, current: settings.state.alertEmail);
    if (email == null) return;
    await settings.saveAlertEmail(email);
    messenger.showSnackBar(
      SnackBar(content: Text(email.isEmpty ? 'Alert email removed' : 'Alert email saved securely')),
    );
  }

  Future<void> _clearCache(BuildContext context) async {
    final settings = context.read<SettingsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    if (!await confirmClearCache(context)) return;
    await settings.clearCache();
    messenger.showSnackBar(const SnackBar(content: Text('Cache cleared')));
  }

  @override
  Widget build(BuildContext context) {
    final margin = AppSpace.screenMargin(context);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final padding = EdgeInsets.symmetric(horizontal: margin);
    return SafeArea(
      bottom: false,
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settings) => ListView(
          padding: const EdgeInsets.only(bottom: AppSpace.xl),
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(margin, AppSpace.md, margin, AppSpace.xs),
              child: Text('Settings', style: Theme.of(context).textTheme.headlineSmall),
            ),
            _Section(title: 'Appearance', padding: padding),
            BlocBuilder<ThemeCubit, bool>(
              builder: (context, isDark) => SwitchListTile(
                contentPadding: padding,
                secondary: const Icon(Icons.dark_mode_outlined),
                title: const Text('Dark mode'),
                subtitle: Text(isDark ? 'On' : 'Off'),
                value: isDark,
                onChanged: (value) => context.read<ThemeCubit>().setDark(value),
              ),
            ),
            _Section(title: 'Deals', padding: padding),
            ListTile(
              contentPadding: padding,
              leading: const Icon(Icons.sell_outlined),
              title: const Text('Default store filter'),
              subtitle: BlocSelector<StoresCubit, StoresState, String?>(
                selector: (stores) => stores.byId(settings.defaultStoreId)?.storeName,
                builder: (context, name) =>
                    Text(settings.defaultStoreId == null ? 'All stores' : name ?? 'Store'),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickStore(context),
            ),
            _Section(title: 'Price alerts', padding: padding),
            ListTile(
              contentPadding: padding,
              leading: const Icon(Icons.mail_outline),
              title: const Text('Alert email'),
              subtitle: Text(settings.alertEmail ?? 'Not set · stored encrypted on this device'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _editEmail(context),
            ),
            _Section(title: 'Storage', padding: padding),
            ListTile(
              contentPadding: padding,
              leading: const Icon(Icons.delete_outline),
              title: const Text('Clear cached data'),
              subtitle: Text(
                '${formatBytes(settings.cacheBytes)} of saved deals, plus cached images. '
                'Your Watchlist is kept.',
              ),
              onTap: () => _clearCache(context),
            ),
            _Section(title: 'About', padding: padding),
            ListTile(
              contentPadding: padding,
              leading: const Icon(Icons.info_outline),
              title: const Text('App version'),
              subtitle: const Text('${AppInfo.version} (build ${AppInfo.build})'),
            ),
            ListTile(
              contentPadding: padding,
              leading: const Icon(Icons.web_asset_outlined),
              title: const Text('Data by CheapShark'),
              subtitle: const Text('Prices and deals via the CheapShark API'),
              trailing: Icon(Icons.open_in_new, color: muted),
              onTap: () => launchUrl(Uri.parse(ApiUrls.site), mode: LaunchMode.externalApplication),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.padding});

  final String title;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding.copyWith(top: AppSpace.md, bottom: AppSpace.xs),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}
