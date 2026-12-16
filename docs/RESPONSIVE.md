# Responsive rules

Every screen must look its best on every window: a small phone (360x640), phones in both
orientations, foldables, tablets, the car head unit (1024x600, first), desktop windows of any
size and the web. Source: Flutter's adaptive and responsive guide
(docs.flutter.dev/ui/adaptive-responsive) and Material 3 window size classes.

## Decide by the space, never by the device
- Layout follows the **window or box size** only: `LayoutBuilder` for the space a widget gets,
  `MediaQuery.sizeOf(context)` for the whole window (never `MediaQuery.of`). Never branch on
  `Platform`, `kIsWeb`, "phone / tablet" or orientation for layout.
- Width classes (Material 3), in `AppSizes`: compact < 600, medium 600–839,
  expanded 840–1199, large 1200–1599, extra-large ≥ 1600. Short windows (height < 480, the car,
  phone landscape) are a second axis: less vertical chrome, controls stay reachable.
- Never lock the orientation. Keep state across rotation, resize and folding.

## Sizes
- Touch targets at least `AppSizes.touch` (56) everywhere, also on desktop.
- Text and boxes never stretch across a wide window: forms, lists and sheets are capped
  (`AppSizes.contentMaxWidth`) and centred. The reader text sizes itself to its box
  (quran_sync) and the user's two sizes (Arabic, meal) multiply that; a long ayah is paged, not
  shrunk. From `AppSizes.expanded` on the surah line stands in the control bar (`ReadingStage`).
- Grids take their column count from the width (`SliverGridDelegateWithMaxCrossAxisExtent`),
  never a fixed count.
- Respect the system text scale: no fixed heights around text; let rows wrap or scroll.

## Structure
- `SafeArea` inside the scaffold body (notches, cut-outs, rounded corners, car bezels).
- Bottom sheets on wide windows are width-capped and scroll when short; a sheet's content
  never assumes portrait.
- Rows of controls that can outgrow a narrow window collapse (fewer items, a sheet for the
  rest), never shrink below 56 px or overflow.
- Mouse, trackpad and keyboard work too: Material buttons (focus, hover), scroll wheels,
  tooltips on icon buttons.

## Tests
Every page and sheet is pumped at: small phone 360x640, phone 390x844, phone landscape 844x390,
car 1024x600, tablet 1280x800, desktop 1600x1000 — with no overflow and its controls found.
