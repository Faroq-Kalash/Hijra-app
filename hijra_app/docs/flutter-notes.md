# Flutter notes (Hijra app)

Personal reference. Each section ties back to code in this repo.

---

## 1. Everything is a widget

A widget is a lightweight **description** of part of the UI — a recipe, not the pixels.
`Text('hi')`, `AppBar(...)`, `Scaffold(...)`, padding, centering: all widgets.

The whole app is a **tree**:

```
MyApp
└─ MaterialApp
   └─ HomeScreen
      └─ Scaffold
         ├─ AppBar
         │  └─ Text('Hijra')
         └─ Drawer
            └─ ListView
               ├─ DrawerHeader
               ├─ ListTile
               └─ ...
```

Flutter takes the tree and paints it. When the tree changes, it computes the minimal repaint.

---

## 2. `child` and `children`

Just **how you build the tree**.

- A widget that wraps *one* other widget takes a `child:` parameter.
- A widget that wraps *many* takes `children:` (a `List<Widget>`).

```dart
Scaffold(
  appBar: AppBar(...),      // named slots — same idea, different names
  drawer: Drawer(
    child: ListView(        // ONE child
      children: [           // MANY
        DrawerHeader(...),
        ListTile(...),
      ],
    ),
  ),
)
```

`child` is not special syntax — it's a conventional parameter name. `Scaffold` uses
`body` / `appBar` / `drawer`; `Center` / `Padding` / `Container` use `child`.

The pattern: **a widget composes other widgets by taking them as arguments.** Each
wrapper adds one behavior, and you stack them:

```dart
Padding(
  padding: EdgeInsets.all(16),
  child: Center(
    child: Text('hi'),
  ),
)
// "add 16px padding, then center, then show text"
```

---

## 3. Two kinds of widget

**`StatelessWidget`** — no changing internal data. Same inputs => same UI.
`HomeScreen` is one.

**`StatefulWidget`** — has data that changes over time *and is owned by that widget*
(text field contents, checkbox ticked, animation progress). Comes with a companion
`State` object that survives rebuilds.

This app avoids `StatefulWidget` so far because its changing data (language, theme)
is app-wide, not owned by one screen. That is the case where you **lift state out**
into a provider (§6).

---

## 4. `build` and `context`

```dart
@override
Widget build(BuildContext context) {
  return Scaffold(...);
}
```

`build` = "describe this widget right now, given current conditions." Flutter calls it:

- once when the widget first appears
- again every time something it depends on changes

So `build` can run **many times per second**. It must be cheap and side-effect-free:
read data, return widgets. No network calls, no mutation in `build`.

**`BuildContext context`** = "where am I in the tree?" A handle to this widget's
location. Use it to look **upward** for things ancestors provided:

```dart
Theme.of(context)
AppLocalizations.of(context)
context.watch<ThemeProvider>()
```

All walk up from `context` until they find what they need. That is why a `Provider`
must sit **above** the widget that reads it — hence `MultiProvider` above `MyApp`.

---

## 5. "How do I refer to a value and change it?"

Three levels. Picking the right one is most of the learning curve.

### Level 1 — local variable in `build`

```dart
Widget build(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  final count = 5;
  return Text('$count');
}
```

Recomputed **every build**. Can't be "changed" in a way that sticks. Local vars are
for *deriving* things, not storing state.

### Level 2 — instance field + `setState` (StatefulWidget)

```dart
class _CounterState extends State<Counter> {
  int _count = 0;            // survives rebuilds

  void _increment() {
    setState(() {            // "I changed a field — rebuild me"
      _count++;
    });
  }

  Widget build(BuildContext context) => Text('$_count');
}
```

`_count` lives on the `State` object, which persists. `setState` runs the code, then
tells Flutter to call `build` again. Without `setState`, the screen won't update.
For state **owned by one widget**.

### Level 3 — lifted state (provider)  <- this app

When multiple widgets on different screens need the same changing value, no single
widget owns it. Put it in a separate object above them all: `ThemeProvider`,
`LanguageProvider`.

---

## 6. Provider + ChangeNotifier — how this app works

### The notifier holds the value

```dart
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;   // the state
  ThemeMode get themeMode => _themeMode;      // read access

  void setThemeMode(ThemeMode mode) {
    if (mode == _themeMode) return;
    _themeMode = mode;
    notifyListeners();   // "everyone watching me: rebuild"
  }
}
```

`ChangeNotifier` = "a thing that keeps a list of listeners and can ping them."
`notifyListeners()` is the provider-world `setState`: how a change becomes a repaint.

### The provider puts it in the tree

```dart
ChangeNotifierProvider(create: (_) => ThemeProvider(), child: ...)
```

Creates one `ThemeProvider`, makes it findable by any descendant via `context`.
`MultiProvider(providers: [A, B], child: C)` is just sugar for `A(child: B(child: C))`.

### Widgets read it three ways

| Call | Meaning | Rebuilds on change? |
|---|---|---|
| `context.watch<ThemeProvider>()` | give it + **subscribe** | **yes** |
| `context.read<ThemeProvider>()` | give it once, no subscription | no |
| `context.select<ThemeProvider, X>((p) => p.field)` | subscribe to **one field** | only if that field changes |

- **`watch`** in `build`, when the UI must reflect the value.
- **`read`** in callbacks (`onTap`, `onSelected`, `onPressed`) where you *set*, not display:

```dart
onTap: () => context.read<LanguageProvider>().setLanguage(locale),
```

`watch` in a callback = bug. `read` in `build` for something displayed = bug.

### The full loop

```
user taps "Dark"
  -> onSelected calls context.read<ThemeProvider>().setThemeMode(ThemeMode.dark)
    -> _themeMode = ThemeMode.dark
    -> notifyListeners()
      -> every widget that did context.watch<ThemeProvider>() is marked dirty
        -> their build() runs again
          -> MyApp's build returns MaterialApp(themeMode: ThemeMode.dark, ...)
            -> Flutter diffs old vs new tree, repaints what changed
              -> app is now dark
```

`setState` (local) and `notifyListeners` (provider) are the two ways to trigger this.

---

## 7. Constructors & parameters

```dart
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
}
```

- **`{ }` = named parameters.** Call `HomeScreen(key: ...)`, not positionally.
- **`required`** before a param = must be passed. Otherwise optional (nullable or has a default).
- **`super.key`** = accept a `key` and hand it to the parent `StatelessWidget` constructor.
  Keys help Flutter match widgets across rebuilds; rarely set by hand.
- **`const` constructor** = widget can be frozen at compile time. Use `const` at the call
  site when all args are constant — lets Flutter skip rebuilding that subtree.

### `const` vs `final`

|  | `final` | `const` |
|---|---|---|
| Set once | yes | yes |
| Value known at | runtime | compile time |
| Can be a computed / constructor call | yes | only if that constructor is `const` |
| Deeply immutable | no (contents can still change) | yes (frozen all the way down) |

```dart
final list = [1, 2, 3];
list.add(4);   // OK — final locks the variable, not the contents

const list = [1, 2, 3];
list.add(4);   // ERROR — the list itself is frozen
```

---

## 8. Widgets used in this app

| Widget | Job |
|---|---|
| `MaterialApp` | root; routing, theming, localization |
| `Scaffold` | one screen's skeleton: app bar + body + drawer + FAB slots |
| `AppBar` | top bar; `title:` and `actions:` (trailing widgets) |
| `Drawer` | slide-in side panel |
| `ListView` | scrollable column of `children` |
| `ListTile` | standard row: `title`, `subtitle`, `leading`, `trailing`, `onTap` |
| `Text` | a string, styled by the ambient theme unless overridden |
| `PopupMenuButton` | button that opens a menu; reports the pick via `onSelected` |
| `Builder` | "give me a fresh `context` at this spot" (needed to read a provider added just above) |

---

## 9. Hot reload

Save => running app updates in ~1s, keeps current state. Main feedback loop.
Adding fields, changing `main()`, or enum changes need a **hot restart** (state resets)
or a full stop/run.

---

## 10. Core things to internalize

1. UI = a tree of widget *descriptions*, rebuilt on demand.
2. `build` = "describe me now"; runs often; no side effects.
3. `context` = position in the tree; used to look **up** for ancestors' data.
4. Changeable state lives in a **field** (on a `State` or a `ChangeNotifier`), never a
   local `build` variable.
5. A change reaches the screen only via **`setState`** (local) or **`notifyListeners`** (provider).
6. `watch` to display, `read` to mutate.
