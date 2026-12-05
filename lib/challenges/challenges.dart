import 'c01_set_state_after_dispose/buggy.dart';
import 'c01_set_state_after_dispose/fixed.dart';
import 'c02_timer_leak/buggy.dart';
import 'c02_timer_leak/fixed.dart';
import 'c03_controller_in_build/buggy.dart';
import 'c03_controller_in_build/fixed.dart';
import 'c04_future_in_build/buggy.dart';
import 'c04_future_in_build/fixed.dart';
import 'c05_mutated_state/buggy.dart';
import 'c05_mutated_state/fixed.dart';
import 'c06_missing_keys/buggy.dart';
import 'c06_missing_keys/fixed.dart';
import 'c07_unbounded_list/buggy.dart';
import 'c07_unbounded_list/fixed.dart';
import 'c08_non_lazy_list/buggy.dart';
import 'c08_non_lazy_list/fixed.dart';
import 'c09_rebuild_storm/buggy.dart';
import 'c09_rebuild_storm/fixed.dart';
import 'c10_json_on_ui_thread/buggy.dart';
import 'c10_json_on_ui_thread/fixed.dart';
import 'c11_stream_listened_twice/buggy.dart';
import 'c11_stream_listened_twice/fixed.dart';
import 'c12_future_wait_fail_fast/buggy.dart';
import 'c12_future_wait_fail_fast/fixed.dart';
import 'c13_animated_builder_child/buggy.dart';
import 'c13_animated_builder_child/fixed.dart';
import 'c14_full_size_images/buggy.dart';
import 'c14_full_size_images/fixed.dart';
import 'c15_work_in_build/buggy.dart';
import 'c15_work_in_build/fixed.dart';
import 'c16_state_equality/buggy.dart';
import 'c16_state_equality/fixed.dart';
import 'c17_global_key_in_build/buggy.dart';
import 'c17_global_key_in_build/fixed.dart';
import 'c18_money_in_double/buggy.dart';
import 'c18_money_in_double/fixed.dart';
import 'c19_utc_vs_local_day/buggy.dart';
import 'c19_utc_vs_local_day/fixed.dart';
import 'c20_missing_dispose/buggy.dart';
import 'c20_missing_dispose/fixed.dart';
import 'c21_context_after_await/buggy.dart';
import 'c21_context_after_await/fixed.dart';
import 'c22_set_state_during_build/buggy.dart';
import 'c22_set_state_during_build/fixed.dart';
import 'c23_inherited_in_init_state/buggy.dart';
import 'c23_inherited_in_init_state/fixed.dart';
import 'c24_row_overflow/buggy.dart';
import 'c24_row_overflow/fixed.dart';
import 'c25_keyboard_overflow/buggy.dart';
import 'c25_keyboard_overflow/fixed.dart';
import 'c26_double_submit/buggy.dart';
import 'c26_double_submit/fixed.dart';
import 'c27_duplicate_hero_tags/buggy.dart';
import 'c27_duplicate_hero_tags/fixed.dart';
import 'c28_watch_in_callback/buggy.dart';
import 'c28_watch_in_callback/fixed.dart';
import 'c29_repaint_boundary/buggy.dart';
import 'c29_repaint_boundary/fixed.dart';
import 'c30_unhandled_async_errors/buggy.dart';
import 'c30_unhandled_async_errors/fixed.dart';
import 'c30_unhandled_async_errors/shared.dart';
import 'challenge.dart';
import 'demos.dart';

Future<void> _slowSave() => Future.delayed(const Duration(seconds: 2));
Future<void> _slowPay() => Future.delayed(const Duration(seconds: 2));
final _demoReporter = CrashReporter();
Future<String> _slowProfile() => Future.delayed(const Duration(milliseconds: 800), () => 'Ada');

final List<Challenge> challenges = [
  Challenge(
    number: 1,
    title: 'setState() called after dispose()',
    kind: ChallengeKind.bug,
    symptom: 'Profile screen throws after a quick back-tap.',
    reproduce: 'Open the profile and go back before the request finishes.',
    rootCause: 'The async request completes after the State was disposed and still calls setState.',
    fix:
        'Check `mounted` after every await (Cubit: check `isClosed` before emit). Enable the '
        '`use_build_context_synchronously` lint for the same bug with context.',
    buggy: (_) => LeaveEarlyDemo(screen: (load) => ProfileBuggy(load: load)),
    fixed: (_) => LeaveEarlyDemo(screen: (load) => ProfileFixed(load: load)),
  ),
  Challenge(
    number: 2,
    title: 'Timer keeps running after leaving',
    kind: ChallengeKind.bug,
    symptom: 'Counter keeps ticking after leaving the screen; battery drain.',
    reproduce: 'Open the timer screen, go back, watch the callback count.',
    rootCause: 'Timer.periodic is never cancelled, so it outlives the widget.',
    fix:
        'Store the Timer and cancel it in dispose(). Same for StreamSubscription, '
        'AnimationController, controllers, FocusNode and addListener calls.',
    buggy: (_) => LeakDemo(screen: (onTick) => CountdownBuggy(onTick: onTick)),
    fixed: (_) => LeakDemo(screen: (onTick) => CountdownFixed(onTick: onTick)),
  ),
  Challenge(
    number: 3,
    title: 'TextEditingController created in build()',
    kind: ChallengeKind.bug,
    symptom: 'Search input keeps clearing itself while typing.',
    reproduce: 'Type in the field.',
    rootCause:
        'Each setState rebuilds and creates a new, empty controller (and leaks the old one).',
    fix: 'Create the controller once in State, dispose it in dispose(). Keep build() pure.',
    buggy: (_) => const SearchBuggy(),
    fixed: (_) => const SearchFixed(),
  ),
  Challenge(
    number: 4,
    title: 'Future created inside build()',
    kind: ChallengeKind.bug,
    symptom: 'Screen flashes a spinner and refetches on every tap / keyboard open.',
    reproduce: 'Wait for the profile, then tap Like.',
    rootCause: 'FutureBuilder gets a new Future on every build, so it restarts the request.',
    fix: 'Create the Future once (initState / late final) and pass the same instance.',
    buggy: (_) => const ProfileFutureBuggy(fetch: _slowProfile),
    fixed: (_) => const ProfileFutureFixed(fetch: _slowProfile),
  ),
  Challenge(
    number: 5,
    title: 'Mutating state in place',
    kind: ChallengeKind.bug,
    symptom: 'Cart count does not refresh after tapping Add (only the first tap works).',
    reproduce: 'Tap Add three times.',
    rootCause:
        'The same List instance is mutated and re-emitted; Bloc drops an emit equal to the '
        'current state, so the UI never rebuilds.',
    fix:
        'Emit a new object: `emit([...state, item])` / copyWith. Use List.unmodifiable to catch '
        'accidental mutation.',
    buggy: (_) => const CartBuggy(),
    fixed: (_) => const CartFixed(),
  ),
  Challenge(
    number: 6,
    title: 'Missing keys in a dynamic list',
    kind: ChallengeKind.bug,
    symptom: 'Checked state jumps to the wrong row after deleting an item.',
    reproduce: 'Check Task B, then delete Task A.',
    rootCause:
        'Stateful rows without keys are matched by position, so State moves to the next item.',
    fix: 'Use ValueKey(item.id) (never the index), or keep the flag in the model.',
    buggy: (_) => const TasksBuggy(),
    fixed: (_) => const TasksFixed(),
  ),
  Challenge(
    number: 7,
    title: 'ListView inside a Column',
    kind: ChallengeKind.bug,
    symptom: 'Feed crashes with "Vertical viewport was given unbounded height".',
    reproduce: 'Just open it.',
    rootCause: 'Column offers infinite height; ListView tries to fill it.',
    fix: 'Wrap the list in Expanded (or use slivers). Avoid shrinkWrap for long lists.',
    buggy: (_) => const FeedBuggy(),
    fixed: (_) => const FeedFixed(),
  ),
  Challenge(
    number: 8,
    title: 'Building every row up front',
    kind: ChallengeKind.optimisation,
    symptom: 'Leaderboard with 2000 rows takes long to open and uses lots of memory.',
    reproduce: 'Open it; compare open time and scrolling.',
    rootCause: 'SingleChildScrollView + Column builds and lays out all rows eagerly.',
    fix: 'ListView.builder (lazy, recycled) with itemExtent or prototypeItem.',
    buggy: (_) => const LeaderboardBuggy(),
    fixed: (_) => const LeaderboardFixed(),
  ),
  Challenge(
    number: 9,
    title: 'One tap rebuilds the whole list',
    kind: ChallengeKind.optimisation,
    symptom: 'Selecting a user stutters on low-end phones.',
    reproduce: 'Tap users; in DevTools enable "Track widget rebuilds".',
    rootCause: 'Selection is page-level setState, so every visible row rebuilds per tap.',
    fix:
        'Per-row subscriptions: BlocSelector / context.select / ValueListenableBuilder, plus '
        'const widgets and small widget classes instead of helper methods.',
    buggy: (_) => const UsersSelectBuggy(),
    fixed: (_) => const UsersSelectFixed(),
  ),
  Challenge(
    number: 10,
    title: 'Heavy JSON parsing on the UI thread',
    kind: ChallengeKind.optimisation,
    symptom: 'App freezes for a moment when a big list loads.',
    reproduce: 'Tap Load and watch the spinner.',
    rootCause: 'jsonDecode + mapping 60k objects blocks the UI isolate far beyond the 16 ms frame.',
    fix: 'compute(parse, body) / Isolate.run with a top-level function; paginate the API too.',
    buggy: (_) => const CatalogBuggy(),
    fixed: (_) => const CatalogFixed(),
  ),
  Challenge(
    number: 11,
    title: 'Stream listened to twice',
    kind: ChallengeKind.bug,
    symptom: 'Crash: "Bad state: Stream has already been listened to".',
    reproduce: 'Just open it: two StreamBuilders share one stream.',
    rootCause: 'A default StreamController is single-subscription; the second listener throws.',
    fix:
        'StreamController.broadcast() / asBroadcastStream(); keep the latest value for late listeners.',
    buggy: (_) => const PriceTickerBuggy(),
    fixed: (_) => const PriceTickerFixed(),
  ),
  Challenge(
    number: 12,
    title: 'Future.wait fails the whole screen',
    kind: ChallengeKind.bug,
    symptom: 'Home screen shows an error page when only the offers widget failed.',
    reproduce: 'Open it: the offers service is down.',
    rootCause: 'Future.wait fails as soon as one future fails, discarding the others.',
    fix: 'Wrap each future so it returns data or an error; render each section on its own.',
    buggy: (_) => const DashboardBuggy(),
    fixed: (_) => const DashboardFixed(),
  ),
  Challenge(
    number: 13,
    title: 'AnimatedBuilder rebuilds a static child',
    kind: ChallengeKind.optimisation,
    symptom: 'A pulsing card janks on low-end phones.',
    reproduce: 'Enable "Track widget rebuilds" in DevTools and watch the card.',
    rootCause: 'The card is created inside builder, so it rebuilds every animation frame.',
    fix: 'Pass the static subtree as child; or use ScaleTransition/FadeTransition.',
    buggy: (_) => const PulseBuggy(),
    fixed: (_) => const PulseFixed(),
  ),
  Challenge(
    number: 14,
    title: 'Images decoded at full size',
    kind: ChallengeKind.optimisation,
    symptom: 'The photo grid uses hundreds of MB and crashes on old phones.',
    reproduce: 'Scroll the grid; watch memory in DevTools.',
    rootCause: 'A 2000×2000 image costs 16 MB decoded, even in a 120-point tile.',
    fix:
        'cacheWidth = tile × devicePixelRatio (ResizeImage); disk cache with cached_network_image.',
    buggy: (_) => const PhotoGridBuggy(),
    fixed: (_) => const PhotoGridFixed(),
  ),
  Challenge(
    number: 15,
    title: 'Expensive work inside build()',
    kind: ChallengeKind.optimisation,
    symptom: 'Typing in an unrelated field lags.',
    reproduce: 'Type in the note field.',
    rootCause: 'Filtering and sorting 5,000 rows runs on every rebuild.',
    fix: 'Compute derived data when its inputs change and keep it; build() only reads.',
    buggy: (_) => const TopSpendsBuggy(),
    fixed: (_) => const TopSpendsFixed(),
  ),
  Challenge(
    number: 16,
    title: 'Bloc state without value equality',
    kind: ChallengeKind.optimisation,
    symptom: 'The balance card rebuilds on every poll although nothing changed.',
    reproduce: 'Tap Poll a few times.',
    rootCause:
        'Equal data in a new object is "different", so Cubit emits and BlocBuilder rebuilds.',
    fix: 'Equatable / records / ==, so equal states are skipped; buildWhen for finer control.',
    buggy: (_) => const BalanceBuggy(),
    fixed: (_) => const BalanceFixed(),
  ),
  Challenge(
    number: 17,
    title: 'GlobalKey created in build()',
    kind: ChallengeKind.bug,
    symptom: 'The amount field clears itself when the fee updates.',
    reproduce: 'Type an amount, then tap Recalculate fee.',
    rootCause:
        'A new key each build is a new identity, so the subtree and its State are recreated.',
    fix: 'Create keys and controllers once as State fields.',
    buggy: (_) => const TransferFormBuggy(),
    fixed: (_) => const TransferFormFixed(),
  ),
  Challenge(
    number: 18,
    title: 'Money in double',
    kind: ChallengeKind.bug,
    symptom: '₹0.30000000000000004 on the bill; split parts don’t add up.',
    reproduce: 'Open it.',
    rootCause: 'Binary floating point can’t represent 0.1 exactly.',
    fix: 'Integer paise; split with ~/ and give the remainder to the first parts.',
    buggy: (_) => const MoneyBuggy(),
    fixed: (_) => const MoneyFixed(),
  ),
  Challenge(
    number: 19,
    title: 'UTC day instead of local day',
    kind: ChallengeKind.bug,
    symptom: 'A payment made at 1:30 AM shows under yesterday’s date.',
    reproduce: 'Open it.',
    rootCause: 'DateTime.parse of a "Z" timestamp is UTC; .day reads the UTC calendar day.',
    fix: 'toLocal() before grouping or formatting; store and send UTC.',
    buggy: (_) => const StatementDayBuggy(),
    fixed: (_) => const StatementDayFixed(),
  ),
  Challenge(
    number: 20,
    title: 'Controllers never disposed',
    kind: ChallengeKind.bug,
    symptom: 'Memory grows each time the OTP sheet opens.',
    reproduce: 'Open and close the sheet several times; check the live count in tests/DevTools.',
    rootCause: 'TextEditingController and FocusNode are created but never disposed.',
    fix: 'dispose() every controller, focus node, subscription, timer and listener.',
    buggy: (_) => const OtpSheetBuggy(),
    fixed: (_) => const OtpSheetFixed(),
  ),
  Challenge(
    number: 21,
    title: 'Context used after await',
    kind: ChallengeKind.bug,
    symptom: 'Crash: "Looking up a deactivated widget\'s ancestor is unsafe" after saving.',
    reproduce: 'Tap Save, then go back before it finishes.',
    rootCause: 'The screen closed during the await; its context no longer has ancestors.',
    fix:
        'Check context.mounted (or mounted) after every await; capture the messenger before awaiting.',
    buggy: (_) => const SaveProfileBuggy(save: _slowSave),
    fixed: (_) => const SaveProfileFixed(save: _slowSave),
  ),
  Challenge(
    number: 22,
    title: 'setState during build',
    kind: ChallengeKind.bug,
    symptom: 'Red screen: "setState() or markNeedsBuild() called during build".',
    reproduce: 'Just open it.',
    rootCause:
        'A child reports data to its parent from build(), so the parent calls setState mid-frame.',
    fix: 'Lift the data up; change state only from events; addPostFrameCallback as a last resort.',
    buggy: (_) => const CartBuggy(),
    fixed: (_) => const CartFixed(),
  ),
  Challenge(
    number: 23,
    title: 'InheritedWidget read in initState',
    kind: ChallengeKind.bug,
    symptom: 'Error: "dependOnInheritedWidgetOfExactType … called before initState() completed".',
    reproduce: 'Just open it.',
    rootCause:
        'Theme/MediaQuery/watch need the element wired into the tree, which happens after initState.',
    fix: 'Read in build or didChangeDependencies (which also runs when the value changes).',
    buggy: (_) => const HeaderBuggy(),
    fixed: (_) => const HeaderFixed(),
  ),
  Challenge(
    number: 24,
    title: 'RenderFlex overflow in a Row',
    kind: ChallengeKind.bug,
    symptom: 'Yellow-black stripes: "A RenderFlex overflowed by N pixels on the right".',
    reproduce: 'Open it on a phone-width screen.',
    rootCause: 'A Row gives children unlimited width; the long merchant name takes it all.',
    fix: 'Expanded/Flexible for the text, plus maxLines and TextOverflow.ellipsis.',
    buggy: (_) => const TxnRowBuggy(),
    fixed: (_) => const TxnRowFixed(),
  ),
  Challenge(
    number: 25,
    title: 'Keyboard overflow on a form',
    kind: ChallengeKind.bug,
    symptom: '"Bottom overflowed by 180 pixels" when the keyboard opens.',
    reproduce: 'Tap a lower field so the keyboard opens.',
    rootCause: 'The body shrinks by the keyboard height but a Column cannot shrink or scroll.',
    fix: 'Scrollable form (SingleChildScrollView / ListView), keyboardDismissBehavior.onDrag.',
    buggy: (_) => const AddressFormBuggy(),
    fixed: (_) => const AddressFormFixed(),
  ),
  Challenge(
    number: 26,
    title: 'Double submit on Pay',
    kind: ChallengeKind.bug,
    symptom: 'Customer charged twice after a double tap.',
    reproduce: 'Double-tap Pay.',
    rootCause: 'The button stays enabled while the request is in flight.',
    fix: 'In-flight guard + disabled button (droppable() in Bloc); idempotency key on the server.',
    buggy: (_) => const PayButtonBuggy(pay: _slowPay),
    fixed: (_) => const PayButtonFixed(pay: _slowPay),
  ),
  Challenge(
    number: 27,
    title: 'Duplicate Hero tags',
    kind: ChallengeKind.bug,
    symptom: 'Crash: "There are multiple heroes that share the same tag".',
    reproduce: 'Tap a product.',
    rootCause: 'Every row uses the same Hero tag; pairing fails when the transition starts.',
    fix: 'Unique tags from the data id (\'product-\$id\'), matching on both routes.',
    buggy: (_) => const ProductListBuggy(),
    fixed: (_) => const ProductListFixed(),
  ),
  Challenge(
    number: 28,
    title: 'context.watch in a callback',
    kind: ChallengeKind.bug,
    symptom: 'Tapping + throws "Tried to listen to a value … from outside of the widget tree".',
    reproduce: 'Tap +.',
    rootCause: 'watch subscribes the widget to changes; it is only valid during build.',
    fix: 'context.read in callbacks; watch/select/BlocBuilder in build, low in the tree.',
    buggy: (_) => const CounterBuggy(),
    fixed: (_) => const CounterFixed(),
  ),
  Challenge(
    number: 29,
    title: 'Repaint storm from a ticking clock',
    kind: ChallengeKind.optimisation,
    symptom: 'The statement screen janks while the session timer runs.',
    reproduce: 'Turn on DevTools "Highlight repaints" and watch the chart.',
    rootCause: 'The clock and the chart share a layer, so every tick repaints the chart.',
    fix:
        'RepaintBoundary around the frequently changing part; FadeTransition instead of Opacity + setState.',
    buggy: (_) => const StatementBuggy(),
    fixed: (_) => const StatementFixed(),
  ),
  Challenge(
    number: 30,
    title: 'Unhandled async errors',
    kind: ChallengeKind.bug,
    symptom: 'Sync spins forever and crash reporting shows nothing.',
    reproduce: 'Tap Sync now (the server is down).',
    rootCause: 'A fire-and-forget future throws with no catch and no global handler.',
    fix:
        'try/catch with an error state + FlutterError.onError and PlatformDispatcher.onError to crash reporting.',
    buggy: (_) => const SyncButtonBuggy(sync: syncNow),
    fixed: (_) => SyncButtonFixed(sync: syncNow, reporter: _demoReporter),
  ),
];
