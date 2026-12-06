# Set Comparisons

`venn:lib` and `upset:lib` compare sets using counts calculated on the ship.
Import `/+  lib=plot` for these constructors and `/-  plot` for molds.
Both return `chart:plot` built from existing scatter/bar traces and layout
objects; there are no Venn or UpSet trace molds.

## Contents

- [Inputs and counts](#inputs-and-counts)
- [Venn diagrams](#venn-diagrams)
- [UpSet charts](#upset-charts)
- [Styling and output](#styling-and-output)
- [Membership helper](#membership-helper)

## Inputs and counts

| Call | Arguments |
|---|---|
| `(venn:lib sets labels opts)` | Two or three sets, one label per set, and `scatter:plot` text-trace options |
| `(upset:lib sets labels min)` | Sets, one label per set, and an unsigned minimum region size |

`sets` is `(list (list @t))`: each inner list contains element identifiers
as cords. `labels` is `(list @t)`, in the same order as the sets. These
arguments are plain lists, not `data:plot` values or Hoon `set` trees.
Repeated identifiers within a set count once. The same identifier in
different sets represents the same element.

Counts describe **exact membership regions**. With three sets, the region
for A and B excludes elements also in C. There is no supplied universe or
outside-all-sets region; only elements in the union are counted.

For A = `{a, b, c, x}`, B = `{b, c, d, x}`, and C = `{c, e, x}`:

| Exact region | Elements | Count |
|---|---|---|
| A only | a | 1 |
| B only | d | 1 |
| C only | e | 1 |
| A and B only | b | 1 |
| A, B, and C | c, x | 2 |

The A/C-only and B/C-only regions are empty. A and B's inclusive
intersection has three elements, but the A/B-only region has one.

## Venn diagrams

Venn requires exactly two or three sets and the same number of labels.
It draws fixed blue/red circles, with a green third circle when needed.
Their sizes and positions do not depend on set cardinalities, so areas are
not proportional to counts. Nonempty regions show their counts; single-set
regions also show that set's label. Empty regions have no text. A set
without an exclusive region can therefore have no visible label, even
though its circle remains.

This complete document uses the three sets above:

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
=/  sets  ^-  (list (list @t))
  :~  ~['a' 'b' 'c' 'x']
      ~['b' 'c' 'd' 'x']
      ~['c' 'e' 'x']
  ==
(venn:lib sets ~['A' 'B' 'C'] ~)
```

For two sets, for example, call
`(venn:lib ~[~['a' 'b' 'c'] ~['b' 'c' 'd']] ~['A' 'B'] ~)`.
The counts are A-only 1, overlap 2, and B-only 1. Repeating `a` in the
first input does not change them.

The final `opts` list merges into the scatter trace that holds the text.
For example, `~[[%text-font ~[[%size %one .~14]]]]` changes text size.
These options do not style the circles, which are layout shapes. An
explicit text, mode, or coordinate option can replace the constructor's
generated text-trace attributes.

## UpSet charts

UpSet is not limited to two or three sets. It requires one label per set
and an explicit `min=@ud`. It retains nonempty exact regions containing
at least `min` elements, sorted by decreasing count. Equal-sized regions
have no documented secondary ordering. A minimum of zero still does not
create empty regions.

This document retains every nonempty region of the example:

```hoon
/-  plot
/+  lib=plot
^-  chart:plot
=/  sets  ^-  (list (list @t))
  :~  ~['a' 'b' 'c' 'x']
      ~['b' 'c' 'd' 'x']
      ~['c' 'e' 'x']
  ==
(upset:lib sets ~['A' 'B' 'C'] 1)
```

Each column represents one exact region. Dark connected dots identify
its member sets; light dots identify sets outside it. The bar above gives
the region count. Horizontal bars beside the matrix show the full unique
size of each input set, including elements in regions removed by `min`.

Changing the example's minimum to 2 leaves only the A/B/C column of size 2.
The set-size bars remain 4, 4, and 3. If no region reaches the minimum,
including when every input set is empty, the constructor fails with
`upset: no intersection reaches the minimum size`. A label-count mismatch
also fails. Reduce the minimum or supply nonempty sets as appropriate.

UpSet takes no trace-options argument. Plotly.NET's additional `SetData`
charts are not ported; this constructor accepts element lists and labels.

## Styling and output

Apply normal chart transforms after construction, such as
`with-title:lib`, `with-size:lib`, or `with-template:lib`. Venn uses one
text scatter trace plus circle shapes. UpSet uses bar traces, scatter dots
and connecting lines, and fixed domains across x/x2 and y/y2/y3.
Trace-wide transforms can affect several parts of an UpSet chart at once.

Treat UpSet as a complete figure: `grid:lib` relocates a cell's first
subplot settings and is not a general merger for its internal arrangement.
See [Composition](composition.md). Venn's equal axis scaling preserves the
circle geometry when resized.

Set counting happens during construction, before the separate statistics
pass, so directly encoding either chart includes the calculated counts.
Both run as documents and support the usual JSON, HTML, PNG, and SVG
downloads. Their default trace types fit the `finance` HTML renderer
bundle. See [Output](output.md).

## Membership helper

`(membership:lib sets)` returns `(list [mem=(list ?) n=@ud])`. Each `mem`
contains a membership flag in input-set order, and `n` is the number of
unique elements with exactly those flags. `&` means present and `|` absent.
Only nonempty regions are returned; do not depend on their list order.
For the three-set example, `~[& & |]` has count 1 and `~[& & &]` has count 2.

[Reference](../reference.md) · [Users Guide](../users-guide.md)
