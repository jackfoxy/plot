# Values and Data

Plot supplies typed values for coordinates, labels, matrices, styling, and
axis references. These molds are available from `sur/plot.hoon`.

## Contents

- [Data arrays](#data-arrays)
- [Scalar and missing values](#scalar-and-missing-values)
- [Single and per-point settings](#single-and-per-point-settings)
- [Colors and scales](#colors-and-scales)
- [Image pixels](#image-pixels)
- [Axis references](#axis-references)
- [Enumerations and raw attributes](#enumerations-and-raw-attributes)

## Data arrays

| Form of `data:plot` | Payload | Use |
|---|---|---|
| `%rd` | `(list @rd)` | Decimal observations |
| `%sd` | `(list @sd)` | Signed integer observations |
| `%da` | `(list @da)` | Dates |
| `%t` | `(list @t)` | Labels or text coordinates |
| `%f` | `(list ?)` | Boolean observations |
| `%val` | `(list val:plot)` | Mixed values and missing observations |
| `%rd2` | `(list (list @rd))` | Numeric matrix |
| `%val2` | `(list (list val:plot))` | Mixed matrix |
| `%bdata` | `dtype=@t shape=(list @ud) p=@t` | Encoded typed-array description |
| `%json` | `json` | Explicit JSON data |

The default encoder writes `%rd` as base64 `f8` typed arrays and `%sd` as
`i4` when every value fits a signed 32-bit integer. Rectangular `%rd2`
matrices use `f8` with a shape; ragged matrices use nested arrays. Per-point
`@rd` settings, such as marker sizes, also use typed arrays. Decimal mode
writes numeric lists as ordinary JSON arrays. Explicit `%bdata` values
remain encoded in either mode.

The decoder reads supported `f8` and `i4` forms back into lists; other
dtypes remain `%bdata`. It does not provide general validation of arbitrary
typed-array payloads. See [Output](output.md).

CSV parsing produces `%rd`, `%t`, or `%val` columns, with nulls for missing
cells. `csv-table:plot` maps header cords to `data:plot`; `column:csv`
retrieves one column. Dates and booleans are not inferred automatically.
See [CSV data sources](csv-data.md) for declarations, parsing, and examples.

[Obelisk sources](obelisk-data.md#column-types) use the same table mold but
convert declared auras: `%ud`/`%sd`/`%rd` become `%rd`, text auras become
`%t`, and dates and flags become `%da` and `%f`. Columns with missing cells
become `%val`; unsupported auras are refused by name.

## Scalar and missing values

| Form of `val:plot` | Payload |
|---|---|
| `%n` | `@rd` |
| `%t` | `@t` |
| `%d` | `@da` |
| `%f` | `?` |
| `%null` | `~` |

For example, `[%val ~[[%n .~18] [%null ~] [%n .~23]]]` retains a missing
middle reading. Do not replace missing values with zero. Matrix dimensions
and paired coordinate lengths must be checked by the caller for now.

## Single and per-point settings

`(many:plot item)` accepts `[%one value]` or `[%all values]`. For example,
marker size is `[%size %one .~8]` for a shared size or
`[%size %all ~[.~6 .~8 .~10]]` for per-point sizes.

`(open:plot item)` accepts an enum value or `[%text text]`.
`(open-num:plot item)` accepts an enum value or `[%num number]`.
These alternatives are only available where the attribute mold uses them.

## Colors and scales

| Form of `color:plot` | Contents |
|---|---|
| `%hex` | Hexadecimal atom |
| `%rgb` | Three unsigned channel values |
| `%rgba` | Three unsigned channel values and decimal alpha |
| `%name` | A keyword from `color-keyword:sp:plot` |
| `%css` | CSS color text |
| `%num` | Decimal value to map through a color scale |

`colors:plot` accepts `%one` color, `%all` a list of colors, or `%data`
coordinates for a color scale. `scale:plot` accepts `%named` with a palette
from `colorscale:sp:plot`, or `%stops` with decimal-position/color pairs.
Scale positions should run from 0 to 1; the mold does not enforce that range.
Color helper arms such as `from-keyword:lib`, `from-hex:lib`, and
`from-rgb:lib` are listed in [Core library](core-library.md).

## Image pixels

`argb:plot` is `[a=@ud r=@ud g=@ud b=@ud]`: alpha, red, green, and blue
channels intended to be 0–255. The mold does not enforce that range.
`image:lib` takes `(list (list argb:plot))` and an `image:plot` options list;
it rearranges each pixel to `[r g b a]` in JSON z data and defaults to
`%color-model %rgba`.

For example, `[255 255 0 0]` is opaque red. Alpha is passed through without
normalization, matching Plotly.NET. The default RGBA alpha range is 0–1,
so values above 1 are clipped. To use proportional byte alpha, pass
`[%color-model %rgba256]` in the image options; its alpha range is 0–255.
This pixel record is separate from `color:plot` and its decimal-alpha
`%rgba` variant.

## Axis references

`x-ref:plot` is `[%x n dom]` and `y-ref:plot` is `[%y n dom]`.
Number 1 selects the first axis; 2 selects the second. The `dom` flag selects
the axis domain: `[%x 2 &]` denotes the second x-axis domain.
`xy-ref:plot` pairs x and y axis numbers as `[%xy x y]`.

Trace `%x-axis` and `%y-axis` attributes take the axis number directly.
Layout axis entries also include that number and their settings. See
[Composition](composition.md).

## Enumerations and raw attributes

Enumerations live in `sp:plot`. Scatter mode accepts a list of `%lines`,
`%markers`, `%text`, or `%none`; orientation accepts `%v` or `%h`.
An enum's `%true` and `%false` alternatives are distinct from the boolean
payload used by attributes such as `%show-legend`.

Trace and style attribute lists include `[%raw key=@t val=json]` for explicit
JSON properties. Ordinary tags remain typed. Shared style molds collect
attributes used by several trace families, so a structurally valid style
still needs to be appropriate for its target trace.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
