import 'package:cupertino_native/cupertino_native.dart';
import 'package:cupertino_native_example/demos/cn_resizable_panel_demo.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart' show Colors, ThemeMode;
import 'package:macos_window_utils/macos_window_utils.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';

import 'demos/cn_alert_demo.dart';
import 'demos/cn_button_demo.dart';
import 'demos/cn_color_well_demo.dart';
import 'demos/cn_combo_box_demo.dart';
import 'demos/cn_context_menu_demo.dart';
import 'demos/cn_date_picker_demo.dart';
import 'demos/cn_gauge_demo.dart';
import 'demos/cn_glass_effect_demo.dart';
import 'demos/cn_icon_button_demo.dart';
import 'demos/cn_image_demo.dart';
import 'demos/cn_label_demo.dart';
import 'demos/cn_menu_demo.dart';
import 'demos/cn_navigation_demo.dart';
import 'demos/cn_overlay_demo.dart';
import 'demos/cn_path_control_demo.dart';
import 'demos/cn_picker_demo.dart';
import 'demos/cn_popover_demo.dart';
import 'demos/cn_progressview_demo.dart';
import 'demos/cn_search_field_demo.dart';
import 'demos/cn_secure_field_demo.dart';
import 'demos/cn_segmented_control_demo.dart';
import 'demos/cn_slider_demo.dart';
import 'demos/cn_stepper_demo.dart';
import 'demos/cn_tab_view_demo.dart';
import 'demos/cn_text_demo.dart';
import 'demos/cn_text_editor_demo.dart';
import 'demos/cn_text_field_demo.dart';
import 'demos/cn_toggle_demo.dart';
import 'demos/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initializeWindow();
  await WindowManipulator.initialize(enableWindowDelegate: true);
  // Reshape the window chrome once so the Flutter toolbar can draw over a
  // transparent, full-size-content-view titlebar (no native NSToolbar).
  await WindowManipulator.makeTitlebarTransparent();
  await WindowManipulator.enableFullSizeContentView();
  await WindowManipulator.hideTitle();
  await CNAccentColorListener.load();
  runApp(const MyApp());
}

const _entries = <_DemoEntry>[
  _DemoEntry('CNAlert', 'exclamationmark.bubble', AlertDemoPage()),
  _DemoEntry('CNButton', 'button.horizontal', ButtonDemoPage()),
  _DemoEntry('CNColorWell', 'paintpalette', ColorWellDemoPage()),
  _DemoEntry('CNComboBox', 'list.bullet.rectangle', ComboBoxDemoPage()),
  _DemoEntry('CNContextMenu', 'ellipsis.rectangle', ContextMenuDemoPage()),
  _DemoEntry('CNDatePicker', 'calendar', DatePickerDemoPage()),
  _DemoEntry('CNGauge', 'gauge.chart.lefthalf.righthalf', GaugeDemoPage()),
  _DemoEntry('Glass Effect', 'drop', GlassEffectDemoPage()),
  _DemoEntry('CNIconButton', 'square.grid.2x2', IconButtonDemoPage()),
  _DemoEntry('CNImage', 'testtube.2', CNImage2DemoPage()),
  _DemoEntry('CNLabel', 'textformat', LabelDemoPage()),
  _DemoEntry('CNMenu', 'ellipsis.circle', MenuButtonDemoPage()),
  _DemoEntry('Navigation', 'arrow.forward.square', NavigationDemoPage()),
  _DemoEntry('Overlay', 'square.on.circle', OverlayDemoPage()),
  _DemoEntry('CNPathControl', 'folder', PathControlDemoPage()),
  _DemoEntry('CNPicker', 'rectangle.split.3x1.fill', PickerDemoPage()),
  _DemoEntry('CNPopover', 'rectangle.on.rectangle', PopoverDemoPage()),
  _DemoEntry(
    'CNProgressView',
    'progress.indicator',
    ProgressIndicatorsPageDemo(),
  ),
  _DemoEntry('CNSearchField', 'magnifyingglass', SearchFieldDemoPage()),
  _DemoEntry(
    'CNSegmentedControl',
    'rectangle.split.3x1',
    SegmentedControlDemoPage(),
  ),
  _DemoEntry('CNTabView', 'rectangle.split.3x1.fill', TabViewDemoPage()),
  _DemoEntry('CNSecureField', 'lock.shield', SecureTextFieldDemoPage()),
  _DemoEntry('CNSlider', 'slider.horizontal.3', SliderDemoPage()),
  _DemoEntry('CNStepper', 'plusminus', StepperDemoPage()),
  _DemoEntry('CNText', 'text.viewfinder', TextDemoPage()),
  _DemoEntry('CNTextField', 'character.cursor.ibeam', TextFieldDemoPage()),
  _DemoEntry('CNTextEditor', 'text.alignleft', TextEditorDemoPage()),
  _DemoEntry('CNToggle', 'switch.2', ToggleDemo()),
  _DemoEntry('Resizable Panel', 'square.split.2x2', ResizablePanelDemoPage()),
  _DemoEntry('Theme Tokens', 'paintbrush.pointed', ThemeDemoPage()),
];

/// Sizes, centers and shows the app window.
///
/// window_manager 0.6+ is built on nativeapi: the window is a synchronous
/// [Window] object, and `ensureInitialized` / `waitUntilReadyToShow` /
/// `WindowOptions` have no native counterpart.
void initializeWindow() {
  final window = WindowManager.instance.getCurrent();
  if (window == null) {
    debugPrint('initializeWindow: no current window, keeping the default frame');
    return;
  }

  // Back to a plain window first, so the size below applies to it.
  if (window.isFullScreen) window.isFullScreen = false;
  if (window.isMaximized) window.unmaximize();
  if (window.isMinimized) window.restore();

  window.setSize(const Size(1280, 1024).toNative(), false);
  window.minimumSize = const Size(1024, 300).toNative();
  window.maximumSize = const Size(1920, 1080).toNative();
  window.center();

  window.show();
  window.focus();
}

class AppTheme extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  set mode(ThemeMode mode) {
    _mode = mode;
    notifyListeners();
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _DemoEntry {
  const _DemoEntry(this.title, this.symbolName, this.page);

  final Widget page;
  final String symbolName;
  final String title;
}

class _DesktopDemoShell extends StatefulWidget {
  const _DesktopDemoShell({
    required this.selectedIndex,
    required this.searchQuery,
    required this.onSearchChanged,
  });

  final ValueChanged<String> onSearchChanged;
  final String? searchQuery;
  final int selectedIndex;

  @override
  State<_DesktopDemoShell> createState() => _DesktopDemoShellState();
}

class _DesktopDemoShellState extends State<_DesktopDemoShell> {
  late final TextEditingController _searchController = TextEditingController(
    text: widget.searchQuery ?? '',
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // This context sits below CNWindowScope (the shell is CNWindow.child), so
    // the toolbar's sidebar-toggle can reach the scope here.
    context.watch<AppTheme>();
    final theme = CNTheme.of(context);
    final accentColor = theme.accentColor;
    final entry = _entries[widget.selectedIndex];

    return CNPageScaffold(
      // backgroundColor: accentColor?.withValues(alpha: 0.2),
      // backgroundColor: CNColors.white.withAlpha(127),

      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            (accentColor?.withLuminance(0.8) ?? CNColors.blue).withValues(
              alpha: 0.0,
            ),
            accentColor?.withLuminance(0.8) ?? CNColors.blue,
          ],
        ),
      ),
      toolBar: CNToolbar(
        height: 54,
        automaticallyImplyLeading: true,
        leading: [
          // `decoration` is per item: it paints a rounded fill behind this one
          // control, inflated by `decorationPadding`.
          CNToolbarIconButton(
            'sidebar.left',
            tooltip: 'Toggle the navigation sidebar',
            glassEffect: const CNGlassEffect(interactive: false, padding: EdgeInsets.all(2.0)),
            paddings: const EdgeInsets.all(1.0),
            onPressed: () => CNWindowScope.of(context).toggleSidebar(),
          ),
        ],
        titleWidth: 200,
        title: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entry.title),
              const SizedBox(height: 2.0),
              Text(
                'Cupertino Native Demo',
                style: TextStyle(fontSize: theme.typography.caption1.fontSize),
              ),
            ],
          ),
        ),
        // backgroundColor: isDark ? accentColor?.withLuminance(0.3) : null,
        backgroundColor: CNColors.transparent,
        // decoration: isDark
        //     ? null
        //     : BoxDecoration(
        //         gradient: LinearGradient(
        //           colors: [
        //             accentColor?.withLuminance(0.8) ?? CNColors.blue,
        //             (accentColor?.withLuminance(0.8) ?? CNColors.blue).withValues(alpha: 0.0),
        //           ],
        //         ),
        //       ),
        // material: NSVisualEffectViewMaterial.fullScreenUI,
        dividerColor: CNColors.transparent,
        actions: [
          CNToolbarNativeButton(
            buttonStyle: CNButtonStyle.glass,
            controlSize: CNControlSize.large,
            // Room for the glass outer edge, which renders past the bezel.
            paddings: const EdgeInsets.all(1),
            help: 'A native CNButton placed in the toolbar',
            overflowLabel: 'Share',
            onPressed: () => debugPrint('Toolbar native button pressed'),
            children: [
              CNChildLabel('Share', systemImage: 'square.and.arrow.up'),
            ],
          ),
          createToolbarThemePicker(context),
          const CNToolbarSpacer(spacerUnits: 0.25),
          const CNToolbarDivider(),
          const CNToolbarSpacer(spacerUnits: 0.25),
        ],
        search: CNSearchField(
          controller: _searchController,
          placeholder: 'Search',
          controlSize: CNControlSize.large,
          paddings: const EdgeInsets.all(1),
          glassEffect: const CNGlassEffect(padding: EdgeInsets.all(7)),
          onChanged: widget.onSearchChanged,
        ),
      ),
      child: KeyedSubtree(
        key: ValueKey(widget.selectedIndex),
        // The scaffold reserves the toolbar strip via MediaQuery only (the bar is
        // overlaid), so consume the top inset here or the padding hides under it.
        child: SafeArea(
          left: false,
          right: false,
          child: Padding(
            padding: const EdgeInsets.only(
              top: 8.0,
              bottom: 8.0,
              left: 0.0,
              right: 8.0,
            ),
            child: Container(
              decoration: BoxDecoration(
                color: theme.canvasColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: theme.separatorColor, width: 1.0),
              ),
              child: entry.page,
            ),
          ),
        ),
      ),
    );
  }
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  late Brightness brightness;
  String? searchQuery;
  int selectedIndex = 0;
  bool sideBarClosed = false;

  @override
  void didChangePlatformBrightness() {
    setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppTheme(),
      builder: (context, child) {
        final appTheme = context.watch<AppTheme>();

        brightness = appTheme.mode == ThemeMode.system
            ? WidgetsBinding.instance.platformDispatcher.platformBrightness
            : (appTheme.mode == ThemeMode.dark
                  ? Brightness.dark
                  : Brightness.light);

        debugPrint(
          'Building MyApp with brightness: $brightness, appTheme.mode: ${appTheme.mode}',
        );

        return CNApp(
          themeMode: appTheme.mode,
          debugShowCheckedModeBanner: false,
          home: (context) {
            final accentColor = CNTheme.of(context).accentColor;
            final accentColorHex = accentColor != null
                // ignore: deprecated_member_use
                ? '#${accentColor.value.toRadixString(16).padLeft(8, '0')}'
                : 'null';
            debugPrint(
              'Building home with accentColorHex: $accentColorHex, brightness: $brightness, appTheme.mode: ${appTheme.mode}',
            );

            return CNWindow(
              state: NSVisualEffectViewState.followsWindowActiveState,
              material: NSVisualEffectViewMaterial.fullScreenUI,
              // childMaterial: NSVisualEffectViewMaterial.fullScreenUI,
              // childState: NSVisualEffectViewState.followsWindowActiveState,
              backgroundColor: CNColors.transparent,
              toolbarSpansFullWidth: true,
              sidebar: CNSidebar(
                builder: (context) {
                  return _SideBar(
                    selectedIndex: selectedIndex,
                    searchQuery: searchQuery,
                    onItemSelected: (index) {
                      setState(() {
                        selectedIndex = index;
                      });
                    },
                  );
                },
                padding: const EdgeInsets.only(
                  left: 8.0,
                  right: 0.0,
                  top: 8.0,
                  bottom: 8.0,
                ),
                minWidth: 250,
                isResizable: true,
                maxWidth: 400,
                startWidth: 250,
                dragClosed: true,
                material: null,
                backgroundColor: CNColors.transparent,
                separatorColor: CNColors.transparent,
                separatorWidth: 4.0,
                // backgroundColor: CNColors.canvasColor.withAlpha(127),
              ),
              statusBar: CNStatusBar(
                height: 32,
                color: accentColor?.withAlpha(127),
                dividerColor: CNTheme.of(context).separatorColor.withAlpha(51),
                expandedColor: CNTheme.of(context).canvasColor,
                expansionMode: CNStatusBarExpansionMode.overAll,
                presentationStyle: CNStatusBarPresentationStyle.push,
                expandedMinHeight: 120,
                expandedMaxHeight: 400,
                expandedStartHeight: 200,
                dragClosed: true,
                leftItems: (context, isExpanded) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(width: 8),
                      _StatusBarButton(
                        icon: CupertinoIcons.exclamationmark_triangle,
                        label: '0',
                        onPressed: () {},
                      ),
                      _StatusBarButton(
                        icon: CupertinoIcons.info_circle,
                        label: '2',
                        onPressed: () {},
                      ),
                    ],
                  );
                },
                rightItems: (context, isExpanded) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CNPixelPerfectContainer(
                        adjustPosition: true,
                        child: CNToggle(
                          controlSize: CNControlSize.regular,
                          toggleStyle: CNToggleStyle.button,
                          isOn: isExpanded,
                          content: CNChildLabel(
                            'Terminal',
                            labelStyle: CNLabelStyle.titleAndIcon,
                            systemImage: 'apple.terminal',
                          ),
                          onChanged: (value) {
                            CNWindowScope.of(context).toggleStatusBar();
                          },
                        ),
                      ),
                      _StatusBarButton(
                        icon: CupertinoIcons.doc_text,
                        label: 'Dart',
                        onPressed: () {},
                      ),
                      _StatusBarButton(
                        icon: CupertinoIcons.checkmark_circle,
                        label: 'UTF-8',
                        onPressed: () {},
                      ),
                      const SizedBox(width: 8),
                    ],
                  );
                },
                expandedBuilder: (context) {
                  return ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: 50,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 1),
                        child: Text(
                          '[\$ flutter run] Line $index: Application output...',
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'Menlo',
                            color: CNTheme.of(context).labelColor,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              child: _DesktopDemoShell(
                selectedIndex: selectedIndex,
                searchQuery: searchQuery,
                onSearchChanged: (value) {
                  debugPrint('Search changed: $value');
                  setState(() {
                    searchQuery = value;
                  });
                },
              ),
            );
          },
        );
      },
    );
  }
}

class _SideBar extends StatelessWidget {
  const _SideBar({
    required this.onItemSelected,
    required this.selectedIndex,
    this.searchQuery,
  });

  final void Function(int index) onItemSelected;
  final String? searchQuery;
  final int selectedIndex;

  @override
  Widget build(BuildContext context) {
    final theme = CNTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = CNTheme.of(context).accentColor;
    final isBright = (accentColor?.computeLuminance() ?? 0) > 0.5;
    final labelColor = theme.labelColor;

    return Container(
      decoration: BoxDecoration(
        color: theme.canvasColor,
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(
          color: theme.separatorColor.withAlpha(51),
          width: 1.0,
        ),
      ),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _entries.length,
        itemBuilder: (context, index) {
          final entry = _entries[index];
          final isSelected = index == selectedIndex;
          final isValidEntry =
              searchQuery == null ||
              searchQuery!.isEmpty ||
              entry.title.toLowerCase().contains(searchQuery!.toLowerCase());

          if (!isValidEntry) {
            return const SizedBox.shrink();
          }

          return GestureDetector(
            onTap: () => onItemSelected(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected
                    ? accentColor?.withValues(alpha: 1.0)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                children: [
                  CNImage(
                    constraints: const BoxConstraints(
                      maxWidth: 18,
                      maxHeight: 18,
                    ),
                    systemSymbolName: entry.symbolName,
                    foregroundColor: isSelected
                        ? isBright
                              ? CNColors.black
                              : CNColors.white
                        : (isDark
                              ? CupertinoColors.label.darkColor
                              : CupertinoColors.label.color),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.title,
                      style: TextStyle(
                        fontSize: 14,
                        color: isSelected
                            ? (isBright
                                  ? CNColors.label.color
                                  : CNColors.label.darkColor)
                            : labelColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusBarButton extends StatelessWidget {
  const _StatusBarButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  }) : isActive = false;

  final IconData icon;
  final bool isActive;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: isActive
              ? CNColors.fillPrimary.withAlpha(40)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(3),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: CNColors.label),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: CNColors.label),
            ),
          ],
        ),
      ),
    );
  }
}

CNToolbarItem createToolbarThemePicker(BuildContext context) {
  final appTheme = context.watch<AppTheme>();

  return CNToolbarPicker(
    help: 'Select the app theme (light, dark, or system)',
    pickerStyle: CNPickerStyle.menu,
    selection: appTheme.mode.name,
    controlSize: CNControlSize.large,
    paddings: const EdgeInsets.all(1),
    glassEffect: const CNGlassEffect(interactive: false, padding: EdgeInsets.all(7.0)),
    // decoration: BoxDecoration(
    //   color: CNColors.white,
    //   boxShadow: const [
    //     BoxShadow(
    //       color: Colors.black26,
    //       blurRadius: 6,
    //       spreadRadius: 2,
    //       offset: Offset(0, 2),
    //       blurStyle: BlurStyle.normal,
    //     ),
    //   ],
    //   borderRadius: BorderRadius.circular(14),
    //   border: Border.all(color: Colors.transparent),
    // ),
    // background: CNBackground.shape(
    //   const CNRoundedRectangle(cornerRadius: 14),
    //   color: CNTheme.of(context).accentColor?.withAlpha(51),
    // ),
    children: [
      CNChildLabel(
        'System Theme',
        tag: ThemeMode.system.name,
        systemImage: 'sun.lefthalf.filled',
      ),
      CNChildLabel(
        'Light Theme',
        tag: ThemeMode.light.name,
        systemImage: 'sun.max',
      ),
      CNChildLabel(
        'Dark Theme',
        tag: ThemeMode.dark.name,
        systemImage: 'moon.fill',
      ),
    ],
    onChanged: (tag) => appTheme.mode = ThemeMode.values.byName(tag),
  );
}
