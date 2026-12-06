# Frames and Animation

Import `/+  lib=plot` for frame and playback-control helpers and `/-  plot`
for molds. Frames travel with the chart's figure JSON and play in Preview
and interactive HTML exports. Playback runs in plotly.js; it does not
rerun the document on the ship.

## Contents

- [Helpers](#helpers)
- [Animated scatter example](#animated-scatter-example)
- [Frames and trace mapping](#frames-and-trace-mapping)
- [Playback controls](#playback-controls)
- [Preparation and export](#preparation-and-export)

## Helpers

| Call | Product and behavior |
|---|---|
| `(frame-of:lib name traces)` | `frame:plot` containing `%name` and `%data`; name is `@t`, traces is `(list trace:plot)` |
| `(with-frames:lib frames)` | Transform appending `(list frame:plot)` after the chart's existing frames |
| `(animation:lib duration easing)` | `json` animation options; duration is `@ud` milliseconds, easing is `@t` |
| `(play-button:lib names duration)` | `update-menu:plot` with buttons labeled Play and Pause |
| `(frame-slider:lib names duration)` | `slider:plot` with one step per name, initially active at index 0 |
| `(frame-names:lib names)` | JSON array of frame-name strings for custom control arguments |

Control `names` is `(list @t)`, and durations are unsigned milliseconds.
The helpers build values; attach the menu with `with-update-menu:lib`
and the slider with `with-slider:lib`. They do not add controls to the
chart merely by creating frames. These helpers supplement the existing
86 Plotly.NET chart constructors plus `quiver`.

## Animated scatter example

This complete document moves three points between two frames. The fixed
axis ranges keep the view consistent while the points move:

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
=/  xs  ^-  data:plot
  [%rd ~[.~0 .~1 .~2]]
=/  first  (point:lib xs [%rd ~[.~1 .~2 .~1]] ~)
=/  last  (point:lib xs [%rd ~[.~3 .~1 .~3]] ~)
=/  frames  ^-  (list frame:plot)
  :~  (frame-of:lib 'start' traces.first)
      (frame-of:lib 'finish' traces.last)
  ==
%+  pipe:lib  first
:~  (with-frames:lib frames)
    (with-x-axis:lib 1 ~[[%range [[%n .~-0.5] [%n .~2.5]]]])
    (with-y-axis:lib 1 ~[[%range [[%n .~0] [%n .~4]]]])
    (with-update-menu:lib (play-button:lib ~['start' 'finish'] 500))
    (with-slider:lib (frame-slider:lib ~['start' 'finish'] 500))
==
```

Select **Run**, then use **Play** inside the chart or select a slider step.
**HTML** retains the frames and controls for interactive playback. The
initial chart is `first`; creating a slider with active index 0 does not
replace the initial data with a frame's data.

## Frames and trace mapping

`frame-of` takes traces, not chart values. Extract `traces.chart` from a
constructor's result; a list of complete charts does not fit its sample.
It copies neither the chart's layout nor its configuration or display
options. Add frame `%layout` attributes directly when needed.

Without `%traces`, frame data updates base traces in index order. For
explicit mapping, add `[%traces indices]`, with zero-based `@ud` indices
aligned with the frame's `%data`. Use unique frame names and reference
those exact names in the controls. Frame-name uniqueness, target-index
validity, and compatibility between frames are not checked by these
helpers. See [Chart molds](chart-molds.md#frames) for the full frame mold.

`with-frames` appends; calling it repeatedly does not replace or deduplicate
frames. `combine:lib` also concatenates frame lists without repairing
names or trace mappings. Construct the final trace order before assigning
frame targets. To replace all frames in a chart noun, set its `frames`
field directly, for example `chart(frames new-frames)`.

## Playback controls

**Play** requests the supplied frame names in list order, starting from
that list's beginning. Each slider step requests only its named frame.
Both helpers use linear easing and immediate mode. `animation:lib` lets
custom controls choose another easing string; calling it separately does
not change controls already built by the helpers.

For example, `(animation:lib 500 'linear')` produces:

```json
{
  "frame": {"duration": 500, "redraw": true},
  "transition": {"duration": 500, "easing": "linear"},
  "mode": "immediate"
}
```

Frame and transition durations are equal, and redraw is enabled. These
are options for the renderer's `animate` call, not the slider's own
`transition` attribute; the helper does not set that attribute.

The current **Pause** button sends a null frame argument with zero-duration
animation options. In the bundled renderer, null selects all registered
frames, so this button runs through them at zero duration rather than
freezing the current frame. Use a slider step to select a specific frame.

The menu and slider both start at x=0.1, y=0, with left/top anchors; the
slider length is 0.9. Customize their attribute lists before attaching them
if the controls need different placement. `with-update-menu` and
`with-slider` preserve existing controls, inserting the new item first.
Use `with-update-menus:lib` or `with-sliders:lib` with `|` to replace a list.

## Preparation and export

The ship's statistics pass completes base-chart traces but does not visit
frame traces. Prepare frame data consistently with the base chart. For
example, a base histogram may become a bar trace while a frame histogram
remains unchanged. If you need completion for a frame, complete its source
chart first and pass the resulting traces to `frame-of`.

Map network preparation and geo-asset detection also inspect top-level
traces/layout, not frame contents. The helpers do not prepare geographic
assets or map settings for resources introduced only in a frame.

JSON and HTML exports retain the prepared figure's frame definitions and
controls, rather than saving the browser's current playback position.
The HTML bundle selector includes trace types found in frames. PNG and SVG
are static images of the drawn chart and do not retain animation.
See [Output](output.md) and [Image export](image-export.md).

[Reference](../reference.md) · [Users Guide](../users-guide.md)
