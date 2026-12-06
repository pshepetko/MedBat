import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medbat/core/theme/app_color.dart';
import 'package:medbat/core/theme/app_insets.dart';
import 'package:medbat/core/theme/app_text_style.dart';
import 'package:medbat/core/utils/build_context_extension.dart';
import 'package:medbat/features/user/presentation/bloc/user_bloc.dart';
import 'package:medbat/features/user/presentation/preferences_modal/sections/patient/bloc/patient_bloc.dart';
import 'package:medbat/features/user/presentation/preferences_modal/widgets/preferences_pages.dart';
import 'package:medbat/gen/assets.gen.dart';

class PreferenceModal extends StatefulWidget {
  const PreferenceModal({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return MultiBlocProvider(
          providers: [
            BlocProvider.value(value: BlocProvider.of<UserBloc>(context)),
            BlocProvider.value(value: BlocProvider.of<PatientBloc>(context)),
          ],
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
            child: const PreferenceModal(),
          ),
        );
      },
    );
  }

  @override
  State<PreferenceModal> createState() => _PreferenceModalState();
}

class _PreferenceModalState extends State<PreferenceModal>
    with SingleTickerProviderStateMixin {
  static const double _wideBreakpoint = 760;
  static const double _maxDialogWidth = 940;
  static const double _maxDialogHeight = 720;
  static const double _mobileDialogWidth = 600;

  late final TabController _tabController;
  late final ValueNotifier<int> _activeTabIndex;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _activeTabIndex = ValueNotifier<int>(_tabController.index);
    _tabController.addListener(_handleTabChanged);
    _pages = [
      const _KeepAlivePage(child: ProfileSyncPage()),
      _KeepAlivePage(
        child: AiOcrPage(
          activeTabIndex: _activeTabIndex,
          onOpenA2aAgents: () => _tabController.animateTo(2),
        ),
      ),
      const _KeepAlivePage(child: A2aAgentsPage()),
      const _KeepAlivePage(child: SystemSettingsPage()),
    ];
  }

  void _handleTabChanged() {
    if (_tabController.indexIsChanging) return;
    if (_activeTabIndex.value != _tabController.index) {
      _activeTabIndex.value = _tabController.index;
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_handleTabChanged);
    _activeTabIndex.dispose();
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isWide = size.width >= _wideBreakpoint;
    final availableWidth = size.width - Insets.medium * 2;
    final availableHeight = size.height - Insets.medium * 2;
    final dialogWidth = math.min(
      isWide ? _maxDialogWidth : _mobileDialogWidth,
      availableWidth,
    );
    final dialogHeight = isWide
        ? math.min(availableHeight, _maxDialogHeight)
        : availableHeight;
    final borderColor = context.theme.dividerColor;
    final tabs = _tabs(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(Insets.medium),
      child: SizedBox(
        width: dialogWidth,
        height: dialogHeight,
        child: Container(
          decoration: BoxDecoration(
            color: context.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: 1),
          ),
          child: Column(
            children: [
              _buildHeader(context),
              Divider(height: 1, color: borderColor),
              Expanded(
                child: isWide
                    ? _buildWideLayout(context, tabs)
                    : _buildNarrowLayout(context, tabs, borderColor),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Insets.normal,
        vertical: Insets.small,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(context.l10n.preferences, style: AppTextStyle.bodyMedium),
          SizedBox(
            width: 36,
            height: 36,
            child: IconButton(
              icon: Assets.icons.close.svg(
                colorFilter: ColorFilter.mode(
                  context.colorScheme.onSurface,
                  BlendMode.srcIn,
                ),
              ),
              onPressed: () {
                context.popDialog();
              },
              padding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNarrowLayout(
    BuildContext context,
    List<_PreferenceTabData> tabs,
    Color borderColor,
  ) {
    return Column(
      children: [
        TabBar(
          controller: _tabController,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          labelColor: AppColors.primary,
          unselectedLabelColor: context.colorScheme.onSurface.withValues(
            alpha: 0.65,
          ),
          indicatorColor: AppColors.primary,
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          overlayColor: WidgetStatePropertyAll(
            AppColors.primary.withValues(alpha: 0.08),
          ),
          tabs: [
            for (final tab in tabs)
              Tab(
                height: 48,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Insets.small),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(tab.icon, size: 18),
                      const SizedBox(width: Insets.smaller),
                      Text(tab.label),
                    ],
                  ),
                ),
              ),
          ],
        ),
        Divider(height: 1, color: borderColor),
        Expanded(
          child: TabBarView(controller: _tabController, children: _pages),
        ),
      ],
    );
  }

  Widget _buildWideLayout(BuildContext context, List<_PreferenceTabData> tabs) {
    return Row(
      children: [
        AnimatedBuilder(
          animation: _tabController,
          builder: (context, child) {
            return NavigationRail(
              selectedIndex: _tabController.index,
              onDestinationSelected: _tabController.animateTo,
              extended: true,
              minExtendedWidth: 220,
              backgroundColor: Colors.transparent,
              indicatorColor: AppColors.primary.withValues(alpha: 0.12),
              selectedIconTheme: const IconThemeData(color: AppColors.primary),
              unselectedIconTheme: IconThemeData(
                color: context.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
              selectedLabelTextStyle: AppTextStyle.labelMedium.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelTextStyle: AppTextStyle.labelMedium.copyWith(
                color: context.colorScheme.onSurface.withValues(alpha: 0.75),
              ),
              destinations: [
                for (final tab in tabs)
                  NavigationRailDestination(
                    icon: Icon(tab.icon),
                    label: Text(tab.label),
                  ),
              ],
            );
          },
        ),
        VerticalDivider(
          width: 1,
          thickness: 1,
          color: context.theme.dividerColor,
        ),
        Expanded(
          child: TabBarView(controller: _tabController, children: _pages),
        ),
      ],
    );
  }

  List<_PreferenceTabData> _tabs(BuildContext context) {
    return [
      _PreferenceTabData(
        label: context.l10n.preferencesTabProfile,
        icon: Icons.person_outline,
      ),
      _PreferenceTabData(
        label: context.l10n.preferencesTabAi,
        icon: Icons.auto_awesome_outlined,
      ),
      _PreferenceTabData(
        label: context.l10n.preferencesTabAgents,
        icon: Icons.hub_outlined,
      ),
      _PreferenceTabData(
        label: context.l10n.preferencesTabSystem,
        icon: Icons.settings_outlined,
      ),
    ];
  }
}

class _PreferenceTabData {
  const _PreferenceTabData({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

/// Keeps each tab's subtree (editing state and scroll offset) alive while the
/// user switches between tabs or the layout switches between rail and tabs.
class _KeepAlivePage extends StatefulWidget {
  const _KeepAlivePage({required this.child});

  final Widget child;

  @override
  State<_KeepAlivePage> createState() => _KeepAlivePageState();
}

class _KeepAlivePageState extends State<_KeepAlivePage>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
